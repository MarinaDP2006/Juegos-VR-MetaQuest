using System.IO;
using UnityEditor;
using UnityEngine;

namespace DuneVR.Herramientas
{
    public static partial class ConstructorDuneVR
    {
        const string CarpetaMaterialesObjetos = "Assets/DuneVR/Materiales";
        const string NombreRaizObjetos = "Arrakis (prototipo)";

        [MenuItem("Dune VR/Crear objetos sueltos")]
        static void ObjetosSueltos()
        {
            if (raiz == null)
            {
                GameObject escenaRaiz = GameObject.Find(NombreRaizObjetos);
                if (escenaRaiz == null)
                {
                    Debug.LogError("Dune VR: construye primero el prototipo antes de crear los objetos sueltos.");
                    return;
                }
                raiz = escenaRaiz.transform;
            }

            Shader shader = Shader.Find("Universal Render Pipeline/Lit");
            if (shader == null)
            {
                Debug.LogError("Dune VR: no se encuentra el shader Universal Render Pipeline/Lit.");
                return;
            }

            Directory.CreateDirectory(CarpetaMaterialesObjetos);
            Transform anterior = raiz.Find("Objetos sueltos");
            if (anterior != null)
                Undo.DestroyObjectImmediate(anterior.gameObject);

            Material[] materiales =
            {
                CrearMaterialObjeto(shader, "Cantimplora_destiltraje", PaletaDune.TrajeDestilador, 0.35f, 0.35f),
                CrearMaterialObjeto(shader, "Piedra_agarrable", PaletaDune.Roca, 0.12f, 0f),
                CrearMaterialObjeto(shader, "Bolsa_especia", PaletaDune.Especia, 0.2f, 0f),
                CrearMaterialObjeto(shader, "Martillo_gusano", PaletaDune.MetalOxidado, 0.3f, 0.45f),
                CrearMaterialObjeto(shader, "Herramienta_mano", PaletaDune.MetalFuncional, 0.42f, 0.65f),
                CrearMaterialObjeto(shader, "Cristal_especia", PaletaDune.Especia, 0.72f, 0.2f)
            };

            Transform contenedor = new GameObject("Objetos sueltos").transform;
            contenedor.SetParent(raiz, false);
            Undo.RegisterCreatedObjectUndo(contenedor.gameObject, "Crear objetos sueltos");

            Vector3[] sitios =
            {
                new Vector3(-8f, 0f, -18f),
                new Vector3(6f, 0f, -30f),
                CentroArrakeen + new Vector3(-110f, 0f, 36f),
                CentroArrakeen + new Vector3(120f, 0f, 64f),
                new Vector3(-450f, 0f, 790f),
                new Vector3(20f, 0f, 220f)
            };
            Vector3[] desplazamientos =
            {
                new Vector3(-0.34f, 0f, -0.28f),
                new Vector3(0.25f, 0f, -0.32f),
                new Vector3(-0.3f, 0f, 0.2f),
                new Vector3(0.31f, 0f, 0.24f),
                Vector3.zero
            };
            string[] nombres =
            {
                "Cantimplora del destiltraje",
                "Piedra",
                "Bolsa de especia",
                "Martillo para llamar al gusano",
                "Herramienta de mano",
                "Cristal de especia"
            };
            float[] masas = { 0.42f, 0.28f, 0.18f, 0.65f, 0.22f, 0.035f };
            float[] semialturas = { 0.125f, 0.04f, 0.09f, 0.04f, 0.04f, 0.07f };

            int numero = 0;
            for (int grupo = 0; grupo < sitios.Length; grupo++)
            {
                Transform conjunto = new GameObject("Grupo " + (grupo + 1).ToString("00")).transform;
                conjunto.SetParent(contenedor, false);
                conjunto.position = sitios[grupo];

                for (int i = 0; i < desplazamientos.Length; i++)
                {
                    int tipo = numero % nombres.Length;
                    Vector3 desplazamiento = desplazamientos[i];
                    float x = sitios[grupo].x + desplazamiento.x;
                    float z = sitios[grupo].z + desplazamiento.z;
                    float suelo = grupo < 2 ? 0f : AlturaMundo(x, z);
                    Vector3 posicion = new Vector3(x, suelo + semialturas[tipo] + 0.05f, z);
                    GameObject objeto = CrearObjeto(tipo, conjunto, nombres[tipo], materiales[tipo], masas[tipo]);
                    objeto.transform.position = posicion;
                    objeto.transform.rotation = Quaternion.Euler(0f, (grupo * 53f + i * 67f) % 360f, 0f);
                    numero++;
                }
            }

            AssetDatabase.SaveAssets();
            Debug.Log("Dune VR: se han creado 30 objetos agarrables en seis grupos.");
        }

