unit Dll_Solherbs;

interface

Uses dmDatos, Dialogs,RowObject, JncLib, SysUtils,dxCore,dll_modelo, DatosIni,
 System.Variants, System.DateUtils, Math;


procedure INICIAR(Empresa: PAnsiChar); stdcall;
procedure FINALIZAR; stdcall;
function ACTIVARMETODOSALSERVIR: Boolean; stdcall;
procedure DESPUESDEGUARDARDOCUMENTOV2(Documento: AnsiString; IdDoc: Double; Estado: integer); stdcall;
function REPINTAR(Tabla: AnsiString): boolean; stdcall;
function ANTESDEGUARDARDOCUMENTOV2(Documento: AnsiString; IdDoc: Double; var Cabecera: variant; var Lineas: variant;
  Estado: integer): boolean; stdcall;
function ANTESDEGUARDARLINEAV2(Documento: AnsiString; Cabecera: variant; Linea: variant; Estado: integer; var PermitirGuardar: boolean): variant; stdcall;
function CAMPOSAESCUCHARENDOCUMENTO(Documento: Ansistring; IdDoc: Double): OleVariant; stdcall;
function  ANTESDECAMBIODECAMPOENDOCUMENTOV2(Documento: String; IdDoc: Double;  Campo: String; const ValorAnterior, NuevoValor: OleVariant): OleVariant; stdcall;
procedure DESPUESDEGUARDARLINEAV2(Documento: AnsiString; Cabecera: variant; Linea: variant; Estado: integer); stdcall;

procedure CalculoLotes(vIdAlbc:double);
var
  Bd:TdmdDatos;
  DatosIniAplicacion: TDatosIniAplicacion;
  CambiadoPrcMedio: boolean;
  NoModificarCostes : boolean;
  ProcesandoAlternativos : boolean;

implementation

procedure INICIAR(Empresa: PAnsiChar); stdcall;
begin
  dxInitialize;
  Bd := TdmdDatos.Create(nil);
  Bd.Conecta(Empresa);
  DatosIniAplicacion := TDatosIniAplicacion.Create;
  bd.IniciaEnlace;
  CambiadoPrcMedio := False;
  NoModificarCostes := False;
  ProcesandoAlternativos := False;
end;

procedure FINALIZAR; stdcall;
begin
   DatosIniAplicacion.Free;
   bd.FinalizaEnlace;
   Bd.Free;
   dxFinalize;
end;
function REPINTAR(Tabla: AnsiString): boolean; stdcall;
begin
  result := True;
end;
function CAMPOSAESCUCHARENDOCUMENTO(Documento: Ansistring; IdDoc: Double): OleVariant; stdcall;
begin
   if Documento = 'AV' then
  begin
    result := varArrayCreate([0, 3], varVariant);
    result[0] := 3;
    result[1] := 'Linea.PrcMedio';
    result[2] := 'Linea.ObtPrcCoste';
    result[3] := 'Cabecera.'+ DatosIniAplicacion.paramnomodificarcostes;
  end
  else
    result := Null;

end;
function  ANTESDECAMBIODECAMPOENDOCUMENTOV2(Documento: String; IdDoc: Double;  Campo: String; const ValorAnterior, NuevoValor: OleVariant): OleVariant; stdcall;
begin
  if campo = 'Linea.PrcMedio' then
  begin
     if (RoundTo(ValorAnterior,8) <> RoundTo(NuevoValor,8)) then
     begin

       CambiadoPrcMedio := true;

     end;

  end;
  if ((campo = 'Linea.ObtPrcCoste') and not (NoModificarCostes)) then
  begin
     if ((ValorAnterior <> '') and (NuevoValor = 'MANU')) then
     begin
         Result := VarArrayOf([1, VarArrayOf(['SOL_COSTEANTERIOR', '0'])]);

     end;

  end;
  if uppercase(campo) = Uppercase('Cabecera.'+ DatosIniAplicacion.paramnomodificarcostes) then
  begin
     if NuevoValor = 'T' then
        NoModificarCostes := true
     else
        NoModificarCostes := false;

  end;

end;
function ANTESDEGUARDARLINEAV2(Documento: AnsiString; Cabecera: variant; Linea: variant; Estado: integer; var PermitirGuardar: boolean): variant; stdcall;
var
  lPrcCoste : double;
  lCostes : string;
  lcalcpaquetes, lCalcCostes:boolean;
  li:integer;
   lCodArt : string;
  lPaquetes, lBultos: double;
  lUnidades: double;
  lIdLinea: double;
  lProcedeImportador : boolean;
