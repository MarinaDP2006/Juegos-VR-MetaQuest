using UnityEngine;
using UnityEngine.XR;
using UnityEngine.XR.Interaction.Toolkit;
using UnityEngine.XR.Interaction.Toolkit.Interactables;
using UnityEngine.XR.Interaction.Toolkit.Interactors;

namespace DuneVR
{
    public class EscudoHoltzman : MonoBehaviour
    {
        public bool Activo { get; private set; }

        XRGrabInteractable agarre;
        IXRInteractor interactor;
        XRNode nodo = XRNode.LeftHand;
        bool tieneNodo;
        KitComun.ManoRobot manoAgarrada;
        Camera camaraJugador;
        Transform burbuja;
        Collider colisionBurbuja;
        float terminaEn, recargaHasta;
        bool puesto, agarrado;

        void Awake()
        {
            agarre = GetComponent<XRGrabInteractable>();
            if (agarre == null) agarre = gameObject.AddComponent<XRGrabInteractable>();
            agarre.throwOnDetach = true;
            agarre.movementType = XRBaseInteractable.MovementType.VelocityTracking;
            agarre.useDynamicAttach = true;
            camaraJugador = Camera.main;
            if (burbuja == null)
            {
                var b = transform.Find("Burbuja Holtzman");
                if (b != null) ColocarBurbuja(b);
            }
        }

        void OnEnable()
        {
            agarre.selectEntered.AddListener(AlAgarrar);
            agarre.selectExited.AddListener(AlSoltar);
            agarre.activated.AddListener(AlActivarEnMano);
        }

        void OnDisable()
        {
            agarre.selectEntered.RemoveListener(AlAgarrar);
            agarre.selectExited.RemoveListener(AlSoltar);
            agarre.activated.RemoveListener(AlActivarEnMano);
            manoAgarrada?.Soltar();
            manoAgarrada = null;
            interactor = null;
            tieneNodo = false;
        }

        void AlAgarrar(SelectEnterEventArgs args)
        {
            agarrado = true;
            puesto = false;
            transform.SetParent(null, true);
            interactor = args.interactorObject;
            tieneNodo = ObjetoAgarrable.TryObtenerNodo(interactor, out nodo);
            manoAgarrada = tieneNodo ? ObjetoAgarrable.BuscarMano(nodo) : null;
            manoAgarrada?.Forzar(0.65f, 0.85f, 0.6f);
            ObjetoAgarrable.Vibrar(interactor, tieneNodo, nodo, 0.25f, 0.05f);
        }

        void AlSoltar(SelectExitEventArgs args)
        {
            if (interactor == args.interactorObject)
            {
                manoAgarrada?.Soltar();
                manoAgarrada = null;
                interactor = null;
                tieneNodo = false;
            }
            agarrado = false;

            if (camaraJugador == null) camaraJugador = Camera.main;
            if (camaraJugador != null
                && Vector3.Distance(transform.position, camaraJugador.transform.position) < 1.1f)
            {
                PonerEnCintura();
            }
            else
            {
                puesto = false;
                var rb = GetComponent<Rigidbody>();
                if (rb != null) { rb.isKinematic = false; rb.useGravity = true; }
            }
        }

        void AlActivarEnMano(ActivateEventArgs args)
        {
            if (IntentarActivar())
                ObjetoAgarrable.Vibrar(interactor, tieneNodo, nodo, 0.45f, 0.08f);
        }

        void PonerEnCintura()
        {
            puesto = true;
            transform.SetParent(null, true);
            var rb = GetComponent<Rigidbody>();
            if (rb != null) { rb.isKinematic = true; rb.useGravity = false; }
            GestorPartida.Instancia?.Avisar("Escudo Holtzman en la cintura (B para activar).");
        }

        void Update()
        {
            if (puesto && !agarrado && !EnVehiculo() && EntradaVR.Pulsado(XRNode.RightHand, EntradaVR.Boton.Secundario))
            {
                if (IntentarActivar())
                    EntradaVR.VibrarAmbas(0.35f, 0.07f);
            }
            if (Activo && Time.time >= terminaEn)
                EstablecerActivo(false);
        }

        static bool EnVehiculo()
        {
            foreach (var o in FindObjectsByType<VehiculoOrnitoptero>(FindObjectsSortMode.None))
                if (o.Pilotado) return true;
            foreach (var g in FindObjectsByType<MonturaGusano>(FindObjectsSortMode.None))
                if (g.Montado) return true;
            return false;
        }

        void LateUpdate()
        {
            if (!puesto || agarrado) return;
            if (camaraJugador == null) camaraJugador = Camera.main;
            if (camaraJugador == null) return;

            Transform cam = camaraJugador.transform;
            transform.SetPositionAndRotation(
                cam.position + Vector3.down * 0.55f,
                Quaternion.Euler(0f, cam.eulerAngles.y, 0f));
        }

        bool IntentarActivar()
        {
            if (Activo || Time.time < recargaHasta) return false;
            terminaEn = Time.time + 8f;
            recargaHasta = Time.time + 14f;
            EstablecerActivo(true);
            return true;
        }

        void EstablecerActivo(bool estado)
        {
            Activo = estado;
            if (burbuja != null) burbuja.gameObject.SetActive(estado);
            if (colisionBurbuja != null) colisionBurbuja.enabled = estado;
        }

        public bool Detiene(float velocidadDelGolpe) => Activo && velocidadDelGolpe > 3f;

        public void ColocarBurbuja(Transform nuevaBurbuja)
        {
            burbuja = nuevaBurbuja;
            if (burbuja == null) return;
            colisionBurbuja = burbuja.GetComponent<Collider>();
            if (colisionBurbuja != null) colisionBurbuja.enabled = Activo;
        }
    }
}
