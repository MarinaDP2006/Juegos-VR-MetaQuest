using System.Collections.Generic;
using UnityEngine;

namespace KitComun
{
    /// <summary>
    /// Kit común · Cuerpo base de los personajes: una persona estilizada, de formas suaves y limpias (referencia visual:
    /// First Hand de Meta para Dune y HTTYD), ni realista ni "Roblox barato". Cada personaje es este mismo cuerpo con
    /// un <see cref="Vestuario"/> distinto: piel, ojos, complexión, traje y ropa.
    ///
    /// Se genera por código al activarse, también en el editor (se ve en la vista Scene sin darle a Play):
    /// esqueleto de 19 huesos, cuerpo de piezas suaves, cara sencilla (ojos, cejas, nariz, boca) y la ropa del vestuario.
    /// Todo se junta en un solo SkinnedMeshRenderer, así que un personaje vestido cuesta unas pocas llamadas de dibujo.
    /// Lo generado no se guarda en la escena: se rehace al abrirla. Para moverlo, usa <see cref="AnimadorPersonaje"/>.
    /// </summary>
    [ExecuteAlways]
    [DisallowMultipleComponent]
    public class PersonajeHumanoide : MonoBehaviour
    {
        public Vestuario vestuario;

        public bool Construido => generado != null;
        public Transform Hueso(Vestuario.Hueso h) => huesos != null ? huesos[(int)h] : null;
        public float Escala { get; private set; } = 1f;
        /// <summary>Sube cada vez que se rehace el esqueleto: el animador vuelve a leer los huesos.</summary>
        public int Version { get; private set; }

        Transform generado;
        Transform[] huesos;
        readonly List<Mesh> mallasTemporales = new List<Mesh>();
        Mesh mallaFinal;

        void OnEnable() => Reconstruir();
        void OnDisable() => Destruir();

#if UNITY_EDITOR
        void OnValidate()
        {
            if (!isActiveAndEnabled) return;
            UnityEditor.EditorApplication.delayCall += () => { if (this != null && isActiveAndEnabled) Reconstruir(); };
        }
#endif

        public void Reconstruir()
        {
            Destruir();
            var v = vestuario != null ? vestuario : PorDefecto();
            Escala = v.altura / 1.75f;
            Esqueleto(v);
            var malla = new MallaArticulada();
            Cuerpo(malla, v);
            Ropa(malla, v);
            var smr = malla.Construir(generado, "Malla del personaje");
            mallaFinal = smr.sharedMesh;
            mallaFinal.hideFlags = HideFlags.DontSave;
            smr.gameObject.hideFlags = HideFlags.DontSave;
            smr.gameObject.layer = gameObject.layer;
            foreach (var m in mallasTemporales) DestruirObjeto(m);
            mallasTemporales.Clear();
            if (vestuario == null) DestruirObjeto(v);
            Version++;
        }

        void Destruir()
        {
            if (generado != null) DestruirObjeto(generado.gameObject);
            if (mallaFinal != null) DestruirObjeto(mallaFinal);
            generado = null;
            mallaFinal = null;
            huesos = null;
        }

        static void DestruirObjeto(Object o)
        {
            if (o == null) return;
            if (Application.isPlaying) Destroy(o);
            else DestroyImmediate(o);
        }

        static Vestuario PorDefecto()
        {
            var v = ScriptableObject.CreateInstance<Vestuario>();
            v.hideFlags = HideFlags.DontSave;
            return v;
        }

