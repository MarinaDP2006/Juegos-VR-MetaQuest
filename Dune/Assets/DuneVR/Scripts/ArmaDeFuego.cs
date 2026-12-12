using System;
using UnityEngine;
using UnityEngine.XR;
using UnityEngine.XR.Interaction.Toolkit;
using UnityEngine.XR.Interaction.Toolkit.Interactables;
using UnityEngine.XR.Interaction.Toolkit.Interactors;

namespace DuneVR
{
    public class ArmaDeFuego : MonoBehaviour
    {
        public enum TipoArma { Pistola, Laser }
        public TipoArma tipo;
        public float cadenciaPistola = 0.4f;
        public float cadenciaLaser = 0.8f;
        public Material materialRayo;

        XRGrabInteractable agarre;
        IXRInteractor interactor;
        XRNode nodo = XRNode.RightHand;
        bool tieneNodo;
        KitComun.ManoRobot manoAgarrada;
        float siguienteDisparo;
        LineRenderer rayo;
        Material materialRayoRuntime;

        void Awake()
        {
            agarre = GetComponent<XRGrabInteractable>();
            if (agarre == null) agarre = gameObject.AddComponent<XRGrabInteractable>();
            agarre.throwOnDetach = true;
            agarre.movementType = XRBaseInteractable.MovementType.VelocityTracking;
            agarre.useDynamicAttach = true;
        }

        void OnDestroy()
        {
            if (materialRayoRuntime != null) Destroy(materialRayoRuntime);
        }

        void OnEnable()
        {
            agarre.selectEntered.AddListener(AlAgarrar);
            agarre.selectExited.AddListener(AlSoltar);
            agarre.activated.AddListener(Disparar);
            agarre.deactivated.AddListener(AlSoltarGatillo);
        }

        void OnDisable()
        {
            agarre.selectEntered.RemoveListener(AlAgarrar);
            agarre.selectExited.RemoveListener(AlSoltar);
            agarre.activated.RemoveListener(Disparar);
            agarre.deactivated.RemoveListener(AlSoltarGatillo);
            manoAgarrada?.Soltar();
            manoAgarrada = null;
            interactor = null;
            tieneNodo = false;
        }

        void AlAgarrar(SelectEnterEventArgs args)
        {
            interactor = args.interactorObject;
            tieneNodo = ObjetoAgarrable.TryObtenerNodo(interactor, out nodo);
            manoAgarrada = tieneNodo ? ObjetoAgarrable.BuscarMano(nodo) : null;
            manoAgarrada?.Forzar(0.25f, 0.92f, 0.65f);
            ObjetoAgarrable.Vibrar(interactor, tieneNodo, nodo, 0.25f, 0.05f);
        }

        void AlSoltar(SelectExitEventArgs args)
        {
            if (interactor != args.interactorObject) return;
            manoAgarrada?.Soltar();
            manoAgarrada = null;
            interactor = null;
            tieneNodo = false;
        }

        void AlSoltarGatillo(DeactivateEventArgs args)
        {
            if (interactor != null) manoAgarrada?.Forzar(0.25f, 0.92f, 0.65f);
        }

        void Disparar(ActivateEventArgs args)
        {
            if (Time.time < siguienteDisparo) return;
            siguienteDisparo = Time.time + (tipo == TipoArma.Pistola ? cadenciaPistola : cadenciaLaser);
            manoAgarrada?.Forzar(0.95f, 0.92f, 0.65f);
            ObjetoAgarrable.Vibrar(interactor, tieneNodo, nodo, tipo == TipoArma.Pistola ? 0.38f : 0.6f, 0.06f);

            Transform boca = transform.Find("Boca");
            Vector3 origen = boca != null ? boca.position : transform.position + transform.forward * 0.25f;
            Vector3 direccion = (boca != null ? boca.forward : transform.forward).normalized;

            if (tipo == TipoArma.Pistola)
                CrearProyectil(origen, direccion);
            else
                DispararLaser(origen, direccion);
        }

