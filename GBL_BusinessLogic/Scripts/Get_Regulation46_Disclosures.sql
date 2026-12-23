/*
  /investors/disclosures-under-regulation-46
  Parent CMS page: content.cont_id = 538 (disclosure-under-regulation-46)
  Rows: SELECT * FROM content WHERE cont_parent_id = 538

  Result set 1: parent page (banner / SEO)
  Result set 2: published child disclosures, CMS sequence then cont_id

  Link priority (mapped in BAL / MapArticleList):
    cont_external_url, then attached PDF (Attach_file_Media_id), then canonical page URL

  Example: EXEC dbo.Get_Regulation46_Disclosures @ContentId = 538;
*/
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.Get_Regulation46_Disclosures
(
    @ContentId INT = 538
)
AS
BEGIN
    SET NOCOUNT ON;

    IF @ContentId IS NULL OR @ContentId < 1
        SET @ContentId = 538;

    DECLARE @breadcrum NVARCHAR(MAX) = dbo.GetBreadcrumb(@ContentId);
    DECLARE @pageUrl NVARCHAR(MAX) = dbo.GetCanonicalUrl(@ContentId);

    /* ==========================================
       1. Parent page
       ========================================== */
    SELECT
        c.cont_id,
        c.cont_title,
        c.banner_title,
        c.cont_hmpg_title,
        c.cont_pagename,
        c.language_master_id,
        c.Geography_ID,
        c.cont_intro,
        c.cont_hmpg_intro,
        c.content,
        c.Masthead_image_Media_id,
        m1.file_path AS masthead_image_path,
        c.Masthead_alt_text,
        c.Mobile_Masthead_image_Media_id,
        m2.file_path AS mobile_masthead_image_path,
        c.Template_Master_ID,
        @breadcrum AS BreadcrumPath,
        c.Hmpg_thumbnail_Media_id,
        m3.file_path AS Hmpg_thumbnail,
        c.Hmpg_thumbnail_alt_text,
        c.cont_window_title,
        c.cont_metadesc,
        c.cont_metatag,
        @pageUrl AS pageurl,
        c.page_schema,
        dbo.GetCanonicalUrl(c.cont_parent_id) AS parentLink,
        c.cont_external_url,
        c.Cont_Publication,
        c.cont_displaydate,
        c.cont_breadcrumb_title
    FROM content c
    LEFT JOIN media m1
        ON c.Masthead_image_Media_id = m1.id
    LEFT JOIN media m2
        ON c.Mobile_Masthead_image_Media_id = m2.id
    LEFT JOIN media m3
        ON c.Hmpg_thumbnail_Media_id = m3.id
    WHERE
        c.cont_id = @ContentId
        AND c.cont_status = 2;

    /* ==========================================
       2. Child disclosures (cont_parent_id = 538)
       ========================================== */
    SELECT
        c.cont_id,
        c.cont_parent_id,
        c.cont_title,
        c.cont_hmpg_title,
        c.cont_pagename,
        c.language_master_id,
        c.Geography_ID,
        c.cont_intro,
        c.cont_hmpg_intro,
        c.content,
        c.cont_displaydate,
        c.Masthead_image_Media_id,
        CAST(NULL AS NVARCHAR(MAX)) AS masthead_image_path,
        c.Masthead_alt_text,
        c.Template_Master_ID,
        c.Hmpg_thumbnail_Media_id,
        CAST(NULL AS NVARCHAR(MAX)) AS Hmpg_thumbnail,
        c.Hmpg_thumbnail_alt_text,
        dbo.GetCanonicalUrl(c.cont_id) AS pageurl,
        c.cont_external_url,
        c.cont_IsExternal,
        m4.file_path AS MediafilePath,
        c.cont_sequence,
        c.tag_master_selected_id,
        CAST(NULL AS NVARCHAR(MAX)) AS TagNames,
        c.Cont_Publication,
        c.cont_search_url
    FROM content c
    LEFT JOIN media m4
        ON c.Attach_file_Media_id = m4.id
    WHERE
        c.cont_parent_id = @ContentId
        AND c.cont_status = 2
    ORDER BY
        ISNULL(c.cont_sequence, 999999),
        c.cont_id;
END
GO
