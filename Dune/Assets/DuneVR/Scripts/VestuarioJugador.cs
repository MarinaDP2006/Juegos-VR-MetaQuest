using KitComun;
using UnityEngine;

namespace DuneVR
{
    /// <summary>Lo que el jugador elige al crear su personaje (README, apartado 3). Todo se guarda en la partida.</summary>
    [System.Serializable]
    public class Personaje
    {
        public bool creado;
        public bool femenina;
        public int cuerpo = 1;      // Esbelto, Medio, Fuerte, Alto
        public int rostro;          // Liso, Barba, Cicatriz, Tatuaje
        public int pelo = 1;        // Sin pelo, Corto, Largo, Recogido
        public int colorPelo;       // Negro, Castaño, Rojizo, Gris
        public int edad = 1;        // Joven, Adulto, Mayor
    }

    /// <summary>
    /// Viste al robot del jugador según su facción, su ocupación y lo que eligió al crearlo.
    /// Se hace en tiempo de juego (la vista previa de la creación de personaje cambia al momento) y no guarda assets.
    /// </summary>
    public static class VestuarioJugador
    {
        public static readonly string[] Facciones = { "Fremen", "Casa Atreides", "Casa Harkonnen" };
        public static readonly string[] Ocupaciones = { "Explorador", "Piloto", "Guerrero" };
        public static readonly string[] Siluetas = { "Masculina", "Femenina" };
        public static readonly string[] Cuerpos = { "Esbelto", "Medio", "Fuerte", "Alto" };
        public static readonly string[] Rostros = { "Liso", "Barba", "Cicatriz", "Tatuaje" };
        public static readonly string[] Pelos = { "Sin pelo", "Corto", "Largo", "Recogido" };
        public static readonly string[] ColoresPelo = { "Negro", "Castaño", "Rojizo", "Gris" };
        public static readonly string[] Edades = { "Joven", "Adulto", "Mayor" };

        static readonly Color[] tonosPelo =
        {
            new Color(0.06f, 0.055f, 0.05f), new Color(0.24f, 0.15f, 0.09f), PaletaDune.PeloChani, new Color(0.55f, 0.54f, 0.52f),
        };

        static Vestuario.Pieza P(Vestuario.TipoPieza t, Color c, Vestuario.Tejido m = Vestuario.Tejido.Tela, float dato = 0f) => new Vestuario.Pieza(t, c, m, dato);

        static Vestuario.Pieza Placa(Vestuario.Hueso h, Color c, Vector3 pos, Vector3 esc, Vestuario.Tejido m = Vestuario.Tejido.MetalMate)
            => new Vestuario.Pieza(Vestuario.TipoPieza.Placa, c, m) { hueso = h, cambiarHueso = true, desplazamiento = pos, escala = esc };

