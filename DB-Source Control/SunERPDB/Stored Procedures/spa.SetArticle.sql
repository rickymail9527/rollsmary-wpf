SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetArticle]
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
		@sTableName      varchar(50) = 'Article',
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
    INTO #sDataSet_SetArticle
    FROM
		OPENJSON(@pJson)
    WITH (
        [RowID] bigint '$.RowID', [CrtTimestamp] datetime2 '$.CrtTimestamp', [StartShowTime] datetime2 '$.StartShowTime', [EndShowTime] datetime2 '$.EndShowTime', [SeqNo] int '$.SeqNo', [IsShown] bit '$.IsShown', [IsBanner] bit '$.IsBanner', [IsPopup] bit '$.IsPopup', [IsPublic] bit '$.IsPublic', [LikeCount] int '$.LikeCount', [ShareCount] int '$.ShareCount', [ShowType] VARCHAR(20) '$.ShowType',  [RecStatus] char(1) '$.RecStatus', [UpdBy] bigint '$.UpdBy', [UpdDT] datetime2 '$.UpdDT', RecordState varchar(1)
    )

    CREATE TABLE #sResultTable_SetArticle(
        RowID bigint
    )

    BEGIN TRY
        IF @sBeginTranCount = 0 BEGIN
            BEGIN TRAN
        END
		
        IF EXISTS(SELECT 1 FROM #BaseJsonDataTable b) BEGIN
            SELECT TOP 1 @sIsReturnResult = ISNULL(b.IsReturnResult, 'N'), @sTestMode = ISNULL(b.TestMode, 0), @sNonceToken = ISNULL(b.NonceToken, '') FROM #BaseJsonDataTable b
        END

        IF EXISTS (SELECT 1 FROM #sDataSet_SetArticle WHERE RecordState = 'I') BEGIN
            INSERT INTO [dbo].[Article]([CrtTimestamp], [StartShowTime], [EndShowTime], [SeqNo], [IsShown], [IsBanner], [IsPopup], [IsPublic], [LikeCount], [ShareCount], [ShowType], [RecStatus], [UpdBy], [UpdDT])
            OUTPUT INSERTED.RowID
            INTO #sResultTable_SetArticle 
            SELECT @sNow, [StartShowTime], [EndShowTime], [SeqNo], [IsShown], [IsBanner], [IsPopup], [IsPublic], [LikeCount], [ShareCount], [ShowType], [RecStatus], [UpdBy], @sNow FROM #sDataSet_SetArticle WHERE RecordState = 'I'
        END

        IF EXISTS (SELECT 1 FROM #sDataSet_SetArticle WHERE RecordState = 'U') BEGIN
            UPDATE a_t SET 
						   StartShowTime = ISNULL(tmp.StartShowTime, a_t.StartShowTime), 
						   EndShowTime = ISNULL(tmp.EndShowTime, a_t.EndShowTime), 
						   SeqNo = ISNULL(tmp.SeqNo, a_t.SeqNo), 
						   IsShown = ISNULL(tmp.IsShown, a_t.IsShown), 
						   IsBanner = ISNULL(tmp.IsBanner, a_t.IsBanner), 
						   IsPopup = ISNULL(tmp.IsPopup, a_t.IsPopup), 
						   IsPublic = ISNULL(tmp.IsPublic, a_t.IsPublic), 
						   LikeCount = ISNULL(tmp.LikeCount, a_t.LikeCount), 
						   ShareCount = ISNULL(tmp.ShareCount, a_t.ShareCount),
						   ShowType = ISNULL(tmp.ShowType, a_t.ShowType),
						   RecStatus = ISNULL(tmp.RecStatus, a_t.RecStatus), 
						   UpdBy = ISNULL(tmp.UpdBy, a_t.UpdBy), 
						   UpdDT = @sNow
            OUTPUT tmp.RowID
            INTO #sResultTable_SetArticle 
            FROM [dbo].[Article] a_t INNER JOIN #sDataSet_SetArticle tmp ON a_t.RowID = tmp.RowID
            WHERE tmp.RecordState = 'U'
        END

        IF EXISTS (SELECT 1 FROM #sDataSet_SetArticle WHERE RecordState = 'D') BEGIN
            UPDATE a_t SET RecStatus = 'T', UpdDT = @sNow, UpdBy = ISNULL(tmp.UpdBy, a_t.UpdBy)
            OUTPUT tmp.RowID
            INTO #sResultTable_SetArticle 
            FROM [dbo].[Article] a_t INNER JOIN #sDataSet_SetArticle tmp ON a_t.RowID = tmp.RowID
            WHERE tmp.RecordState = 'D'
        END
		
        SET @pResultJson = (SELECT RowID FROM #sResultTable_SetArticle FOR JSON PATH)
        IF @sIsReturnResult = 'Y' BEGIN
            SELECT RowID FROM #sResultTable_SetArticle 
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

   --         -- Write Log
   --         EXEC [util].[WriteErrorLog] @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT

			-- Write Log
            EXEC spa.WriteErrorLog  0, 0, 'DB', 'ERROR', @sProcedureName,  @pErrMsg,  @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END
        ELSE
            THROW

    END CATCH
    
    DROP TABLE IF EXISTS #sResultTable_SetArticle
    DROP TABLE IF EXISTS #BaseJsonDataTable
    DROP TABLE IF EXISTS #sDataSet_SetArticle
END
GO
