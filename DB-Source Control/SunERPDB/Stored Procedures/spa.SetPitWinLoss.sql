SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitWinLoss]
	@pRollTranNo		VARCHAR(14),
	@pTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode			INT = 0 OUTPUT,
	@pErrMsg			NVARCHAR(200) OUTPUT

AS
BEGIN
	SET NOCOUNT ON;

	DECLARE 
		@sWinLoss			NUMERIC(18,4),	
		@sBeginTranCount	INT = 0

	

	CREATE TABLE #sPitTranList
	(
		PitTranRID		BIGINT
	)

	CREATE TABLE #sRollWinLoss
	(
		PitTranRID		BIGINT,
		CapitalAmt		NUMERIC(22,4),
		LeaveAmt		NUMERIC(22,4)
	)

	
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		INSERT INTO #sPitTranList ( PitTranRID )
		SELECT pt.RowID FROM dbo.PitTran pt
		WHERE pt.RollTranNo = @pRollTranNo AND pt.RecStatus = 'T'

		INSERT INTO #sRollWinLoss
		(
			PitTranRID,
			CapitalAmt,
			LeaveAmt
		)
		SELECT 
			ptc.PitTranRID,
			SUM(CASE WHEN ptc.RecType = 'CAPITAL' THEN ptc.Amt ELSE 0 END) AS CapitalAmt,
			SUM(CASE WHEN ptc.RecType = 'LEAVE' THEN ptc.Amt ELSE 0 END) AS LeaveAmt
		FROM #sPitTranList sptl
		INNER JOIN dbo.PitTranCapital ptc
			ON ptc.PitTranRID = sptl.PitTranRID
		WHERE 
			ptc.RecStatus = 'A'
		GROUP BY ptc.PitTranRID


		IF (SELECT COUNT(pt.RowID) FROM dbo.PitTran pt WHERE pt.RollTranNo = @pRollTranNo AND pt.RecStatus = 'A') > 0
		BEGIN
			SET @pErrCode = 999
			SET @pErrMsg = N'該轉碼卡仍有未離場客人或沒有離場記錄，無法匯入上下數';
			RAISERROR(@pErrMsg, 16, 1);
		END

		SELECT @sWinLoss = SUM(srwl.LeaveAmt - srwl.CapitalAmt) FROM #sRollWinLoss srwl
	
		UPDATE ert 
		SET ert.wCustWinLoss = @sWinLoss
		FROM RollsMary.dbo.eRollTran ert
		WHERE wTranNo = @pRollTranNo

		SELECT ISNULL(@sWinLoss, 0) AS WinLoss

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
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
        
		    SET @sErrorNum = ERROR_NUMBER(); 
            SET @sCatchErrorMessage = ERROR_MESSAGE(); 
            SET @xstate = XACT_STATE(); 
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        --SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @pRollTranNo + ' ' + @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog 10, 10, 'DB', 'ERROR', @sProcedureName, @sCatchErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
			THROW
    END CATCH
	

	IF OBJECT_ID('tempdb..#sPitTranList') IS NOT NULL 
		DROP TABLE #sPitTranList

	IF OBJECT_ID('tempdb..#sRollWinLoss') IS NOT NULL 
		DROP TABLE #sRollWinLoss

END
GO
