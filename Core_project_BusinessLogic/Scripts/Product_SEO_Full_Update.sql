/*
  Product SEO - Full SQL Update (single file)

  1) Ensures Product_Master columns:
     Window_Title, Meta_Keywords, Meta_Description
  2) Updates admin SPs:
     Product_Master_GetById / Insert / Update
  3) Updates public inside SP:
     Product_Public_GetInside

  Run this script once on SQL Server.
*/

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

/* ========== Columns ========== */

IF COL_LENGTH('dbo.Product_Master', 'Window_Title') IS NULL
    ALTER TABLE dbo.Product_Master ADD Window_Title NVARCHAR(2000) NULL;
GO

IF COL_LENGTH('dbo.Product_Master', 'Meta_Keywords') IS NULL
    ALTER TABLE dbo.Product_Master ADD Meta_Keywords NVARCHAR(2000) NULL;
GO

IF COL_LENGTH('dbo.Product_Master', 'Meta_Description') IS NULL
    ALTER TABLE dbo.Product_Master ADD Meta_Description NVARCHAR(2000) NULL;
GO

/* ========== Admin: GetById ========== */

CREATE OR ALTER PROCEDURE dbo.Product_Master_GetById
    @ID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        p.ProductId,
        p.ProductName,
        p.Product_pagename,
        p.DisplayOrder AS [Sequence],
        ISNULL(p.[status], 1) AS [Status],
        p.Language_Master_Id,
        lm.Language_Name AS LanguageName,
        p.Thumbnail_Image_media_id,
        p.Banner_Image_media_id,
        p.SafetyDataSheet_media_id,
        p.Certification_Image_media_id,
        mt.file_path AS Thumbnail_Image_Url,
        mb.file_path AS Banner_Image_Url,
        ms.file_path AS SafetyDataSheet_Url,
        mc.file_path AS Certification_Image_Url,
        p.Banner_Image_Alt,
        p.Thumbnail_Image_Alt,
        p.Certification_Image_Alt,
        p.Window_Title,
        p.Meta_Keywords,
        p.Meta_Description,
        p.Intro,
        p.Content,
        p.Technical_Overview,
        p.Main_Application
    FROM dbo.Product_Master p
    LEFT JOIN dbo.Language_Master lm ON lm.ID = p.Language_Master_Id
    LEFT JOIN dbo.media mt ON mt.ID = p.Thumbnail_Image_media_id
    LEFT JOIN dbo.media mb ON mb.ID = p.Banner_Image_media_id
    LEFT JOIN dbo.media ms ON ms.ID = p.SafetyDataSheet_media_id
    LEFT JOIN dbo.media mc ON mc.ID = p.Certification_Image_media_id
    WHERE p.ProductId = @ID;

    SELECT IndustryId AS Id
    FROM dbo.product_Industry_Mapping
    WHERE ProductId = @ID
    ORDER BY DisplayOrder, IndustryId;

    SELECT ApplicationId AS Id
    FROM dbo.product_application_Mapping
    WHERE ProductId = @ID
    ORDER BY DisplayOrder, ApplicationId;

    SELECT Category_Master_Id AS Id
    FROM dbo.product_subcategory_Mapping
    WHERE ProductId = @ID
    ORDER BY DisplayOrder, Category_Master_Id;

    SELECT product_packaging_MasterId AS Id
    FROM dbo.product_packaging_Mapping
    WHERE ProductId = @ID
    ORDER BY DisplayOrder, product_packaging_MasterId;

    SELECT
        m.product_certificate_MappingID,
        m.ProductId,
        m.CertificateTitle,
        m.Certificate_media_id,
        md.file_path AS Certificate_Url,
        m.DisplayOrder
    FROM dbo.product_certificate_Mapping m
    LEFT JOIN dbo.media md ON md.ID = m.Certificate_media_id
    WHERE m.ProductId = @ID
    ORDER BY m.DisplayOrder, m.product_certificate_MappingID;

    SELECT
        psm.IndustryId,
        im.IndustryName,
        psm.Category_Master_Id AS SubcategoryId,
        c.SubcategoryName
    FROM dbo.product_subcategory_Mapping psm
    LEFT JOIN dbo.Industry_Master im ON im.IndustryId = psm.IndustryId
    LEFT JOIN dbo.Industry_Subcategory_Master c ON c.SubcategoryId = psm.Category_Master_Id
    WHERE psm.ProductId = @ID
      AND psm.IndustryId IS NOT NULL
      AND psm.Category_Master_Id IS NOT NULL

    UNION

    SELECT
        pim.IndustryId,
        im.IndustryName,
        psm.Category_Master_Id AS SubcategoryId,
        c.SubcategoryName
    FROM dbo.product_subcategory_Mapping psm
    INNER JOIN dbo.product_Industry_Mapping pim
        ON pim.ProductId = psm.ProductId
    LEFT JOIN dbo.Industry_Subcategory_Mapping ism
        ON ism.IndustryId = pim.IndustryId
       AND ism.Category_Master_Id = psm.Category_Master_Id
    LEFT JOIN dbo.Industry_Master im ON im.IndustryId = pim.IndustryId
    LEFT JOIN dbo.Industry_Subcategory_Master c ON c.SubcategoryId = psm.Category_Master_Id
    WHERE psm.ProductId = @ID
      AND psm.IndustryId IS NULL
      AND psm.Category_Master_Id IS NOT NULL
      AND (
            ism.IndustrySubcategoryId IS NOT NULL
            OR (
                SELECT COUNT(1)
                FROM dbo.product_Industry_Mapping x
                WHERE x.ProductId = psm.ProductId
            ) = 1
          )
    ORDER BY IndustryName, SubcategoryName;
