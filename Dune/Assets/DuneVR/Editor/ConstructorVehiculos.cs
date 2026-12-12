using UnityEditor;
using UnityEngine;

namespace DuneVR.Herramientas
{
    public static partial class ConstructorDuneVR
    {
        static void Vehiculos()
        {
            CrearOrnitoptero(
                "Ornithoptero Atreides",
                CentroArrakeen + new Vector3(-26f, 0f, -150f),
                Faccion.CasaAtreides,
                MatMate("Aleacion clara de transporte", PaletaDune.ChasisAtreides, 0.28f),
                uniformeAtreides,
                false);

            CrearOrnitoptero(
                "Ornithoptero Harkonnen",
                new Vector3(-450f, 0f, 700f),
                Faccion.CasaHarkonnen,
                MatMate("Metal negro Harkonnen", PaletaDune.NegroHarkonnen, 0.18f),
                MatMate("Acero oscuro Harkonnen", PaletaDune.ArmaduraHarkonnen, 0.3f),
                true);

            CrearMonturaGusano();
        }

        static void CrearOrnitoptero(string nombre, Vector3 posicion, Faccion faccion,
            Material cuerpo, Material metal, bool oscuroYAnguloso)
        {
            posicion.y = AlturaMundo(posicion.x, posicion.z);
            var raizVehiculo = Grupo(nombre);
            raizVehiculo.position = posicion;

            var alas = new System.Collections.Generic.List<Transform>();
            Transform asientoGo = ConstruirModeloOrnitoptero(raizVehiculo, cuerpo, metal, oscuroYAnguloso, alas);

            var vehiculo = raizVehiculo.gameObject.AddComponent<VehiculoOrnitoptero>();
            vehiculo.faccion = faccion;
            vehiculo.asiento = asientoGo;
            vehiculo.alas = alas.ToArray();
        }

        static Transform ConstruirModeloOrnitoptero(Transform raizVehiculo, Material cuerpo, Material metal,
            bool oscuroYAnguloso, System.Collections.Generic.List<Transform> alas)
        {
            Primitivo(PrimitiveType.Sphere, raizVehiculo, "Fuselaje",
                new Vector3(0f, 2.15f, 0f),
                oscuroYAnguloso ? new Vector3(3f, 2.25f, 8.6f) : new Vector3(3.5f, 2.45f, 9.2f),
                cuerpo);
            var lomo = Primitivo(PrimitiveType.Sphere, raizVehiculo, "Lomo blindado",
                new Vector3(0f, 3.05f, -0.3f), new Vector3(3f, 0.9f, 6.4f), metal);
            lomo.GetComponent<Collider>().enabled = false;

            var cristal = Mat("Cristal piloto vehiculo", PaletaDune.CristalCabina, 0.1f, 0.15f);
            for (int lado = -1; lado <= 1; lado += 2)
            {
                var panel = Bloque(raizVehiculo, "Panel de cabina",
                    new Vector3(lado * 0.52f, 2.85f, 3.48f),
                    new Vector3(0.96f, 1.35f, 0.12f), cristal, false);
                panel.transform.localRotation = Quaternion.Euler(0f, lado * -12f, lado * 4f);
            }

            Cilindro(raizVehiculo, "Cola", new Vector3(0f, 2.15f, -6.6f), 0.38f, 5.5f, cuerpo,
                new Vector3(90f, 0f, 0f));
            Bloque(raizVehiculo, "Estabilizador", new Vector3(0f, 2.7f, -9.2f),
                new Vector3(1.7f, 1.3f, 0.16f), metal, false);

            for (int lado = -1; lado <= 1; lado += 2)
                Primitivo(PrimitiveType.Sphere, raizVehiculo, "Gondola de motor",
                    new Vector3(lado * 3.2f, 2.6f, -0.45f), new Vector3(1.15f, 1.15f, 2f), metal, true);

            var mallaAla = MallaDune("Membrana_ala", () => MallasDune.AlaFina(6.5f, 1.45f));
            var materialAla = MaterialMembranaAla();
            float[] posicionesZ = { 2.1f, 0f, -2.1f, -4.2f };
            foreach (float z in posicionesZ)
            {
                for (int lado = -1; lado <= 1; lado += 2)
                {
                    var pivot = new GameObject("Ala").transform;
                    pivot.SetParent(raizVehiculo, false);
                    pivot.localPosition = new Vector3(lado * 0.85f, 3.35f, z);
                    pivot.localScale = new Vector3(lado, 1f, 1f);
                    pivot.localRotation = Quaternion.Euler(0f, lado * (z > 0f ? -5f : 5f), 0f);
                    ObjetoMalla(pivot, "Membrana", mallaAla, materialAla, Vector3.zero);

                    foreach (float fraccion in new[] { 0.32f, 0.68f })
                        Bloque(pivot, "Nervadura", new Vector3(6.5f * fraccion, 0.025f, 0.2f),
                            new Vector3(0.045f, 0.045f, 1.2f - fraccion * 0.2f), metal, false);
                    if (alas != null) alas.Add(pivot);
                }
            }

            for (int i = 0; i < 4; i++)
            {
                float lado = i % 2 == 0 ? -1f : 1f;
                float z = i < 2 ? 2.1f : -2.4f;
                Cilindro(raizVehiculo, "Articulacion del tren",
                    new Vector3(lado * 1.15f, 1.35f, z), 0.11f, 0.72f, metal,
                    new Vector3(0f, 0f, lado * 16f));
                Cilindro(raizVehiculo, "Pata del tren",
                    new Vector3(lado * 1.35f, 0.72f, z), 0.075f, 0.62f, metal,
                    new Vector3(0f, 0f, lado * 8f));
            }

            var asiento = new GameObject("Asiento piloto").transform;
            asiento.SetParent(raizVehiculo, false);
            asiento.localPosition = new Vector3(0f, 1.7f, 2.6f);
            return asiento;
        }

