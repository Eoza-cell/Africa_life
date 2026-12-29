using UnityEngine;\nusing AfricaLife.Rendering;

namespace AfricaLife.World
{
    public class OuagaWorldBuilder : MonoBehaviour
    {
        public Material groundMaterial;
        public Material roadMaterial;
        public Material buildingMaterial;
        public Material vegetationMaterial;
        PhysicMaterial groundPhysics;
        PhysicMaterial buildingPhysics;

        public void Build()
        {
            CreateBox("Sol urbain", new Vector3(0,-0.25f,0), new Vector3(260,0.5f,260), groundMaterial, true);
            foreach (var district in DistrictRegistry.All)
            {
                Vector3 center = new Vector3(district.mapPosition.x * 18f, 0, district.mapPosition.y * 18f);
                CreateBox("Secteur - " + district.displayName, center + Vector3.down * .02f,
                    new Vector3(15f,.12f,15f), groundMaterial, false);
                CreateBox("Route principale - " + district.displayName, center + Vector3.up * .04f,
                    new Vector3(4.5f,.08f,17f), roadMaterial, false);
                for (int i=0;i<4;i++)
                {
                    Vector3 p=center + new Vector3((i%2==0?-1:1)*5f,0, (i<2?-5:5));
                    CreateBuilding("Habitation " + district.displayName + " " + (i+1),p,
                        new Vector3(3.8f,Random.Range(2.8f,4.8f),3.5f));
                }
                CreateBox("Place publique " + district.displayName,center+new Vector3(0,.08f,0),
                    new Vector3(3.5f,.12f,3.5f),vegetationMaterial,false);
            }
        }

        void CreateSurfacePhysics()
        {
            groundPhysics = new PhysicMaterial("Laterite - traction")
            {
                dynamicFriction = .82f, staticFriction = .9f, bounciness = 0f,
                frictionCombine = PhysicMaterialCombine.Average,
                bounceCombine = PhysicMaterialCombine.Minimum
            };
            buildingPhysics = new PhysicMaterial("Beton - traction")
            {
                dynamicFriction = .68f, staticFriction = .76f, bounciness = 0f,
                frictionCombine = PhysicMaterialCombine.Average,
                bounceCombine = PhysicMaterialCombine.Minimum
            };
        }

        bool GroundMaterialsReady() => OuagaGraphics.Ground != null;\n\n        void CreateBuilding(string label,Vector3 pos,Vector3 size)
        {
            var go=CreateBox(label,pos+Vector3.up*(size.y/2),size,buildingMaterial,true);

        }

        GameObject CreateBox(string label,Vector3 pos,Vector3 size,Material mat,bool collider)
        {
            var go=GameObject.CreatePrimitive(PrimitiveType.Cube);
            go.name=label; go.transform.SetParent(transform); go.transform.position=pos; go.transform.localScale=size;
            if(mat) go.GetComponent<Renderer>().sharedMaterial=mat;
            var box = go.GetComponent<Collider>();
            if (box && collider) box.material = label.Contains("Sol") ? groundPhysics : buildingPhysics;
            if(!collider) { var c=go.GetComponent<Collider>(); if(c) Destroy(c); }
            return go;
        }
    }
}