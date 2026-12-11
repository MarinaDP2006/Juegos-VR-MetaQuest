using TMPro;
using UnityEngine;
using UnityEngine.XR;

namespace DuneVR
{
    /// <summary>
    /// Diálogo predeterminado (README, apartado 4): líneas escritas, sin generación libre.
    /// Te acercas, pulsas A y el NPC dice la siguiente línea. Al terminar puede entregarte un objeto
    /// (acción física contextual): aparece delante de ti para que lo cojas.
    /// </summary>
    public class DialogoNPC : MonoBehaviour
    {
        public string nombre = "Habitante";
        [TextArea] public string[] lineas = new string[0];
        public float distancia = 2.2f;
        public TMP_Text bocadillo;
        [Tooltip("Objeto que entrega al acabar la conversación (opcional).")]
        public Arma entrega;

        RutinaNPC rutina;
        int linea = -1;
        bool entregado;

        void Awake() => rutina = GetComponent<RutinaNPC>();

        void Update()
        {
            var j = JugadorVR.Instancia;
            if (j == null || bocadillo == null) return;
            Vector3 d = j.Cabeza.position - transform.position;
            d.y = 0f;
            bool cerca = d.magnitude <= distancia;

            if (rutina != null)
            {
                rutina.Pausada = cerca;
                rutina.MirarA = j.Cabeza;
            }

            if (!cerca)
            {
                linea = -1;
                bocadillo.gameObject.SetActive(false);
                return;
            }

            bocadillo.gameObject.SetActive(true);
            // el bocadillo siempre de cara al jugador
            bocadillo.transform.rotation = Quaternion.LookRotation(bocadillo.transform.position - j.Cabeza.position);

            if (EntradaVR.Pulsado(XRNode.RightHand, EntradaVR.Boton.Primario))
            {
                linea++;
                if (linea >= lineas.Length)
                {
                    if (entrega != null && !entregado) Entregar(j);
                    linea = -1;
                }
            }

            bocadillo.text = linea < 0 || lineas.Length == 0
                ? nombre + "\n<size=60>A: hablar</size>"
                : nombre + "\n" + Envolver(lineas[linea], 34) + "\n<size=60>A: seguir</size>";
        }

        void Entregar(JugadorVR j)
        {
            entregado = true;
            Vector3 delante = j.Cabeza.position + Vector3.ProjectOnPlane(j.Cabeza.forward, Vector3.up).normalized * 0.45f + Vector3.down * 0.35f;
            entrega.Aparecer(delante, Quaternion.LookRotation(j.Cabeza.right));
            GestorPartida.Instancia?.Avisar(nombre + " te entrega " + entrega.nombre);
        }

        static string Envolver(string texto, int ancho)
        {
            var sb = new System.Text.StringBuilder();
            int col = 0;
            foreach (var palabra in texto.Split(' '))
            {
                if (col > 0 && col + palabra.Length > ancho) { sb.Append('\n'); col = 0; }
                else if (col > 0) { sb.Append(' '); col++; }
                sb.Append(palabra);
                col += palabra.Length;
            }
            return sb.ToString();
        }
    }
}