END
GO

/* ========== Admin: Insert ========== */

CREATE OR ALTER PROCEDURE dbo.Product_Master_Insert
    @ProductName NVARCHAR(500),
    @Product_pagename NVARCHAR(300) = NULL,
    @Intro NVARCHAR(MAX) = NULL,
    @Content NVARCHAR(MAX) = NULL,
    @Technical_Overview NVARCHAR(MAX) = NULL,
    @Main_Application NVARCHAR(MAX) = NULL,
    @Thumbnail_Image_media_id INT = NULL,
    @Banner_Image_media_id INT = NULL,
    @SafetyDataSheet_media_id INT = NULL,
    @Certification_Image_media_id INT = NULL,
    @Banner_Image_Alt NVARCHAR(500) = NULL,
    @Thumbnail_Image_Alt NVARCHAR(500) = NULL,
    @Certification_Image_Alt NVARCHAR(500) = NULL,
    @Window_Title NVARCHAR(2000) = NULL,
    @Meta_Keywords NVARCHAR(2000) = NULL,
    @Meta_Description NVARCHAR(2000) = NULL,
    @Language_Master_Id INT = NULL,
    @Sequence INT,
    @Status INT = 1,
    @Create_UserId INT = NULL,
    @NewID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @NewID = 0;
    IF @Status IS NULL OR @Status NOT IN (1, 2) SET @Status = 1;

    IF EXISTS (
        SELECT 1 FROM dbo.Product_Master
        WHERE LOWER(LTRIM(RTRIM(ProductName))) = LOWER(LTRIM(RTRIM(@ProductName)))
          AND ISNULL(Language_Master_Id, 0) = ISNULL(@Language_Master_Id, 0))
        THROW 50020, 'This name already exists for the selected language.', 1;

    IF @Product_pagename IS NOT NULL AND LTRIM(RTRIM(@Product_pagename)) <> N''
       AND EXISTS (
            SELECT 1 FROM dbo.Product_Master
            WHERE LOWER(LTRIM(RTRIM(Product_pagename))) = LOWER(LTRIM(RTRIM(@Product_pagename))))
        THROW 50021, 'This page name already exists.', 1;

    INSERT INTO dbo.Product_Master
    (
        ProductName, Product_pagename, Intro, Content, Technical_Overview, Main_Application,
        Thumbnail_Image_media_id, Banner_Image_media_id, SafetyDataSheet_media_id, Certification_Image_media_id,
        Banner_Image_Alt, Thumbnail_Image_Alt, Certification_Image_Alt,
        Window_Title, Meta_Keywords, Meta_Description,
        Language_Master_Id, DisplayOrder, [status], Create_UserId, CreatedDate
    )
    VALUES
    (
        @ProductName, @Product_pagename, @Intro, @Content, @Technical_Overview, @Main_Application,
        @Thumbnail_Image_media_id, @Banner_Image_media_id, @SafetyDataSheet_media_id, @Certification_Image_media_id,
        @Banner_Image_Alt, @Thumbnail_Image_Alt, @Certification_Image_Alt,
        @Window_Title, @Meta_Keywords, @Meta_Description,
        @Language_Master_Id, @Sequence, @Status, @Create_UserId, SYSUTCDATETIME()
    );
    SET @NewID = SCOPE_IDENTITY();
