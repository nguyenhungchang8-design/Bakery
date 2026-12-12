(function (window) {
    'use strict';

    function initTablePagination(opts) {
        var pageSize = opts.pageSize || 10;
        var currentPage = 1;
        var allRows = Array.prototype.slice.call(document.querySelectorAll(opts.rowSelector));
        var emptyMsg = document.getElementById(opts.emptyMsgId);
        var infoEl = document.getElementById(opts.infoId);
        var controlsEl = document.getElementById(opts.controlsId);
        var noun = opts.noun || 'mục';

        function render() {
            var filtered = allRows.filter(opts.filterFn);
            var total = filtered.length;
            var totalPages = Math.max(1, Math.ceil(total / pageSize));
            if (currentPage > totalPages) currentPage = totalPages;

            allRows.forEach(function (r) { r.style.display = 'none'; });

            if (total === 0) {
                if (emptyMsg) emptyMsg.classList.remove('d-none');
                if (infoEl) infoEl.textContent = 'Hiển thị 0 ' + noun;
                if (controlsEl) controlsEl.innerHTML = '';
                return;
            }
            if (emptyMsg) emptyMsg.classList.add('d-none');

            var start = (currentPage - 1) * pageSize;
            var end = Math.min(start + pageSize, total);
            for (var i = start; i < end; i++) {
                filtered[i].style.display = '';
            }
            if (infoEl) infoEl.textContent = 'Hiển thị ' + (start + 1) + '-' + end + ' / ' + total + ' ' + noun;
            window.BakeryUtils.renderPaginationControls(controlsEl, currentPage, totalPages, function (nextPage) {
                currentPage = nextPage;
                render();
            });
        }

        return {
            render: render,
            resetAndRender: function () { currentPage = 1; render(); },
            getRows: function () { return allRows; },
            prependRow: function (tr) { allRows.unshift(tr); }
        };
    }

    window.BakeryAdmin = {
        initTablePagination: initTablePagination
    };
})(window);
