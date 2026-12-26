page 88005 "WPT Text Editor"
{
    Caption = 'Edit Text', Comment = 'ESP="Editar texto"';
    PageType = StandardDialog;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(LengthGroup)
            {
                ShowCaption = false;

                field(LengthField; LengthTxt)
                {
                    ShowCaption = false;
                    Editable = false;
                    Style = Subordinate;
                    ToolTip = 'Specifies how many characters the text can have.', Comment = 'ESP="Especifica cuántos caracteres puede tener el texto."';
                }
            }
            group(TextGroup)
            {
                // A rich content field alone in a group without caption fills the dialog, unlike a multiline text box.
                ShowCaption = false;

                field(TextField; HtmlValue)
                {
                    ShowCaption = false;
                    MultiLine = true;
                    ExtendedDatatype = RichContent;
                    ToolTip = 'Specifies the text. Choose OK to keep your changes.', Comment = 'ESP="Especifica el texto. Pulse Aceptar para conservar los cambios."';
                }
            }
        }
    }

    var
        HtmlValue: Text;
        TextCaption: Text;
        LengthTxt: Text;
        MaxLength: Integer;
        LengthLbl: Label 'Maximum %1 characters. Formatting is not kept: the text is saved as plain text.', Comment = 'ESP="Máximo %1 caracteres. El formato no se conserva: el texto se guarda como texto sin formato.", %1 = Maximum length';
        TooLongErr: Label 'The text has %1 characters, but it can have %2 at most.', Comment = 'ESP="El texto tiene %1 caracteres, pero puede tener %2 como máximo.", %1 = Current length, %2 = Maximum length';

    trigger OnOpenPage()
    begin
        CurrPage.Caption(TextCaption);
        LengthTxt := StrSubstNo(LengthLbl, MaxLength);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        PlainText: Text;
    begin
        if CloseAction = Action::OK then begin
            PlainText := GetText();
            if StrLen(PlainText) > MaxLength then
                Error(TooLongErr, StrLen(PlainText), MaxLength);
        end;
        exit(true);
    end;

    /// <summary>
    /// Sets the text to edit. Run the page modally afterwards and read the result with GetText when it returns OK.
    /// </summary>
    procedure SetText(NewCaption: Text; NewText: Text; NewMaxLength: Integer)
    var
        TypeHelper: Codeunit "Type Helper";
    begin
        TextCaption := NewCaption;
        MaxLength := NewMaxLength;
        // The rich content field works with HTML, so escape the text and turn line breaks into <br>.
        HtmlValue := NewText.Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;');
        HtmlValue := HtmlValue.Replace(TypeHelper.CRLFSeparator(), '<br>').Replace(TypeHelper.LFSeparator(), '<br>');
    end;

    /// <summary>
    /// Returns the edited text as plain text, with line breaks and without any HTML.
    /// </summary>
    procedure GetText() PlainText: Text
    var
        Regex: Codeunit Regex;
        TypeHelper: Codeunit "Type Helper";
        NewLine: Text;
    begin
        NewLine := TypeHelper.CRLFSeparator();
        PlainText := Regex.Replace(HtmlValue, '(?i)<br\s*/?>', NewLine);
        PlainText := Regex.Replace(PlainText, '(?i)</(p|div|li)>', NewLine);
        PlainText := Regex.Replace(PlainText, '<[^>]*>', '');
        PlainText := PlainText.Replace('&nbsp;', ' ').Replace('&lt;', '<').Replace('&gt;', '>').Replace('&quot;', '"').Replace('&#39;', '''').Replace('&amp;', '&');
        PlainText := PlainText.TrimEnd();
    end;
}
