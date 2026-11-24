unit DmDatos;

interface

uses
  a3ERPActiveX_TLB, System.SysUtils, System.Classes, DLL_dmEstandar, Data.DB,
  Data.Win.ADODB, JncLib, Dll_Modelo, Dialogs, System.UiTypes, Math;

type
  TdmdDatos = class(TdmDLL)
    qLineasLote: TADOQuery;
    qLineasCoste: TADOQuery;
  private
    { Private declarations }
    function NumLineaPorIdLin(vIdAlbv, vIdLin: double): double;
  public
    { Public declarations }
    function SumaCostesAdiciones(vIdAlbv:double):double;
    function SumaUnidadesLineas(vIdAlbv:double; ModificarCostesManuales:boolean):double;
    procedure ActualizaCosteLineas(vIdAlbv,vCosteUnidad:double; vModificarCostesManuales:boolean );
    procedure EliminaCostesAdicionalesAlbaran(vIdALbv:double);
    function BuscarParam(vIdalbv:double; vparametro:string):boolean;
    procedure ObtenerLineasConLote(vIdAlbc:double);
    function ObtenerCodPro(vIdAlbc:double):string;
    procedure ProcesarAlternativosAlbaran(const IdAlbC: Double; vArticulosExcluidosCajasList: TStringList);
    procedure GenerarRegularizacionesAlternativosVenta(const IdAlbv: Double; vArticulosExcluidosCajasList:TStringList);
    function BuscarNumeroDocumento(vIdDoc:double;vTipo:string):string;
    function CalcularPaquetesArticulo(vCodArt:string; vUnidades:double; vDocumento:string):integer;
    function CalcularBultosArticulo(vCodArt:string; vPaquetes:integer; vDocumento:string):integer;

   end;

var
  dmdDatos: TdmdDatos;

implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}

{$R *.dfm}

{ TdmdDatos }

procedure TdmdDatos.ActualizaCosteLineas(vIdAlbv, vCosteUnidad: double; vModificarCostesManuales:boolean);
var
  NaxAlbaran : albaran;
  NaxVarios : Varios;
  lUnidades : double;
  lCoste : double;
  lObtPrcCoste : string;
  lNUmLin : double;
  lCodArt, lCodAlm : string;
  lPrcCoste, lPrcCosteNew : double;
  lGrupoKit, lGrupoKitAnt : integer;
begin

  Naxvarios := coVarios.Create;
  NaxAlbaran := coAlbaran.Create;
  NaxAlbaran.Iniciar;

  NaxAlbaran.Modifica(vIdAlbv, False);
  NaxAlbaran.OmitirMensajes := True;

  with query do
  with qLineasCoste do
  begin
    close;
    sql.Clear;

    sql.Add('Select grupokit, codart, codalm, numlinalb, unidades, prcmedio,ObtPrcCoste from linealba with(nolock)');
    sql.Add('where idalbv = ' + formateafloatsql(vIdAlbv));
    sql.Add('order by grupokit, idlin');

    open;

    first;
    lGrupoKit := 0;
    lGrupoKitAnt := 0;
    while not eof do
    begin

      lNumlin :=fieldbyname('numlinalb').AsFloat;
      lGrupoKit :=  FieldByName('grupokit').AsInteger;
      if lgrupoKit <> lGrupokitAnt then
      begin
          NaxAlbaran.EditarLinea(lNumLin);
          //lCoste := NaxAlbaran.AsFloatLin['PrcMedio'];

          lUnidades :=NaxAlbaran.AsFloatLin['Unidades'];

          lObtPrcCoste :=NaxAlbaran.AsStringLin['ObtPrcCoste'];
          lCodAlm := Fieldbyname('CodAlm').AsString;
          lCodArt := Fieldbyname('CodArt').AsString;


          if ((uppercase(lObtPrcCoste) <> 'MANU') or (vModificarCostesManuales)) then
          begin

            lPrcCoste := ifnull(NaxAlbaran.AsFloatLin['SOL_COSTEANTERIOR'],0);

             //lPrcCoste := NaxVarios.ObtPrecioMedio(lCodArt,lCodAlm);
             if ((vCosteUnidad = 0) and  (lPrcCoste = 0) and (uppercase(lObtPrcCoste) <> 'MANU')) then
             begin

                  lPrcCoste := ifnull(NaxVarios.ObtPrecioCoste(lCodArt,lCodAlm,lObtPrcCoste),0);


                  lPrcCosteNew := lPrcCoste +  vCosteUnidad;

                  NaxAlbaran.AsFloatLin['PrcMedio'] := lPrcCosteNew;

                  NaxAlbaran.AsStringLin['SOL_MODCOSTESADICIONALES'] := 'T';

             end
             else
             if ((vCosteUnidad <> 0) and  (lPrcCoste = 0) and (uppercase(lObtPrcCoste) <> 'MANU')) then
             begin

                  lPrcCoste := ifnull(NaxVarios.ObtPrecioCoste(lCodArt,lCodAlm,lObtPrcCoste),0);

                  NaxAlbaran.AsFloatLin['PrcMedio'] := ifnull(lPrcCoste +  vCosteUnidad,0);
                  NaxAlbaran.AsStringLin['SOL_MODCOSTESADICIONALES'] := 'T';
             end
             else
             if uppercase(lObtPrcCoste) <> 'MANU' then
             begin
                   lPrcCoste := ifnull(NaxVarios.ObtPrecioCoste(lCodArt,lCodAlm,lObtPrcCoste),0);

                  NaxAlbaran.AsFloatLin['PrcMedio'] := ifnull(lPrcCoste +  vCosteUnidad,0);
                  NaxAlbaran.AsStringLin['SOL_MODCOSTESADICIONALES'] := 'T';
             end
             else
             if ((uppercase(lObtPrcCoste) = 'MANU')  and (lPrcCoste <> 0)) then
             begin


                NaxAlbaran.AsFloatLin['PrcMedio'] := ifnull(lPrcCoste + vCosteUnidad,0);
                NaxAlbaran.AsStringLin['SOL_MODCOSTESADICIONALES'] := 'T';
             end
             else
             begin

                lPrcCoste := NaxAlbaran.AsFloatLin['PrcMedio'];


                NaxAlbaran.AsFloatLin['PrcMedio'] := ifnull(lPrcCoste + vCosteUnidad,0) ;
                NaxAlbaran.AsFloatLin['SOL_COSTEANTERIOR'] := ifnull(lPrcCoste + vCosteUnidad,0) ;
                NaxAlbaran.AsStringLin['SOL_MODCOSTESADICIONALES'] := 'T';
             end;


          end;

          NaxAlbaran.AnadirLinea;

      end;
      lGrupoKitAnt := lGrupoKit;
      next;

      lNumlin :=fieldbyname('numlinalb').AsFloat;
    end;

  end;

  aGuardadoPorDll[TTablaA3.tipoDocumentoPorParam('AV')] := 'T';
  NaxAlbaran.Anade;

  NaxAlbaran.Acabar;
