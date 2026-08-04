<?php

namespace App\Services;

use App\Models\Document;
use App\Models\User;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Http\Request;

/**
 * Orkestrasi wizard pengisian dokumen — dipindahkan UTUH dari DocumentController
 * agar controller kembali tipis dan aturan pengisian punya rumah sendiri.
 *
 * Cakupannya: menyimpan tiap langkah, membersihkan nilai kosong, menerima
 * unggahan lampiran, memetakan peserta alur (peninjau/penyetuju/pembuat
 * tambahan), dan langkah virtual "Log Revisi" di luar schema.
 */
class DocumentWizard
{
    public function __construct(private readonly DocumentService $documents) {}

    /** Save every section of a step (content, uploads, and flow participants). */
    public function persistStep(Request $request, SchemaService $schema, int $step, Document $document): void
    {
        $sections = $request->input('sections', []);
        $this->applyUploads($request, $schema, $step, $document, $sections);

        foreach ($schema->sectionsForStep($step) as $section) {
            $key = $section['key'];
            $type = $section['type'] ?? 'text';

            if ($type === 'user_picker') {
                $this->saveParticipants($document, $key, $sections[$key] ?? null);

                continue;
            }

            $this->documents->saveSection($document, $key, $this->cleanValue($type, $sections[$key] ?? null));
        }

        $document->save();
    }

    /**
     * Persist langkah virtual "Log Revisi" (hanya draft revisi Tipe B):
     * baris catatan perubahan per halaman (lembar CATATAN REVISI) + override
     * manual Edisi/Revisi. Baris lama (salinan revisi sebelumnya) membawa
     * no_rev-nya sendiri; baris baru diberi no_revisi dokumen ini.
     */
    public function persistRevisionLog(Request $request, Document $document): void
    {
        // Edisi & Revisi: otomatis terisi (roll-over), boleh diedit manual (owner rev).
        $document->edisi = (string) max(1, (int) $request->input('edisi', $document->edisi ?: 1));
        $document->no_revisi = max(0, (int) $request->input('no_revisi', $document->no_revisi));

        $rows = collect($request->input('sections.catatan_revisi', []))
            ->filter(fn ($r) => is_array($r) && collect($r)->only(['tanggal', 'halaman', 'catatan'])->filter(fn ($v) => filled($v))->isNotEmpty())
            ->map(fn ($r) => [
                'no_rev' => filled($r['no_rev'] ?? null) ? (int) $r['no_rev'] : $document->no_revisi,
                'tanggal' => trim((string) ($r['tanggal'] ?? '')),
                'halaman' => trim((string) ($r['halaman'] ?? '')),
                'catatan' => trim((string) ($r['catatan'] ?? '')),
            ])
            ->values()
            ->all();

        $this->documents->saveSection($document, 'catatan_revisi', $rows);
        $document->save();
    }

    /** Map user_picker sections to reviewer/approver columns and document_authors. */
    private function saveParticipants(Document $document, string $key, mixed $value): void
    {
        if ($key === 'peninjau') {
            $document->reviewer_id = $value ?: null;
        } elseif ($key === 'penyetuju') {
            $document->approver_id = $value ?: null;
        } elseif ($key === 'peninjau_penyetuju') {
            // SP/IK: satu SH/DH meninjau SEKALIGUS menyetujui → isi kedua kolom sama.
            $document->reviewer_id = $value ?: null;
            $document->approver_id = $value ?: null;
        } elseif ($key === 'pembuat_tambahan') {
            // Hanya id yang BENAR-BENAR kandidat sah yang disimpan. Menyaring di
            // dropdown saja tidak cukup — kiriman POST bisa memuat id mana pun
            // (mis. SH dept lain), dan aturannya wajib sama persis dgn daftar
            // yang ditampilkan.
            $sah = $this->coAuthorCandidates($document)->pluck('id');
            $ids = collect(is_array($value) ? $value : [])
                ->filter()->map(fn ($v) => (int) $v)->unique()
                ->filter(fn ($id) => $sah->contains($id));

            $document->authors()->where('is_primary', false)->delete();
            foreach ($ids as $id) {
                $document->authors()->create(['user_id' => $id, 'is_primary' => false]);
            }
        }
    }

