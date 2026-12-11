using System.Collections.Generic;
using System.Linq;
using UnityEditor;
using UnityEngine;
using UnityEngine.AI;

namespace DuneVR.Herramientas
{
    /// <summary>
    /// Malla de navegación de los NPC, horneada en el editor por zonas (donde hay NPC con rutina), no en todo
    /// el mapa: el mapa mide 2 km y en Quest solo hace falta donde alguien camina.
    /// No usa el paquete AI Navigation: NavMeshBuilder del motor basta para un horneado fijo.
    /// </summary>
    public static partial class ConstructorDuneVR
    {
        const float RadioZonaNav = 34f;

        static void Navegacion()
        {
            var rutinas = Object.FindObjectsByType<RutinaNPC>(FindObjectsInactive.Include);
            // agrupa los NPC cercanos en zonas
            var zonas = new List<Bounds>();
            foreach (var r in rutinas)
            {
                var b = new Bounds(r.transform.position, new Vector3(RadioZonaNav * 2f, 24f, RadioZonaNav * 2f));
                foreach (var p in r.pasos) if (p.objetivo != null) b.Encapsulate(new Bounds(p.objetivo.position, Vector3.one * 8f));
                int i = zonas.FindIndex(z => z.Intersects(b));
                if (i >= 0) { var z = zonas[i]; z.Encapsulate(b); zonas[i] = z; }
                else zonas.Add(b);
            }
            // fusiona zonas que se tocan tras crecer
            for (bool cambio = true; cambio;)
            {
                cambio = false;
                for (int i = 0; i < zonas.Count && !cambio; i++)
                    for (int j = i + 1; j < zonas.Count; j++)
                        if (zonas[i].Intersects(zonas[j])) { var z = zonas[i]; z.Encapsulate(zonas[j]); zonas[i] = z; zonas.RemoveAt(j); cambio = true; break; }
            }

            var ajustes = NavMesh.GetSettingsByID(0);
            ajustes.agentRadius = 0.3f;
            ajustes.agentHeight = 1.8f;
            ajustes.agentClimb = 0.35f;
            ajustes.agentSlope = 40f;

            var datos = new List<NavMeshData>();
            int n = 0;
            foreach (var zona in zonas)
            {
                var fuentes = new List<NavMeshBuildSource>();
                NavMeshBuilder.CollectSources(zona, ~0, NavMeshCollectGeometry.PhysicsColliders, 0, new List<NavMeshBuildMarkup>(), fuentes);
                // fuera: los propios NPC, el jugador y los disparadores (zonas, refugios)
                fuentes.RemoveAll(f =>
                {
                    var c = f.component as Collider;
                    if (c == null) return false;
                    return c.isTrigger || c.GetComponentInParent<RutinaNPC>() != null || c.GetComponentInParent<CharacterController>() != null;
                });
                var d = NavMeshBuilder.BuildNavMeshData(ajustes, fuentes, zona, Vector3.zero, Quaternion.identity);
                if (d == null) continue;
                d.name = "Navegacion " + n;
                string ruta = CarpetaMallas + "/Navegacion_" + n + ".asset";
                AssetDatabase.DeleteAsset(ruta);
                AssetDatabase.CreateAsset(d, ruta);
                datos.Add(d);
                n++;
            }
            var go = new GameObject("Navegación de NPC");
            go.transform.SetParent(raiz, false);
            go.AddComponent<NavMeshArrakis>().datos = datos.ToArray();
            Debug.Log("Dune VR: malla de navegación en " + datos.Count + " zonas para " + rutinas.Length + " NPC.");
        }
    }
}