        /// <summary>Crea un Vestuario nuevo (en memoria). Si se pasa uno, lo reutiliza para no acumular objetos.</summary>
        public static Vestuario Crear(Faccion faccion, Ocupacion ocupacion, Personaje p, Vestuario reutilizar = null)
        {
            var v = reutilizar != null ? reutilizar : ScriptableObject.CreateInstance<Vestuario>();
            v.name = "Vestuario del jugador";
            float[] alturas = { 1.70f, 1.76f, 1.80f, 1.90f };
            float[] complexiones = { 0.88f, 1f, 1.2f, 1.04f };
            int c = Mathf.Clamp(p.cuerpo, 0, 3);
            v.altura = alturas[c] - (p.femenina ? 0.06f : 0f) - (p.edad == 2 ? 0.03f : 0f);
            v.complexion = complexiones[c] * (p.femenina ? 0.94f : 1f);
            v.siluetaFemenina = p.femenina;
            v.encorvado = p.edad == 2 ? 0.3f : 0f;
            v.juntas = PaletaDune.JuntasRobot;

            var piezas = new System.Collections.Generic.List<Vestuario.Pieza>();
            switch (faccion)
            {
                case Faccion.Fremen:
                    v.chasis = PaletaDune.TrajeDestilador * 1.35f;
                    v.cara = PaletaDune.ChasisRobot;
                    v.ojos = PaletaDune.OjosFremen;
                    piezas.Add(P(Vestuario.TipoPieza.Nervaduras, PaletaDune.NervadurasTraje));
                    piezas.Add(P(Vestuario.TipoPieza.Cinturon, PaletaDune.CueroFremen, Vestuario.Tejido.Cuero));
                    piezas.Add(P(Vestuario.TipoPieza.Botas, PaletaDune.CueroFremen, Vestuario.Tejido.Cuero));
                    piezas.Add(P(Vestuario.TipoPieza.Bufanda, PaletaDune.TelaArena));
                    piezas.Add(P(Vestuario.TipoPieza.TuboNasal, new Color(0.16f, 0.15f, 0.14f), Vestuario.Tejido.MetalMate));
                    piezas.Add(P(Vestuario.TipoPieza.Capa, PaletaDune.CapaFremen, Vestuario.Tejido.Tela, 0.85f));
                    break;
                case Faccion.CasaAtreides:
                    v.chasis = PaletaDune.ChasisAtreides;
                    v.cara = PaletaDune.ChasisAtreides * 0.8f;
                    v.ojos = PaletaDune.OjosAtreides;
                    piezas.Add(Placa(Vestuario.Hueso.Pecho, PaletaDune.UniformeAtreides, new Vector3(0f, 0f, 0.02f), new Vector3(1.05f, 1f, 1.05f), Vestuario.Tejido.Tela));
                    piezas.Add(P(Vestuario.TipoPieza.Cinturon, PaletaDune.CueroFremen, Vestuario.Tejido.Cuero));
                    piezas.Add(P(Vestuario.TipoPieza.Botas, PaletaDune.JuntasRobot, Vestuario.Tejido.Cuero));
                    piezas.Add(P(Vestuario.TipoPieza.Hombreras, PaletaDune.UniformeAtreidesClaro, Vestuario.Tejido.MetalMate));
                    break;
                default:
                    v.chasis = PaletaDune.ChasisHarkonnen;
                    v.cara = PaletaDune.ChasisHarkonnen * 0.8f;
                    v.ojos = PaletaDune.OjosHarkonnen;
                    piezas.Add(P(Vestuario.TipoPieza.Pechera, PaletaDune.ArmaduraHarkonnen, Vestuario.Tejido.Metal));
                    piezas.Add(P(Vestuario.TipoPieza.Hombreras, PaletaDune.ArmaduraHarkonnen, Vestuario.Tejido.Metal));
                    piezas.Add(P(Vestuario.TipoPieza.Cinturon, PaletaDune.NegroHarkonnen, Vestuario.Tejido.Cuero));
                    piezas.Add(P(Vestuario.TipoPieza.Botas, PaletaDune.NegroHarkonnen, Vestuario.Tejido.Cuero));
                    break;
            }
            v.cara.a = 1f;
            v.chasis.a = 1f;
            // la edad se nota en el chasis: más gastado y apagado con los años
            float desgaste = p.edad == 0 ? 1.08f : p.edad == 2 ? 0.82f : 1f;
            v.chasis = new Color(v.chasis.r * desgaste, v.chasis.g * desgaste, v.chasis.b * desgaste, 1f);

            switch (ocupacion)
            {
                case Ocupacion.Explorador: piezas.Add(P(Vestuario.TipoPieza.Mochila, PaletaDune.CueroFremen, Vestuario.Tejido.Cuero)); break;
                case Ocupacion.Piloto: piezas.Add(P(Vestuario.TipoPieza.Bandolera, PaletaDune.MetalFuncional, Vestuario.Tejido.Cuero));
                    piezas.Add(Placa(Vestuario.Hueso.Cabeza, PaletaDune.MetalFuncional, new Vector3(0f, 0.11f, 0.02f), new Vector3(1.1f, 0.25f, 1.1f))); break;
                default: piezas.Add(P(Vestuario.TipoPieza.Funda, PaletaDune.CueroFremen, Vestuario.Tejido.Cuero));
                    piezas.Add(P(Vestuario.TipoPieza.Brazales, faccion == Faccion.CasaHarkonnen ? PaletaDune.ArmaduraHarkonnen : PaletaDune.CueroFremen, Vestuario.Tejido.Cuero)); break;
            }

            switch (p.rostro)
            {
                case 1: piezas.Add(Placa(Vestuario.Hueso.Cabeza, tonosPelo[Mathf.Clamp(p.colorPelo, 0, 3)], new Vector3(0f, 0.035f, 0.085f), new Vector3(1.1f, 0.55f, 1f), Vestuario.Tejido.Tela)); break;
                case 2: piezas.Add(Placa(Vestuario.Hueso.Cabeza, PaletaDune.JuntasRobot, new Vector3(0.03f, 0.09f, 0.1f), new Vector3(0.12f, 0.5f, 0.2f))); break;
                case 3: piezas.Add(Placa(Vestuario.Hueso.Cabeza, new Color(0.12f, 0.16f, 0.3f), new Vector3(0f, 0.06f, 0.09f), new Vector3(0.9f, 0.12f, 0.6f), Vestuario.Tejido.Tela)); break;
            }
            float[] largos = { 0f, 0.08f, 0.3f, 0.45f };
            if (p.pelo > 0) piezas.Add(P(Vestuario.TipoPieza.Pelo, tonosPelo[Mathf.Clamp(p.colorPelo, 0, 3)], Vestuario.Tejido.Tela, largos[Mathf.Clamp(p.pelo, 0, 3)]));

            v.piezas = piezas.ToArray();
            return v;
        }

        /// <summary>Colores de las manos robot en primera persona según la facción (la forma de la mano no cambia).</summary>
        public static void ColoresMano(ManoRobot m, Faccion f)
        {
            switch (f)
            {
                case Faccion.Fremen:
                    m.chasis = PaletaDune.ChasisRobot; m.luces = PaletaDune.OjosFremen;
                    m.manga = PaletaDune.TrajeDestilador; m.nervaduras = PaletaDune.NervadurasTraje; break;
                case Faccion.CasaAtreides:
                    m.chasis = PaletaDune.ChasisAtreides; m.luces = PaletaDune.OjosAtreides;
                    m.manga = PaletaDune.UniformeAtreides; m.nervaduras = new Color(0f, 0f, 0f, 0f); break;
                default:
                    m.chasis = PaletaDune.ChasisHarkonnen; m.luces = PaletaDune.OjosHarkonnen;
                    m.manga = PaletaDune.NegroHarkonnen; m.nervaduras = new Color(0f, 0f, 0f, 0f); break;
            }
            m.juntas = PaletaDune.JuntasRobot;
        }
    }
}
