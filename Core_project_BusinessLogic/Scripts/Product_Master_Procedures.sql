/*
  Product Master + industry / application / subcategory / packaging mappings
  Status: 0 = Inactive, 1 = Saved, 2 = Published
  Media preview joins dbo.media (ID, file_path).
*/

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

IF OBJECT_ID(N'dbo.Product_Master', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Product_Master
    (
        ProductId INT IDENTITY(1,1) NOT NULL,
        ProductName NVARCHAR(500) NOT NULL,
        Product_pagename NVARCHAR(300) NULL,
        Intro NVARCHAR(MAX) NULL,
        Content NVARCHAR(MAX) NULL,
        Thumbnail_Image_media_id INT NULL,
        Banner_Image_media_id INT NULL,
        Technical_Overview NVARCHAR(MAX) NULL,
        SafetyDataSheet_media_id INT NULL,
        Certification_Image_media_id INT NULL,
        Language_Master_Id INT NULL,
        DisplayOrder INT NOT NULL CONSTRAINT DF_Product_Master_DisplayOrder DEFAULT (0),
        Create_UserId INT NULL,
        Update_UserId INT NULL,
        CreatedDate DATETIME2(7) NOT NULL CONSTRAINT DF_Product_Master_CreatedDate DEFAULT (SYSUTCDATETIME()),
        ModifiedDate DATETIME2(7) NULL,
        [status] INT NULL,
        Banner_Image_Alt NVARCHAR(500) NULL,
        Thumbnail_Image_Alt NVARCHAR(500) NULL,
        Certification_Image_Alt NVARCHAR(500) NULL,
        CONSTRAINT PK_Product_Master PRIMARY KEY CLUSTERED (ProductId ASC)
    );
END
GO

IF COL_LENGTH('dbo.Product_Master', 'Banner_Image_Alt') IS NULL
    ALTER TABLE dbo.Product_Master ADD Banner_Image_Alt NVARCHAR(500) NULL;
GO

IF COL_LENGTH('dbo.Product_Master', 'Thumbnail_Image_Alt') IS NULL
    ALTER TABLE dbo.Product_Master ADD Thumbnail_Image_Alt NVARCHAR(500) NULL;
GO

IF COL_LENGTH('dbo.Product_Master', 'Main_Application') IS NULL
    ALTER TABLE dbo.Product_Master ADD Main_Application NVARCHAR(MAX) NULL;
GO

IF COL_LENGTH('dbo.Product_Master', 'Certification_Image_media_id') IS NULL
    ALTER TABLE dbo.Product_Master ADD Certification_Image_media_id INT NULL;
GO

IF COL_LENGTH('dbo.Product_Master', 'Certification_Image_Alt') IS NULL
    ALTER TABLE dbo.Product_Master ADD Certification_Image_Alt NVARCHAR(500) NULL;
GO

IF COL_LENGTH('dbo.Product_Master', 'Window_Title') IS NULL
    ALTER TABLE dbo.Product_Master ADD Window_Title NVARCHAR(2000) NULL;
GO

IF COL_LENGTH('dbo.Product_Master', 'Meta_Keywords') IS NULL
    ALTER TABLE dbo.Product_Master ADD Meta_Keywords NVARCHAR(2000) NULL;
GO

IF COL_LENGTH('dbo.Product_Master', 'Meta_Description') IS NULL
    ALTER TABLE dbo.Product_Master ADD Meta_Description NVARCHAR(2000) NULL;
GO

IF OBJECT_ID(N'dbo.product_Industry_Mapping', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.product_Industry_Mapping
    (
        product_Industry_MappingID INT IDENTITY(1,1) NOT NULL,
        ProductId INT NOT NULL,
        IndustryId INT NOT NULL,
        DisplayOrder INT NOT NULL CONSTRAINT DF_product_Industry_Mapping_DisplayOrder DEFAULT (0),
        Create_UserId INT NULL,
        Update_UserId INT NULL,
        CreatedDate DATETIME2(7) NOT NULL CONSTRAINT DF_product_Industry_Mapping_CreatedDate DEFAULT (SYSUTCDATETIME()),
        ModifiedDate DATETIME2(7) NULL,
        CONSTRAINT PK_product_Industry_Mapping PRIMARY KEY CLUSTERED (product_Industry_MappingID ASC)
    );
END
GO

IF OBJECT_ID(N'dbo.product_application_Mapping', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.product_application_Mapping
    (
        product_application_MappingID INT IDENTITY(1,1) NOT NULL,
        ProductId INT NOT NULL,
        ApplicationId INT NOT NULL,
        DisplayOrder INT NOT NULL CONSTRAINT DF_product_application_Mapping_DisplayOrder DEFAULT (0),
        Create_UserId INT NULL,
        Update_UserId INT NULL,
        CreatedDate DATETIME2(7) NOT NULL CONSTRAINT DF_product_application_Mapping_CreatedDate DEFAULT (SYSUTCDATETIME()),
        ModifiedDate DATETIME2(7) NULL,
        CONSTRAINT PK_product_application_Mapping PRIMARY KEY CLUSTERED (product_application_MappingID ASC)
    );
END
GO

IF OBJECT_ID(N'dbo.product_subcategory_Mapping', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.product_subcategory_Mapping
    (
        product_subcategory_MappingID INT IDENTITY(1,1) NOT NULL,
        ProductId INT NOT NULL,
        IndustryId INT NULL,
        Category_Master_Id INT NOT NULL,
        DisplayOrder INT NOT NULL CONSTRAINT DF_product_subcategory_Mapping_DisplayOrder DEFAULT (0),
        Create_UserId INT NULL,
        Update_UserId INT NULL,
        CreatedDate DATETIME2(7) NOT NULL CONSTRAINT DF_product_subcategory_Mapping_CreatedDate DEFAULT (SYSUTCDATETIME()),
        ModifiedDate DATETIME2(7) NULL,
        CONSTRAINT PK_product_subcategory_Mapping PRIMARY KEY CLUSTERED (product_subcategory_MappingID ASC)
    );
END
GO

IF COL_LENGTH('dbo.product_subcategory_Mapping', 'IndustryId') IS NULL
    ALTER TABLE dbo.product_subcategory_Mapping ADD IndustryId INT NULL;
GO

IF OBJECT_ID(N'dbo.product_packaging_Mapping', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.product_packaging_Mapping
    (
        product_packaging_MappingID INT IDENTITY(1,1) NOT NULL,
        ProductId INT NOT NULL,
        product_packaging_MasterId INT NOT NULL,
        DisplayOrder INT NOT NULL CONSTRAINT DF_product_packaging_Mapping_DisplayOrder DEFAULT (0),
        Create_UserId INT NULL,
        Update_UserId INT NULL,
        CreatedDate DATETIME2(7) NOT NULL CONSTRAINT DF_product_packaging_Mapping_CreatedDate DEFAULT (SYSUTCDATETIME()),
        ModifiedDate DATETIME2(7) NULL,
        CONSTRAINT PK_product_packaging_Mapping PRIMARY KEY CLUSTERED (product_packaging_MappingID ASC)
    );
END
GO

IF OBJECT_ID(N'dbo.product_certificate_Mapping', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.product_certificate_Mapping
    (
        product_certificate_MappingID INT IDENTITY(1,1) NOT NULL,
        ProductId INT NOT NULL,
        CertificateTitle NVARCHAR(500) NOT NULL,
        Certificate_media_id INT NOT NULL,
        DisplayOrder INT NOT NULL CONSTRAINT DF_product_certificate_Mapping_DisplayOrder DEFAULT (0),
        Create_UserId INT NULL,
        Update_UserId INT NULL,
        CreatedDate DATETIME2(7) NOT NULL CONSTRAINT DF_product_certificate_Mapping_CreatedDate DEFAULT (SYSUTCDATETIME()),
        ModifiedDate DATETIME2(7) NULL,
        CONSTRAINT PK_product_certificate_Mapping PRIMARY KEY CLUSTERED (product_certificate_MappingID ASC)
    );
END
GO

CREATE OR ALTER PROCEDURE dbo.Product_Master_GetPaged
    @Search NVARCHAR(500) = NULL,
    @Page INT = 1,
    @PageSize INT = 20
AS
BEGIN
    SET NOCOUNT ON;
    IF @Page < 1 SET @Page = 1;
    IF @PageSize < 1 SET @PageSize = 20;
    DECLARE @Offset INT = (@Page - 1) * @PageSize;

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
    WHERE (@Search IS NULL OR p.ProductName LIKE N'%' + @Search + N'%')
    ORDER BY p.DisplayOrder, p.ProductId
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;

    SELECT COUNT(1) AS TotalCount
    FROM dbo.Product_Master p
    WHERE (@Search IS NULL OR p.ProductName LIKE N'%' + @Search + N'%');
END
GO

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

    -- New rows (IndustryId stored) + legacy rows (IndustryId NULL) reconstructed.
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

CREATE OR ALTER PROCEDURE dbo.Product_Master_NameExists
    @ProductName NVARCHAR(500),
    @Language_Master_Id INT = NULL,
    @ProductId INT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CASE WHEN EXISTS (
        SELECT 1 FROM dbo.Product_Master
        WHERE LOWER(LTRIM(RTRIM(ProductName))) = LOWER(LTRIM(RTRIM(@ProductName)))
          AND ISNULL(Language_Master_Id, 0) = ISNULL(@Language_Master_Id, 0)
          AND ProductId <> ISNULL(@ProductId, 0)
    ) THEN 1 ELSE 0 END AS IsExists;
END
GO

CREATE OR ALTER PROCEDURE dbo.Product_Master_PageNameExists
    @Product_pagename NVARCHAR(300),
    @ProductId INT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CASE WHEN EXISTS (
        SELECT 1 FROM dbo.Product_Master
        WHERE @Product_pagename IS NOT NULL
          AND LTRIM(RTRIM(@Product_pagename)) <> N''
          AND LOWER(LTRIM(RTRIM(Product_pagename))) = LOWER(LTRIM(RTRIM(@Product_pagename)))
          AND ProductId <> ISNULL(@ProductId, 0)
    ) THEN 1 ELSE 0 END AS IsExists;
END
GO

CREATE OR ALTER PROCEDURE dbo.Product_Master_SaveMappings
    @ProductId INT,
    @IndustryIds NVARCHAR(MAX) = NULL,
    @ApplicationIds NVARCHAR(MAX) = NULL,
    @SubcategoryIds NVARCHAR(MAX) = NULL,
    @PackagingIds NVARCHAR(MAX) = NULL,
    @IndustrySubcategoryPairs NVARCHAR(MAX) = NULL, -- format: IndustryId:SubcategoryId,...
    @Create_UserId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Industries TABLE (IndustryId INT NOT NULL PRIMARY KEY);
    DECLARE @Applications TABLE (ApplicationId INT NOT NULL PRIMARY KEY);
    DECLARE @Packaging TABLE (product_packaging_MasterId INT NOT NULL PRIMARY KEY);
    DECLARE @Pairs TABLE
    (
        IndustryId INT NOT NULL,
        SubcategoryId INT NOT NULL,
        PRIMARY KEY (IndustryId, SubcategoryId)
    );

    IF @IndustrySubcategoryPairs IS NOT NULL AND LTRIM(RTRIM(@IndustrySubcategoryPairs)) <> N''
    BEGIN
        INSERT INTO @Pairs (IndustryId, SubcategoryId)
        SELECT DISTINCT
            TRY_CAST(LEFT(LTRIM(RTRIM(value)), CHARINDEX(':', LTRIM(RTRIM(value))) - 1) AS INT),
            TRY_CAST(SUBSTRING(LTRIM(RTRIM(value)), CHARINDEX(':', LTRIM(RTRIM(value))) + 1, 50) AS INT)
        FROM STRING_SPLIT(@IndustrySubcategoryPairs, ',')
        WHERE CHARINDEX(':', LTRIM(RTRIM(value))) > 1
          AND TRY_CAST(LEFT(LTRIM(RTRIM(value)), CHARINDEX(':', LTRIM(RTRIM(value))) - 1) AS INT) IS NOT NULL
          AND TRY_CAST(SUBSTRING(LTRIM(RTRIM(value)), CHARINDEX(':', LTRIM(RTRIM(value))) + 1, 50) AS INT) IS NOT NULL;
    END

    INSERT INTO @Industries (IndustryId)
    SELECT DISTINCT IndustryId FROM @Pairs;

    IF @ApplicationIds IS NOT NULL AND LTRIM(RTRIM(@ApplicationIds)) <> N''
        INSERT INTO @Applications (ApplicationId)
        SELECT DISTINCT TRY_CAST(value AS INT)
        FROM STRING_SPLIT(@ApplicationIds, ',')
        WHERE TRY_CAST(value AS INT) IS NOT NULL;

    IF @PackagingIds IS NOT NULL AND LTRIM(RTRIM(@PackagingIds)) <> N''
        INSERT INTO @Packaging (product_packaging_MasterId)
        SELECT DISTINCT TRY_CAST(value AS INT)
        FROM STRING_SPLIT(@PackagingIds, ',')
        WHERE TRY_CAST(value AS INT) IS NOT NULL;

    BEGIN TRY
        BEGIN TRANSACTION;

        DELETE FROM dbo.product_Industry_Mapping WHERE ProductId = @ProductId;
        DELETE FROM dbo.product_application_Mapping WHERE ProductId = @ProductId;
        DELETE FROM dbo.product_subcategory_Mapping WHERE ProductId = @ProductId;
        DELETE FROM dbo.product_packaging_Mapping WHERE ProductId = @ProductId;

        INSERT INTO dbo.product_Industry_Mapping (ProductId, IndustryId, DisplayOrder, Create_UserId, CreatedDate)
        SELECT @ProductId, i.IndustryId,
               ROW_NUMBER() OVER (ORDER BY ISNULL(im.IndustryName, N''), i.IndustryId),
               @Create_UserId, SYSUTCDATETIME()
        FROM @Industries i
        LEFT JOIN dbo.Industry_Master im ON im.IndustryId = i.IndustryId;

        INSERT INTO dbo.product_application_Mapping (ProductId, ApplicationId, DisplayOrder, Create_UserId, CreatedDate)
        SELECT @ProductId, a.ApplicationId,
               ROW_NUMBER() OVER (ORDER BY ISNULL(am.ApplicationName, N''), a.ApplicationId),
               @Create_UserId, SYSUTCDATETIME()
        FROM @Applications a
        LEFT JOIN dbo.Application_Master am ON am.ApplicationId = a.ApplicationId;

        INSERT INTO dbo.product_subcategory_Mapping
        (
            ProductId, IndustryId, Category_Master_Id, DisplayOrder, Create_UserId, CreatedDate
        )
        SELECT
            @ProductId,
            p.IndustryId,
            p.SubcategoryId,
            ROW_NUMBER() OVER (ORDER BY ISNULL(im.IndustryName, N''), ISNULL(cm.SubcategoryName, N''), p.IndustryId, p.SubcategoryId),
            @Create_UserId,
            SYSUTCDATETIME()
        FROM @Pairs p
        LEFT JOIN dbo.Industry_Master im ON im.IndustryId = p.IndustryId
        LEFT JOIN dbo.Industry_Subcategory_Master cm ON cm.SubcategoryId = p.SubcategoryId;

        INSERT INTO dbo.product_packaging_Mapping (ProductId, product_packaging_MasterId, DisplayOrder, Create_UserId, CreatedDate)
        SELECT @ProductId, pk.product_packaging_MasterId,
               ROW_NUMBER() OVER (ORDER BY ISNULL(pm.[Name], N''), pk.product_packaging_MasterId),
               @Create_UserId, SYSUTCDATETIME()
        FROM @Packaging pk
        LEFT JOIN dbo.product_packaging_Master pm ON pm.product_packaging_MasterId = pk.product_packaging_MasterId;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.Product_Master_ClearCertificates
    @ProductId INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.product_certificate_Mapping WHERE ProductId = @ProductId;
END
GO

CREATE OR ALTER PROCEDURE dbo.Product_Master_InsertCertificate
    @ProductId INT,
    @CertificateTitle NVARCHAR(500),
    @Certificate_media_id INT,
    @DisplayOrder INT,
    @Create_UserId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.product_certificate_Mapping
    (
        ProductId, CertificateTitle, Certificate_media_id, DisplayOrder,
        Create_UserId, CreatedDate
    )
    VALUES
    (
        @ProductId, @CertificateTitle, @Certificate_media_id, @DisplayOrder,
        @Create_UserId, SYSUTCDATETIME()
    );
END
GO

CREATE OR ALTER PROCEDURE dbo.Product_Master_Activate
    @ID INT,
    @Update_UserId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Product_Master
    SET [status] = 1, Update_UserId = @Update_UserId, ModifiedDate = SYSUTCDATETIME()
    WHERE ProductId = @ID;
END
GO

CREATE OR ALTER PROCEDURE dbo.Product_Master_Deactivate
    @ID INT,
    @Update_UserId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Product_Master
    SET [status] = 0, Update_UserId = @Update_UserId, ModifiedDate = SYSUTCDATETIME()
    WHERE ProductId = @ID;
END
GO

CREATE OR ALTER PROCEDURE dbo.Product_Master_UpdateSequence
    @ID INT,
    @Sequence INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Product_Master
    SET DisplayOrder = @Sequence, ModifiedDate = SYSUTCDATETIME()
    WHERE ProductId = @ID;
END
GO

CREATE OR ALTER PROCEDURE dbo.Product_Master_Delete
    @ID INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;
        DELETE FROM dbo.product_Industry_Mapping WHERE ProductId = @ID;
        DELETE FROM dbo.product_application_Mapping WHERE ProductId = @ID;
        DELETE FROM dbo.product_subcategory_Mapping WHERE ProductId = @ID;
        DELETE FROM dbo.product_packaging_Mapping WHERE ProductId = @ID;
        DELETE FROM dbo.product_certificate_Mapping WHERE ProductId = @ID;
        DELETE FROM dbo.Product_Master WHERE ProductId = @ID;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.Product_Master_GetIndustries
AS
BEGIN
    SET NOCOUNT ON;
    SELECT IndustryId AS Id, IndustryName AS Name
    FROM dbo.Industry_Master
    WHERE ISNULL([Status], 1) = 1
    ORDER BY DisplayOrder, IndustryName;
END
GO

CREATE OR ALTER PROCEDURE dbo.Product_Master_GetApplications
AS
BEGIN
    SET NOCOUNT ON;
    SELECT ApplicationId AS Id, ApplicationName AS Name
    FROM dbo.Application_Master
    WHERE ISNULL([Status], 1) = 1
    ORDER BY DisplayOrder, ApplicationName;
END
GO

CREATE OR ALTER PROCEDURE dbo.Product_Master_GetSubcategoriesByIndustries
    @IndustryIds NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Industries TABLE (IndustryId INT NOT NULL PRIMARY KEY);

    INSERT INTO @Industries (IndustryId)
    SELECT DISTINCT TRY_CAST(value AS INT)
    FROM STRING_SPLIT(ISNULL(@IndustryIds, N''), ',')
    WHERE TRY_CAST(value AS INT) IS NOT NULL;

    SELECT DISTINCT
        c.SubcategoryId AS Id,
        c.SubcategoryName AS Name
    FROM dbo.Industry_Subcategory_Mapping m
    INNER JOIN @Industries i ON i.IndustryId = m.IndustryId
    INNER JOIN dbo.Industry_Subcategory_Master c ON c.SubcategoryId = m.Category_Master_Id
    WHERE ISNULL(c.[Status], 1) = 1
    ORDER BY c.SubcategoryName;
END
GO
