<?php

namespace App\Services\Ai;

use App\Models\Document;
use Illuminate\Support\Facades\Log;

/**
 * Shared LLM reviewer logic (prompt building + response parsing). Concrete
 * providers (Gemini, OpenRouter, …) only implement callProvider() — the HTTP
 * call. Adding a new provider = one small subclass + one binding case.
 */
abstract class AbstractAiReviewer implements AiReviewerInterface
{
    public function __construct(
        protected readonly ?string $apiKey,
        protected readonly string $model,
    ) {}

    public function isEnabled(): bool
    {
        return (bool) $this->apiKey;
    }

    public function review(Document $document, array $contentMap, string $fokus = self::FOKUS_SUBSTANSI): array
    {
        if (! $this->isEnabled()) {
            return ['summary' => 'AI tidak dikonfigurasi (API key kosong).', 'findings' => []];
        }

        try {
            $text = $this->callProvider($this->buildPrompt($document, $contentMap, $fokus));

            return $this->parse($text);
        } catch (\Throwable $e) {
            Log::warning('AI review failed', ['provider' => static::class, 'message' => $e->getMessage()]);

            return [
                'summary' => "Gagal memanggil AI ({$e->getMessage()}). Reviewer dapat melanjutkan secara manual.",
                'findings' => [],
            ];
        }
    }

    /** Send the prompt to the provider and return the raw text reply. */
    abstract protected function callProvider(string $prompt): string;

    protected function buildPrompt(Document $document, array $contentMap, string $fokus = self::FOKUS_SUBSTANSI): string
    {
        // Hanya kirim section KONTEN (buang user_picker, checklist, dll) & dalam
        // format TERBACA (bukan JSON mentah) → hemat token + AI paham konteks. Sekaligus
        // kumpulkan daftar section_key valid agar temuan menempel ke bagian yg benar.
        $contentTypes = ['rich_list', 'reference_picker', 'repeatable_group', 'jsa_analysis'];
        $schema = \App\Services\SchemaService::for($document->type);

        $body = '';
        $keys = [];
        foreach ($schema->allSections() as $s) {
            if (! in_array($s['type'] ?? '', $contentTypes, true)) {
                continue;
            }
            $key = $s['key'];
            $keys[] = $key;
            $body .= '## '.($s['label'] ?? $key)." [{$key}]\n"
                .$this->renderSection($s['type'] ?? 'text', $contentMap[$key] ?? null)."\n\n";
        }
        $keyList = implode(', ', $keys);

        $instruction = $fokus === self::FOKUS_PENULISAN
            ? $this->personaPenulisan()
            : $this->auditorInstruction();   // persona (docs/ai/Instruksi AI.md)

        $ctx = $this->typeContext($document->type->code);
        $caraMenilai = $fokus === self::FOKUS_PENULISAN
            ? $this->caraMenilaiPenulisan()
            : $this->caraMenilaiSubstansi();

        return <<<PROMPT
{$instruction}

KONTEKS DOKUMEN: jenis {$document->type->code} — "{$document->title}".
{$ctx}

{$caraMenilai}
section_key WAJIB salah satu dari: {$keyList}.

Balas HANYA JSON valid (tanpa teks lain), semua Bahasa Indonesia:
{"summary":"3-6 kalimat: penilaian umum, kekuatan, kekurangan utama, kesimpulan kelayakan.","findings":[{"section_key":"salah satu key di atas","severity":"info|minor|major|critical","issue":"observasi/masalah spesifik + alasannya.","suggestion":"saran konkret & dapat diterapkan; kosongkan bila severity=info."}]}

ISI DOKUMEN:
{$body}
PROMPT;
    }

    /** Instruksi penilaian tahap PERTAMA — kebenaran ISI. */
    protected function caraMenilaiSubstansi(): string
    {
        return <<<'TXT'
CARA MENILAI (WAJIB):
1) Pahami DULU tujuan & konteks dokumen ini dari isinya.
2) Bandingkan dengan bagaimana SEHARUSNYA dokumen jenis ini (lihat konteks di atas).
3) Baru berikan temuan.

