using KitComun;
using UnityEngine;

namespace DuneVR.Herramientas
{
    /// <summary>
    /// Vestuarios de las Casas y de los trabajadores, como robots (decisión de Nina: todos los personajes son robots).
    /// Casa Atreides: uniforme militar verde oliva muy oscuro, sobrio, chasis de acero claro y ojos blancos.
    /// Casa Harkonnen: negro aceitoso, armadura angulosa, chasis pálido (piel blanca, sin pelo) y ojos rojos.
    /// </summary>
    public static partial class VestuariosDune
    {
        static Vestuario Casa(string nombre, float altura, float complexion, bool femenina, Color chasis, Color ojos, string carpeta, params Vestuario.Pieza[] piezas)
        {
            var v = ScriptableObject.CreateInstance<Vestuario>();
            v.name = "Vestuario_" + nombre.Replace(' ', '_');
            v.altura = altura;
            v.complexion = complexion;
            v.siluetaFemenina = femenina;
            v.chasis = chasis;
            v.juntas = PaletaDune.JuntasRobot;
            v.cara = chasis * 0.8f;
            v.cara.a = 1f;
            v.ojos = ojos;
            v.piezas = piezas;
            v.referencias = new[] { "Dune/img/Facciones_Vestuario/" + carpeta + "/" + nombre.Replace(' ', '_') + "/" };
            return v;
        }

        static Vestuario Atreides(string nombre, float altura, float complexion, bool femenina, params Vestuario.Pieza[] extra)
        {
            var basicas = new[]
            {
                P(Vestuario.TipoPieza.Cinturon, PaletaDune.CueroFremen, Vestuario.Tejido.Cuero),
                P(Vestuario.TipoPieza.Botas, PaletaDune.JuntasRobot, Vestuario.Tejido.Cuero),
                Placa(Vestuario.Hueso.Pecho, PaletaDune.UniformeAtreides, new Vector3(0f, 0f, 0.02f), new Vector3(1.05f, 1f, 1.05f), Vestuario.Tejido.Tela),
            };
            return Casa(nombre, altura, complexion, femenina, PaletaDune.ChasisAtreides, PaletaDune.OjosAtreides, "Atreides", Unir(basicas, extra));
        }

        static Vestuario Harkonnen(string nombre, float altura, float complexion, params Vestuario.Pieza[] extra)
        {
            var basicas = new[]
            {
                P(Vestuario.TipoPieza.Cinturon, PaletaDune.NegroHarkonnen, Vestuario.Tejido.Cuero),
                P(Vestuario.TipoPieza.Botas, PaletaDune.NegroHarkonnen, Vestuario.Tejido.Cuero),
            };
            return Casa(nombre, altura, complexion, false, PaletaDune.ChasisHarkonnen, PaletaDune.OjosHarkonnen, "Harkonnen", Unir(basicas, extra));
        }

        static Vestuario.Pieza[] Unir(Vestuario.Pieza[] a, Vestuario.Pieza[] b)
        {
            var r = new Vestuario.Pieza[a.Length + b.Length];
            a.CopyTo(r, 0);
            b.CopyTo(r, a.Length);
            return r;
        }

