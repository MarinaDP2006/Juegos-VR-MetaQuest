using System;
using System.Collections.Generic;
using UnityEngine;

namespace DuneVR
{
    public enum Faccion { Fremen, CasaAtreides, CasaHarkonnen }
    public enum Ocupacion { Explorador, Piloto, Guerrero }

    /// <summary>Datos de la partida. Una sola partida, sin ranuras por facción (README, apartado 9).</summary>
    [Serializable]
    public class DatosPartida
    {
        public Faccion faccion = Faccion.Fremen;
        public Ocupacion ocupacion = Ocupacion.Explorador;
        public Personaje personaje = new Personaje();
        public int especia;
        public List<string> objetivosCompletados = new List<string>();
        public List<string> equipamiento = new List<string> { "Cuchillo crys" };
        public string fechaGuardado;
    }

    /// <summary>
    /// Guardado único: automático al completar objetivos y manual desde la consola de la base.
    /// Usa el almacén JSON del kit común (KitComun.AlmacenGuardado), en Application.persistentDataPath.
    /// </summary>
    [DefaultExecutionOrder(-90)]
    public class GestorPartida : MonoBehaviour
    {
        public const string Archivo = "dune_partida.json";
        static KitComun.AlmacenGuardado<DatosPartida> almacen;
        /// <summary>Se crea al usarlo por primera vez (persistentDataPath no se puede leer al construir componentes).</summary>
        public static KitComun.AlmacenGuardado<DatosPartida> Almacen => almacen ??= new KitComun.AlmacenGuardado<DatosPartida>(Archivo);

        public static GestorPartida Instancia { get; private set; }

        public DatosPartida Datos { get; private set; } = new DatosPartida();

        /// <summary>Último aviso para la muñeca ("Partida guardada", etc.).</summary>
        public string Aviso { get; private set; } = "";
        public float TiempoAviso { get; private set; } = -100f;

        public event Action CambioEquipamiento;

        void Awake()
        {
            Instancia = this;
            Cargar();
        }

        public void Cargar()
        {
            Datos = Almacen.Cargar();
            if (Datos.personaje == null) Datos.personaje = new Personaje();
        }

        public void Guardar(bool automatico)
        {
            Datos.fechaGuardado = DateTime.Now.ToString("yyyy-MM-dd HH:mm");
            Avisar(Almacen.Guardar(Datos) ? (automatico ? "Guardado automático" : "Partida guardada") : "No se pudo guardar");
        }

        public void Avisar(string texto)
        {
            Aviso = texto;
            TiempoAviso = Time.time;
        }

        public bool ObjetivoCompletado(string id) => Datos.objetivosCompletados.Contains(id);

        public void CompletarObjetivo(string id)
        {
            if (ObjetivoCompletado(id)) return;
            Datos.objetivosCompletados.Add(id);
            Guardar(true);
        }

        public void SumarEspecia(int n)
        {
            Datos.especia += n;
            Avisar("Especia +" + n);
        }

        public bool Equipado(string objeto) => Datos.equipamiento.Contains(objeto);

        public void AlternarEquipamiento(string objeto)
        {
            if (Equipado(objeto))
            {
                if (Datos.equipamiento.Count <= 1) { Avisar("Lleva al menos un objeto"); return; }
                Datos.equipamiento.Remove(objeto);
                Avisar(objeto + " fuera");
            }
            else
            {
                Datos.equipamiento.Add(objeto);
                Avisar(objeto + " equipado");
            }
            CambioEquipamiento?.Invoke();
        }
    }
}
