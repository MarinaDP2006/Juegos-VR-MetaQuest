using UnityEngine;
using UnityEngine.XR;

namespace KitComun
{
    /// <summary>
    /// Kit común · Mano robot del jugador en primera persona, igual en los cuatro juegos.
    /// Pónsela a un objeto que siga la pose del mando (por ejemplo las manos de JugadorVR en Dune o los
    /// controladores del XR Origin). Se genera por código: palma, cinco dedos de tres falanges y la manga del traje.
    ///
    /// Los dedos se mueven con los mandos de Quest, sin hand tracking:
    /// gatillo = índice; empuñadura = corazón, anular y meñique; pulgar apoyado en A/B o el joystick = pulgar bajado.
    /// Así salen solas las poses de puño, apuntar con el índice, pinza y pulgar arriba.
    /// </summary>
    public class ManoRobot : MonoBehaviour
    {
        public XRNode mano = XRNode.RightHand;

        [Header("Colores")]
        public Color chasis = new Color(0.55f, 0.55f, 0.56f);
        public Color juntas = new Color(0.12f, 0.12f, 0.13f);
        public Color luces = new Color(0.3f, 0.6f, 1f);
        public Color manga = new Color(0.2f, 0.18f, 0.16f);
        [Tooltip("Costillas de la manga (destiltraje). Transparente = sin costillas.")]
        public Color nervaduras = new Color(0f, 0f, 0f, 0f);
        public Vestuario.Tejido tejidoManga = Vestuario.Tejido.Tela;

        [Header("Ajuste al mando (afinar en el visor)")]
        [Tooltip("Posición de la muñeca respecto a la pose del mando, para la mano derecha (en la izquierda se refleja X).")]
        public Vector3 desfase = new Vector3(0.03f, -0.01f, -0.075f);
        [Tooltip("Giro extra, en grados, para la mano derecha (en la izquierda se reflejan Y y Z).")]
        public Vector3 giro = Vector3.zero;
        [Range(0f, 1f)] public float curvaturaEnReposo = 0.18f;
        public float suavizado = 14f;

        /// <summary>Valores actuales (0 abierta, 1 cerrada), por si el juego quiere leerlos.</summary>
        public float Indice { get; private set; }
        public float Resto { get; private set; }
        public float Pulgar { get; private set; }

        /// <summary>Si es true, el juego fija la curvatura con <see cref="Forzar"/> (por ejemplo al agarrar un objeto).</summary>
        public bool Forzada { get; private set; }
        float fIndice, fResto, fPulgar;

        Transform raiz;
        readonly Transform[][] dedos = new Transform[5][];
        readonly Quaternion[][] reposo = new Quaternion[5][];
        Mesh mallaFinal;

        public void Forzar(float indice, float resto, float pulgar) { Forzada = true; fIndice = indice; fResto = resto; fPulgar = pulgar; }
        public void Soltar() => Forzada = false;

        void Start() => Construir();

        void OnDestroy()
        {
            if (mallaFinal != null) Destroy(mallaFinal);
        }

