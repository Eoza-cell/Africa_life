using System;
using System.IO;
using UnityEngine;

namespace AfricaLife.Systems
{
    [Serializable] public class PlayerSave
    {
        public string firstName=""; public string lastName=""; public int age=18;
        public string districtId="centre-ville"; public int money=0;
        public string homeAddress=""; public int day=1;
    }
    public static class SaveSystem
    {
        static string PathName => Path.Combine(Application.persistentDataPath,"africa_life_save.json");
        public static void Save(PlayerSave data) => File.WriteAllText(PathName,JsonUtility.ToJson(data,true));
        public static PlayerSave Load()
        {
            if(!File.Exists(PathName)) return new PlayerSave();
            try { return JsonUtility.FromJson<PlayerSave>(File.ReadAllText(PathName)) ?? new PlayerSave(); }
            catch(Exception e) { Debug.LogWarning("Sauvegarde illisible : "+e.Message); return new PlayerSave(); }
        }
    }
}