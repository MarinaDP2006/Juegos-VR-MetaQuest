using UnityEngine;

namespace DuneVR
{
    /// <summary>
    /// Acceso al jugador: cabeza (cámara del visor), raíz del rig y manos.
    /// Las manos se colocan con la pose de los mandos, así no dependen de cómo se llamen los objetos del rig.
    /// </summary>
    [DefaultExecutionOrder(-100)]
    public class JugadorVR : MonoBehaviour
    {
        public static JugadorVR Instancia { get; private set; }

        public Transform Cabeza { get; private set; }
        public Transform Raiz { get; private set; }
        public Transform ManoIzquierda { get; private set; }
        public Transform ManoDerecha { get; private set; }

        /// <summary>Posición de la cabeza a ras de suelo (bajo los pies).</summary>
        public Vector3 Pies => Raiz != null ? new Vector3(Cabeza.position.x, Raiz.position.y, Cabeza.position.z) : Cabeza.position;

        void Awake()
        {
            Instancia = this;
            Cabeza = Camera.main != null ? Camera.main.transform : transform;
            Raiz = Cabeza.root;
            Transform espacio = Cabeza.parent != null ? Cabeza.parent : Raiz;
            ManoIzquierda = CrearMano("Mano izquierda (pose)", espacio);
            ManoDerecha = CrearMano("Mano derecha (pose)", espacio);
            ManoRobot(ManoIzquierda, UnityEngine.XR.XRNode.LeftHand);
            ManoRobot(ManoDerecha, UnityEngine.XR.XRNode.RightHand);
            OcultarMandos();
        }

        /// <summary>
        /// Manos del kit común, estilo First Hand (referencia de interacción del README): mano articulada que se cierra
        /// con los mandos. En el prototipo lleva la manga nervada del destiltraje Fremen.
        /// </summary>
        static void ManoRobot(Transform pose, UnityEngine.XR.XRNode nodo)
        {
            var m = pose.gameObject.AddComponent<KitComun.ManoRobot>();
            m.mano = nodo;
            m.chasis = PaletaDune.ChasisMano;
            m.juntas = PaletaDune.JuntasMano;
            m.luces = PaletaDune.OjosFremen;
            m.manga = PaletaDune.TrajeDestilador;
            m.nervaduras = PaletaDune.NervadurasTraje;
        }

        /// <summary>
        /// Esconde los modelos de mando del XR Origin: en primera persona solo se ven las manos.
        /// Los interactores (rayos, agarre) siguen funcionando; solo se apagan los renderizadores del modelo del mando.
        /// </summary>
        void OcultarMandos()
        {
            foreach (var r in Raiz.GetComponentsInChildren<Renderer>(true))
            {
                if (r is LineRenderer) continue;
                for (Transform t = r.transform; t != null && t != Raiz; t = t.parent)
                {
                    string n = t.name.ToLowerInvariant();
                    if (n.Contains("controller visual") || n.Contains("controller model") || n.Contains("universalcontroller")
                        || n.Contains("touch controller") || n.Contains("quest controller"))
                    {
                        r.enabled = false;
                        break;
                    }
                }
            }
        }

        static Transform CrearMano(string nombre, Transform padre)
        {
            var t = new GameObject(nombre).transform;
            t.SetParent(padre, false);
            return t;
        }

        void Update()
        {
            Colocar(UnityEngine.XR.XRNode.LeftHand, ManoIzquierda, new Vector3(-0.2f, -0.4f, 0.3f));
            Colocar(UnityEngine.XR.XRNode.RightHand, ManoDerecha, new Vector3(0.2f, -0.4f, 0.3f));
        }

        void Colocar(UnityEngine.XR.XRNode nodo, Transform mano, Vector3 sinMando)
        {
            if (EntradaVR.Pose(nodo, out Vector3 p, out Quaternion r))
            {
                mano.localPosition = p;
                mano.localRotation = r;
            }
            else
            {
                // sin visor (en el editor): manos delante de la cara para poder probar la escena
                mano.position = Cabeza.TransformPoint(sinMando);
                mano.rotation = Cabeza.rotation;
            }
        }

        /// <summary>Lleva al jugador a un punto del suelo sin que el CharacterController lo impida.</summary>
        public void LlevarA(Vector3 puntoSuelo, Vector3? mirarHacia = null)
        {
            var cc = Raiz.GetComponent<CharacterController>();
            bool habia = cc != null && cc.enabled;
            if (habia) cc.enabled = false;

            if (mirarHacia.HasValue)
            {
                Vector3 dir = mirarHacia.Value - puntoSuelo;
                dir.y = 0f;
                Vector3 mira = Cabeza.forward;
                mira.y = 0f;
                if (dir.sqrMagnitude > 0.01f && mira.sqrMagnitude > 0.01f)
                    Raiz.RotateAround(Cabeza.position, Vector3.up, Vector3.SignedAngle(mira, dir, Vector3.up));
            }
            Vector3 desfase = new Vector3(Cabeza.position.x - Raiz.position.x, 0f, Cabeza.position.z - Raiz.position.z);
            Raiz.position = puntoSuelo - desfase;
            Physics.SyncTransforms();

            if (habia) cc.enabled = true;
        }
    }
}
