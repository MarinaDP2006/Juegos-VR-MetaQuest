using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.XR;

namespace DuneVR
{
    public class MonturaGusano : MonoBehaviour
    {
        public Transform lomo;
        public Transform[] garfios;
        public Transform[] segmentos;

        public bool Montado;
        public float Velocidad;

        Transform rig, manoIzquierda, manoDerecha;
        Transform padreOriginal;
        readonly List<Behaviour> locomocion = new List<Behaviour>();
        bool agarroIzquierdo, agarroDerecho;
        float tiempoSinGarfios;
        Vector3 velocidadObj;
        float[] baseSegmento;
        float distanciaSegmento = 3.2f;

        void Update()
        {
            if (JugadorVR.Instancia == null) return;
            rig = JugadorVR.Instancia.Raiz;
            manoIzquierda = JugadorVR.Instancia.ManoIzquierda;
            manoDerecha = JugadorVR.Instancia.ManoDerecha;

            if (!Montado)
            {
                IntentarSubir();
                Velocidad = 0f;
                OndularQuieto();
                return;
            }

            LeerAgarradas();
            if ((EntradaVR.Pulsado(XRNode.RightHand, EntradaVR.Boton.Secundario)
                 || EntradaVR.Pulsado(XRNode.LeftHand, EntradaVR.Boton.Secundario))
                || (!agarroIzquierdo && !agarroDerecho && tiempoSinGarfios >= 1.5f))
            {
                Bajar();
                return;
            }

            float objetivo = 6f;
            if (agarroIzquierdo && agarroDerecho)
            {
                Vector3 media = (manoIzquierda.position + manoDerecha.position) * 0.5f;
                float avance = Vector3.Dot(media - transform.position, transform.forward);
                objetivo = Mathf.Lerp(6f, 18f, Mathf.Clamp01((avance + 0.3f) / 1.2f));

                float diferencia = manoIzquierda.position.y - manoDerecha.position.y;
                float giro = Mathf.Clamp(diferencia * 2.2f, -1f, 1f);
                transform.Rotate(0f, giro * 18f * Time.deltaTime, 0f, Space.World);
            }

            Velocidad = Mathf.Lerp(Velocidad, objetivo, 1f - Mathf.Exp(-1.2f * Time.deltaTime));
            Vector3 plano = transform.forward * Velocidad;
            float suelo = SueloEn(transform.position.x, transform.position.z);
            transform.position = Vector3.Lerp(transform.position,
                new Vector3(transform.position.x + plano.x * Time.deltaTime,
                    suelo,
                    transform.position.z + plano.z * Time.deltaTime),
                1f - Mathf.Exp(-6f * Time.deltaTime));

            OndularEnMovimiento();
            Polvo(Velocidad);
        }

        void LeerAgarradas()
        {
            bool antesI = agarroIzquierdo, antesD = agarroDerecho;
            agarroIzquierdo = garfioCercano(manoIzquierda) != null
                && EntradaVR.Mantenido(XRNode.LeftHand, EntradaVR.Boton.Empunadura);
            agarroDerecho = garfioCercano(manoDerecha) != null
                && EntradaVR.Mantenido(XRNode.RightHand, EntradaVR.Boton.Empunadura);

            if (!agarroIzquierdo) SoltarMano(XRNode.LeftHand);
            if (!agarroDerecho) SoltarMano(XRNode.RightHand);
            if (agarroIzquierdo) ForzarMano(XRNode.LeftHand);
            if (agarroDerecho) ForzarMano(XRNode.RightHand);

            if (!agarroIzquierdo && !agarroDerecho) tiempoSinGarfios += Time.deltaTime;
            else tiempoSinGarfios = 0f;

            if (antesI && !agarroIzquierdo) SoltarMano(XRNode.LeftHand);
            if (antesD && !agarroDerecho) SoltarMano(XRNode.RightHand);
        }

        void IntentarSubir()
        {
            if (lomo == null || rig == null) return;
            Transform garfio = garfioCercano(manoIzquierda);
            XRNode nodo = XRNode.LeftHand;
            if (garfio == null)
            {
                garfio = garfioCercano(manoDerecha);
                nodo = XRNode.RightHand;
            }
            if (garfio == null) return;
            if (!EntradaVR.Mantenido(nodo, EntradaVR.Boton.Empunadura)) return;

            padreOriginal = rig.parent;
            LocomocionDune.Apagar(rig, locomocion);
            rig.SetParent(lomo, false);
            rig.localPosition = Vector3.zero;
            rig.localRotation = Quaternion.identity;
            Montado = true;
            tiempoSinGarfios = 0f;
            ForzarMano(nodo);
            if (nodo == XRNode.LeftHand) agarroIzquierdo = true;
            else agarroDerecho = true;
        }