end;
function TdmdDatos.NumLineaPorIdLin(vIdAlbv, vIdLin: double): double;
begin
  // NUMLINALB no es estable: a3ERP lo reasigna cada vez que se graba la linea.
  // IDLIN si lo es, asi que se vuelve a traducir justo antes de cada EditarLinea.
  with qLineasCoste do
  begin
    Close;
    SQL.Clear;
    SQL.Add('select numlinalb from linealba with(nolock)');
    SQL.Add('where idalbv = ' + FormateaFloatSql(vIdAlbv));
    SQL.Add('and idlin = ' + FormateaFloatSql(vIdLin));
    Open;
    if Eof then
      Result := 0
    else
      Result := FieldByName('numlinalb').AsFloat;
    Close;
  end;
end;

{procedure TdmdDatos.ActualizaCosteLineas(vIdAlbv, vCosteUnidad: double; vModificarCostesManuales: boolean);
var
  NaxAlbaran : albaran;
  NaxVarios  : Varios;
  lLineas    : array of double;
  i          : integer;
  lNumLin    : double;
  lObtPrcCoste : string;
  lCodArt, lCodAlm : string;
  lPrcCoste  : double;
lGrupoKit, lGrupoKitAnt : integer;
begin
  // 1) Capturar los IDLIN (identificador estable) y CERRAR el cursor antes de
  //    tocar el documento. No se guarda NUMLINALB porque AnadirLinea lo cambia.
  SetLength(lLineas, 0);

  lGrupoKit := 0;
  lGrupoKitAnt := 0;
  with qLineasCoste do
  begin
    Close;
    SQL.Clear;
    SQL.Add('select idlin, grupokit from linealba with(nolock)');
    SQL.Add('where idalbv = ' + FormateaFloatSql(vIdAlbv));
    SQL.Add('order by ordlin, numlinalb');
    Open;
    while not Eof do
    begin
      lGrupoKit :=  FieldByName('grupokit').AsInteger;
      if lgrupoKit <> lGrupokitAnt then
      begin
        SetLength(lLineas, Length(lLineas) + 1);
        lLineas[High(lLineas)] := FieldByName('idlin').AsFloat;
      end;
      lGrupoKitAnt := lGrupoKit;
      Next;
    end;
    Close;
  end;

  if Length(lLineas) = 0 then Exit;

  NaxVarios  := coVarios.Create;
  NaxAlbaran := coAlbaran.Create;
  NaxAlbaran.Iniciar;
  try
    NaxAlbaran.OmitirMensajes := True;

    for i := 0 to High(lLineas) do
    begin
      // Numero de linea actual de ese IDLIN. Si la linea ya no existe, se salta.
      lNumLin := NumLineaPorIdLin(vIdAlbv, lLineas[i]);
      if lNumLin = 0 then
        Continue;

      // Un ciclo Modifica..Anade por linea: tras AnadirLinea la linea se graba
      // y se renumera, por lo que no se puede volver a EditarLinea en la misma
      // edicion del documento.
      NaxAlbaran.Modifica(vIdAlbv, False);
      try
        NaxAlbaran.EditarLinea(lNumLin);

        // Leer del propio documento, no del dataset (ya esta cerrado)
        lObtPrcCoste := NaxAlbaran.AsStringLin['ObtPrcCoste'];
        lCodArt      := NaxAlbaran.AsStringLin['CodArt'];
        lCodAlm      := NaxAlbaran.AsStringLin['CodAlm'];

        if (UpperCase(lObtPrcCoste) <> 'MANU') or vModificarCostesManuales then
        begin
          //lPrcCoste := IfNull(NaxAlbaran.AsFloatLin['SOL_COSTEANTERIOR'], 0);
          if UpperCase(lObtPrcCoste) <> 'MANU' then
             lPrcCoste := IfNull(NaxVarios.ObtPrecioCoste(lCodArt, lCodAlm, lObtPrcCoste), 0)
          else
             lPrcCoste := NaxVarios.ObtPrecioMedio(lCodArt,lCodAlm);

          if (lPrcCoste = 0) and (UpperCase(lObtPrcCoste) <> 'MANU') then
            lPrcCoste := IfNull(NaxVarios.ObtPrecioCoste(lCodArt, lCodAlm, lObtPrcCoste), 0);

          if (lPrcCoste = 0) and (UpperCase(lObtPrcCoste) = 'MANU') then
            lPrcCoste := NaxAlbaran.AsFloatLin['PrcMedio'];

          NaxAlbaran.AsFloatLin['PrcMedio'] := IfNull(lPrcCoste + vCosteUnidad, 0);
          NaxAlbaran.AsStringLin['SOL_MODCOSTESADICIONALES'] := 'T';

          NaxAlbaran.AnadirLinea;
          aGuardadoPorDll[TTablaA3.tipoDocumentoPorParam('AV')] := 'T';
          NaxAlbaran.Anade;
        end
        else
        begin
          // Linea con coste manual que no hay que tocar: no se graba nada.
          NaxAlbaran.CancelaLin;
          NaxAlbaran.Cancela;
        end;
      except
        aGuardadoPorDll[TTablaA3.tipoDocumentoPorParam('AV')] := 'F';
        try
          NaxAlbaran.Cancela;
        except
        end;
        raise;
      end;
    end;
  finally
    NaxAlbaran.Acabar;
  end;
end;   }


