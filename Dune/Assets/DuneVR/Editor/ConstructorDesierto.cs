using UnityEngine;

namespace DuneVR.Herramientas
{
    /// <summary>
    /// Desierto profundo entre el sietch y la Muralla Escudo: naves estrelladas medio enterradas tras las tormentas
    /// de Coriolis y una explosión de especia que se ve desde lejos. Todo con primitivas, estático y sin luces.
    /// </summary>
    public static partial class ConstructorDuneVR
    {
        static readonly Vector3 NaveCaida1 = new Vector3(130f, 0f, 600f);
        static readonly Vector3 NaveCaida2 = new Vector3(-660f, 0f, 520f);
        static readonly Vector3 ExplosionEspecia = new Vector3(-90f, 0f, 930f);

        static void DesiertoProfundo()
        {
            NaveEstrellada("Nave estrellada (carguero)", NaveCaida1, 32f, 1f);
            NaveEstrellada("Nave estrellada (fragata)", NaveCaida2, -118f, 0.75f);
            ExplosionDeEspecia(ExplosionEspecia);
            CuencaHagga();
        }

        /// <summary>
        /// Cuenca Hagga (la de la novela): un llano hundido al pie de la Muralla Escudo (el hundimiento lo pone el terreno,
        /// ver llanos). Aquí solo se añaden afloramientos de roca dispersos y bancos de arena dura para que se lea como cuenca.
        /// </summary>
        static void CuencaHagga()
        {
            var g = Grupo("Cuenca Hagga");
            var centro = new Vector3(-80f, 0f, 1180f);
            var dura = MatMate("Arena dura de la cuenca", Color.Lerp(PaletaDune.ArenaZonaEspecia, new Color(0.62f, 0.5f, 0.36f), 0.6f), 0.08f);
            for (int i = 0; i < 9; i++)
            {
                float a = i / 9f * Mathf.PI * 2f + R(-0.2f, 0.2f), d = R(40f, 140f);
                var p = centro + new Vector3(Mathf.Cos(a) * d, 0f, Mathf.Sin(a) * d);
                float alto = R(10f, 26f);
                var r = Roca(g, "Afloramiento", EnSuelo(p) + Vector3.up * (alto / 2f - 1.5f), new Vector3(R(16f, 34f), alto, R(14f, 28f)), i % 3 == 0 ? rocaClara : roca);
                r.transform.rotation = Quaternion.Euler(R(-6f, 6f), R(0f, 360f), R(-6f, 6f));
            }
            for (int i = 0; i < 4; i++)
            {
                var p = centro + new Vector3(R(-110f, 110f), 0f, R(-110f, 90f));
                var banco = Primitivo(PrimitiveType.Cylinder, g, "Banco de arena dura", EnSuelo(p) + Vector3.up * 0.05f,
                    new Vector3(R(25f, 45f), 0.04f, R(18f, 30f)), dura, true);
                banco.transform.rotation = Quaternion.Euler(0f, R(0f, 180f), 0f);
            }
            Estatico(g, 0.006f);
        }