END
GO

/* ========== Admin: Update ========== */

CREATE OR ALTER PROCEDURE dbo.Product_Master_Update
    @ProductId INT,
    @ProductName NVARCHAR(500),
    @Product_pagename NVARCHAR(300) = NULL,
    @Intro NVARCHAR(MAX) = NULL,
    @Content NVARCHAR(MAX) = NULL,
    @Technical_Overview NVARCHAR(MAX) = NULL,
    @Main_Application NVARCHAR(MAX) = NULL,
    @Thumbnail_Image_media_id INT = NULL,
    @Banner_Image_media_id INT = NULL,
    @SafetyDataSheet_media_id INT = NULL,
    @Certification_Image_media_id INT = NULL,
    @Banner_Image_Alt NVARCHAR(500) = NULL,
    @Thumbnail_Image_Alt NVARCHAR(500) = NULL,
    @Certification_Image_Alt NVARCHAR(500) = NULL,
    @Window_Title NVARCHAR(2000) = NULL,
    @Meta_Keywords NVARCHAR(2000) = NULL,
    @Meta_Description NVARCHAR(2000) = NULL,
    @Language_Master_Id INT = NULL,
    @Sequence INT,
    @Status INT = 1,
    @Update_UserId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @Status IS NULL OR @Status NOT IN (1, 2) SET @Status = 1;

    IF EXISTS (
        SELECT 1 FROM dbo.Product_Master
        WHERE LOWER(LTRIM(RTRIM(ProductName))) = LOWER(LTRIM(RTRIM(@ProductName)))
          AND ISNULL(Language_Master_Id, 0) = ISNULL(@Language_Master_Id, 0)
          AND ProductId <> @ProductId)
        THROW 50020, 'This name already exists for the selected language.', 1;

    IF @Product_pagename IS NOT NULL AND LTRIM(RTRIM(@Product_pagename)) <> N''
       AND EXISTS (
            SELECT 1 FROM dbo.Product_Master
            WHERE LOWER(LTRIM(RTRIM(Product_pagename))) = LOWER(LTRIM(RTRIM(@Product_pagename)))
              AND ProductId <> @ProductId)
        THROW 50021, 'This page name already exists.', 1;

    UPDATE dbo.Product_Master
    SET ProductName = @ProductName,
        Product_pagename = @Product_pagename,
        Intro = @Intro,
        Content = @Content,
        Technical_Overview = @Technical_Overview,
        Main_Application = @Main_Application,
        Thumbnail_Image_media_id = @Thumbnail_Image_media_id,
        Banner_Image_media_id = @Banner_Image_media_id,
        SafetyDataSheet_media_id = @SafetyDataSheet_media_id,
        Certification_Image_media_id = @Certification_Image_media_id,
        Banner_Image_Alt = @Banner_Image_Alt,
        Thumbnail_Image_Alt = @Thumbnail_Image_Alt,
        Certification_Image_Alt = @Certification_Image_Alt,
        Window_Title = @Window_Title,
        Meta_Keywords = @Meta_Keywords,
        Meta_Description = @Meta_Description,
        Language_Master_Id = @Language_Master_Id,
        DisplayOrder = @Sequence,
        [status] = @Status,
        Update_UserId = @Update_UserId,
        ModifiedDate = SYSUTCDATETIME()
    WHERE ProductId = @ProductId;
END
GO

/* ========== Public: Product Inside ========== */

