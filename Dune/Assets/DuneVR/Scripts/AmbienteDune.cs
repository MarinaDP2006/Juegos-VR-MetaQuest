using UnityEngine;

namespace DuneVR
{
    /// <summary>
    /// Atmósfera por zonas: niebla, luz ambiente, sol, viento y música de la zona en la que estás
    /// (README, apartados 1 y 10), mezclada con la tormenta si la hay. Las transiciones son suaves.
    /// </summary>
    public class AmbienteDune : MonoBehaviour
    {
        public static AmbienteDune Instancia { get; private set; }

        public Light sol;
        [Header("Mar de dunas (fuera de cualquier zona)")]
        public string nombreDesierto = "Mar de dunas";
        public Color niebla = PaletaDune.Neblina;
        public float densidad = 0.0035f;
        public Color ambiente = PaletaDune.Ambiente;
        public float intensidadSol = 1.35f;
        public float volumenViento = 0.6f;
        public AudioClip musicaDesierto;

        [Header("Tormenta")]
        public float densidadTormenta = 0.07f;

        public string ZonaActual { get; private set; } = "";

        AudioSource viento, musicaA, musicaB;
        bool usandoA = true;
        AudioClip musicaSonando;
        float solActual, vientoActual;

        void Awake() => Instancia = this;

        void Start()
        {
            RenderSettings.fog = true;
            RenderSettings.fogMode = FogMode.Exponential;
            RenderSettings.ambientMode = UnityEngine.Rendering.AmbientMode.Flat;
            viento = Fuente("Viento", true);
            viento.clip = SonidoProcedural.Viento();
            viento.volume = 0f;
            viento.Play();
            musicaA = Fuente("Música A", true);
            musicaB = Fuente("Música B", true);
            solActual = intensidadSol;
        }

        AudioSource Fuente(string n, bool bucle)
        {
            var a = new GameObject(n).AddComponent<AudioSource>();
            a.transform.SetParent(transform, false);
            a.loop = bucle;
            a.spatialBlend = 0f;
            a.playOnAwake = false;
            return a;
        }

        void Update()
        {
            var j = JugadorVR.Instancia;
            if (j == null) return;
            var z = ZonaDune.En(j.Cabeza.position);

            string nombre = z != null ? z.nombre : nombreDesierto;
            if (nombre != ZonaActual)
            {
                ZonaActual = nombre;
                GestorPartida.Instancia?.Avisar(nombre);
            }

            Color nObj = z != null ? z.niebla : niebla;
            float dObj = z != null ? z.densidadNiebla : densidad;
            Color aObj = z != null ? z.ambiente : ambiente;
            float sObj = z != null ? z.intensidadSol : intensidadSol;
            float vObj = z != null ? z.volumenViento : volumenViento;
            AudioClip mObj = z != null ? z.musica : musicaDesierto;

            float tormenta = TormentaArena.Instancia != null ? TormentaArena.Instancia.IntensidadLocal : 0f;
            nObj = Color.Lerp(nObj, PaletaDune.NeblinaTormenta, tormenta);
            dObj = Mathf.Lerp(dObj, densidadTormenta, tormenta);
            sObj *= Mathf.Lerp(1f, 0.45f, tormenta);
            vObj = Mathf.Lerp(vObj, 1f, tormenta);

            float k = 1f - Mathf.Exp(-1.5f * Time.deltaTime);
            RenderSettings.fogColor = Color.Lerp(RenderSettings.fogColor, nObj, k);
            RenderSettings.fogDensity = Mathf.Lerp(RenderSettings.fogDensity, dObj, k);
            RenderSettings.ambientLight = Color.Lerp(RenderSettings.ambientLight, aObj, k);
            solActual = Mathf.Lerp(solActual, sObj, k);
            if (sol != null) sol.intensity = solActual;
            vientoActual = Mathf.Lerp(vientoActual, vObj, k);
            viento.volume = vientoActual;

            Musica(mObj);
        }

        void Musica(AudioClip clip)
        {
            if (clip != musicaSonando)
            {
                musicaSonando = clip;
                usandoA = !usandoA;
                var entra = usandoA ? musicaA : musicaB;
                entra.clip = clip;
                entra.volume = 0f;
                if (clip != null) entra.Play();
            }
            var sube = usandoA ? musicaA : musicaB;
            var baja = usandoA ? musicaB : musicaA;
            sube.volume = Mathf.MoveTowards(sube.volume, sube.clip != null ? 0.5f : 0f, Time.deltaTime * 0.25f);
            baja.volume = Mathf.MoveTowards(baja.volume, 0f, Time.deltaTime * 0.25f);
            if (baja.volume <= 0f && baja.isPlaying) baja.Stop();
        }
    }
}
