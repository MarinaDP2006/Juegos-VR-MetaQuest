using UnityEngine;

namespace DuneVR
{
    /// <summary>
    /// Gusano de arena (README, apartado 5). Encuentros aleatorios: si tus pisadas llaman demasiado,
    /// uno viene bajo la arena hacia ti. Encuentros programados: Invocar() desde una misión.
    /// No entra en la roca: si llegas a ella a tiempo, ronda un rato y se va.
    /// Si te alcanza en la arena, emerge, el traje se daña (y se repara solo) y vuelves al último punto seguro.
    /// Montar gusanos queda fuera de este prototipo: depende de la facción y aún no está diseñado.
    /// </summary>
    public class GusanoArena : MonoBehaviour
    {
        public enum Estado { Dormido, Acercandose, Rondando, Emergiendo }

        [Header("Aspecto (lo asigna el constructor)")]
        public Material matPiel;
        public Material matBoca;
        public ParticleSystem polvo;
        public AudioSource retumbo;

        [Header("Comportamiento")]
        public float distanciaDeAparicion = 140f;
        public float velocidad = 15f;
        public float distanciaDeAtaque = 10f;
        public float segundosRondandoAntesDeIrse = 6f;
        public float esperaEntreEncuentros = 40f;
        public float danoAlTraje = 0.5f;
        public float diametro = 9f;
        public float alturaEmergido = 24f;

        public Estado EstadoActual { get; private set; } = Estado.Dormido;
        /// <summary>0..1, para la muñeca: lo cerca que está.</summary>
        public float Proximidad { get; private set; }

        Transform cuerpo, monticulo;
        Transform[] petalos;
        float tiempoEstado, siguientePermitido, proximaVibracion;
        bool fundidoLanzado;
        Vector3 puntoEmersion, dirEmersion;

        void Awake()
        {
            if (retumbo != null && retumbo.clip == null) retumbo.clip = SonidoProcedural.Retumbo();
            ConstruirCuerpo();
            Mostrar(false);
        }

        // ---------------------------------------------------------------- aspecto
        void ConstruirCuerpo()
        {
            cuerpo = new GameObject("Cuerpo").transform;
            cuerpo.SetParent(transform, false);
            int segmentos = 7;
            for (int i = 0; i < segmentos; i++)
            {
                // anillos ligeramente más estrechos hacia la boca: silueta legible a distancia
                float d = diametro * Mathf.Lerp(1f, 0.92f, i / (float)segmentos);
                var s = Pieza(PrimitiveType.Cylinder, cuerpo, "Anillo " + i, matPiel);
                s.localScale = new Vector3(d, alturaEmergido / segmentos * 0.5f, d);
                s.localPosition = Vector3.up * (alturaEmergido / segmentos * (i + 0.5f));
            }
            var boca = Pieza(PrimitiveType.Cylinder, cuerpo, "Garganta", matBoca);
            boca.localScale = new Vector3(diametro * 0.7f, 0.2f, diametro * 0.7f);
            boca.localPosition = Vector3.up * (alturaEmergido + 0.05f);
            petalos = new Transform[3];
            for (int i = 0; i < 3; i++)
            {
                var bisagra = new GameObject("Bisagra " + i).transform;
                bisagra.SetParent(cuerpo, false);
                bisagra.localPosition = Vector3.up * alturaEmergido;
                bisagra.localRotation = Quaternion.Euler(0f, i * 120f, 0f);
                var p = Pieza(PrimitiveType.Cube, bisagra, "Pétalo " + i, matPiel);
                p.localScale = new Vector3(diametro * 0.75f, 0.6f, diametro * 0.55f);
                p.localPosition = new Vector3(0f, 0f, diametro * 0.3f);
                petalos[i] = bisagra;
            }

            monticulo = Pieza(PrimitiveType.Sphere, transform, "Montículo de arena", matPiel);
            monticulo.localScale = new Vector3(diametro * 1.3f, 2.2f, diametro * 2f);
        }

        static Transform Pieza(PrimitiveType tipo, Transform padre, string nombre, Material m)
        {
            var o = GameObject.CreatePrimitive(tipo);
            o.name = nombre;
            Destroy(o.GetComponent<Collider>());
            o.transform.SetParent(padre, false);
            var r = o.GetComponent<MeshRenderer>();
            if (m != null) r.sharedMaterial = m;
            r.shadowCastingMode = UnityEngine.Rendering.ShadowCastingMode.Off;
            return o.transform;
        }

        void Mostrar(bool bajoArena, bool emergido = false)
        {
            monticulo.gameObject.SetActive(bajoArena);
            cuerpo.gameObject.SetActive(emergido);
            if (polvo != null)
            {
                var e = polvo.emission;
                e.enabled = bajoArena || emergido;
            }
            if (retumbo != null)
            {
                if ((bajoArena || emergido) && !retumbo.isPlaying) retumbo.Play();
                if (!bajoArena && !emergido) retumbo.Stop();
            }
        }

        // ---------------------------------------------------------------- llamadas
        /// <summary>Encuentro programado: el gusano sale desde un punto concreto.</summary>
        public void Invocar(Vector3 desde)
        {
            transform.position = SueloEn(desde);
            Cambiar(Estado.Acercandose);
        }

        void LlamadoPorPisadas()
        {
            var j = JugadorVR.Instancia;
            // aparece lejos, hacia mar abierto: en la dirección opuesta al último punto seguro
            Vector3 lejos = j.Pies - RuidoPisadas.Instancia.UltimoPuntoSeguro;
            lejos.y = 0f;
            if (lejos.sqrMagnitude < 1f) lejos = j.Cabeza.forward;
            lejos.y = 0f;
            lejos = Quaternion.Euler(0f, Random.Range(-40f, 40f), 0f) * lejos.normalized;
            Invocar(j.Pies + lejos * distanciaDeAparicion);
            GestorPartida.Instancia?.Avisar("Algo se mueve bajo la arena");
        }

