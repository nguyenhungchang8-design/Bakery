(function (window) {
    'use strict';

    function formatVnd(num) {
        return Math.round(Number(num) || 0).toLocaleString('vi-VN') + '₫';
    }

    function pad2(n) {
        return n < 10 ? '0' + n : String(n);
    }

    function renderPaginationControls(controlsEl, currentPage, totalPages, onSelectPage) {
        if (!controlsEl) return;
        controlsEl.innerHTML = '';

        var prevBtn = document.createElement('button');
        prevBtn.type = 'button';
        prevBtn.className = 'page-btn';
        prevBtn.textContent = 'Trước';
        prevBtn.disabled = currentPage <= 1;
        prevBtn.onclick = function () { onSelectPage(currentPage - 1); };
        controlsEl.appendChild(prevBtn);

        for (var p = 1; p <= totalPages; p++) {
            (function (pageNum) {
                var btn = document.createElement('button');
                btn.type = 'button';
                btn.className = 'page-btn' + (pageNum === currentPage ? ' active' : '');
                btn.textContent = String(pageNum);
                btn.onclick = function () { onSelectPage(pageNum); };
                controlsEl.appendChild(btn);
            })(p);
        }

        var nextBtn = document.createElement('button');
        nextBtn.type = 'button';
        nextBtn.className = 'page-btn';
        nextBtn.textContent = 'Sau';
        nextBtn.disabled = currentPage >= totalPages;
        nextBtn.onclick = function () { onSelectPage(currentPage + 1); };
        controlsEl.appendChild(nextBtn);
    }

    window.BakeryUtils = {
        formatVnd: formatVnd,
        pad2: pad2,
        renderPaginationControls: renderPaginationControls
    };
})(window);
