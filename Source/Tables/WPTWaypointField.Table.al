table 88002 "WPT Waypoint Field"
{
    Caption = 'Waypoint Field', Comment = 'ESP="Campo de paso"';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Route Code"; Code[20])
        {
            Caption = 'Wizard Code', Comment = 'ESP="Cód. asistente"';
            ToolTip = 'Specifies the wizard this line belongs to.', Comment = 'ESP="Especifica el asistente al que pertenece la línea."';
            TableRelation = "WPT Route";
        }
        field(2; "Step No."; Integer)
        {
            Caption = 'Step No.', Comment = 'ESP="Nº paso"';
            ToolTip = 'Specifies the step this line belongs to.', Comment = 'ESP="Especifica el paso al que pertenece la línea."';
            TableRelation = "WPT Waypoint"."Step No." where("Route Code" = field("Route Code"));
            // The fields part opens a line for a step that has not been saved yet.
            ValidateTableRelation = false;
        }
        field(3; "Line No."; Integer)
        {
            Caption = 'Line No.', Comment = 'ESP="Nº línea"';
            ToolTip = 'Specifies the line number.', Comment = 'ESP="Especifica el número de línea."';
        }
        field(10; "Table ID"; Integer)
        {
            Caption = 'Table ID', Comment = 'ESP="Id. tabla"';
            ToolTip = 'Specifies the table of the field. It is copied from the step.', Comment = 'ESP="Especifica la tabla del campo. Se copia del paso."';
            Editable = false;
        }
        field(11; "Field No."; Integer)
        {
            Caption = 'Field No.', Comment = 'ESP="Nº campo"';
            ToolTip = 'Specifies the field to check or default.', Comment = 'ESP="Especifica el campo que se comprueba o rellena por defecto."';
            TableRelation = Field."No." where(TableNo = field("Table ID"), Class = const(Normal), ObsoleteState = const(No));
            // Checked in OnValidate, after the table has been read from the step.
            ValidateTableRelation = false;

            trigger OnLookup()
            var
                "Field": Record "Field";
                FieldSelection: Codeunit "Field Selection";
            begin
                // The standard lookup on Field only shows numbers; Field Selection shows names and captions.
                SetTableFromStep();
                Field.SetRange(TableNo, "Table ID");
                Field.SetRange(Class, Field.Class::Normal);
                Field.SetRange(ObsoleteState, Field.ObsoleteState::No);
                if FieldSelection.Open(Field) then
                    Validate("Field No.", Field."No.");
            end;

            trigger OnValidate()
            var
                "Field": Record "Field";
            begin
                "Field Caption" := '';
                if "Field No." = 0 then
                    exit;
                SetTableFromStep();
                TestField("Table ID");
                "Field".SetLoadFields("Field Caption");
                "Field".SetRange(TableNo, "Table ID");
                "Field".SetRange("No.", "Field No.");
                "Field".SetRange(Class, "Field".Class::Normal);
                "Field".SetRange(ObsoleteState, "Field".ObsoleteState::No);
                "Field".FindFirst();
                "Field Caption" := "Field"."Field Caption";
            end;
        }
        field(12; "Field Caption"; Text[80])
        {
            Caption = 'Field Caption', Comment = 'ESP="Nombre campo"';
            ToolTip = 'Specifies the caption of the field.', Comment = 'ESP="Especifica el nombre del campo."';
            Editable = false;
        }
        field(20; Check; Enum "WPT Field Check")
        {
            Caption = 'Check', Comment = 'ESP="Comprobación"';
            ToolTip = 'Specifies the condition the field must meet for the step to be considered complete. Equals and Not Equals compare the field with the default value.', Comment = 'ESP="Especifica la condición que debe cumplir el campo para considerar el paso completado. Igual a y Distinto de comparan el campo con el valor por defecto."';

            trigger OnValidate()
            begin
                // With Not Equals the default value is the forbidden value, so it must never be written.
                if Check = Check::"Not Equals" then
                    "Apply Default" := false;
            end;
        }
        field(22; Suggestion; Text[250])
        {
            Caption = 'Help Text', Comment = 'ESP="Texto de ayuda"';
            ToolTip = 'Specifies the explanation shown next to the field in the wizard: what the field is for and what to enter.', Comment = 'ESP="Especifica la explicación que se muestra junto al campo en el asistente: para qué sirve el campo y qué introducir."';
        }
        field(30; "Default Value"; Text[250])
        {
            Caption = 'Default Value', Comment = 'ESP="Valor por defecto"';
            ToolTip = 'Specifies the value that Apply Defaults writes when the field is blank. With the Equals check the field must have this value, and with Not Equals it must not have it.', Comment = 'ESP="Especifica el valor que escribe Aplicar valores por defecto cuando el campo está vacío. Con la comprobación Igual a el campo debe tener este valor, y con Distinto de no debe tenerlo."';

            trigger OnValidate()
            begin
                "Apply Default" := ("Default Value" <> '') and (Check <> Check::"Not Equals");
            end;
        }
        field(31; "Apply Default"; Boolean)
        {
            Caption = 'Apply Default', Comment = 'ESP="Aplicar por defecto"';
            ToolTip = 'Specifies whether the Apply Defaults action writes the default value to this field.', Comment = 'ESP="Especifica si la acción Aplicar valores por defecto escribe el valor por defecto en este campo."';

            trigger OnValidate()
            begin
                if "Apply Default" then begin
                    if "Field No." = 0 then
                        Error(ApplyWithoutFieldErr);
                    if "Default Value" = '' then
                        Error(ApplyWithoutValueErr);
                    if Check = Check::"Not Equals" then
                        Error(ApplyNotEqualsErr);
                end;
            end;
        }
    }

    keys
    {
        key(PK; "Route Code", "Step No.", "Line No.")
        {
            Clustered = true;
        }
    }

    var
        ApplyNotEqualsErr: Label 'With the Not Equals check the default value is the value the field must not have, so it cannot be applied.', Comment = 'ESP="Con la comprobación Distinto de, el valor por defecto es el que el campo no debe tener, así que no se puede aplicar."';
        ApplyWithoutFieldErr: Label 'Select a field before enabling Apply Default.', Comment = 'ESP="Seleccione un campo antes de activar Aplicar por defecto."';
        ApplyWithoutValueErr: Label 'Enter a default value before enabling Apply Default.', Comment = 'ESP="Introduzca un valor por defecto antes de activar Aplicar por defecto."';

    trigger OnInsert()
    var
        Waypoint: Record "WPT Waypoint";
    begin
        Waypoint.Get("Route Code", "Step No.");
        Waypoint.TestField("Table ID");
        "Table ID" := Waypoint."Table ID";
    end;

    local procedure SetTableFromStep()
    var
        Waypoint: Record "WPT Waypoint";
    begin
        // The table of the step can be chosen after this line was started on the page.
        if "Table ID" <> 0 then
            exit;
        Waypoint.SetLoadFields("Table ID");
        if Waypoint.Get("Route Code", "Step No.") then
            "Table ID" := Waypoint."Table ID";
    end;
}
