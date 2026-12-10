using UnityEngine;

namespace ArcaneVR
{
    /// <summary>
    /// El ascensor entre Piltover y Zaun. Súbete a la plataforma y espera un segundo y medio:
    /// baja (o sube) llevándote con él. Mueve la plataforma y también el XR Origin, para que no te quedes flotando.
    /// </summary>
    public class Ascensor : MonoBehaviour
    {
        public float alturaArriba = 0f;
        public float alturaAbajo = -30f;
        public float duracion = 9f;
        public Vector2 tamanoPlataforma = new Vector2(4f, 4f);
        public Transform jugador;     // XR Origin; si está vacío se busca solo
        public Transform cabeza;      // cámara; si está vacía se usa Camera.main

        float espera;
        bool moviendo;
        float t;
        float desde, hasta;

        void Start()
        {
            if (cabeza == null && Camera.main != null) cabeza = Camera.main.transform;
            if (jugador == null && cabeza != null)
            {
                // sube por la jerarquía hasta el XR Origin (el objeto raíz del rig)
                jugador = cabeza.root;
            }
        }

        bool JugadorEncima()
        {
            if (cabeza == null) return false;
            Vector3 local = transform.InverseTransformPoint(cabeza.position);
            return Mathf.Abs(local.x) < tamanoPlataforma.x * 0.5f
                && Mathf.Abs(local.z) < tamanoPlataforma.y * 0.5f
                && local.y > 0f && local.y < 2.6f;
        }

        void Update()
        {
            if (!moviendo)
            {
                espera = JugadorEncima() ? espera + Time.deltaTime : 0f;
                if (espera > 1.5f)
                {
                    moviendo = true;
                    t = 0f;
                    desde = transform.position.y;
                    hasta = Mathf.Abs(desde - alturaArriba) < 0.5f ? alturaAbajo : alturaArriba;
                    espera = 0f;
                }
                return;
            }
            t += Time.deltaTime / duracion;
            float y = Mathf.Lerp(desde, hasta, Mathf.SmoothStep(0f, 1f, t));
            float delta = y - transform.position.y;
            transform.position = new Vector3(transform.position.x, y, transform.position.z);
            if (jugador != null && JugadorEncima())
            {
                jugador.position += Vector3.up * delta;
            }
            if (t >= 1f) moviendo = false;
        }
    }
}
