page 88004 "WPT Waypoint Field Subpage"
{
    Caption = 'Fields of the Selected Step', Comment = 'ESP="Campos del paso seleccionado"';
    PageType = ListPart;
    ApplicationArea = All;
    SourceTable = "WPT Waypoint Field";
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Fields)
            {
                field("Field No."; Rec."Field No.")
                {
                }
                field("Field Caption"; Rec."Field Caption")
                {
                }
                field(Check; Rec.Check)
                {
                }
                field(Suggestion; Rec.Suggestion)
                {
                    trigger OnAssistEdit()
                    var
                        TextEditor: Page "WPT Text Editor";
                    begin
                        TextEditor.SetText(Rec.FieldCaption(Suggestion), Rec.Suggestion, MaxStrLen(Rec.Suggestion));
                        if TextEditor.RunModal() = Action::OK then begin
                            Rec.Suggestion := CopyStr(TextEditor.GetText(), 1, MaxStrLen(Rec.Suggestion));
                            CurrPage.Update(true);
                        end;
                    end;
                }
                field("Default Value"; Rec."Default Value")
                {
                }
                field("Apply Default"; Rec."Apply Default")
                {
                }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Waypoint: Record "WPT Waypoint";
    begin
        // The Field No. lookup filters by Table ID, so it must be known before the line is inserted.
        if FindLinkedStep(Waypoint) then
            Rec."Table ID" := Waypoint."Table ID";
    end;

    local procedure FindLinkedStep(var Waypoint: Record "WPT Waypoint"): Boolean
    var
        RouteFilter: Text;
        StepFilter: Text;
        StepNo: Integer;
        Group: Integer;
    begin
        // The step comes from the SubPageLink filters, whatever filter group the client puts them in.
        for Group := 0 to 4 do begin
            Rec.FilterGroup(Group);
            if Rec.GetFilter("Route Code") <> '' then
                RouteFilter := Rec.GetFilter("Route Code");
            if Rec.GetFilter("Step No.") <> '' then
                StepFilter := Rec.GetFilter("Step No.");
        end;
        Rec.FilterGroup(0);

        if (RouteFilter = '') or not Evaluate(StepNo, StepFilter) then
            exit(false);
        exit(Waypoint.Get(CopyStr(RouteFilter, 1, MaxStrLen(Waypoint."Route Code")), StepNo));
    end;
}