        /// <summary>Casco alargado partido en dos, hundido y ladeado en la arena, con costillas al aire en la rotura.</summary>
        static void NaveEstrellada(string nombre, Vector3 centro, float rumbo, float escala)
        {
            var g = Grupo(nombre);
            g.position = EnSuelo(centro) + Vector3.down * 3f * escala;
            g.rotation = Quaternion.Euler(0f, rumbo, 0f);
            g.localScale = Vector3.one * escala;

            var casco = MatMate("Casco de nave quemado", new Color(0.33f, 0.31f, 0.29f), 0.25f);
            var quemado = MatMate("Chapa calcinada", new Color(0.16f, 0.14f, 0.13f), 0.15f);

            // proa: cuerpo largo y redondeado, ladeado como si hubiera rodado al caer
            var proa = Primitivo(PrimitiveType.Capsule, g, "Proa", new Vector3(0f, 6f, 22f), new Vector3(16f, 24f, 13f), casco);
            proa.transform.localRotation = Quaternion.Euler(84f, 0f, 14f);
            Primitivo(PrimitiveType.Sphere, g, "Puente", new Vector3(2f, 12.5f, 34f), new Vector3(8f, 4f, 9f), quemado, true);

            // popa: el otro trozo, más hundido y girado
            var popa = Primitivo(PrimitiveType.Capsule, g, "Popa", new Vector3(5f, 4f, -26f), new Vector3(15f, 18f, 12f), casco);
            popa.transform.localRotation = Quaternion.Euler(80f, 18f, -22f);
            for (int lado = -1; lado <= 1; lado += 2)
                Cilindro(g, "Tobera", new Vector3(5f + lado * 4.5f, 5f, -42f), 2.6f, 5f, quemado, new Vector3(90f, 18f, 0f));

            // costillas de la rotura entre los dos trozos
            for (int i = 0; i < 5; i++)
            {
                float z = 6f - i * 3.2f;
                var costilla = Bloque(g, "Costilla", new Vector3(1.5f, 7f, z), new Vector3(0.6f, 12f - i * 1.2f, 0.6f), quemado, false);
                costilla.transform.localRotation = Quaternion.Euler(0f, 0f, 18f - i * 9f);
            }

            // aleta clavada y placas sueltas alrededor
            var aleta = Bloque(g, "Aleta", new Vector3(-9f, 7f, 10f), new Vector3(0.8f, 12f, 9f), casco);
            aleta.transform.localRotation = Quaternion.Euler(0f, 12f, -35f);
            for (int i = 0; i < 6; i++)
            {
                var placa = Bloque(g, "Placa suelta", new Vector3(R(-26f, 26f), 2.5f, R(-48f, 44f)),
                    new Vector3(R(3f, 7f), 0.4f, R(2f, 5f)), i % 2 == 0 ? casco : quemado, false);
                placa.transform.localRotation = Quaternion.Euler(R(-30f, 30f), R(0f, 360f), R(-30f, 30f));
            }
            Estatico(g, 0.006f);
        }

        /// <summary>Explosión de especia: mancha naranja en la arena y una columna de polvo especiado que se ve de lejos.</summary>
        static void ExplosionDeEspecia(Vector3 centro)
        {
            var g = Grupo("Explosión de especia");
            g.position = EnSuelo(centro);

            var mancha = Primitivo(PrimitiveType.Cylinder, g, "Arena de especia", new Vector3(0f, 0.08f, 0f), new Vector3(46f, 0.05f, 38f),
                MatMate("Arena de especia viva", Color.Lerp(PaletaDune.ArenaZonaEspecia, PaletaDune.Especia, 0.55f), 0.1f), true);
            Primitivo(PrimitiveType.Sphere, g, "Crater", new Vector3(0f, -1.2f, 0f), new Vector3(14f, 4f, 14f),
                MatMate("Boca de la explosion", new Color(0.42f, 0.2f, 0.08f), 0.08f), true);
            Estatico(g, 0.004f);

            var columna = Particulas(g, "Columna de especia", g.position + Vector3.up * 2f);
            var m = columna.main;
            m.startLifetime = new ParticleSystem.MinMaxCurve(9f, 14f);
            m.startSpeed = new ParticleSystem.MinMaxCurve(7f, 13f);
            m.startSize = new ParticleSystem.MinMaxCurve(22f, 45f);
            m.startColor = new Color(PaletaDune.Especia.r, PaletaDune.Especia.g * 0.85f, PaletaDune.Especia.b * 0.7f, 0.55f);
            m.maxParticles = 80;
            m.gravityModifier = -0.02f;
            m.loop = true;
            m.prewarm = true;   // la columna ya está levantada al llegar, no empieza de cero
            var forma = columna.shape;
            forma.shapeType = ParticleSystemShapeType.Cone;
            forma.angle = 12f;
            forma.radius = 6f;
            forma.rotation = new Vector3(-90f, 0f, 0f);
            var e = columna.emission;
            e.rateOverTime = 7f;
        }
    }
}
