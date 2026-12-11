using UnityEngine;

namespace DuneVR
{
    /// <summary>
    /// Traje destilador (README, apartado 5): no necesita mantenimiento. Si recibe daño en un ataque,
    /// se repara solo al cabo de unos segundos. El agua está siempre disponible: no hay sistema de agua.
    /// </summary>
    public class TrajeDestilador : MonoBehaviour
    {
        public static TrajeDestilador Instancia { get; private set; }

        public float esperaAntesDeReparar = 4f;
        public float segundosDeReparacion = 3f;

        /// <summary>1 = intacto.</summary>
        public float Integridad { get; private set; } = 1f;
        public bool Reparando => Integridad < 1f && Time.time >= ultimoDano + esperaAntesDeReparar;

        float ultimoDano = -100f;

        void Awake() => Instancia = this;

        public void Danar(float cantidad)
        {
            Integridad = Mathf.Clamp01(Integridad - cantidad);
            ultimoDano = Time.time;
            EntradaVR.VibrarAmbas(0.6f, 0.25f);
        }

        void Update()
        {
            if (Reparando)
                Integridad = Mathf.Min(1f, Integridad + Time.deltaTime / segundosDeReparacion);
        }
    }
}
