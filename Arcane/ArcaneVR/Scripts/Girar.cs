using UnityEngine;

namespace ArcaneVR
{
    /// <summary>Gira sin parar sobre un eje (engranajes, agujas del reloj, cristales hextech).</summary>
    public class Girar : MonoBehaviour
    {
        public Vector3 eje = Vector3.up;
        public float gradosPorSegundo = 30f;

        void Update()
        {
            transform.Rotate(eje, gradosPorSegundo * Time.deltaTime, Space.Self);
        }
    }
}
