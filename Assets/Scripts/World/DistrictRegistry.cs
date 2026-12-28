using System;
using System.Collections.Generic;
using UnityEngine;

namespace AfricaLife.World
{
    [Serializable]
    public class DistrictData
    {
        public string id;
        public string displayName;
        public string identity;
        public Vector2 mapPosition;
        public string[] connections;
    }

    public static class DistrictRegistry
    {
        public static readonly DistrictData[] All =
        {
            D("centre-ville","Centre-ville","Centre administratif et commercial",0,0,"dapoya","samandin","gounghin"),
            D("dapoya","Dapoya","Habitat dense et commerces", -1,1,"centre-ville","samandin"),
            D("samandin","Samandin","Quartier résidentiel et de passage",1,1,"centre-ville","dapoya","gounghin"),
            D("gounghin","Gounghin","Commerces, habitat et axes urbains",-2,0,"centre-ville","pissy","cissin"),
            D("pissy","Pissy","Habitat, marchés et services",-3,-1,"gounghin","cissin"),
            D("cissin","Cissin","Habitat et vie de quartier",-2,-2,"gounghin","pissy","patte-oie"),
            D("patte-oie","Patte d’Oie","Résidentiel et services",-1,-3,"cissin","ouaga-2000","nagrin"),
            D("ouaga-2000","Ouaga 2000","Pôle administratif et d'affaires",1,-3,"patte-oie","nagrin","balkuy"),
            D("nagrin","Nagrin","Extension résidentielle",0,-4,"patte-oie","ouaga-2000","balkuy"),
            D("balkuy","Balkuy","Habitat et activités locales",2,-4,"ouaga-2000","nagrin"),
            D("zogona","Zogona","Quartier étudiant et universitaire",3,2,"wemtenga","zone-du-bois"),
            D("wemtenga","Wemtenga","Habitat et commerces",4,1,"zogona","dassasgho"),
            D("dassasgho","Dassasgho","Habitat et services",5,0,"wemtenga","wayalghin"),
            D("wayalghin","Wayalghin","Quartier résidentiel",6,-1,"dassasgho","tampouy"),
            D("tampouy","Tampouy","Habitat et marchés", -4,2,"kilwin","kossodo"),
            D("kossodo","Kossodo","Zone d'activités et d'emplois",-5,1,"tampouy","kilwin"),
            D("zone-du-bois","Zone du Bois","Résidentiel, loisirs et commerces",4,3,"zogona","wemtenga"),
            D("kilwin","Kilwin","Habitat et activités locales",-5,3,"tampouy","kossodo")
        };

        static DistrictData D(string id,string name,string identity,float x,float y,params string[] links)
            => new DistrictData { id=id, displayName=name, identity=identity, mapPosition=new Vector2(x,y), connections=links };
    }
}