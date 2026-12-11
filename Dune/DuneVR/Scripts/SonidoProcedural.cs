using UnityEngine;

namespace DuneVR
{
    /// <summary>
    /// Sonidos generados por código para el prototipo (viento y retumbo del gusano), hasta que haya
    /// audio original. Se crean una vez al arrancar; son bucles cortos y ligeros.
    /// </summary>
    public static class SonidoProcedural
    {
        const int Frecuencia = 22050;

        /// <summary>Ruido marrón con ráfagas lentas: viento de desierto.</summary>
        public static AudioClip Viento(float segundos = 6f, int semilla = 7)
        {
            int n = Mathf.RoundToInt(segundos * Frecuencia);
            var datos = new float[n + Solape];
            var azar = new System.Random(semilla);
            float marron = 0f;
            for (int i = 0; i < datos.Length; i++)
            {
                float blanco = (float)(azar.NextDouble() * 2.0 - 1.0);
                marron = Mathf.Clamp(marron + blanco * 0.02f, -1f, 1f) * 0.998f;
                float t = (i % n) / (float)n;
                float rafaga = 0.55f + 0.45f * Mathf.Sin(t * Mathf.PI * 2f * 2f) * Mathf.Sin(t * Mathf.PI * 2f * 3f);
                datos[i] = marron * 2.2f * rafaga;
            }
            var clip = AudioClip.Create("Viento", n, 1, Frecuencia, false);
            clip.SetData(Enlazar(datos, n), 0);
            return clip;
        }

        /// <summary>Retumbo grave: el gusano moviéndose bajo la arena.</summary>
        public static AudioClip Retumbo(float segundos = 4f, int semilla = 11)
        {
            int n = Mathf.RoundToInt(segundos * Frecuencia);
            var datos = new float[n + Solape];
            var azar = new System.Random(semilla);
            float grave = 0f;
            for (int i = 0; i < datos.Length; i++)
            {
                float blanco = (float)(azar.NextDouble() * 2.0 - 1.0);
                grave += (blanco - grave) * 0.01f;   // paso bajo muy fuerte
                float t = i / (float)Frecuencia;
                float tono = Mathf.Sin(t * Mathf.PI * 2f * 38f) * 0.25f + Mathf.Sin(t * Mathf.PI * 2f * 52f) * 0.15f;
                datos[i] = Mathf.Clamp(grave * 9f + tono * (0.6f + 0.4f * Mathf.Sin(t * 1.7f)), -1f, 1f);
            }
            var clip = AudioClip.Create("Retumbo", n, 1, Frecuencia, false);
            clip.SetData(Enlazar(datos, n), 0);
            return clip;
        }

        const int Solape = Frecuencia / 2;

        /// <summary>
        /// Se generan n + Solape muestras y el sobrante se funde con el principio:
        /// la última muestra del bucle va seguida de la que de verdad le tocaba, sin chasquido.
        /// </summary>
        static float[] Enlazar(float[] d, int n)
        {
            var r = new float[n];
            for (int i = 0; i < n; i++)
            {
                if (i < Solape)
                {
                    float k = i / (float)Solape;
                    r[i] = d[i] * k + d[n + i] * (1f - k);
                }
                else r[i] = d[i];
            }
            return r;
        }
    }
}