        // ------------------------------------------------------------ esqueleto
        void Esqueleto(Vestuario v)
        {
            float s = Escala, w = v.complexion;
            bool f = v.siluetaFemenina;
            generado = new GameObject("Personaje (generado)").transform;
            generado.gameObject.hideFlags = HideFlags.DontSave;
            generado.gameObject.layer = gameObject.layer;
            generado.SetParent(transform, false);
            huesos = new Transform[19];

            Transform H(Vestuario.Hueso h, Transform padre, Vector3 pos)
            {
                var t = new GameObject(h.ToString()).transform;
                t.gameObject.hideFlags = HideFlags.DontSave;
                t.gameObject.layer = gameObject.layer;
                t.SetParent(padre, false);
                t.localPosition = pos;
                huesos[(int)h] = t;
                return t;
            }

            var cadera = H(Vestuario.Hueso.Cadera, generado, new Vector3(0f, 0.95f * s, 0f));
            var columna = H(Vestuario.Hueso.Columna, cadera, new Vector3(0f, 0.10f * s, 0f));
            var pecho = H(Vestuario.Hueso.Pecho, columna, new Vector3(0f, 0.16f * s, 0f));
            var cuello = H(Vestuario.Hueso.Cuello, pecho, new Vector3(0f, 0.28f * s, 0f));
            H(Vestuario.Hueso.Cabeza, cuello, new Vector3(0f, 0.07f * s, 0f));
            columna.localRotation = Quaternion.Euler(18f * v.encorvado, 0f, 0f);
            cuello.localRotation = Quaternion.Euler(14f * v.encorvado, 0f, 0f);

            float hombro = (f ? 0.075f : 0.085f) * s * w, brazo = (f ? 0.088f : 0.10f) * s * w;
            float cadA = (f ? 0.11f : 0.10f) * s;
            for (int lado = -1; lado <= 1; lado += 2)
            {
                bool izq = lado < 0;
                var h = H(izq ? Vestuario.Hueso.HombroI : Vestuario.Hueso.HombroD, pecho, new Vector3(lado * hombro, 0.22f * s, 0f));
                var b = H(izq ? Vestuario.Hueso.BrazoI : Vestuario.Hueso.BrazoD, h, new Vector3(lado * brazo, 0f, 0f));
                b.localRotation = Quaternion.Euler(0f, 0f, lado * 6f);
                var a = H(izq ? Vestuario.Hueso.AntebrazoI : Vestuario.Hueso.AntebrazoD, b, new Vector3(0f, -0.28f * s, 0f));
                a.localRotation = Quaternion.Euler(-8f, 0f, 0f);
                H(izq ? Vestuario.Hueso.ManoI : Vestuario.Hueso.ManoD, a, new Vector3(0f, -0.25f * s, 0f));

                var m = H(izq ? Vestuario.Hueso.MusloI : Vestuario.Hueso.MusloD, cadera, new Vector3(lado * cadA, -0.06f * s, 0f));
                var p = H(izq ? Vestuario.Hueso.PiernaI : Vestuario.Hueso.PiernaD, m, new Vector3(0f, -0.42f * s, 0f));
                H(izq ? Vestuario.Hueso.PieI : Vestuario.Hueso.PieD, p, new Vector3(0f, -0.42f * s, 0f));
            }
        }

        // ------------------------------------------------------------ cuerpo y cara
        Mesh M(Mesh m) { mallasTemporales.Add(m); return m; }

