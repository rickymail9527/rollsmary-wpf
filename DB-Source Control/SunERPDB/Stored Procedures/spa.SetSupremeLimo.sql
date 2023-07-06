SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetSupremeLimo]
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
		@sTableName      varchar(50) = 'SupremeLimo',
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
    INTO #sDataSet_SetSupremeLimo
    FROM
		OPENJSON(@pJson)
    WITH (
        [RowID] bigint '$.RowID', [RefNo] varchar(10) '$.RefNo', [AgentCodeIn] varchar(14) '$.AgentCodeIn', [DialCode] varchar(5) '$.DialCode', [Tel] varchar(50) '$.Tel', [ReqAgentCodeIn] varchar(14) '$.ReqAgentCodeIn', [CrtTimestamp] datetime2 '$.CrtTimestamp', [BookingDT] datetime2 '$.BookingDT', [PassengerNum] int '$.PassengerNum', [Remark] nvarchar(500) '$.Remark', [RecStatus] varchar(15) '$.RecStatus', [OrderRid] bigint '$.OrderRid', [UpdDT] datetime2 '$.UpdDT', RecordState varchar(1)
    )

    CREATE TABLE #sResultTable_SetSupremeLimo(
        RowID bigint
    )

    BEGIN TRY
        IF @sBeginTranCount = 0 BEGIN
            BEGIN TRAN
        END
		
        IF EXISTS(SELECT 1 FROM #BaseJsonDataTable b) BEGIN
            SELECT TOP 1 @sIsReturnResult = ISNULL(b.IsReturnResult, 'N'), @sTestMode = ISNULL(b.TestMode, 0), @sNonceToken = ISNULL(b.NonceToken, '') FROM #BaseJsonDataTable b
        END

        IF EXISTS (SELECT 1 FROM #sDataSet_SetSupremeLimo WHERE RecordState = 'I') BEGIN
            INSERT INTO [dbo].[SupremeLimo]([RefNo], [AgentCodeIn], [DialCode], [Tel], [ReqAgentCodeIn], [CrtTimestamp], [BookingDT], [PassengerNum], [Remark], [RecStatus], [OrderRid], [UpdDT])
            OUTPUT INSERTED.RowID
            INTO #sResultTable_SetSupremeLimo 
            SELECT [RefNo],[AgentCodeIn], [DialCode], [Tel], [ReqAgentCodeIn], @sNow, [BookingDT], [PassengerNum], [Remark], [RecStatus], [OrderRid], @sNow FROM #sDataSet_SetSupremeLimo WHERE RecordState = 'I'
        END

        IF EXISTS (SELECT 1 FROM #sDataSet_SetSupremeLimo WHERE RecordState = 'U') BEGIN
            UPDATE sl_t SET 
							RefNo = ISNULL(tmp.RefNo, sl_t.RefNo), 
							AgentCodeIn = ISNULL(tmp.AgentCodeIn, sl_t.AgentCodeIn), 
							DialCode = ISNULL(tmp.DialCode, sl_t.DialCode), 
							Tel = ISNULL(tmp.Tel, sl_t.Tel), 
							ReqAgentCodeIn = ISNULL(tmp.ReqAgentCodeIn, sl_t.ReqAgentCodeIn), 
							UpdDT = @sNow, 
							BookingDT = ISNULL(tmp.BookingDT, sl_t.BookingDT), 
							PassengerNum = ISNULL(tmp.PassengerNum, sl_t.PassengerNum), 
							Remark = ISNULL(tmp.Remark, sl_t.Remark), 
							RecStatus = ISNULL(tmp.RecStatus, sl_t.RecStatus), 
							OrderRid = ISNULL(tmp.OrderRid, sl_t.OrderRid) 

            OUTPUT tmp.RowID
            INTO #sResultTable_SetSupremeLimo 
            FROM [dbo].[SupremeLimo] sl_t INNER JOIN #sDataSet_SetSupremeLimo tmp ON sl_t.RowID = tmp.RowID
            WHERE tmp.RecordState = 'U'
        END

        IF EXISTS (SELECT 1 FROM #sDataSet_SetSupremeLimo WHERE RecordState = 'D') BEGIN
            UPDATE sl_t SET RecStatus = 'T', UpdDT = @sNow, UpdBy = ISNULL(tmp.UpdBy, sl_t.UpdBy)
            OUTPUT tmp.RowID
            INTO #sResultTable_SetSupremeLimo 
            FROM [dbo].[SupremeLimo] sl_t INNER JOIN #sDataSet_SetSupremeLimo tmp ON sl_t.RowID = tmp.RowID
            WHERE tmp.RecordState = 'D'
        END
		
        SET @pResultJson = (SELECT RowID FROM #sResultTable_SetSupremeLimo FOR JSON PATH)
        IF @sIsReturnResult = 'Y' BEGIN
            SELECT RowID FROM #sResultTable_SetSupremeLimo 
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
    
    DROP TABLE IF EXISTS #sResultTable_SetSupremeLimo
    DROP TABLE IF EXISTS #BaseJsonDataTable
    DROP TABLE IF EXISTS #sDataSet_SetSupremeLimo
END
GO
