using UnityEngine;

namespace ArcaneVR
{
    /// <summary>Parpadeo de neón o de luz química de Zaun: a ratos falla y vuelve.</summary>
    public class Parpadeo : MonoBehaviour
    {
        public Light luz;
        public Renderer neon;
        public Color color = Color.magenta;
        public float intensidadEmision = 4f;
        public float probabilidadFallo = 0.02f;
        float intensidadLuz;
        float apagadoHasta;
        MaterialPropertyBlock bloque;

        void Start()
        {
            if (luz != null) intensidadLuz = luz.intensity;
            bloque = new MaterialPropertyBlock();
        }

        void Update()
        {
            bool apagado = Time.time < apagadoHasta;
            if (!apagado && Random.value < probabilidadFallo)
            {
                apagadoHasta = Time.time + Random.Range(0.04f, 0.18f);
                apagado = true;
            }
            float k = apagado ? 0.1f : 1f + Mathf.Sin(Time.time * 23f) * 0.04f;
            if (luz != null) luz.intensity = intensidadLuz * k;
            if (neon != null)
            {
                neon.GetPropertyBlock(bloque);
                bloque.SetColor("_EmissionColor", color * intensidadEmision * k);
                neon.SetPropertyBlock(bloque);
            }
        }
    }
}