function TdmdDatos.BuscarNumeroDocumento(vIdDoc: double; vTipo: string): string;
begin
    with query do
  begin
    close;
    sql.Clear;

    sql.Add('Select TipoCont, Serie, NumDoc from '+ TTAblaA3.Tabla(vTipo) + ' with(nolock)');
    sql.Add('where ' + TTablaA3.Codigo(vTipo)+ '  = ' + formateafloatsql(vIdDoc));

    open;

    result := Trim(FieldByName('TipoCont').asstring )  +'/' + Trim(fieldbyname('serie').AsString) + '/' + Inttostr(Trunc(fieldbyname('numdoc').AsFloat));
  end;
end;

function TdmdDatos.BuscarParam(vIdalbv:double; vparametro: string): boolean;
begin
  with query do
  begin
    close;
    sql.Clear;

    sql.Add('Select coalesce(' + vparametro + ',''F'') Parametro from cabealbv with(nolock)');
    sql.Add('where idalbv = ' + formateafloatsql(vIdAlbv));

    open;

    result := FieldByName('parametro').asstring = 'T';
  end;
end;

function TdmdDatos.CalcularBultosArticulo(vCodArt: string; vPaquetes: integer;
  vDocumento: string): integer;
var
   lCampo:string;
begin
  if vdocumento = 'AV' then
      lCampo := 'PaqBulV'
  else
      lCampo := 'PaqBulC';

  with query do
  begin
    close;
    sql.Clear;

    sql.Add('Select '  + lCampo + ' paqbul from articulo with(nolock)' );
    sql.Add('where codart = ' + quotedstr(vCodArt));

    open;
    if fieldbyname('paqbul').AsFloat <> 0 then
       result := Ceil(vPaquetes / fieldbyname('paqbul').AsFloat)
    else
       result := 1;
  end;

end;

function TdmdDatos.CalcularPaquetesArticulo(vCodArt: string; vUnidades: double;
  vDocumento: string): integer;
var
   lCampo:string;
begin
  if vdocumento = 'AV' then
      lCampo := 'UniPaqV'
  else
      lCampo := 'UniPaqC';

  with query do
  begin
    close;
    sql.Clear;

    sql.Add('Select '  + lCampo + ' unipaq from articulo with(nolock)' );
    sql.Add('where codart = ' + quotedstr(vCodArt));

    open;
    if fieldbyname('Unipaq').AsFloat <> 0 then
        result := Ceil(vUnidades / fieldbyname('Unipaq').AsFloat)
    else
        result := 1;
  end;
end;

procedure TdmdDatos.EliminaCostesAdicionalesAlbaran(vIdALbv: double);
begin
   with query do
  begin
    close;
    sql.Clear;

    sql.Add('Delete sol_costesadicionales where sol_idalbv = ' + formateafloatsql(vIdAlbv));

    execsql;
  end;
end;

procedure TdmdDatos.GenerarRegularizacionesAlternativosVenta(
  const IdAlbv: Double; vArticulosExcluidosCajasList:TStringList);
type
  TLinea = record
    CodAlm: string;
    CodArt: string;
    Cantidad: Double; // Valor positivo; el movimiento de stock es negativo.
  end;
var
  Q, QControl, QAux, QLin: TADOQuery;
  Deseadas: array of TLinea;
  Almacenes: TStringList;
  Reg: IRegularizacion;
  IdReg, NuevoId: Currency;
  I, J, K: Integer;
  Alm, Estado, Avisos: string;
  Existe, Cambiado, Iniciado: Boolean;
  TotalDeseado, TotalActual: Double;
  CodArt: string;
  li:integer;
  lCajas : boolean;

  procedure Ejecutar(const SQLTexto: string; const AIdReg: Currency = 0);
  begin
    QAux.Close;
    QAux.SQL.Text := SQLTexto;
    if Pos(':ALB',SQLTexto)>0 then
      QAux.Parameters.ParamByName('ALB').Value := IdAlbv;
    if Pos(':ALM',SQLTexto)>0 then
      QAux.Parameters.ParamByName('ALM').Value := Alm;
    if Pos(':REG',SQLTexto)>0 then
      QAux.Parameters.ParamByName('REG').Value := AIdReg;
    QAux.ExecSQL;
  end;

  procedure GuardarDetalle;
  var
    L:integer;
  begin
    // Este detalle es la fotografia completa de cantidades ya regularizadas.
    Ejecutar('DELETE FROM dbo.SOL_REGALT_DET WHERE IDALBV=:ALB AND CODALM=:ALM');
    for L := 0 to High(Deseadas) do
      if (Deseadas[L].CodAlm = Alm) and (Deseadas[L].Cantidad > 0.000001) then
      begin
        QAux.Close;
        QAux.SQL.Text := 'INSERT INTO dbo.SOL_REGALT_DET ' +
          '(IDALBV,CODALM,CODART,UNIDADES) VALUES (:ALB,:ALM,:ART,:UNI)';
        QAux.Parameters.ParamByName('ALB').Value := IdAlbv;
        QAux.Parameters.ParamByName('ALM').Value := Alm;
        QAux.Parameters.ParamByName('ART').Value := Deseadas[L].CodArt;
        QAux.Parameters.ParamByName('UNI').Value := Deseadas[L].Cantidad;
        QAux.ExecSQL;
      end;
  end;

  procedure LeerLineasReg(const AIdReg: Currency);
  begin
    QLin.Close;
    QLin.SQL.Text :=
      'SELECT NUMLIN,CODART,UNIDADES FROM LINEREGU ' +
      'WHERE IDREG=:REG ORDER BY NUMLIN';
    QLin.Parameters.ParamByName('REG').Value := AIdReg;
    QLin.Open;
  end;

