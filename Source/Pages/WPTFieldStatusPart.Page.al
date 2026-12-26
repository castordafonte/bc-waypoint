page 88011 "WPT Field Status Part"
{
    Caption = 'Fields to Review', Comment = 'ESP="Campos a revisar"';
    PageType = ListPart;
    ApplicationArea = All;
    SourceTable = "WPT Field Status Buffer";
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Status; Rec.Status)
                {
                    StyleExpr = StatusStyle;
                }
                field("Field Caption"; Rec."Field Caption")
                {
                }
                field("Current Value"; Rec."Current Value")
                {
                }
                field(Suggestion; Rec.Suggestion)
                {
                    StyleExpr = SuggestionStyle;
                }
                field("Default Value"; Rec."Default Value")
                {
                }
            }
        }
    }

    var
        StatusStyle: Text;
        SuggestionStyle: Text;

    trigger OnAfterGetRecord()
    begin
        if Rec.Passed then begin
            StatusStyle := 'Favorable';
            SuggestionStyle := 'Subordinate';
        end else begin
            StatusStyle := 'Unfavorable';
            SuggestionStyle := 'Attention';
        end;
    end;

    procedure SetLines(var FieldStatus: Record "WPT Field Status Buffer")
    begin
        Rec.Reset();
        Rec.DeleteAll();
        if FieldStatus.FindSet() then
            repeat
                Rec := FieldStatus;
                Rec.Insert();
            until FieldStatus.Next() = 0;
        Rec.FindFirst();
        CurrPage.Update(false);
    end;
}
