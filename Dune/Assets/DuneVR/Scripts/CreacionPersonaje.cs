using System.Collections.Generic;
using KitComun;
using TMPro;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace DuneVR
{
    /// <summary>
    /// Sala de creación de personaje (README, apartado 3), en VR y en 3D: el robot del jugador está delante, en una
    /// peana que gira, y a los lados hay paneles con botones que se tocan con la mano. Facción y ocupación,
    /// silueta, cuerpo, rostro, pelo, color de pelo y edad. Sin voz ni micrófono.
    /// «Empezar» guarda con el almacén del kit común y carga Arrakis en la base de la facción.
    /// Si ya hay partida, «Continuar» la carga tal cual.
    /// </summary>
    public class CreacionPersonaje : MonoBehaviour
    {
        public RobotHumanoide vistaPrevia;
        public Transform peana;
        public TMP_Text resumen;
        public string escenaJuego = "DuneVR_Prototipo";
        public BotonVR empezar, continuar;

        /// <summary>Filas de opciones: el constructor crea los botones; aquí se sabe cuál está elegido.</summary>
        [System.Serializable]
        public class Fila { public string nombre; public BotonVR[] botones; }
        public Fila[] filas = new Fila[0];

        public DatosPartida Datos { get; private set; }
        Vestuario vestuario;

        public static readonly string[] Nombres = { "Facción", "Ocupación", "Silueta", "Cuerpo", "Rostro", "Pelo", "Color de pelo", "Edad" };

        void Start()
        {
            var guardada = GestorPartida.Almacen.Existe ? GestorPartida.Almacen.Cargar() : null;
            Datos = guardada != null && guardada.personaje != null && guardada.personaje.creado ? guardada : new DatosPartida();
            if (empezar != null) empezar.alPulsar = Empezar;
            if (continuar != null)
            {
                continuar.alPulsar = Continuar;
                continuar.gameObject.SetActive(guardada != null && guardada.personaje != null && guardada.personaje.creado);
            }
            for (int f = 0; f < filas.Length; f++)
                for (int i = 0; i < filas[f].botones.Length; i++)
                {
                    int ff = f, ii = i;
                    filas[f].botones[i].alPulsar = () => Elegir(ff, ii);
                }
            Refrescar();
        }

        void Update()
        {
            if (peana != null) peana.Rotate(0f, 18f * Time.deltaTime, 0f);
        }

        public int Valor(int fila)
        {
            var p = Datos.personaje;
            switch (fila)
            {
                case 0: return (int)Datos.faccion;
                case 1: return (int)Datos.ocupacion;
                case 2: return p.femenina ? 1 : 0;
                case 3: return p.cuerpo;
                case 4: return p.rostro;
                case 5: return p.pelo;
                case 6: return p.colorPelo;
                default: return p.edad;
            }
        }

        public void Elegir(int fila, int valor)
        {
            var p = Datos.personaje;
            switch (fila)
            {
                case 0: Datos.faccion = (Faccion)valor; break;
                case 1: Datos.ocupacion = (Ocupacion)valor; break;
                case 2: p.femenina = valor == 1; break;
                case 3: p.cuerpo = valor; break;
                case 4: p.rostro = valor; break;
                case 5: p.pelo = valor; break;
                case 6: p.colorPelo = valor; break;
                default: p.edad = valor; break;
            }
            Refrescar();
        }

        void Refrescar()
        {
            vestuario = VestuarioJugador.Crear(Datos.faccion, Datos.ocupacion, Datos.personaje, vestuario);
            if (vistaPrevia != null)
            {
                vistaPrevia.vestuario = vestuario;
                vistaPrevia.Reconstruir();
            }
            for (int f = 0; f < filas.Length; f++)
                for (int i = 0; i < filas[f].botones.Length; i++)
                    filas[f].botones[i].Elegido(i == Valor(f));
            // las manos del jugador también se visten de su facción
            foreach (var m in FindObjectsByType<ManoRobot>())
            {
                VestuarioJugador.ColoresMano(m, Datos.faccion);
                if (m.isActiveAndEnabled) m.Construir();
            }
            if (resumen != null)
                resumen.text = VestuarioJugador.Facciones[(int)Datos.faccion] + " · " + VestuarioJugador.Ocupaciones[(int)Datos.ocupacion] + "\n"
                             + VestuarioJugador.Cuerpos[Datos.personaje.cuerpo] + ", " + VestuarioJugador.Edades[Datos.personaje.edad].ToLowerInvariant();
        }

        /// <summary>Partida nueva con este personaje: se guarda y se va a la base de la facción.</summary>
        public void Empezar()
        {
            var nueva = new DatosPartida { faccion = Datos.faccion, ocupacion = Datos.ocupacion, personaje = Datos.personaje };
            nueva.personaje.creado = true;
            nueva.fechaGuardado = System.DateTime.Now.ToString("yyyy-MM-dd HH:mm");
            GestorPartida.Almacen.Guardar(nueva);
            Ir();
        }

        public void Continuar() => Ir();

        void Ir()
        {
            if (VelaPantalla.Instancia != null) VelaPantalla.Instancia.FundidoCon(() => SceneManager.LoadScene(escenaJuego));
            else SceneManager.LoadScene(escenaJuego);
        }
    }
}