begin

  if IdAlbv <= 0 then Exit;
  Q := TADOQuery.Create(nil);
  QControl := TADOQuery.Create(nil);
  QAux := TADOQuery.Create(nil);
  QLin := TADOQuery.Create(nil);
  Almacenes := TStringList.Create;
  try
    Q.Connection := query.Connection;
    QControl.Connection := query.Connection;
    QAux.Connection := query.Connection;
    QLin.Connection := query.Connection;
    Almacenes.Sorted := True;
    Almacenes.Duplicates := dupIgnore;

     // ==================================================
    // CALCULAR CAJAS EXCLUYENDO ARTICULOS ORIGINALES
    // ==================================================

    Q.SQL.Text :=
      'SELECT L.CODALM, A.CODARTALT AS CODART, ' +
      'CEILING(SUM(CAST(L.UNIDADES AS decimal(22,6)) / ' +
      'CAST(A.UNIPAQV AS decimal(22,6)))) AS UNIDADES ' +
      'FROM LINEALBA L ' +
      'INNER JOIN ARTICULO A ON A.CODART = L.CODART ' +
      'WHERE L.IDALBV = :ALB ' +
      ' AND L.UNIDADES > 0 ' +
      ' AND NULLIF(LTRIM(RTRIM(A.CODARTALT)), '''') IS NOT NULL ' +
      ' AND A.UNIPAQV > 0 ';

    // Excluir articulos ORIGINALES antes de calcular.
    // Usamos parametros para evitar SQL Injection.

    for li := 0 to vArticulosExcluidosCajasList.Count - 1 do
    begin
      if Trim(vArticulosExcluidosCajasList[li]) <> '' then
      begin
        Q.SQL.Text := Q.SQL.Text +
          ' AND UPPER(LTRIM(RTRIM(L.CODART))) <> :EXC' +
          IntToStr(li) + ' ';
      end;
    end;

    Q.SQL.Text := Q.SQL.Text +
      'GROUP BY L.CODALM, A.CODARTALT ' +
      'ORDER BY L.CODALM, A.CODARTALT';

    Q.Parameters.ParamByName('ALB').Value := IdAlbv;

    // Asignar parametros de exclusiones.

    for li := 0 to vArticulosExcluidosCajasList.Count - 1 do
    begin
      if Trim(vArticulosExcluidosCajasList[li]) <> '' then
      begin
        Q.Parameters.ParamByName('EXC' + IntToStr(li)).Value :=
          UpperCase(Trim(vArticulosExcluidosCajasList[li]));
      end;
    end;

    Q.Open;

    while not Q.Eof do
    begin
      I := Length(Deseadas);
      SetLength(Deseadas, I + 1);

      Deseadas[I].CodAlm :=
        Q.FieldByName('CODALM').AsString;

      Deseadas[I].CodArt :=
        Q.FieldByName('CODART').AsString;

      Deseadas[I].Cantidad :=
        Q.FieldByName('UNIDADES').AsFloat;

      Almacenes.Add(Deseadas[I].CodAlm);

      Q.Next;
    end;

    Q.Close;

    // Incluir almacenes que ya tenian regularizacion pero ahora tienen cero
    // lineas requeridas (por reduccion o eliminacion en el AV).
    Q.SQL.Text := 'SELECT CODALM FROM dbo.SOL_REGALT_AV WHERE IDALBV=:ALB';
    Q.Parameters.ParamByName('ALB').Value := IdAlbv;
    Q.Open;
    while not Q.Eof do
    begin
      Almacenes.Add(Q.FieldByName('CODALM').AsString);
      Q.Next;
    end;
    Q.Close;

    Avisos := '';
    for I := 0 to Almacenes.Count-1 do
    begin
      Alm := Almacenes[I];
      if Trim(Alm)='' then
        raise Exception.Create('AV '+FloatToStr(IdAlbv)+': CODALM vacio');

      QControl.Close;
      QControl.SQL.Text :=
        'SELECT ESTADO,IDREG FROM dbo.SOL_REGALT_AV ' +
        'WHERE IDALBV=:ALB AND CODALM=:ALM';
      QControl.Parameters.ParamByName('ALB').Value := IdAlbv;
      QControl.Parameters.ParamByName('ALM').Value := Alm;
      QControl.Open;
      Existe := not QControl.Eof;
      IdReg := 0;
      if Existe then
      begin
        Estado := QControl.FieldByName('ESTADO').AsString;
        if not QControl.FieldByName('IDREG').IsNull then
          IdReg := QControl.FieldByName('IDREG').AsCurrency;
      end
      else Estado := '';
      QControl.Close;
      if Existe and ((Estado <> 'C') or (IdReg <= 0)) then
        raise Exception.Create('Regularizacion de AV '+FloatToStr(IdAlbv)+
          ', almacen '+Trim(Alm)+' pendiente de comprobacion (estado '+Estado+').');

      // Comparar estado deseado con el detalle persistido.
      Cambiado := not Existe;
      if Existe then
      begin
        QControl.SQL.Text :=
          'SELECT CODART,UNIDADES FROM dbo.SOL_REGALT_DET ' +
          'WHERE IDALBV=:ALB AND CODALM=:ALM';
        QControl.Parameters.ParamByName('ALB').Value := IdAlbv;
        QControl.Parameters.ParamByName('ALM').Value := Alm;
        QControl.Open;
        while not QControl.Eof do
        begin
          CodArt := QControl.FieldByName('CODART').AsString;
          TotalActual := QControl.FieldByName('UNIDADES').AsFloat;
          TotalDeseado := 0;
          for J := 0 to High(Deseadas) do
            if (Deseadas[J].CodAlm=Alm) and (Deseadas[J].CodArt=CodArt) then
              TotalDeseado := Deseadas[J].Cantidad;
          if Abs(TotalDeseado-TotalActual)>0.00001 then Cambiado := True;
          QControl.Next;
        end;
        QControl.Close;
        for J := 0 to High(Deseadas) do
          if Deseadas[J].CodAlm=Alm then
          begin
            QControl.SQL.Text :=
              'SELECT COUNT(*) AS N FROM dbo.SOL_REGALT_DET ' +
              'WHERE IDALBV=:ALB AND CODALM=:ALM AND CODART=:ART';
            QControl.Parameters.ParamByName('ALB').Value := IdAlbv;
            QControl.Parameters.ParamByName('ALM').Value := Alm;
            QControl.Parameters.ParamByName('ART').Value := Deseadas[J].CodArt;
            QControl.Open;
            if QControl.FieldByName('N').AsInteger=0 then Cambiado := True;
            QControl.Close;
          end;
      end;
      if not Cambiado then Continue;

      TotalDeseado := 0;
      for J := 0 to High(Deseadas) do
        if Deseadas[J].CodAlm=Alm then
          TotalDeseado := TotalDeseado+Deseadas[J].Cantidad;

      // La regularizacion vacia puede ser rechazada por a3ERP. Nunca
      // eliminar el documento silenciosamente: requerir confirmacion manual.
      if TotalDeseado < 0.000001 then
        raise Exception.Create('AV '+ BuscarNumeroDocumento(IdAlbv,'AV')+', almacen '+
          Trim(Alm)+': regularizacion '+ BuscarNumeroDocumento(IdReg,'RE') +' quedaria sin lineas; revisar anulacion.');

      // Marcar ANTES de llamar a ActiveX para evitar reintentos peligrosos.
      if Existe then
        Ejecutar('UPDATE dbo.SOL_REGALT_AV SET ESTADO=''P'' ' +
          'WHERE IDALBV=:ALB AND CODALM=:ALM AND ESTADO=''C''')
      else
      begin
        QAux.SQL.Text :=
          'INSERT INTO dbo.SOL_REGALT_AV (IDALBV,CODALM,ESTADO,FECHA) ' +
          'VALUES (:ALB,:ALM,''P'',:FECHA)';
        QAux.Parameters.ParamByName('ALB').Value := IdAlbv;
        QAux.Parameters.ParamByName('ALM').Value := Alm;
        QAux.Parameters.ParamByName('FECHA').Value := Now;
        QAux.ExecSQL;
      end;

      Reg := nil;
      Iniciado := False;
      try
        Reg := CoRegularizacion.Create;
        Reg.Iniciar;
        Iniciado := True;
        if Existe then
        begin
          Reg.Modifica(IdReg);
          LeerLineasReg(IdReg);
          // Borrar lineas de mayor a menor para evitar desplazamientos.
          // Primero almacenar identificadores, no mantener cursor activo.
          // QLin devuelve NUMLIN (no IDLIN).
          // Las regularizaciones de esta DLL son documentos exclusivos.
          while not QLin.Eof do
          begin
            Reg.BorrarLinea(QLin.FieldByName('NUMLIN').AsCurrency);
            QLin.Next;
          end;
          QLin.Close;
        end
        else
          Reg.Nuevo(FormatDateTime('dd/mm/yyyy',Date),Alm);
          Reg.AsStringCab['Motivo'] := 'REGULARIZACIÓN hecha por el albarán ' + BuscarNumeroDocumento(IdAlbv,'AV') ;

        for K := 0 to High(Deseadas) do
          if Deseadas[K].CodAlm=Alm then
          begin
            Reg.NuevaLineaArt(Deseadas[K].CodArt,-Deseadas[K].Cantidad);
            Reg.AnadirLinea;
          end;
        NuevoId := Reg.Anade;
        if NuevoId<=0 then
          raise Exception.Create('ActiveX no devuelve IDREG valido');
        if Existe and (NuevoId<>IdReg) then
          raise Exception.Create('ActiveX ha cambiado el IDREG; revisar documento');
        IdReg := NuevoId;

        // Solo al confirmar ActiveX actualizar la fotografia SQL.
        // Si falla esta fase, ESTADO=P evita repetir el descuento.
        QAux.Connection.BeginTrans;
        try
          GuardarDetalle;
          Ejecutar('UPDATE dbo.SOL_REGALT_AV SET ESTADO=''C'',IDREG=:REG ' +
            'WHERE IDALBV=:ALB AND CODALM=:ALM AND ESTADO=''P''',IdReg);
          QAux.Connection.CommitTrans;
        except
          QAux.Connection.RollbackTrans;
          raise;
        end;
        {if Existe then
          Avisos := Avisos+'Regularizacion '+BuscarNumeroDocumento(IdReg,'RE')+
            ' modificada .' + sLineBreak
        else
          Avisos := Avisos+'Regularizacion '+BuscarNumeroDocumento(IdReg,'RE')+
            ' creada .' + sLineBreak; }
      except
        on E: Exception do
        begin
          if Iniciado then
            try Reg.Cancela; except end;
          raise Exception.Create('AV '+BuscarNumeroDocumento(IdAlbv,'AV')+', almacen '+
            Trim(Alm)+': '+E.Message+
            '. Estado P: revisar antes de reintentar.');
        end;
      end;
      if Iniciado then Reg.Acabar;
      Reg := nil;
    end;
    if Avisos<>'' then
      MessageDlg(Avisos,mtInformation,[mbOK],0);
  finally
    Almacenes.Free;
    QLin.Free;
    QAux.Free;
    QControl.Free;
    Q.Free;
  end;
