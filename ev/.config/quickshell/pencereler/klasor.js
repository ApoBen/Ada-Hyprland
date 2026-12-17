// Uygulama klasörleri: { "Klasör adı": ["uygulama kimliği", ...] }. Her işlev yeni nesne döndürür. Test: node klasor.test.js
function cikar(ks, id) {
    const y = {};
    for (const ad in ks) {
        const kalan = ks[ad].filter(i => i !== id);
        if (kalan.length) y[ad] = kalan;
    }
    return y;
}
function koy(ks, id, ad) {
    const y = cikar(ks, id);
    y[ad] = (y[ad] || []).concat(id);
    return y;
}
function bosAd(ks, ad) {
    let y = ad;
    for (let n = 2; y in ks; n++) y = ad + " " + n;
    return y;
}
function adlandir(ks, eski, yeni) {
    const y = {};
    for (const ad in ks) y[ad === eski ? yeni : ad] = ks[ad];
    return y;
}
function dagit(ks, silinen) {
    const y = {};
    for (const ad in ks) if (ad !== silinen) y[ad] = ks[ad];
    return y;
}
function gecerli(ks) {
    if (!ks || typeof ks !== "object" || Array.isArray(ks)) return false;
    for (const ad in ks) if (!Array.isArray(ks[ad])) return false;
    return true;
}
