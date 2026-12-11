using System.Collections.Generic;
using UnityEngine;

namespace KitComun
{
    /// <summary>
    /// Kit común · Materiales de robot compartidos. Un material por color y acabado, reutilizado por todos los
    /// robots de la escena para que el SRP Batcher los agrupe. URP Lit para metal y emisivos, Simple Lit para tela.
    /// Los sombreadores tienen que estar en la build: el juego debe usar URP/Lit (con _EMISSION) y Simple Lit en algún material guardado.
    /// </summary>
    public static class MaterialesRobot
    {
        public enum Acabado { Metal, MetalMate, Tela, Cuero, Emisivo, Junta }

        static readonly Dictionary<(Color, Acabado), Material> cache = new Dictionary<(Color, Acabado), Material>();

        public static Material Obtener(Color color, Acabado acabado)
        {
            var clave = (color, acabado);
            if (cache.TryGetValue(clave, out var m) && m != null) return m;

            bool simple = acabado == Acabado.Tela || acabado == Acabado.Cuero;
            Shader s = Shader.Find(simple ? "Universal Render Pipeline/Simple Lit" : "Universal Render Pipeline/Lit");
            if (s == null) s = Shader.Find("Standard");
            m = new Material(s) { name = "Robot " + acabado + " " + ColorUtility.ToHtmlStringRGB(color), enableInstancing = true };
            m.hideFlags = HideFlags.DontSave;
            PonerColor(m, color);
            switch (acabado)
            {
                case Acabado.Metal: Ajustar(m, 0.62f, 0.75f); break;
                case Acabado.MetalMate: Ajustar(m, 0.35f, 0.55f); break;
                case Acabado.Junta: Ajustar(m, 0.45f, 0.85f); break;
                case Acabado.Tela: Ajustar(m, 0.05f, 0f); break;
                case Acabado.Cuero: Ajustar(m, 0.3f, 0f); break;
                case Acabado.Emisivo:
                    Ajustar(m, 0.8f, 0f);
                    m.EnableKeyword("_EMISSION");
                    m.SetColor("_EmissionColor", color * 2.4f);
                    m.globalIlluminationFlags = MaterialGlobalIlluminationFlags.EmissiveIsBlack;
                    break;
            }
            cache[clave] = m;
            return m;
        }

        static void PonerColor(Material m, Color c)
        {
            if (m.HasProperty("_BaseColor")) m.SetColor("_BaseColor", c);
            if (m.HasProperty("_Color")) m.SetColor("_Color", c);
        }

        static void Ajustar(Material m, float lisura, float metalico)
        {
            if (m.HasProperty("_Smoothness")) m.SetFloat("_Smoothness", lisura);
            if (m.HasProperty("_Glossiness")) m.SetFloat("_Glossiness", lisura);
            if (m.HasProperty("_Metallic")) m.SetFloat("_Metallic", metalico);
        }
    }
}
