using System.Collections;
using KitComun;
using UnityEngine;

namespace DuneVR
{
    /// <summary>Objetivo que recibe impactos de armas de cuerpo o de fuego.</summary>
    public class RecibeGolpe : MonoBehaviour
    {
        public int Golpes { get; private set; }

        float ultimoGolpe = -10f;
        Renderer[] renderizadores;
        MaterialPropertyBlock bloque;
        Coroutine destello;
        Coroutine tambaleo;
        Transform cuerpoVisual;
        Quaternion rotBaseVisual = Quaternion.identity;
        bool rotBaseGuardada;

        void Awake()
        {
            renderizadores = GetComponentsInChildren<Renderer>(true);
            bloque = new MaterialPropertyBlock();
            cuerpoVisual = transform.Find("Robot (generado)");
            if (cuerpoVisual != null)
            {
                rotBaseVisual = cuerpoVisual.localRotation;
                rotBaseGuardada = true;
            }
        }

        void OnDisable()
        {
            LimpiarBloques();
            if (cuerpoVisual != null && rotBaseGuardada)
                cuerpoVisual.localRotation = rotBaseVisual;
        }

        public void Golpe(Vector3 punto, Vector3 direccion, float fuerza, string arma)
        {
            if (Time.time - ultimoGolpe < 0.12f) return;
            ultimoGolpe = Time.time;
            Golpes++;

            var muneco = GetComponent<MunecoPractica>();
            if (muneco != null)
                muneco.RegistrarGolpe(punto, Mathf.Clamp(fuerza * 2.5f, 7f, 18f));

            var rb = GetComponent<Rigidbody>();
            if (rb != null && !rb.isKinematic)
                rb.AddForce(direccion.normalized * Mathf.Clamp(fuerza, 0.5f, 12f), ForceMode.Impulse);

            if (destello != null) StopCoroutine(destello);
            destello = StartCoroutine(Destellar());

            if (cuerpoVisual == null)
            {
                cuerpoVisual = transform.Find("Robot (generado)");
                if (cuerpoVisual != null)
                {
                    rotBaseVisual = cuerpoVisual.localRotation;
                    rotBaseGuardada = true;
                }
            }

            if (muneco == null && cuerpoVisual != null && GetComponent<RobotHumanoide>() != null)
            {
                if (tambaleo != null) StopCoroutine(tambaleo);
                tambaleo = StartCoroutine(InclinarCuerpo(direccion));
            }

            Debug.Log("Dune VR: " + gameObject.name + " recibe golpe " + Golpes + " con " + arma + ".");
        }

        IEnumerator Destellar()
        {
            if (renderizadores == null || renderizadores.Length == 0) yield break;
            if (bloque == null) bloque = new MaterialPropertyBlock();

            foreach (var r in renderizadores)
            {
                if (r == null || r is ParticleSystemRenderer || r.GetComponent<TMPro.TMP_Text>() != null) continue;
                var mats = r.sharedMaterials;
                for (int i = 0; i < mats.Length; i++)
                {
                    var m = mats[i];
                    if (m == null || !m.HasProperty("_BaseColor")) continue;
                    r.GetPropertyBlock(bloque, i);
                    Color orig = m.GetColor("_BaseColor");
                    bloque.SetColor("_BaseColor", Color.Lerp(orig, Color.white, 0.65f));
                    r.SetPropertyBlock(bloque, i);
                }
            }

            yield return new WaitForSeconds(0.09f);
            LimpiarBloques();
        }

        void LimpiarBloques()
        {
            if (renderizadores == null) return;
            foreach (var r in renderizadores)
            {
                if (r == null || r is ParticleSystemRenderer || r.GetComponent<TMPro.TMP_Text>() != null) continue;
                int n = r.sharedMaterials.Length;
                for (int i = 0; i < n; i++) r.SetPropertyBlock(null, i);
            }
        }

        IEnumerator InclinarCuerpo(Vector3 direccion)
        {
            if (cuerpoVisual == null) yield break;
            if (!rotBaseGuardada)
            {
                rotBaseVisual = cuerpoVisual.localRotation;
                rotBaseGuardada = true;
            }

            Vector3 dirLocal = transform.InverseTransformDirection(direccion.sqrMagnitude > 0.01f ? direccion.normalized : transform.forward);
            dirLocal.y = 0f;
            if (dirLocal.sqrMagnitude < 0.001f) dirLocal = Vector3.forward;
            Vector3 eje = Vector3.Cross(Vector3.up, dirLocal.normalized);
            Quaternion inclinado = rotBaseVisual * Quaternion.AngleAxis(12f, eje);

            float t = 0f;
            while (t < 0.08f)
            {
                t += Time.deltaTime;
                cuerpoVisual.localRotation = Quaternion.Slerp(rotBaseVisual, inclinado, t / 0.08f);
                yield return null;
            }
            t = 0f;
            while (t < 0.22f)
            {
                t += Time.deltaTime;
                cuerpoVisual.localRotation = Quaternion.Slerp(inclinado, rotBaseVisual, t / 0.22f);
                yield return null;
            }
            cuerpoVisual.localRotation = rotBaseVisual;
        }
    }
}