JENIS TEMUAN — HARUS SEIMBANG, JANGAN semua "saran" (peninjau tak suka dinasihati terus):
- "info" = observasi/konteks/KEKUATAN yang sudah baik atau sekadar catatan (TANPA tindakan). "suggestion" boleh kosong.
- "minor|major|critical" = masalah NYATA yang perlu diperbaiki → sertakan saran konkret.
Utamakan yang SIGNIFIKAN. JANGAN mengada-ada atau mempermasalahkan gaya bahasa remeh.
Bila dokumen sudah baik: cukup sedikit temuan masalah + beberapa "info".
TXT;
    }

    /**
     * Persona tahap KEDUA — Management Development.
     *
     * Sengaja dipersempit: kalau persona auditor mutu dipakai di sini, AI akan
     * ikut mengomentari substansi dan mengulang pekerjaan SH/DH — persis yang
     * membuat alur peninjauan jadi berputar-putar.
     */
    protected function personaPenulisan(): string
    {
        return 'Anda adalah editor naskah dokumen mutu berbahasa Indonesia. Tugas Anda HANYA memeriksa '
            .'CARA PENULISAN. Anda TIDAK menilai benar-salahnya isi teknis — itu sudah diperiksa peninjau lain.';
    }

    /** Instruksi penilaian tahap KEDUA — cara PENULISAN. */
    protected function caraMenilaiPenulisan(): string
    {
        return <<<'TXT'
YANG DIPERIKSA (HANYA INI):
1) Teks ANOMALI / bukan pada tempatnya — teks contoh atau isian yang tertinggal
   ("lorem ipsum", "dolor sit amet", "asdf", "test test", "TBD", "xxx", "isi di sini",
   tanggal/nama contoh yang jelas palsu). Ini SELALU severity "critical":
   dokumen resmi yang terbit membawa teks semacam ini adalah cacat serius.
2) Salah ketik (typo) dan salah eja.
3) Kalimat rancu, terpotong, atau tidak selesai.
4) Ketidakkonsistenan penulisan: istilah yang sama ditulis berbeda-beda, satuan,
   kapitalisasi, penomoran yang meloncat.
5) Bahasa yang tidak baku untuk dokumen resmi.

YANG TIDAK BOLEH ANDA LAKUKAN:
- JANGAN menilai kebenaran isi, kelengkapan langkah, atau kesesuaian teknis.
- JANGAN menyarankan menambah/mengurangi langkah kerja.
- JANGAN mempermasalahkan gaya bahasa yang sekadar berbeda selera bila sudah baku dan jelas.

TINGKAT TEMUAN:
- "critical" = teks anomali/placeholder yang tertinggal (butir 1).
- "major"    = kalimat rancu/terpotong sehingga maknanya bisa disalahpahami.
- "minor"    = typo, ketidakkonsistenan istilah, bahasa kurang baku.
- "info"     = catatan penulisan yang sudah baik. "suggestion" boleh kosong.

