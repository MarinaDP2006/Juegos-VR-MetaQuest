using UnityEngine;

namespace DuneVR.Herramientas
{
    public static class MallasDune
    {
        public static Mesh AlaFina(float envergadura, float cuerda)
        {
            float mediaCuerda = cuerda * 0.5f;
            var vertices = new[]
            {
                new Vector3(0f, 0f, mediaCuerda),
                new Vector3(0f, 0f, -mediaCuerda),
                new Vector3(envergadura, 0f, mediaCuerda * 0.72f + 0.45f),
                new Vector3(envergadura, 0f, -mediaCuerda * 0.72f + 0.45f),
                new Vector3(0f, 0.001f, mediaCuerda),
                new Vector3(0f, 0.001f, -mediaCuerda),
                new Vector3(envergadura, 0.001f, mediaCuerda * 0.72f + 0.45f),
                new Vector3(envergadura, 0.001f, -mediaCuerda * 0.72f + 0.45f),
            };
            var mesh = new Mesh { name = "Ala fina trapezoidal" };
            mesh.vertices = vertices;
            mesh.triangles = new[]
            {
                0, 1, 2, 1, 3, 2,
                4, 6, 5, 5, 6, 7,
            };
            mesh.uv = new[]
            {
                new Vector2(0f, 1f), new Vector2(0f, 0f), new Vector2(1f, 0.85f), new Vector2(1f, 0.15f),
                new Vector2(0f, 1f), new Vector2(1f, 0.85f), new Vector2(0f, 0f), new Vector2(1f, 0.15f),
            };
            mesh.RecalculateNormals();
            mesh.RecalculateBounds();
            return mesh;
        }

        public static Mesh TroncoCircular(float radioBase, float radioSuperior, float altura, int lados)
        {
            lados = Mathf.Max(3, lados);
            var vertices = new Vector3[lados * 4 + 2];
            var uv = new Vector2[vertices.Length];
            var triangulos = new int[lados * 12];

            for (int i = 0; i < lados; i++)
            {
                float t = i / (float)lados * Mathf.PI * 2f;
                float x = Mathf.Cos(t), z = Mathf.Sin(t);
                vertices[i] = new Vector3(x * radioBase, 0f, z * radioBase);
                vertices[lados + i] = new Vector3(x * radioSuperior, altura, z * radioSuperior);
                uv[i] = new Vector2(i / (float)lados, 0f);
                uv[lados + i] = new Vector2(i / (float)lados, 1f);
            }

            int tri = 0;
            for (int i = 0; i < lados; i++)
            {
                int next = (i + 1) % lados;
                triangulos[tri++] = i;
                triangulos[tri++] = lados + i;
                triangulos[tri++] = next;
                triangulos[tri++] = next;
                triangulos[tri++] = lados + i;
                triangulos[tri++] = lados + next;
            }

            int abajoCentro = lados * 2;
            int abajoAnillo = abajoCentro + 1;
            int arribaCentro = abajoAnillo + lados;
            int arribaAnillo = arribaCentro + 1;
            vertices[abajoCentro] = Vector3.zero;
            vertices[arribaCentro] = Vector3.up * altura;
            uv[abajoCentro] = new Vector2(0.5f, 0.5f);
            uv[arribaCentro] = new Vector2(0.5f, 0.5f);
            for (int i = 0; i < lados; i++)
            {
                float t = i / (float)lados * Mathf.PI * 2f;
                float x = Mathf.Cos(t), z = Mathf.Sin(t);
                vertices[abajoAnillo + i] = new Vector3(x * radioBase, 0f, z * radioBase);
                vertices[arribaAnillo + i] = new Vector3(x * radioSuperior, altura, z * radioSuperior);
                uv[abajoAnillo + i] = new Vector2(x * 0.5f + 0.5f, z * 0.5f + 0.5f);
                uv[arribaAnillo + i] = uv[abajoAnillo + i];
            }

            for (int i = 0; i < lados; i++)
            {
                int next = (i + 1) % lados;
                triangulos[tri++] = abajoCentro;
                triangulos[tri++] = abajoAnillo + i;
                triangulos[tri++] = abajoAnillo + next;
                triangulos[tri++] = arribaCentro;
                triangulos[tri++] = arribaAnillo + next;
                triangulos[tri++] = arribaAnillo + i;
            }

            var mesh = new Mesh { name = "Tronco circular" };
            mesh.vertices = vertices;
            mesh.uv = uv;
            mesh.triangles = triangulos;
            mesh.RecalculateNormals();
            mesh.RecalculateBounds();
            return mesh;
        }