    /** Trim empty items from list/group values so blank rows aren't persisted. */
    public function cleanValue(string $type, mixed $value): mixed
    {
        if (in_array($type, ['rich_list', 'reference_picker'], true) && is_array($value)) {
            return array_values(array_filter($value, fn ($v) => filled(trim((string) $v))));
        }

        if ($type === 'repeatable_group' && is_array($value)) {
            return array_values(array_filter($value, fn ($row) => is_array($row) && collect($row)->filter(fn ($v) => filled($v))->isNotEmpty()));
        }

        // JSA analisa: nested Langkah Kerja → Bahaya → Pengendalian. Buang yang kosong.
        if ($type === 'jsa_analysis' && is_array($value)) {
            $steps = [];
            foreach ($value as $step) {
                if (! is_array($step)) {
                    continue;
                }
                $langkah = trim((string) ($step['langkah'] ?? ''));
                $bahayaList = [];
                foreach (($step['bahaya'] ?? []) as $bahaya) {
                    if (! is_array($bahaya)) {
                        continue;
                    }
                    $risiko = trim((string) ($bahaya['risiko'] ?? ''));
                    $kendali = array_values(array_filter(
                        array_map(fn ($v) => trim((string) $v), (array) ($bahaya['pengendalian'] ?? [])),
                        fn ($v) => $v !== '',
                    ));
                    if ($risiko !== '' || $kendali) {
                        $bahayaList[] = ['risiko' => $risiko, 'pengendalian' => $kendali];
                    }
                }
                if ($langkah !== '' || $bahayaList) {
                    $steps[] = ['langkah' => $langkah, 'bahaya' => $bahayaList];
                }
            }

            return $steps;
        }

        return $value;
    }

    /**
     * Store uploaded images (image / text_or_image group fields) per department
     * (PRD v2 §4.3: storage/app/public/lampiran/{DEPT}/{JENIS}/) and inject the
     * resulting path into $sections so it persists in value_json.
     */
    private function applyUploads(Request $request, SchemaService $schema, int $step, Document $document, array &$sections): void
    {
        $files = $request->file('files', []);
        $dept = $document->department->code;
        $jenis = $document->type->code;

        foreach ($schema->sectionsForStep($step) as $section) {
            if (($section['type'] ?? null) !== 'repeatable_group') {
                continue;
            }

            $imageKeys = collect($section['group_fields'] ?? $section['fields'] ?? [])
                ->filter(fn ($f) => in_array($f['type'] ?? null, ['image', 'text_or_image'], true))
                ->pluck('key');

            $rowFiles = $files[$section['key']] ?? [];

            foreach ($rowFiles as $rowIndex => $fieldFiles) {
                foreach ($fieldFiles as $fieldKey => $uploaded) {
                    if (! $uploaded || ! $uploaded->isValid() || ! $imageKeys->contains($fieldKey)) {
                        continue;
                    }

                    // Guard: JPG/PNG, max 2MB (PRD §4.3).
                    if (! in_array($uploaded->getMimeType(), ['image/jpeg', 'image/png'], true) || $uploaded->getSize() > 2 * 1024 * 1024) {
                        continue;
                    }

                    $filename = uniqid('img_').'.'.$uploaded->getClientOriginalExtension();
                    $path = $uploaded->storeAs("lampiran/{$dept}/{$jenis}", $filename, 'public');

                    $sections[$section['key']][$rowIndex][$fieldKey] = $path;

                    $document->attachments()->create([
                        'section_key' => $section['key'],
                        'path' => $path,
                        'original_name' => $uploaded->getClientOriginalName(),
                        'mime' => $uploaded->getMimeType(),
                        'size' => $uploaded->getSize(),
                    ]);
                }
            }
        }
    }

