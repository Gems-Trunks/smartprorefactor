<div>
    <!-- The only way to do great work is to love what you do. - Steve Jobs -->
    <div class="modal fade" id="commentModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content comment-modal">
                <div class="modal-header comment-modal__header">
                    <h5 class="comment-modal__title">Komentar</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Tutup"></button>
                </div>

                <div class="modal-body comment-modal__body">
                    <ul class="comment-list" id="commentList">
                        <li class="comment-skeleton">
                            <div class="comment-skeleton__avatar"></div>
                            <div class="comment-skeleton__lines">
                                <div class="comment-skeleton__line comment-skeleton__line--short"></div>
                                <div class="comment-skeleton__line"></div>
                            </div>
                        </li>
                    </ul>
                </div>

                <div class="modal-footer comment-modal__footer">
                    @if (auth()->user()->hasAnyRole(['staff', 'non_staff']))
                        <form id="commentForm" class="comment-form">
                            @csrf
                            <input type="hidden" name="dokumen_id" id="commentDokumenId">
                            <div class="comment-form__row">
                                <textarea name="comment" class="comment-form__textarea" placeholder="Tulis komentar…"
                                    rows="2" maxlength="1000" required></textarea>
                                <button type="submit" class="comment-form__submit" aria-label="Kirim komentar">
                                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none">
                                        <path d="M22 2 11 13M22 2l-7 20-4-9-9-4 20-7z" stroke="currentColor"
                                            stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" />
                                    </svg>
                                </button>
                            </div>
                        </form>
                    @else
                        <p class="comment-form__disabled-note">Anda hanya dapat melihat komentar pada dokumen ini.</p>
                    @endif
                </div>

            </div>
        </div>
    </div>

    @push('styles')
        <link rel="stylesheet" href="{{ asset('css/comment.css') }}" />
    @endpush

    @push('scripts')
        {{-- @vite('resources/js/comment-modal.js') --}}
        <script src="{{ asset('js/comment.js') }}"></script>
    @endpush


</div>