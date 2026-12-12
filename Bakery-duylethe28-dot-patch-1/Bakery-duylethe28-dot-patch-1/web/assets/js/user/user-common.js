(function (window) {
    'use strict';

    function getLocalCart() {
        try { return JSON.parse(localStorage.getItem('dolce_cart')) || []; }
        catch (e) { return []; }
    }

    function saveLocalCart(cart) {
        localStorage.setItem('dolce_cart', JSON.stringify(cart || []));
    }

    window.BakeryUser = {
        getLocalCart: getLocalCart,
        saveLocalCart: saveLocalCart
    };
})(window);
