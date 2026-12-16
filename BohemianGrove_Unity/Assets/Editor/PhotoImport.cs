using System.IO;
using UnityEditor;
using UnityEngine;

public sealed class PhotoImport : AssetPostprocessor
{
    void OnPreprocessTexture()
    {
        if(!assetPath.StartsWith("Assets/Resources/Photos/")) return;
        var importer=(TextureImporter)assetImporter;
        importer.filterMode=FilterMode.Point;
        importer.textureCompression=TextureImporterCompression.Uncompressed;
        importer.mipmapEnabled=true;
        importer.alphaIsTransparency=true;
        importer.wrapMode=TextureWrapMode.Repeat;
        importer.maxTextureSize=512;
    }
    public static void Stylize()
    {
        foreach(string name in new[]{"burned_ground_01","checkered_pavement_tiles","concrete_floor_worn_001","dark_brick_wall","decrepit_wallpaper","dirty_carpet","old_linoleum_flooring_01","plywood","rusty_metal_grid","wire"})
            Process("../.checks/unity/"+name+"_Diffuse.jpg",name,512);
        foreach(string name in new[]{"metasequoia_bark","forest_ground_04","forrest_ground_03","asphalt_02","mossy_rock","wooden_table_02","dark_wooden_planks","denim_fabric","leather_white","grey_plaster","metal_plate","laminate_floor","lantern","lamp","rock_moss_set_01"})
            Process("../Godot/library/"+name+"_Diffuse.jpg",name,512);
        foreach(string name in new[]{"twig_Diffuse","fern_02_Diffuse","henry_0","car_0","car2_0","leo","marcus","shore"})
            Process("../Godot/library/"+name+".png",name,name.Contains("Diffuse")?512:256);
        Process("../.checks/v12/mug.png","cup",256,true);
        AssetDatabase.Refresh();
    }
    static void Process(string source,string id,int size,bool optional=false)
    {
        if(optional&&!File.Exists(source))return;
        var input=new Texture2D(2,2);
        if(!input.LoadImage(File.ReadAllBytes(source)))throw new IOException(source);
        var src=input.GetPixels32();
        var result=new Texture2D(size,size,TextureFormat.RGBA32,false);
        var dst=new Color32[size*size];
        for(int y=0;y<size;y++)for(int x=0;x<size;x++){
            Color c=src[((2*y+1)*input.height/(size*2))*input.width+(2*x+1)*input.width/(size*2)];
            float l=c.grayscale;
            Color p=Color.Lerp(c,new Color(l,l,l,c.a),.16f)*.92f;
            p.a=c.a;
            dst[y*size+x]=p;
        }
        result.SetPixels32(dst);result.Apply();
        File.WriteAllBytes("Assets/Resources/Photos/"+id+".png",result.EncodeToPNG());
        Object.DestroyImmediate(result);Object.DestroyImmediate(input);
    }
}
