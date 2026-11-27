param([string]$Root,[switch]$Final)
Add-Type -AssemblyName System.Drawing
Add-Type -TypeDefinition @'
using System; using System.Collections.Generic; using System.Drawing; using System.Drawing.Imaging; using System.Runtime.InteropServices;
public static class SpriteMeasure {
 public static bool MatchSheet(string sheet,string front,string back) {
  using(var s=new Bitmap(sheet)) using(var a=new Bitmap(front)) using(var b=new Bitmap(back)) {
   if(s.Width!=160||s.Height!=80||a.Width!=80||b.Width!=80||a.Height!=80||b.Height!=80)return false;
   for(int y=0;y<80;y++)for(int x=0;x<160;x++){var c=s.GetPixel(x,y);var d=(x<80?a:b).GetPixel(x%80,y);if(c.A!=d.A||(c.A>0&&c.ToArgb()!=d.ToArgb()))return false;}
   return true;
  }
 }
 public static object Inspect(string path, int columns) {
  using(var source=new Bitmap(path)) using(var b=new Bitmap(source.Width,source.Height,PixelFormat.Format32bppArgb)) {
   using(var g=Graphics.FromImage(b)){g.DrawImageUnscaled(source,0,0);}
   var data=b.LockBits(new Rectangle(0,0,b.Width,b.Height),ImageLockMode.ReadOnly,PixelFormat.Format32bppArgb);
   var bytes=new byte[data.Stride*b.Height]; Marshal.Copy(data.Scan0,bytes,0,bytes.Length); b.UnlockBits(data);
   var panels=new List<object>();
   for(int p=0;p<columns;p++) {int start=p*b.Width/columns,end=(p+1)*b.Width/columns;int minX=end,minY=b.Height,maxX=-1,maxY=-1,semi=0,opaque=0; var colors=new HashSet<int>();
    for(int y=0;y<b.Height;y++) for(int x=start;x<end;x++){int k=y*data.Stride+x*4,a=bytes[k+3];if(a>0&&a<255)semi++;if(a<128)continue; opaque++;minX=Math.Min(minX,x);maxX=Math.Max(maxX,x);minY=Math.Min(minY,y);maxY=Math.Max(maxY,y);colors.Add(bytes[k]|bytes[k+1]<<8|bytes[k+2]<<16);}
    panels.Add(new {x=minX,y=minY,width=maxX-minX+1,height=maxY-minY+1,opaque=opaque,semi=semi,colors=colors.Count});
   }
   return new {width=b.Width,height=b.Height,panels=panels};
  }
 }
}
'@ -ReferencedAssemblies System.Drawing.Common,System.Drawing.Primitives,System.Private.Windows.Core,System.Private.Windows.GdiPlus,System.Runtime.InteropServices,System.Runtime,System.Collections
$records = Get-Content -LiteralPath "$Root/elenco.json" -Raw | ConvertFrom-Json
$out=@()
foreach($r in $records){
 if($Final){$views=@();foreach($file in @('frente-sw.png','costas-nw.png')){$path="$Root/$($r.id)/$file";if(Test-Path -LiteralPath $path){$m=[SpriteMeasure]::Inspect($path,1);$p=$m.panels[0];$views+=@{file=$file;width=$m.width;height=$m.height;bounds=@{x=$p.x;y=$p.y;width=$p.width;height=$p.height};colors=$p.colors;opaque=$p.opaque;semi=$p.semi;pass=($m.width-eq80-and$m.height-eq80-and$p.semi-eq0-and$p.colors-le24-and$p.x-gt0-and$p.y-gt0-and($p.x+$p.width)-lt80-and($p.y+$p.height)-lt80)}}};$dir="$Root/$($r.id)";$matches=if((Test-Path -LiteralPath "$dir/duas-vistas.png")-and$views.Count-eq2){[SpriteMeasure]::MatchSheet("$dir/duas-vistas.png","$dir/frente-sw.png","$dir/costas-nw.png")}else{$false};$out+=@{id=$r.id;views=$views;sheet_matches_views=$matches;editable_source=(Test-Path -LiteralPath "$dir/$($r.id)-overworld.aseprite");pass=($matches-and$views.Count-eq2-and@($views|Where-Object{-not $_.pass}).Count-eq0)}}
 else{$path="$Root/$($r.id)/geracao.png";if(Test-Path -LiteralPath $path){$out+=@{id=$r.id;image=[SpriteMeasure]::Inspect($path,2)}}}
}
$name=if($Final){'validacao.json'}else{'medidas-geracao.json'}
$out | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath "$Root/$name" -Encoding utf8
