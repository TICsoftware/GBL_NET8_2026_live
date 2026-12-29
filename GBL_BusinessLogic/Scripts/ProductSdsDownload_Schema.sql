/*
    Schema for the Product Safety Data Sheet download form.

    Entry point:
      GBL_MVC/Views/Products/_SdsDownloadForm.cshtml
         -> ProductsController.SubmitSdsDownload
         -> ProductSdsDownload_BAL/DAL

    URL: POST /products/sds-download

    Rate limit: same IP may not submit more than 3 times within 5 minutes.
    SP returns a single row/column result set consumed as dt.Rows[0][0]:
      'updated'  -> insert succeeded
      'exceeds'  -> IP exceeded 3 submissions in last 5 minutes
      otherwise  -> treated as an error message
*/

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'ProductSdsDownload')
BEGIN
    CREATE TABLE dbo.ProductSdsDownload
    (
        SdsDownloadId       INT IDENTITY(1,1) PRIMARY KEY,
        ProductName         NVARCHAR(500)   NOT NULL,
        ProductPageName     NVARCHAR(300)   NULL,
        FullName            NVARCHAR(100)   NOT NULL,
        CompanyName         NVARCHAR(200)   NOT NULL,
        CompanyEmail        NVARCHAR(500)   NOT NULL,
        State               NVARCHAR(200)   NULL,
        AcceptTerms         BIT             NOT NULL DEFAULT (0),
        NotRobot            BIT             NOT NULL DEFAULT (0),
        IPAddress           NVARCHAR(50)    NULL,
        CreatedDate         DATETIME        NOT NULL DEFAULT (GETDATE())
    );
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_ProductSdsDownload_IP_CreatedDate'
      AND object_id = OBJECT_ID('dbo.ProductSdsDownload')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_ProductSdsDownload_IP_CreatedDate
        ON dbo.ProductSdsDownload (IPAddress, CreatedDate DESC);
END
GO

IF COL_LENGTH('dbo.ProductSdsDownload', 'AcceptTerms') IS NULL
    ALTER TABLE dbo.ProductSdsDownload ADD AcceptTerms BIT NOT NULL CONSTRAINT DF_ProductSdsDownload_AcceptTerms DEFAULT (0);
GO

IF COL_LENGTH('dbo.ProductSdsDownload', 'NotRobot') IS NULL
    ALTER TABLE dbo.ProductSdsDownload ADD NotRobot BIT NOT NULL CONSTRAINT DF_ProductSdsDownload_NotRobot DEFAULT (0);
GO

CREATE OR ALTER PROCEDURE dbo.sp_AddProductSdsDownload
    @ProductName        NVARCHAR(500),
    @ProductPageName    NVARCHAR(300)   = NULL,
    @FullName           NVARCHAR(100),
    @CompanyName        NVARCHAR(200),
    @CompanyEmail       NVARCHAR(500),
    @State              NVARCHAR(200)   = NULL,
    @AcceptTerms        BIT,
    @NotRobot           BIT,
    @IPAddress          NVARCHAR(50)    = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Result NVARCHAR(200);
    DECLARE @MaxSubmissions INT = 3;
    DECLARE @WindowMinutes INT = 5;

    IF ISNULL(@AcceptTerms, 0) = 0 OR ISNULL(@NotRobot, 0) = 0
    BEGIN
        SET @Result = 'Please accept the privacy policy and confirm you are not a robot.';
    END
    ELSE IF (
        SELECT COUNT(1)
        FROM dbo.ProductSdsDownload
        WHERE IPAddress = @IPAddress
          AND CreatedDate >= DATEADD(MINUTE, -@WindowMinutes, GETDATE())
    ) >= @MaxSubmissions
    BEGIN
        SET @Result = 'exceeds';
    END
    ELSE
    BEGIN
        BEGIN TRY
            INSERT INTO dbo.ProductSdsDownload
            (
                ProductName, ProductPageName, FullName, CompanyName, CompanyEmail, State, AcceptTerms, NotRobot, IPAddress
            )
            VALUES
            (
                @ProductName, @ProductPageName, @FullName, @CompanyName, @CompanyEmail, @State, @AcceptTerms, @NotRobot, @IPAddress
            );

            SET @Result = 'updated';
        END TRY
        BEGIN CATCH
            SET @Result = ERROR_MESSAGE();
        END CATCH
    END

    SELECT @Result AS Result;
END
GO
