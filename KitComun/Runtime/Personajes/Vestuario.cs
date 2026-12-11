using System;
using UnityEngine;

namespace KitComun
{
    /// <summary>
    /// Kit común · Cómo va vestido un robot. Todos los personajes de los cuatro juegos son el mismo robot base
    /// (RobotHumanoide) con un Vestuario distinto: pintura del chasis, color de los ojos, complexión y piezas de ropa
    /// o armadura pegadas a los huesos. El kit solo define las piezas genéricas; cada juego crea sus vestuarios
    /// (Stilgar, Jinx, Hipo, Thor…) como assets en su propia carpeta.
    /// </summary>
    [CreateAssetMenu(menuName = "Kit Común/Vestuario de robot", fileName = "Vestuario")]
    public class Vestuario : ScriptableObject
    {
        public enum Hueso { Cadera, Columna, Pecho, Cuello, Cabeza, HombroI, HombroD, BrazoI, BrazoD, AntebrazoI, AntebrazoD, ManoI, ManoD, MusloI, MusloD, PiernaI, PiernaD, PieI, PieD }

        public enum TipoPieza
        {
            Capucha,        // capucha abierta por delante (cabeza)
            Turbante,       // tela enrollada en la cabeza
            Pelo,           // mechones o trenzas (cables): dato = largo
            Mascara,        // tapa boca y nariz
            TuboNasal,      // tubo del destiltraje de la nariz a la clavícula
            Bufanda,        // anillo de tela en el cuello
            Capa,           // capa abierta por delante, de los hombros hacia abajo: dato = largo
            Tunica,         // túnica o falda larga desde la cintura: dato = largo
            Cinturon,
            Bandolera,      // correa cruzada en el pecho
            Nervaduras,     // costillas horizontales del destiltraje en pecho, brazos y piernas
            Hombreras,
            Pechera,        // placa de armadura en el pecho
            Brazales,       // antebrazos
            Botas,
            Mochila,        // petate o mochila a la espalda
            Funda,          // funda de cuchillo en la cadera
            Placa,          // placa genérica en cualquier hueso (con desplazamiento y escala)
        }

        public enum Tejido { Tela, Cuero, Metal, MetalMate, Emisivo }

        [Serializable]
        public class Pieza
        {
            public TipoPieza tipo;
            public Color color = new Color(0.35f, 0.3f, 0.25f);
            public Tejido material = Tejido.Tela;
            [Tooltip("Solo para Placa (y para cambiar el hueso de otras piezas): dónde va.")]
            public Hueso hueso = Hueso.Pecho;
            public bool cambiarHueso;
            public Vector3 desplazamiento;
            public Vector3 escala = Vector3.one;
            [Tooltip("Largo de capas, túnicas y pelo, en metros. 0 = valor por defecto.")]
            public float dato;

            public Pieza() { }
            public Pieza(TipoPieza tipo, Color color, Tejido material = Tejido.Tela, float dato = 0f)
            {
                this.tipo = tipo;
                this.color = color;
                this.material = material;
                this.dato = dato;
            }
        }

        [Header("Cuerpo")]
        [Tooltip("Altura del robot en metros.")]
        public float altura = 1.75f;
        [Tooltip("1 = normal. Más alto, más ancho de hombros y de pecho.")]
        public float complexion = 1f;
        [Tooltip("Hombros más estrechos y cadera más ancha.")]
        public bool siluetaFemenina;
        [Tooltip("0 = erguido, 1 = encorvado (ancianos).")]
        [Range(0f, 1f)] public float encorvado;

        [Header("Chasis")]
        public Color chasis = new Color(0.55f, 0.55f, 0.56f);
        public Color juntas = new Color(0.12f, 0.12f, 0.13f);
        public Color cara = new Color(0.2f, 0.2f, 0.22f);
        [Tooltip("Visor y luces de los ojos.")]
        public Color ojos = new Color(0.3f, 0.6f, 1f);

        [Header("Ropa y armadura")]
        public Pieza[] piezas = new Pieza[0];

        [Header("Referencias visuales")]
        [Tooltip("Rutas de las imágenes de <Juego>/img/ que se han usado para diseñar este vestuario.")]
        public string[] referencias = new string[0];
    }
}
