#if UNITY_EDITOR
using UnityEditor;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;

namespace AfricaLife.EditorTools
{
    [InitializeOnLoad]
    public static class UrpProjectSetup
    {
        const string Root = "Assets/Settings/Rendering";
        static UrpProjectSetup() { EditorApplication.delayCall += EnsurePipeline; }

        [MenuItem("Africa Life/Rendering/Installer URP et post-traitement")]
        public static void EnsurePipeline()
        {
            if (GraphicsSettings.defaultRenderPipeline != null) return;
            if (!AssetDatabase.IsValidFolder("Assets/Settings")) AssetDatabase.CreateFolder("Assets","Settings");
            if (!AssetDatabase.IsValidFolder(Root)) AssetDatabase.CreateFolder("Assets/Settings","Rendering");
            var renderer = ScriptableObject.CreateInstance<UniversalRendererData>();
            AssetDatabase.CreateAsset(renderer, Root + "/OuagaRenderer.asset");
            var pipeline = UniversalRenderPipelineAsset.Create(renderer);
            pipeline.name = "Africa Life - URP Mobile";
            AssetDatabase.CreateAsset(pipeline, Root + "/AfricaLifeURP.asset");
            GraphicsSettings.defaultRenderPipeline = pipeline;
            QualitySettings.renderPipeline = pipeline;
            EditorUtility.SetDirty(GraphicsSettings.defaultRenderPipeline);
            AssetDatabase.SaveAssets();
        }
    }
}
#endif