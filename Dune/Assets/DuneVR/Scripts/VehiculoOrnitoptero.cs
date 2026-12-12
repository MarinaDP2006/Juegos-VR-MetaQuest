using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.XR;

namespace DuneVR
{
    public class VehiculoOrnitoptero : MonoBehaviour
    {
        public Faccion faccion;
        public Transform asiento;
        public Transform[] alas;

        public bool Pilotado;
        public float Altura;

        readonly List<Behaviour> locomocion = new List<Behaviour>();
        Transform rig, cabeza, manoIzquierda, manoDerecha;
        Transform fuselaje;
        Transform padreOriginal;
        Vector3 velocidad;
        float alturaObjetivo;
        bool posado = true;
        Quaternion[] alasReposo;

        void Awake()
        {
            if (alas != null && alas.Length > 0)
            {
                alasReposo = new Quaternion[alas.Length];
                for (int i = 0; i < alas.Length; i++)
                    if (alas[i] != null) alasReposo[i] = alas[i].localRotation;
            }
            fuselaje = transform.Find("Fuselaje");
        }

        void Update()
        {
            if (JugadorVR.Instancia == null) return;
            if (rig == null)
            {
                rig = JugadorVR.Instancia.Raiz;
                cabeza = JugadorVR.Instancia.Cabeza;
                manoIzquierda = JugadorVR.Instancia.ManoIzquierda;
                manoDerecha = JugadorVR.Instancia.ManoDerecha;
            }
            if (!Pilotado)
            {
                if (asiento != null && distanciaAsiento() < 2.5f
                    && (EntradaVR.Mantenido(XRNode.LeftHand, EntradaVR.Boton.Empunadura)
                        || EntradaVR.Mantenido(XRNode.RightHand, EntradaVR.Boton.Empunadura)))
                    Subir();
                return;
            }

            if (EntradaVR.Pulsado(XRNode.RightHand, EntradaVR.Boton.Secundario)
                || EntradaVR.Pulsado(XRNode.LeftHand, EntradaVR.Boton.Secundario))
            {
                float suelo = Suelo();
                if (posado || Altura < 0.5f) Bajar();
                return;
            }

            Volar();
        }

        float distanciaAsiento()
        {
            if (rig == null || asiento == null) return float.MaxValue;
            return Vector3.Distance(rig.position, asiento.position);
        }

        void Subir()
        {
            if (rig == null || asiento == null) return;
            padreOriginal = rig.parent;
            LocomocionDune.Apagar(rig, locomocion);
            rig.SetParent(asiento, false);
            rig.localPosition = Vector3.zero;
            rig.localRotation = Quaternion.identity;
            Pilotado = true;
            posado = true;
            alturaObjetivo = Altura;
            EntradaVR.VibrarAmbas(0.28f, 0.18f);
        }

        void Bajar()
        {
            if (rig == null) return;
            rig.SetParent(padreOriginal != null ? padreOriginal : null, true);
            LocomocionDune.Encender(locomocion);
            Vector3 lado = transform.right * 3f;
            Vector3 punto = transform.position + lado;
            punto.y = SueloEn(punto.x, punto.z);
            rig.SetParent(null, true);
            if (JugadorVR.Instancia != null)
                JugadorVR.Instancia.LlevarA(punto, punto + transform.forward);
            Pilotado = false;
            posado = true;
            velocidad = Vector3.zero;
            EntradaVR.VibrarAmbas(0.28f, 0.18f);
        }

