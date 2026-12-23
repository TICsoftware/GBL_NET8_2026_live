/*
  /about-us awards carousel

  Separate from Get_Awards_Certifications_Page so the About Us landing page
  loads only the latest award slides.

  Source: Awards & Accolades L2 pages (Individual Honours / Company & Facility Awards).
  Certifications are excluded.

  Order:
    1. content.cont_displaydate DESC
    2. award Year DESC (used when display date is empty)
    3. component sequence

  Result sets:
    0 = top N award groups in display order
    1 = component fields for those groups (same shape as awards page slides)

  EXEC dbo.Get_AboutUs_Awards
       @TopN = 6,
       @LanguageID = 1,
       @GeographyID = 1;
*/
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.Get_AboutUs_Awards
    @TopN        INT = 6,
    @LanguageID  INT = 1,
    @GeographyID INT = 1
AS
BEGIN
    SET NOCOUNT ON;

    IF @TopN IS NULL OR @TopN < 1 SET @TopN = 6;

    DECLARE @RootId INT = NULL;

    SELECT TOP (1) @RootId = c.cont_id
    FROM dbo.content c
    WHERE
        c.cont_status = 2
        AND (@LanguageID IS NULL OR c.language_master_id = @LanguageID OR c.language_master_id IS NULL)
        AND (@GeographyID IS NULL OR c.Geography_ID = @GeographyID OR c.Geography_ID IS NULL)
        AND (
            LOWER(REPLACE(REPLACE(CONVERT(NVARCHAR(500), ISNULL(c.cont_pagename, N'')), N' ', N''), N'_', N'-'))
                IN (N'awards-and-certifications', N'awards', N'about-us/awards-and-certifications', N'sustainability/awards-and-certifications')
            OR LOWER(REPLACE(REPLACE(CONVERT(NVARCHAR(500), ISNULL(c.cont_title, N'')), N' ', N''), N'_', N'-'))
                LIKE N'%award%certification%'
        )
    ORDER BY
        CASE
            WHEN LOWER(REPLACE(REPLACE(CONVERT(NVARCHAR(500), ISNULL(c.cont_pagename, N'')), N' ', N''), N'_', N'-'))
                = N'awards-and-certifications' THEN 0
            WHEN LOWER(REPLACE(REPLACE(CONVERT(NVARCHAR(500), ISNULL(c.cont_pagename, N'')), N' ', N''), N'_', N'-'))
                LIKE N'%/awards-and-certifications' THEN 1
            ELSE 2
        END,
        ISNULL(TRY_CONVERT(INT, c.cont_sequence), 999999),
        c.cont_id;

    IF @RootId IS NULL
    BEGIN
        SELECT TOP (0)
            CAST(NULL AS INT) AS cont_id,
            CAST(NULL AS UNIQUEIDENTIFIER) AS context_group_id,
            CAST(NULL AS NVARCHAR(MAX)) AS award_title,
            CAST(NULL AS NVARCHAR(50)) AS award_year,
            CAST(NULL AS INT) AS award_year_sort,
            CAST(NULL AS INT) AS component_sequence,
            CAST(NULL AS DATETIME) AS cont_displaydate;

        SELECT TOP (0)
            CAST(NULL AS INT) AS cont_id,
            CAST(NULL AS UNIQUEIDENTIFIER) AS context_group_id,
            CAST(NULL AS NVARCHAR(MAX)) AS field_name,
            CAST(NULL AS NVARCHAR(MAX)) AS name_key,
            CAST(NULL AS INT) AS component_sequence,
            CAST(NULL AS INT) AS is_block,
            CAST(NULL AS NVARCHAR(MAX)) AS field_value,
            CAST(NULL AS NVARCHAR(MAX)) AS component_image_path,
            CAST(NULL AS NVARCHAR(MAX)) AS File_path,
            CAST(NULL AS DATETIME) AS cont_displaydate;
        RETURN;
    END;

    ;WITH award_groups AS
    (
        SELECT
            leaf.cont_id,
            cd.context_group_id,
            leaf.cont_displaydate,
            MAX(CASE
                WHEN LOWER(CONVERT(NVARCHAR(200), ISNULL(cf.name, N''))) IN (N'title', N'component title')
                  OR LOWER(CONVERT(NVARCHAR(200), ISNULL(cf.name_key, N''))) LIKE N'%title%'
                THEN CONVERT(NVARCHAR(MAX), ISNULL(cd.content, N''))
            END) AS award_title,
            MAX(CASE
                WHEN LOWER(CONVERT(NVARCHAR(200), ISNULL(cf.name, N''))) = N'year'
                  OR LOWER(CONVERT(NVARCHAR(200), ISNULL(cf.name_key, N''))) LIKE N'%year%'
                THEN CONVERT(NVARCHAR(50), ISNULL(cd.content, N''))
            END) AS award_year,
            ISNULL(
                MAX(CASE
                    WHEN LOWER(CONVERT(NVARCHAR(200), ISNULL(cf.name, N''))) IN (N'sequence', N'component sequence')
                      OR LOWER(CONVERT(NVARCHAR(200), ISNULL(cf.name_key, N''))) LIKE N'%sequence%'
                    THEN TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(CONVERT(NVARCHAR(100), cd.content))), N''))
                END),
                999999
            ) AS component_sequence
        FROM dbo.context_details cd
        INNER JOIN dbo.content leaf
            ON leaf.cont_id = cd.cont_id
           AND leaf.cont_status = 2
        INNER JOIN dbo.content section
            ON section.cont_id = leaf.cont_parent_id
           AND section.cont_parent_id = @RootId
           AND section.cont_status = 2
        LEFT JOIN dbo.context_fields cf
            ON cf.id = cd.context_field_id
        WHERE
            cd.context_group_id IS NOT NULL
            AND ISNULL(TRY_CONVERT(INT, cd.Status), 2) = 2
            AND LOWER(ISNULL(section.cont_title, N'') + N' ' + ISNULL(section.cont_pagename, N'')) NOT LIKE N'%certification%'
        GROUP BY
            leaf.cont_id,
            cd.context_group_id,
            leaf.cont_displaydate
    ),
    ranked AS
    (
        SELECT
            g.cont_id,
            g.context_group_id,
            g.award_title,
            g.award_year,
            TRY_CONVERT(INT, LEFT(REPLACE(REPLACE(REPLACE(ISNULL(g.award_year, N''), N'–', N'-'), N'—', N'-'), N'/', N'-'), 4)) AS award_year_sort,
            g.component_sequence,
            g.cont_displaydate,
            ROW_NUMBER() OVER (
                ORDER BY
                    CASE WHEN g.cont_displaydate IS NULL THEN 1 ELSE 0 END,
                    g.cont_displaydate DESC,
                    TRY_CONVERT(INT, LEFT(REPLACE(REPLACE(REPLACE(ISNULL(g.award_year, N''), N'–', N'-'), N'—', N'-'), N'/', N'-'), 4)) DESC,
                    g.component_sequence,
                    g.award_title
            ) AS rn
        FROM award_groups g
        WHERE NULLIF(LTRIM(RTRIM(ISNULL(g.award_title, N''))), N'') IS NOT NULL
    )
    SELECT
        cont_id,
        context_group_id,
        award_title,
        award_year,
        award_year_sort,
        component_sequence,
        cont_displaydate
    INTO #TopAwards
    FROM ranked
    WHERE rn <= @TopN;

    /* ==========================================
       0. Top award groups in display order
       ========================================== */
    SELECT
        cont_id,
        context_group_id,
        award_title,
        award_year,
        award_year_sort,
        component_sequence,
        cont_displaydate
    FROM #TopAwards
    ORDER BY
        CASE WHEN cont_displaydate IS NULL THEN 1 ELSE 0 END,
        cont_displaydate DESC,
        award_year_sort DESC,
        component_sequence,
        award_title;

    /* ==========================================
       1. Component fields for the top awards
       ========================================== */
    SELECT
        cd.cont_id,
        cd.context_group_id,
        CONVERT(NVARCHAR(MAX), ISNULL(cf.name, N'')) AS field_name,
        CONVERT(NVARCHAR(MAX), ISNULL(cf.name_key, N'')) AS name_key,
        t.component_sequence,
        1 AS is_block,
        CONVERT(NVARCHAR(MAX), ISNULL(cd.content, N'')) AS field_value,
        CONVERT(NVARCHAR(MAX), COALESCE(
            m.file_path,
            CASE
                WHEN CONVERT(NVARCHAR(MAX), ISNULL(cd.File_path, N'')) LIKE N'%/%'
                  OR CONVERT(NVARCHAR(MAX), ISNULL(cd.File_path, N'')) LIKE N'%.%'
                THEN CONVERT(NVARCHAR(MAX), cd.File_path)
                ELSE NULL
            END
        )) AS component_image_path,
        CONVERT(NVARCHAR(MAX), cd.File_path) AS File_path,
        t.cont_displaydate
    FROM dbo.context_details cd
    INNER JOIN #TopAwards t
        ON t.cont_id = cd.cont_id
       AND t.context_group_id = cd.context_group_id
    LEFT JOIN dbo.context_fields cf
        ON cf.id = cd.context_field_id
    OUTER APPLY (
        SELECT TOP (1) mx.file_path
        FROM dbo.media mx
        WHERE (
                TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(CONVERT(NVARCHAR(100), ISNULL(cd.File_path, N'')))), N'')) IS NOT NULL
                AND mx.id = TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(CONVERT(NVARCHAR(100), cd.File_path))), N''))
            )
            OR (
                CONVERT(NVARCHAR(MAX), ISNULL(cd.File_path, N'')) LIKE N'%/%'
                AND (
                    mx.file_path = CONVERT(NVARCHAR(MAX), cd.File_path)
                    OR mx.file_path = N'/' + LTRIM(CONVERT(NVARCHAR(MAX), cd.File_path))
                )
            )
        ORDER BY mx.id
    ) m
    WHERE cd.context_group_id IS NOT NULL
      AND ISNULL(TRY_CONVERT(INT, cd.Status), 2) = 2
    ORDER BY
        CASE WHEN t.cont_displaydate IS NULL THEN 1 ELSE 0 END,
        t.cont_displaydate DESC,
        t.award_year_sort DESC,
        t.component_sequence,
        t.award_title,
        cf.id;
END
GO