        void Cuerpo(MallaArticulada g, Vestuario v)
        {
            float s = Escala, w = v.complexion;
            bool f = v.siluetaFemenina;
            var traje = MaterialesPersonaje.Obtener(v.traje, MaterialesPersonaje.Acabado.Cuero);
            var detalle = MaterialesPersonaje.Obtener(v.trajeDetalle, MaterialesPersonaje.Acabado.Cuero);
            var piel = MaterialesPersonaje.Obtener(v.piel, MaterialesPersonaje.Acabado.Piel);
            var blanco = MaterialesPersonaje.Obtener(v.blancoOjos, MaterialesPersonaje.Acabado.Ojo);
            var iris = MaterialesPersonaje.Obtener(v.ojos, MaterialesPersonaje.Acabado.Ojo);
            var cejas = MaterialesPersonaje.Obtener(v.cejas, MaterialesPersonaje.Acabado.Tela);
            var labios = MaterialesPersonaje.Obtener(v.piel * 0.72f + new Color(0.06f, 0f, 0f, 0.28f), MaterialesPersonaje.Acabado.Piel);
            var manos = v.guantes ? traje : piel;
            Transform B(Vestuario.Hueso h) => huesos[(int)h];
            Vector3 S = Vector3.one * s;

            // cadera y cintura
            float cad = f ? 1.12f : 1f;
            g.Agregar(M(GeneradorMallas.Torno(new[] { new Vector2(0.10f * w * cad, -0.09f), new Vector2(0.145f * w * cad, -0.03f), new Vector2(0.14f * w * cad, 0.05f), new Vector2(0.105f * w, 0.1f) }, 14, escalaZ: 0.72f)),
                B(Vestuario.Hueso.Cadera), traje, Vector3.zero, Quaternion.identity, S);
            g.Agregar(M(GeneradorMallas.Torno(new[] { new Vector2(0.1f * w, -0.01f), new Vector2(0.108f * w, 0.06f), new Vector2(0.118f * w, 0.17f) }, 12, escalaZ: 0.72f)),
                B(Vestuario.Hueso.Columna), traje, Vector3.zero, Quaternion.identity, S);

            // torso
            float cint = f ? 0.88f : 1f;
            g.Agregar(M(GeneradorMallas.Torno(new[] { new Vector2(0.115f * w * cint, 0f), new Vector2(0.155f * w, 0.08f), new Vector2(0.175f * w, 0.18f), new Vector2(0.165f * w, 0.25f), new Vector2(0.10f * w, 0.31f), new Vector2(0.05f, 0.315f) }, 16, escalaZ: 0.66f)),
                B(Vestuario.Hueso.Pecho), traje, Vector3.zero, Quaternion.identity, S);

            // cuello y cabeza: formas suaves y una cara sencilla y legible a distancia
            g.Agregar(M(GeneradorMallas.Segmento(0.042f, 0.05f, 0.09f, 10)), B(Vestuario.Hueso.Cuello), piel, new Vector3(0f, 0.08f * s, 0f), Quaternion.identity, S);
            var cabeza = B(Vestuario.Hueso.Cabeza);
            g.Agregar(M(GeneradorMallas.Esfera(0.1f, 18, 1.2f, 1.02f)), cabeza, piel, new Vector3(0f, 0.11f * s, 0f), Quaternion.identity, S);
            // mandíbula y barbilla, un poco más estrechas
            g.Agregar(M(GeneradorMallas.Esfera(0.075f, 14, 0.85f, 1.05f)), cabeza, piel, new Vector3(0f, 0.06f * s, 0.022f * s), Quaternion.identity, S);
            g.Agregar(M(GeneradorMallas.Esfera(0.015f, 8, 1.3f, 1.1f)), cabeza, piel, new Vector3(0f, 0.1f * s, 0.101f * s), Quaternion.identity, S);       // nariz
            g.Agregar(M(GeneradorMallas.CajaBiselada(new Vector3(0.034f, 0.007f, 0.01f), 0.0034f)), cabeza, labios, new Vector3(0f, 0.069f * s, 0.093f * s), Quaternion.Euler(-10f, 0f, 0f), S);
            for (int lado = -1; lado <= 1; lado += 2)
            {
                g.Agregar(M(GeneradorMallas.Esfera(0.0185f, 12, 0.82f, 0.55f)), cabeza, blanco, new Vector3(lado * 0.034f * s, 0.124f * s, 0.087f * s), Quaternion.Euler(0f, lado * 14f, 0f), S);
                g.Agregar(M(GeneradorMallas.Esfera(0.0105f, 10, 1f, 0.45f)), cabeza, iris, new Vector3(lado * 0.034f * s, 0.124f * s, 0.096f * s), Quaternion.Euler(0f, lado * 14f, 0f), S);
                g.Agregar(M(GeneradorMallas.CajaBiselada(new Vector3(0.032f, 0.0075f, 0.01f), 0.0035f)), cabeza, cejas, new Vector3(lado * 0.035f * s, 0.15f * s, 0.093f * s), Quaternion.Euler(-12f, lado * 14f, -lado * 7f), S);
                g.Agregar(M(GeneradorMallas.Esfera(0.022f, 8)), cabeza, piel, new Vector3(lado * 0.099f * s, 0.11f * s, 0f), Quaternion.identity, new Vector3(0.45f, 1.05f, 0.75f) * s);
            }

            for (int lado = -1; lado <= 1; lado += 2)
            {
                bool izq = lado < 0;
                var brazo = B(izq ? Vestuario.Hueso.BrazoI : Vestuario.Hueso.BrazoD);
                var ante = B(izq ? Vestuario.Hueso.AntebrazoI : Vestuario.Hueso.AntebrazoD);
                var mano = B(izq ? Vestuario.Hueso.ManoI : Vestuario.Hueso.ManoD);
                var muslo = B(izq ? Vestuario.Hueso.MusloI : Vestuario.Hueso.MusloD);
                var pierna = B(izq ? Vestuario.Hueso.PiernaI : Vestuario.Hueso.PiernaD);
                var pie = B(izq ? Vestuario.Hueso.PieI : Vestuario.Hueso.PieD);

                // brazo: hombro, brazo, codo y antebrazo en una pieza continua de traje
                g.Agregar(M(GeneradorMallas.Esfera(0.056f * w, 12)), brazo, traje, Vector3.zero, Quaternion.identity, S);
                g.Agregar(M(GeneradorMallas.Segmento(0.05f * w, 0.041f * w, 0.25f, 10)), brazo, traje, new Vector3(0f, -0.01f * s, 0f), Quaternion.identity, S);
                g.Agregar(M(GeneradorMallas.Esfera(0.041f * w, 10)), ante, traje, Vector3.zero, Quaternion.identity, S);
                g.Agregar(M(GeneradorMallas.Segmento(0.042f * w, 0.032f * w, 0.215f, 10)), ante, traje, new Vector3(0f, -0.01f * s, 0f), Quaternion.identity, S);
                g.Agregar(M(GeneradorMallas.Anillo(0.03f * w, 0.006f, 0.02f)), ante, detalle, new Vector3(0f, -0.215f * s, 0f), Quaternion.identity, S);   // puño de la manga

                // mano: palma, dedos juntos ligeramente curvados y pulgar
                g.Agregar(M(GeneradorMallas.Segmento(0.024f, 0.026f, 0.02f, 8)), mano, manos, new Vector3(0f, 0.008f * s, 0f), Quaternion.identity, S);
                g.Agregar(M(GeneradorMallas.CajaBiselada(new Vector3(0.028f, 0.08f, 0.072f), 0.012f)), mano, manos, new Vector3(0f, -0.05f * s, 0f), Quaternion.identity, S);
                g.Agregar(M(GeneradorMallas.CajaBiselada(new Vector3(0.022f, 0.07f, 0.068f), 0.01f)), mano, manos, new Vector3(-lado * 0.004f * s, -0.112f * s, 0.006f * s), Quaternion.Euler(-12f, 0f, 0f), S);
                g.Agregar(M(GeneradorMallas.Segmento(0.0115f, 0.0095f, 0.05f, 8)), mano, manos, new Vector3(-lado * 0.006f * s, -0.03f * s, 0.038f * s), Quaternion.Euler(-35f, 0f, 0f), S);

                // pierna: cadera, muslo, rodilla, espinilla y pie
                g.Agregar(M(GeneradorMallas.Esfera(0.068f * w, 12)), muslo, traje, Vector3.zero, Quaternion.identity, S);
                g.Agregar(M(GeneradorMallas.Segmento(0.074f * w, 0.056f * w, 0.39f, 12)), muslo, traje, new Vector3(0f, -0.015f * s, 0f), Quaternion.identity, S);
                g.Agregar(M(GeneradorMallas.Esfera(0.054f * w, 10)), pierna, traje, Vector3.zero, Quaternion.identity, S);
                g.Agregar(M(GeneradorMallas.CajaBiselada(new Vector3(0.07f, 0.08f, 0.026f), 0.012f)), pierna, detalle, new Vector3(0f, -0.02f * s, 0.048f * w * s), Quaternion.identity, S);
                g.Agregar(M(GeneradorMallas.Segmento(0.057f * w, 0.04f * w, 0.38f, 12)), pierna, traje, new Vector3(0f, -0.015f * s, 0f), Quaternion.identity, S);
                g.Agregar(M(GeneradorMallas.Esfera(0.04f, 8)), pie, traje, Vector3.zero, Quaternion.identity, S);
                g.Agregar(M(GeneradorMallas.CajaBiselada(new Vector3(0.095f, 0.06f, 0.24f), 0.022f)), pie, detalle, new Vector3(0f, -0.022f * s, 0.055f * s), Quaternion.identity, S);
            }
        }

