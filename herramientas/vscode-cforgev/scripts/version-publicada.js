// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// ¿Está la versión X de la extensión en el Marketplace (estable o preliminar)?
//   node scripts/version-publicada.js vemoris-group.cforgev-language 6.11.3
// Sale con 0 si está, 1 si no, 2 si no se pudo consultar. Consulta la API
// pública con todas las versiones (vsce show no lista las preliminares).
const [id, version] = process.argv.slice(2);
const cuerpo = {
  filters: [{ criteria: [{ filterType: 7, value: id }], pageSize: 1 }],
  flags: 0x1 | 0x10, // IncludeVersions | IncludeVersionProperties
};
fetch("https://marketplace.visualstudio.com/_apis/public/gallery/extensionquery", {
  method: "POST",
  headers: {
    "Content-Type": "application/json",
    Accept: "application/json;api-version=7.2-preview.1",
    "Cache-Control": "no-cache",
  },
  body: JSON.stringify(cuerpo),
})
  .then((r) => {
    if (!r.ok) throw new Error("HTTP " + r.status);
    return r.json();
  })
  .then((d) => {
    const ext = ((d.results || [])[0] || {}).extensions || [];
    const versiones = ext.length ? ext[0].versions.map((v) => v.version) : [];
    const esta = versiones.includes(version);
    console.log(`${id}: ${esta ? "tiene" : "no tiene"} ${version} (últimas: ${versiones.slice(0, 5).join(", ") || "ninguna"})`);
    process.exit(esta ? 0 : 1);
  })
  .catch((e) => {
    console.error("no se pudo consultar el Marketplace: " + e.message);
    process.exit(2);
  });
