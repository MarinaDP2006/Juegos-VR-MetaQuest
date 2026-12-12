using UnityEngine;

namespace DuneVR
{
    /// <summary>
    /// Marca de qué está hecho el suelo. Sobre roca las pisadas no llaman a los gusanos.
    /// En el terreno de Arrakis, el tipo sale de la capa pintada en ese punto (arena, arena con especia o roca).
    /// </summary>
    public class Superficie : MonoBehaviour
    {
        public enum Tipo { Arena, Roca }
        public Tipo tipo = Tipo.Arena;
        [Tooltip("Solo en el terreno: índice de la capa de roca. -1 = usar siempre «tipo».")]
        public int capaRoca = -1;

        Terrain terreno;
        float[,,] mapa;

        public Tipo TipoEn(Vector3 punto)
        {
            if (capaRoca < 0) return tipo;
            if (terreno == null)
            {
                terreno = GetComponent<Terrain>();
                if (terreno == null) return tipo;
                var d = terreno.terrainData;
                mapa = d.GetAlphamaps(0, 0, d.alphamapWidth, d.alphamapHeight);
            }
            var datos = terreno.terrainData;
            Vector3 l = punto - terreno.transform.position;
            int x = Mathf.Clamp(Mathf.FloorToInt(l.x / datos.size.x * datos.alphamapWidth), 0, datos.alphamapWidth - 1);
            int z = Mathf.Clamp(Mathf.FloorToInt(l.z / datos.size.z * datos.alphamapHeight), 0, datos.alphamapHeight - 1);
            return capaRoca < mapa.GetLength(2) && mapa[z, x, capaRoca] > 0.5f ? Tipo.Roca : Tipo.Arena;
        }

        /// <summary>Lanza un rayo hacia abajo desde un punto y dice qué suelo hay debajo.</summary>
        public static bool Bajo(Vector3 desde, out Tipo tipo, out Vector3 punto, float distancia = 4f)
        {
            tipo = Tipo.Roca;
            punto = desde;
            if (!Physics.Raycast(desde, Vector3.down, out RaycastHit hit, distancia, Physics.DefaultRaycastLayers, QueryTriggerInteraction.Ignore))
                return false;
            punto = hit.point;
            var s = hit.collider.GetComponentInParent<Superficie>();
            tipo = s != null ? s.TipoEn(hit.point) : Tipo.Roca;
            return true;
        }
    }
}
