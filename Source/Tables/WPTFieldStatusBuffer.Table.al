table 88003 "WPT Field Status Buffer"
{
    Caption = 'Field Status Buffer', Comment = 'ESP="Búfer de estado de campos"';
    TableType = Temporary;
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer)
        {
            Caption = 'Line No.', Comment = 'ESP="Nº línea"';
            ToolTip = 'Specifies the line number.', Comment = 'ESP="Especifica el número de línea."';
        }
        field(2; "Field Caption"; Text[80])
        {
            Caption = 'Field', Comment = 'ESP="Campo"';
            ToolTip = 'Specifies the field that is checked.', Comment = 'ESP="Especifica el campo que se comprueba."';
        }
        field(3; "Current Value"; Text[250])
        {
            Caption = 'Current Value', Comment = 'ESP="Valor actual"';
            ToolTip = 'Specifies the value the field has now.', Comment = 'ESP="Especifica el valor que tiene ahora el campo."';
        }
        field(4; Check; Enum "WPT Field Check")
        {
            Caption = 'Check', Comment = 'ESP="Comprobación"';
            ToolTip = 'Specifies the condition the field must meet.', Comment = 'ESP="Especifica la condición que debe cumplir el campo."';
        }
        field(5; Passed; Boolean)
        {
            Caption = 'Passed', Comment = 'ESP="Correcto"';
            ToolTip = 'Specifies whether the field meets the condition.', Comment = 'ESP="Especifica si el campo cumple la condición."';
        }
        field(6; Status; Text[30])
        {
            Caption = 'Status', Comment = 'ESP="Estado"';
            ToolTip = 'Specifies whether the field is OK or still pending.', Comment = 'ESP="Especifica si el campo está correcto o sigue pendiente."';
        }
        field(7; Suggestion; Text[250])
        {
            Caption = 'Help Text', Comment = 'ESP="Texto de ayuda"';
            ToolTip = 'Specifies what the field is for and what to enter.', Comment = 'ESP="Especifica para qué sirve el campo y qué introducir."';
        }
        field(8; "Default Value"; Text[250])
        {
            Caption = 'Default Value', Comment = 'ESP="Valor por defecto"';
            ToolTip = 'Specifies the value that Apply Defaults writes when the field is blank.', Comment = 'ESP="Especifica el valor que escribe Aplicar valores por defecto cuando el campo está vacío."';
        }
    }

    keys
    {
        key(PK; "Line No.")
        {
            Clustered = true;
        }
    }
}
