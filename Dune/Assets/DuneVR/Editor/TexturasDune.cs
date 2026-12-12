using System.IO;
using UnityEditor;
using UnityEngine;

namespace DuneVR.Herramientas
{
    /// <summary>
    /// Texturas procedurales de Arrakis (sin imágenes de terceros): arena con ondulaciones de viento,
    /// arena teñida de especia y roca en estratos, cada una con su mapa de normales.
    /// Se generan en PNG pequeños (256 px, con mipmaps y compresión de Android) para no pesar en Quest.
    /// </summary>
    public static class TexturasDune
    {
        public const string Carpeta = "Assets/DuneVR/Texturas";
        const int N = 256;

        public struct Par { public Texture2D color, normal; }

        public static Par Arena() => Crear("Arena", PaletaDune.Arena, AlturaArena, 0.05f, 2.2f);
        public static Par ArenaEspecia() => Crear("ArenaEspecia", PaletaDune.ArenaZonaEspecia, AlturaArena, 0.08f, 2.2f, true);
        public static Par Roca() => Crear("Roca", PaletaDune.Roca, AlturaRoca, 0.12f, 4f);
        public static Par RocaClara() => Crear("RocaClara", PaletaDune.RocaClara, AlturaRoca, 0.1f, 4f);

        // ondulaciones (ripples) que el viento deja en la arena, algo torcidas, más grano fino
        static float AlturaArena(float u, float v)
        {
            float torcer = Ruido(u, v, 3f) * 0.6f;
            float onda = Mathf.Sin((v * 9f + torcer) * Mathf.PI * 2f);
            onda = Mathf.Pow(0.5f + 0.5f * onda, 1.6f);   // crestas asimétricas
            return onda * 0.75f + Ruido(u, v, 40f) * 0.25f;
        }

        // estratos horizontales erosionados, con grietas
        static float AlturaRoca(float u, float v)
        {
            float capas = Mathf.Repeat(v * 6f + Ruido(u, v, 2f) * 0.8f, 1f);
            float estrato = Mathf.SmoothStep(0f, 1f, capas) * 0.5f;
            float grano = Ruido(u, v, 16f) * 0.35f + Ruido(u, v, 48f) * 0.15f;
            return estrato + grano;
        }

        /// <summary>Ruido de Perlin que se repite sin costuras en el cuadrado 0-1 (f = frecuencia entera).</summary>
        static float Ruido(float u, float v, float f)
        {
            u = Mathf.Repeat(u, 1f); v = Mathf.Repeat(v, 1f);
            float x = u * f + 17.3f, y = v * f + 41.7f;
            float a = Mathf.PerlinNoise(x, y), b = Mathf.PerlinNoise(x - f, y);
            float c = Mathf.PerlinNoise(x, y - f), d = Mathf.PerlinNoise(x - f, y - f);
            return Mathf.Lerp(Mathf.Lerp(a, b, u), Mathf.Lerp(c, d, u), v);
        }

        static Par Crear(string nombre, Color baseColor, System.Func<float, float, float> altura, float variacion, float relieve, bool especia = false)
        {
            Directory.CreateDirectory(Carpeta);
            var h = new float[N, N];
            for (int y = 0; y < N; y++)
                for (int x = 0; x < N; x++)
                    h[y, x] = altura(x / (float)N, y / (float)N);

            var col = new Texture2D(N, N, TextureFormat.RGB24, false);
            var nor = new Texture2D(N, N, TextureFormat.RGB24, false);
            for (int y = 0; y < N; y++)
                for (int x = 0; x < N; x++)
                {
                    float v = h[y, x];
                    Color c = baseColor * (1f - variacion + 2f * variacion * v);
                    if (especia) c = Color.Lerp(c, PaletaDune.Especia, 0.18f * Mathf.Clamp01(Ruido(x / (float)N, y / (float)N, 8f) * 1.6f - 0.3f));
                    c.a = 1f;
                    col.SetPixel(x, y, c);
                    float dx = h[y, (x + 1) % N] - h[y, (x + N - 1) % N];
                    float dy = h[(y + 1) % N, x] - h[(y + N - 1) % N, x];
                    var n = new Vector3(-dx * relieve, -dy * relieve, 1f).normalized;
                    nor.SetPixel(x, y, new Color(n.x * 0.5f + 0.5f, n.y * 0.5f + 0.5f, n.z * 0.5f + 0.5f));
                }
            return new Par
            {
                color = GuardarPng(col, nombre + "_color", false),
                normal = GuardarPng(nor, nombre + "_normal", true),
            };
        }

        static Texture2D GuardarPng(Texture2D t, string nombre, bool normal)
        {
            string ruta = Carpeta + "/" + nombre + ".png";
            File.WriteAllBytes(ruta, t.EncodeToPNG());
            Object.DestroyImmediate(t);
            AssetDatabase.ImportAsset(ruta, ImportAssetOptions.ForceSynchronousImport);
            var imp = (TextureImporter)AssetImporter.GetAtPath(ruta);
            imp.textureType = normal ? TextureImporterType.NormalMap : TextureImporterType.Default;
            imp.sRGBTexture = !normal;
            imp.wrapMode = TextureWrapMode.Repeat;
            imp.mipmapEnabled = true;
            imp.anisoLevel = 4;
            imp.maxTextureSize = N;
            imp.SaveAndReimport();
            return AssetDatabase.LoadAssetAtPath<Texture2D>(ruta);
        }
    }
}