begin
    PermitirGuardar := true;

    lcalcpaquetes := true;
    lCalcCostes := true;

     for lI := 0 to DatosIniAplicacion.UsuariosExcluidosPaquetesList.Count - 1 do
        if (UPPERCASE(bd.NaxEnlace.Usuario)   = UPPERCASE(DatosIniAplicacion.UsuariosExcluidosPaquetesList[li])) then
        begin
            lcalcpaquetes := False;

        end;

     for lI := 0 to DatosIniAplicacion.UsuariosExcluidosCostesList.Count - 1 do
        if (UPPERCASE(bd.NaxEnlace.Usuario)   = UPPERCASE(DatosIniAplicacion.UsuariosExcluidosCostesList[li])) then
        begin
            lCalcCostes := False;

        end;

   lProcedeImportador := ifnull(TInternoDLL.GetValorCampoVarStr(Linea, 'Imp_ProcedeImportador'),'F') = 'T';

   if estado < 2 then
   begin
     lIdLinea := ifnull(TInternoDLL.GetValorCampoVarfloat(Linea, 'idlin'),0);

     if lCalcPaquetes and not lProcedeImportador then
     begin
       
       lUnidades :=  TInternoDLL.GetValorCampoVarFloat(Linea, 'unidades');
       lCodart := TInternoDLL.GetValorCampoVarStr(Linea, 'codart');
       lPaquetes := Bd.CalcularPaquetesArticulo(lCodArt, lUnidades, Documento);
       lBUltos := Bd.CalcularBultosArticulo(lCodArt, lPaquetes, Documento);

     end
     else
     begin

     end;
   end;


   if  ((Documento = 'AV') and (estado < 2) and (CambiadoPrcMedio) and not(NoModificarCostes) and (lCalcCostes)) then
   begin


      lPrcCoste := ifnull(TInternoDLL.GetValorCampoVarFloat(Linea, 'prcmedio'),0);

      lCostes := ifnull(TInternoDLL.GetValorCampoVarStr(Linea, 'SOL_MODCOSTESADICIONALES'),'F');
      NoModificarCostes := ifnull(TInternoDLL.GetValorCampoVarStr(Cabecera, DatosIniAplicacion.ParamNoModificarCostes),'F')= 'T';
      if NoModificarCostes then
      begin
         if lcalcpaquetes and not lProcedeImportador then
          begin

             result := varArrayCreate([0, 3], varVariant);
             result[0] := 3;
             result[1] := VarArrayOf(['BUltos',floattostr(lBultos) ]);
             result[2] := VarArrayOf(['Paquetes',floattostr(lPaquetes) ]);
             result[3] := VarArrayOf(['Unidades',floattostr(lUnidades) ]);

          end;
         Exit;
      end;
      if lCostes = 'T' then //Si la linea la estan modificando los costes, no hay que guardar el coste en el campo auxiliar
      begin

        if lcalcpaquetes and not lProcedeImportador then
        begin


           result := varArrayCreate([0, 4], varVariant);
           result[0] := 4;
           result[1] := VarArrayOf(['SOL_MODCOSTESADICIONALES', 'F']);
           result[2] := VarArrayOf(['BUltos',floattostr(lBultos) ]);
           result[3] := VarArrayOf(['Paquetes',floattostr(lPaquetes) ]);
           result[4] := VarArrayOf(['Unidades',floattostr(lUnidades) ]);

        end
        else
        begin

            result := varArrayCreate([0, 1], varVariant);
            result[0] := 1;
            result[1] := VarArrayOf(['SOL_MODCOSTESADICIONALES', 'F']);

        end;
      end
      else
      begin

        if ((estado < 2) and (CambiadoPrcMedio)) then
        begin

          if lcalcpaquetes and not lProcedeImportador then
          begin

             result := varArrayCreate([0, 4], varVariant);
             result[0] := 4;
             result[1] := VarArrayOf(['SOL_COSTEANTERIOR', lPrcCoste]);
             result[2] := VarArrayOf(['BUltos',floattostr(lBultos) ]);
             result[3] := VarArrayOf(['Paquetes',floattostr(lPaquetes) ]);
             result[4] := VarArrayOf(['Unidades',floattostr(lUnidades) ]);


          end
          else
          begin

              result := varArrayCreate([0, 1], varVariant);
              result[0] := 1;
              result[1] := VarArrayOf(['SOL_COSTEANTERIOR', lPrcCoste]);

          end;
        end
        else
        begin
          if (estado < 2) then
          begin
            result := varArrayCreate([0, 3], varVariant);
             result[0] := 3;
             result[1] := VarArrayOf(['BUltos',floattostr(lBultos) ]);
             result[2] := VarArrayOf(['Paquetes',floattostr(lPaquetes) ]);
             result[3] := VarArrayOf(['Unidades',floattostr(lUnidades) ]);
          end;
        end;
      end;

      CambiadoPrcMedio := False;

   end
   else
   begin

     if estado < 2 then
     begin
          if lcalcpaquetes and not lProcedeImportador then
          begin

             result := varArrayCreate([0, 3], varVariant);
             result[0] := 3;
             result[1] := VarArrayOf(['BUltos',floattostr(lBultos) ]);
             result[2] := VarArrayOf(['Paquetes',floattostr(lPaquetes) ]);
             result[3] := VarArrayOf(['Unidades',floattostr(lUnidades) ]);

          end;
     end;
   end;

   if  ((Documento = 'AC') and (estado < 2) and (lcalcpaquetes) and not lProcedeImportador) then
   begin
       result := varArrayCreate([0, 3], varVariant);
       result[0] := 3;
       result[1] := VarArrayOf(['BUltos',floattostr(lBultos) ]);
       result[2] := VarArrayOf(['Paquetes',floattostr(lPaquetes) ]);
       result[3] := VarArrayOf(['Unidades',floattostr(lUnidades) ]);
   end;

