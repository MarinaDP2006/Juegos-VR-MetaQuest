using System;
using System.Collections.Generic;
using System.IO;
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
        public int especia;
        public List<string> objetivosCompletados = new List<string>();
        public List<string> equipamiento = new List<string> { "Cuchillo crys" };
        public string fechaGuardado;
    }

    /// <summary>
    /// Guardado único: automático al completar objetivos y manual desde la consola de la base.
    /// Se guarda en JSON en Application.persistentDataPath.
    /// </summary>
    [DefaultExecutionOrder(-90)]
    public class GestorPartida : MonoBehaviour
    {
        public static GestorPartida Instancia { get; private set; }

        public DatosPartida Datos { get; private set; } = new DatosPartida();

        /// <summary>Último aviso para la muñeca ("Partida guardada", etc.).</summary>
        public string Aviso { get; private set; } = "";
        public float TiempoAviso { get; private set; } = -100f;

        public event Action CambioEquipamiento;

        string Ruta => Path.Combine(Application.persistentDataPath, "dune_partida.json");

        void Awake()
        {
            Instancia = this;
            Cargar();
        }

        public void Cargar()
        {
            try
            {
                if (File.Exists(Ruta))
                {
                    var leidos = JsonUtility.FromJson<DatosPartida>(File.ReadAllText(Ruta));
                    if (leidos != null) Datos = leidos;
                }
            }
            catch (Exception e)
            {
                Debug.LogWarning("Dune VR: no se pudo leer la partida guardada (" + e.Message + "). Empiezo una nueva.");
                Datos = new DatosPartida();
            }
        }

        public void Guardar(bool automatico)
        {
            Datos.fechaGuardado = DateTime.Now.ToString("yyyy-MM-dd HH:mm");
            try
            {
                File.WriteAllText(Ruta, JsonUtility.ToJson(Datos, true));
                Avisar(automatico ? "Guardado automático" : "Partida guardada");
            }
            catch (Exception e)
            {
                Debug.LogError("Dune VR: no se pudo guardar la partida: " + e.Message);
                Avisar("No se pudo guardar");
            }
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