        static Material MaterialMembranaAla()
        {
            const string ruta = CarpetaMat + "/Membrana_ala.mat";
            var material = AssetDatabase.LoadAssetAtPath<Material>(ruta);
            if (material != null) return material;
            material = MatTransparente(ShaderLit, new Color(0.58f, 0.68f, 0.60f, 0.34f), null);
            material.SetInt("_Cull", 0);
            Guardar(material, ruta);
            return material;
        }

        static void CrearMonturaGusano()
        {
            Vector3 punto = new Vector3(60f, 0f, 260f);
            punto.y = AlturaMundo(punto.x, punto.z);
            var gusano = Grupo("Gusano montable");
            gusano.position = punto;

            var piel = MatMate("Piel gusano montable", PaletaDune.Gusano, 0.12f);
            var metal = Mat("Metal garfios gusano", PaletaDune.MetalFuncional, 0.2f, 0.65f);

            Primitivo(PrimitiveType.Sphere, gusano, "Cabeza",
                new Vector3(0f, 1.5f, 7f), new Vector3(4.8f, 3.5f, 5.2f), piel, true);
            Primitivo(PrimitiveType.Sphere, gusano, "Aro de la boca",
                new Vector3(0f, 1.2f, 9.3f), new Vector3(3.6f, 2.6f, 1.15f),
                MatMate("Boca gusano montable", PaletaDune.GusanoBoca, 0.1f), true);
            Primitivo(PrimitiveType.Sphere, gusano, "Garganta",
                new Vector3(0f, 1.2f, 9.92f), new Vector3(2.4f, 1.75f, 0.12f),
                MatMate("Interior boca gusano", new Color(0.20f, 0.12f, 0.09f), 0.08f), true);

            var segmentos = new System.Collections.Generic.List<Transform>();
            var banda = MatMate("Banda de criatura desertica", new Color(0.28f, 0.22f, 0.16f), 0.1f);
            for (int i = 0; i < 12; i++)
            {
                float progreso = i / 11f;
                float diametro = Mathf.Lerp(4.2f, 2.4f, progreso);
                float z = 4f - i * 3.2f;
                float y = Mathf.Lerp(1.15f, 0.8f, progreso);
                var anillo = Primitivo(PrimitiveType.Sphere, gusano, "Segmento gusano " + i,
                    new Vector3(0f, y, z), new Vector3(diametro, diametro * 0.78f, 3.5f), piel, true);
                Primitivo(PrimitiveType.Sphere, anillo.transform, "Banda",
                    new Vector3(0f, 0f, -0.38f), new Vector3(1.025f, 1.025f, 0.32f), banda, true);
                if (i == 1)
                {
                    anillo.name = "Lomo";
                    anillo.transform.localScale = new Vector3(4.4f, 3.4f, 3.8f);
                }
                segmentos.Add(anillo.transform);
            }

            var mallaDiente = MallaDune("Diente_conico",
                () => MallasDune.TroncoCircular(0.18f, 0.025f, 0.42f, 6));
            var marfil = MatMate("Marfil", PaletaDune.GusanoBoca, 0.12f);
            for (int i = 0; i < 10; i++)
            {
                float a = i / 10f * Mathf.PI * 2f;
                var diente = ObjetoMalla(gusano, "Diente", mallaDiente, marfil,
                    new Vector3(Mathf.Cos(a) * 1.3f, 1.2f + Mathf.Sin(a) * 0.85f, 9.86f));
                diente.transform.localRotation = Quaternion.FromToRotation(Vector3.up,
                    new Vector3(-Mathf.Cos(a), -Mathf.Sin(a), -0.1f));
            }

            // el jugador va de pie sobre el lomo, en un punto hijo de la raíz (escala 1), no del anillo escalado
            var lomo = new GameObject("Asiento lomo").transform;
            lomo.SetParent(gusano, false);
            lomo.localPosition = new Vector3(0f, 2.8f, 0f);
            var garfios = new System.Collections.Generic.List<Transform>();
            for (int lado = -1; lado <= 1; lado += 2)
            {
                var garfio = Cilindro(gusano, lado < 0 ? "Garfio izquierdo" : "Garfio derecho",
                    new Vector3(lado * 1.6f, 2.3f, 0f), 0.09f, 2.8f, metal,
                    new Vector3(0f, 0f, lado * 28f), false);   // abajo se alcanzan desde la arena; arriba, montado
                garfios.Add(garfio.transform);
            }

            var polvo = Particulas(gusano, "Polvo", gusano.position);
            var pm = polvo.main;
            pm.startLifetime = new ParticleSystem.MinMaxCurve(2f, 4f);
            pm.startSpeed = new ParticleSystem.MinMaxCurve(0.8f, 3f);
            pm.startSize = new ParticleSystem.MinMaxCurve(2f, 5f);
            pm.startColor = new Color(PaletaDune.Arena.r, PaletaDune.Arena.g, PaletaDune.Arena.b, 0.32f);
            pm.maxParticles = 50;
            var pe = polvo.emission;
            pe.rateOverTime = 0f;

            var montura = gusano.gameObject.AddComponent<MonturaGusano>();
            montura.lomo = lomo;
            montura.garfios = garfios.ToArray();
            montura.segmentos = segmentos.ToArray();
        }
    }
}