        void Cambiar(Estado e)
        {
            EstadoActual = e;
            tiempoEstado = 0f;
            fundidoLanzado = false;
            Mostrar(e == Estado.Acercandose || e == Estado.Rondando, e == Estado.Emergiendo);
        }

        // ---------------------------------------------------------------- bucle
        void Update()
        {
            tiempoEstado += Time.deltaTime;
            var j = JugadorVR.Instancia;
            var ruido = RuidoPisadas.Instancia;
            if (j == null || ruido == null) return;

            Vector3 objetivo = j.Pies;
            Vector3 plano = objetivo - transform.position;
            plano.y = 0f;
            float distancia = plano.magnitude;
            Proximidad = EstadoActual == Estado.Dormido ? 0f : Mathf.Clamp01(1f - distancia / distanciaDeAparicion);

            switch (EstadoActual)
            {
                case Estado.Dormido:
                    if (Time.time >= siguientePermitido && ruido.Atraccion >= 1f) LlamadoPorPisadas();
                    break;

                case Estado.Acercandose:
                case Estado.Rondando:
                    Vibrar(distancia);
                    if (distancia <= distanciaDeAtaque && ruido.SobreArena) { Emerger(plano); break; }

                    Vector3 paso = plano.normalized * velocidad * Time.deltaTime;
                    Vector3 siguiente = transform.position + paso;
                    bool roca = Superficie.Bajo(siguiente + Vector3.up * 60f, out Superficie.Tipo tipo, out _, 120f) && tipo == Superficie.Tipo.Roca;
                    if (!roca && distancia > 1f)
                    {
                        transform.position = SueloEn(siguiente);
                        if (plano.sqrMagnitude > 0.01f) transform.rotation = Quaternion.LookRotation(plano);
                        if (EstadoActual == Estado.Rondando) Cambiar(Estado.Acercandose);
                    }
                    else if (EstadoActual != Estado.Rondando) Cambiar(Estado.Rondando);
                    else if (tiempoEstado > segundosRondandoAntesDeIrse) Irse("El gusano se aleja");
                    break;

                case Estado.Emergiendo:
                    AnimarEmersion();
                    break;
            }
        }

        void Emerger(Vector3 plano)
        {
            dirEmersion = plano.sqrMagnitude > 0.01f ? plano.normalized : Vector3.forward;
            // emerge delante de ti, no encima: se ve entero y no marea
            puntoEmersion = SueloEn(JugadorVR.Instancia.Pies - dirEmersion * 9f);
            transform.position = puntoEmersion;
            transform.rotation = Quaternion.LookRotation(dirEmersion);
            Cambiar(Estado.Emergiendo);
            EntradaVR.VibrarAmbas(1f, 0.8f);
        }

        void AnimarEmersion()
        {
            const float subir = 1.6f, total = 4.5f;
            float t = tiempoEstado;
            float alto = t < subir ? Mathf.SmoothStep(0f, 1f, t / subir)
                       : t > total - 1.5f ? Mathf.SmoothStep(1f, 0f, (t - (total - 1.5f)) / 1.5f)
                       : 1f;
            cuerpo.localPosition = Vector3.down * alturaEmergido * (1f - alto);
            // se arquea hacia el jugador
            cuerpo.localRotation = Quaternion.Euler(Mathf.Lerp(0f, 18f, alto), 0f, 0f);
            float apertura = Mathf.SmoothStep(0f, 55f, Mathf.InverseLerp(0.8f, subir, t));
            for (int i = 0; i < petalos.Length; i++)
                petalos[i].localRotation = Quaternion.Euler(0f, i * 120f, 0f) * Quaternion.Euler(-apertura, 0f, 0f);

            if (!fundidoLanzado && t > subir + 0.3f && VelaPantalla.Instancia != null)
            {
                fundidoLanzado = true;
                VelaPantalla.Instancia.FundidoCon(() =>
                {
                    TrajeDestilador.Instancia?.Danar(danoAlTraje);
                    JugadorVR.Instancia.LlevarA(RuidoPisadas.Instancia.UltimoPuntoSeguro, puntoEmersion);
                    GestorPartida.Instancia?.Avisar("El gusano te ha alcanzado");
                }, 0.5f);
            }
            if (t >= total) Irse(null);
        }

        void Irse(string aviso)
        {
            if (!string.IsNullOrEmpty(aviso)) GestorPartida.Instancia?.Avisar(aviso);
            RuidoPisadas.Instancia?.Calmar();
            siguientePermitido = Time.time + esperaEntreEncuentros;
            cuerpo.localPosition = Vector3.zero;
            Cambiar(Estado.Dormido);
        }

        void Vibrar(float distancia)
        {
            if (Time.time < proximaVibracion) return;
            float cerca = Mathf.Clamp01(1f - distancia / distanciaDeAparicion);
            proximaVibracion = Time.time + Mathf.Lerp(1.2f, 0.25f, cerca);
            EntradaVR.VibrarAmbas(Mathf.Lerp(0.1f, 0.7f, cerca), 0.12f);
        }

        static Vector3 SueloEn(Vector3 p)
        {
            return Physics.Raycast(new Vector3(p.x, p.y + 200f, p.z), Vector3.down, out RaycastHit hit, 400f, Physics.DefaultRaycastLayers, QueryTriggerInteraction.Ignore)
                ? hit.point
                : p;
        }
    }
}
