SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetSupremeSearchHistory]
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
		@sTableName      varchar(50) = 'SupremeSearchHistory',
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
    INTO #sDataSet_SetSupremeSearchHistory
    FROM
		OPENJSON(@pJson)
    WITH (
        [RowID] bigint '$.RowID', [DialCode] varchar(5) '$.DialCode', [Tel] varchar(50) '$.Tel', [RecType] varchar(50) '$.RecType', [HistoryJson] nvarchar(MAX) '$.HistoryJson', [UpdDT] datetime2 '$.UpdDT', RecordState varchar(1)
    )

    CREATE TABLE #sResultTable_SetSupremeSearchHistory(
        RowID bigint
    )

    BEGIN TRY
        IF @sBeginTranCount = 0 BEGIN
            BEGIN TRAN
        END
		
        IF EXISTS(SELECT 1 FROM #BaseJsonDataTable b) BEGIN
            SELECT TOP 1 @sIsReturnResult = ISNULL(b.IsReturnResult, 'N'), @sTestMode = ISNULL(b.TestMode, 0), @sNonceToken = ISNULL(b.NonceToken, '') FROM #BaseJsonDataTable b
        END

        IF EXISTS (SELECT 1 FROM #sDataSet_SetSupremeSearchHistory WHERE RecordState = 'I') BEGIN
            INSERT INTO [dbo].[SupremeSearchHistory]([DialCode], [Tel], [RecType], [HistoryJson], [UpdDT])
            OUTPUT INSERTED.RowID
            INTO #sResultTable_SetSupremeSearchHistory 
            SELECT [DialCode], [Tel], [RecType], [HistoryJson], @sNow FROM #sDataSet_SetSupremeSearchHistory WHERE RecordState = 'I'
        END

        IF EXISTS (SELECT 1 FROM #sDataSet_SetSupremeSearchHistory WHERE RecordState = 'U') BEGIN
            UPDATE ssh_t SET 
							DialCode = ISNULL(tmp.DialCode, ssh_t.DialCode), 
							Tel = ISNULL(tmp.Tel, ssh_t.Tel), 
							RecType = ISNULL(tmp.RecType, ssh_t.RecType), 
							HistoryJson = ISNULL(tmp.HistoryJson, ssh_t.HistoryJson), 
							UpdDT = @sNow
            OUTPUT tmp.RowID
            INTO #sResultTable_SetSupremeSearchHistory 
            FROM [dbo].[SupremeSearchHistory] ssh_t INNER JOIN #sDataSet_SetSupremeSearchHistory tmp ON ssh_t.RowID = tmp.RowID
            WHERE tmp.RecordState = 'U'
        END

        IF EXISTS (SELECT 1 FROM #sDataSet_SetSupremeSearchHistory WHERE RecordState = 'D') BEGIN
            UPDATE ssh_t SET RecStatus = 'T', UpdDT = @sNow, UpdBy = ISNULL(tmp.UpdBy, ssh_t.UpdBy)
            OUTPUT tmp.RowID
            INTO #sResultTable_SetSupremeSearchHistory 
            FROM [dbo].[SupremeSearchHistory] ssh_t INNER JOIN #sDataSet_SetSupremeSearchHistory tmp ON ssh_t.RowID = tmp.RowID
            WHERE tmp.RecordState = 'D'
        END
		
        SET @pResultJson = (SELECT RowID FROM #sResultTable_SetSupremeSearchHistory FOR JSON PATH)
        IF @sIsReturnResult = 'Y' BEGIN
            SELECT RowID FROM #sResultTable_SetSupremeSearchHistory 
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
		  DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000),
				@sErrorMessage		NVARCHAR(4000),
				@sMainCompNo	INT;
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
			SET @sMainCompNo = 95;
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH
    
    DROP TABLE IF EXISTS #sResultTable_SetSupremeSearchHistory
    DROP TABLE IF EXISTS #BaseJsonDataTable
    DROP TABLE IF EXISTS #sDataSet_SetSupremeSearchHistory
END
GO
