using UnityEngine;
using UnityEngine.XR;

namespace DuneVR
{
    /// <summary>
    /// Especia que se recoge con la mano durante la exploración (README, apartado 5).
    /// Vuelve a aparecer pasado un tiempo: las zonas no cambian de forma permanente.
    /// </summary>
    public class DepositoEspecia : InteraccionMano
    {
        public int cantidad = 1;
        public float minutosParaReaparecer = 5f;
        [Tooltip("Lo que se oculta al recogerla.")]
        public GameObject visual;

        float reaparece = -1f;

        protected override bool Disponible => reaparece < 0f;

        protected override void Update()
        {
            if (reaparece >= 0f && Time.time >= reaparece)
            {
                reaparece = -1f;
                if (visual != null) visual.SetActive(true);
            }
            base.Update();
        }

        protected override void Usar(XRNode mano)
        {
            GestorPartida.Instancia?.SumarEspecia(cantidad);
            if (visual != null) visual.SetActive(false);
            reaparece = Time.time + minutosParaReaparecer * 60f;
        }
    }
}
