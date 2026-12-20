unit Unit1;

{$mode objfpc}{$H+}

interface

uses
 Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls,
 ExtCtrls, Math, Types;

type
 TFloatPoint=record
  x,y:Double;
 end;
 TFloatArray=array of TFloatPoint;
 TFloatPoint3=record
  x,y,z:Double;
 end;
 TFloat3Array=array of TFloatPoint3;
 TQuad=record
  a,b,c:TFloatPoint;
 end;
 TQuadArray=array of TQuad;

 TForm1=class(TForm)
  Button1:TButton;
  Button2:TButton;
  Button3:TButton;
  Button4:TButton;
  SaveDialog1:TSaveDialog;
  ComboBox1:TComboBox;
  CheckBox1:TCheckBox;
  CheckBox2:TCheckBox;
  Edit1:TEdit;
  Edit2:TEdit;
  Edit3:TEdit;
  Edit4:TEdit;
  Label1:TLabel;
  Label2:TLabel;
  Label3:TLabel;
  Label4:TLabel;
  Label5:TLabel;
  Image1:TImage;
  procedure FormCreate(Sender:TObject);
  procedure Button1Click(Sender:TObject);
  procedure Button2Click(Sender:TObject);
  procedure Button3Click(Sender:TObject);
  procedure Button4Click(Sender:TObject);
  procedure ComboBox1Change(Sender:TObject);
  procedure CheckBox1Change(Sender:TObject);
  procedure Image1MouseDown(Sender:TObject; Button:TMouseButton;
    Shift:TShiftState; X,Y:Integer);
 private
  pts:TFloatArray;
  grid:TFloat3Array;
  rows,cols,level:Integer;
  procedure DrawAll;
  procedure DrawBezier;
  procedure DrawChaikin;
  procedure DrawSurface;
  procedure MakeGrid;
  function Param:Double;
  function SurfacePoint(u,v:Double):TFloatPoint3;
  function SurfaceT(k,n:Integer):Double;
  function ProjectPoint(const p:TFloatPoint3):TPoint;
 end;

var Form1:TForm1;

implementation

{$R *.lfm}


function ObjNum(value:double):string;
begin
 Result:=StringReplace(FloatToStrF(value,ffFixed,14,6),
   DefaultFormatSettings.DecimalSeparator,'.',[rfReplaceAll]);
end;

function Mix(const p,q:TFloatPoint; t:Double):TFloatPoint;
begin
 Result.x:=p.x+(q.x-p.x)*t;
 Result.y:=p.y+(q.y-p.y)*t;
end;

function Mix3(const p,q:TFloatPoint3; t:Double):TFloatPoint3;
begin
 Result.x:=p.x+(q.x-p.x)*t;
 Result.y:=p.y+(q.y-p.y)*t;
 Result.z:=p.z+(q.z-p.z)*t;
end;

function TForm1.Param:Double;
var s:string;
begin
 s:=StringReplace(Edit1.Text,'.',DecimalSeparator,[rfReplaceAll]);
 Result:=StrToFloatDef(s,0.5);
 if Result<=0 then Result:=0.5;
 if Result>=1 then Result:=0.5;
end;

procedure TForm1.FormCreate(Sender:TObject);
begin
 SetLength(pts,0);
 SetLength(grid,0);
 rows:=0; cols:=0; level:=0;
 ComboBox1.ItemIndex:=0;
 DrawAll;
end;

procedure TForm1.MakeGrid;
var i,j,n,m:Integer;
 x,y:Double;
begin
 n:=StrToIntDef(Edit3.Text,4);
 m:=StrToIntDef(Edit4.Text,4);
 if n<2 then n:=2;
 if m<2 then m:=2;
 if n>8 then n:=8;
 if m>8 then m:=8;
 rows:=n; cols:=m;
 SetLength(grid,rows*cols);
 for j:=0 to rows-1 do
  for i:=0 to cols-1 do begin
   x:=-1+2*i/(cols-1);
   y:=-1+2*j/(rows-1);
   grid[j*cols+i].x:=x;
   grid[j*cols+i].y:=y;
   grid[j*cols+i].z:=0.6*sin(Pi*x)*cos(Pi*y);
  end;
