using System.Collections.Generic;
using UnityEngine;

namespace KitComun
{
    /// <summary>
    /// Kit común · Mallas generadas por código para robots, manos y vestuario.
    /// Formas suaves de pocos polígonos (tornos, cápsulas, cajas biseladas) pensadas para Quest:
    /// se ven bien de cerca en VR y no necesitan modelos 3D externos.
    /// Todas las mallas se generan en el espacio local de la pieza; MallaArticulada las coloca en su hueso.
    /// </summary>
    public static class GeneradorMallas
    {
        /// <summary>
        /// Superficie de revolución alrededor del eje Y. <paramref name="perfil"/> son puntos (radio, altura) de abajo arriba.
        /// <paramref name="desde"/> y <paramref name="hasta"/> son grados (0 = +Z, delante): sirven para capas y capuchas abiertas.
        /// <paramref name="escalaZ"/> aplana el torno (torsos, cabezas). Con <paramref name="dobleCara"/> se ve por dentro.
        /// </summary>
        public static Mesh Torno(IList<Vector2> perfil, int lados = 14, float desde = 0f, float hasta = 360f, float escalaZ = 1f, bool tapar = true, bool dobleCara = false)
        {
            bool cerrado = Mathf.Approximately(hasta - desde, 360f);
            int columnas = lados + 1;
            var v = new List<Vector3>();
            var uv = new List<Vector2>();
            var t = new List<int>();
            for (int j = 0; j < perfil.Count; j++)
            {
                for (int i = 0; i < columnas; i++)
                {
                    float a = Mathf.Deg2Rad * Mathf.Lerp(desde, hasta, i / (float)lados);
                    float r = perfil[j].x;
                    v.Add(new Vector3(Mathf.Sin(a) * r, perfil[j].y, Mathf.Cos(a) * r * escalaZ));
                    uv.Add(new Vector2(i / (float)lados, j / (float)(perfil.Count - 1)));
                }
            }
            for (int j = 0; j < perfil.Count - 1; j++)
                for (int i = 0; i < lados; i++)
                {
                    int a = j * columnas + i, b = a + 1, c = a + columnas, d = c + 1;
                    t.AddRange(new[] { a, b, c, b, d, c });
                }
            if (tapar && cerrado)
            {
                Tapa(v, uv, t, perfil[0].y, 0, columnas, lados, false);
                Tapa(v, uv, t, perfil[perfil.Count - 1].y, (perfil.Count - 1) * columnas, columnas, lados, true);
            }
            return Crear("Torno", v, uv, t, dobleCara);
        }

        static void Tapa(List<Vector3> v, List<Vector2> uv, List<int> t, float y, int inicio, int columnas, int lados, bool arriba)
        {
            int centro = v.Count;
            v.Add(new Vector3(0f, y, 0f));
            uv.Add(new Vector2(0.5f, arriba ? 1f : 0f));
            for (int i = 0; i < lados; i++)
            {
                int a = inicio + i, b = inicio + i + 1;
                if (arriba) t.AddRange(new[] { centro, a, b });
                else t.AddRange(new[] { centro, b, a });
            }
        }

        /// <summary>Tubo cónico redondeado a lo largo de -Y (de 0 a -largo): brazos, piernas, dedos.</summary>
        public static Mesh Segmento(float radioArriba, float radioAbajo, float largo, int lados = 10)
        {
            var p = new List<Vector2>();
            const int pasos = 3;
            // casquete inferior
            for (int k = 0; k <= pasos; k++)
            {
                float a = Mathf.PI * 0.5f * k / pasos;
                p.Add(new Vector2(Mathf.Sin(a) * radioAbajo, -largo - Mathf.Cos(a) * radioAbajo * 0.6f));
            }
            // casquete superior
            for (int k = pasos; k >= 0; k--)
            {
                float a = Mathf.PI * 0.5f * k / pasos;
                p.Add(new Vector2(Mathf.Sin(a) * radioArriba, Mathf.Cos(a) * radioArriba * 0.6f));
            }
            return Torno(p, lados, tapar: false);
        }

        public static Mesh Esfera(float radio, int lados = 12, float escalaY = 1f, float escalaZ = 1f)
        {
            var p = new List<Vector2>();
            int anillos = Mathf.Max(4, lados / 2);
            for (int k = 0; k <= anillos; k++)
            {
                float a = Mathf.PI * k / anillos;
                p.Add(new Vector2(Mathf.Sin(a) * radio, -Mathf.Cos(a) * radio * escalaY));
            }
            return Torno(p, lados, escalaZ: escalaZ, tapar: false);
        }

        /// <summary>Anillo grueso alrededor del eje Y (cinturones, nervaduras del destiltraje, bufandas).</summary>
        public static Mesh Anillo(float radio, float grosor, float alto, float escalaZ = 1f, int lados = 16)
        {
            var p = new List<Vector2>
            {
                new Vector2(radio, -alto / 2f),
                new Vector2(radio + grosor, -alto / 2f + grosor * 0.5f),
                new Vector2(radio + grosor, alto / 2f - grosor * 0.5f),
                new Vector2(radio, alto / 2f),
            };
            return Torno(p, lados, escalaZ: escalaZ, tapar: false, dobleCara: true);
        }

