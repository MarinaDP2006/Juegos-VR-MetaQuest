using System.Collections;
using UnityEngine;

namespace DuneVR
{
    /// <summary>
    /// Dos velos pegados a la cara: uno cálido para el calor y otro negro para los fundidos
    /// (vuelta a un refugio). Usa un sombreador sin luz para que cueste casi nada en Quest.
    /// </summary>
    public class VelaPantalla : MonoBehaviour
    {
        public static VelaPantalla Instancia { get; private set; }

        Material matTinte, matNegro;
        float alfaNegro;
        public bool EnFundido { get; private set; }

        void Awake() => Instancia = this;

        void Start()
        {
            var cabeza = JugadorVR.Instancia.Cabeza;
            matTinte = Crear(cabeza, "Velo de calor", 0.2f);
            matNegro = Crear(cabeza, "Velo negro", 0.19f);
            Tinte(PaletaDune.Especia, 0f);
            matNegro.color = new Color(0f, 0f, 0f, 0f);
        }

        static Material Crear(Transform cabeza, string nombre, float distancia)
        {
            var q = GameObject.CreatePrimitive(PrimitiveType.Quad);
            q.name = nombre;
            Destroy(q.GetComponent<Collider>());
            q.transform.SetParent(cabeza, false);
            q.transform.localPosition = new Vector3(0f, 0f, distancia);
            q.transform.localScale = new Vector3(2f, 2f, 1f);
            var r = q.GetComponent<MeshRenderer>();
            r.shadowCastingMode = UnityEngine.Rendering.ShadowCastingMode.Off;
            r.receiveShadows = false;
            var m = new Material(Shader.Find("Sprites/Default"));
            m.renderQueue = 4000;
            r.sharedMaterial = m;
            return m;
        }

        public void Tinte(Color c, float alfa)
        {
            if (matTinte == null) return;
            c.a = Mathf.Clamp01(alfa);
            matTinte.color = c;
        }

        /// <summary>Funde a negro, ejecuta la acción y vuelve a abrir.</summary>
        public void FundidoCon(System.Action enNegro, float segundos = 0.6f)
        {
            if (!EnFundido) StartCoroutine(Fundido(enNegro, segundos));
        }

        IEnumerator Fundido(System.Action enNegro, float s)
        {
            EnFundido = true;
            for (float t = 0f; t < s; t += Time.deltaTime) { Negro(t / s); yield return null; }
            Negro(1f);
            enNegro?.Invoke();
            yield return new WaitForSeconds(0.4f);
            for (float t = 0f; t < s; t += Time.deltaTime) { Negro(1f - t / s); yield return null; }
            Negro(0f);
            EnFundido = false;
        }

        void Negro(float a)
        {
            alfaNegro = a;
            if (matNegro != null) matNegro.color = new Color(0f, 0f, 0f, alfaNegro);
        }
    }
}