end;

function TForm1.ProjectPoint(const p:TFloatPoint3):TPoint;
var s:Double;
begin
 s:=Min(Image1.Width,Image1.Height)*0.28;
 Result.x:=Image1.Width div 2+Round((p.x+0.45*p.y)*s);
 Result.y:=Image1.Height div 2-Round((p.z+0.5*p.y)*s);
end;

function TForm1.SurfaceT(k,n:Integer):Double;
var m:Integer;
 t:Double;
begin
 t:=Param;
 m:=Max(1,n div 2);
 if k<=m then Result:=t*k/m
 else Result:=t+(1-t)*(k-m)/(n-m);
end;

function TForm1.SurfacePoint(u,v:Double):TFloatPoint3;
var i,j,k:Integer;
 a,b:TFloat3Array;
begin
 SetLength(a,rows);
 SetLength(b,cols);
 for j:=0 to rows-1 do begin
  for i:=0 to cols-1 do b[i]:=grid[j*cols+i];
  for k:=cols-1 downto 1 do
   for i:=0 to k-1 do b[i]:=Mix3(b[i],b[i+1],u);
  a[j]:=b[0];
 end;
 for k:=rows-1 downto 1 do
  for j:=0 to k-1 do a[j]:=Mix3(a[j],a[j+1],v);
 Result:=a[0];
end;

procedure TForm1.DrawBezier;
var q,nextQuads:TQuadArray;
 i,j,n:Integer;
 t:Double;
 ab,bc,mid:TFloatPoint;
begin
 n:=Length(pts);
 if n<3 then Exit;
 if (n-1) mod 2<>0 then Exit;
 SetLength(q,(n-1) div 2);
 for i:=0 to High(q) do begin
  q[i].a:=pts[2*i];
  q[i].b:=pts[2*i+1];
  q[i].c:=pts[2*i+2];
 end;
 t:=Param;
 for j:=1 to level do begin
  SetLength(nextQuads,Length(q)*2);
  for i:=0 to High(q) do begin
   ab:=Mix(q[i].a,q[i].b,t);
   bc:=Mix(q[i].b,q[i].c,t);
   mid:=Mix(ab,bc,t);
   nextQuads[2*i].a:=q[i].a;
   nextQuads[2*i].b:=ab;
   nextQuads[2*i].c:=mid;
   nextQuads[2*i+1].a:=mid;
   nextQuads[2*i+1].b:=bc;
   nextQuads[2*i+1].c:=q[i].c;
  end;
  q:=nextQuads;
 end;
 with Image1.Picture.Bitmap.Canvas do begin
  Pen.Color:=clBlack;
  Pen.Width:=2;
  for i:=0 to High(q) do begin
   MoveTo(Round(q[i].a.x),Round(q[i].a.y));
   LineTo(Round(q[i].b.x),Round(q[i].b.y));
   LineTo(Round(q[i].c.x),Round(q[i].c.y));
  end;
  Pen.Width:=1;
  if CheckBox2.Checked and (level>0) then begin
   Pen.Color:=clRed; Brush.Color:=clRed;
   for i:=0 to High(q) do begin
    Ellipse(Round(q[i].a.x)-2,Round(q[i].a.y)-2,Round(q[i].a.x)+3,Round(q[i].a.y)+3);
    Ellipse(Round(q[i].b.x)-2,Round(q[i].b.y)-2,Round(q[i].b.x)+3,Round(q[i].b.y)+3);
   end;
  end;
 end;
end;

procedure TForm1.DrawChaikin;
var p,nextPoints:TFloatArray;
 i,j,n:Integer;
