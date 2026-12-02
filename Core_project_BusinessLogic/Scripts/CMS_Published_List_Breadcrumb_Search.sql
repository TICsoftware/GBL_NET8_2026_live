/*
    Published content list: search content title and breadcrumb title separately,
    and return breadcrumb title for the Edit Content list.
*/
ALTER PROCEDURE [dbo].[CMS_Published_List]
(
    @cont_id int,
    @language_id int = 0,
    @searchquery nvarchar(500) = null,
    @current_page int = 1,
    @PageSize int = 25,
    @Content_Type_ID int = 1,
    @breadcrumbquery nvarchar(500) = null
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Offset INT = (@current_page - 1) * @PageSize;

    IF (@cont_id = 0)
    BEGIN
        SELECT
            c.cont_id,
            c.cont_title,
            c.cont_breadcrumb_title,
            c.cont_createdate,
            c.cont_publishdate AS cont_updatedt,
            c.cont_status,
            Language_Name,
            (CASE c.cont_parent_id
                WHEN 0 THEN ''
                WHEN NULL THEN ''
                ELSE (SELECT cont_title FROM content p WHERE p.cont_id = c.cont_parent_id AND p.cont_status <> 0)
            END) AS parent_title,
            cr.Id AS reprocess_Id
        FROM content c
        INNER JOIN language_master l ON c.language_master_id = l.ID
        LEFT OUTER JOIN content_reprocess cr ON c.cont_id = cr.cont_id
        WHERE c.language_master_id = (CASE @language_id WHEN 0 THEN c.language_master_id ELSE @language_id END)
          AND c.cont_status = 2
          AND c.Content_Type_ID = @Content_Type_ID
          AND (@searchquery IS NULL OR @searchquery = '' OR c.cont_title LIKE '%' + @searchquery + '%')
          AND (@breadcrumbquery IS NULL OR @breadcrumbquery = '' OR c.cont_breadcrumb_title LIKE '%' + @breadcrumbquery + '%')
        ORDER BY cont_createdate DESC
        OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;

        SELECT COUNT(*) Section_page_count
        FROM content
        WHERE language_master_id = (CASE @language_id WHEN 0 THEN language_master_id ELSE @language_id END)
          AND cont_status = 2
          AND Content_Type_ID = @Content_Type_ID
          AND (@searchquery IS NULL OR @searchquery = '' OR cont_title LIKE '%' + @searchquery + '%')
          AND (@breadcrumbquery IS NULL OR @breadcrumbquery = '' OR cont_breadcrumb_title LIKE '%' + @breadcrumbquery + '%');
    END
    ELSE
    BEGIN
        SELECT
            c.cont_id,
            c.cont_title,
            c.cont_breadcrumb_title,
            c.cont_createdate,
            c.cont_publishdate AS cont_updatedt,
            c.cont_status,
            Language_Name,
            (CASE c.cont_parent_id
                WHEN 0 THEN ''
                WHEN NULL THEN ''
                ELSE (SELECT cont_title FROM content p WHERE p.cont_id = c.cont_parent_id AND p.cont_status <> 0)
            END) AS parent_title,
            cr.Id AS reprocess_Id
        FROM content c
        INNER JOIN language_master l ON c.language_master_id = l.ID
        LEFT OUTER JOIN content_reprocess cr ON c.cont_id = cr.cont_id
        WHERE c.cont_parent_id = @cont_id
          AND c.language_master_id = (CASE @language_id WHEN 0 THEN c.language_master_id ELSE @language_id END)
          AND c.cont_status = 2
          AND c.Content_Type_ID = @Content_Type_ID
          AND (@searchquery IS NULL OR @searchquery = '' OR c.cont_title LIKE '%' + @searchquery + '%')
          AND (@breadcrumbquery IS NULL OR @breadcrumbquery = '' OR c.cont_breadcrumb_title LIKE '%' + @breadcrumbquery + '%')
        ORDER BY cont_createdate DESC
        OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;

        SELECT COUNT(*) Section_page_count
        FROM content
        WHERE cont_parent_id = @cont_id
          AND language_master_id = (CASE @language_id WHEN 0 THEN language_master_id ELSE @language_id END)
          AND cont_status = 2
          AND Content_Type_ID = @Content_Type_ID
          AND (@searchquery IS NULL OR @searchquery = '' OR cont_title LIKE '%' + @searchquery + '%')
          AND (@breadcrumbquery IS NULL OR @breadcrumbquery = '' OR cont_breadcrumb_title LIKE '%' + @breadcrumbquery + '%');
    END
END