end;

function TdmdDatos.ObtenerCodPro(vIdAlbc: double): string;
begin
   with query do
   begin
     close;
     sql.Clear;

     sql.Add('Select p.Param1 from cabealbc c with(nolock)');
     sql.Add('left outer join proveed p with(nolock) on p.codpro = c.codpro');
     sql.add(' where c.idalbc = ' + formateafloatsql(vIdAlbc));

     open;

     result := fieldbyname('Param1').AsString;
   end;
end;

procedure TdmdDatos.ObtenerLineasConLote(vIdAlbc: double);
var
  lcadena:string;
begin
   with qLineasLote do
   begin
     close;
     sql.Clear;

     // Obtenemos todas las líneas con lotes, que habría que actualizar.
     sql.Add('Select l.idlin from linealba as l with(nolock) ');
     sql.Add(' left outer join articulo with(nolock) on articulo.codart = l.codart ');
     sql.Add(' where articulo.haylotes = ''T'' ');
     sql.Add(' and ltrim(l.lote) = '''' ');
     sql.Add(' and l.idalbc= ' + formateafloatsql(vIdAlbc)+ ' and l.unidades > 0 ');


     lCadena := sql.Text;
     open;

   end;
end;

function TdmdDatos.SumaCostesAdiciones(vIdAlbv: double): double;
begin
  with query do
  begin
    close;
    sql.Clear;

    sql.Add('Select sum(coalesce(sol_coste,0)) coste from sol_costesadicionales with(nolock)');
    sql.Add('where sol_idalbv = ' + formateafloatsql(vIdAlbv));
    sql.Add('and coalesce(sol_sumar,''F'') = ''T''');

    open;

    result := fieldbyname('coste').AsFloat;

  end;
end;

function TdmdDatos.SumaUnidadesLineas(vIdAlbv: double; ModificarCostesManuales:boolean): double;
begin
    with query do
  begin
    close;
    sql.Clear;

    sql.Add('Select sum(coalesce(unidades,0)) unidades from linealba with(nolock)');
    sql.Add('where idalbv = ' + formateafloatsql(vIdAlbv));
    if not ModificarCostesManuales then
         sql.add('and obtprccoste <> ''MANU''');

    open;

    result := fieldbyname('unidades').AsFloat;

  end;