end;



procedure DESPUESDEGUARDARLINEAV2(Documento: AnsiString; Cabecera: variant; Linea: variant; Estado: integer); stdcall;
var
  lPrcMedioAnt: double;

begin
   if  ((Documento = 'AV') and (estado < 2) and not (NoModificarCostes)) then
   begin

      NoModificarCostes :=   ifnull(TInternoDLL.GetValorCampoVarStr(Cabecera, DatosIniAplicacion.ParamNoModificarCostes),'F')= 'T';

      if NoModificarCostes then
         exit;

     // lPrcMedioAnt := ifnull(TInternoDLL.GetValorCampoVarFloat(Linea, 'SOL_COSTEANTERIOR'),0);


   end;
end;
function ANTESDEGUARDARDOCUMENTOV2(Documento: AnsiString; IdDoc: Double; var Cabecera: variant; var Lineas: variant;
  Estado: integer): boolean; stdcall;
begin
   result := true;
   if ((Documento = 'AV') and (Estado = 2)) then
   begin

      bd.EliminaCostesAdicionalesAlbaran(idDoc);
   end;
end;
procedure DESPUESDEGUARDARDOCUMENTOV2(Documento: AnsiString; IdDoc: Double; Estado: integer); stdcall;
var
  lImporteCosteAdicionales: double;
  lNumUnidades : double;
  lCosteUnidad: double;
  lCajas,  lCostes, lLotes:boolean;
  li:integer;
