SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetArticleLike]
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
		@sTableName      varchar(50) = 'ArticleLike',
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
    INTO #sDataSet_SetArticleLike
    FROM
		OPENJSON(@pJson)
    WITH (
        [RowID] bigint '$.RowID', [ArticleRID] bigint '$.ArticleRID', [DialCode] varchar(5) '$.DialCode', [Tel] varchar(50) '$.Tel', [LikedTime] datetime2 '$.LikedTime', [UnlikedTime] datetime2 '$.UnlikedTime', [IsLiked] bit '$.IsLiked', RecordState varchar(1)
    )

    CREATE TABLE #sResultTable_SetArticleLike(
        RowID bigint
    )

    BEGIN TRY
        IF @sBeginTranCount = 0 BEGIN
            BEGIN TRAN
        END
		
        IF EXISTS(SELECT 1 FROM #BaseJsonDataTable b) BEGIN
            SELECT TOP 1 @sIsReturnResult = ISNULL(b.IsReturnResult, 'N'), @sTestMode = ISNULL(b.TestMode, 0), @sNonceToken = ISNULL(b.NonceToken, '') FROM #BaseJsonDataTable b
        END

        IF EXISTS (SELECT 1 FROM #sDataSet_SetArticleLike WHERE RecordState = 'I') BEGIN
            INSERT INTO [dbo].[ArticleLike]([ArticleRID], [DialCode], [Tel], [LikedTime], [UnlikedTime], [IsLiked])
            OUTPUT INSERTED.RowID
            INTO #sResultTable_SetArticleLike 
            SELECT [ArticleRID], [DialCode], [Tel], [LikedTime], [UnlikedTime], [IsLiked] FROM #sDataSet_SetArticleLike WHERE RecordState = 'I'
        END

        IF EXISTS (SELECT 1 FROM #sDataSet_SetArticleLike WHERE RecordState = 'U') BEGIN
            UPDATE al_t SET ArticleRID = ISNULL(tmp.ArticleRID, al_t.ArticleRID), 
							DialCode = ISNULL(tmp.DialCode, al_t.DialCode), 
							Tel = ISNULL(tmp.Tel, al_t.Tel), 
							LikedTime = ISNULL(tmp.LikedTime, al_t.LikedTime), 
							UnlikedTime = ISNULL(tmp.UnlikedTime, al_t.UnlikedTime), 
							IsLiked = ISNULL(tmp.IsLiked, al_t.IsLiked)
            OUTPUT tmp.RowID
            INTO #sResultTable_SetArticleLike 
            FROM [dbo].[ArticleLike] al_t INNER JOIN #sDataSet_SetArticleLike tmp ON al_t.RowID = tmp.RowID
            WHERE tmp.RecordState = 'U'
        END

		-- no Delete Operation for dbo.ArticleLike
        --IF EXISTS (SELECT 1 FROM #sDataSet_SetArticleLike WHERE RecordState = 'D') BEGIN
        --    UPDATE al_t SET RecStatus = 'T', UpdDT = @sNow, UpdBy = ISNULL(tmp.UpdBy, al_t.UpdBy)
        --    OUTPUT tmp.RowID
        --    INTO #sResultTable_SetArticleLike 
        --    FROM [dbo].[ArticleLike] al_t INNER JOIN #sDataSet_SetArticleLike tmp ON al_t.RowID = tmp.RowID
        --    WHERE tmp.RecordState = 'D'
        --END
		
        SET @pResultJson = (SELECT RowID FROM #sResultTable_SetArticleLike FOR JSON PATH)
        IF @sIsReturnResult = 'Y' BEGIN
            SELECT RowID FROM #sResultTable_SetArticleLike 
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

			----ErrorMsg Handling
			--SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage)
			--IF (@pErrCode > 50000 AND @sErrorNum <> 50000)SET @pErrCode = @sErrorNum
			--EXEC util.SetErrMsg 			
			--		@pErrCode = @pErrCode,			-- int
			--		@pErrMsg = @pErrMsg OUTPUT		-- nvarchar(400)

   --         -- Write Log
   --         EXEC [util].[WriteErrorLog] @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
        END
        ELSE
            THROW

    END CATCH
    
    DROP TABLE IF EXISTS #sResultTable_SetArticleLike
    DROP TABLE IF EXISTS #BaseJsonDataTable
    DROP TABLE IF EXISTS #sDataSet_SetArticleLike
END
GO
