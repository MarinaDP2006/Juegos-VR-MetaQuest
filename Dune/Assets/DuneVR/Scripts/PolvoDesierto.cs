using UnityEngine;

namespace DuneVR
{
    /// <summary>Mantiene el polvo de arena ligero alrededor de la cámara y lo apaga bajo techo.</summary>
    public class PolvoDesierto : MonoBehaviour
    {
        ParticleSystem polvo;
        Transform camara;

        void Awake()
        {
            polvo = GetComponent<ParticleSystem>();
            camara = Camera.main != null ? Camera.main.transform : null;
        }

        void LateUpdate()
        {
            if (camara == null) camara = Camera.main != null ? Camera.main.transform : null;
            if (camara == null || polvo == null) return;
            transform.position = camara.position;
            var zona = ZonaDune.En(camara.position);
            var emision = polvo.emission;
            emision.enabled = zona == null || !zona.cubierta;
        }
    }
}
