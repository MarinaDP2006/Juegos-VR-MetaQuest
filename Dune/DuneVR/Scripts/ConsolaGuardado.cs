using UnityEngine.XR;

namespace DuneVR
{
    /// <summary>Guardado manual desde la base de la facción (README, apartado 9).</summary>
    public class ConsolaGuardado : InteraccionMano
    {
        protected override void Usar(XRNode mano) => GestorPartida.Instancia?.Guardar(false);
    }
}