end;


// NUEVO: trabaja sobre un AV ya confirmado. Nunca ejecuta UPDATE de documentos.

{procedure TdmdDatos.ProcesarAlternativosAlbaran(const IdAlbC: Double);
type
  TGrupo = record
    IdPedC: Double;
    CodAlternativo: string;
    Necesarias: Double;
    YaEnAlbaran: Double;
  end;

  TLineaPlan = record
    NumLinPed: Double;
    Cantidad: Double;
  end;

var
  QGrupos, QLineas: TADOQuery;
  Grupos: array of TGrupo;
  Plan: array of TLineaPlan;
  NaxAlbaran: Albaran;
  I, J, N: Integer;
  Necesarias, Disponibles, Restantes, Pend, Cantidad: Double;
  Preparado, MarcaGuardado: Boolean;
  Aviso: string;

  function Num(const Valor: Double): string;
  begin
    Result := FormatFloat('0.######', Valor);
  end;

begin
  if IdAlbC <= 0 then Exit;

  QGrupos := TADOQuery.Create(nil);
  QLineas := TADOQuery.Create(nil);

  try
    QGrupos.Connection := query.Connection;
    QLineas.Connection := query.Connection;

    // Calculamos las cajas necesarias como magnitud positiva.
    // Las cajas ya servidas aparecen con unidades negativas,
    // por lo que invertimos su signo para descontarlas.

    QGrupos.SQL.Text :=
      'SELECT L.IDPEDC, A.CODARTALT, ' +
      ' CEILING(L.UNIDADES / A.UNIPAQC) AS NECESARIAS, ' +
      ' (SELECT -COALESCE(X.UNIDADES,0) FROM LINEALBA X ' +
      '   WHERE X.IDALBC = :ALB2 AND X.IDPEDC = L.IDPEDC ' +
      '     AND X.CODART = A.CODARTALT) AS YA_EN_ALBARAN ' +
      'FROM LINEALBA L INNER JOIN ARTICULO A ON A.CODART = L.CODART ' +
      'WHERE L.IDALBC = :ALB AND L.IDPEDC IS NOT NULL ' +
      ' AND NULLIF(LTRIM(RTRIM(A.CODARTALT)), '''') IS NOT NULL ' +
      ' AND L.UNIDADES > 0 ' +
      ' AND A.UNIPAQC > 0 ';
  

    QGrupos.Parameters.ParamByName('ALB').Value := IdAlbC;
    QGrupos.Parameters.ParamByName('ALB2').Value := IdAlbC;
    QGrupos.Open;

    while not QGrupos.Eof do
    begin
      N := Length(Grupos);
      SetLength(Grupos, N + 1);

      Grupos[N].IdPedC :=
        QGrupos.FieldByName('IDPEDC').AsFloat;

      Grupos[N].CodAlternativo :=
        QGrupos.FieldByName('CODARTALT').AsString;

      Grupos[N].Necesarias :=
        QGrupos.FieldByName('NECESARIAS').AsFloat;

      Grupos[N].YaEnAlbaran :=
        QGrupos.FieldByName('YA_EN_ALBARAN').AsFloat;

      QGrupos.Next;
    end;

    QGrupos.Close;

    for I := 0 to High(Grupos) do
    begin
      // Ambas cantidades son magnitudes positivas.
      // Restamos las cajas negativas ya servidas.
      Necesarias :=
        Grupos[I].Necesarias - Grupos[I].YaEnAlbaran;

      if Necesarias <= 0.000001 then Continue;
      if Grupos[I].Necesarias <= 0 then Continue;

      QLineas.Close;

      // CAMBIO: buscamos pendientes NEGATIVOS.
      // Los convertimos a magnitud positiva para
      // calcular cuantas cajas podemos servir.
      QLineas.SQL.Text :=
        'SELECT top 1 NUMLINPED, ' +
        ' (UNIDADES-COALESCE(UNISERVIDA,0)-COALESCE(UNIANULADA,0)) AS PENDIENTES ' +
        'FROM LINEPEDI WHERE IDPEDC = :PED AND CODART = :ART ' +
        ' AND UNIDADES-COALESCE(UNISERVIDA,0)-COALESCE(UNIANULADA,0) < 0 ' +
        'ORDER BY NUMLINPED';

      QLineas.Parameters.ParamByName('PED').Value :=
        Grupos[I].IdPedC;

      QLineas.Parameters.ParamByName('ART').Value :=
        Grupos[I].CodAlternativo;

      QLineas.Open;

      SetLength(Plan, 0);

      Cantidad := Necesarias;



          N := Length(Plan);
          SetLength(Plan, N + 1);

          Plan[N].NumLinPed :=
            QLineas.FieldByName('NUMLINPED').AsFloat;

          // CAMBIO: guardamos cantidad NEGATIVA
          // para servirla con el signo del pedido.
          Plan[N].Cantidad := - Cantidad;

      QLineas.Close;


      MarcaGuardado := False;

      try
        NaxAlbaran := CoAlbaran.Create;
        NaxAlbaran.Iniciar;


        NaxAlbaran.Modifica(IdAlbC, True);

        NaxAlbaran.IniciarServir(
          'P', Grupos[I].IdPedC, False
        );

        for J := 0 to High(Plan) do
        begin
          // CAMBIO: la cantidad enviada es NEGATIVA.
          NaxAlbaran.ServirLinea(
            0,
            Plan[J].NumLinPed,
            0,
            0,
            Plan[J].Cantidad,
            0,
            '',
            '',
            '',
            ''
          );
        end;

        NaxAlbaran.FinServir;

        // Mismo patron de recursividad
        // que ActualizaCosteLineas.
        aGuardadoPorDll[
          TTablaA3.tipoDocumentoPorParam('AC')
        ] := 'T';

        MarcaGuardado := True;

        NaxAlbaran.Anade;

      except
        on E: Exception do
        begin
          if MarcaGuardado then
            aGuardadoPorDll[
              TTablaA3.tipoDocumentoPorParam('AC')
            ] := 'F';

          if Assigned(NaxAlbaran) and Preparado then
            try
              NaxAlbaran.Cancela;
            except
            end;

          MessageDlg( E.Message, mtError,
            [mbOK],
            0
          );
        end;
      end;

      if Assigned(NaxAlbaran) and Preparado then
        try
          NaxAlbaran.Acabar;
        except
        end;
    end;

  finally
    QLineas.Free;
    QGrupos.Free;
  end;
end;       }

procedure TdmdDatos.ProcesarAlternativosAlbaran(const IdAlbC: Double; vArticulosExcluidosCajasList: TStringList);
type
  TGrupo = record
    IdPedC: Double;
    NumLinOriginal: Double;
    NumLinAlternativo: Double;
    CodOriginal: string;
    CodAlternativo: string;
    Necesarias: Double;
  end;

var
  QGrupos, QLineas: TADOQuery;
  Grupos: array of TGrupo;
  NaxAlbaran: Albaran;
  I, N: Integer;
  Necesarias, YaEnAlbaran, Pendientes, Cantidad: Double;
  Preparado, MarcaGuardado: Boolean;
  GuardadoAnterior: string;

  function Num(const Valor: Double): string;
  begin
    Result := FormatFloat('0.######', Valor);
  end;

  function EsArticuloExcluido(const CodArt: string): Boolean;
  var
    Lista: TStringList;
    I: Integer;
  begin
    Result := False;

    if vArticulosExcluidosCajasList.Count = 0 then
      Exit;

     for I := 0 to vArticulosExcluidosCajasList.Count - 1 do
      begin
        if SameText(Trim(vArticulosExcluidosCajasList[I]), Trim(CodArt)) then
        begin
          Result := True;
          Exit;
        end;
      end;
  end;

begin
  if IdAlbC <= 0 then
    Exit;

  QGrupos := TADOQuery.Create(nil);
  QLineas := TADOQuery.Create(nil);

  try
    QGrupos.Connection := query.Connection;
    QLineas.Connection := query.Connection;

    SetLength(Grupos, 0);

    // ==================================================
    // 1. LOCALIZAR LAS LINEAS ORIGINALES DEL ALBARAN
    //    Y SU LINEA ALTERNATIVA EN EL PEDIDO
    // ==================================================

    QGrupos.SQL.Text :=
      'SELECT ' +
      ' L.IDPEDC, ' +
      ' L.NUMLINPED AS NUMLIN_ORIGINAL, ' +
      ' L.CODART AS COD_ORIGINAL, ' +
      ' A.CODARTALT, ' +
      ' PALT.NUMLINPED AS NUMLIN_ALTERNATIVO, ' +
      ' PALT.CODART AS COD_ALTERNATIVO, ' +
      ' PALT.UNIDADES AS UNIDADES_ALTERNATIVO, ' +
      ' CEILING( ' +
      '   SUM(CAST(L.UNIDADES AS DECIMAL(18,6))) / ' +
      '   MAX(CAST(A.UNIPAQC AS DECIMAL(18,6))) ' +
      ' ) AS NECESARIAS ' +

      'FROM LINEALBA L ' +

      'INNER JOIN ARTICULO A ' +
      ' ON A.CODART = L.CODART ' +

      // Buscamos la siguiente linea real del pedido.

      'OUTER APPLY ( ' +
      ' SELECT TOP 1 ' +
      '   P.NUMLINPED, P.CODART, P.UNIDADES ' +
      ' FROM LINEPEDI P ' +
      ' WHERE P.IDPEDC = L.IDPEDC ' +
      '   AND P.NUMLINPED > L.NUMLINPED ' +
      ' ORDER BY P.NUMLINPED ' +
      ') PALT ' +

      'WHERE L.IDALBC = :ALB ' +
      ' AND L.IDPEDC IS NOT NULL ' +
      ' AND L.NUMLINPED IS NOT NULL ' +
      ' AND L.UNIDADES > 0 ' +
      ' AND NULLIF(LTRIM(RTRIM(A.CODARTALT)), '''') ' +
      '     IS NOT NULL ' +
      ' AND A.UNIPAQC > 0 ' +

      'GROUP BY ' +
      ' L.IDPEDC, ' +
      ' L.NUMLINPED, ' +
      ' L.CODART, ' +
      ' A.CODARTALT, ' +
      ' PALT.NUMLINPED, ' +
      ' PALT.CODART, ' +
      ' PALT.UNIDADES ' +

      'ORDER BY L.IDPEDC, L.NUMLINPED';

    QGrupos.Parameters.ParamByName('ALB').Value := IdAlbC;

    QGrupos.Open;

    // ==================================================
    // 2. CREAR GRUPOS Y VALIDAR LAS RELACIONES
    // ==================================================

    while not QGrupos.Eof do
    begin

      // Si el articulo original esta excluido,
      // no realizamos ningun tratamiento de cajas.
      if EsArticuloExcluido(
        QGrupos.FieldByName('COD_ORIGINAL').AsString
      ) then
      begin
        QGrupos.Next;
        Continue;
      end;

      // La linea alternativa debe existir.

      if QGrupos.FieldByName(
        'NUMLIN_ALTERNATIVO').IsNull then
      begin
        raise Exception.Create(
          'No existe linea alternativa para el articulo ' +
          QGrupos.FieldByName('COD_ORIGINAL').AsString
        );
      end;

      // Comprobar que la siguiente linea corresponde
      // al articulo alternativo configurado.

      if Trim(QGrupos.FieldByName(
         'COD_ALTERNATIVO').AsString) <>
         Trim(QGrupos.FieldByName(
         'CODARTALT').AsString) then
      begin
        raise Exception.Create(
          'La linea siguiente al articulo ' +
          QGrupos.FieldByName('COD_ORIGINAL').AsString +
          ' no corresponde al alternativo ' +
          QGrupos.FieldByName('CODARTALT').AsString
        );
      end;

      // Las cantidades de las cajas deben ser negativas.

      if QGrupos.FieldByName(
         'UNIDADES_ALTERNATIVO').AsFloat >= 0 then
      begin
        raise Exception.Create(
          'La linea del articulo alternativo ' +
          QGrupos.FieldByName('CODARTALT').AsString +
          ' no tiene unidades negativas.'
        );
      end;

      N := Length(Grupos);
      SetLength(Grupos, N + 1);

      Grupos[N].IdPedC :=
        QGrupos.FieldByName('IDPEDC').AsFloat;

      Grupos[N].NumLinOriginal :=
        QGrupos.FieldByName('NUMLIN_ORIGINAL').AsFloat;

      Grupos[N].NumLinAlternativo :=
        QGrupos.FieldByName('NUMLIN_ALTERNATIVO').AsFloat;

      Grupos[N].CodOriginal :=
        QGrupos.FieldByName('COD_ORIGINAL').AsString;

      Grupos[N].CodAlternativo :=
        QGrupos.FieldByName('CODARTALT').AsString;

      Grupos[N].Necesarias :=
        QGrupos.FieldByName('NECESARIAS').AsFloat;

      QGrupos.Next;
    end;

    QGrupos.Close;

    // ==================================================
    // 3. PROCESAR CADA GRUPO
    // ==================================================

    for I := 0 to High(Grupos) do
    begin

      Necesarias := Grupos[I].Necesarias;

      QLineas.Close;

      // ==================================================
      // 4. CONSULTAR LAS CAJAS DE LA LINEA CONCRETA
      //
      // No buscamos por CODART solamente.
      // Filtramos por IDPEDC y NUMLINPED.
      // ==================================================

      QLineas.SQL.Text :=
        'SELECT ' +
        ' P.NUMLINPED, ' +

        ' (P.UNIDADES ' +
        '  - COALESCE(P.UNISERVIDA,0) ' +
        '  - COALESCE(P.UNIANULADA,0)) AS PENDIENTES, ' +

        ' (SELECT COALESCE(-SUM(X.UNIDADES),0) ' +
        '  FROM LINEALBA X ' +
        '  WHERE X.IDALBC = :ALB ' +
        '    AND X.IDPEDC = P.IDPEDC ' +
        '    AND X.NUMLINPED = P.NUMLINPED ' +
        ' ) AS YA_EN_ALBARAN ' +

        'FROM LINEPEDI P ' +
        'WHERE P.IDPEDC = :PED ' +
        ' AND P.NUMLINPED = :LIN ' +
        ' AND P.CODART = :ART';

      QLineas.Parameters.ParamByName('ALB').Value := IdAlbC;

      QLineas.Parameters.ParamByName('PED').Value :=
        Grupos[I].IdPedC;

      QLineas.Parameters.ParamByName('LIN').Value :=
        Grupos[I].NumLinAlternativo;

      QLineas.Parameters.ParamByName('ART').Value :=
        Grupos[I].CodAlternativo;

      QLineas.Open;

      if QLineas.Eof then
      begin
        raise Exception.Create(
          'No se encuentra la linea del articulo alternativo ' +
          Grupos[I].CodAlternativo +
          ' en el pedido.'
        );
      end;

      YaEnAlbaran :=
        QLineas.FieldByName('YA_EN_ALBARAN').AsFloat;

      Pendientes :=
        QLineas.FieldByName('PENDIENTES').AsFloat;

      QLineas.Close;

      // ==================================================
      // 5. CALCULAR LAS CAJAS QUE FALTAN
      // ==================================================

      Cantidad := Necesarias - YaEnAlbaran;

      // Si ya se han servido todas las cajas necesarias,
      // no hacemos nada.

      if Cantidad <= 0.000001 then
        Continue;

      // Las cantidades pendientes del alternativo
      // se encuentran en negativo.
      //
      // Ejemplo:
      // Pendientes = -450
      // Cantidad   =  450

      if Pendientes > -Cantidad + 0.000001 then
      begin
        raise Exception.Create(
          'No hay suficientes cajas pendientes del articulo ' +
          Grupos[I].CodAlternativo +
          ' en la linea ' +
          Num(Grupos[I].NumLinAlternativo) +
          '. Necesarias: ' + Num(Cantidad) +
          '. Pendientes: ' + Num(Abs(Pendientes))
        );
      end;

      // ==================================================
      // 6. SERVIR LA LINEA ALTERNATIVA CORRECTA
      // ==================================================

      NaxAlbaran := nil;
      Preparado := False;
      MarcaGuardado := False;

      GuardadoAnterior :=
        aGuardadoPorDll[
          TTablaA3.tipoDocumentoPorParam('AC')
        ];

      // TRY EXTERIOR: garantiza limpieza y restauracion.
      try

        // TRY INTERIOR: controla errores de NAX.
        try

          NaxAlbaran := CoAlbaran.Create;

          NaxAlbaran.Iniciar;
          Preparado := True;

          NaxAlbaran.Modifica(IdAlbC, True);

          NaxAlbaran.IniciarServir(
            'P',
            Grupos[I].IdPedC,
            False
          );

          // Servir exclusivamente la linea C13
          // asociada al articulo original.

          NaxAlbaran.ServirLinea(
            0,
            Grupos[I].NumLinAlternativo,
            0,
            0,
            -Cantidad,
            0,
            '',
            '',
            '',
            ''
          );

          NaxAlbaran.FinServir;

          // Evitar recursividad del evento de guardado.

          aGuardadoPorDll[
            TTablaA3.tipoDocumentoPorParam('AC')
          ] := 'T';

          MarcaGuardado := True;

          // Guardar albaran.
          NaxAlbaran.Anade;

        except
          on E: Exception do
          begin

            if Preparado then
            begin
              try
                NaxAlbaran.Cancela;
              except
                // No sustituir el error original.
              end;
            end;

            raise Exception.Create(
              'Error al servir cajas del articulo ' +
              Grupos[I].CodOriginal +
              ', linea alternativa ' +
              Num(Grupos[I].NumLinAlternativo) +
              ': ' + E.Message
            );

          end;
        end;

      finally

        // Restaurar siempre el indicador de guardado.

        if MarcaGuardado then
        begin
          aGuardadoPorDll[
            TTablaA3.tipoDocumentoPorParam('AC')
          ] := GuardadoAnterior;
        end;

        // Finalizar el objeto NAX.

        if Preparado then
        begin
          try
            NaxAlbaran.Acabar;
          except
            // Evitar errores durante la limpieza.
          end;
        end;

        NaxAlbaran := nil;

      end;

    end;

  finally

    QLineas.Free;
    QGrupos.Free;

  end;

end;


end.
