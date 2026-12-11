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
                uniformeAtreides,
                metal,
                false);

            CrearOrnitoptero(
                "Ornithoptero Harkonnen",
                new Vector3(-450f, 0f, 700f),
                Faccion.CasaHarkonnen,
                MatMate("Metal negro Harkonnen", PaletaDune.NegroHarkonnen, 0.18f),
                MatMate("Rojo oscuro Harkonnen", PaletaDune.OjosHarkonnen * new Color(0.28f, 0.28f, 0.28f, 1f), 0.22f),
                true);

            CrearMonturaGusano();
        }

        static void CrearOrnitoptero(string nombre, Vector3 posicion, Faccion faccion,
            Material cuerpo, Material metal, bool oscuroYAnguloso)
        {
            posicion.y = AlturaMundo(posicion.x, posicion.z);
            var raizVehiculo = Grupo(nombre);
            raizVehiculo.position = posicion;

            var cuerpoGo = Primitivo(PrimitiveType.Sphere, raizVehiculo, "Fuselaje",
                new Vector3(0f, 2.2f, 0f),
                oscuroYAnguloso ? new Vector3(2.7f, 2.1f, 8f) : new Vector3(3.2f, 2.4f, 9f),
                cuerpo);
            var cabina = Primitivo(PrimitiveType.Sphere, raizVehiculo, "Cabina",
                new Vector3(0f, 2.75f, 3.2f),
                oscuroYAnguloso ? new Vector3(2.15f, 1.7f, 3f) : new Vector3(2.4f, 1.8f, 3.2f),
                Mat("Cristal piloto vehiculo", PaletaDune.CristalCabina, 0.1f, 0.15f), true);

            Cilindro(raizVehiculo, "Cola", new Vector3(0f, 2.4f, -6.5f), 0.45f, 5f, metal,
                new Vector3(90f, 0f, 0f));

            var alas = new System.Collections.Generic.List<Transform>();
            for (int lado = -1; lado <= 1; lado += 2)
            {
                for (int par = 0; par < 2; par++)
                {
                    float z = par == 0 ? 1.4f : -1.6f;
                    var ala = Bloque(raizVehiculo, "Ala",
                        new Vector3(lado * (oscuroYAnguloso ? 4.8f : 5.2f), 3.4f, z),
                        oscuroYAnguloso ? new Vector3(7f, 0.07f, 1.2f) : new Vector3(8f, 0.06f, 1.4f),
                        metal, false);
                    ala.transform.localRotation = Quaternion.Euler(
                        oscuroYAnguloso ? 8f : 0f,
                        lado * (par == 0 ? -12f : 10f),
                        lado * (oscuroYAnguloso ? 7f : 4f));
                    alas.Add(ala.transform);
                }
            }

            for (int i = 0; i < 4; i++)
                Cilindro(raizVehiculo, "Pata",
                    new Vector3((i % 2 == 0 ? -1f : 1f) * 1.3f, 0.6f, i < 2 ? 2f : -2f),
                    0.1f, 1.2f, metal);

            var asientoGo = new GameObject("Asiento piloto").transform;
            asientoGo.SetParent(raizVehiculo, false);   // bajo la raíz (escala 1): bajo la cabina, el rig heredaría su escala
            asientoGo.localPosition = new Vector3(0f, 1.7f, 2.6f);

            var vehiculo = raizVehiculo.gameObject.AddComponent<VehiculoOrnitoptero>();
            vehiculo.faccion = faccion;
            vehiculo.asiento = asientoGo;
            vehiculo.alas = alas.ToArray();
        }

        static void CrearMonturaGusano()
        {
            Vector3 punto = new Vector3(60f, 0f, 260f);
            punto.y = AlturaMundo(punto.x, punto.z);
            var gusano = Grupo("Gusano montable");
            gusano.position = punto;

            var piel = MatMate("Piel gusano montable", PaletaDune.Gusano, 0.12f);
            var metal = Mat("Metal garfios gusano", PaletaDune.MetalFuncional, 0.2f, 0.65f);

            var cabeza = Primitivo(PrimitiveType.Sphere, gusano, "Cabeza",
                new Vector3(0f, 1.5f, 7f), new Vector3(4.8f, 3.5f, 5.2f), piel);
            var boca = Primitivo(PrimitiveType.Sphere, gusano, "Boca",
                new Vector3(0f, 1.2f, 9.2f), new Vector3(3.6f, 2.2f, 1.2f),
                MatMate("Boca gusano montable", PaletaDune.GusanoBoca, 0.1f), true);

            var segmentos = new System.Collections.Generic.List<Transform>();
            for (int i = 0; i < 14; i++)
            {
                float z = 3.2f - i * 3.2f;
                float y = i < 2 ? 1.15f : 0.7f;
                var anillo = Primitivo(PrimitiveType.Sphere, gusano, "Segmento gusano " + i,
                    new Vector3(0f, y, z), new Vector3(4f, i < 2 ? 3.2f : 2.8f, 3.4f), piel);
                if (i == 1)
                {
                    anillo.name = "Lomo";
                    anillo.transform.localScale = new Vector3(4.4f, 3.1f, 3.8f);
                }
                segmentos.Add(anillo.transform);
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
