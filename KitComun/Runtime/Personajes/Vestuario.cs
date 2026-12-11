using System;
using UnityEngine;

namespace KitComun
{
    /// <summary>
    /// Kit común · Cómo es y cómo va vestido un personaje. Todos los personajes son el mismo cuerpo base estilizado
    /// (PersonajeHumanoide), ni realista ni de juguete, con un Vestuario distinto: piel, ojos, complexión, traje
    /// y piezas de ropa o armadura pegadas a los huesos. El kit solo define las piezas genéricas; cada juego crea sus
    /// vestuarios (Stilgar, Jinx, Hipo, Thor…) como assets en su propia carpeta.
    /// </summary>
    [CreateAssetMenu(menuName = "Kit Común/Vestuario de personaje", fileName = "Vestuario")]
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
        [Tooltip("Altura del personaje en metros.")]
        public float altura = 1.75f;
        [Tooltip("1 = normal. Más alto, más ancho de hombros y de pecho.")]
        public float complexion = 1f;
        [Tooltip("Hombros más estrechos y cadera más ancha.")]
        public bool siluetaFemenina;
        [Tooltip("0 = erguido, 1 = encorvado (ancianos).")]
        [Range(0f, 1f)] public float encorvado;

        [Header("Cara")]
        public Color piel = new Color(0.62f, 0.45f, 0.35f);
        [Tooltip("Iris.")]
        public Color ojos = new Color(0.25f, 0.18f, 0.12f);
        [Tooltip("Blanco del ojo (en Dune, los Fremen lo tienen azul).")]
        public Color blancoOjos = new Color(0.93f, 0.92f, 0.9f);
        public Color cejas = new Color(0.16f, 0.11f, 0.08f);

        [Header("Traje base (lo que cubre el cuerpo bajo la ropa)")]
        public Color traje = new Color(0.25f, 0.23f, 0.21f);
        [Tooltip("Cintura, articulaciones y costuras del traje.")]
        public Color trajeDetalle = new Color(0.14f, 0.13f, 0.12f);
        [Tooltip("Manos desnudas (false) o con guantes del color del traje (true).")]
        public bool guantes;

        [Header("Ropa y armadura")]
        public Pieza[] piezas = new Pieza[0];

        [Header("Referencias visuales")]
        [Tooltip("Rutas de las imágenes de <Juego>/img/ que se han usado para diseñar este vestuario.")]
        public string[] referencias = new string[0];
    }
}