begin

    if aGuardadoPorDll[TTablaA3.tipoDocumentoPorParam(Documento)] = 'T' then
    BEGIN
         aGuardadoPorDll[TTablaA3.tipoDocumentoPorParam(Documento)] := 'F';
    END
    ELSE
    BEGIN
        lCajas := true;
        lLotes := true;
        lCostes := true;
        for lI := 0 to DatosIniAplicacion.UsuariosExcluidosCajasList.Count - 1 do
        if (UPPERCASE(bd.NaxEnlace.Usuario)   = UPPERCASE(DatosIniAplicacion.UsuariosExcluidosCajasList[li])) then
        begin
            lCajas := False;

        end;

        for lI := 0 to DatosIniAplicacion.UsuariosExcluidosCostesList.Count - 1 do
        if (UPPERCASE(bd.NaxEnlace.Usuario)   = UPPERCASE(DatosIniAplicacion.UsuariosExcluidosCostesList[li])) then
        begin
            lCostes := False;

        end;
        for lI := 0 to DatosIniAplicacion.UsuariosExcluidosLotesList.Count - 1 do
        if (UPPERCASE(bd.NaxEnlace.Usuario)   = UPPERCASE(DatosIniAplicacion.UsuariosExcluidosLotesList[li])) then
        begin
            lLotes := False;

        end;
         // VENTAS: nueva regularizacion de cajas independiente de ventas.

        if ((Documento = 'AV') and (Estado < 2) and (IdDoc > 0) and (lCajas) )then
        begin
          try
            Bd.GenerarRegularizacionesAlternativosVenta(IdDoc, DatosIniAplicacion.ArticulosExcluidosCajasList);
          except
            on E: Exception do
              MessageDlg('Regularizacion de cajas no completada: ' +
                E.Message, mtError, [mbOK], 0);
          end;
        end;

         //ALBARANES
        if ((Documento = 'AV') and (Estado < 2) and not (NoModificarCostes) and (lCostes)) then
        begin

           NoModificarCostes := Bd.BuscarParam(iddoc, DatosIniAplicacion.ParamNoModificarCostes);
           if NoModificarCostes  then
             exit;

           lImporteCosteAdicionales := bd.SumaCostesAdiciones(IdDoc);
           if lImporteCosteAdicionales > 0 then
           begin

               lNumUnidades:= bd.SumaUnidadesLineas(IdDoc, DatosIniAplicacion.ModificarCostesManuales);
               if lNumUnidades > 0 then
               begin
                 lCosteUnidad := lImporteCosteAdicionales /  lNumUnidades;
                 bd.ActualizaCosteLineas(IdDoc,lCosteUnidad , DatosIniAplicacion.ModificarCostesManuales);
               end;
           end
           else  //Si no hay lineas de coste, pongo los costes que devuelve Nax
           begin

             bd.ActualizaCosteLineas(IdDoc,0 ,DatosIniAplicacion.ModificarCostesManuales);

           end;

        end;
        if lLotes then
        begin
            if  ((Documento = 'AC') and (estado < 2)) then
            begin
                CalculoLotes(IdDoc);

            end;
        end;
        // SERVIDO AUTOMATICO DE ARTICULOS ALTERNATIVOS
        // Solo al guardar o modificar albaranes de compra.
        if (Documento = 'AC') and
           ((Estado = 0) or (Estado = 1)) and
           (IdDoc > 0) and
           (not ProcesandoAlternativos) then
        begin
          if lCajas then
          begin
            ProcesandoAlternativos := True;
            try
              try
                Bd.ProcesarAlternativosAlbaran(IdDoc,DatosIniAplicacion.ArticulosExcluidosCajasList);
              except
                on E: Exception do
                  MessageDlg(
                    'Error al servir articulos alternativos:' +
                    sLineBreak + E.Message,
                    mtError, [mbOK], 0
                  );
              end;
            finally
              ProcesandoAlternativos := False;
            end;
          end;
        end;

       

    END;
end;

function ACTIVARMETODOSALSERVIR: Boolean; stdcall;
begin
  Result := True;
end;


procedure CalculoLotes(vIdAlbc:double);
var
  lLote : string;
  lineasModificar: string;
  function CodigoFechaActual: string;
  var
    Fecha: TDateTime;
    Ejercicio: Integer;
    Semana: Integer;

    DiaSemana: Integer;

  begin
    Fecha := Date;

    Ejercicio := YearOf(Fecha) mod 100;
    Semana := WeekOfTheYear(Fecha);
    DiaSemana := DayOfTheWeek(Fecha);

    Result := Format('%.2d%.2d%.2d', [Ejercicio, Semana, DiaSemana]);
  end;
begin
  bd.ObtenerLineasConLote(vIdAlbc);
  lLote := CodigoFechaActual + trim(bd.ObtenerCodPro(vIdAlbc));
   // String que utilizaremos para comprobar que líneas tendrán que ser modificadas
   lineasModificar := '-1';
  with bd.qLineasLote do
  begin
   while not eof do
   begin
      // Recorremos todas las líneas que tenemos que actualizar y guardamos su id
      lineasModificar := lineasModificar + ',' + inttostr(Trunc(fieldbyname('idlin').asfloat));
      next;
   end;
  end;
  with bd.query do
  begin
     Close;
     sql.Clear;

     // Actualizamos todas las líneas seleccionadas

     sql.Add('Update linealba set lote = :PLOTE');
     sql.Add(' where idlin in (' + lineasModificar + ')');

     Parameters.ParamByName('PLOTE').Value := cuadrasiesnumerico(lLote,25);

     ExecSQL;
  end;

end;

end.
