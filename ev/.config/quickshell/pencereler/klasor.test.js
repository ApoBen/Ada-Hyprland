const a = require("assert").deepStrictEqual;
const K = new Function(require("fs").readFileSync(__dirname + "/klasor.js", "utf8") + "; return { cikar, koy, bosAd, adlandir, dagit, gecerli };")();
const ks = { Oyun: ["a", "b"], Ofis: ["c"] };
a(K.koy(ks, "d", "Oyun"), { Oyun: ["a", "b", "d"], Ofis: ["c"] });
a(K.koy(ks, "c", "Oyun"), { Oyun: ["a", "b", "c"] });          // taşınınca boşalan klasör gider
a(K.koy(ks, "c", "Ofis"), { Oyun: ["a", "b"], Ofis: ["c"] });   // kendi klasörüne bırakmak kaybettirmez
a(K.cikar(ks, "c"), { Oyun: ["a", "b"] });
a(K.bosAd(ks, "Oyun"), "Oyun 2"); a(K.bosAd(ks, "Yeni"), "Yeni");
a(K.adlandir(ks, "Oyun", "Games"), { Games: ["a", "b"], Ofis: ["c"] });
a(K.dagit(ks, "Oyun"), { Ofis: ["c"] });
a([K.gecerli(ks), K.gecerli([]), K.gecerli(null), K.gecerli({ x: 1 })], [true, false, false, false]);
a(ks, { Oyun: ["a", "b"], Ofis: ["c"] });                       // girdi değişmez
console.log("tamam");