begin
 n:=Length(pts);
 if n<2 then Exit;
 SetLength(p,n);
 for i:=0 to n-1 do p[i]:=pts[i];
 for j:=1 to level do begin
  n:=Length(p);
  SetLength(nextPoints,2*n);
  nextPoints[0]:=p[0];
  for i:=0 to n-2 do begin
   nextPoints[2*i+1]:=Mix(p[i],p[i+1],0.25);
   nextPoints[2*i+2]:=Mix(p[i],p[i+1],0.75);
  end;
  nextPoints[2*n-1]:=p[n-1];
  p:=nextPoints;
 end;
 with Image1.Picture.Bitmap.Canvas do begin
  Pen.Color:=clBlack; Pen.Width:=2;
  MoveTo(Round(p[0].x),Round(p[0].y));
  for i:=1 to High(p) do LineTo(Round(p[i].x),Round(p[i].y));
  Pen.Width:=1;
  if CheckBox2.Checked and (level>0) then begin
   Pen.Color:=clRed; Brush.Color:=clRed;
   for i:=0 to High(p) do
    Ellipse(Round(p[i].x)-2,Round(p[i].y)-2,Round(p[i].x)+3,Round(p[i].y)+3);
  end;
 end;
end;

procedure TForm1.DrawSurface;
var i,j,k,n:Integer;
 p:TPoint;
begin
 if Length(grid)=0 then Exit;
 with Image1.Picture.Bitmap.Canvas do begin
  if CheckBox1.Checked then begin
   Pen.Color:=clSilver; Pen.Width:=1;
   for j:=0 to rows-1 do
    for i:=0 to cols-1 do begin
     p:=ProjectPoint(grid[j*cols+i]);
     if i<cols-1 then begin
      MoveTo(p.x,p.y);
      p:=ProjectPoint(grid[j*cols+i+1]);
      LineTo(p.x,p.y);
     end;
     p:=ProjectPoint(grid[j*cols+i]);
     if j<rows-1 then begin
      MoveTo(p.x,p.y);
      p:=ProjectPoint(grid[(j+1)*cols+i]);
      LineTo(p.x,p.y);
     end;
    end;
   Pen.Color:=clBlue; Brush.Color:=clBlue;
   for i:=0 to High(grid) do begin
    p:=ProjectPoint(grid[i]);
    Ellipse(p.x-3,p.y-3,p.x+4,p.y+4);
   end;
  end;
  if level>0 then begin
   n:=Max(2,level);
   Pen.Color:=clBlack; Pen.Width:=1;
   for j:=0 to n do begin
    p:=ProjectPoint(SurfacePoint(0,SurfaceT(j,n)));
    MoveTo(p.x,p.y);
    for i:=1 to n do begin
     p:=ProjectPoint(SurfacePoint(SurfaceT(i,n),SurfaceT(j,n)));
     LineTo(p.x,p.y);
    end;
   end;
   for i:=0 to n do begin
    p:=ProjectPoint(SurfacePoint(SurfaceT(i,n),0));
    MoveTo(p.x,p.y);
    for j:=1 to n do begin
     p:=ProjectPoint(SurfacePoint(SurfaceT(i,n),SurfaceT(j,n)));
     LineTo(p.x,p.y);
    end;
   end;
   if CheckBox2.Checked then begin
    Pen.Color:=clRed; Brush.Color:=clRed;
    for j:=0 to n do for i:=0 to n do begin
     p:=ProjectPoint(SurfacePoint(SurfaceT(i,n),SurfaceT(j,n)));
     Ellipse(p.x-2,p.y-2,p.x+3,p.y+3);
    end;
   end;
  end;
 end;
end;

