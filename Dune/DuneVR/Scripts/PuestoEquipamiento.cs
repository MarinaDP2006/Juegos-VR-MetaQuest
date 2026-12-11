using UnityEngine;
using UnityEngine.XR;

namespace DuneVR
{
    /// <summary>
    /// Soporte de un arma en la base: tocarlo la añade o la quita del equipo que llevas en la muñeca.
    /// El equipamiento se cambia libremente desde la base (README, apartado 7).
    /// </summary>
    public class PuestoEquipamiento : InteraccionMano
    {
        public string objeto = "Cuchillo crys";
        [Tooltip("Marca que se enciende cuando el objeto va en tu equipo.")]
        public GameObject marcaEquipado;

        protected override void Update()
        {
            base.Update();
            if (marcaEquipado != null && GestorPartida.Instancia != null)
                marcaEquipado.SetActive(GestorPartida.Instancia.Equipado(objeto));
        }

        protected override void Usar(XRNode mano) => GestorPartida.Instancia?.AlternarEquipamiento(objeto);
    }
}
