using UnityEngine;

namespace ArcaneVR
{
    /// <summary>
    /// Cambia la niebla y la luz ambiente según dónde estés: la luz dorada de Piltover arriba
    /// y la niebla verde y química de Zaun abajo. El cambio se nota mientras bajas en el ascensor.
    /// </summary>
    public class AmbienteZona : MonoBehaviour
    {
        public Transform cabeza;
        public float alturaZaun = -20f;
        public float alturaPiltover = -6f;

        public Color nieblaPiltover = new Color(0.95f, 0.78f, 0.55f);
        public float densidadPiltover = 0.006f;
        public Color ambientePiltover = new Color(0.75f, 0.62f, 0.48f);

        public Color nieblaZaun = new Color(0.12f, 0.32f, 0.2f);
        public float densidadZaun = 0.045f;
        public Color ambienteZaun = new Color(0.12f, 0.28f, 0.22f);

        public Light sol;
        public float solPiltover = 1.2f;

        void Start()
        {
            if (cabeza == null && Camera.main != null) cabeza = Camera.main.transform;
            RenderSettings.fog = true;
            RenderSettings.fogMode = FogMode.ExponentialSquared;
            RenderSettings.ambientMode = UnityEngine.Rendering.AmbientMode.Flat;
        }

        void Update()
        {
            if (cabeza == null) return;
            float k = Mathf.InverseLerp(alturaPiltover, alturaZaun, cabeza.position.y);
            RenderSettings.fogColor = Color.Lerp(nieblaPiltover, nieblaZaun, k);
            RenderSettings.fogDensity = Mathf.Lerp(densidadPiltover, densidadZaun, k);
            RenderSettings.ambientLight = Color.Lerp(ambientePiltover, ambienteZaun, k);
            if (sol != null) sol.intensity = Mathf.Lerp(solPiltover, 0.05f, k);
        }
    }
}