        // ------------------------------------------------------------ vestuario
        void Ropa(MallaArticulada g, Vestuario v)
        {
            float s = Escala, w = v.complexion;
            Transform B(Vestuario.Hueso h) => huesos[(int)h];
            Vector3 S = Vector3.one * s;

            foreach (var p in v.piezas)
            {
                if (p == null) continue;
                var mat = MaterialesPersonaje.Obtener(p.color, Acabado(p.material));
                Vector3 d = p.desplazamiento * s;
                Vector3 e = Vector3.Scale(S, p.escala);
                Transform H(Vestuario.Hueso porDefecto) => B(p.cambiarHueso ? p.hueso : porDefecto);

                switch (p.tipo)
                {
                    case Vestuario.TipoPieza.Capucha:
                        g.Agregar(M(GeneradorMallas.Torno(new[] { new Vector2(0.125f, -0.07f), new Vector2(0.14f, 0.02f), new Vector2(0.14f, 0.13f), new Vector2(0.115f, 0.22f), new Vector2(0.06f, 0.275f), new Vector2(0.005f, 0.285f) },
                            16, 55f, 305f, 1.05f, false, true)), H(Vestuario.Hueso.Cabeza), mat, new Vector3(0f, 0.035f * s, -0.012f * s) + d, Quaternion.identity, e);
                        // caída de la capucha sobre la nuca y los hombros
                        g.Agregar(M(GeneradorMallas.Torno(new[] { new Vector2(0.2f * w, -0.04f), new Vector2(0.15f * w, 0.05f), new Vector2(0.09f, 0.14f) }, 14, 60f, 300f, 0.85f, false, true)),
                            B(Vestuario.Hueso.Pecho), mat, new Vector3(0f, 0.24f * s, -0.01f * s) + d, Quaternion.identity, e);
                        break;

                    case Vestuario.TipoPieza.Turbante:
                        g.Agregar(M(GeneradorMallas.Torno(new[] { new Vector2(0.112f, 0.14f), new Vector2(0.125f, 0.17f), new Vector2(0.122f, 0.22f), new Vector2(0.095f, 0.26f), new Vector2(0.04f, 0.28f) }, 16, escalaZ: 1.02f)),
                            H(Vestuario.Hueso.Cabeza), mat, d, Quaternion.identity, e);
                        g.Agregar(M(GeneradorMallas.Anillo(0.108f, 0.018f, 0.035f, 1.02f)), H(Vestuario.Hueso.Cabeza), mat, new Vector3(0f, 0.16f * s, 0f) + d, Quaternion.Euler(-8f, 0f, 0f), e);
                        break;

                    case Vestuario.TipoPieza.Pelo:
                    {
                        float largo = p.dato > 0f ? p.dato : 0.25f;
                        // casquete de pelo: cubre coronilla, nuca y lados, y deja la cara libre
                        var perfil = new Vector2[8];
                        for (int k = 0; k < perfil.Length; k++)
                        {
                            float fi = Mathf.Deg2Rad * Mathf.Lerp(105f, 0f, k / (float)(perfil.Length - 1));
                            perfil[k] = new Vector2(Mathf.Sin(fi) * 0.107f, Mathf.Cos(fi) * 0.107f * 1.2f);
                        }
                        g.Agregar(M(GeneradorMallas.Torno(perfil, 16, 62f, 298f, 1.04f, false, true)), H(Vestuario.Hueso.Cabeza), mat, new Vector3(0f, 0.112f * s, -0.004f * s) + d, Quaternion.identity, e);
                        var mech = M(GeneradorMallas.Segmento(0.016f, 0.011f, largo, 7));
                        for (int i = 0; i < 7; i++)
                        {
                            float a = Mathf.Lerp(-80f, 80f, i / 6f);
                            Vector3 pos = new Vector3(Mathf.Sin(a * Mathf.Deg2Rad) * 0.098f, 0.13f, -Mathf.Cos(a * Mathf.Deg2Rad) * 0.092f) * s;
                            g.Agregar(mech, H(Vestuario.Hueso.Cabeza), mat, pos + d, Quaternion.Euler(18f, 0f, -a * 0.25f), e);
                        }
                        break;
                    }

                    case Vestuario.TipoPieza.Mascara:
                        g.Agregar(M(GeneradorMallas.Torno(new[] { new Vector2(0.104f, -0.005f), new Vector2(0.11f, 0.05f), new Vector2(0.104f, 0.105f) }, 12, -85f, 85f, 1.02f, false, true)),
                            H(Vestuario.Hueso.Cabeza), mat, new Vector3(0f, 0f, 0.004f * s) + d, Quaternion.identity, e);
                        break;

                    case Vestuario.TipoPieza.TuboNasal:
                        for (int lado = -1; lado <= 1; lado += 2)
                            g.Agregar(M(GeneradorMallas.Segmento(0.007f, 0.007f, 0.16f, 6)), H(Vestuario.Hueso.Cabeza), mat,
                                new Vector3(lado * 0.025f * s, 0.095f * s, 0.104f * s) + d, Quaternion.Euler(28f, 0f, -lado * 35f), e);
                        break;

                    case Vestuario.TipoPieza.Bufanda:
                        g.Agregar(M(GeneradorMallas.Anillo(0.055f, 0.03f, 0.075f, 0.95f)), H(Vestuario.Hueso.Cuello), mat, new Vector3(0f, 0.03f * s, 0f) + d, Quaternion.Euler(-6f, 0f, 0f), e);
                        g.Agregar(M(GeneradorMallas.Anillo(0.085f * w, 0.03f, 0.06f, 0.85f)), H(Vestuario.Hueso.Cuello), mat, new Vector3(0f, -0.02f * s, 0f) + d, Quaternion.Euler(-10f, 0f, 0f), e);
                        break;

                    case Vestuario.TipoPieza.Capa:
                    {
                        float largo = p.dato > 0f ? p.dato : 0.85f;
                        g.Agregar(M(GeneradorMallas.Torno(new[] { new Vector2(0.31f * w, -largo), new Vector2(0.26f * w, -largo * 0.55f), new Vector2(0.215f * w, -0.05f), new Vector2(0.205f * w, 0.15f), new Vector2(0.17f * w, 0.26f), new Vector2(0.09f, 0.315f) },
                            18, 62f, 298f, 0.78f, false, true)), H(Vestuario.Hueso.Pecho), mat, d, Quaternion.identity, e);
                        break;
                    }

                    case Vestuario.TipoPieza.Tunica:
                    {
                        float largo = p.dato > 0f ? p.dato : 0.85f;
                        g.Agregar(M(GeneradorMallas.Torno(new[] { new Vector2(0.3f * w, -largo), new Vector2(0.21f * w, -largo * 0.45f), new Vector2(0.165f * w, 0f), new Vector2(0.13f * w, 0.12f) },
                            18, escalaZ: 0.82f, tapar: false, dobleCara: true)), H(Vestuario.Hueso.Cadera), mat, d, Quaternion.identity, e);
                        break;
                    }

                    case Vestuario.TipoPieza.Cinturon:
                        g.Agregar(M(GeneradorMallas.Anillo(0.143f * w, 0.018f, 0.055f, 0.74f)), H(Vestuario.Hueso.Cadera), mat, new Vector3(0f, 0.04f * s, 0f) + d, Quaternion.identity, e);
                        g.Agregar(M(GeneradorMallas.CajaBiselada(new Vector3(0.06f, 0.05f, 0.02f), 0.008f)), H(Vestuario.Hueso.Cadera), mat, new Vector3(0f, 0.04f * s, 0.118f * w * s) + d, Quaternion.identity, e);
                        break;

                    case Vestuario.TipoPieza.Bandolera:
                        g.Agregar(M(GeneradorMallas.CajaBiselada(new Vector3(0.055f, 0.42f, 0.018f), 0.006f)), H(Vestuario.Hueso.Pecho), mat, new Vector3(0f, 0.15f * s, 0.118f * w * s) + d, Quaternion.Euler(-4f, 0f, 38f), e);
                        g.Agregar(M(GeneradorMallas.CajaBiselada(new Vector3(0.055f, 0.42f, 0.018f), 0.006f)), H(Vestuario.Hueso.Pecho), mat, new Vector3(0f, 0.15f * s, -0.118f * w * s) + d, Quaternion.Euler(4f, 0f, -38f), e);
                        for (int i = 0; i < 3; i++)
                            g.Agregar(M(GeneradorMallas.CajaBiselada(new Vector3(0.04f, 0.045f, 0.03f), 0.008f)), H(Vestuario.Hueso.Pecho), mat,
                                new Vector3((-0.07f + i * 0.05f) * s, (0.08f + i * 0.04f) * s, 0.128f * w * s) + d, Quaternion.Euler(-4f, 0f, 38f), e);
                        break;

                    case Vestuario.TipoPieza.Nervaduras:
                        Nervaduras(g, mat, w, s, d);
                        break;

                    case Vestuario.TipoPieza.Hombreras:
                        for (int lado = -1; lado <= 1; lado += 2)
                            g.Agregar(M(GeneradorMallas.Torno(new[] { new Vector2(0.075f, -0.035f), new Vector2(0.08f, 0.0f), new Vector2(0.06f, 0.035f), new Vector2(0.01f, 0.05f) }, 12, escalaZ: 1.1f)),
                                B(lado < 0 ? Vestuario.Hueso.BrazoI : Vestuario.Hueso.BrazoD), mat, new Vector3(lado * 0.01f * s, 0.01f * s, 0f) + d, Quaternion.Euler(0f, 0f, -lado * 18f), Vector3.Scale(e, new Vector3(w, 1f, w)));
                        break;

                    case Vestuario.TipoPieza.Pechera:
                        g.Agregar(M(GeneradorMallas.CajaBiselada(new Vector3(0.3f * w, 0.22f, 0.05f), 0.02f)), H(Vestuario.Hueso.Pecho), mat, new Vector3(0f, 0.16f * s, 0.105f * w * s) + d, Quaternion.Euler(-6f, 0f, 0f), e);
                        break;

                    case Vestuario.TipoPieza.Brazales:
                        for (int lado = -1; lado <= 1; lado += 2)
                            g.Agregar(M(GeneradorMallas.Segmento(0.05f * w, 0.042f * w, 0.13f, 10)), B(lado < 0 ? Vestuario.Hueso.AntebrazoI : Vestuario.Hueso.AntebrazoD), mat, new Vector3(0f, -0.07f * s, 0f) + d, Quaternion.identity, e);
                        break;

                    case Vestuario.TipoPieza.Botas:
                        for (int lado = -1; lado <= 1; lado += 2)
                        {
                            bool izq = lado < 0;
                            g.Agregar(M(GeneradorMallas.Segmento(0.066f * w, 0.06f * w, 0.22f, 12)), B(izq ? Vestuario.Hueso.PiernaI : Vestuario.Hueso.PiernaD), mat, new Vector3(0f, -0.17f * s, 0f) + d, Quaternion.identity, e);
                            g.Agregar(M(GeneradorMallas.CajaBiselada(new Vector3(0.105f, 0.07f, 0.26f), 0.025f)), B(izq ? Vestuario.Hueso.PieI : Vestuario.Hueso.PieD), mat, new Vector3(0f, -0.02f * s, 0.055f * s) + d, Quaternion.identity, e);
                        }
                        break;

                    case Vestuario.TipoPieza.Mochila:
                        g.Agregar(M(GeneradorMallas.CajaBiselada(new Vector3(0.26f * w, 0.3f, 0.12f), 0.035f)), H(Vestuario.Hueso.Pecho), mat, new Vector3(0f, 0.13f * s, -0.165f * w * s) + d, Quaternion.Euler(6f, 0f, 0f), e);
                        g.Agregar(M(GeneradorMallas.Segmento(0.045f, 0.045f, 0.28f * w, 10)), H(Vestuario.Hueso.Pecho), mat, new Vector3(0.14f * w * s, 0.31f * s, -0.16f * w * s) + d, Quaternion.Euler(0f, 0f, 90f), e);
                        break;

                    case Vestuario.TipoPieza.Funda:
                        g.Agregar(M(GeneradorMallas.CajaBiselada(new Vector3(0.03f, 0.22f, 0.05f), 0.01f)), H(Vestuario.Hueso.Cadera), mat, new Vector3(0.155f * w * s, -0.07f * s, 0.04f * s) + d, Quaternion.Euler(0f, 0f, 12f), e);
                        g.Agregar(M(GeneradorMallas.Segmento(0.014f, 0.014f, 0.08f, 8)), H(Vestuario.Hueso.Cadera), MaterialesPersonaje.Obtener(new Color(0.92f, 0.9f, 0.84f), MaterialesPersonaje.Acabado.MetalMate),
                            new Vector3(0.17f * w * s, 0.1f * s, 0.04f * s) + d, Quaternion.Euler(0f, 0f, 12f), e);
                        break;

                    case Vestuario.TipoPieza.Placa:
                        g.Agregar(M(GeneradorMallas.CajaBiselada(new Vector3(0.1f, 0.1f, 0.03f), 0.01f)), B(p.hueso), mat, d, Quaternion.identity, e);
                        break;
                }
            }
        }