procedure TForm1.DrawAll;
var i:Integer;
begin
 with Image1.Picture.Bitmap do begin
  PixelFormat:=pf24bit;
  SetSize(Image1.Width,Image1.Height);
  Canvas.Brush.Color:=clWhite;
  Canvas.FillRect(Rect(0,0,Width,Height));
  Canvas.Pen.Style:=psSolid;
  Canvas.Pen.Width:=1;
 end;
 if ComboBox1.ItemIndex=2 then DrawSurface
 else begin
  if CheckBox1.Checked and (Length(pts)>0) then begin
   with Image1.Picture.Bitmap.Canvas do begin
    Pen.Color:=clSilver;
    MoveTo(Round(pts[0].x),Round(pts[0].y));
    for i:=1 to High(pts) do LineTo(Round(pts[i].x),Round(pts[i].y));
    Pen.Color:=clBlue; Brush.Color:=clBlue;
    for i:=0 to High(pts) do
     Ellipse(Round(pts[i].x)-3,Round(pts[i].y)-3,Round(pts[i].x)+4,Round(pts[i].y)+4);
   end;
  end;
  if ComboBox1.ItemIndex=0 then DrawBezier else DrawChaikin;
 end;
 Image1.Invalidate;
end;

procedure TForm1.Button1Click(Sender:TObject);
var n:Integer;
begin
 if ComboBox1.ItemIndex=0 then
  if (Length(pts)<3) or ((Length(pts)-1) mod 2<>0) then begin
   ShowMessage('Для Безье нужно 3, 5, 7... точек.');
   Exit;
  end;
 if (ComboBox1.ItemIndex=1) and (Length(pts)<2) then begin
  ShowMessage('Добавьте хотя бы две точки.');
  Exit;
 end;
 if ComboBox1.ItemIndex=2 then begin
  n:=StrToIntDef(Edit3.Text,4);
  if n<2 then n:=2; if n>8 then n:=8;
  if (Length(grid)=0) or (n<>rows) then MakeGrid;
  n:=StrToIntDef(Edit4.Text,4);
  if n<2 then n:=2; if n>8 then n:=8;
  if n<>cols then MakeGrid;
 end;
 n:=StrToIntDef(Edit2.Text,4);
 if n<1 then n:=1;
 if ComboBox1.ItemIndex=2 then begin if n>20 then n:=20; end
 else if n>7 then n:=7;
 level:=n;
 DrawAll;
end;

procedure TForm1.Button2Click(Sender:TObject);
begin
 if (ComboBox1.ItemIndex=2) and (Length(grid)=0) then MakeGrid;
 if ComboBox1.ItemIndex=2 then level:=Min(level+1,20)
 else level:=Min(level+1,7);
 DrawAll;
end;

procedure TForm1.Button3Click(Sender:TObject);
begin
 SetLength(pts,0);
 SetLength(grid,0);
 rows:=0; cols:=0; level:=0;
 DrawAll;
end;

procedure TForm1.ComboBox1Change(Sender:TObject);
begin
 SetLength(pts,0);
 SetLength(grid,0);
 rows:=0; cols:=0; level:=0;
 if ComboBox1.ItemIndex=2 then MakeGrid;
 DrawAll;
end;

procedure TForm1.CheckBox1Change(Sender:TObject);
begin
 DrawAll;
end;

procedure TForm1.Image1MouseDown(Sender:TObject; Button:TMouseButton;
  Shift:TShiftState; X,Y:Integer);
var n,i,best,d,dist:Integer;
 p:TPoint;
 s:string;
 z:Double;
begin
 if Button<>mbLeft then Exit;
 if ComboBox1.ItemIndex=2 then begin
  if Length(grid)=0 then MakeGrid;
  best:=-1; dist:=225;
  for i:=0 to High(grid) do begin
   p:=ProjectPoint(grid[i]);
   d:=Sqr(p.x-X)+Sqr(p.y-Y);
   if d<dist then begin dist:=d; best:=i; end;
  end;
  if best>=0 then begin
   s:=FloatToStr(grid[best].z);
   if InputQuery('Точка','Введите высоту Z:',s) then begin
    s:=StringReplace(s,'.',DecimalSeparator,[rfReplaceAll]);
    if TryStrToFloat(s,z) then grid[best].z:=z
    else ShowMessage('Введите число.');
   end;
  end;
 end
 else begin
  n:=Length(pts);
  SetLength(pts,n+1);
  pts[n].x:=X;
  pts[n].y:=Y;
  level:=0;
 end;
 DrawAll;
