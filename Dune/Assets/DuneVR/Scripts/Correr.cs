using System;
using System.Reflection;
using UnityEngine;
using UnityEngine.XR;

namespace DuneVR
{
    /// <summary>
    /// Correr con el joystick (README, apartado 6): clic en el joystick izquierdo mientras te mueves.
    /// Cambia la velocidad del proveedor de movimiento continuo del XR Interaction Toolkit,
    /// sea cual sea su versión, buscándolo por nombre.
    /// </summary>
    public class Correr : MonoBehaviour
    {
        public float velocidadCaminar = 1.6f;
        public float velocidadCorrer = 4.2f;

        public bool Corriendo { get; private set; }

        Component proveedor;
        PropertyInfo propiedad;
        FieldInfo campo;

        void Start()
        {
            var raiz = JugadorVR.Instancia != null ? JugadorVR.Instancia.Raiz : transform.root;
            foreach (var c in raiz.GetComponentsInChildren<Component>(true))
            {
                if (c == null || !EsDeTipo(c.GetType(), "ContinuousMove")) continue;   // el Starter Assets usa DynamicMoveProvider, que hereda de él
                proveedor = c;
                var tipo = c.GetType();
                propiedad = tipo.GetProperty("moveSpeed", BindingFlags.Public | BindingFlags.Instance);
                if (propiedad == null)
                    campo = tipo.GetField("m_MoveSpeed", BindingFlags.NonPublic | BindingFlags.Instance);
                break;
            }
            if (proveedor == null)
                Debug.LogWarning("Dune VR: no encuentro el movimiento continuo del rig; correr no tendrá efecto.");
            Aplicar(velocidadCaminar);
        }

        void Update()
        {
            bool moviendo = EntradaVR.Joystick(XRNode.LeftHand).sqrMagnitude > 0.04f;
            if (!moviendo) Corriendo = false;
            else if (EntradaVR.Pulsado(XRNode.LeftHand, EntradaVR.Boton.ClicJoystick)) Corriendo = !Corriendo;
            Aplicar(Corriendo ? velocidadCorrer : velocidadCaminar);
        }

        static bool EsDeTipo(Type t, string nombre)
        {
            for (; t != null; t = t.BaseType) if (t.Name.Contains(nombre)) return true;
            return false;
        }

        void Aplicar(float v)
        {
            if (proveedor == null) return;
            try
            {
                if (propiedad != null && propiedad.CanWrite) propiedad.SetValue(proveedor, v);
                else if (campo != null) campo.SetValue(proveedor, v);
            }
            catch (Exception) { proveedor = null; }
        }
    }
}
