using System;
using UnityEngine;
using UnityEngine.XR;
using UnityEngine.XR.Interaction.Toolkit;
using UnityEngine.XR.Interaction.Toolkit.Interactables;
using UnityEngine.XR.Interaction.Toolkit.Interactors;

namespace DuneVR
{
    [RequireComponent(typeof(Rigidbody))]
    public class ObjetoAgarrable : MonoBehaviour
    {
        public string nombreObjeto;
        [Range(0f, 1f)] public float indice = 0.8f;
        [Range(0f, 1f)] public float resto = 0.85f;
        [Range(0f, 1f)] public float pulgar = 0.6f;

        XRGrabInteractable agarre;
        KitComun.ManoRobot manoAgarrada;
        IXRInteractor interactorAgarrado;
        XRNode nodoAgarrado;
        bool tieneNodoAgarrado;

        void Awake()
        {
            agarre = GetComponent<XRGrabInteractable>();
            if (agarre == null)
                agarre = gameObject.AddComponent<XRGrabInteractable>();

            agarre.throwOnDetach = true;
            agarre.movementType = XRBaseInteractable.MovementType.VelocityTracking;
            agarre.useDynamicAttach = true;
        }

        void OnEnable()
        {
            if (agarre == null) return;
            agarre.selectEntered.AddListener(AlAgarrar);
            agarre.selectExited.AddListener(AlSoltar);
        }

        void OnDisable()
        {
            if (agarre != null)
            {
                agarre.selectEntered.RemoveListener(AlAgarrar);
                agarre.selectExited.RemoveListener(AlSoltar);
            }

            manoAgarrada?.Soltar();
            manoAgarrada = null;
            interactorAgarrado = null;
            tieneNodoAgarrado = false;
        }

        void AlAgarrar(SelectEnterEventArgs args)
        {
            interactorAgarrado = args.interactorObject;
            tieneNodoAgarrado = TryObtenerNodo(interactorAgarrado, out nodoAgarrado);
            manoAgarrada = tieneNodoAgarrado ? BuscarMano(nodoAgarrado) : null;
            manoAgarrada?.Forzar(indice, resto, pulgar);
            Vibrar(interactorAgarrado, tieneNodoAgarrado, nodoAgarrado, 0.3f, 0.06f);
        }

        void AlSoltar(SelectExitEventArgs args)
        {
            if (interactorAgarrado != args.interactorObject) return;

            manoAgarrada?.Soltar();
            manoAgarrada = null;
            interactorAgarrado = null;
            tieneNodoAgarrado = false;
        }

        void OnCollisionEnter(Collision collision)
        {
            if (interactorAgarrado == null || collision.relativeVelocity.magnitude <= 2f) return;
            Vibrar(interactorAgarrado, tieneNodoAgarrado, nodoAgarrado, 0.15f, 0.025f);
        }

        internal static bool TryObtenerNodo(IXRInteractor interactor, out XRNode nodo)
        {
            nodo = XRNode.LeftHand;
            if (interactor == null || interactor.transform == null) return false;

            Transform t = interactor.transform;
            string nombre = t.name;
            if (nombre.IndexOf("Left", StringComparison.OrdinalIgnoreCase) >= 0
                || (t.parent != null && t.parent.name.IndexOf("Left", StringComparison.OrdinalIgnoreCase) >= 0))
                return true;

            if (nombre.IndexOf("Right", StringComparison.OrdinalIgnoreCase) >= 0
                || (t.parent != null && t.parent.name.IndexOf("Right", StringComparison.OrdinalIgnoreCase) >= 0))
            {
                nodo = XRNode.RightHand;
                return true;
            }

            return false;
        }

        internal static KitComun.ManoRobot BuscarMano(XRNode nodo)
        {
            foreach (var mano in FindObjectsByType<KitComun.ManoRobot>(FindObjectsSortMode.None))
                if (mano.mano == nodo) return mano;
            return null;
        }

        internal static void Vibrar(IXRInteractor interactor, bool tieneNodo, XRNode nodo, float amplitud, float duracion)
        {
            Transform t = interactor != null ? interactor.transform : null;
            var interactorConHapticos = t != null ? t.GetComponent<XRBaseInputInteractor>() : null;
            if (interactorConHapticos == null && t != null)
                interactorConHapticos = t.GetComponentInParent<XRBaseInputInteractor>();

            if (interactorConHapticos != null && interactorConHapticos.SendHapticImpulse(amplitud, duracion))
                return;
            if (!tieneNodo) return;

            InputDevice dispositivo = InputDevices.GetDeviceAtXRNode(nodo);
            if (dispositivo.isValid
                && dispositivo.TryGetHapticCapabilities(out HapticCapabilities capacidades)
                && capacidades.supportsImpulse)
                dispositivo.SendHapticImpulse(0u, amplitud, duracion);
        }
    }
}
