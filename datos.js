// Capa de datos: expone la misma interfaz mínima que usa index.html
//   db.collection(nombre).onSnapshot(cb, err)  -> lista en vivo
//   db.collection("tiendas").add(obj)          -> crea tienda
//   db.doc("tiendas/<id>").update({precios:{<prod>:{p,f,ej}}}) -> guarda un precio
//   db.doc("productos/<id>").set({n,c})        -> crea artículo
// Con Supabase configurado usa la base compartida; si no, modo local (localStorage).
(function () {
  const SEED = [{"id":"cal-d1","data":{"nombre":"D1 Sur","ciudad":"Cali","sector":"Sur","tipo":"alimentos","lat":3.37168,"lng":-76.53147,"precios":{"arroz":{"p":4090,"f":"","ej":true},"huevos":{"p":14740,"f":"","ej":true},"leche":{"p":3740,"f":"","ej":true},"cafe":{"p":15940,"f":"","ej":true},"pollo":{"p":11390,"f":"","ej":true},"papa":{"p":2440,"f":"","ej":true},"azucar":{"p":3790,"f":"","ej":true}}}},{"id":"cal-ara","data":{"nombre":"Ara Norte","ciudad":"Cali","sector":"Norte","tipo":"alimentos","lat":3.47657,"lng":-76.53225,"precios":{"arroz":{"p":4390,"f":"","ej":true},"huevos":{"p":16640,"f":"","ej":true},"aceite":{"p":9690,"f":"","ej":true},"cafe":{"p":16440,"f":"","ej":true},"pollo":{"p":12640,"f":"","ej":true},"papa":{"p":2540,"f":"","ej":true},"azucar":{"p":3990,"f":"","ej":true}}}},{"id":"cal-exito","data":{"nombre":"Éxito Oriente","ciudad":"Cali","sector":"Oriente","tipo":"alimentos","lat":3.42746,"lng":-76.48424,"precios":{"huevos":{"p":18440,"f":"","ej":true},"leche":{"p":4340,"f":"","ej":true},"aceite":{"p":11340,"f":"","ej":true},"cafe":{"p":20290,"f":"","ej":true},"pollo":{"p":13590,"f":"","ej":true},"papa":{"p":2890,"f":"","ej":true},"azucar":{"p":4790,"f":"","ej":true}}}},{"id":"cal-olimpica","data":{"nombre":"Olímpica Oeste","ciudad":"Cali","sector":"Oeste","tipo":"alimentos","lat":3.45734,"lng":-76.54531,"precios":{"arroz":{"p":4690,"f":"","ej":true},"huevos":{"p":16590,"f":"","ej":true},"leche":{"p":3990,"f":"","ej":true},"aceite":{"p":11140,"f":"","ej":true},"cafe":{"p":19490,"f":"","ej":true},"pollo":{"p":13590,"f":"","ej":true},"papa":{"p":2790,"f":"","ej":true},"azucar":{"p":4590,"f":"","ej":true}}}},{"id":"cal-carulla","data":{"nombre":"Carulla Sur","ciudad":"Cali","sector":"Sur","tipo":"alimentos","lat":3.37197,"lng":-76.53431,"precios":{"arroz":{"p":5290,"f":"","ej":true},"huevos":{"p":20540,"f":"","ej":true},"leche":{"p":5140,"f":"","ej":true},"aceite":{"p":12540,"f":"","ej":true},"cafe":{"p":20790,"f":"","ej":true},"pollo":{"p":15040,"f":"","ej":true},"papa":{"p":3090,"f":"","ej":true},"azucar":{"p":4990,"f":"","ej":true}}}},{"id":"cal-jumbo","data":{"nombre":"Jumbo Norte","ciudad":"Cali","sector":"Norte","tipo":"alimentos","lat":3.47582,"lng":-76.52593,"precios":{"arroz":{"p":4590,"f":"","ej":true},"huevos":{"p":17690,"f":"","ej":true},"leche":{"p":4440,"f":"","ej":true},"aceite":{"p":10790,"f":"","ej":true},"cafe":{"p":18790,"f":"","ej":true},"pollo":{"p":14240,"f":"","ej":true},"papa":{"p":2690,"f":"","ej":true},"azucar":{"p":4390,"f":"","ej":true}}}},{"id":"cal-alkosto","data":{"nombre":"Alkosto Sur","ciudad":"Cali","sector":"Sur","tipo":"ambos","lat":3.37949,"lng":-76.52943,"precios":{"celular":{"p":873900,"f":"","ej":true},"portatil":{"p":2322900,"f":"","ej":true},"tv":{"p":1544900,"f":"","ej":true},"audifonos":{"p":167900,"f":"","ej":true},"tablet":{"p":760900,"f":"","ej":true},"arroz":{"p":4790,"f":"","ej":true},"huevos":{"p":17240,"f":"","ej":true},"leche":{"p":4190,"f":"","ej":true},"aceite":{"p":10740,"f":"","ej":true},"cafe":{"p":18690,"f":"","ej":true},"pollo":{"p":12640,"f":"","ej":true},"papa":{"p":2790,"f":"","ej":true},"azucar":{"p":4440,"f":"","ej":true}}}},{"id":"cal-ktronix","data":{"nombre":"Ktronix Norte","ciudad":"Cali","sector":"Norte","tipo":"tecnologia","lat":3.47081,"lng":-76.53049,"precios":{"celular":{"p":924900,"f":"","ej":true},"portatil":{"p":2531900,"f":"","ej":true},"tv":{"p":1554900,"f":"","ej":true},"audifonos":{"p":179900,"f":"","ej":true},"tablet":{"p":749900,"f":"","ej":true}}}},{"id":"cal-falabella","data":{"nombre":"Falabella Sur","ciudad":"Cali","sector":"Sur","tipo":"tecnologia","lat":3.37022,"lng":-76.53464,"precios":{"celular":{"p":955900,"f":"","ej":true},"portatil":{"p":2669900,"f":"","ej":true},"tv":{"p":1639900,"f":"","ej":true},"audifonos":{"p":177900,"f":"","ej":true},"tablet":{"p":803900,"f":"","ej":true}}}},{"id":"bog-d1","data":{"nombre":"D1 Kennedy","ciudad":"Bogotá","sector":"Kennedy","tipo":"alimentos","lat":4.62418,"lng":-74.14805,"precios":{"huevos":{"p":16290,"f":"","ej":true},"leche":{"p":3840,"f":"","ej":true},"aceite":{"p":9940,"f":"","ej":true},"cafe":{"p":18140,"f":"","ej":true},"pollo":{"p":12340,"f":"","ej":true},"papa":{"p":2440,"f":"","ej":true},"azucar":{"p":4040,"f":"","ej":true}}}},{"id":"bog-ara","data":{"nombre":"Ara Suba","ciudad":"Bogotá","sector":"Suba","tipo":"alimentos","lat":4.74139,"lng":-74.08065,"precios":{"arroz":{"p":4290,"f":"","ej":true},"huevos":{"p":16490,"f":"","ej":true},"leche":{"p":4040,"f":"","ej":true},"cafe":{"p":18790,"f":"","ej":true},"pollo":{"p":12940,"f":"","ej":true},"papa":{"p":2590,"f":"","ej":true},"azucar":{"p":4340,"f":"","ej":true}}}},{"id":"bog-exito","data":{"nombre":"Éxito Centro","ciudad":"Bogotá","sector":"Centro","tipo":"alimentos","lat":4.60031,"lng":-74.07052,"precios":{"arroz":{"p":4990,"f":"","ej":true},"huevos":{"p":19840,"f":"","ej":true},"leche":{"p":4790,"f":"","ej":true},"aceite":{"p":12140,"f":"","ej":true},"cafe":{"p":20490,"f":"","ej":true},"pollo":{"p":13790,"f":"","ej":true},"azucar":{"p":4690,"f":"","ej":true}}}},{"id":"bog-olimpica","data":{"nombre":"Olímpica Chapinero","ciudad":"Bogotá","sector":"Chapinero","tipo":"alimentos","lat":4.64993,"lng":-74.05708,"precios":{"arroz":{"p":5140,"f":"","ej":true},"huevos":{"p":18790,"f":"","ej":true},"leche":{"p":4240,"f":"","ej":true},"aceite":{"p":10890,"f":"","ej":true},"cafe":{"p":19740,"f":"","ej":true},"pollo":{"p":14340,"f":"","ej":true},"papa":{"p":2890,"f":"","ej":true},"azucar":{"p":4390,"f":"","ej":true}}}},{"id":"bog-carulla","data":{"nombre":"Carulla Usaquén","ciudad":"Bogotá","sector":"Usaquén","tipo":"alimentos","lat":4.70868,"lng":-74.03525,"precios":{"arroz":{"p":5940,"f":"","ej":true},"huevos":{"p":20290,"f":"","ej":true},"leche":{"p":5040,"f":"","ej":true},"aceite":{"p":13890,"f":"","ej":true},"cafe":{"p":22590,"f":"","ej":true},"pollo":{"p":16640,"f":"","ej":true},"papa":{"p":3240,"f":"","ej":true},"azucar":{"p":5640,"f":"","ej":true}}}},{"id":"bog-jumbo","data":{"nombre":"Jumbo Suba","ciudad":"Bogotá","sector":"Suba","tipo":"alimentos","lat":4.73802,"lng":-74.08648,"precios":{"arroz":{"p":5290,"f":"","ej":true},"huevos":{"p":17990,"f":"","ej":true},"leche":{"p":4290,"f":"","ej":true},"cafe":{"p":20190,"f":"","ej":true},"pollo":{"p":14790,"f":"","ej":true},"papa":{"p":3040,"f":"","ej":true},"azucar":{"p":4540,"f":"","ej":true}}}},{"id":"bog-alkosto","data":{"nombre":"Alkosto Kennedy","ciudad":"Bogotá","sector":"Kennedy","tipo":"ambos","lat":4.62738,"lng":-74.15172,"precios":{"celular":{"p":871900,"f":"","ej":true},"portatil":{"p":2478900,"f":"","ej":true},"tv":{"p":1517900,"f":"","ej":true},"audifonos":{"p":168900,"f":"","ej":true},"tablet":{"p":724900,"f":"","ej":true},"arroz":{"p":4990,"f":"","ej":true},"huevos":{"p":17440,"f":"","ej":true},"leche":{"p":4290,"f":"","ej":true},"aceite":{"p":11140,"f":"","ej":true},"cafe":{"p":19790,"f":"","ej":true},"pollo":{"p":13540,"f":"","ej":true},"papa":{"p":2890,"f":"","ej":true},"azucar":{"p":4540,"f":"","ej":true}}}},{"id":"bog-ktronix","data":{"nombre":"Ktronix Usaquén","ciudad":"Bogotá","sector":"Usaquén","tipo":"tecnologia","lat":4.70107,"lng":-74.03132,"precios":{"celular":{"p":885900,"f":"","ej":true},"portatil":{"p":2543900,"f":"","ej":true},"tv":{"p":1568900,"f":"","ej":true},"audifonos":{"p":167900,"f":"","ej":true},"tablet":{"p":813900,"f":"","ej":true}}}},{"id":"bog-falabella","data":{"nombre":"Falabella Suba","ciudad":"Bogotá","sector":"Suba","tipo":"tecnologia","lat":4.74441,"lng":-74.08873,"precios":{"celular":{"p":1016900,"f":"","ej":true},"portatil":{"p":2733900,"f":"","ej":true},"tv":{"p":1691900,"f":"","ej":true},"audifonos":{"p":188900,"f":"","ej":true},"tablet":{"p":840900,"f":"","ej":true}}}},{"id":"med-d1","data":{"nombre":"D1 Belén","ciudad":"Medellín","sector":"Belén","tipo":"alimentos","lat":6.2363,"lng":-75.60161,"precios":{"arroz":{"p":4190,"f":"","ej":true},"huevos":{"p":16240,"f":"","ej":true},"leche":{"p":3890,"f":"","ej":true},"aceite":{"p":10340,"f":"","ej":true},"cafe":{"p":17340,"f":"","ej":true},"pollo":{"p":12190,"f":"","ej":true},"papa":{"p":2490,"f":"","ej":true},"azucar":{"p":4040,"f":"","ej":true}}}},{"id":"med-ara","data":{"nombre":"Ara Robledo","ciudad":"Medellín","sector":"Robledo","tipo":"alimentos","lat":6.27859,"lng":-75.59008,"precios":{"arroz":{"p":4640,"f":"","ej":true},"huevos":{"p":16240,"f":"","ej":true},"leche":{"p":4090,"f":"","ej":true},"aceite":{"p":9740,"f":"","ej":true},"cafe":{"p":16690,"f":"","ej":true},"pollo":{"p":11840,"f":"","ej":true},"papa":{"p":2640,"f":"","ej":true},"azucar":{"p":3990,"f":"","ej":true}}}},{"id":"med-exito","data":{"nombre":"Éxito Centro","ciudad":"Medellín","sector":"Centro","tipo":"alimentos","lat":6.24323,"lng":-75.56735,"precios":{"arroz":{"p":5290,"f":"","ej":true},"huevos":{"p":17890,"f":"","ej":true},"leche":{"p":4490,"f":"","ej":true},"aceite":{"p":12240,"f":"","ej":true},"cafe":{"p":19290,"f":"","ej":true},"pollo":{"p":14290,"f":"","ej":true},"papa":{"p":2840,"f":"","ej":true},"azucar":{"p":4840,"f":"","ej":true}}}},{"id":"med-olimpica","data":{"nombre":"Olímpica Laureles","ciudad":"Medellín","sector":"Laureles","tipo":"alimentos","lat":6.24994,"lng":-75.59317,"precios":{"arroz":{"p":4540,"f":"","ej":true},"huevos":{"p":17790,"f":"","ej":true},"leche":{"p":4090,"f":"","ej":true},"aceite":{"p":11390,"f":"","ej":true},"cafe":{"p":18240,"f":"","ej":true},"pollo":{"p":12890,"f":"","ej":true},"papa":{"p":2740,"f":"","ej":true},"azucar":{"p":4490,"f":"","ej":true}}}},{"id":"med-carulla","data":{"nombre":"Carulla El Poblado","ciudad":"Medellín","sector":"El Poblado","tipo":"alimentos","lat":6.21327,"lng":-75.5722,"precios":{"arroz":{"p":5440,"f":"","ej":true},"huevos":{"p":20790,"f":"","ej":true},"leche":{"p":4840,"f":"","ej":true},"cafe":{"p":22190,"f":"","ej":true},"papa":{"p":3340,"f":"","ej":true},"azucar":{"p":5040,"f":"","ej":true}}}},{"id":"med-jumbo","data":{"nombre":"Jumbo Laureles","ciudad":"Medellín","sector":"Laureles","tipo":"alimentos","lat":6.24248,"lng":-75.597,"precios":{"arroz":{"p":4890,"f":"","ej":true},"huevos":{"p":18040,"f":"","ej":true},"leche":{"p":4290,"f":"","ej":true},"aceite":{"p":11290,"f":"","ej":true},"cafe":{"p":18640,"f":"","ej":true},"pollo":{"p":13140,"f":"","ej":true},"papa":{"p":2790,"f":"","ej":true},"azucar":{"p":4740,"f":"","ej":true}}}},{"id":"med-alkosto","data":{"nombre":"Alkosto El Poblado","ciudad":"Medellín","sector":"El Poblado","tipo":"ambos","lat":6.20894,"lng":-75.56298,"precios":{"celular":{"p":865900,"f":"","ej":true},"portatil":{"p":2414900,"f":"","ej":true},"tv":{"p":1476900,"f":"","ej":true},"audifonos":{"p":164900,"f":"","ej":true},"tablet":{"p":715900,"f":"","ej":true},"arroz":{"p":4840,"f":"","ej":true},"huevos":{"p":17390,"f":"","ej":true},"leche":{"p":4140,"f":"","ej":true},"aceite":{"p":10840,"f":"","ej":true},"cafe":{"p":19440,"f":"","ej":true},"pollo":{"p":12940,"f":"","ej":true},"papa":{"p":2840,"f":"","ej":true},"azucar":{"p":4440,"f":"","ej":true}}}},{"id":"med-ktronix","data":{"nombre":"Ktronix Centro","ciudad":"Medellín","sector":"Centro","tipo":"tecnologia","lat":6.25299,"lng":-75.56552,"precios":{"celular":{"p":924900,"f":"","ej":true},"portatil":{"p":2562900,"f":"","ej":true},"tv":{"p":1657900,"f":"","ej":true},"audifonos":{"p":186900,"f":"","ej":true},"tablet":{"p":773900,"f":"","ej":true}}}},{"id":"med-falabella","data":{"nombre":"Falabella Laureles","ciudad":"Medellín","sector":"Laureles","tipo":"tecnologia","lat":6.23985,"lng":-75.59411,"precios":{"celular":{"p":1007900,"f":"","ej":true},"portatil":{"p":2688900,"f":"","ej":true},"tv":{"p":1695900,"f":"","ej":true},"audifonos":{"p":178900,"f":"","ej":true},"tablet":{"p":801900,"f":"","ej":true}}}}];

  const snap = rows => ({
    docs: rows.map(r => ({ id: r.id, exists: true, data: () => r.data })),
    metadata: { fromCache: false, hasPendingWrites: false }
  });

  // ---------- MODO LOCAL ----------
  function local() {
    const KEY = "precios_local_v1";
    let state;
    try { state = JSON.parse(localStorage.getItem(KEY)); } catch (e) { state = null; }
    if (!state) {
      state = { tiendas: {}, productos: {} };
      for (const o of SEED) state.tiendas[o.id] = o.data;
    }
    const subs = { tiendas: [], productos: [] };
    const save = () => { try { localStorage.setItem(KEY, JSON.stringify(state)); } catch (e) {} };
    const emit = col => {
      const rows = Object.entries(state[col]).map(([id, data]) => ({ id, data }));
      subs[col].forEach(cb => cb(snap(rows)));
    };
    return {
      modo: "local",
      collection(col) {
        return {
          onSnapshot(cb) { subs[col].push(cb); setTimeout(() => emit(col), 0); return () => { subs[col] = subs[col].filter(x => x !== cb); }; },
          async add(obj) { const id = "t-" + Date.now().toString(36); state[col][id] = obj; save(); emit(col); return { id }; }
        };
      },
      doc(path) {
        const [col, id] = path.split("/");
        return {
          async set(obj) { state[col][id] = obj; save(); emit(col); },
          async update(obj) {
            const cur = state[col][id];
            if (!cur) throw { code: "invalid_argument" };
            if (obj.precios) cur.precios = Object.assign({}, cur.precios, obj.precios);
            save(); emit(col);
          }
        };
      }
    };
  }

  // ---------- MODO SUPABASE ----------
  function remoto(url, key) {
    const sb = window.supabase.createClient(url, key);
    // tablas con prefijo: el proyecto "apps" de Supabase aloja varias apps
    const T = { tiendas: "precios_tiendas", productos: "precios_productos" };
    const subs = { tiendas: [], productos: [] };
    const fromRow = {
      tiendas: r => ({ id: r.id, data: { nombre: r.nombre, ciudad: r.ciudad, sector: r.sector, tipo: r.tipo, lat: r.lat, lng: r.lng, precios: r.precios || {} } }),
      productos: r => ({ id: r.id, data: { n: r.n, c: r.c } })
    };
    async function reload(col) {
      const { data, error } = await sb.from(T[col]).select("*").limit(5000);
      if (error) { subs[col].forEach(s => s.err && s.err({ code: "unavailable", message: error.message })); return; }
      const rows = data.map(fromRow[col]);
      subs[col].forEach(s => s.cb(snap(rows)));
    }
    let tRel = {};
    const soon = col => { clearTimeout(tRel[col]); tRel[col] = setTimeout(() => reload(col), 300); };
    // Tiempo real: recarga cuando otro usuario cambia algo
    sb.channel("precios-app")
      .on("postgres_changes", { event: "*", schema: "public", table: T.tiendas }, () => soon("tiendas"))
      .on("postgres_changes", { event: "*", schema: "public", table: T.productos }, () => soon("productos"))
      .subscribe();
    const fail = error => { throw { code: /permission|policy|violates/i.test(error.message) ? "invalid_argument" : "unavailable", message: error.message }; };

    return {
      modo: "supabase",
      collection(col) {
        return {
          onSnapshot(cb, err) { const s = { cb, err }; subs[col].push(s); reload(col); return () => { subs[col] = subs[col].filter(x => x !== s); }; },
          async add(obj) {
            const id = "t-" + (crypto.randomUUID ? crypto.randomUUID().slice(0, 8) : Date.now().toString(36));
            const { error } = await sb.from(T[col]).insert({ id, nombre: obj.nombre, ciudad: obj.ciudad, sector: obj.sector, tipo: obj.tipo, lat: obj.lat, lng: obj.lng, precios: {} });
            if (error) fail(error);
            reload(col); return { id };
          }
        };
      },
      doc(path) {
        const [col, id] = path.split("/");
        return {
          async set(obj) {
            const { error } = await sb.from(T[col]).upsert({ id, n: obj.n, c: obj.c }, { onConflict: "id", ignoreDuplicates: true });
            if (error) fail(error);
            reload(col);
          },
          async update(obj) {
            const [prod, v] = Object.entries(obj.precios || {})[0] || [];
            if (!prod) return;
            const { error } = await sb.rpc("precios_set_precio", { p_tienda: id, p_producto: prod, p_valor: Math.round(v.p), p_fecha: String(v.f || "").slice(0, 20), p_antes: v.a ? Math.round(v.a) : null, p_hasta: v.h || null });
            if (error) fail(error);
            reload(col);
          }
        };
      }
    };
  }

  window.crearDatos = async function () {
    const c = window.APP_CONFIG || {};
    if (c.SUPABASE_URL && c.SUPABASE_ANON_KEY && window.supabase) return remoto(c.SUPABASE_URL, c.SUPABASE_ANON_KEY);
    console.info("Modo local: configura config.js para compartir precios con otros usuarios.");
    return local();
  };
})();