        void CrearProyectil(Vector3 origen, Vector3 direccion)
        {
            var bala = GameObject.CreatePrimitive(PrimitiveType.Sphere);
            bala.name = "Proyectil Atreides";
            bala.transform.position = origen;
            bala.transform.rotation = Quaternion.LookRotation(direccion);
            bala.transform.localScale = Vector3.one * 0.035f;
            bala.layer = 2;
            var rb = bala.AddComponent<Rigidbody>();
            rb.mass = 0.02f;
            rb.useGravity = false;
            rb.collisionDetectionMode = CollisionDetectionMode.ContinuousDynamic;
            rb.linearVelocity = direccion * 35f;
            var col = bala.GetComponent<Collider>();
            if (col != null) col.isTrigger = true;
            var imp = bala.AddComponent<ImpactoProyectil>();
            imp.origenArma = transform;
            imp.direccion = direccion;
            Destroy(bala, 3f);
        }

        void DispararLaser(Vector3 origen, Vector3 direccion)
        {
            Vector3 fin = origen + direccion * 80f;
            var impactos = Physics.RaycastAll(origen, direccion, 80f, ~0, QueryTriggerInteraction.Collide);
            Array.Sort(impactos, (a, b) => a.distance.CompareTo(b.distance));

            Transform raizJugador = JugadorVR.Instancia != null ? JugadorVR.Instancia.Raiz : null;
            foreach (var golpe in impactos)
            {
                Transform t = golpe.collider.transform;
                if (t.IsChildOf(transform) || (raizJugador != null && t.IsChildOf(raizJugador)))
                    continue;

                var escudo = golpe.collider.GetComponentInParent<EscudoHoltzman>();
                if (escudo != null && escudo.Activo)
                {
                    fin = golpe.point;
                    GestorPartida.Instancia?.Avisar("El escudo Holtzman bloqueó el láser.");
                    break;
                }

                var objetivo = golpe.collider.GetComponentInParent<RecibeGolpe>();
                var muneco = golpe.collider.GetComponentInParent<MunecoPractica>();
                if (golpe.collider.isTrigger && objetivo == null && muneco == null)
                    continue;

                fin = golpe.point;
                if (objetivo != null)
                    objetivo.Golpe(golpe.point, direccion, 5f, "Láser Harkonnen");
                else if (muneco != null)
                    muneco.RegistrarGolpe(golpe.point, 12f);
                break;
            }

            if (rayo == null)
            {
                var go = new GameObject("Rayo láser");
                go.transform.SetParent(transform, false);
                rayo = go.AddComponent<LineRenderer>();
                rayo.useWorldSpace = true;
                rayo.positionCount = 2;
                rayo.startWidth = rayo.endWidth = 0.018f;
                if (materialRayo != null)
                    rayo.sharedMaterial = materialRayo;
                else
                {
                    Shader s = Shader.Find("Universal Render Pipeline/Unlit");
                    if (s == null) s = Shader.Find("Sprites/Default");
                    materialRayoRuntime = new Material(s);
                    materialRayoRuntime.SetColor("_BaseColor", new Color(0.25f, 0.1f, 1f, 1f));
                    rayo.sharedMaterial = materialRayoRuntime;
                }
            }
            rayo.gameObject.SetActive(true);
            rayo.SetPosition(0, origen);
            rayo.SetPosition(1, fin);
            CancelInvoke(nameof(ApagarRayo));
            Invoke(nameof(ApagarRayo), 0.08f);
        }

        void ApagarRayo() { if (rayo != null) rayo.gameObject.SetActive(false); }

        class ImpactoProyectil : MonoBehaviour
        {
            public Transform origenArma;
            public Vector3 direccion = Vector3.forward;

            void OnTriggerEnter(Collider otro)
            {
                Transform t = otro.transform;
                if (origenArma != null && t.IsChildOf(origenArma)) return;
                if (JugadorVR.Instancia != null && JugadorVR.Instancia.Raiz != null && t.IsChildOf(JugadorVR.Instancia.Raiz)) return;

                var escudo = otro.GetComponentInParent<EscudoHoltzman>();
                if (escudo != null && escudo.Detiene(35f))
                {
                    Destroy(gameObject);
                    return;
                }

                var objetivo = otro.GetComponentInParent<RecibeGolpe>();
                var muneco = otro.GetComponentInParent<MunecoPractica>();
                if (otro.isTrigger && objetivo == null && muneco == null) return;

                if (objetivo != null)
                    objetivo.Golpe(transform.position, direccion, 6f, "Pistola Atreides");
                else if (muneco != null)
                    muneco.RegistrarGolpe(transform.position, 14f);

                Destroy(gameObject);
            }
        }
    }
}