        static Material CrearMaterialObjeto(Shader shader, string nombre, Color color, float suavidad, float metalico)
        {
            string ruta = CarpetaMaterialesObjetos + "/" + nombre + ".mat";
            if (AssetDatabase.LoadAssetAtPath<Material>(ruta) != null)
                AssetDatabase.DeleteAsset(ruta);

            var material = new Material(shader) { name = nombre };
            material.SetColor("_BaseColor", color);
            material.SetFloat("_Smoothness", suavidad);
            if (material.HasProperty("_Metallic"))
                material.SetFloat("_Metallic", metalico);
            AssetDatabase.CreateAsset(material, ruta);
            return material;
        }

        static GameObject CrearObjeto(int tipo, Transform padre, string nombre, Material material, float masa)
        {
            var objeto = new GameObject(nombre);
            objeto.transform.SetParent(padre, false);

            switch (tipo)
            {
                case 0:
                    Pieza(objeto.transform, "Cuerpo", PrimitiveType.Cylinder, Vector3.zero,
                        new Vector3(0.07f, 0.125f, 0.07f), material);
                    break;
                case 1:
                    Pieza(objeto.transform, "Piedra", PrimitiveType.Sphere, Vector3.zero,
                        new Vector3(0.12f, 0.08f, 0.11f), material);
                    break;
                case 2:
                    Pieza(objeto.transform, "Saco", PrimitiveType.Cube, Vector3.zero,
                        Vector3.one * 0.18f, material);
                    break;
                case 3:
                    Pieza(objeto.transform, "Mango", PrimitiveType.Cylinder, new Vector3(-0.02f, 0f, 0f),
                        new Vector3(0.025f, 0.14f, 0.025f), material, Quaternion.Euler(0f, 0f, 90f));
                    Pieza(objeto.transform, "Cabeza", PrimitiveType.Cube, new Vector3(0.12f, 0f, 0f),
                        new Vector3(0.12f, 0.06f, 0.07f), material);
                    break;
                case 4:
                    Pieza(objeto.transform, "Mango", PrimitiveType.Cylinder, new Vector3(-0.015f, 0f, 0f),
                        new Vector3(0.018f, 0.11f, 0.018f), material, Quaternion.Euler(0f, 0f, 90f));
                    Pieza(objeto.transform, "Cabeza", PrimitiveType.Cube, new Vector3(0.1f, 0f, 0f),
                        new Vector3(0.06f, 0.02f, 0.025f), material);
                    Pieza(objeto.transform, "Mordaza superior", PrimitiveType.Cube, new Vector3(0.13f, 0.025f, 0f),
                        new Vector3(0.05f, 0.016f, 0.025f), material, Quaternion.Euler(0f, 0f, 35f));
                    Pieza(objeto.transform, "Mordaza inferior", PrimitiveType.Cube, new Vector3(0.13f, -0.025f, 0f),
                        new Vector3(0.05f, 0.016f, 0.025f), material, Quaternion.Euler(0f, 0f, -35f));
                    break;
                default:
                    Pieza(objeto.transform, "Cristal", PrimitiveType.Cube, Vector3.zero,
                        new Vector3(0.05f, 0.12f, 0.05f), material, Quaternion.Euler(0f, 0f, 45f));
                    break;
            }

            var cuerpoFisico = objeto.AddComponent<Rigidbody>();
            cuerpoFisico.mass = masa;
            cuerpoFisico.interpolation = RigidbodyInterpolation.Interpolate;
            cuerpoFisico.collisionDetectionMode = CollisionDetectionMode.ContinuousDynamic;
            cuerpoFisico.linearDamping = 0.05f;
            cuerpoFisico.angularDamping = 0.08f;

            var agarrable = objeto.AddComponent<DuneVR.ObjetoAgarrable>();
            agarrable.nombreObjeto = nombre;
            return objeto;
        }

        static GameObject Pieza(Transform padre, string nombre, PrimitiveType tipo, Vector3 posicion,
            Vector3 escala, Material material, Quaternion rotacion = default)
        {
            GameObject pieza = GameObject.CreatePrimitive(tipo);
            pieza.name = nombre;
            pieza.transform.SetParent(padre, false);
            pieza.transform.localPosition = posicion;
            pieza.transform.localScale = escala;
            if (rotacion != default)
                pieza.transform.localRotation = rotacion;
            pieza.GetComponent<Renderer>().sharedMaterial = material;
            return pieza;
        }
    }
}