Untuk setiap temuan, KUTIP potongan teks bermasalahnya di dalam "issue" agar
peninjau bisa langsung menemukannya, lalu tuliskan perbaikannya di "suggestion".
Bila penulisannya sudah rapi, katakan demikian — jangan mengada-ada.
TXT;
    }

    /** Konteks singkat "dokumen ini seharusnya seperti apa" per jenis (grounding, hemat token). */
    protected function typeContext(string $code): string
    {
        return match ($code) {
            'SOP' => 'SOP = prosedur operasional baku. Seharusnya: Tujuan jelas, Ruang Lingkup tegas, Referensi relevan, Definisi istilah penting, Aktivitas berurutan-logis dgn PIC tiap langkah, Lampiran bila perlu. Nilai: kelengkapan proses, kejelasan tanggung jawab, konsistensi, kemudahan diterapkan.',
            'IK' => 'IK (Instruksi Kerja) = petunjuk teknis rinci satu pekerjaan. Seharusnya: langkah kerja berurutan & jelas + PIC, alat/bahan/parameter bila relevan, hasil yang diharapkan. Nilai: kejelasan & kelengkapan langkah, tak ada langkah hilang/ambigu.',
            'SP' => 'SP (Standar Produksi) = seperti SOP dgn penekanan standar/parameter hasil produksi. Nilai: kelengkapan proses, parameter/standar terukur, tanggung jawab, konsistensi.',
            'JSA' => 'JSA (Job Safety Analysis) = tiap Langkah Kerja diurai jadi Bahaya & Risiko lalu Tindakan Pengendalian, plus APD. Seharusnya: bahaya teridentifikasi lengkap (unsafe act & condition), pengendalian memadai mengikuti hirarki kontrol (eliminasi→substitusi→rekayasa→administrasi→APD), tiap langkah berisiko ada analisanya. Nilai: kelengkapan bahaya & kememadaian pengendalian.',
            default => 'Nilai kelengkapan, kejelasan, konsistensi, dan kemudahan implementasi.',
        };
    }

    /** Render isi section jadi teks ringkas & terbaca (bukan JSON mentah → hemat token). */
    protected function renderSection(string $type, mixed $val): string
    {
        if ($type === 'jsa_analysis') {
            $out = '';
            foreach ((array) $val as $li => $step) {
                if (! is_array($step)) {
                    continue;
                }
                $out .= ($li + 1).'. Langkah: '.trim((string) ($step['langkah'] ?? ''))."\n";
                foreach (($step['bahaya'] ?? []) as $bi => $b) {
                    $out .= '   '.($li + 1).'.'.($bi + 1).' Bahaya: '.trim((string) ($b['risiko'] ?? ''))."\n";
                    foreach (($b['pengendalian'] ?? []) as $pi => $p) {
                        $out .= '      '.($li + 1).'.'.($bi + 1).'.'.($pi + 1).' Kendali: '.trim((string) $p)."\n";
                    }
                }
            }

            return $out !== '' ? rtrim($out) : '(kosong)';
        }

        if (is_array($val)) {
            $lines = [];
            foreach ($val as $i => $item) {
                if (is_array($item)) {
                    $parts = [];
                    foreach ($item as $k => $v) {
                        if (is_string($v) && trim($v) !== '' && ! str_starts_with($v, 'lampiran/')) {
                            $parts[] = "{$k}: ".trim($v);
                        }
                    }
                    if ($parts !== []) {
                        $lines[] = ($i + 1).'. '.implode(' | ', $parts);
                    }
                } elseif (is_string($item) && trim($item) !== '') {
                    $lines[] = ($i + 1).'. '.trim($item);
                }
            }

            return $lines !== [] ? implode("\n", $lines) : '(kosong)';
        }

        return is_string($val) && trim($val) !== '' ? trim($val) : '(kosong)';
    }

    /** Muat instruksi auditor dari docs/ai; fallback ke persona ringkas. */
    protected function auditorInstruction(): string
    {
        foreach (['docs/ai/Instruksi AI.md', 'docs/ai/AI.md'] as $path) {
            $full = base_path($path);
            if (is_file($full)) {
                return trim(file_get_contents($full));
            }
        }

        return 'Anda adalah AI Document Auditor profesional (QMS/HSE) yang mengaudit dokumen mutu pertambangan secara objektif berbasis best practice.';
    }

    protected function stringify(mixed $value): string
    {
        return is_string($value) ? $value : (json_encode($value, JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT) ?: '');
    }

    /** @return array{summary: string, findings: array} */
    protected function parse(string $text): array
    {
        $text = trim(preg_replace('/^```(?:json)?|```$/m', '', trim($text)) ?? '');
        $decoded = json_decode($text, true);

        if (! is_array($decoded)) {
            return ['summary' => $text ?: 'Respons AI tidak dapat diparse.', 'findings' => []];
        }

        $findings = [];
        foreach (($decoded['findings'] ?? []) as $f) {
            $findings[] = [
                'section_key' => $f['section_key'] ?? '',
                'severity' => in_array($f['severity'] ?? '', ['info', 'minor', 'major', 'critical'], true) ? $f['severity'] : 'minor',
                'issue' => $f['issue'] ?? '',
                'suggestion' => $f['suggestion'] ?? '',
            ];
        }

        return ['summary' => $decoded['summary'] ?? '', 'findings' => $findings];
    }
}
