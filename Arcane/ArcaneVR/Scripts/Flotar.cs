using UnityEngine;

namespace ArcaneVR
{
    /// <summary>Sube y baja suavemente, como el núcleo hextech suspendido en su anillo.</summary>
    public class Flotar : MonoBehaviour
    {
        public float altura = 0.12f;
        public float velocidad = 1.2f;
        Vector3 inicio;
        float fase;

        void Start()
        {
            inicio = transform.localPosition;
            fase = Random.value * 10f;
        }

        void Update()
        {
            transform.localPosition = inicio + Vector3.up * Mathf.Sin(Time.time * velocidad + fase) * altura;
        }
    }
}
