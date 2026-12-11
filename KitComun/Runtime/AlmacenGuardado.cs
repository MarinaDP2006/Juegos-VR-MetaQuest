using System;
using System.IO;
using UnityEngine;

namespace KitComun
{
    /// <summary>
    /// Kit común · SistemaGuardado. Solo la infraestructura: leer y escribir UNA partida en JSON.
    /// Cada juego define su clase de datos y decide cuándo y desde dónde se guarda
    /// (Dune: automático + base; Arcane: manual desde Ajustes; HTTYD: automático + manual; Marvel: desde Ajustes).
    /// No impone ranuras ni formato de partida.
    /// </summary>
    public class AlmacenGuardado<T> where T : class, new()
    {
        readonly string ruta;

        /// <param name="archivo">Nombre del archivo, propio de cada juego (p. ej. "dune_partida.json").</param>
        public AlmacenGuardado(string archivo)
        {
            ruta = Path.Combine(Application.persistentDataPath, archivo);
        }

        public bool Existe => File.Exists(ruta);

        /// <summary>Devuelve la partida guardada, o una nueva si no hay o está dañada.</summary>
        public T Cargar()
        {
            try
            {
                if (Existe)
                {
                    var datos = JsonUtility.FromJson<T>(File.ReadAllText(ruta));
                    if (datos != null) return datos;
                }
            }
            catch (Exception e)
            {
                Debug.LogWarning("KitComun: no se pudo leer " + ruta + " (" + e.Message + "). Se empieza una partida nueva.");
            }
            return new T();
        }

        /// <summary>Escribe primero en un temporal y luego lo sustituye: un corte a mitad no deja la partida rota.</summary>
        public bool Guardar(T datos)
        {
            string temporal = ruta + ".tmp";
            try
            {
                File.WriteAllText(temporal, JsonUtility.ToJson(datos, true));
                if (File.Exists(ruta)) File.Delete(ruta);
                File.Move(temporal, ruta);
                return true;
            }
            catch (Exception e)
            {
                Debug.LogError("KitComun: no se pudo guardar en " + ruta + ": " + e.Message);
                return false;
            }
        }

        public void Borrar()
        {
            if (Existe) File.Delete(ruta);
        }
    }
}