end;

procedure TForm1.Button4Click(Sender:TObject);
var f:TStringList;
 p:TFloatArray;
 a,b,c,cur:TFloatPoint;
 nextPoints:TFloatArray;
 v:TFloatPoint3;
 i,j,n,k,index,steps,total:integer;
 t:double;
 lineText:string;
begin
 if ComboBox1.ItemIndex=2 then begin
  if Length(grid)=0 then MakeGrid;
 end else if ComboBox1.ItemIndex=0 then begin
  if (Length(pts)<3) or ((Length(pts)-1) mod 2<>0) then begin
   ShowMessage('Для Безье нужно 3, 5, 7... точек.');
   Exit;
  end;
 end else if Length(pts)<2 then begin
  ShowMessage('Добавьте хотя бы две точки.');
  Exit;
 end;
 if not SaveDialog1.Execute then Exit;
 f:=TStringList.Create;
 try
  f.Add('# OBJ');
  if ComboBox1.ItemIndex=2 then begin
   f.Add('o BezierSurface');
   steps:=Max(8,level*2);
   for j:=0 to steps do
    for i:=0 to steps do begin
     v:=SurfacePoint(SurfaceT(i,steps),SurfaceT(j,steps));
     f.Add('v '+ObjNum(v.x)+' '+ObjNum(v.y)+' '+ObjNum(v.z));
    end;
   for j:=0 to steps-1 do
    for i:=0 to steps-1 do begin
     index:=j*(steps+1)+i+1;
     f.Add('f '+IntToStr(index)+' '+IntToStr(index+1)+' '+
      IntToStr(index+steps+2)+' '+IntToStr(index+steps+1));
    end;
  end else begin
   if ComboBox1.ItemIndex=0 then begin
    f.Add('o BezierCurve');
    n:=(Length(pts)-1) div 2;
    total:=n*40+1;
    for i:=0 to n-1 do begin
     a:=pts[2*i]; b:=pts[2*i+1]; c:=pts[2*i+2];
     for j:=0 to 39 do begin
      t:=j/40;
      cur.x:=Sqr(1-t)*a.x+2*t*(1-t)*b.x+Sqr(t)*c.x;
      cur.y:=Sqr(1-t)*a.y+2*t*(1-t)*b.y+Sqr(t)*c.y;
      f.Add('v '+ObjNum((cur.x-Image1.Width/2)/100)+' '+
       ObjNum((Image1.Height/2-cur.y)/100)+' 0');
     end;
    end;
    cur:=pts[High(pts)];
    f.Add('v '+ObjNum((cur.x-Image1.Width/2)/100)+' '+
     ObjNum((Image1.Height/2-cur.y)/100)+' 0');
   end else begin
    f.Add('o ChaikinCurve');
    SetLength(p,Length(pts));
    for i:=0 to High(pts) do p[i]:=pts[i];
    for k:=1 to level do begin
     n:=Length(p);
     SetLength(nextPoints,2*n);
     nextPoints[0]:=p[0];
     for i:=0 to n-2 do begin
      nextPoints[2*i+1]:=Mix(p[i],p[i+1],0.25);
      nextPoints[2*i+2]:=Mix(p[i],p[i+1],0.75);
     end;
     nextPoints[2*n-1]:=p[n-1];
     p:=nextPoints;
    end;
    total:=Length(p);
    for i:=0 to High(p) do
     f.Add('v '+ObjNum((p[i].x-Image1.Width/2)/100)+' '+
      ObjNum((Image1.Height/2-p[i].y)/100)+' 0');
   end;
   lineText:='l';
   for i:=1 to total do lineText:=lineText+' '+IntToStr(i);
   f.Add(lineText);
  end;
  f.SaveToFile(ChangeFileExt(SaveDialog1.FileName,'.obj'));
 finally
  f.Free;
 end;
end;

end.
