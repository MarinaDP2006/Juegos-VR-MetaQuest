using TMPro;
using UnityEngine;

namespace DuneVR
{
    /// <summary>
    /// Muñeco para practicar con armas en la base (README, apartado 2: "practicar con armas").
    /// Cuenta los golpes dados con un arma a buena velocidad y se balancea al recibirlos.
    /// </summary>
    public class MunecoPractica : MonoBehaviour
    {
        public float velocidadMinima = 1.5f;
        public Transform cuerpo;
        public TMP_Text marcador;

        int golpes;
        float balanceo, ultimoGolpe = -10f;
        Vector3 direccion = Vector3.forward;
        Quaternion rotacionReposo;
        bool rotacionReposoInicializada;

        void OnTriggerEnter(Collider otro)
        {
            var arma = otro.GetComponentInParent<Arma>();
            if (arma == null || arma.Velocidad < velocidadMinima) return;
            if (RegistrarGolpe(otro.transform.position, arma.Velocidad * 4f))
                EntradaVR.VibrarAmbas(0.5f, 0.06f);
        }

        /// <summary>Registra un golpe desde arma cuerpo a cuerpo, proyectil o láser y balancea el muñeco.</summary>
        public bool RegistrarGolpe(Vector3 origenImpacto, float impulsoVisual)
        {
            if (Time.time - ultimoGolpe < 0.2f) return false;
            ultimoGolpe = Time.time;
            golpes++;
            balanceo = Mathf.Clamp(impulsoVisual, 6f, 20f);
            direccion = transform.position - origenImpacto;
            direccion.y = 0f;
            if (marcador != null) marcador.text = "Golpes: " + golpes;
            return true;
        }

        void Update()
        {
            if (cuerpo == null) return;
            if (!rotacionReposoInicializada)
            {
                rotacionReposo = cuerpo.localRotation;
                rotacionReposoInicializada = true;
            }

            balanceo = Mathf.Lerp(balanceo, 0f, 1f - Mathf.Exp(-3f * Time.deltaTime));
            float oscila = balanceo * Mathf.Cos((Time.time - ultimoGolpe) * 12f);
            Vector3 eje = Vector3.Cross(Vector3.up, direccion.sqrMagnitude > 0.001f ? direccion.normalized : Vector3.forward);
            Vector3 ejeLocal = cuerpo.parent != null ? cuerpo.parent.InverseTransformDirection(eje) : eje;
            cuerpo.localRotation = rotacionReposo * Quaternion.AngleAxis(oscila, ejeLocal);
        }
    }
}
