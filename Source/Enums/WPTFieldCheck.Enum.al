enum 88000 "WPT Field Check"
{
    Extensible = true;
    Caption = 'Field Check', Comment = 'ESP="Comprobación de campo"';

    value(0; None)
    {
        Caption = 'None', Comment = 'ESP="Ninguna"';
    }
    value(1; "Not Blank")
    {
        Caption = 'Not Blank', Comment = 'ESP="No vacío"';
    }
    value(2; Equals)
    {
        Caption = 'Equals', Comment = 'ESP="Igual a"';
    }
    value(3; "Not Equals")
    {
        Caption = 'Not Equals', Comment = 'ESP="Distinto de"';
    }
    value(4; "Record Exists")
    {
        Caption = 'Record Exists', Comment = 'ESP="Existe registro"';
    }
}
