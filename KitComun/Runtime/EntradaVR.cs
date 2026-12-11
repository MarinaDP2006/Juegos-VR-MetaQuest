using System.Collections.Generic;
using UnityEngine;
using UnityEngine.XR;

namespace KitComun
{
    /// <summary>
    /// Kit común · ConfiguracionXR. Lectura de los mandos de Meta Quest con la API XR del motor (no depende de ningún paquete).
    /// Botones: A/B en el mando derecho, X/Y en el izquierdo, gatillo, empuñadura y clic del joystick.
    /// </summary>
    public static class EntradaVR
    {
        public enum Boton { Primario, Secundario, Gatillo, Empunadura, ClicJoystick }

        static readonly Dictionary<(XRNode, Boton), bool> anterior = new Dictionary<(XRNode, Boton), bool>();
        static readonly Dictionary<(XRNode, Boton), int> frameLeido = new Dictionary<(XRNode, Boton), int>();
        static readonly Dictionary<(XRNode, Boton), bool> pulsadoEsteFrame = new Dictionary<(XRNode, Boton), bool>();

        static InputDevice Mando(XRNode mano) => InputDevices.GetDeviceAtXRNode(mano);

        public static bool Mantenido(XRNode mano, Boton b)
        {
            var d = Mando(mano);
            if (!d.isValid) return false;
            bool v;
            switch (b)
            {
                case Boton.Primario: return d.TryGetFeatureValue(CommonUsages.primaryButton, out v) && v;
                case Boton.Secundario: return d.TryGetFeatureValue(CommonUsages.secondaryButton, out v) && v;
                case Boton.Gatillo: return d.TryGetFeatureValue(CommonUsages.triggerButton, out v) && v;
                case Boton.Empunadura: return d.TryGetFeatureValue(CommonUsages.gripButton, out v) && v;
                case Boton.ClicJoystick: return d.TryGetFeatureValue(CommonUsages.primary2DAxisClick, out v) && v;
            }
            return false;
        }

        /// <summary>True solo en el frame en que se pulsa. Se puede consultar desde varios scripts en el mismo frame.</summary>
        public static bool Pulsado(XRNode mano, Boton b)
        {
            var clave = (mano, b);
            if (frameLeido.TryGetValue(clave, out int f) && f == Time.frameCount) return pulsadoEsteFrame[clave];
            bool ahora = Mantenido(mano, b);
            anterior.TryGetValue(clave, out bool antes);
            bool flanco = ahora && !antes;
            anterior[clave] = ahora;
            frameLeido[clave] = Time.frameCount;
            pulsadoEsteFrame[clave] = flanco;
            return flanco;
        }

        /// <summary>Cuánto está apretado el gatillo, de 0 a 1.</summary>
        public static float Gatillo(XRNode mano)
        {
            var d = Mando(mano);
            return d.isValid && d.TryGetFeatureValue(CommonUsages.trigger, out float v) ? v : 0f;
        }

        /// <summary>Cuánto está apretada la empuñadura, de 0 a 1.</summary>
        public static float Empunadura(XRNode mano)
        {
            var d = Mando(mano);
            return d.isValid && d.TryGetFeatureValue(CommonUsages.grip, out float v) ? v : 0f;
        }

        /// <summary>True si el pulgar toca A/B (X/Y) o el joystick: los sensores capacitivos de los mandos de Quest.</summary>
        public static bool PulgarApoyado(XRNode mano)
        {
            var d = Mando(mano);
            if (!d.isValid) return false;
            bool v;
            return (d.TryGetFeatureValue(CommonUsages.primaryTouch, out v) && v)
                || (d.TryGetFeatureValue(CommonUsages.secondaryTouch, out v) && v)
                || (d.TryGetFeatureValue(CommonUsages.primary2DAxisTouch, out v) && v);
        }

        public static Vector2 Joystick(XRNode mano)
        {
            var d = Mando(mano);
            return d.isValid && d.TryGetFeatureValue(CommonUsages.primary2DAxis, out Vector2 v) ? v : Vector2.zero;
        }

        /// <summary>Posición y giro del mando en el espacio de seguimiento (el mismo que el de la cámara dentro del rig).</summary>
        public static bool Pose(XRNode mano, out Vector3 pos, out Quaternion rot)
        {
            var d = Mando(mano);
            pos = Vector3.zero;
            rot = Quaternion.identity;
            return d.isValid
                && d.TryGetFeatureValue(CommonUsages.devicePosition, out pos)
                && d.TryGetFeatureValue(CommonUsages.deviceRotation, out rot);
        }

        public static void Vibrar(XRNode mano, float fuerza, float segundos)
        {
            var d = Mando(mano);
            if (d.isValid && d.TryGetHapticCapabilities(out HapticCapabilities c) && c.supportsImpulse)
                d.SendHapticImpulse(0u, Mathf.Clamp01(fuerza), segundos);
        }

        public static void VibrarAmbas(float fuerza, float segundos)
        {
            Vibrar(XRNode.LeftHand, fuerza, segundos);
            Vibrar(XRNode.RightHand, fuerza, segundos);
        }
    }
}
