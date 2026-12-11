using UnityEngine;

namespace DuneVR
{
    /// <summary>
    /// Paleta controlada de Dune VR, sacada de Dune/REFERENCIAS_VISUALES.md: arena y roca erosionada,
    /// neblina de polvo cálida, tejidos oscuros y funcionales, la especia como único acento saturado.
    /// Todo el prototipo (escena, materiales y la interfaz de la muñeca) usa estos valores; no añadir colores sueltos.
    /// </summary>
    public static class PaletaDune
    {
        // Desierto
        public static readonly Color Arena = new Color(0.80f, 0.62f, 0.40f);
        public static readonly Color ArenaZonaEspecia = new Color(0.78f, 0.50f, 0.28f);
        public static readonly Color Roca = new Color(0.42f, 0.33f, 0.26f);
        public static readonly Color RocaClara = new Color(0.58f, 0.47f, 0.36f);
        public static readonly Color RocaSietch = new Color(0.30f, 0.24f, 0.19f);

        // Atmósfera
        public static readonly Color Sol = new Color(1.00f, 0.93f, 0.80f);
        public static readonly Color Neblina = new Color(0.86f, 0.72f, 0.54f);
        public static readonly Color NeblinaCanon = new Color(0.62f, 0.50f, 0.38f);
        public static readonly Color NeblinaSietch = new Color(0.16f, 0.12f, 0.09f);
        public static readonly Color NeblinaTormenta = new Color(0.66f, 0.48f, 0.30f);
        public static readonly Color Ambiente = new Color(0.72f, 0.60f, 0.46f);
        public static readonly Color AmbienteSietch = new Color(0.34f, 0.27f, 0.20f);
        public static readonly Color CieloTinte = new Color(0.90f, 0.78f, 0.62f);
        public static readonly Color LuzLampara = new Color(1.00f, 0.66f, 0.36f);

        // Personas y objetos
        public static readonly Color TrajeDestilador = new Color(0.20f, 0.18f, 0.16f);
        public static readonly Color Capa = new Color(0.36f, 0.30f, 0.24f);
        public static readonly Color Piel = new Color(0.62f, 0.46f, 0.36f);
        public static readonly Color MetalFuncional = new Color(0.25f, 0.25f, 0.24f);
        public static readonly Color Crys = new Color(0.92f, 0.90f, 0.84f);
        public static readonly Color Gusano = new Color(0.46f, 0.38f, 0.30f);
        public static readonly Color GusanoBoca = new Color(0.86f, 0.80f, 0.68f);

        // Manos del jugador (estilo First Hand) y personajes estilizados
        public static readonly Color ChasisMano = new Color(0.50f, 0.47f, 0.42f);         // titanio gastado por la arena
        public static readonly Color JuntasMano = new Color(0.11f, 0.10f, 0.09f);
        public static readonly Color OjosFremen = new Color(0.22f, 0.52f, 1.00f);         // luces de la mano: azul especia
        public static readonly Color BlancoOjosFremen = new Color(0.36f, 0.55f, 0.95f);   // ojos de Ibad: azul en azul
        public static readonly Color IrisFremen = new Color(0.05f, 0.16f, 0.62f);
        public static readonly Color PeloOscuro = new Color(0.12f, 0.08f, 0.06f);
        public static readonly Color NervadurasTraje = new Color(0.31f, 0.28f, 0.24f);
        public static readonly Color CapaFremen = new Color(0.45f, 0.36f, 0.27f);
        public static readonly Color CapaFremenOscura = new Color(0.27f, 0.22f, 0.18f);
        public static readonly Color TelaArena = new Color(0.66f, 0.56f, 0.42f);
        public static readonly Color CueroFremen = new Color(0.24f, 0.18f, 0.13f);
        public static readonly Color TunicaNegra = new Color(0.07f, 0.065f, 0.06f);
        public static readonly Color PeloChani = new Color(0.36f, 0.13f, 0.08f);

        // Especia: el único acento saturado
        public static readonly Color Especia = new Color(0.95f, 0.50f, 0.15f);

        // Interfaz de la muñeca
        public static readonly Color TextoHUD = new Color(0.93f, 0.88f, 0.78f);
        public static readonly Color TextoSecundarioHUD = new Color(0.66f, 0.60f, 0.52f);
        public static readonly Color AlertaHUD = Especia;
        public static readonly Color FondoHUD = new Color(0.08f, 0.07f, 0.06f, 0.82f);
    }
}
