SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetArticleFile]
    (
        @pBaseJson        nvarchar(max),
        @pJson            nvarchar(max),
        @pResultJson      nvarchar(max) OUTPUT,
        @pErrCode         int = 0 OUTPUT,
        @pErrMsg          nvarchar(200) OUTPUT
    )
AS
BEGIN
    SET NOCOUNT ON
    SET XACT_ABORT ON
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED

	-- For Generate sp output
	--DECLARE @sRtn TABLE (
	--	RowID BIGINT
    --)
	--SELECT * FROM @sRtn AS sr;
	--RETURN;

    DECLARE
        @sBeginTranCount int = 0,
        @sNow            datetime2 = [dbo].[fnUTC8Now](),
		@sTableName      varchar(50) = 'ArticleFile',
        @sIsReturnResult char(1),
        @sTestMode	     int = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
        @sNonceToken     varchar(64)

    SET @sBeginTranCount = @@TRANCOUNT
    SELECT @pErrCode = 0 , @pErrMsg = ''

    SELECT *
    INTO   #BaseJsonDataTable
    FROM
        dbo.fnGetBaseJson(@pBaseJson)

    SELECT *
    INTO #sDataSet_SetArticleFile
    FROM
		OPENJSON(@pJson)
    WITH (
        [RowID] bigint '$.RowID', [ArticleRID] bigint '$.ArticleRID', [LangCode] varchar(10) '$.LangCode',Ordinal INT '$.Ordinal', [DocName] nvarchar(100) '$.DocName', [FileSize] int '$.FileSize', [FileType] varchar(20) '$.FileType', [FileCategory] varchar(50) '$.FileCategory', [RecStatus] char(1) '$.RecStatus', [UpdBy] bigint '$.UpdBy', [UpdDT] datetime2 '$.UpdDT', RecordState varchar(1)
    )


    CREATE TABLE #sResultTable_SetArticleFile(
        RowID bigint
    )

    BEGIN TRY
        IF @sBeginTranCount = 0 BEGIN
            BEGIN TRAN
        END
		
        IF EXISTS(SELECT 1 FROM #BaseJsonDataTable b) BEGIN
            SELECT TOP 1 @sIsReturnResult = ISNULL(b.IsReturnResult, 'N'), @sTestMode = ISNULL(b.TestMode, 0), @sNonceToken = ISNULL(b.NonceToken, '') FROM #BaseJsonDataTable b
        END

        IF EXISTS (SELECT 1 FROM #sDataSet_SetArticleFile WHERE RecordState = 'I') BEGIN
            INSERT INTO [dbo].[ArticleFile]([ArticleRID], [LangCode],Ordinal, [DocName], [FileSize], [FileType], [FileCategory], [RecStatus], [UpdBy], [UpdDT])
            OUTPUT INSERTED.RowID
            INTO #sResultTable_SetArticleFile 
            SELECT [ArticleRID], [LangCode],Ordinal, [DocName], [FileSize], [FileType], [FileCategory], [RecStatus], [UpdBy], @sNow FROM #sDataSet_SetArticleFile WHERE RecordState = 'I'
        END

        IF EXISTS (SELECT 1 FROM #sDataSet_SetArticleFile WHERE RecordState = 'U') BEGIN
            UPDATE af_t SET 
							ArticleRID = ISNULL(tmp.ArticleRID, af_t.ArticleRID),  
							LangCode = ISNULL(tmp.LangCode, af_t.LangCode), 
							Ordinal=  ISNULL(tmp.Ordinal, af_t.Ordinal), 
							DocName = ISNULL(tmp.DocName, af_t.DocName), 
							FileSize = ISNULL(tmp.FileSize, af_t.FileSize), 
							FileType = ISNULL(tmp.FileType, af_t.FileType), 
							FileCategory = ISNULL(tmp.FileCategory, af_t.FileCategory), 
							RecStatus = ISNULL(tmp.RecStatus, af_t.RecStatus), 
							UpdBy = ISNULL(tmp.UpdBy, af_t.UpdBy), 
							UpdDT = ISNULL(tmp.UpdDT, af_t.UpdDT)
            OUTPUT tmp.RowID
            INTO #sResultTable_SetArticleFile 
            FROM [dbo].[ArticleFile] af_t INNER JOIN #sDataSet_SetArticleFile tmp ON af_t.RowID = tmp.RowID
            WHERE tmp.RecordState = 'U'
        END

        IF EXISTS (SELECT 1 FROM #sDataSet_SetArticleFile WHERE RecordState = 'D') BEGIN
            UPDATE af_t SET RecStatus = 'T', UpdDT = @sNow, UpdBy = ISNULL(tmp.UpdBy, af_t.UpdBy)
            OUTPUT tmp.RowID
            INTO #sResultTable_SetArticleFile 
            FROM [dbo].[ArticleFile] af_t INNER JOIN #sDataSet_SetArticleFile tmp ON af_t.RowID = tmp.RowID
            WHERE tmp.RecordState = 'D'
        END
		
        SET @pResultJson = (SELECT RowID FROM #sResultTable_SetArticleFile FOR JSON PATH)
        IF @sIsReturnResult = 'Y' BEGIN
            SELECT RowID FROM #sResultTable_SetArticleFile 
        END

        IF @sBeginTranCount = 0 AND @@TRANCOUNT > 0 BEGIN
            IF @sTestMode = 1 BEGIN
                ROLLBACK
            END
            ELSE BEGIN
                COMMIT
            END
        END

    END TRY
    BEGIN CATCH
        DECLARE 
            @sErrorNum int,
            @sCatchErrorMessage nvarchar(4000),
            @xstate int,
            @sProcedureName varchar(100),
            @sRtnCodeLog int,
            @sErrMessageLog nvarchar(4000)
        
        SET @sErrorNum = ERROR_NUMBER()
        SET @sCatchErrorMessage = ERROR_MESSAGE()
        SET @xstate = XACT_STATE()
        SET @sProcedureName = OBJECT_NAME(@@PROCID)
	
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
            SET @pErrCode = @sErrorNum
        END
            
        IF @pErrMsg = '' BEGIN
            SET @pErrMsg = @sCatchErrorMessage
        END

        IF @sBeginTranCount = 0 BEGIN
            IF @xstate <> 0 BEGIN
                ROLLBACK
            END

			-- .net core ver.
			----ErrorMsg Handling
			--SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage)
			--IF (@pErrCode > 50000 AND @sErrorNum <> 50000)SET @pErrCode = @sErrorNum
			--EXEC util.SetErrMsg 			
			--		@pErrCode = @pErrCode,			-- int
			--		@pErrMsg = @pErrMsg OUTPUT		-- nvarchar(400)

			---- Write Log
			--EXEC [util].[WriteErrorLog] @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT

			-- Write Log
            EXEC spa.WriteErrorLog  0, 0, 'DB', 'ERROR', @sProcedureName,  @pErrMsg,  @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END
        ELSE
            THROW

    END CATCH
    
    DROP TABLE IF EXISTS #sResultTable_SetArticleFile
    DROP TABLE IF EXISTS #BaseJsonDataTable
    DROP TABLE IF EXISTS #sDataSet_SetArticleFile
END
GO