        public static Mesh Arco(float radioInterior, float grosor, float profundidad, int segmentos)
        {
            segmentos = Mathf.Max(3, segmentos);
            int verticesPorPaso = 4;
            var vertices = new Vector3[(segmentos + 1) * verticesPorPaso];
            var uv = new Vector2[vertices.Length];
            var triangulos = new int[segmentos * 24 + 12];

            for (int i = 0; i <= segmentos; i++)
            {
                float t = i / (float)segmentos * Mathf.PI;
                float x = Mathf.Cos(t), y = Mathf.Sin(t);
                int v = i * verticesPorPaso;
                vertices[v] = new Vector3(x * radioInterior, y * radioInterior, -profundidad * 0.5f);
                vertices[v + 1] = new Vector3(x * (radioInterior + grosor), y * (radioInterior + grosor), -profundidad * 0.5f);
                vertices[v + 2] = new Vector3(x * radioInterior, y * radioInterior, profundidad * 0.5f);
                vertices[v + 3] = new Vector3(x * (radioInterior + grosor), y * (radioInterior + grosor), profundidad * 0.5f);
                uv[v] = new Vector2(i / (float)segmentos, 0f);
                uv[v + 1] = new Vector2(i / (float)segmentos, 1f);
                uv[v + 2] = uv[v];
                uv[v + 3] = uv[v + 1];
            }

            int tri = 0;
            for (int i = 0; i < segmentos; i++)
            {
                int a = i * verticesPorPaso;
                int b = a + verticesPorPaso;

                triangulos[tri++] = a;
                triangulos[tri++] = b;
                triangulos[tri++] = a + 1;
                triangulos[tri++] = a + 1;
                triangulos[tri++] = b;
                triangulos[tri++] = b + 1;

                triangulos[tri++] = a + 2;
                triangulos[tri++] = a + 3;
                triangulos[tri++] = b + 2;
                triangulos[tri++] = a + 3;
                triangulos[tri++] = b + 3;
                triangulos[tri++] = b + 2;

                triangulos[tri++] = a + 1;
                triangulos[tri++] = b + 1;
                triangulos[tri++] = a + 3;
                triangulos[tri++] = a + 3;
                triangulos[tri++] = b + 1;
                triangulos[tri++] = b + 3;

                triangulos[tri++] = a;
                triangulos[tri++] = a + 2;
                triangulos[tri++] = b;
                triangulos[tri++] = a + 2;
                triangulos[tri++] = b + 2;
                triangulos[tri++] = b;
            }

            int ultimo = segmentos * verticesPorPaso;
            triangulos[tri++] = 0;
            triangulos[tri++] = 1;
            triangulos[tri++] = 2;
            triangulos[tri++] = 1;
            triangulos[tri++] = 3;
            triangulos[tri++] = 2;
            triangulos[tri++] = ultimo;
            triangulos[tri++] = ultimo + 2;
            triangulos[tri++] = ultimo + 1;
            triangulos[tri++] = ultimo + 1;
            triangulos[tri++] = ultimo + 2;
            triangulos[tri++] = ultimo + 3;

            var mesh = new Mesh { name = "Arco de piedra" };
            mesh.vertices = vertices;
            mesh.uv = uv;
            mesh.triangles = triangulos;
            mesh.RecalculateNormals();
            mesh.RecalculateBounds();
            return mesh;
        }
    }
}
