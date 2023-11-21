SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetSupremeSystemMaintenance]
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
		@sTableName      varchar(50) = 'SupremeSystemMaintenance',
        @sIsReturnResult char(1),
		@sMainCompNo		INT = 95,
        @sTestMode	     int = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
        @sNonceToken     varchar(64)

    SET @sBeginTranCount = @@TRANCOUNT
    SELECT @pErrCode = 0 , @pErrMsg = ''

    SELECT *
    INTO   #BaseJsonDataTable
    FROM
        dbo.fnGetBaseJson(@pBaseJson)

    SELECT *
    INTO #sDataSet_SetSupremeSystemMaintenance
    FROM
		OPENJSON(@pJson)
    WITH (
        [RowID] bigint '$.RowID', [CrtTimestamp] datetime2 '$.CrtTimestamp', [LangCode] varchar(10) '$.LangCode', [MessageText] nvarchar(500) '$.MessageText', [RecStatus] char(1) '$.RecStatus', [UpdBy] bigint '$.UpdBy', [UpdDT] datetime2 '$.UpdDT', RecordState varchar(1)
    )

    CREATE TABLE #sResultTable_SetSupremeSystemMaintenance(
        RowID bigint
    )

    BEGIN TRY
        IF @sBeginTranCount = 0 BEGIN
            BEGIN TRAN
        END
		
        IF EXISTS(SELECT 1 FROM #BaseJsonDataTable b) BEGIN
            SELECT TOP 1 @sIsReturnResult = ISNULL(b.IsReturnResult, 'N'), @sTestMode = ISNULL(b.TestMode, 0), @sNonceToken = ISNULL(b.NonceToken, '') FROM #BaseJsonDataTable b
        END

        IF EXISTS (SELECT 1 FROM #sDataSet_SetSupremeSystemMaintenance WHERE RecordState = 'I') BEGIN
            INSERT INTO [dbo].[SupremeSystemMaintenance]([CrtTimestamp], [LangCode], [MessageText], [RecStatus], [UpdBy], [UpdDT])
            OUTPUT INSERTED.RowID
            INTO #sResultTable_SetSupremeSystemMaintenance 
            SELECT @sNow, [LangCode], [MessageText], [RecStatus], [UpdBy], @sNow FROM #sDataSet_SetSupremeSystemMaintenance WHERE RecordState = 'I'
        END

        IF EXISTS (SELECT 1 FROM #sDataSet_SetSupremeSystemMaintenance WHERE RecordState = 'U') BEGIN
            UPDATE ssm_t SET RowID = ISNULL(tmp.RowID, ssm_t.RowID), 
			UpdDT = @sNow, 
			LangCode = ISNULL(tmp.LangCode, ssm_t.LangCode), 
			MessageText = ISNULL(tmp.MessageText, ssm_t.MessageText), 
			RecStatus = ISNULL(tmp.RecStatus, ssm_t.RecStatus), 
			UpdBy = ISNULL(tmp.UpdBy, ssm_t.UpdBy), 
			UpdDT = ISNULL(tmp.UpdDT, ssm_t.UpdDT)
            OUTPUT tmp.RowID
            INTO #sResultTable_SetSupremeSystemMaintenance 
            FROM [dbo].[SupremeSystemMaintenance] ssm_t INNER JOIN #sDataSet_SetSupremeSystemMaintenance tmp ON ssm_t.RowID = tmp.RowID
            WHERE tmp.RecordState = 'U'
        END

        IF EXISTS (SELECT 1 FROM #sDataSet_SetSupremeSystemMaintenance WHERE RecordState = 'D') BEGIN
            UPDATE ssm_t SET RecStatus = 'T', UpdDT = @sNow, UpdBy = ISNULL(tmp.UpdBy, ssm_t.UpdBy)
            OUTPUT tmp.RowID
            INTO #sResultTable_SetSupremeSystemMaintenance 
            FROM [dbo].[SupremeSystemMaintenance] ssm_t INNER JOIN #sDataSet_SetSupremeSystemMaintenance tmp ON ssm_t.RowID = tmp.RowID
            WHERE tmp.RecordState = 'D'
        END
		
        SET @pResultJson = (SELECT RowID FROM #sResultTable_SetSupremeSystemMaintenance FOR JSON PATH)
        IF @sIsReturnResult = 'Y' BEGIN
            SELECT RowID FROM #sResultTable_SetSupremeSystemMaintenance 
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
			@sErrorMessage		NVARCHAR(4000),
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

            -- Write Log
            EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END
        ELSE
            THROW

    END CATCH
    
    DROP TABLE IF EXISTS #sResultTable_SetSupremeSystemMaintenance
    DROP TABLE IF EXISTS #BaseJsonDataTable
    DROP TABLE IF EXISTS #sDataSet_SetSupremeSystemMaintenance
END
GO
