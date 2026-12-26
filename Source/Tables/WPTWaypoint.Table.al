table 88001 "WPT Waypoint"
{
    Caption = 'Waypoint', Comment = 'ESP="Paso"';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Route Code"; Code[20])
        {
            Caption = 'Wizard Code', Comment = 'ESP="Cód. asistente"';
            ToolTip = 'Specifies the wizard this step belongs to.', Comment = 'ESP="Especifica el asistente al que pertenece el paso."';
            TableRelation = "WPT Route";
            NotBlank = true;
        }
        field(2; "Step No."; Integer)
        {
            Caption = 'Step No.', Comment = 'ESP="Nº paso"';
            ToolTip = 'Specifies the order of the step within the wizard.', Comment = 'ESP="Especifica el orden del paso dentro del asistente."';
            MinValue = 1;
        }
        field(3; Caption; Text[100])
        {
            Caption = 'Caption', Comment = 'ESP="Título"';
            ToolTip = 'Specifies the title shown for this step.', Comment = 'ESP="Especifica el título que se muestra en este paso."';
        }
        field(4; "Instructional Text"; Text[2048])
        {
            Caption = 'Instructional Text', Comment = 'ESP="Texto de instrucciones"';
            ToolTip = 'Specifies the explanation shown to the user on this step.', Comment = 'ESP="Especifica la explicación que ve el usuario en este paso."';
        }
        field(10; "Page ID"; Integer)
        {
            Caption = 'Page ID', Comment = 'ESP="Id. página"';
            ToolTip = 'Specifies the page that the Open Page action launches on this step. Leave empty for an information-only step.', Comment = 'ESP="Especifica la página que abre la acción Abrir página en este paso. Déjelo vacío para un paso solo informativo."';
            TableRelation = AllObjWithCaption."Object ID" where("Object Type" = const(Page));
            BlankZero = true;

            trigger OnValidate()
            begin
                "Page Caption" := GetObjectCaption(ObjectType::Page, "Page ID");
            end;
        }
        field(11; "Page Caption"; Text[249])
        {
            Caption = 'Page Caption', Comment = 'ESP="Nombre página"';
            ToolTip = 'Specifies the caption of the page launched on this step.', Comment = 'ESP="Especifica el nombre de la página que se abre en este paso."';
            Editable = false;
        }
        field(20; "Table ID"; Integer)
        {
            Caption = 'Table ID', Comment = 'ESP="Id. tabla"';
            ToolTip = 'Specifies the table whose fields are checked and defaulted on this step.', Comment = 'ESP="Especifica la tabla cuyos campos se comprueban y rellenan por defecto en este paso."';
            TableRelation = AllObjWithCaption."Object ID" where("Object Type" = const(Table));
            BlankZero = true;

            trigger OnValidate()
            var
                WaypointField: Record "WPT Waypoint Field";
            begin
                if "Table ID" <> xRec."Table ID" then begin
                    WaypointField.SetRange("Route Code", "Route Code");
                    WaypointField.SetRange("Step No.", "Step No.");
                    if not WaypointField.IsEmpty() then
                        Error(TableChangeErr);
                end;
                "Table Caption" := GetObjectCaption(ObjectType::Table, "Table ID");
            end;
        }
        field(21; "Table Caption"; Text[249])
        {
            Caption = 'Table Caption', Comment = 'ESP="Nombre tabla"';
            ToolTip = 'Specifies the caption of the table checked on this step.', Comment = 'ESP="Especifica el nombre de la tabla que se comprueba en este paso."';
            Editable = false;
        }
        field(22; "Record View"; Text[250])
        {
            Caption = 'Record View', Comment = 'ESP="Vista de registro"';
            ToolTip = 'Specifies a filter view that selects the record to check, for example WHERE(Code=CONST(DEFAULT)). Leave empty for setup tables with a single record.', Comment = 'ESP="Especifica una vista de filtro que selecciona el registro a comprobar, por ejemplo WHERE(Code=CONST(DEFAULT)). Déjelo vacío para tablas de configuración con un único registro."';
        }
        field(30; "No. of Fields"; Integer)
        {
            Caption = 'No. of Fields', Comment = 'ESP="Nº de campos"';
            ToolTip = 'Specifies how many fields are checked or defaulted on this step.', Comment = 'ESP="Especifica cuántos campos se comprueban o rellenan en este paso."';
            FieldClass = FlowField;
            CalcFormula = count("WPT Waypoint Field" where("Route Code" = field("Route Code"), "Step No." = field("Step No.")));
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Route Code", "Step No.")
        {
            Clustered = true;
        }
    }

    var
        TableChangeErr: Label 'You cannot change the table while the step has fields configured. Delete the fields first.', Comment = 'ESP="No se puede cambiar la tabla mientras el paso tenga campos configurados. Elimine primero los campos."';

    trigger OnInsert()
    begin
        if "Step No." = 0 then
            "Step No." := GetNextStepNo();
    end;

    trigger OnDelete()
    var
        WaypointField: Record "WPT Waypoint Field";
    begin
        WaypointField.SetRange("Route Code", "Route Code");
        WaypointField.SetRange("Step No.", "Step No.");
        WaypointField.DeleteAll();
    end;

    procedure GetNextStepNo(): Integer
    var
        Waypoint: Record "WPT Waypoint";
    begin
        Waypoint.SetLoadFields("Step No.");
        Waypoint.SetRange("Route Code", GetRouteCodeForNewStep());
        if Waypoint.FindLast() then
            exit(Waypoint."Step No." + 1);
        exit(1);
    end;

    local procedure GetRouteCodeForNewStep(): Code[20]
    begin
        // On a new subpage line the route code comes from the SubPageLink filter, not yet from the field.
        if "Route Code" <> '' then
            exit("Route Code");
        exit(CopyStr(GetFilter("Route Code"), 1, 20));
    end;

    local procedure GetObjectCaption(ObjType: ObjectType; ObjId: Integer): Text[249]
    var
        AllObjWithCaption: Record AllObjWithCaption;
    begin
        AllObjWithCaption.SetLoadFields("Object Caption");
        if ObjId = 0 then
            exit('');
        if AllObjWithCaption.Get(ObjType, ObjId) then
            exit(AllObjWithCaption."Object Caption");
        exit('');
    end;
}