        Transform garfioCercano(Transform mano)
        {
            if (garfios == null || garfios.Length == 0 || mano == null) return null;
            Transform cerca = null;
            float distancia = 0.7f;
            foreach (var g in garfios)
            {
                if (g == null) continue;
                // distancia a la barra entera del garfio (mide 2,8 m: se coge desde la arena por abajo y montado por arriba)
                Vector3 a = g.position - g.up * 1.4f, b = g.position + g.up * 1.4f;
                float t = Mathf.Clamp01(Vector3.Dot(mano.position - a, b - a) / (b - a).sqrMagnitude);
                float d = Vector3.Distance(mano.position, a + (b - a) * t);
                if (d < distancia)
                {
                    distancia = d;
                    cerca = g;
                }
            }
            return cerca;
        }

        void Bajar()
        {
            if (rig == null) return;
            rig.SetParent(padreOriginal != null ? padreOriginal : null, true);
            LocomocionDune.Encender(locomocion);
            rig.SetParent(null, true);
            Vector3 punto = transform.position - transform.right * 3f;
            punto.y = SueloEn(punto.x, punto.z);
            if (JugadorVR.Instancia != null)
                JugadorVR.Instancia.LlevarA(punto, punto + transform.forward);
            Montado = false;
            Velocidad = 0f;
            agarroIzquierdo = false;
            agarroDerecho = false;
            SoltarMano(XRNode.LeftHand);
            SoltarMano(XRNode.RightHand);
        }

        void ForzarMano(XRNode nodo)
        {
            Transform pose = nodo == XRNode.LeftHand ? manoIzquierda : manoDerecha;
            if (pose == null) return;
            var mano = LocomocionDune.Mano(nodo);
            if (mano != null) mano.Forzar(1f, 1f, 0.8f);
        }

        void SoltarMano(XRNode nodo)
        {
            Transform pose = nodo == XRNode.LeftHand ? manoIzquierda : manoDerecha;
            if (pose == null) return;
            var mano = LocomocionDune.Mano(nodo);
            if (mano != null) mano.Soltar();
        }

        void OndularEnMovimiento()
        {
            if (segmentos == null) return;
            if (baseSegmento == null || baseSegmento.Length != segmentos.Length)
                baseSegmento = new float[segmentos.Length];

            Vector3 delante = transform.position;
            for (int i = 0; i < segmentos.Length; i++)
            {
                if (segmentos[i] == null) continue;
                float separacion = i == 0 ? 0f : distanciaSegmento;
                Vector3 objetivo = i == 0 ? transform.position
                    : delante - transform.forward * separacion;
                objetivo.y = SueloEn(objetivo.x, objetivo.z) + 1.3f
                    + Mathf.Sin(Time.time * 2f - i * 0.62f) * Mathf.Min(0.7f, Velocidad * 0.025f);
                objetivo.x += Mathf.Cos(Time.time * 1.7f - i * 0.55f) * 0.32f;
                segmentos[i].position = Vector3.Lerp(segmentos[i].position, objetivo,
                    1f - Mathf.Exp(-5f * Time.deltaTime));
                Vector3 dir = i == 0 ? transform.forward : segmentos[i].position - objetivo;
                if (dir.sqrMagnitude > 0.01f)
                    segmentos[i].rotation = Quaternion.LookRotation(dir.normalized, Vector3.up);
                delante = segmentos[i].position;
            }
        }

        void OndularQuieto()
        {
            if (segmentos == null) return;
            for (int i = 0; i < segmentos.Length; i++)
                if (segmentos[i] != null)
                    segmentos[i].localPosition += Vector3.zero;
        }

        void Polvo(float velocidad)
        {
            Transform hijo = transform.Find("Polvo");
            if (hijo == null) return;
            var ps = hijo.GetComponent<ParticleSystem>();
            if (ps == null) return;
            var e = ps.emission;
            e.rateOverTime = velocidad > 1f ? Mathf.Lerp(4f, 24f, (velocidad - 1f) / 17f) : 0f;
        }

        float SueloEn(float x, float z)
        {
            if (Terrain.activeTerrain != null)
                return Terrain.activeTerrain.SampleHeight(new Vector3(x, 0f, z)) + Terrain.activeTerrain.transform.position.y;
            return 0f;
        }

        static bool Contiene(string texto, string parte) =>
            texto.IndexOf(parte, StringComparison.OrdinalIgnoreCase) >= 0;
    }
}