CREATE OR ALTER PROCEDURE dbo.Product_Public_GetInside
    @PageName NVARCHAR(300),
    @LanguageId INT = 1
AS
BEGIN
    SET NOCOUNT ON;

    IF @LanguageId IS NULL OR @LanguageId < 1 SET @LanguageId = 1;

    DECLARE @ProductId INT = NULL;

    SELECT TOP (1)
        p.ProductId,
        p.ProductName,
        p.Product_pagename,
        ISNULL(p.[status], 0) AS [Status],
        p.Intro,
        p.Content,
        p.Technical_Overview,
        p.Main_Application,
        mb.file_path AS BannerUrl,
        ISNULL(NULLIF(LTRIM(RTRIM(p.Banner_Image_Alt)), N''), p.ProductName) AS BannerAlt,
        mt.file_path AS ThumbnailUrl,
        ISNULL(NULLIF(LTRIM(RTRIM(p.Thumbnail_Image_Alt)), N''), p.ProductName) AS ThumbnailAlt,
        ms.file_path AS SafetyDataSheetUrl,
        mc.file_path AS CertificationImageUrl,
        NULLIF(LTRIM(RTRIM(p.Certification_Image_Alt)), N'') AS CertificationImageAlt,
        p.Window_Title,
        p.Meta_Keywords,
        p.Meta_Description
    FROM dbo.Product_Master p
    LEFT JOIN dbo.media mb ON mb.ID = p.Banner_Image_media_id
    LEFT JOIN dbo.media mt ON mt.ID = p.Thumbnail_Image_media_id
    LEFT JOIN dbo.media ms ON ms.ID = p.SafetyDataSheet_media_id
    LEFT JOIN dbo.media mc ON mc.ID = p.Certification_Image_media_id
    WHERE ISNULL(p.[status], 0) = 2
      AND (p.Language_Master_Id IS NULL OR p.Language_Master_Id = @LanguageId)
      AND LOWER(LTRIM(RTRIM(p.Product_pagename))) = LOWER(LTRIM(RTRIM(@PageName)))
    ORDER BY p.DisplayOrder, p.ProductId;

    SET @ProductId = (
        SELECT TOP (1) ProductId
        FROM dbo.Product_Master
        WHERE ISNULL([status], 0) = 2
          AND (Language_Master_Id IS NULL OR Language_Master_Id = @LanguageId)
          AND LOWER(LTRIM(RTRIM(Product_pagename))) = LOWER(LTRIM(RTRIM(@PageName)))
        ORDER BY DisplayOrder, ProductId
    );

    SELECT
        pk.product_packaging_MasterId AS Id,
        pk.[Name],
        md.file_path AS ThumbnailUrl,
        ISNULL(NULLIF(LTRIM(RTRIM(pk.Thumbnailimage_alt)), N''), pk.[Name]) AS ThumbnailAlt
    FROM dbo.product_packaging_Mapping m
    INNER JOIN dbo.product_packaging_Master pk ON pk.product_packaging_MasterId = m.product_packaging_MasterId
    LEFT JOIN dbo.media md ON TRY_CONVERT(INT, pk.Thumbnailimage_Id) = md.ID
    WHERE m.ProductId = @ProductId
      AND ISNULL(pk.[Status], 1) = 1
    ORDER BY m.DisplayOrder, pk.[Name];

    SELECT
        m.CertificateTitle AS Title,
        md.file_path AS Url
    FROM dbo.product_certificate_Mapping m
    LEFT JOIN dbo.media md ON md.ID = m.Certificate_media_id
    WHERE m.ProductId = @ProductId
    ORDER BY m.DisplayOrder, m.product_certificate_MappingID;

    SELECT
        c.SubcategoryId AS Id,
        c.SubcategoryName AS Name
    FROM dbo.product_subcategory_Mapping m
    INNER JOIN dbo.Industry_Subcategory_Master c ON c.SubcategoryId = m.Category_Master_Id
    WHERE m.ProductId = @ProductId
      AND ISNULL(c.[Status], 1) = 1
    ORDER BY m.DisplayOrder, c.SubcategoryName;
END
GO