        static (string, Vestuario)[] Casas()
        {
            var verde = PaletaDune.UniformeAtreides;
            var verdeClaro = PaletaDune.UniformeAtreidesClaro;
            var negro = PaletaDune.NegroHarkonnen;
            var armadura = PaletaDune.ArmaduraHarkonnen;
            return new (string, Vestuario)[]
            {
                // Paul: joven, delgado, pelo oscuro, uniforme Atreides sencillo
                ("Paul Atreides", Atreides("Paul Atreides", 1.72f, 0.92f, false,
                    P(Vestuario.TipoPieza.Pelo, new Color(0.1f, 0.08f, 0.07f), Vestuario.Tejido.Tela, 0.08f),
                    P(Vestuario.TipoPieza.Brazales, verde, Vestuario.Tejido.Cuero))),
                // Jessica: Bene Gesserit, túnica larga oscura y capucha, porte erguido
                ("Lady Jessica", Atreides("Lady Jessica", 1.73f, 0.9f, true,
                    P(Vestuario.TipoPieza.Tunica, new Color(0.14f, 0.13f, 0.12f), Vestuario.Tejido.Tela, 0.95f),
                    P(Vestuario.TipoPieza.Capucha, new Color(0.14f, 0.13f, 0.12f)),
                    P(Vestuario.TipoPieza.Capa, new Color(0.2f, 0.18f, 0.16f), Vestuario.Tejido.Tela, 1f))),
                // Duque Leto: barba (placa), uniforme de gala oscuro, capa corta
                ("Duque Leto", Atreides("Duque Leto", 1.83f, 1.08f, false,
                    P(Vestuario.TipoPieza.Capa, verde, Vestuario.Tejido.Tela, 0.85f),
                    P(Vestuario.TipoPieza.Hombreras, verdeClaro, Vestuario.Tejido.MetalMate),
                    Placa(Vestuario.Hueso.Cabeza, PaletaDune.JuntasRobot, new Vector3(0f, 0.035f, 0.085f), new Vector3(1.1f, 0.55f, 1f)))),
                // Gurney: maestro de armas, ancho y curtido, armadura ligera y bandolera
                ("Gurney Halleck", Atreides("Gurney Halleck", 1.8f, 1.2f, false,
                    P(Vestuario.TipoPieza.Pechera, verdeClaro, Vestuario.Tejido.MetalMate),
                    P(Vestuario.TipoPieza.Bandolera, PaletaDune.CueroFremen, Vestuario.Tejido.Cuero),
                    P(Vestuario.TipoPieza.Brazales, PaletaDune.CueroFremen, Vestuario.Tejido.Cuero),
                    P(Vestuario.TipoPieza.Funda, PaletaDune.CueroFremen, Vestuario.Tejido.Cuero))),
                // Duncan: espadachín, pelo largo recogido, hombreras y espada
                ("Duncan Idaho", Atreides("Duncan Idaho", 1.84f, 1.12f, false,
                    P(Vestuario.TipoPieza.Pelo, new Color(0.12f, 0.1f, 0.08f), Vestuario.Tejido.Tela, 0.22f),
                    P(Vestuario.TipoPieza.Hombreras, verdeClaro, Vestuario.Tejido.MetalMate),
                    P(Vestuario.TipoPieza.Pechera, verde, Vestuario.Tejido.MetalMate),
                    P(Vestuario.TipoPieza.Funda, PaletaDune.CueroFremen, Vestuario.Tejido.Cuero))),
                // Thufir: mentat, mayor y algo encorvado, túnica sobria
                ("Thufir Hawat", WithEncorvado(Atreides("Thufir Hawat", 1.74f, 0.95f, false,
                    P(Vestuario.TipoPieza.Tunica, verde, Vestuario.Tejido.Tela, 0.7f),
                    P(Vestuario.TipoPieza.Bufanda, verdeClaro)), 0.25f)),

                // Barón: enorme, túnica negra hasta los pies, sin pelo
                ("Barón Harkonnen", Harkonnen("Barón Harkonnen", 1.95f, 1.65f,
                    P(Vestuario.TipoPieza.Tunica, negro, Vestuario.Tejido.Tela, 1.05f),
                    P(Vestuario.TipoPieza.Capa, negro, Vestuario.Tejido.Tela, 1.1f))),
                // Rabban: bruto, armadura negra y hombreras grandes
                ("Glossu Rabban", Harkonnen("Glossu Rabban", 1.9f, 1.38f,
                    P(Vestuario.TipoPieza.Pechera, armadura, Vestuario.Tejido.Metal),
                    P(Vestuario.TipoPieza.Hombreras, armadura, Vestuario.Tejido.Metal),
                    P(Vestuario.TipoPieza.Brazales, armadura, Vestuario.Tejido.Metal))),
                // Feyd-Rautha: delgado y fibroso, ropa de combate negra ceñida, cuchillo
                ("Feyd-Rautha", Harkonnen("Feyd-Rautha", 1.8f, 0.95f,
                    P(Vestuario.TipoPieza.Nervaduras, armadura),
                    P(Vestuario.TipoPieza.Brazales, negro, Vestuario.Tejido.Cuero),
                    P(Vestuario.TipoPieza.Funda, negro, Vestuario.Tejido.Cuero))),
                // Piter de Vries: mentat, túnica negra, encorvado
                ("Piter de Vries", WithEncorvado(Harkonnen("Piter de Vries", 1.78f, 0.88f,
                    P(Vestuario.TipoPieza.Tunica, negro, Vestuario.Tejido.Tela, 0.95f),
                    P(Vestuario.TipoPieza.Bufanda, armadura)), 0.2f)),
                // Soldado Harkonnen: casco (capucha metálica), pechera, máscara
                ("Soldado Harkonnen", Harkonnen("Soldado Harkonnen", 1.85f, 1.15f,
                    P(Vestuario.TipoPieza.Capucha, armadura, Vestuario.Tejido.Metal),
                    P(Vestuario.TipoPieza.Mascara, negro, Vestuario.Tejido.MetalMate),
                    P(Vestuario.TipoPieza.Pechera, armadura, Vestuario.Tejido.Metal),
                    P(Vestuario.TipoPieza.Hombreras, armadura, Vestuario.Tejido.Metal),
                    P(Vestuario.TipoPieza.Brazales, armadura, Vestuario.Tejido.Metal))),

                // Trabajador de especia: mono de trabajo color arena, máscara, mochila de herramientas
                ("Trabajador de especia", Casa("Trabajador de especia", 1.76f, 1.05f, false, PaletaDune.ChasisRobot, PaletaDune.OjosAtreides, "Trabajadores",
                    P(Vestuario.TipoPieza.Mascara, PaletaDune.MetalFuncional, Vestuario.Tejido.MetalMate),
                    P(Vestuario.TipoPieza.Capucha, PaletaDune.TelaArena),
                    P(Vestuario.TipoPieza.Mochila, PaletaDune.MetalFuncional, Vestuario.Tejido.MetalMate),
                    P(Vestuario.TipoPieza.Cinturon, PaletaDune.CueroFremen, Vestuario.Tejido.Cuero),
                    P(Vestuario.TipoPieza.Botas, PaletaDune.CueroFremen, Vestuario.Tejido.Cuero))),
            };
        }

        static Vestuario WithEncorvado(Vestuario v, float e) { v.encorvado = e; return v; }
    }
}
