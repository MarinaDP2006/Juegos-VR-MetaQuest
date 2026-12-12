using System.IO;
using System.Linq;
using KitComun;
using UnityEditor;
using UnityEngine;

namespace DuneVR.Herramientas
{
    /// <summary>
    /// Vestuarios de los robots de Dune VR. Todos los personajes son el robot base del kit común,
    /// vestido de forma característica como su personaje de las películas de Villeneuve.
    /// Se guardan como assets en Assets/DuneVR/Personajes/Vestuarios/ y se pueden retocar en el Inspector.
    ///
    /// Base Fremen: chasis de titanio gastado por la arena, ojos azul especia (ojos de Ibad),
    /// destiltraje (chasis oscuro con nervaduras), tubos nasales y capa del color del desierto.
    /// </summary>
    public static partial class VestuariosDune
    {
        const string Carpeta = "Assets/DuneVR/Personajes/Vestuarios";
        const string Referencias = "Dune/img/Facciones_Vestuario/Fremen/";

        static Vestuario.Pieza P(Vestuario.TipoPieza tipo, Color color, Vestuario.Tejido tejido = Vestuario.Tejido.Tela, float dato = 0f)
            => new Vestuario.Pieza(tipo, color, tejido, dato);

        static Vestuario.Pieza Placa(Vestuario.Hueso hueso, Color color, Vector3 pos, Vector3 escala, Vestuario.Tejido tejido = Vestuario.Tejido.MetalMate)
            => new Vestuario.Pieza(Vestuario.TipoPieza.Placa, color, tejido) { hueso = hueso, cambiarHueso = true, desplazamiento = pos, escala = escala };

        static Vestuario Fremen(string nombre, float altura, float complexion, bool femenina, params Vestuario.Pieza[] extra)
        {
            var v = ScriptableObject.CreateInstance<Vestuario>();
            v.name = "Vestuario_" + nombre.Replace(' ', '_');
            v.altura = altura;
            v.complexion = complexion;
            v.siluetaFemenina = femenina;
            v.chasis = PaletaDune.TrajeDestilador * 1.35f;   // el destiltraje cubre el chasis: gris pardo oscuro
            v.chasis.a = 1f;
            v.juntas = PaletaDune.JuntasRobot;
            v.cara = PaletaDune.ChasisRobot;                 // la cara asoma: titanio gastado
            v.ojos = PaletaDune.OjosFremen;
            var basicas = new[]
            {
                P(Vestuario.TipoPieza.Nervaduras, PaletaDune.NervadurasTraje),
                P(Vestuario.TipoPieza.Cinturon, PaletaDune.CueroFremen, Vestuario.Tejido.Cuero),
                P(Vestuario.TipoPieza.Botas, PaletaDune.CueroFremen, Vestuario.Tejido.Cuero),
            };
            v.piezas = new Vestuario.Pieza[basicas.Length + extra.Length];
            basicas.CopyTo(v.piezas, 0);
            extra.CopyTo(v.piezas, basicas.Length);
            v.referencias = new[] { Referencias + nombre.Replace(' ', '_') + "/" };
            return v;
        }

        static readonly Color Tubo = new Color(0.16f, 0.15f, 0.14f);

