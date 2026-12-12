(function (window) {
    'use strict';

    var BILLS_KEY = 'dolce_admin_bills';
    var STOCKS_KEY = 'dolce_product_stocks';

    function getSavedBills() {
        try { return JSON.parse(localStorage.getItem(BILLS_KEY) || '[]'); }
        catch (e) { return []; }
    }

    function saveBills(list) {
        localStorage.setItem(BILLS_KEY, JSON.stringify(list || []));
    }

    function getStockMap() {
        var defaults = {
            'Bánh Kem Hạt Dẻ Sô-cô-la': 15,
            'Bánh Vani Cổ Điển': 4,
            'Bánh Bông Lan Chanh Vàng': 30,
            'Bánh Su Dài Sô-cô-la': 45,
            'Bánh Ngàn Lớp Berry Danish': 3,
            'Bánh Sừng Bò Hạnh Nhân': 40,
            'Bánh Mì Baguette Pháp': 50,
            'Bánh Mì Hạt Dinh Dưỡng': 0,
            'Bánh Mì Men Chua Sourdough': 22
        };
        try {
            var saved = JSON.parse(localStorage.getItem(STOCKS_KEY) || '{}');
            Object.keys(saved).forEach(function (k) { defaults[k] = Number(saved[k]); });
        } catch (e) {}
        return defaults;
    }

    function saveStockMap(map) {
        localStorage.setItem(STOCKS_KEY, JSON.stringify(map || {}));
    }

    function deductStockItems(items) {
        var map = getStockMap();
        (items || []).forEach(function (it) {
            if (map.hasOwnProperty(it.name)) {
                map[it.name] = Math.max(0, Number(map[it.name]) - Number(it.qty));
            }
        });
        saveStockMap(map);
    }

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
        getSavedBills: getSavedBills,
        saveBills: saveBills,
        getStockMap: getStockMap,
        saveStockMap: saveStockMap,
        deductStockItems: deductStockItems,
        initTablePagination: initTablePagination
    };
})(window);
