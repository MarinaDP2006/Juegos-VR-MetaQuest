using System.Collections.Generic;
using System.Text;
using TMPro;
using UnityEngine;
using UnityEngine.XR;

namespace DuneVR
{
    /// <summary>
    /// Dispositivo de la muñeca izquierda (README, apartado 8): estado y equipo.
    /// Se enciende al girar la muñeca hacia la cara, como mirar un reloj; así no tapa la vista.
    ///   Y (mando izquierdo): elegir objeto del equipo.
    ///   X (mando izquierdo): sacarlo; aparece delante de la mano derecha para cogerlo.
    /// Muestra zona, calor, traje, pisadas, especia, objetivo y avisos con los colores de PaletaDune.
    /// </summary>
    public class DispositivoMuneca : MonoBehaviour
    {
        [Tooltip("Armas que se pueden sacar (sus prefabs los crea el constructor).")]
        public Arma[] prefabs = new Arma[0];
        public TMP_Text texto;
        public GameObject panel;
        [Tooltip("Coseno del ángulo entre la cara del dispositivo y la cabeza a partir del cual se enciende.")]
        public float umbralMirada = 0.55f;
        public float segundosAviso = 3f;

        readonly Dictionary<string, Arma> sacadas = new Dictionary<string, Arma>();
        int seleccion;
        GusanoArena gusano;
        ObjetivosPrototipo objetivos;
        readonly StringBuilder sb = new StringBuilder(512);

        void Start()
        {
            gusano = FindAnyObjectByType<GusanoArena>();
            objetivos = FindAnyObjectByType<ObjetivosPrototipo>();
            var j = JugadorVR.Instancia;
            transform.SetParent(j.ManoIzquierda, false);
            // sobre el dorso de la muñeca, con la pantalla hacia arriba
            transform.localPosition = new Vector3(0.0f, 0.035f, -0.07f);
            transform.localRotation = Quaternion.Euler(90f, 0f, 0f) * Quaternion.Euler(0f, 0f, 90f);   // texto a lo largo del antebrazo; ajustar en visor
        }

        List<string> Equipo => GestorPartida.Instancia != null ? GestorPartida.Instancia.Datos.equipamiento : new List<string>();

        void Update()
        {
            var j = JugadorVR.Instancia;
            if (j == null) return;

            // la pantalla mira hacia -Z local (como un Quad); se enciende si apunta a la cabeza
            Vector3 cara = -transform.forward;
            Vector3 haciaCabeza = (j.Cabeza.position - transform.position).normalized;
            bool mirando = Vector3.Dot(cara, haciaCabeza) > umbralMirada;
            if (panel != null) panel.SetActive(mirando);

            var equipo = Equipo;
            if (equipo.Count > 0)
            {
                seleccion = Mathf.Clamp(seleccion, 0, equipo.Count - 1);
                if (EntradaVR.Pulsado(XRNode.LeftHand, EntradaVR.Boton.Secundario))
                {
                    seleccion = (seleccion + 1) % equipo.Count;
                    EntradaVR.Vibrar(XRNode.LeftHand, 0.2f, 0.04f);
                }
                if (EntradaVR.Pulsado(XRNode.LeftHand, EntradaVR.Boton.Primario))
                    Sacar(equipo[seleccion], j);
            }

            if (mirando && texto != null) texto.text = Componer(equipo);
        }

        void Sacar(string objeto, JugadorVR j)
        {
            if (!sacadas.TryGetValue(objeto, out Arma a) || a == null)
            {
                Arma prefab = null;
                foreach (var p in prefabs) if (p != null && p.nombre == objeto) prefab = p;
                if (prefab == null) return;
                a = Instantiate(prefab);
                a.name = objeto;
                sacadas[objeto] = a;
            }
            Vector3 pos = j.ManoDerecha.position + j.ManoDerecha.forward * 0.12f;
            a.Aparecer(pos, j.ManoDerecha.rotation);
            EntradaVR.Vibrar(XRNode.RightHand, 0.3f, 0.06f);
        }

        string Componer(List<string> equipo)
        {
            sb.Length = 0;
            var g = GestorPartida.Instancia;
            string zona = AmbienteDune.Instancia != null ? AmbienteDune.Instancia.ZonaActual : "";
            sb.Append(Color(PaletaDune.TextoHUD, zona.ToUpperInvariant())).Append('\n');

            var calor = ExposicionCalor.Instancia;
            if (calor != null)
            {
                string estado = calor.EnRefugio ? "a cubierto" : calor.AlSol ? "al sol" : "a la sombra";
                Linea("Calor", Barra(calor.Calor), estado, calor.Calor >= calor.avisoDesde);
            }

            var traje = TrajeDestilador.Instancia;
            if (traje != null)
                Linea("Traje", Barra(traje.Integridad), traje.Integridad < 1f ? (traje.Reparando ? "reparando" : "dañado") : "intacto", traje.Integridad < 1f);

            var ruido = RuidoPisadas.Instancia;
            if (ruido != null)
            {
                string suelo = ruido.SobreArena ? (ruido.Regularidad > 0.6f ? "ritmo regular" : "arena") : "roca";
                Linea("Pisadas", Barra(ruido.Atraccion), suelo, ruido.Atraccion > 0.6f);
            }

            if (gusano != null && gusano.EstadoActual != GusanoArena.Estado.Dormido)
                sb.Append(Color(PaletaDune.AlertaHUD, "GUSANO  " + Barra(gusano.Proximidad) + "  sube a la roca")).Append('\n');

            var tormenta = TormentaArena.Instancia;
            if (tormenta != null && tormenta.Activa)
                sb.Append(Color(PaletaDune.AlertaHUD, "TORMENTA  busca refugio")).Append('\n');

            if (g != null) Linea("Especia", g.Datos.especia.ToString(), "", false);

            if (equipo.Count > 0)
                Linea("Equipo", equipo[Mathf.Clamp(seleccion, 0, equipo.Count - 1)], "Y cambia · X saca", false);

            if (objetivos != null && !string.IsNullOrEmpty(objetivos.TextoActual))
                sb.Append(Color(PaletaDune.TextoSecundarioHUD, "Objetivo: ")).Append(Color(PaletaDune.TextoHUD, objetivos.TextoActual)).Append('\n');

            if (g != null && Time.time - g.TiempoAviso < segundosAviso)
                sb.Append(Color(PaletaDune.AlertaHUD, g.Aviso));

            return sb.ToString();
        }

        void Linea(string etiqueta, string valor, string detalle, bool alerta)
        {
            sb.Append(Color(PaletaDune.TextoSecundarioHUD, etiqueta.PadRight(8)))
              .Append(Color(alerta ? PaletaDune.AlertaHUD : PaletaDune.TextoHUD, valor));
            if (!string.IsNullOrEmpty(detalle)) sb.Append("  ").Append(Color(PaletaDune.TextoSecundarioHUD, detalle));
            sb.Append('\n');
        }

        static string Barra(float v)
        {
            int n = Mathf.RoundToInt(Mathf.Clamp01(v) * 8f);
            return new string('■', n) + new string('□', 8 - n);
        }

        static string Color(Color c, string t) => "<color=#" + ColorUtility.ToHtmlStringRGB(c) + ">" + t + "</color>";
    }
}