        /// <summary>Costillas horizontales del destiltraje: pecho, brazos y piernas.</summary>
        void Nervaduras(MallaArticulada g, Material mat, float w, float s, Vector3 d)
        {
            Transform B(Vestuario.Hueso h) => huesos[(int)h];
            var anillo = M(GeneradorMallas.Anillo(1f, 0.08f, 0.16f, 1f, 14));
            void R(Transform hueso, float y, float radio, float escZ, float alto)
                => g.Agregar(anillo, hueso, mat, new Vector3(0f, y * s, 0f) + d, Quaternion.identity, new Vector3(radio * s, alto * s, radio * escZ * s));

            float[] alturas = { 0.04f, 0.09f, 0.14f, 0.19f };
            float[] radios = { 0.138f, 0.158f, 0.17f, 0.175f };
            for (int i = 0; i < alturas.Length; i++) R(B(Vestuario.Hueso.Pecho), alturas[i], radios[i] * w + 0.004f, 0.66f, 0.1f);
            R(B(Vestuario.Hueso.Columna), 0.08f, 0.11f * w, 0.72f, 0.1f);
            for (int lado = -1; lado <= 1; lado += 2)
            {
                bool izq = lado < 0;
                for (int i = 0; i < 3; i++) R(B(izq ? Vestuario.Hueso.BrazoI : Vestuario.Hueso.BrazoD), -0.07f - i * 0.06f, (0.049f - i * 0.003f) * w, 1f, 0.09f);
                for (int i = 0; i < 3; i++) R(B(izq ? Vestuario.Hueso.AntebrazoI : Vestuario.Hueso.AntebrazoD), -0.05f - i * 0.055f, (0.041f - i * 0.003f) * w, 1f, 0.08f);
                for (int i = 0; i < 4; i++) R(B(izq ? Vestuario.Hueso.MusloI : Vestuario.Hueso.MusloD), -0.08f - i * 0.075f, (0.073f - i * 0.004f) * w, 1f, 0.1f);
                for (int i = 0; i < 3; i++) R(B(izq ? Vestuario.Hueso.PiernaI : Vestuario.Hueso.PiernaD), -0.1f - i * 0.08f, (0.055f - i * 0.004f) * w, 1f, 0.1f);
            }
        }

        static MaterialesPersonaje.Acabado Acabado(Vestuario.Tejido t)
        {
            switch (t)
            {
                case Vestuario.Tejido.Cuero: return MaterialesPersonaje.Acabado.Cuero;
                case Vestuario.Tejido.Metal: return MaterialesPersonaje.Acabado.Metal;
                case Vestuario.Tejido.MetalMate: return MaterialesPersonaje.Acabado.MetalMate;
                case Vestuario.Tejido.Emisivo: return MaterialesPersonaje.Acabado.Emisivo;
                default: return MaterialesPersonaje.Acabado.Tela;
            }
        }
    }
}
