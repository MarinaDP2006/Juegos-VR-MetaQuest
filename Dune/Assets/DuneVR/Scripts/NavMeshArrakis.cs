using UnityEngine;
using UnityEngine.AI;

namespace DuneVR
{
    /// <summary>
    /// Carga las mallas de navegación horneadas por el constructor (sietch, bases e instalaciones) para que
    /// los NPC vayan por caminos y rodeen muros y muebles. Horneadas por zonas para no pesar en Quest.
    /// </summary>
    public class NavMeshArrakis : MonoBehaviour
    {
        public NavMeshData[] datos = new NavMeshData[0];
        NavMeshDataInstance[] instancias;

        void OnEnable()
        {
            instancias = new NavMeshDataInstance[datos.Length];
            for (int i = 0; i < datos.Length; i++)
                if (datos[i] != null) instancias[i] = NavMesh.AddNavMeshData(datos[i]);
        }

        void OnDisable()
        {
            if (instancias == null) return;
            foreach (var i in instancias) i.Remove();
        }
    }
}
