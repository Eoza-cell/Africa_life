using UnityEngine;
using AfricaLife.World;
using AfricaLife.Player;
using AfricaLife.CameraSystem;
using AfricaLife.Systems;\nusing AfricaLife.Rendering;

namespace AfricaLife
{
    public class Bootstrap : MonoBehaviour
    {
        public bool generatePrototypeWorld = true;

        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.AfterSceneLoad)]
        static void EnsureBootstrap()
        {
            if (FindObjectOfType<Bootstrap>() != null) return;
            var root = new GameObject("AFRICA LIFE Bootstrap");
            root.AddComponent<Bootstrap>();
        }
        void Start()
        {
            Application.targetFrameRate=30;
            Physics.gravity = new Vector3(0f, -9.81f, 0f);
            Physics.defaultSolverIterations = 8;
            Physics.defaultSolverVelocityIterations = 2;
            Physics.autoSyncTransforms = false;
            QualitySettings.vSyncCount=0;
            SaveSystem.Load();
            if(generatePrototypeWorld)
            {
                var world=new GameObject("Ouagadougou - Monde");
                world.AddComponent<OuagaWorldBuilder>().Build();
            }
            CreatePlayer();
            CreateLighting();
        }

        void CreatePlayer()
        {
            var player=GameObject.CreatePrimitive(PrimitiveType.Capsule);
            player.name="Joueur";
            player.transform.position=new Vector3(0,1,0);
            Destroy(player.GetComponent<CapsuleCollider>());
            var cc=player.AddComponent<CharacterController>();
            cc.height=1.8f; cc.radius=.36f; cc.center=new Vector3(0,.9f,0);
            player.AddComponent<ThirdPersonController>();
            var cameraObject=new GameObject("Camera troisième personne");
            var cam=cameraObject.AddComponent<Camera>();
            cameraObject.tag = "MainCamera";\n            cam.fieldOfView=65; cam.nearClipPlane=.1f; cam.farClipPlane=350;\n            OuagaGraphics.SetupCamera(cam);
            cameraObject.AddComponent<AudioListener>();
            var follow=cameraObject.AddComponent<ThirdPersonCamera>(); follow.target=player.transform;
            player.GetComponent<ThirdPersonController>().cameraTransform=cameraObject.transform;
        }

        void CreateLighting()
        {
            var lightObject=new GameObject("Soleil sahélien");
            var light=lightObject.AddComponent<Light>(); light.type=LightType.Directional; light.intensity=1.15f;
            lightObject.transform.rotation=Quaternion.Euler(48,-32,0);
            RenderSettings.ambientLight=new Color(.62f,.59f,.5f);
            Camera.main?.gameObject.SetActive(true);
        }
    }
}