        void Volar()
        {
            Vector2 izq = EntradaVR.Joystick(XRNode.LeftHand);
            Vector2 der = EntradaVR.Joystick(XRNode.RightHand);
            float gatillo = Gatillo(XRNode.RightHand);

            float suelo = Suelo();
            Altura = Mathf.Max(0f, transform.position.y - suelo);

            float objetivoVertical = der.y;
            if (posado)
            {
                if (objetivoVertical > 0.35f) posado = false;
                if (posado) EntradaVR.Vibrar(XRNode.RightHand, 0.05f, 0.05f);
            }

            float avance = Mathf.Clamp(izq.y, -1f, 1f);
            float lateral = Mathf.Clamp(izq.x, -1f, 1f);
            float maximo = Mathf.Lerp(32f, 45f, gatillo);
            float factorVelocidad = posado ? 0f : Mathf.Max(4f, maximo * Mathf.Clamp01(Mathf.Abs(avance) + Mathf.Abs(lateral)));

            Vector3 objetivoVelocidad = posado ? Vector3.zero
                : transform.forward * avance * factorVelocidad
                  + transform.right * lateral * (factorVelocidad * 0.65f);
            if (!posado)
            {
                alturaObjetivo = Mathf.Clamp(transform.position.y + objetivoVertical * 12f * Time.deltaTime,
                    suelo, suelo + 300f);
                objetivoVelocidad.y = Mathf.Clamp((alturaObjetivo - transform.position.y) * 2f, -12f, 12f);
            }
            else
            {
                alturaObjetivo = suelo;
                objetivoVelocidad.y = 0f;
            }

            velocidad = Vector3.Lerp(velocidad, objetivoVelocidad, 1f - Mathf.Exp(-1.8f * Time.deltaTime));
            transform.position += velocidad * Time.deltaTime;

            float yaw = der.x;
            transform.Rotate(0f, yaw * (16f + velocidad.magnitude * 0.12f) * Time.deltaTime, 0f, Space.World);

            float sueloActual = SueloEn(transform.position.x, transform.position.z);
            if (transform.position.y < sueloActual + 0.55f)
            {
                if (!posado)
                {
                    transform.position = new Vector3(transform.position.x, sueloActual + 0.55f, transform.position.z);
                    EntradaVR.VibrarAmbas(0.32f, 0.22f);
                }
                posado = true;
                velocidad = Vector3.Lerp(velocidad, Vector3.zero, 1f - Mathf.Exp(-4f * Time.deltaTime));
            }
            if (transform.position.y > sueloActual + 300f)
                transform.position = new Vector3(transform.position.x, sueloActual + 300f, transform.position.z);

            Altura = Mathf.Max(0f, transform.position.y - sueloActual);

            if (fuselaje != null)
            {
                float alabeo = Mathf.Clamp(-der.x * 14f - lateral * 10f, -28f, 28f);
                Quaternion q = Quaternion.Euler(0f, 0f, alabeo);
                fuselaje.localRotation = Quaternion.Lerp(fuselaje.localRotation, q,
                    1f - Mathf.Exp(-4f * Time.deltaTime));
            }

            BatirAlas(velocidad.magnitude);
        }

        void BatirAlas(float velocidad)
        {
            if (alas == null) return;
            float frecuencia = posado ? 0f : 2.2f + velocidad * 0.16f;
            for (int i = 0; i < alas.Length; i++)
            {
                if (alas[i] == null) continue;
                Quaternion baseQ = alasReposo != null && i < alasReposo.Length ? alasReposo[i] : alas[i].localRotation;
                float angulo = posado ? 0f : Mathf.Sin(Time.time * frecuencia * Mathf.PI * 2f + i * 0.55f) * 18f;
                alas[i].localRotation = baseQ * Quaternion.Euler(0f, 0f, angulo);
            }
        }

        float Gatillo(XRNode nodo)
        {
            var d = InputDevices.GetDeviceAtXRNode(nodo);
            float v;
            return d.isValid && d.TryGetFeatureValue(CommonUsages.trigger, out v) ? v : 0f;
        }

        float Suelo()
        {
            if (Terrain.activeTerrain != null)
                return Terrain.activeTerrain.SampleHeight(transform.position) + Terrain.activeTerrain.transform.position.y;
            return transform.position.y;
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
