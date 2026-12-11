using System.Collections.Generic;
using UnityEngine;

namespace DuneVR
{
    /// <summary>
    /// Una de las zonas de Arrakis (README, apartado 1). Define su atmósfera y su música.
    /// Fuera de todas las zonas se usa la del mar de dunas que tenga AmbienteDune.
    /// </summary>
    [RequireComponent(typeof(BoxCollider))]
    public class ZonaDune : MonoBehaviour
    {
        public static readonly List<ZonaDune> Todas = new List<ZonaDune>();

        public string nombre = "Zona";
        public Color niebla = PaletaDune.Neblina;
        public float densidadNiebla = 0.004f;
        public Color ambiente = PaletaDune.Ambiente;
        [Range(0f, 1.5f)] public float intensidadSol = 1.3f;
        [Range(0f, 1f)] public float volumenViento = 0.6f;
        [Tooltip("Música ambiental de la zona. Vacío hasta que haya pistas originales.")]
        public AudioClip musica;
        [Tooltip("Las zonas cerradas (como el sietch) quedan protegidas de la tormenta.")]
        public bool cubierta;

        BoxCollider caja;

        void Awake()
        {
            caja = GetComponent<BoxCollider>();
            caja.isTrigger = true;
        }

        void OnEnable() => Todas.Add(this);
        void OnDisable() => Todas.Remove(this);

        public bool Contiene(Vector3 p)
        {
            Vector3 local = transform.InverseTransformPoint(p) - caja.center;
            Vector3 m = caja.size * 0.5f;
            return Mathf.Abs(local.x) <= m.x && Mathf.Abs(local.y) <= m.y && Mathf.Abs(local.z) <= m.z;
        }

        public static ZonaDune En(Vector3 p)
        {
            foreach (var z in Todas) if (z.Contiene(p)) return z;
            return null;
        }
    }
}
