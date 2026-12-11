using System.Collections.Generic;
using UnityEngine;

namespace DuneVR
{
    /// <summary>
    /// Volumen de refugio (cueva, saliente rocoso o el propio sietch). Dentro no aprieta el calor
    /// ni la tormenta, y es el punto al que se vuelve si el desierto puede contigo.
    /// </summary>
    [RequireComponent(typeof(BoxCollider))]
    public class Refugio : MonoBehaviour
    {
        public static readonly List<Refugio> Todos = new List<Refugio>();

        public string nombre = "Refugio";
        [Tooltip("Dónde aparece el jugador si vuelve a este refugio.")]
        public Transform puntoDeVuelta;

        BoxCollider caja;

        void Awake()
        {
            caja = GetComponent<BoxCollider>();
            caja.isTrigger = true;
        }

        void OnEnable() => Todos.Add(this);
        void OnDisable() => Todos.Remove(this);

        public bool Contiene(Vector3 punto)
        {
            Vector3 local = transform.InverseTransformPoint(punto) - caja.center;
            Vector3 m = caja.size * 0.5f;
            return Mathf.Abs(local.x) <= m.x && Mathf.Abs(local.y) <= m.y && Mathf.Abs(local.z) <= m.z;
        }

        public Vector3 PuntoDeVuelta => puntoDeVuelta != null ? puntoDeVuelta.position : transform.position;

        public static Refugio En(Vector3 punto)
        {
            foreach (var r in Todos) if (r.Contiene(punto)) return r;
            return null;
        }
    }
}
