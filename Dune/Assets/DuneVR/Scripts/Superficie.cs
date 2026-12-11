using UnityEngine;

namespace DuneVR
{
    /// <summary>Marca de qué está hecho el suelo. Sobre roca las pisadas no llaman a los gusanos.</summary>
    public class Superficie : MonoBehaviour
    {
        public enum Tipo { Arena, Roca }
        public Tipo tipo = Tipo.Arena;

        /// <summary>Lanza un rayo hacia abajo desde un punto y dice qué suelo hay debajo.</summary>
        public static bool Bajo(Vector3 desde, out Tipo tipo, out Vector3 punto, float distancia = 4f)
        {
            tipo = Tipo.Roca;
            punto = desde;
            if (!Physics.Raycast(desde, Vector3.down, out RaycastHit hit, distancia, Physics.DefaultRaycastLayers, QueryTriggerInteraction.Ignore))
                return false;
            punto = hit.point;
            var s = hit.collider.GetComponentInParent<Superficie>();
            tipo = s != null ? s.tipo : Tipo.Roca;
            return true;
        }
    }
}
