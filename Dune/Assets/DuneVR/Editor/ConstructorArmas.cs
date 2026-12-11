using System.IO;
using KitComun;
using UnityEditor;
using UnityEngine;
using UnityEngine.XR.Interaction.Toolkit.Interactables;

namespace DuneVR.Herramientas
{
    public static partial class ConstructorDuneVR
    {
        [MenuItem("Dune VR/Crear armas de facción")]
        static void ArmasDeFaccion()
        {
            Directory.CreateDirectory(CarpetaPrefabs);

            var matRayo = Mat("Rayo láser Harkonnen", new Color(0.25f, 0.1f, 1f), 0.4f, 0f, new Color(0.25f, 0.1f, 1f), 2.5f);
            var matPistola = Mat("Metal pistola Atreides", new Color(0.70f, 0.78f, 0.82f), 0.72f, 0.65f);
            var matLaser = Mat("Metal láser Harkonnen", new Color(0.14f, 0.10f, 0.20f), 0.65f, 0.7f);
            var matCinturon = Mat("Cinturón Holtzman", new Color(0.16f, 0.24f, 0.38f), 0.4f, 0.35f);
            var matBurbuja = MatTransparente(ShaderLit, new Color(0.20f, 0.55f, 1f, 0.18f), null);
            Guardar(matBurbuja, CarpetaMat + "/Burbuja_Holtzman.mat");

            var pistola = CrearArmaFaccion("Pistola Atreides", ArmaDeFuego.TipoArma.Pistola, matPistola, matRayo, 0.16f);
            var laser = CrearArmaFaccion("Láser Harkonnen", ArmaDeFuego.TipoArma.Laser, matLaser, matRayo, 0.16f);
            var escudo = CrearEscudo(matCinturon, matBurbuja);

            var pp = PrefabUtility.SaveAsPrefabAsset(pistola, CarpetaPrefabs + "/Pistola_Atreides.prefab");
            var lp = PrefabUtility.SaveAsPrefabAsset(laser, CarpetaPrefabs + "/Laser_Harkonnen.prefab");
            var ep = PrefabUtility.SaveAsPrefabAsset(escudo, CarpetaPrefabs + "/Escudo_Holtzman.prefab");
            Object.DestroyImmediate(pistola);
            Object.DestroyImmediate(laser);
            Object.DestroyImmediate(escudo);

            var grupo = Grupo("Armas de facción");

            // Sietch Tabr: sobre la mesa de trabajo (-8, 0.90, -18)
            Colocar(pp, grupo, new Vector3(-7.4f, 0.98f, -18f), "Pistola Atreides (Sietch)");
            Colocar(ep, grupo, new Vector3(-8.5f, 0.95f, -18f), "Escudo Holtzman (Sietch)");

            // Residencia Atreides: mesa de armas en el patio
            Vector3 mesaAtreides = EnSuelo(CentroResidencia + new Vector3(6f, 0f, 12f));
            Bloque(grupo, "Mesa armas Atreides", mesaAtreides + new Vector3(0f, 0.45f, 0f), new Vector3(1.8f, 0.9f, 0.9f), piedraOscura, true);
            Colocar(pp, grupo, mesaAtreides + new Vector3(-0.4f, 0.98f, 0f), "Pistola residencia");
            Colocar(ep, grupo, mesaAtreides + new Vector3(0.45f, 0.95f, 0f), "Escudo residencia");

            // Fortaleza Harkonnen: mesa de armas en el patio
            Vector3 mesaHarkonnen = EnSuelo(CentroFortaleza + new Vector3(8f, 0f, 14f));
            Bloque(grupo, "Mesa armas Harkonnen", mesaHarkonnen + new Vector3(0f, 0.45f, 0f), new Vector3(1.8f, 0.9f, 0.9f), piedraHarkonnen, true);
            Colocar(lp, grupo, mesaHarkonnen + new Vector3(-0.4f, 0.98f, 0f), "Láser fortaleza");
            Colocar(ep, grupo, mesaHarkonnen + new Vector3(0.45f, 0.95f, 0f), "Escudo fortaleza");

            foreach (var muneco in Object.FindObjectsByType<MunecoPractica>(FindObjectsSortMode.None))
                if (muneco.GetComponent<RecibeGolpe>() == null) muneco.gameObject.AddComponent<RecibeGolpe>();

            foreach (var robot in Object.FindObjectsByType<RobotHumanoide>(FindObjectsSortMode.None))
                if (robot.name.StartsWith("Soldado Harkonnen") && robot.GetComponent<RecibeGolpe>() == null)
                    robot.gameObject.AddComponent<RecibeGolpe>();

            AssetDatabase.SaveAssets();
            Debug.Log("Dune VR: creados pistola Atreides, láser Harkonnen y escudo Holtzman.");
        }