        public void Construir()
        {
            if (raiz != null) Destroy(raiz.gameObject);
            float lado = mano == XRNode.LeftHand ? -1f : 1f;
            raiz = new GameObject("Mano robot").transform;
            raiz.SetParent(transform, false);
            raiz.localPosition = new Vector3(desfase.x * lado, desfase.y, desfase.z);
            // la palma del modelo mira hacia -Y; en el mando tiene que mirar hacia dentro (hacia la otra mano)
            raiz.localRotation = Quaternion.Euler(giro.x, giro.y * lado, giro.z * lado) * Quaternion.Euler(0f, 0f, -90f * lado);

            var g = new MallaArticulada();
            var mChasis = MaterialesPersonaje.Obtener(chasis, MaterialesPersonaje.Acabado.Metal);
            var mJuntas = MaterialesPersonaje.Obtener(juntas, MaterialesPersonaje.Acabado.Junta);
            var mLuces = MaterialesPersonaje.Obtener(luces, MaterialesPersonaje.Acabado.Emisivo);
            var mManga = MaterialesPersonaje.Obtener(manga, tejidoManga == Vestuario.Tejido.Tela ? MaterialesPersonaje.Acabado.Tela
                : tejidoManga == Vestuario.Tejido.Cuero ? MaterialesPersonaje.Acabado.Cuero : MaterialesPersonaje.Acabado.MetalMate);
            var temporales = new System.Collections.Generic.List<Mesh>();
            Mesh M(Mesh m) { temporales.Add(m); return m; }
            Quaternion haciaDelante = Quaternion.Euler(-90f, 0f, 0f);   // los segmentos crecen hacia -Y; los dedos, hacia +Z
            Quaternion haciaAtras = Quaternion.Euler(90f, 0f, 0f);

            // muñeca, palma y manga
            g.Agregar(M(GeneradorMallas.Esfera(0.026f, 10)), raiz, mJuntas, Vector3.zero);
            g.Agregar(M(GeneradorMallas.CajaBiselada(new Vector3(0.082f, 0.03f, 0.092f), 0.011f)), raiz, mChasis, new Vector3(0f, 0f, 0.05f));
            g.Agregar(M(GeneradorMallas.CajaBiselada(new Vector3(0.05f, 0.005f, 0.012f), 0.002f)), raiz, mLuces, new Vector3(0f, 0.016f, 0.06f));
            g.Agregar(M(GeneradorMallas.CajaBiselada(new Vector3(0.06f, 0.008f, 0.03f), 0.003f)), raiz, mJuntas, new Vector3(0f, 0.016f, 0.03f));
            g.Agregar(M(GeneradorMallas.Segmento(0.033f, 0.042f, 0.19f, 12)), raiz, mManga, new Vector3(0f, 0f, -0.02f), haciaAtras);
            if (nervaduras.a > 0f)
            {
                var mNerv = MaterialesPersonaje.Obtener(new Color(nervaduras.r, nervaduras.g, nervaduras.b), MaterialesPersonaje.Acabado.Tela);
                var anillo = M(GeneradorMallas.Anillo(1f, 0.08f, 0.16f, 1f, 12));
                for (int i = 0; i < 4; i++)
                {
                    float r = 0.035f + i * 0.0018f;
                    g.Agregar(anillo, raiz, mNerv, new Vector3(0f, 0f, -0.05f - i * 0.04f), haciaAtras, new Vector3(r, 0.06f, r));
                }
            }

            // cuatro dedos: índice junto al pulgar, meñique al otro lado
            float[] xs = { -0.029f, -0.0095f, 0.0095f, 0.028f };
            float[][] largos = { new[] { 0.04f, 0.025f, 0.021f }, new[] { 0.044f, 0.028f, 0.023f }, new[] { 0.041f, 0.026f, 0.021f }, new[] { 0.032f, 0.02f, 0.018f } };
            float[] radios = { 0.0092f, 0.0095f, 0.009f, 0.0078f };
            for (int d = 0; d < 4; d++)
            {
                var falanges = new Transform[3];
                Transform padre = raiz;
                Vector3 pos = new Vector3(xs[d] * lado, 0f, 0.096f - (d == 3 ? 0.006f : 0f));
                for (int k = 0; k < 3; k++)
                {
                    var f = new GameObject("Dedo " + d + " falange " + k).transform;
                    f.SetParent(padre, false);
                    f.localPosition = pos;
                    if (k == 0) f.localRotation = Quaternion.Euler(0f, (d - 1.5f) * 3f * lado, 0f);   // dedos un poco abiertos
                    float r = radios[d] * (1f - k * 0.08f);
                    g.Agregar(M(GeneradorMallas.Esfera(r * 1.12f, 8)), f, mJuntas, Vector3.zero);
                    g.Agregar(M(GeneradorMallas.Segmento(r, r * 0.92f, largos[d][k] - r * 0.4f, 8)), f, mChasis, new Vector3(0f, 0f, r * 0.2f), haciaDelante);
                    if (k == 2) g.Agregar(M(GeneradorMallas.Esfera(r * 0.55f, 6)), f, mLuces, new Vector3(0f, r * 0.55f, largos[d][k] * 0.55f));
                    falanges[k] = f;
                    padre = f;
                    pos = new Vector3(0f, 0f, largos[d][k]);
                }
                dedos[d] = falanges;
            }

            // pulgar: sale del lateral de la palma, apuntando hacia delante y hacia dentro
            {
                var falanges = new Transform[3];
                Transform padre = raiz;
                Vector3 pos = new Vector3(-0.036f * lado, -0.006f, 0.018f);
                float[] lp = { 0.038f, 0.03f, 0.024f };
                for (int k = 0; k < 3; k++)
                {
                    var f = new GameObject("Pulgar falange " + k).transform;
                    f.SetParent(padre, false);
                    f.localPosition = pos;
                    if (k == 0) f.localRotation = Quaternion.Euler(8f, -42f * lado, 0f) * Quaternion.Euler(0f, 0f, 62f * lado);
                    float r = 0.0105f * (1f - k * 0.1f);
                    g.Agregar(M(GeneradorMallas.Esfera(r * 1.15f, 8)), f, mJuntas, Vector3.zero);
                    g.Agregar(M(GeneradorMallas.Segmento(r, r * 0.9f, lp[k] - r * 0.4f, 8)), f, mChasis, new Vector3(0f, 0f, r * 0.2f), haciaDelante);
                    falanges[k] = f;
                    padre = f;
                    pos = new Vector3(0f, 0f, lp[k]);
                }
                dedos[4] = falanges;
            }

            for (int d = 0; d < 5; d++)
            {
                reposo[d] = new Quaternion[3];
                for (int k = 0; k < 3; k++) reposo[d][k] = dedos[d][k].localRotation;
            }

            var smr = g.Construir(raiz, "Malla de la mano");
            smr.shadowCastingMode = UnityEngine.Rendering.ShadowCastingMode.Off;   // las manos no proyectan sombra: ahorra en Quest
            mallaFinal = smr.sharedMesh;
            foreach (var m in temporales) Destroy(m);
        }