        /// <summary>Caja con aristas biseladas, centrada en el origen. Placas de armadura, pies, palmas, visores.</summary>
        public static Mesh CajaBiselada(Vector3 tam, float bisel)
        {
            bisel = Mathf.Min(bisel, Mathf.Min(tam.x, Mathf.Min(tam.y, tam.z)) * 0.45f);
            Vector3 h = tam / 2f;
            Vector3 hi = h - Vector3.one * bisel;
            var v = new List<Vector3>();
            var uv = new List<Vector2>();
            var t = new List<int>();
            // 6 caras planas + 12 biseles + 8 esquinas
            void Cara(Vector3 n, Vector3 u, Vector3 w, float du, float dw, float dn)
            {
                int i0 = v.Count;
                v.Add(n * dn - u * du - w * dw);
                v.Add(n * dn + u * du - w * dw);
                v.Add(n * dn + u * du + w * dw);
                v.Add(n * dn - u * du + w * dw);
                uv.Add(new Vector2(0, 0)); uv.Add(new Vector2(1, 0)); uv.Add(new Vector2(1, 1)); uv.Add(new Vector2(0, 1));
                t.AddRange(new[] { i0, i0 + 2, i0 + 1, i0, i0 + 3, i0 + 2 });
            }
            Cara(Vector3.right, Vector3.forward, Vector3.up, hi.z, hi.y, h.x);
            Cara(Vector3.left, Vector3.back, Vector3.up, hi.z, hi.y, h.x);
            Cara(Vector3.up, Vector3.right, Vector3.forward, hi.x, hi.z, h.y);
            Cara(Vector3.down, Vector3.left, Vector3.forward, hi.x, hi.z, h.y);
            Cara(Vector3.forward, Vector3.left, Vector3.up, hi.x, hi.y, h.z);
            Cara(Vector3.back, Vector3.right, Vector3.up, hi.x, hi.y, h.z);

            // biseles de las 12 aristas: un quad que une las dos caras vecinas
            Vector3[] ejes = { Vector3.right, Vector3.up, Vector3.forward };
            for (int e = 0; e < 3; e++)
            {
                Vector3 a = ejes[(e + 1) % 3], b = ejes[(e + 2) % 3], largo = ejes[e];
                float ha = Vector3.Dot(h, a), hb = Vector3.Dot(h, b), hia = Vector3.Dot(hi, a), hib = Vector3.Dot(hi, b), hl = Vector3.Dot(hi, largo);
                for (int sa = -1; sa <= 1; sa += 2)
                    for (int sb = -1; sb <= 1; sb += 2)
                    {
                        Vector3 p1 = a * (sa * ha) + b * (sb * hib);
                        Vector3 p2 = a * (sa * hia) + b * (sb * hb);
                        int i0 = v.Count;
                        v.Add(p1 - largo * hl); v.Add(p1 + largo * hl); v.Add(p2 + largo * hl); v.Add(p2 - largo * hl);
                        uv.Add(Vector2.zero); uv.Add(Vector2.right); uv.Add(Vector2.one); uv.Add(Vector2.up);
                        t.AddRange(new[] { i0, i0 + 2, i0 + 1, i0, i0 + 3, i0 + 2 });
                    }
            }
            // esquinas: un triángulo por esquina
            for (int sx = -1; sx <= 1; sx += 2)
                for (int sy = -1; sy <= 1; sy += 2)
                    for (int sz = -1; sz <= 1; sz += 2)
                    {
                        int i0 = v.Count;
                        v.Add(new Vector3(sx * h.x, sy * hi.y, sz * hi.z));
                        v.Add(new Vector3(sx * hi.x, sy * h.y, sz * hi.z));
                        v.Add(new Vector3(sx * hi.x, sy * hi.y, sz * h.z));
                        uv.Add(Vector2.zero); uv.Add(Vector2.right); uv.Add(Vector2.up);
                        t.AddRange(new[] { i0, i0 + 1, i0 + 2 });
                    }
            // la caja es convexa y está centrada: cada triángulo debe mirar hacia fuera del centro
            for (int i = 0; i < t.Count; i += 3)
            {
                Vector3 a = v[t[i]], b = v[t[i + 1]], c = v[t[i + 2]];
                if (Vector3.Dot(Vector3.Cross(b - a, c - a), a + b + c) < 0f) { int x = t[i + 1]; t[i + 1] = t[i + 2]; t[i + 2] = x; }
            }
            return Crear("Caja biselada", v, uv, t, false);
        }

        static Mesh Crear(string nombre, List<Vector3> v, List<Vector2> uv, List<int> t, bool dobleCara)
        {
            if (dobleCara)
            {
                int n = v.Count, nt = t.Count;
                for (int i = 0; i < n; i++) { v.Add(v[i]); uv.Add(uv[i]); }
                for (int i = 0; i < nt; i += 3) t.AddRange(new[] { t[i] + n, t[i + 2] + n, t[i + 1] + n });
            }
            var m = new Mesh { name = nombre };
            m.SetVertices(v);
            m.SetUVs(0, uv);
            m.SetTriangles(t, 0);
            m.RecalculateNormals();
            m.RecalculateBounds();
            return m;
        }
    }
}
