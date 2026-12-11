using System;
using System.Linq;
using UnityEditor;
using UnityEditor.Build;
using UnityEditor.XR.Management;
using UnityEditor.XR.Management.Metadata;
using UnityEditor.XR.OpenXR.Features;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;
using UnityEngine.XR.Management;
using UnityEngine.XR.OpenXR;

namespace DuneVR.Herramientas
{
    /// <summary>
    /// Menú «Dune VR › Configurar URP para Quest»: crea el URP Asset y el Universal Renderer de Quest,
    /// los asigna en Graphics y en todos los niveles de Quality, y deja Android listo (Vulkan, IL2CPP, ARM64).
    ///
    /// Valores del plan de migración (Unity, «Optimize for untethered XR devices in URP», y Meta,
    /// «Unity OpenXR settings»): Forward, MSAA 4x, sin HDR, sin postproceso, sin texturas de profundidad
    /// ni de color opaco, sombras solo del sol y cortas, 4 luces adicionales sin sombras, SRP Batcher.
    ///
    /// Los ajustes se escriben por nombre de campo serializado, para no depender de qué propiedades
    /// públicas tenga cada versión de URP. Si un campo no existe, se avisa en la consola y se sigue.
    /// También asigna OpenXR para Android y habilita los perfiles de entrada de Quest 2/3.
    /// </summary>
    public static class ConfiguradorURPQuest
    {
        const string Carpeta = "Assets/DuneVR/Configuracion";
        const string RutaAsset = Carpeta + "/URP_Quest.asset";
        const string RutaRenderer = Carpeta + "/URP_Quest_Renderer.asset";
        const string CarpetaXR = "Assets/XR/Settings";
        const string RutaAjustesXR = CarpetaXR + "/XRGeneralSettingsPerBuildTarget.asset";
        static readonly string[] FuncionesQuest =
        {
            "com.unity.openxr.feature.input.oculustouch",
            "com.unity.openxr.feature.input.metaquestpro",
            "com.unity.openxr.feature.input.metaquestplus",
            "com.unity.openxr.feature.metaquest"
        };

        [MenuItem("Dune VR/Configurar URP para Quest", priority = 0)]
        public static void Configurar()
        {
            if (!AssetDatabase.IsValidFolder(Carpeta)) AssetDatabase.CreateFolder("Assets/DuneVR", "Configuracion");

            var renderer = AssetDatabase.LoadAssetAtPath<UniversalRendererData>(RutaRenderer);
            if (renderer == null)
            {
                renderer = ScriptableObject.CreateInstance<UniversalRendererData>();
                AssetDatabase.CreateAsset(renderer, RutaRenderer);
            }
            var r = new SerializedObject(renderer);
            Poner(r, "m_RenderingMode", 0);              // Forward: MSAA y GPU por teselas
            Poner(r, "m_IntermediateTextureMode", 0);    // Auto
            Nulo(r, "postProcessData");                  // postproceso desactivado
            Nulo(r, "m_PostProcessData");
            r.ApplyModifiedPropertiesWithoutUndo();

            var asset = AssetDatabase.LoadAssetAtPath<UniversalRenderPipelineAsset>(RutaAsset);
            if (asset == null)
            {
                asset = UniversalRenderPipelineAsset.Create(renderer);
                AssetDatabase.CreateAsset(asset, RutaAsset);
            }
            var a = new SerializedObject(asset);
            Poner(a, "m_MSAA", 4);
            Poner(a, "m_SupportsHDR", false);
            Poner(a, "m_RequireDepthTexture", false);
            Poner(a, "m_RequireOpaqueTexture", false);
            Poner(a, "m_SupportsTerrainHoles", false);
            Poner(a, "m_RenderScale", 1f);
            Poner(a, "m_UseSRPBatcher", true);
            Poner(a, "m_MainLightShadowsSupported", true);
            Poner(a, "m_MainLightShadowmapResolution", 2048);
            Poner(a, "m_ShadowDistance", 60f);
            Poner(a, "m_ShadowCascadeCount", 2);
            Poner(a, "m_SoftShadowsSupported", false);
            Poner(a, "m_AdditionalLightsRenderingMode", 1);   // por píxel
            Poner(a, "m_AdditionalLightsPerObjectLimit", 4);
            Poner(a, "m_AdditionalLightShadowsSupported", false);
            a.ApplyModifiedPropertiesWithoutUndo();
            EditorUtility.SetDirty(asset);
            EditorUtility.SetDirty(renderer);

            // el mismo asset en Graphics y en todos los niveles de Quality
            GraphicsSettings.defaultRenderPipeline = asset;
            int nivel = QualitySettings.GetQualityLevel();
            for (int i = 0; i < QualitySettings.names.Length; i++)
            {
                QualitySettings.SetQualityLevel(i, false);
                QualitySettings.renderPipeline = asset;
            }
            QualitySettings.SetQualityLevel(nivel, false);

            // Android para Quest
            PlayerSettings.colorSpace = ColorSpace.Linear;
            PlayerSettings.SetUseDefaultGraphicsAPIs(BuildTarget.Android, false);
            PlayerSettings.SetGraphicsAPIs(BuildTarget.Android, new[] { GraphicsDeviceType.Vulkan });
            PlayerSettings.SetScriptingBackend(NamedBuildTarget.Android, ScriptingImplementation.IL2CPP);
            PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARM64;
            if (PlayerSettings.Android.minSdkVersion < AndroidSdkVersions.AndroidApiLevel32)
                PlayerSettings.Android.minSdkVersion = AndroidSdkVersions.AndroidApiLevel32;

            ConfigurarOpenXRQuest();
            AssetDatabase.SaveAssets();
            Selection.activeObject = asset;
            Debug.Log("Dune VR: URP y OpenXR configurados para Meta Quest 2/3 (" + RutaAsset + ").");
        }

