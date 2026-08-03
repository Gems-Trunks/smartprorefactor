let currentDokumenId = null;

function commentsUrl(id) {
    return `/documents/${id}/comments`;
}

function initials(name) {
    return name.split(' ').map(w => w[0]).slice(0, 2).join('').toUpperCase();
}

const roleLabels = {
    admin_it: 'Admin IT',
    pimpinan: 'Pimpinan',
    section_head: 'Section Head',
    group_leader: 'Group Leader',
    staff: 'Staff',
    departemen_head: 'Departemen Head',
    non_staff: 'Non-Staff',
};

function roleLabel(role) {
    return roleLabels[role] ?? role;
}

function renderComment(c) {
    return `
        <li class="comment-item">
            <div class="comment-avatar" data-role="${c.role}">${initials(c.author)}</div>
            <div class="comment-body">
                <div class="comment-meta">
                    <span class="comment-author">${c.author}</span>
                    <span class="comment-role" data-role="${c.role}">${roleLabel(c.role)}</span>
                    <span class="comment-time">${c.created_at ?? ''}</span>
                </div>
                <p class="comment-text">${c.comment}</p>
            </div>
        </li>`;
}

document.addEventListener('click', function (e) {
    if (!e.target.closest('.open-comment-modal')) return;

    const btn = e.target.closest('.open-comment-modal');
    currentDokumenId = btn.dataset.dokumenId;
    const hiddenInput = document.getElementById('commentDokumenId');
if (hiddenInput) {
    hiddenInput.value = currentDokumenId;
}

    const list = document.getElementById('commentList');
    list.innerHTML = `
        <li class="comment-skeleton">
            <div class="comment-skeleton__avatar"></div>
            <div class="comment-skeleton__lines">
                <div class="comment-skeleton__line comment-skeleton__line--short"></div>
                <div class="comment-skeleton__line"></div>
            </div>
        </li>`;

    fetch(commentsUrl(currentDokumenId))
        .then(res => res.json())
        .then(data => {
            if (data.comments.length === 0) {
                list.innerHTML = `
                    <li class="comment-empty">
                        <svg width="32" height="32" viewBox="0 0 24 24" fill="none">
                            <path d="M21 11.5a8.38 8.38 0 0 1-.9 3.8 8.5 8.5 0 0 1-7.6 4.7 8.38 8.38 0 0 1-3.8-.9L3 21l1.9-5.7a8.38 8.38 0 0 1-.9-3.8 8.5 8.5 0 0 1 4.7-7.6 8.38 8.38 0 0 1 3.8-.9h.5a8.48 8.48 0 0 1 8 8v.5z" 
                                stroke="currentColor" stroke-width="1.5"/>
                        </svg>
                        <span class="comment-empty__text">Belum ada komentar.<br>Jadi yang pertama menulis.</span>
                    </li>`;
                return;
            }
            list.innerHTML = data.comments.map(renderComment).join('');
        });
});

document.addEventListener('submit', function (e) {
    if (e.target.id !== 'commentForm') return;
    e.preventDefault();

    const form = e.target;
    const submitBtn = form.querySelector('.comment-form__submit');
    const textarea = form.querySelector('.comment-form__textarea');
    submitBtn.disabled = true;

    const formData = new FormData(form);

    fetch(commentsUrl(currentDokumenId), {
        method: 'POST',
        headers: { 'X-CSRF-TOKEN': document.querySelector('meta[name="csrf-token"]').content },
        body: formData
    })
    .then(res => res.json())
    .then(data => {
        const list = document.getElementById('commentList');
        const emptyState = list.querySelector('.comment-empty');
        if (emptyState) emptyState.remove();

        list.insertAdjacentHTML('afterbegin', renderComment(data));

        document.querySelector(`.comment-counter[data-dokumen-id="${currentDokumenId}"]`).textContent = data.count;

        form.reset();
        textarea.focus();
    })
    .finally(() => {
        submitBtn.disabled = false;
    });
});