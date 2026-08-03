@props(['dokumen'])
<div>
    <!-- An unexamined life is not worth living. - Socrates -->

    <button type="button" class="comment-trigger open-comment-modal" data-dokumen-id="{{ $dokumen->id }}"
        data-bs-toggle="modal" data-bs-target="#commentModal">
        <svg class="comment-trigger__icon" width="16" height="16" viewBox="0 0 24 24" fill="none">
            <path
                d="M21 11.5a8.38 8.38 0 0 1-.9 3.8 8.5 8.5 0 0 1-7.6 4.7 8.38 8.38 0 0 1-3.8-.9L3 21l1.9-5.7a8.38 8.38 0 0 1-.9-3.8 8.5 8.5 0 0 1 4.7-7.6 8.38 8.38 0 0 1 3.8-.9h.5a8.48 8.48 0 0 1 8 8v.5z"
                stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" />
        </svg>
        <span class="comment-trigger__label">Komentar</span>
        <span class="comment-trigger__count comment-counter" data-dokumen-id="{{ $dokumen->id }}">
            {{ $dokumen->comments->count() }}
        </span>
    </button>


</div>