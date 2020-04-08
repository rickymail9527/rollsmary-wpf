SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[TestRollBackSP2]
AS
BEGIN TRY
	DECLARE @sBeginTranCount BIGINT
	SET @sBeginTranCount=@@trancount	
	SELECT '@sBeginTranCount', @sBeginTranCount
	if @sBeginTranCount = 0
		BEGIN transaction
	-----
	SELECT
    	wCompNo
	INTO
    	#sTestTempSP2
	FROM dbo.mCompany
	-----
	UPDATE s SET wCompNo='A' FROM #sTestTempSP2 s		-- create error 
	-----
	if (@sBeginTranCount = 0)
	    commit
    SELECT 'SP2-commit',* FROM #sTestTempSP2
END TRY
BEGIN CATCH  					
	DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000),
			@pErrMsg		NVARCHAR(200)
	SELECT 
        	@sErrorNum = ERROR_NUMBER(), 
            @sCatchErrorMessage = ERROR_MESSAGE(), 
            @xstate = XACT_STATE(), 
            @sProcedureName = OBJECT_NAME(@@PROCID)

    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

	SELECT 'SP2-before rollback',* FROM #sTestTempSP2
	--IF object_id('tempdb..#sTestTempSP2') IS NOT NULL
	--	DROP TABLE #sTestTempSP2
	
	------------------------------
	SELECT '@sBeginTranCount, @xstate', @sBeginTranCount, @xstate
	IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		-- transaction created within this sp
        ROLLBACK;
	END
  --  ELSE BEGIN    
		--IF object_id('tempdb..#sTestTempSP2') IS NOT NULL
		--	DROP TABLE #sTestTempSP2
		--RAISERROR ('SP2-Error', 11, 1);
  --  END
	------------------------------
	SELECT '#sTestTempSP2', OBJECT_ID('tempdb..#sTestTempSP2')
	--IF object_id('tempdb..#sTestTempSP2') IS NOT NULL
	--	DROP TABLE #sTestTempSP2

	IF object_id('tempdb..#sTestTempSP2') IS NOT NULL
		SELECT 'SP2-after rollback',* FROM #sTestTempSP2

	EXEC spa.WriteErrorLog 10, 10, 'test.TestRollBackSP2', @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
END CATCH

SELECT '#sTestTempSP2', OBJECT_ID('tempdb..#sTestTempSP2')
IF object_id('tempdb..#sTestTempSP2') IS NOT NULL
		DROP TABLE #sTestTempSP2
GO
