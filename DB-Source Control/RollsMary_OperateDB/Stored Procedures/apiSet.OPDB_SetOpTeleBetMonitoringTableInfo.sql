SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[OPDB_SetOpTeleBetMonitoringTableInfo]
(
	/*
	版面：2018-11-30 SCM客人轉換坐位後, 要把桌號/座位資料同步至Rollsmary YTA單上來發訊息
	Remark: RollsMary的 GenOpTeleBetMonitoringSMS call完Queue之後，Queue 訪問 RollsMary_Operate時用的,用来update YTA單的訊息

	DECLARE @pErrCode		INT = 0,
			@pErrMsg		NVARCHAR(200)
	EXEC [apiSet].[OPDB_SetOpTeleBetMonitoringTableInfo] 'YTA100243','2301',12,0,@pErrCode OUTPUT, @pErrMsg OUTPUT
	*/
	@pOpRefNo	VARCHAR(20),
	@pTableName NVARCHAR(50),
	@pSeatID INT = 0,
	@pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	DECLARE @sBeginTranCount	INT = 0 ,
			@sNow				DATETIME2 = dbo.fnUTC8Now(),
			@sOperateTranDtlRID BIGINT

	SET @sBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0 ,
            @pErrMsg = '';

    BEGIN TRY	                
        IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;

		IF EXISTS(SELECT 1 FROM dbo.eOperateTran WHERE wRefNo = @pOpRefNo)
		BEGIN
			SELECT @sOperateTranDtlRID = eotd.RowID
			FROM dbo.eOperateTranDtl eotd WITH(NOLOCK)
			INNER JOIN dbo.eOperateTran eot WITH(NOLOCK) ON eot.RowID = eotd.wOperateTranRID AND eotd.wSeqNo = eot.wLastSeqNo
			WHERE eot.wRefNo = @pOpRefNo

			UPDATE eotd
			SET eotd.wTableName = @pTableName, eotd.wSeatID = IIF(ISNULL(@pSeatID,0) = 0,eotd.wSeatID,@pSeatID), eotd.wUpdDt = @sNow
			FROM dbo.eOperateTranDtl eotd
			WHERE eotd.RowID = @sOperateTranDtlRID
		END
	
	    IF @sBeginTranCount = 0 AND @@trancount > 0 
		BEGIN
			IF @pTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
		END
			
	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)
	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog 0, 0, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
END
GO