        static void ConfigurarOpenXRQuest()
        {
            if (!AssetDatabase.IsValidFolder("Assets/XR"))
                AssetDatabase.CreateFolder("Assets", "XR");
            if (!AssetDatabase.IsValidFolder(CarpetaXR))
                AssetDatabase.CreateFolder("Assets/XR", "Settings");

            string[] guids = AssetDatabase.FindAssets("t:XRGeneralSettingsPerBuildTarget");
            var porPlataforma = guids.Length > 0
                ? AssetDatabase.LoadAssetAtPath<XRGeneralSettingsPerBuildTarget>(AssetDatabase.GUIDToAssetPath(guids[0]))
                : null;
            if (porPlataforma == null)
            {
                porPlataforma = ScriptableObject.CreateInstance<XRGeneralSettingsPerBuildTarget>();
                AssetDatabase.CreateAsset(porPlataforma, RutaAjustesXR);
            }
            EditorBuildSettings.AddConfigObject(XRGeneralSettings.settingsKey, porPlataforma, true);

            if (!porPlataforma.HasSettingsForBuildTarget(BuildTargetGroup.Android))
                porPlataforma.CreateDefaultSettingsForBuildTarget(BuildTargetGroup.Android);
            if (!porPlataforma.HasManagerSettingsForBuildTarget(BuildTargetGroup.Android))
                porPlataforma.CreateDefaultManagerSettingsForBuildTarget(BuildTargetGroup.Android);

            var ajustesGenerales = porPlataforma.SettingsForBuildTarget(BuildTargetGroup.Android);
            var administrador = ajustesGenerales.Manager;
            ajustesGenerales.InitManagerOnStart = true;
            administrador.automaticLoading = true;
            administrador.automaticRunning = true;

            bool openXRAsignado = administrador.activeLoaders.Any(cargador => cargador is OpenXRLoader);
            if (!openXRAsignado &&
                !XRPackageMetadataStore.AssignLoader(administrador, typeof(OpenXRLoader).FullName, BuildTargetGroup.Android))
                throw new InvalidOperationException("No se pudo asignar OpenXR Loader para Android.");

            FeatureHelpers.RefreshFeatures(BuildTargetGroup.Android);
            foreach (string id in FuncionesQuest)
            {
                var funcion = FeatureHelpers.GetFeatureWithIdForBuildTarget(BuildTargetGroup.Android, id);
                if (funcion == null)
                    throw new InvalidOperationException("No se encontró la función OpenXR de Quest: " + id);
                funcion.enabled = true;
                EditorUtility.SetDirty(funcion);
            }

            EditorUtility.SetDirty(ajustesGenerales);
            EditorUtility.SetDirty(administrador);
            EditorUtility.SetDirty(porPlataforma);
        }

        static void Poner(SerializedObject o, string campo, int valor)
        {
            var p = o.FindProperty(campo);
            if (p == null) { Falta(o, campo); return; }
            p.intValue = valor;   // en los enum se escribe el valor (MSAA 4, sombras 2048), no el índice
        }

        static void Poner(SerializedObject o, string campo, float valor)
        {
            var p = o.FindProperty(campo);
            if (p == null) { Falta(o, campo); return; }
            p.floatValue = valor;
        }

        static void Poner(SerializedObject o, string campo, bool valor)
        {
            var p = o.FindProperty(campo);
            if (p == null) { Falta(o, campo); return; }
            p.boolValue = valor;
        }

        static void Nulo(SerializedObject o, string campo)
        {
            var p = o.FindProperty(campo);
            if (p != null && p.propertyType == SerializedPropertyType.ObjectReference) p.objectReferenceValue = null;
        }

        static void Falta(SerializedObject o, string campo) =>
            Debug.LogWarning("Dune VR: el campo «" + campo + "» no existe en " + o.targetObject.GetType().Name + " de esta versión de URP. Revísalo a mano en el inspector.");
    }
}