        static GameObject CrearArmaFaccion(string nombre, ArmaDeFuego.TipoArma tipo, Material metalArma, Material matRayo, float largo)
        {
            var go = new GameObject(nombre);

            var cuerpo = GameObject.CreatePrimitive(PrimitiveType.Cube);
            cuerpo.name = "Cuerpo";
            cuerpo.transform.SetParent(go.transform, false);
            cuerpo.transform.localPosition = new Vector3(0f, 0f, 0.12f);
            cuerpo.transform.localScale = new Vector3(0.09f, 0.12f, largo);
            cuerpo.GetComponent<Renderer>().sharedMaterial = metalArma;

            var emp = GameObject.CreatePrimitive(PrimitiveType.Cube);
            emp.name = "Empuñadura";
            emp.transform.SetParent(go.transform, false);
            emp.transform.localPosition = new Vector3(0f, -0.10f, 0.02f);
            emp.transform.localRotation = Quaternion.Euler(-12f, 0f, 0f);
            emp.transform.localScale = new Vector3(0.08f, 0.16f, 0.07f);
            emp.GetComponent<Renderer>().sharedMaterial = metalArma;

            var boca = new GameObject("Boca").transform;
            boca.SetParent(go.transform, false);
            boca.localPosition = new Vector3(0f, 0f, largo + 0.16f);

            var rb = go.AddComponent<Rigidbody>();
            rb.mass = tipo == ArmaDeFuego.TipoArma.Pistola ? 0.8f : 1.1f;
            rb.interpolation = RigidbodyInterpolation.Interpolate;
            rb.collisionDetectionMode = CollisionDetectionMode.ContinuousDynamic;
            var grab = go.AddComponent<XRGrabInteractable>();
            grab.throwOnDetach = true;
            grab.movementType = XRBaseInteractable.MovementType.VelocityTracking;
            grab.useDynamicAttach = true;
            var arma = go.AddComponent<ArmaDeFuego>();
            arma.tipo = tipo;
            arma.materialRayo = matRayo;
            CapaRecursiva(go, CapaSinRayos);
            return go;
        }

        static GameObject CrearEscudo(Material material, Material transparente)
        {
            var go = new GameObject("Cinturón escudo Holtzman");
            var pieza = GameObject.CreatePrimitive(PrimitiveType.Cube);
            pieza.name = "Hebilla";
            pieza.transform.SetParent(go.transform, false);
            pieza.transform.localScale = new Vector3(0.16f, 0.06f, 0.24f);
            pieza.GetComponent<Renderer>().sharedMaterial = material;

            var rb = go.AddComponent<Rigidbody>();
            rb.mass = 0.45f;
            rb.interpolation = RigidbodyInterpolation.Interpolate;
            var grab = go.AddComponent<XRGrabInteractable>();
            grab.throwOnDetach = true;
            grab.movementType = XRBaseInteractable.MovementType.VelocityTracking;
            grab.useDynamicAttach = true;
            var escudo = go.AddComponent<EscudoHoltzman>();

            var burbujaGo = GameObject.CreatePrimitive(PrimitiveType.Sphere);
            burbujaGo.name = "Burbuja Holtzman";
            burbujaGo.transform.SetParent(go.transform, false);
            burbujaGo.transform.localScale = Vector3.one * 2.2f;
            var colBurbuja = burbujaGo.GetComponent<SphereCollider>();
            if (colBurbuja != null) colBurbuja.isTrigger = true;
            burbujaGo.GetComponent<Renderer>().sharedMaterial = transparente;
            burbujaGo.SetActive(false);
            escudo.ColocarBurbuja(burbujaGo.transform);
            CapaRecursiva(go, CapaSinRayos);
            return go;
        }

        static void Colocar(GameObject prefab, Transform padre, Vector3 posicion, string nombre)
        {
            var go = (GameObject)PrefabUtility.InstantiatePrefab(prefab, padre);
            go.name = nombre;
            go.transform.position = posicion;
            go.transform.rotation = Quaternion.identity;
        }
    }
}