        /// <summary>Crea (o rehace) todos los vestuarios y los devuelve por nombre de personaje.</summary>
        public static System.Collections.Generic.Dictionary<string, Vestuario> Crear()
        {
            Directory.CreateDirectory(Carpeta);
            var lista = new[]
            {
                // Stilgar: el naib. Alto y ancho, turbante y bufanda, capa larga oscura, barba recortada (placa en la barbilla), crys al cinto
                ("Stilgar", Fremen("Stilgar", 1.86f, 1.12f, false,
                    P(Vestuario.TipoPieza.Turbante, PaletaDune.CapaFremen),
                    P(Vestuario.TipoPieza.Bufanda, PaletaDune.CapaFremen),
                    P(Vestuario.TipoPieza.Capa, PaletaDune.CapaFremenOscura, Vestuario.Tejido.Tela, 0.95f),
                    P(Vestuario.TipoPieza.Bandolera, PaletaDune.CueroFremen, Vestuario.Tejido.Cuero),
                    P(Vestuario.TipoPieza.Funda, PaletaDune.CueroFremen, Vestuario.Tejido.Cuero),
                    Placa(Vestuario.Hueso.Cabeza, PaletaDune.JuntasRobot, new Vector3(0f, 0.035f, 0.085f), new Vector3(1.15f, 0.55f, 1f)))),

                // Chani: más baja y ágil, melena rojiza (cables), bufanda de tela clara y tubos nasales colgando, capa corta
                ("Chani", Fremen("Chani", 1.68f, 0.9f, true,
                    P(Vestuario.TipoPieza.Pelo, PaletaDune.PeloChani, Vestuario.Tejido.Tela, 0.3f),
                    P(Vestuario.TipoPieza.Bufanda, PaletaDune.TelaArena),
                    P(Vestuario.TipoPieza.TuboNasal, Tubo, Vestuario.Tejido.MetalMate),
                    P(Vestuario.TipoPieza.Capa, PaletaDune.CapaFremen, Vestuario.Tejido.Tela, 0.75f),
                    P(Vestuario.TipoPieza.Funda, PaletaDune.CueroFremen, Vestuario.Tejido.Cuero))),

                // Jamis: guerrero hosco. Capucha puesta, máscara sobre boca y nariz, hombreras de cuero, capa oscura
                ("Jamis", Fremen("Jamis", 1.82f, 1.08f, false,
                    P(Vestuario.TipoPieza.Capucha, PaletaDune.CapaFremenOscura),
                    P(Vestuario.TipoPieza.Mascara, PaletaDune.CueroFremen, Vestuario.Tejido.Cuero),
                    P(Vestuario.TipoPieza.Hombreras, PaletaDune.CueroFremen, Vestuario.Tejido.Cuero),
                    P(Vestuario.TipoPieza.Capa, PaletaDune.CapaFremenOscura, Vestuario.Tejido.Tela, 0.9f),
                    P(Vestuario.TipoPieza.Funda, PaletaDune.CueroFremen, Vestuario.Tejido.Cuero))),

                // Shishakli: turbante claro, la cara tapada con tela, petate a la espalda (trabaja en el sietch)
                ("Shishakli", Fremen("Shishakli", 1.76f, 1f, false,
                    P(Vestuario.TipoPieza.Turbante, PaletaDune.TelaArena),
                    P(Vestuario.TipoPieza.Mascara, PaletaDune.CapaFremenOscura),
                    P(Vestuario.TipoPieza.Capa, PaletaDune.CapaFremen, Vestuario.Tejido.Tela, 0.7f),
                    P(Vestuario.TipoPieza.Mochila, PaletaDune.CueroFremen, Vestuario.Tejido.Cuero))),

                // Luchadora fremen: turbante oscuro, bufanda, brazales de cuero para el cuchillo, capa corta
                ("Luchadora fremen", Fremen("Luchadora fremen", 1.7f, 0.95f, true,
                    P(Vestuario.TipoPieza.Turbante, PaletaDune.CapaFremenOscura),
                    P(Vestuario.TipoPieza.Bufanda, PaletaDune.CapaFremen),
                    P(Vestuario.TipoPieza.Brazales, PaletaDune.CueroFremen, Vestuario.Tejido.Cuero),
                    P(Vestuario.TipoPieza.Capa, PaletaDune.CapaFremen, Vestuario.Tejido.Tela, 0.6f),
                    P(Vestuario.TipoPieza.Funda, PaletaDune.CueroFremen, Vestuario.Tejido.Cuero))),

                // Liet-Kynes: la planetóloga. Capucha y capa larga color arena, bandolera con bolsas de muestras, tubos nasales
                ("Liet-Kynes", Fremen("Liet-Kynes", 1.72f, 0.95f, true,
                    P(Vestuario.TipoPieza.Capucha, PaletaDune.TelaArena),
                    P(Vestuario.TipoPieza.Capa, PaletaDune.TelaArena, Vestuario.Tejido.Tela, 0.95f),
                    P(Vestuario.TipoPieza.Bandolera, PaletaDune.CueroFremen, Vestuario.Tejido.Cuero),
                    P(Vestuario.TipoPieza.TuboNasal, Tubo, Vestuario.Tejido.MetalMate))),

                // Reverenda Madre Ramallo: anciana y encorvada, todo negro, túnica hasta los pies, capucha y tatuajes en la cara
                ("Reverenda Madre Ramallo", Ramallo()),
            }.Concat(Casas()).ToArray();

            var resultado = new System.Collections.Generic.Dictionary<string, Vestuario>();
            foreach (var (nombre, v) in lista)
            {
                string ruta = Carpeta + "/" + v.name + ".asset";
                if (AssetDatabase.LoadAssetAtPath<Vestuario>(ruta) != null) AssetDatabase.DeleteAsset(ruta);
                AssetDatabase.CreateAsset(v, ruta);
                resultado[nombre] = v;
            }
            AssetDatabase.SaveAssets();
            return resultado;
        }

        static Vestuario Ramallo()
        {
            var v = Fremen("Reverenda Madre Ramallo", 1.6f, 0.88f, true,
                P(Vestuario.TipoPieza.Tunica, PaletaDune.TunicaNegra, Vestuario.Tejido.Tela, 0.9f),
                P(Vestuario.TipoPieza.Capa, PaletaDune.TunicaNegra, Vestuario.Tejido.Tela, 1.05f),
                P(Vestuario.TipoPieza.Capucha, PaletaDune.TunicaNegra),
                Placa(Vestuario.Hueso.Cabeza, new Color(0.12f, 0.16f, 0.3f), new Vector3(0f, 0.06f, 0.09f), new Vector3(0.9f, 0.12f, 0.6f), Vestuario.Tejido.Tela));
            v.encorvado = 0.7f;
            v.chasis = new Color(0.12f, 0.11f, 0.10f);
            return v;
        }
    }
}