        void Update()
        {
            if (raiz == null) return;
            float objI, objR, objP;
            if (Forzada) { objI = fIndice; objR = fResto; objP = fPulgar; }
            else
            {
                objI = Mathf.Max(curvaturaEnReposo, EntradaVR.Gatillo(mano));
                objR = Mathf.Max(curvaturaEnReposo, EntradaVR.Empunadura(mano));
                objP = EntradaVR.PulgarApoyado(mano) ? 1f : curvaturaEnReposo * 0.5f;
            }
            float k = 1f - Mathf.Exp(-suavizado * Time.deltaTime);
            Indice = Mathf.Lerp(Indice, objI, k);
            Resto = Mathf.Lerp(Resto, objR, k);
            Pulgar = Mathf.Lerp(Pulgar, objP, k);

            Curvar(0, Indice);
            Curvar(1, Resto);
            Curvar(2, Resto);
            Curvar(3, Mathf.Clamp01(Resto * 1.05f));
            // pulgar: se dobla hacia la palma
            for (int j = 0; j < 3; j++)
                dedos[4][j].localRotation = reposo[4][j] * Quaternion.Euler(Pulgar * (j == 0 ? 18f : j == 1 ? 38f : 45f), 0f, 0f);
        }

        void Curvar(int d, float c)
        {
            // grados de cada falange con la mano cerrada del todo (puño)
            dedos[d][0].localRotation = reposo[d][0] * Quaternion.Euler(c * 72f, 0f, 0f);
            dedos[d][1].localRotation = reposo[d][1] * Quaternion.Euler(c * 98f, 0f, 0f);
            dedos[d][2].localRotation = reposo[d][2] * Quaternion.Euler(c * 62f, 0f, 0f);
        }
    }
}
