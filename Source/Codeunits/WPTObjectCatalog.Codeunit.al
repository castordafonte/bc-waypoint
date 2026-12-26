codeunit 88003 "WPT Object Catalog"
{
    /// <summary>
    /// Builds the _objects section of the template: the pages and tables of an extension with their IDs and fields,
    /// and the usual standard setup pages with their tables and fields, so that an AI coding assistant does not need to look up IDs.
    /// </summary>
    procedure Build(AppId: Guid) Catalog: JsonObject
    var
        ExtensionTableIds: List of [Integer];
        StandardTableIds: List of [Integer];
    begin
        if not IsNullGuid(AppId) then begin
            Catalog.Add('extensionPages', GetExtensionPages(AppId, ExtensionTableIds));
            Catalog.Add('extensionTables', GetTables(ExtensionTableIds));
        end;
        Catalog.Add('standardSetupPages', GetStandardSetupPages(StandardTableIds));
        // The Field table also returns the fields that installed extensions add through table extensions.
        Catalog.Add('standardSetupTables', GetTables(StandardTableIds));
    end;

    local procedure GetExtensionPages(AppId: Guid; var TableIds: List of [Integer]) Pages: JsonArray
    var
        PageMetadata: Record "Page Metadata";
        TableMetadata: Record "Table Metadata";
    begin
        PageMetadata.SetLoadFields(ID, Name, Caption, PageType, SourceTable);
        PageMetadata.SetRange("App ID", AppId);
        PageMetadata.SetFilter(PageType, '%1|%2|%3|%4',
            PageMetadata.PageType::Card, PageMetadata.PageType::List, PageMetadata.PageType::ListPlus, PageMetadata.PageType::NavigatePage);
        PageMetadata.SetFilter(SourceTable, '<>0');
        if PageMetadata.FindSet() then
            repeat
                Pages.Add(PageToJson(PageMetadata));
                // Only the tables of the extension: the fields of standard tables are not needed in the catalog.
                if TableMetadata.Get(PageMetadata.SourceTable) then
                    if (TableMetadata."App ID" = AppId) and not TableIds.Contains(TableMetadata.ID) then
                        TableIds.Add(TableMetadata.ID);
            until PageMetadata.Next() = 0;
    end;

    local procedure GetTables(TableIds: List of [Integer]) Tables: JsonArray
    var
        TableId: Integer;
    begin
        foreach TableId in TableIds do
            Tables.Add(TableToJson(TableId));
    end;

    local procedure GetStandardSetupPages(var TableIds: List of [Integer]) Pages: JsonArray
    var
        PageMetadata: Record "Page Metadata";
        PageId: Integer;
    begin
        PageMetadata.SetLoadFields(ID, Name, Caption, PageType, SourceTable);
        // Pages that are not available in this environment, for example because of the localization, are skipped.
        foreach PageId in StandardSetupPageIds() do
            if PageMetadata.Get(PageId) then begin
                Pages.Add(PageToJson(PageMetadata));
                if (PageMetadata.SourceTable <> 0) and not TableIds.Contains(PageMetadata.SourceTable) then
                    TableIds.Add(PageMetadata.SourceTable);
            end;
    end;

    local procedure StandardSetupPageIds() PageIds: List of [Integer]
    begin
        // Company and finance
        PageIds.AddRange(1, 118, 456, 536, 101, 16, 100, 257, 119, 5, 4, 427, 371, 10, 367);
        // Posting groups and VAT
        PageIds.AddRange(312, 313, 314, 110, 111, 112, 5826, 470, 471, 472);
        // Sales, purchases, inventory and other modules
        PageIds.AddRange(459, 460, 461, 15, 209, 14, 11, 5775, 463, 462, 5607, 5233, 5919, 5094, 99000768);
    end;

    local procedure PageToJson(PageMetadata: Record "Page Metadata") PageJson: JsonObject
    begin
        PageJson.Add('pageId', PageMetadata.ID);
        PageJson.Add('name', PageMetadata.Name);
        PageJson.Add('caption', PageMetadata.Caption);
        PageJson.Add('pageType', PageTypeName(PageMetadata));
        PageJson.Add('sourceTableId', PageMetadata.SourceTable);
        PageJson.Add('sourceTableName', TableName(PageMetadata.SourceTable));
    end;

    local procedure TableToJson(TableId: Integer) TableJson: JsonObject
    var
        TableMetadata: Record "Table Metadata";
        "Field": Record "Field";
        FieldsJson: JsonArray;
    begin
        TableMetadata.SetLoadFields(ID, Name, Caption);
        TableMetadata.Get(TableId);
        TableJson.Add('tableId', TableMetadata.ID);
        TableJson.Add('name', TableMetadata.Name);
        TableJson.Add('caption', TableMetadata.Caption);

        Field.SetLoadFields("No.", FieldName, "Field Caption", "Type Name", Len, RelationTableNo);
        Field.SetRange(TableNo, TableId);
        Field.SetRange(Class, Field.Class::Normal);
        Field.SetRange(ObsoleteState, Field.ObsoleteState::No);
        // System fields (SystemId, SystemCreatedAt...) are never setup fields.
        Field.SetFilter("No.", '<%1', 2000000000);
        if Field.FindSet() then
            repeat
                FieldsJson.Add(FieldToJson(Field));
            until Field.Next() = 0;
        TableJson.Add('fields', FieldsJson);
    end;

    local procedure FieldToJson("Field": Record "Field") FieldJson: JsonObject
    begin
        FieldJson.Add('fieldNo', Field."No.");
        FieldJson.Add('name', Field.FieldName);
        FieldJson.Add('caption', Field."Field Caption");
        FieldJson.Add('type', Field."Type Name");
        FieldJson.Add('length', Field.Len);
        if Field.RelationTableNo <> 0 then
            FieldJson.Add('relatedTableId', Field.RelationTableNo);
    end;

    local procedure TableName(TableId: Integer): Text
    var
        TableMetadata: Record "Table Metadata";
    begin
        TableMetadata.SetLoadFields(Name);
        if TableMetadata.Get(TableId) then
            exit(TableMetadata.Name);
        exit('');
    end;

    local procedure PageTypeName(PageMetadata: Record "Page Metadata"): Text
    begin
        // Fixed English names, independent of the user language, so that the assistant can rely on them.
        case PageMetadata.PageType of
            PageMetadata.PageType::Card:
                exit('Card');
            PageMetadata.PageType::List:
                exit('List');
            PageMetadata.PageType::ListPlus:
                exit('ListPlus');
            PageMetadata.PageType::NavigatePage:
                exit('NavigatePage');
            PageMetadata.PageType::Document:
                exit('Document');
            PageMetadata.PageType::Worksheet:
                exit('Worksheet');
        end;
        exit(Format(PageMetadata.PageType));
    end;
}
