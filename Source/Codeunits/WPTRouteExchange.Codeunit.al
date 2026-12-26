codeunit 88002 "WPT Route Exchange"
{
    var
        FileNameLbl: Label 'Waypoint_%1.json', Locked = true, Comment = '%1 = Route code';
        JsonFilterTxt: Label 'JSON files (*.json)|*.json', Locked = true;
        ExportDialogTxt: Label 'Export Waypoint wizard', Comment = 'ESP="Exportar asistente Waypoint"';
        ImportDialogTxt: Label 'Import Waypoint wizard', Comment = 'ESP="Importar asistente Waypoint"';
        InvalidFileErr: Label 'The file is not a valid Waypoint wizard.', Comment = 'ESP="El fichero no es un asistente Waypoint válido."';
        InvalidSchemaVersionErr: Label 'The schema version %1 is not supported. This version of Waypoint supports schema version %2.', Comment = 'ESP="No se admite la versión de esquema %1. Esta versión de Waypoint admite la versión de esquema %2.", %1 = Received version, %2 = Supported version';
        InvalidJsonPathErr: Label 'Invalid JSON at %1: %2', Comment = 'ESP="JSON no válido en %1: %2", %1 = JSON path, %2 = Validation message';
        ImportLimitErr: Label 'The import exceeds the limit for %1 (%2).', Comment = 'ESP="La importación supera el límite de %1 (%2).", %1 = Element type, %2 = Maximum';
        DuplicateValueErr: Label 'Invalid JSON at %1: %2 is duplicated.', Comment = 'ESP="JSON no válido en %1: %2 está duplicado.", %1 = JSON path, %2 = Duplicated value';
        InvalidObjectErr: Label 'Invalid JSON at %1: %2 %3 does not exist or is not supported.', Comment = 'ESP="JSON no válido en %1: %2 %3 no existe o no se admite.", %1 = JSON path, %2 = Object type, %3 = Object ID';
        InvalidViewErr: Label 'Invalid JSON at waypoints[%1].recordView: the view is not valid for table %2 (%3).', Comment = 'ESP="JSON no válido en waypoints[%1].recordView: la vista no es válida para la tabla %2 (%3).", %1 = Waypoint index, %2 = Table ID, %3 = Table error';
        JsonWaypointPathTxt: Label 'waypoints[%1]', Locked = true;
        JsonFieldPathTxt: Label '%1.fields[%2]', Locked = true;
        TextTooLongTxt: Label 'The value exceeds %1 characters.', Comment = 'ESP="El valor supera los %1 caracteres.", %1 = Maximum length';
        UnsupportedDefaultTypeTxt: Label 'Default values are not supported for field type %1.', Comment = 'ESP="No se admiten valores por defecto para el tipo de campo %1.", %1 = Field type';
        OverwriteQst: Label 'The wizard %1 already exists. Do you want to replace it?', Comment = 'ESP="El asistente %1 ya existe. ¿Desea reemplazarlo?", %1 = Route code';
        TemplateFileNameTxt: Label 'waypoint-template.json', Locked = true;
        TemplateDialogTxt: Label 'Download Waypoint template', Comment = 'ESP="Descargar plantilla Waypoint"';
        PromptFileNameTxt: Label 'waypoint-prompt.md', Locked = true;
        PromptFilterTxt: Label 'Markdown files (*.md)|*.md', Locked = true;
        PromptDialogTxt: Label 'Download AI instructions', Comment = 'ESP="Descargar instrucciones IA"';
        PromptTitleTxt: Label 'Generate a Waypoint wizard', Comment = 'ESP="Generar un asistente Waypoint"';
        PromptInstructionsTitleTxt: Label 'Instructions', Comment = 'ESP="Instrucciones"';
        PromptSourceOnlyTxt: Label '- Take pageId, tableId and fieldNo from the _objects section of the template: extensionPages and extensionTables come from the extension chosen in Business Central, and standardSetupPages and standardSetupTables cover the usual standard setup pages. All tables include their fields, also the ones added by table extensions. Do not look up object IDs in the code or in the .app packages. Never invent IDs: if a page or field is not in _objects, leave it out.', Comment = 'ESP="- Toma pageId, tableId y fieldNo de la sección _objects de la plantilla: extensionPages y extensionTables vienen de la extensión elegida en Business Central, y standardSetupPages y standardSetupTables cubren las páginas de configuración estándar habituales. Todas las tablas incluyen sus campos, también los que añaden las extensiones de tabla. No busques IDs de objeto en el código ni en los paquetes .app. No inventes IDs: si una página o un campo no está en _objects, déjalo fuera."';
        PromptToolsTxt: Label '- To read the source code, use the search and file tools of your editor instead of shell commands such as rg, grep or findstr, which may not be available on this computer.', Comment = 'ESP="- Para leer el código fuente, usa las herramientas de búsqueda y de ficheros de tu editor en lugar de comandos de terminal como rg, grep o findstr, que pueden no estar disponibles en este equipo."';
        PromptIntroTxt: Label 'You are working in a Business Central AL extension. Fill in the file waypoint-template.json so that it describes a Waypoint assisted setup wizard for every setup page of this extension.', Comment = 'ESP="Estás trabajando en una extensión AL de Business Central. Rellena el fichero waypoint-template.json para que describa un asistente de configuración Waypoint para todas las páginas de configuración de esta extensión."';
        PromptFindPagesTxt: Label '- Choose the setup pages among extensionPages: setup tables (usually a single-record table with a Primary Key field), and cards or lists that must be filled in before the extension can be used. Leave out master data and documents. Add the standardSetupPages that the extension needs, with the fields it requires there. Use the source code only to understand what each field is for and which ones the extension needs.', Comment = 'ESP="- Elige las páginas de configuración entre extensionPages: tablas de configuración (normalmente una tabla de un único registro con un campo Primary Key), y fichas o listas que hay que rellenar antes de poder usar la extensión. Deja fuera los datos maestros y los documentos. Añade las standardSetupPages que necesite la extensión, con los campos que requiere en ellas. Usa el código fuente solo para entender para qué sirve cada campo y cuáles necesita la extensión."';
        PromptOrderTxt: Label '- Create one waypoint per page. Order them so that each step only depends on earlier steps, for example number series and dimensions before the setups that use them. Number stepNo from 1.', Comment = 'ESP="- Crea un paso (waypoint) por página. Ordénalos para que cada paso solo dependa de los anteriores, por ejemplo series numéricas y dimensiones antes que las configuraciones que las usan. Numera stepNo desde 1."';
        PromptIdsTxt: Label '- For each waypoint: pageId is the ID of the page and tableId its sourceTableId. Leave recordView empty for single-record setup tables, or use a table view such as WHERE(Code=CONST(DEFAULT)) to select one record of a table with a key.', Comment = 'ESP="- En cada paso: pageId es el ID de la página y tableId su sourceTableId. Deja recordView vacío en tablas de configuración de un único registro, o usa una vista como WHERE(Code=CONST(DEFAULT)) para seleccionar un registro de una tabla con clave."';
        PromptFieldsTxt: Label '- Add one entry in fields for each field the user must review. fieldNo is the field number in the table. check is 1 (Not Blank) for every field the extension needs to work, 2 (Equals) when the field must have the value in defaultValue, 3 (Not Equals) when it must not have it, 4 (Record Exists) to only require the record, and 0 (None) only for optional fields that the user should just see. Do not use Not Blank on Boolean fields unless they must be enabled. Number lineNo by 10000.', Comment = 'ESP="- Añade una entrada en fields por cada campo que el usuario deba revisar. fieldNo es el número de campo en la tabla. check es 1 (No vacío) para cada campo que la extensión necesita para funcionar, 2 (Igual a) cuando el campo debe tener el valor de defaultValue, 3 (Distinto de) cuando no debe tenerlo, 4 (Existe registro) para exigir solo el registro, y 0 (Ninguna) solo para campos opcionales que el usuario solo deba ver. No uses No vacío en campos Boolean salvo que deban estar activados. Numera lineNo de 10000 en 10000."';
        PromptTextsTxt: Label '- Write caption, instructionalText and suggestion in the language of the users, short and practical. suggestion is the help text shown next to the field: what it is for and what to enter.', Comment = 'ESP="- Escribe caption, instructionalText y suggestion en el idioma de los usuarios, de forma breve y práctica. suggestion es el texto de ayuda que se muestra junto al campo: para qué sirve y qué introducir."';
        PromptDefaultsTxt: Label '- defaultValue is written as text in the format of the field. With check 2 or 3 it is the value to compare with. Otherwise set it only when there is a sensible default (the InitValue of the field, an obvious code or a value from demo data), and set applyDefault to true on those lines so that it is written when the field is blank. Never set applyDefault with check 3.', Comment = 'ESP="- defaultValue se escribe como texto en el formato del campo. Con check 2 o 3 es el valor con el que se compara. En los demás casos rellénalo solo cuando haya un valor por defecto razonable (el InitValue del campo, un código evidente o un valor de datos de demostración), y pon applyDefault a true en esas líneas para que se escriba cuando el campo esté vacío. No pongas nunca applyDefault con check 3."';
        PromptOutputTxt: Label '- Respect the lengths in the _help section and keep schemaVersion as 1 and enabled as false. Remove the _help and _objects sections, write the result into waypoint-template.json, and finish with a short summary of the steps you created.', Comment = 'ESP="- Respeta las longitudes de la sección _help y mantén schemaVersion a 1 y enabled a false. Elimina las secciones _help y _objects, escribe el resultado en waypoint-template.json y termina con un resumen breve de los pasos creados."';

    /// <summary>
    /// Downloads the route with its waypoints and fields as a JSON file.
    /// </summary>
    procedure ExportRoute(Route: Record "WPT Route")
    begin
        DownloadJson(RouteToJson(Route), ExportDialogTxt, StrSubstNo(FileNameLbl, Route.Code));
    end;

    /// <summary>
    /// Downloads an empty route in the import format, with a _help section that explains each field and an _objects section
    /// with the pages, tables and fields of the chosen extension and the usual standard setup pages. AppId can be blank.
    /// </summary>
    procedure ExportTemplate(AppId: Guid)
    begin
        DownloadJson(BuildTemplate(AppId), TemplateDialogTxt, TemplateFileNameTxt);
    end;

    /// <summary>
    /// Downloads the Markdown instructions that ask an AI coding assistant to fill in the template.
    /// </summary>
    procedure ExportPrompt()
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        InStr: InStream;
        FileName: Text;
    begin
        TempBlob.CreateOutStream(OutStr, TextEncoding::UTF8);
        OutStr.WriteText(GetTemplatePrompt());
        TempBlob.CreateInStream(InStr, TextEncoding::UTF8);
        FileName := PromptFileNameTxt;
        DownloadFromStream(InStr, PromptDialogTxt, '', PromptFilterTxt, FileName);
    end;

    /// <summary>
    /// Returns the Markdown prompt that asks an AI coding assistant to fill in the template for any AL extension.
    /// </summary>
    procedure GetTemplatePrompt(): Text
    var
        TypeHelper: Codeunit "Type Helper";
        NewLine: Text;
    begin
        NewLine := TypeHelper.CRLFSeparator();
        exit(
            '# ' + PromptTitleTxt + NewLine + NewLine +
            PromptIntroTxt + NewLine + NewLine +
            '## ' + PromptInstructionsTitleTxt + NewLine + NewLine +
            PromptSourceOnlyTxt + NewLine +
            PromptToolsTxt + NewLine +
            PromptFindPagesTxt + NewLine +
            PromptOrderTxt + NewLine +
            PromptIdsTxt + NewLine +
            PromptFieldsTxt + NewLine +
            PromptTextsTxt + NewLine +
            PromptDefaultsTxt + NewLine +
            PromptOutputTxt);
    end;

    local procedure BuildTemplate(AppId: Guid) TemplateJson: JsonObject
    var
        ObjectCatalog: Codeunit "WPT Object Catalog";
        HelpJson: JsonObject;
        WaypointJson: JsonObject;
        FieldJson: JsonObject;
        WaypointsJson: JsonArray;
        FieldsJson: JsonArray;
    begin
        HelpJson.Add('check', '0 = None, 1 = Not Blank, 2 = Equals, 3 = Not Equals, 4 = Record Exists');
        HelpJson.Add('recordView', 'Empty for single-record setup tables, or a table view such as WHERE(Code=CONST(DEFAULT))');
        HelpJson.Add('defaultValue', 'Text in the format of the field. Written only when the field is blank and applyDefault is true. With check 2 (Equals) or 3 (Not Equals) it is also the value compared with');
        HelpJson.Add('lengths', 'code 20 (upper case), description 100, caption 100, instructionalText 2048, recordView, suggestion and defaultValue 250');
        HelpJson.Add('_objects', 'IDs from Business Central: extensionPages and extensionTables of the chosen extension, standardSetupPages and standardSetupTables. Tables include their fields. Use them for pageId, tableId and fieldNo');
        TemplateJson.Add('_help', HelpJson);
        TemplateJson.Add('_objects', ObjectCatalog.Build(AppId));

        TemplateJson.Add('schemaVersion', 1);
        TemplateJson.Add('code', '');
        TemplateJson.Add('description', '');
        TemplateJson.Add('instructionalText', '');
        TemplateJson.Add('enabled', false);

        FieldJson.Add('lineNo', 10000);
        FieldJson.Add('fieldNo', 0);
        FieldJson.Add('check', 1);
        FieldJson.Add('suggestion', '');
        FieldJson.Add('defaultValue', '');
        FieldJson.Add('applyDefault', false);
        FieldsJson.Add(FieldJson);

        WaypointJson.Add('stepNo', 1);
        WaypointJson.Add('caption', '');
        WaypointJson.Add('instructionalText', '');
        WaypointJson.Add('pageId', 0);
        WaypointJson.Add('tableId', 0);
        WaypointJson.Add('recordView', '');
        WaypointJson.Add('fields', FieldsJson);
        WaypointsJson.Add(WaypointJson);
        TemplateJson.Add('waypoints', WaypointsJson);
    end;

    local procedure DownloadJson(Json: JsonObject; DialogTitle: Text; FileName: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        InStr: InStream;
    begin
        TempBlob.CreateOutStream(OutStr, TextEncoding::UTF8);
        Json.WriteTo(OutStr);
        TempBlob.CreateInStream(InStr, TextEncoding::UTF8);
        DownloadFromStream(InStr, DialogTitle, '', JsonFilterTxt, FileName);
    end;

    /// <summary>
    /// Asks for a JSON file and creates the route it contains. Returns the route code, or blank if the user cancels.
    /// </summary>
    procedure ImportRoute(): Code[20]
    var
        RouteJson: JsonObject;
        InStr: InStream;
        FileName: Text;
    begin
        if not UploadIntoStream(ImportDialogTxt, '', JsonFilterTxt, FileName, InStr) then
            exit('');
        if not RouteJson.ReadFrom(InStr) then
            Error(InvalidFileErr);
        exit(JsonToRoute(RouteJson));
    end;

    procedure RouteToJson(Route: Record "WPT Route") RouteJson: JsonObject
    var
        Waypoint: Record "WPT Waypoint";
        WaypointsJson: JsonArray;
    begin
        RouteJson.Add('schemaVersion', 1);
        RouteJson.Add('code', Route.Code);
        RouteJson.Add('description', Route.Description);
        RouteJson.Add('instructionalText', Route."Instructional Text");
        RouteJson.Add('enabled', Route.Enabled);

        Waypoint.SetRange("Route Code", Route.Code);
        Waypoint.SetLoadFields("Step No.", Caption, "Instructional Text", "Page ID", "Table ID", "Record View");
        if Waypoint.FindSet() then
            repeat
                WaypointsJson.Add(WaypointToJson(Waypoint));
            until Waypoint.Next() = 0;
        RouteJson.Add('waypoints', WaypointsJson);
    end;

    procedure JsonToRoute(RouteJson: JsonObject): Code[20]
    var
        Route: Record "WPT Route";
        WaypointToken: JsonToken;
        RouteCode: Code[20];
    begin
        ValidateRouteJson(RouteJson);
        RouteCode := CopyStr(GetRequiredText(RouteJson, 'code', MaxStrLen(RouteCode), 'code'), 1, MaxStrLen(RouteCode));

        if Route.Get(RouteCode) then begin
            if not Confirm(OverwriteQst, false, RouteCode) then
                exit('');
            Route.Delete(true);
        end;

        Route.Init();
        Route.Code := RouteCode;
        Route.Description := CopyStr(GetRequiredText(RouteJson, 'description', MaxStrLen(Route.Description), 'description'), 1, MaxStrLen(Route.Description));
        Route."Instructional Text" := CopyStr(GetRequiredText(RouteJson, 'instructionalText', MaxStrLen(Route."Instructional Text"), 'instructionalText'), 1, MaxStrLen(Route."Instructional Text"));
        // Imported definitions are untrusted and always require an explicit review by an administrator.
        Route.Enabled := false;
        Route.Insert(true);

        foreach WaypointToken in GetRequiredArray(RouteJson, 'waypoints') do
            JsonToWaypoint(RouteCode, WaypointToken.AsObject());
        exit(RouteCode);
    end;

    local procedure WaypointToJson(Waypoint: Record "WPT Waypoint") WaypointJson: JsonObject
    var
        WaypointField: Record "WPT Waypoint Field";
        FieldsJson: JsonArray;
    begin
        WaypointJson.Add('stepNo', Waypoint."Step No.");
        WaypointJson.Add('caption', Waypoint.Caption);
        WaypointJson.Add('instructionalText', Waypoint."Instructional Text");
        WaypointJson.Add('pageId', Waypoint."Page ID");
        WaypointJson.Add('tableId', Waypoint."Table ID");
        WaypointJson.Add('recordView', Waypoint."Record View");

        WaypointField.SetLoadFields("Line No.", "Field No.", Check, Suggestion, "Default Value", "Apply Default");
        WaypointField.SetRange("Route Code", Waypoint."Route Code");
        WaypointField.SetRange("Step No.", Waypoint."Step No.");
        if WaypointField.FindSet() then
            repeat
                FieldsJson.Add(FieldToJson(WaypointField));
            until WaypointField.Next() = 0;
        WaypointJson.Add('fields', FieldsJson);
    end;

    local procedure FieldToJson(WaypointField: Record "WPT Waypoint Field") FieldJson: JsonObject
    begin
        FieldJson.Add('lineNo', WaypointField."Line No.");
        FieldJson.Add('fieldNo', WaypointField."Field No.");
        FieldJson.Add('check', WaypointField.Check.AsInteger());
        FieldJson.Add('suggestion', WaypointField.Suggestion);
        FieldJson.Add('defaultValue', WaypointField."Default Value");
        FieldJson.Add('applyDefault', WaypointField."Apply Default");
    end;

    local procedure JsonToWaypoint(RouteCode: Code[20]; WaypointJson: JsonObject)
    var
        Waypoint: Record "WPT Waypoint";
        FieldToken: JsonToken;
    begin
        Waypoint.Init();
        Waypoint."Route Code" := RouteCode;
        Waypoint."Step No." := GetRequiredInteger(WaypointJson, 'stepNo', 'stepNo');
        Waypoint.Caption := CopyStr(GetRequiredText(WaypointJson, 'caption', MaxStrLen(Waypoint.Caption), 'caption'), 1, MaxStrLen(Waypoint.Caption));
        Waypoint."Instructional Text" := CopyStr(GetRequiredText(WaypointJson, 'instructionalText', MaxStrLen(Waypoint."Instructional Text"), 'instructionalText'), 1, MaxStrLen(Waypoint."Instructional Text"));
        // Validate so that a page or table missing in this environment is reported, and captions are filled.
        Waypoint.Validate("Page ID", GetRequiredInteger(WaypointJson, 'pageId', 'pageId'));
        Waypoint.Validate("Table ID", GetRequiredInteger(WaypointJson, 'tableId', 'tableId'));
        Waypoint."Record View" := CopyStr(GetRequiredText(WaypointJson, 'recordView', MaxStrLen(Waypoint."Record View"), 'recordView'), 1, MaxStrLen(Waypoint."Record View"));
        Waypoint.Insert(true);

        foreach FieldToken in GetRequiredArray(WaypointJson, 'fields') do
            JsonToField(Waypoint, FieldToken.AsObject());
    end;

    local procedure JsonToField(Waypoint: Record "WPT Waypoint"; FieldJson: JsonObject)
    var
        WaypointField: Record "WPT Waypoint Field";
    begin
        WaypointField.Init();
        WaypointField."Route Code" := Waypoint."Route Code";
        WaypointField."Step No." := Waypoint."Step No.";
        WaypointField."Line No." := GetRequiredInteger(FieldJson, 'lineNo', 'lineNo');
        WaypointField."Table ID" := Waypoint."Table ID";
        WaypointField.Validate("Field No.", GetRequiredInteger(FieldJson, 'fieldNo', 'fieldNo'));
        WaypointField.Check := Enum::"WPT Field Check".FromInteger(GetRequiredInteger(FieldJson, 'check', 'check'));
        WaypointField.Suggestion := CopyStr(GetRequiredText(FieldJson, 'suggestion', MaxStrLen(WaypointField.Suggestion), 'suggestion'), 1, MaxStrLen(WaypointField.Suggestion));
        WaypointField."Default Value" := CopyStr(GetRequiredText(FieldJson, 'defaultValue', MaxStrLen(WaypointField."Default Value"), 'defaultValue'), 1, MaxStrLen(WaypointField."Default Value"));
        // Files exported before the default value replaced the expected value keep the compared value in expectedValue.
        if WaypointField."Default Value" = '' then
            WaypointField."Default Value" := CopyStr(GetOptionalText(FieldJson, 'expectedValue', MaxStrLen(WaypointField."Default Value"), 'expectedValue'), 1, MaxStrLen(WaypointField."Default Value"));
        WaypointField."Apply Default" := GetRequiredBoolean(FieldJson, 'applyDefault', 'applyDefault');
        WaypointField.Insert(true);
    end;

    local procedure ValidateRouteJson(RouteJson: JsonObject)
    var
        WaypointToken: JsonToken;
        Waypoints: JsonArray;
        StepNumbers: List of [Integer];
        SchemaVersion: Integer;
        WaypointIndex: Integer;
        TotalFields: Integer;
    begin
        SchemaVersion := GetRequiredInteger(RouteJson, 'schemaVersion', 'schemaVersion');
        if SchemaVersion <> 1 then
            Error(InvalidSchemaVersionErr, SchemaVersion, 1);

        if GetRequiredText(RouteJson, 'code', 20, 'code') = '' then
            Error(InvalidJsonPathErr, 'code', 'The value cannot be blank.');
        GetRequiredText(RouteJson, 'description', 100, 'description');
        GetRequiredText(RouteJson, 'instructionalText', 2048, 'instructionalText');
        GetRequiredBoolean(RouteJson, 'enabled', 'enabled');

        Waypoints := GetRequiredArray(RouteJson, 'waypoints');
        if Waypoints.Count() = 0 then
            Error(InvalidJsonPathErr, 'waypoints', 'At least one waypoint is required.');
        if Waypoints.Count() > 100 then
            Error(ImportLimitErr, 'waypoints', 100);

        WaypointIndex := 0;
        foreach WaypointToken in Waypoints do begin
            if not WaypointToken.IsObject() then
                Error(InvalidJsonPathErr, StrSubstNo(JsonWaypointPathTxt, WaypointIndex), 'Expected an object.');
            ValidateWaypointJson(WaypointToken.AsObject(), WaypointIndex, StepNumbers, TotalFields);
            WaypointIndex += 1;
        end;
        if TotalFields > 10000 then
            Error(ImportLimitErr, 'waypoint fields', 10000);
    end;

    local procedure ValidateWaypointJson(WaypointJson: JsonObject; WaypointIndex: Integer; var StepNumbers: List of [Integer]; var TotalFields: Integer)
    var
        PageMetadata: Record "Page Metadata";
        TableMetadata: Record "Table Metadata";
        RecRef: RecordRef;
        FieldToken: JsonToken;
        Fields: JsonArray;
        FieldNumbers: List of [Integer];
        StepNo: Integer;
        PageId: Integer;
        TableId: Integer;
        FieldIndex: Integer;
        RecordView: Text;
        Path: Text;
    begin
        Path := StrSubstNo(JsonWaypointPathTxt, WaypointIndex);
        StepNo := GetRequiredInteger(WaypointJson, 'stepNo', Path + '.stepNo');
        if StepNo <= 0 then
            Error(InvalidJsonPathErr, Path + '.stepNo', 'The value must be greater than zero.');
        if StepNumbers.Contains(StepNo) then
            Error(DuplicateValueErr, Path + '.stepNo', StepNo);
        StepNumbers.Add(StepNo);

        GetRequiredText(WaypointJson, 'caption', 100, Path + '.caption');
        GetRequiredText(WaypointJson, 'instructionalText', 2048, Path + '.instructionalText');
        PageId := GetRequiredInteger(WaypointJson, 'pageId', Path + '.pageId');
        if PageId < 0 then
            Error(InvalidJsonPathErr, Path + '.pageId', 'The value cannot be negative.');
        if (PageId > 0) and not PageMetadata.Get(PageId) then
            Error(InvalidObjectErr, Path + '.pageId', 'Page', PageId);

        TableId := GetRequiredInteger(WaypointJson, 'tableId', Path + '.tableId');
        if TableId < 0 then
            Error(InvalidJsonPathErr, Path + '.tableId', 'The value cannot be negative.');
        if (TableId > 0) and not TableMetadata.Get(TableId) then
            Error(InvalidObjectErr, Path + '.tableId', 'Table', TableId);

        RecordView := GetRequiredText(WaypointJson, 'recordView', 250, Path + '.recordView');
        if (RecordView <> '') and (TableId = 0) then
            Error(InvalidJsonPathErr, Path + '.recordView', 'A tableId is required when recordView is set.');
        if RecordView <> '' then begin
            RecRef.Open(TableId);
            if not TrySetView(RecRef, RecordView) then
                Error(InvalidViewErr, WaypointIndex, TableId, GetLastErrorText());
            if not RecordViewUsesKnownFields(TableId, RecordView) then
                Error(InvalidViewErr, WaypointIndex, TableId, 'The view references an unknown field.');
        end;

        Fields := GetRequiredArray(WaypointJson, 'fields');
        if Fields.Count() > 1000 then
            Error(ImportLimitErr, Path + '.fields', 1000);
        TotalFields += Fields.Count();
        FieldIndex := 0;
        foreach FieldToken in Fields do begin
            if not FieldToken.IsObject() then
                Error(InvalidJsonPathErr, StrSubstNo(JsonFieldPathTxt, Path, FieldIndex), 'Expected an object.');
            ValidateFieldJson(FieldToken.AsObject(), Path, FieldIndex, TableId, FieldNumbers);
            FieldIndex += 1;
        end;
    end;

    local procedure ValidateFieldJson(FieldJson: JsonObject; WaypointPath: Text; FieldIndex: Integer; TableId: Integer; var FieldNumbers: List of [Integer])
    var
        "Field": Record "Field";
        RecRef: RecordRef;
        FldRef: FieldRef;
        LineNo: Integer;
        FieldNo: Integer;
        CheckValue: Integer;
        DefaultValue: Text;
        ApplyDefault: Boolean;
        Path: Text;
    begin
        Path := StrSubstNo(JsonFieldPathTxt, WaypointPath, FieldIndex);
        LineNo := GetRequiredInteger(FieldJson, 'lineNo', Path + '.lineNo');
        if LineNo <= 0 then
            Error(InvalidJsonPathErr, Path + '.lineNo', 'The value must be greater than zero.');
        if FieldNumbers.Contains(LineNo) then
            Error(DuplicateValueErr, Path + '.lineNo', LineNo);
        FieldNumbers.Add(LineNo);

        FieldNo := GetRequiredInteger(FieldJson, 'fieldNo', Path + '.fieldNo');
        if FieldNo < 0 then
            Error(InvalidJsonPathErr, Path + '.fieldNo', 'The value cannot be negative.');
        if FieldNo >= 2000000000 then
            Error(InvalidJsonPathErr, Path + '.fieldNo', 'System fields are not supported.');
        if (FieldNo > 0) and (TableId = 0) then
            Error(InvalidJsonPathErr, Path + '.fieldNo', 'A tableId is required when fieldNo is set.');
        if FieldNo > 0 then
            if not Field.Get(TableId, FieldNo) or (Field.Class <> Field.Class::Normal) or (Field.ObsoleteState <> Field.ObsoleteState::No) then
                Error(InvalidObjectErr, Path + '.fieldNo', 'Field', FieldNo);

        CheckValue := GetRequiredInteger(FieldJson, 'check', Path + '.check');
        if (CheckValue < 0) or (CheckValue > 4) then
            Error(InvalidJsonPathErr, Path + '.check', 'The value must be between 0 and 4.');

        GetRequiredText(FieldJson, 'suggestion', 250, Path + '.suggestion');
        DefaultValue := GetRequiredText(FieldJson, 'defaultValue', 250, Path + '.defaultValue');
        if DefaultValue = '' then
            DefaultValue := GetOptionalText(FieldJson, 'expectedValue', 250, Path + '.expectedValue');
        ApplyDefault := GetRequiredBoolean(FieldJson, 'applyDefault', Path + '.applyDefault');

        if ApplyDefault and (FieldNo = 0) then
            Error(InvalidJsonPathErr, Path + '.applyDefault', 'A fieldNo is required when applyDefault is true.');
        if ApplyDefault and (DefaultValue = '') then
            Error(InvalidJsonPathErr, Path + '.applyDefault', 'A defaultValue is required when applyDefault is true.');
        if ApplyDefault and (CheckValue = Enum::"WPT Field Check"::"Not Equals".AsInteger()) then
            Error(InvalidJsonPathErr, Path + '.applyDefault', 'Default values cannot be applied to a Not Equals check.');
        if ApplyDefault then begin
            RecRef.Open(TableId);
            FldRef := RecRef.Field(FieldNo);
            if not IsSupportedDefaultFieldType(FldRef.Type()) then
                Error(InvalidJsonPathErr, Path + '.applyDefault', StrSubstNo(UnsupportedDefaultTypeTxt, FldRef.Type()));
        end;
    end;

    local procedure IsSupportedDefaultFieldType(FieldType: FieldType): Boolean
    begin
        case FieldType of
            FieldType::Code,
            FieldType::Text,
            FieldType::Option,
            FieldType::Boolean,
            FieldType::Integer,
            FieldType::BigInteger,
            FieldType::Decimal,
            FieldType::Date,
            FieldType::Time,
            FieldType::DateTime,
            FieldType::DateFormula,
            FieldType::Duration,
            FieldType::Guid:
                exit(true);
        end;
        exit(false);
    end;

    [TryFunction]
    local procedure TrySetView(var RecRef: RecordRef; RecordView: Text)
    begin
        RecRef.SetView(RecordView);
    end;

    local procedure RecordViewUsesKnownFields(TableId: Integer; RecordView: Text): Boolean
    var
        StartIndex: Integer;
        Index: Integer;
        SegmentStart: Integer;
        NestedDepth: Integer;
        CurrentChar: Text[1];
        FieldName: Text;
    begin
        StartIndex := StrPos(UpperCase(RecordView), 'SORTING(');
        if (StartIndex > 0) and not ViewSectionUsesKnownFields(TableId, RecordView, StartIndex + StrLen('SORTING('), true) then
            exit(false);

        StartIndex := StrPos(UpperCase(RecordView), 'WHERE(');
        if StartIndex = 0 then
            exit(true);

        SegmentStart := StartIndex + StrLen('WHERE(');
        NestedDepth := 0;
        for Index := SegmentStart to StrLen(RecordView) do begin
            CurrentChar := CopyStr(RecordView, Index, 1);
            case CurrentChar of
                '=':
                    if NestedDepth = 0 then begin
                        FieldName := DelChr(CopyStr(RecordView, SegmentStart, Index - SegmentStart), '<>', ' ');
                        if not TableHasField(TableId, FieldName) then
                            exit(false);
                    end;
                '(':
                    NestedDepth += 1;
                ')':
                    if NestedDepth = 0 then
                        exit(true)
                    else
                        NestedDepth -= 1;
                ',':
                    if NestedDepth = 0 then
                        SegmentStart := Index + 1;
            end;
        end;
        exit(true);
    end;

    local procedure ViewSectionUsesKnownFields(TableId: Integer; RecordView: Text; StartIndex: Integer; IsSorting: Boolean): Boolean
    var
        Index: Integer;
        SegmentStart: Integer;
        CurrentChar: Text[1];
        FieldName: Text;
    begin
        SegmentStart := StartIndex;
        for Index := StartIndex to StrLen(RecordView) do begin
            CurrentChar := CopyStr(RecordView, Index, 1);
            if CurrentChar in [',', ')'] then begin
                FieldName := DelChr(CopyStr(RecordView, SegmentStart, Index - SegmentStart), '<>', ' ');
                if (FieldName <> '') and not TableHasField(TableId, FieldName) then
                    exit(false);
                if CurrentChar = ')' then
                    exit(true);
                SegmentStart := Index + 1;
            end;
        end;
        exit(IsSorting);
    end;

    local procedure TableHasField(TableId: Integer; FieldName: Text): Boolean
    var
        "Field": Record "Field";
    begin
        "Field".SetLoadFields(FieldName, "Field Caption");
        "Field".SetRange(TableNo, TableId);
        "Field".SetRange(Class, "Field".Class::Normal);
        "Field".SetRange(ObsoleteState, "Field".ObsoleteState::No);
        if "Field".FindSet() then
            repeat
                if (UpperCase(Field.FieldName) = UpperCase(FieldName)) or
                   (UpperCase(Field."Field Caption") = UpperCase(FieldName))
                then
                    exit(true);
            until Field.Next() = 0;
        exit(false);
    end;

    local procedure GetRequiredText(JObject: JsonObject; KeyName: Text; MaxLength: Integer; Path: Text): Text
    var
        JToken: JsonToken;
        Value: JsonValue;
        JsonText: Text;
    begin
        if not JObject.Get(KeyName, JToken) then
            Error(InvalidJsonPathErr, Path, 'The property is required.');
        if not JToken.IsValue() then
            Error(InvalidJsonPathErr, Path, 'Expected a text value.');
        Value := JToken.AsValue();
        Value.WriteTo(JsonText);
        if Value.IsNull() or not JsonText.StartsWith('"') then
            Error(InvalidJsonPathErr, Path, 'Expected a text value.');
        if StrLen(Value.AsText()) > MaxLength then
            Error(InvalidJsonPathErr, Path, StrSubstNo(TextTooLongTxt, MaxLength));
        exit(Value.AsText());
    end;

    local procedure GetOptionalText(JObject: JsonObject; KeyName: Text; MaxLength: Integer; Path: Text): Text
    var
        JToken: JsonToken;
    begin
        if not JObject.Get(KeyName, JToken) then
            exit('');
        exit(GetRequiredText(JObject, KeyName, MaxLength, Path));
    end;

    local procedure GetRequiredInteger(JObject: JsonObject; KeyName: Text; Path: Text): Integer
    var
        JToken: JsonToken;
        Value: JsonValue;
        JsonText: Text;
        Result: Integer;
    begin
        if not JObject.Get(KeyName, JToken) then
            Error(InvalidJsonPathErr, Path, 'The property is required.');
        if not JToken.IsValue() then
            Error(InvalidJsonPathErr, Path, 'Expected an integer value.');
        Value := JToken.AsValue();
        Value.WriteTo(JsonText);
        if Value.IsNull() or not Evaluate(Result, JsonText, 9) or JsonText.Contains('.') or JsonText.Contains('e') or JsonText.Contains('E') then
            Error(InvalidJsonPathErr, Path, 'Expected an integer value.');
        exit(Result);
    end;

    local procedure GetRequiredBoolean(JObject: JsonObject; KeyName: Text; Path: Text): Boolean
    var
        JToken: JsonToken;
        Value: JsonValue;
        JsonText: Text;
    begin
        if not JObject.Get(KeyName, JToken) then
            Error(InvalidJsonPathErr, Path, 'The property is required.');
        if not JToken.IsValue() then
            Error(InvalidJsonPathErr, Path, 'Expected a Boolean value.');
        Value := JToken.AsValue();
        Value.WriteTo(JsonText);
        if Value.IsNull() or ((LowerCase(JsonText) <> 'true') and (LowerCase(JsonText) <> 'false')) then
            Error(InvalidJsonPathErr, Path, 'Expected a Boolean value.');
        exit(Value.AsBoolean());
    end;

    local procedure GetRequiredArray(JObject: JsonObject; KeyName: Text) Result: JsonArray
    var
        JToken: JsonToken;
    begin
        if not JObject.Get(KeyName, JToken) then
            Error(InvalidJsonPathErr, KeyName, 'The property is required.');
        if not JToken.IsArray() then
            Error(InvalidJsonPathErr, KeyName, 'Expected an array.');
        Result := JToken.AsArray();
    end;
}
