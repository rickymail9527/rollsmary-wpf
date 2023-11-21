SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[Supreme_SetUpdateLimoStatus]
(
    /*
	Description:
	************
	SunSupreme Limo Booking FLOW 
	apiSet.[Supreme_SetUpdateLimoStatus]


	Remarks: 
	********


	
	Example Execution:
	******************
DECLARE @pResultJson NVARCHAR(MAX),
        @pErrCode INT,
        @pErrMsg NVARCHAR(200);
EXEC apiSet.Supreme_SetUpdateLimoStatus @pBaseJson = N'{"TestMode": 0 , "NonceToken": "","IsReturnResult":"Y"}',   -- nvarchar(max)
                              @pOrderRID = 101,                     -- bigint
                              @pLimoStatus = 'SCHEDULED',           -- varchar(20)
                              @pResultJson = @pResultJson OUTPUT, -- nvarchar(max)
                              @pErrCode = @pErrCode OUTPUT,       -- int
                              @pErrMsg = @pErrMsg OUTPUT          -- nvarchar(200)

	SELECT @pResultJson , @pErrCode , @pErrMsg
	

	*/

    @pBaseJson NVARCHAR(MAX),
    @pOrderRID		BIGINT,
	@pLimoStatus 	VARCHAR(15),	-- status comes in 4 types: SCHEDULED , COMPLETED , CANCELLED , FAILED 
    @pResultJson NVARCHAR(MAX) OUTPUT,
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sJson NVARCHAR(MAX), --send out info with updated Limo
            @sBeginTranCount INT = 0,
            @sNow DATETIME2(7) = [dbo].[fnUTC8Now](),
            @sIsReturnResult CHAR(1),
            @sTestMode INT = 0   -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test

    SELECT *
    INTO #BaseJsonDataTable
    FROM dbo.fnGetBaseJson(@pBaseJson);

    IF EXISTS (SELECT 1 FROM #BaseJsonDataTable b)
    BEGIN
        SELECT TOP 1
               @sIsReturnResult = ISNULL(b.IsReturnResult, 'N'),
               @sTestMode = ISNULL(b.TestMode, 0)
        FROM #BaseJsonDataTable b;
    END;

    SET @sBeginTranCount = @@TRANCOUNT;

    SELECT @pErrCode = 0,
           @pErrMsg = '';

    BEGIN TRY
        

		--checking 
		IF NOT EXISTS (SELECT 1 FROM dbo.SupremeLimo sl WHERE sl.OrderRid = @pOrderRID)
		BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg = 'OrderRid is not exist.'
			RAISERROR (@pErrMsg, 16, 1);
		END
       
		IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

		-- your logic here
        -- update order status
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
					@pLimoStatus AS RecStatus,
					sl.OrderRID,
					@sNow AS UpdDT,
                   'U' AS RecordState
            FROM dbo.SupremeLimo AS sl with (nolock)
            WHERE sl.OrderRid= @pOrderRID
            FOR JSON PATH
        );

		CREATE TABLE #sReturnRID
		(
			RowID BIGINT,
		);


        INSERT INTO #sReturnRID
        (
            RowID
        )

        EXEC [spa].SetSupremeLimo	@pBaseJson = @pBaseJson,                   -- nvarchar(max)
								   @pJson = @sJson,                       -- nvarchar(max)
								   @pResultJson = @pResultJson OUTPUT, -- nvarchar(max)
								   @pErrCode = @pErrCode OUTPUT,       -- int
								   @pErrMsg = @pErrMsg OUTPUT          -- nvarchar(200)
      
		IF @pErrCode > 0
		BEGIN
			RAISERROR (@pErrMsg, 16, 1);     
		END		

		--Return
		SET @pResultJson =
        (
            SELECT RowID FROM #sReturnRID FOR JSON PATH
        );

        IF (@sIsReturnResult = 'Y')
        BEGIN
            SELECT RowID FROM #sReturnRID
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
   
    --ErrorMsg Handling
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

    IF OBJECT_ID('tempdb..#sReturnRID') IS NOT NULL
        DROP TABLE #sReturnRID

	IF OBJECT_ID('tempdb..#BaseJsonDataTable') IS NOT NULL
	    DROP TABLE #BaseJsonDataTable
END;


GO
