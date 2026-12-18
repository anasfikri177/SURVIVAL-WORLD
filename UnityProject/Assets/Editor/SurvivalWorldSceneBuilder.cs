using System.IO;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;
using SurvivalWorld;

public static class SurvivalWorldSceneBuilder
{
    [MenuItem("Survival World/Build Starter Scene")]
    public static void Build()
    {
        Directory.CreateDirectory("Assets/Scenes");
        Random.InitState(177);
        Scene scene = EditorSceneManager.NewScene(NewSceneSetup.DefaultGameObjects, NewSceneMode.Single);
        RenderSettings.ambientLight = new Color(0.48f, 0.53f, 0.58f);
        RenderSettings.fog = true;
        RenderSettings.fogColor = new Color(0.62f, 0.70f, 0.72f);
        RenderSettings.fogDensity = 0.006f;

        GameObject ground = GameObject.CreatePrimitive(PrimitiveType.Plane);
        ground.name = "Forest Test Ground";
        ground.transform.localScale = new Vector3(12f, 1f, 12f);

        GameObject player = GameObject.CreatePrimitive(PrimitiveType.Capsule);
        player.name = "Survivor";
        player.transform.position = new Vector3(0f, 1.1f, 0f);
        Object.DestroyImmediate(player.GetComponent<CapsuleCollider>());
        CharacterController cc = player.AddComponent<CharacterController>();
        cc.height = 1.8f;
        cc.radius = 0.35f;
        cc.center = new Vector3(0f, 0.9f, 0f);
        player.AddComponent<SurvivorController>();
        player.AddComponent<SurvivalStats>();
        player.AddComponent<SurvivalInventory>();
        player.AddComponent<SurvivalSaveSystem>();
        player.AddComponent<CraftingSystem>();
        player.AddComponent<PlayerInteractor>();
        player.AddComponent<SurvivalHUD>();

        GameObject cameraObject = Camera.main.gameObject;
        cameraObject.name = "Third Person Camera";
        cameraObject.transform.position = new Vector3(0f, 3f, -5f);
        ThirdPersonCamera follow = cameraObject.AddComponent<ThirdPersonCamera>();
        follow.SetTarget(player.transform);
        player.GetComponent<SurvivorController>().SetCamera(cameraObject.transform);

        GameObject sun = new GameObject("Directional Sun");
        Light sunLight = sun.AddComponent<Light>();
        sunLight.type = LightType.Directional;
        sunLight.intensity = 1.1f;
        sun.transform.rotation = Quaternion.Euler(42f, -32f, 0f);

        for (int i = 0; i < 65; i++)
        {
            Vector3 p = new Vector3(Random.Range(-52f, 52f), 0f, Random.Range(-52f, 52f));
            if (p.magnitude < 9f) continue;
            GameObject trunk = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
            trunk.name = "Pine Trunk";
            trunk.transform.position = p + Vector3.up * 2f;
            trunk.transform.localScale = new Vector3(0.45f, 2f, 0.45f);

            GameObject crown = GameObject.CreatePrimitive(PrimitiveType.Sphere);
            crown.name = "Pine Canopy";
            crown.transform.position = p + Vector3.up * 5f;
            crown.transform.localScale = new Vector3(3f, 4f, 3f);
            Object.DestroyImmediate(crown.GetComponent<Collider>());
        }

        CreateResource("Wood Resource", PrimitiveType.Cube, new Vector3(4f, 0.5f, 5f), ResourceNode.ResourceType.Wood);
        CreateResource("Stone Resource", PrimitiveType.Sphere, new Vector3(-4f, 0.5f, 5f), ResourceNode.ResourceType.Stone);
        CreateResource("Berry Resource", PrimitiveType.Sphere, new Vector3(0f, 0.5f, 7f), ResourceNode.ResourceType.Berries);

        EditorSceneManager.SaveScene(scene, "Assets/Scenes/SurvivalWorld.unity");
        AssetDatabase.SaveAssets();
        Debug.Log("SURVIVAL WORLD starter scene created at Assets/Scenes/SurvivalWorld.unity");
    }

    private static void CreateResource(string name, PrimitiveType primitive, Vector3 position, ResourceNode.ResourceType type)
    {
        GameObject obj = GameObject.CreatePrimitive(primitive);
        obj.name = name;
        obj.transform.position = position;
        obj.AddComponent<ResourceNode>();
        SerializedObject so = new SerializedObject(obj.GetComponent<ResourceNode>());
        so.FindProperty("resourceType").enumValueIndex = (int)type;
        so.ApplyModifiedProperties();
    }
}
