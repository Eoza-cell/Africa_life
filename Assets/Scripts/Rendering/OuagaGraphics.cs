using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;

namespace AfricaLife.Rendering
{
    public static class OuagaGraphics
    {
        static Material MakeMaterial(string name, Color color, float metallic, float smoothness, Texture2D texture)
        {
            var shader = Shader.Find("Universal Render Pipeline/Lit") ?? Shader.Find("Standard");
            var mat = new Material(shader) { name = name, color = color };
            if (mat.HasProperty("_Metallic")) mat.SetFloat("_Metallic", metallic);
            if (mat.HasProperty("_Smoothness")) mat.SetFloat("_Smoothness", smoothness);
            if (texture && mat.HasProperty("_BaseMap")) mat.SetTexture("_BaseMap", texture);
            else if (texture && mat.HasProperty("_MainTex")) mat.SetTexture("_MainTex", texture);
            return mat;
        }

        static Texture2D MakeTexture(string name, int size, Color baseColor, float variation, int seed)
        {
            var tex = new Texture2D(size, size, TextureFormat.RGB24, true) { name = name, wrapMode = TextureWrapMode.Repeat, filterMode = FilterMode.Bilinear };
            var pixels = new Color[size * size];
            var random = new System.Random(seed);
            for (int i = 0; i < pixels.Length; i++)
            {
                float n = (float)random.NextDouble() * variation;
                pixels[i] = new Color(Mathf.Clamp01(baseColor.r + n), Mathf.Clamp01(baseColor.g + n), Mathf.Clamp01(baseColor.b + n));
            }
            tex.SetPixels(pixels); tex.Apply(true, true);
            return tex;
        }

        public static Material Ground, Asphalt, Wall, Roof, Green, Metal, Sand;
        public static void CreateMaterials()
        {
            Ground = MakeMaterial("Sol - terre latéritique", new Color(.48f,.30f,.16f), 0, .08f, MakeTexture("Texture terre",128,new Color(.42f,.25f,.12f),.10f,11));
            Asphalt = MakeMaterial("Asphalte granuleux", new Color(.19f,.20f,.19f), 0, .16f, MakeTexture("Texture asphalte",128,new Color(.16f,.17f,.16f),.055f,21));
            Wall = MakeMaterial("Enduit ocre", new Color(.72f,.48f,.29f), 0, .12f, MakeTexture("Texture enduit",128,new Color(.68f,.43f,.25f),.09f,31));
            Roof = MakeMaterial("Toiture tôle", new Color(.31f,.34f,.35f), .48f, .62f, MakeTexture("Texture tôle",128,new Color(.27f,.30f,.31f),.045f,41));
            Green = MakeMaterial("Végétation", new Color(.20f,.34f,.13f), 0, .1f, MakeTexture("Texture feuillage",64,new Color(.17f,.29f,.10f),.12f,51));
            Metal = MakeMaterial("Métal peint", new Color(.38f,.42f,.43f), .72f, .72f, null);
            Sand = MakeMaterial("Sable", new Color(.68f,.52f,.32f), 0, .05f, null);
        }

        public static void SetupCamera(Camera camera)
        {
            var data = camera.GetComponent<UniversalAdditionalCameraData>() ?? camera.gameObject.AddComponent<UniversalAdditionalCameraData>();
            data.renderPostProcessing = true;
            data.antialiasing = AntialiasingMode.FastApproximateAntialiasing;
            data.antialiasingQuality = AntialiasingQuality.Medium;
            var volumeObject = new GameObject("Post-processing - lumière sahélienne");
            var volume = volumeObject.AddComponent<Volume>(); volume.isGlobal = true; volume.priority = 1;
            var profile = ScriptableObject.CreateInstance<VolumeProfile>(); volume.sharedProfile = profile;
            var bloom = profile.Add<Bloom>(true); bloom.threshold.value = 1.15f; bloom.intensity.value = .28f; bloom.scatter.value = .65f;
            var color = profile.Add<ColorAdjustments>(true); color.postExposure.value = .15f; color.contrast.value = 12f; color.saturation.value = 8f;
            var tone = profile.Add<Tonemapping>(true); tone.mode.value = TonemappingMode.ACES;
            var vignette = profile.Add<Vignette>(true); vignette.intensity.value = .16f; vignette.smoothness.value = .35f;
            var shadows = profile.Add<LiftGammaGain>(true); shadows.gamma.value = new Vector4(1.02f,1.0f,.97f,0);
        }

        public static void SetupLighting()
        {
            RenderSettings.ambientMode = AmbientMode.Trilight;
            RenderSettings.ambientSkyColor = new Color(.55f,.64f,.78f);
            RenderSettings.ambientEquatorColor = new Color(.55f,.48f,.37f);
            RenderSettings.ambientGroundColor = new Color(.25f,.20f,.14f);
            RenderSettings.reflectionIntensity = .8f;
            RenderSettings.defaultReflectionMode = DefaultReflectionMode.Skybox;
            var probeObject = new GameObject("Reflection Probe - quartier");
            var probe = probeObject.AddComponent<ReflectionProbe>();
            probe.size = new Vector3(180,45,180); probe.center = new Vector3(0,12,0);
            probe.mode = ReflectionProbeMode.Realtime; probe.refreshMode = ReflectionProbeRefreshMode.ViaScripting;
            probe.timeSlicingMode = ReflectionProbeTimeSlicingMode.IndividualFaces;
            probe.resolution = 64; probe.cullingMask = -1;
            probe.RenderProbe();
        }
    }
}