using UnityEngine;
using System.IO;
using System.Collections.Generic;

public sealed partial class SetBuilder
{
    readonly Dictionary<string,List<(Mesh mesh,Material mat)>> catalog=new Dictionary<string,List<(Mesh,Material)>>();
    Material ModelSurface(string id)
    {
        return id switch {
            "marcus" or "seated"=>Photo("henry_0",0xffebd8),
            "suit"=>Photo("denim_fabric",0x101018,3),
            "fabric" or "cowl"=>Photo("denim_fabric",0x0a0a0c,6),
            "black"=>Photo("",0,5),
            "shoes"=>Photo("leather_white",0xeeeeee),
            "car" or "car2"=>Photo(id+"_0",0x545865),
            "bark"=>Photo("metasequoia_bark",0xbc8163,0,.38f),
            "fern"=>Photo("fern_02_Diffuse",0xa4b093),
            "twig"=>Photo("twig_Diffuse",0x7d9365),
            "glass" or "bulb"=>Photo("",0xff9931,1,1,1.2f),
            "rock"=>Photo("rock_moss_set_01",0xe4ddca),
            "mug"=>Photo("leather_white",0xffe6be),
            _=>Photo(id,0xeeeeee)
        };
    }
    Transform Model(string id,Vector3 position,Transform parent=null)
    {
        var t=Group(id,position,parent);
        if(!catalog.TryGetValue(id,out var parts)){
            catalog[id]=parts=new List<(Mesh,Material)>();
            using var r=new BinaryReader(new MemoryStream(Resources.Load<TextAsset>("Models/"+id).bytes));
            while(r.BaseStream.Position<r.BaseStream.Length){
                string surface=new string(r.ReadChars(r.ReadInt32()));
                int n=r.ReadInt32();
                var vertices=new Vector3[n];var normals=new Vector3[n];var uv=new Vector2[n];
                for(int j=0;j<n;j++){
                    vertices[j]=V(r.ReadSingle(),r.ReadSingle(),r.ReadSingle());
                    normals[j]=V(r.ReadSingle(),r.ReadSingle(),r.ReadSingle());
                    uv[j]=new Vector2(r.ReadSingle(),r.ReadSingle());
                }
                var indices=new int[r.ReadInt32()];
                for(int j=0;j<indices.Length;j++)indices[j]=r.ReadInt32();
                var mesh=new Mesh{name=id+" "+surface,vertices=vertices,normals=normals,uv=uv,triangles=indices};
                mesh.RecalculateBounds();mesh.UploadMeshData(true);
                custom.Add(mesh);
                parts.Add((mesh,ModelSurface(surface)));
            }
        }
        foreach(var part in parts){
            var o=Group(part.mesh.name,Vector3.zero,t).gameObject;
            o.AddComponent<MeshFilter>().sharedMesh=part.mesh;
            var renderer=o.AddComponent<MeshRenderer>();renderer.sharedMaterial=part.mat;
            if(id=="fern"||part.mesh.name.EndsWith("twig"))renderer.shadowCastingMode=UnityEngine.Rendering.ShadowCastingMode.Off;
        }
        return t;
    }
}
