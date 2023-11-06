SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[Supreme_SetCancelLimoOrder]
(
	/*
	Description:
	************
	SunSupreme上 cancel Limo order
	Set Process SP

	apiSet.Supreme_SetCancelLimoOrder

	Remarks: 
	********
	

	Example Execution:
	******************

	*/
	@pBaseJson nvarchar(max),
	@pRowID  BIGINT,
	@pOrderRid  BIGINT,   --- for call limo api for cancel
	@pResultJson NVARCHAR(MAX) OUTPUT,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;

	DECLARE 
	@sBeginTranCount INT = 0,
	@sNow DATETIME2(7) = [dbo].[fnUTC8Now](),
	@sIsReturnResult CHAR(1),
	@sRefNo VARCHAR(10),
	@sJson NVARCHAR(MAX),
	@sBaseJson		NVARCHAR(MAX),
	@sMainCompNo INT = 95,
	@sTestMode INT = 0 -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test


	CREATE TABLE #sReturnRID
    (
        RowID BIGINT,
    );

	
	 
	SELECT *
    INTO #sBaseJsonDataTable
    FROM dbo.fnGetBaseJson(@pBaseJson);

    IF EXISTS (SELECT 1 FROM #sBaseJsonDataTable b)
    BEGIN
        SELECT TOP 1
               @sIsReturnResult = ISNULL(b.IsReturnResult, 'N'),
               @sTestMode = ISNULL(b.TestMode, 0)
        FROM #sBaseJsonDataTable b;
    END;


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	 BEGIN TRY
       
		-- SetSupremeLimo
		SET @sJson = '';
		SET @sJson =
		(
			SELECT
			sl.RowID AS RowID,
            sl.RefNo,
            sl.AgentCodeIn,
            sl.DialCode,
            sl.Tel,
            sl.ReqAgentCodeIn,
            sl.CrtTimestamp,
            sl.BookingDT,
            sl.PassengerNum,
            sl.Remark,
            'CANCELLED' AS RecStatus,
            sl.OrderRid,
            @sNow AS UpdDT,
			'U' AS RecordState
			FROM SupremeLimo AS sl
			WHERE @pRowID = sl.RowID
			FOR JSON PATH
		);
		INSERT INTO #sReturnRID
		(
		    RowID
		)
		EXEC spa.SetSupremeLimo @pBaseJson = @pBaseJson,                   -- nvarchar(max)
		                        @pJson = @sJson,                       -- nvarchar(max)
		                        @pResultJson = @pResultJson OUTPUT, -- nvarchar(max)
		                        @pErrCode = @pErrCode OUTPUT,       -- int
		                        @pErrMsg = @pErrMsg OUTPUT          -- nvarchar(200)
		
		IF @pErrCode > 0
        BEGIN
            RAISERROR(@pErrMsg, 16, 1);
        END;

		--Return
        SET @pResultJson =
        (
            SELECT RowID FROM #sReturnRID FOR JSON PATH
        );


		 IF (@sIsReturnResult = 'Y')
        BEGIN
            SELECT RowID
            FROM #sReturnRID;
        END;

        IF @sBeginTranCount = 0
           AND @@TRANCOUNT > 0
        BEGIN
            IF @sTestMode = 1
            BEGIN
                ROLLBACK;
            END;
            ELSE
            BEGIN
                COMMIT;
            END;
        END;



	 END TRY
	  BEGIN CATCH
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);
     
		    SET @sErrorNum = ERROR_NUMBER(); 
            SET @sCatchErrorMessage = ERROR_MESSAGE(); 
            SET @xstate = XACT_STATE(); 
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
		SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH



	IF OBJECT_ID('tempdb..#sReturnRID') IS NOT NULL
        DROP TABLE #sReturnRID;

    IF OBJECT_ID('tempdb..#sBaseJsonDataTable') IS NOT NULL
        DROP TABLE #sBaseJsonDataTable;

	IF OBJECT_ID('tempdb..#sSetSupremeLimo') IS NOT NULL
        DROP TABLE #sSetSupremeLimo;

END;
GO