    /**
     * Kandidat user_picker. Peninjau & penyetuju memakai matriks aturan-alur-v2
     * (jenis + departemen + SHE/Plant); section lain memakai role_filter schema.
     */
    public function userPickerCandidates(SchemaService $schema, Document $document): array
    {
        $resolver = app(DocumentParticipantResolver::class);
        $out = [];

        foreach ($schema->allSections() as $section) {
            if (($section['type'] ?? null) !== 'user_picker') {
                continue;
            }

            $key = $section['key'];
            if ($key === 'peninjau' || $key === 'peninjau_penyetuju') {
                // peninjau_penyetuju (SP/IK): kandidat = SH/DH dept (peninjau &
                // penyetuju identik untuk alur ini).
                $out[$key] = $resolver->reviewerCandidates($document);

                continue;
            }
            if ($key === 'penyetuju') {
                $out[$key] = $resolver->approverCandidates($document);

                continue;
            }
            if ($key === 'pembuat_tambahan') {
                $out[$key] = $this->coAuthorCandidates($document);

                continue;
            }

            $query = \App\Models\User::with('department')->where('status', 'active');
            if ($filter = ($section['role_filter'] ?? null)) {
                $query->whereHas('roles', fn ($q) => $q->whereIn('name', $filter));
            }
            $out[$key] = $query->orderBy('name')->get();
        }

        return $out;
    }

    /**
     * Kandidat PEMBUAT TAMBAHAN — pembantu penyusun dokumen.
     *
     * Dibatasi **GL & Non-Staff dari DEPARTEMEN YANG SAMA** dengan dokumen:
     *   • sedepartemen — penyusun harus orang yang benar-benar mengerjakan
     *     proses itu; dokumen mutu bersifat per-departemen;
     *   • bukan SH/DH/PJO — mereka peninjau/penyetuju, tak boleh merangkap
     *     sebagai penyusun dokumen yang kelak mereka nilai sendiri;
     *   • bukan pembuat utama — dia sudah tercantum sebagai pembuat.
     *
     * Dipakai BERSAMA oleh dropdown dan penyimpanan, sehingga daftar yang
     * tampil dan yang boleh tersimpan mustahil berbeda.
     *
     * `whereIn` (bukan `whereNotIn`) disengaja: bila kelak ada jabatan baru,
     * ia TIDAK otomatis lolos jadi kandidat.
     *
     * Yang sedang CUTI/OFF/DINAS LUAR hari ini dibuang — aturan yang sama
     * dengan peninjau (CLAUDE.md §6). Pembuat tambahan ada untuk SATU tujuan:
     * melanjutkan pengisian bila pembuat utama berhalangan; cadangan yang
     * sedang cuti bukan cadangan. Batas 2 dokumen TIDAK ikut berlaku — angka
     * itu mengukur beban peninjauan, dan penyusun tak meninjau apa pun.
     *
     * @return \Illuminate\Database\Eloquent\Collection<int, User>
     */
    public function coAuthorCandidates(Document $document): \Illuminate\Database\Eloquent\Collection
    {
        // Yang SUDAH tercatat pada dokumen ini tetap muncul walau sedang cuti.
        // Ini keharusan, bukan kelonggaran: saveParticipants() menghapus lalu
        // menulis ulang SELURUH pembuat tambahan, disaring dengan daftar ini.
        // Tanpa pengecualian ini, GL yang mengajukan cuti SESUDAH ditunjuk akan
        // lenyap namanya dari baris "Dibuat Oleh" pada penyimpanan berikutnya —
        // diam-diam, tanpa ada yang menyentuh kolomnya.
        $tercatat = $document->authors()->where('is_primary', false)->pluck('user_id');

        $sedangOff = \App\Models\UserOffDay::aktifPada(now()->toDateString())->pluck('user_id');

        return User::with('department')->where('status', 'active')
            ->where('id', '!=', $document->created_by)
            ->where('department_id', $document->department_id)
            ->whereIn('jabatan', [User::JABATAN_GROUP_LEADER, User::JABATAN_STAFF])
            ->where(fn ($q) => $q->whereNotIn('id', $sedangOff)->orWhereIn('id', $tercatat))
            ->orderBy('name')->get();
    }

    /** Current values for user_picker sections (reviewer/approver/co-authors). */
    public function userPickerValues(Document $document): array
    {
        return [
            'peninjau' => $document->reviewer_id,
            'penyetuju' => $document->approver_id,
            'peninjau_penyetuju' => $document->reviewer_id,   // SP/IK: sama dgn approver
            'pembuat_tambahan' => $document->authors()->where('is_primary', false)->pluck('user_id')->all(),
        ];
    }

}
