SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[CalAgentChipIntType]
(
	/*
	exec [util].[CalAgentChipIntType] '202104'
	*/
	  @pYearMth		VARCHAR(6),
	  @pErrCode		INT = 0 OUTPUT,
	  @pErrMsg		NVARCHAR(200) = '' OUTPUT
)
AS

BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	IF EXISTS(SELECT TOP 1 AgentCodeIn FROM dbo.AgentChipIntType acit WHERE acit.YearMth = @pYearMth)
	BEGIN
		SET @pErrCode = 1
		SET @pErrMsg = N'Already calculate.'
		RETURN;
	END
	
	DECLARE @sBeginTranCount	INT = 0
	DECLARE @sPrevSixMth		VARCHAR(6) 
	DECLARE @sPrevTwoYear		VARCHAR(6) 
	DECLARE @sNow				DATETIME2(7) = dbo.fnUTC8Now()

	SET @sPrevSixMth = CONCAT(YEAR(DATEADD(MONTH, -5 ,@pYearMth+'01')), FORMAT(DATEADD(MONTH, -5 ,@pYearMth+'01'), 'MM'))
	SET @sPrevTwoYear = CONCAT(YEAR(DATEADD(MONTH, -23 ,@pYearMth+'01')), FORMAT(DATEADD(MONTH, -23 ,@pYearMth+'01'), 'MM'))

	SET @sBeginTranCount = @@trancount;
	IF @sBeginTranCount = 0 BEGIN
		BEGIN TRAN
	END
	BEGIN TRY
		--SELECT @pYearMth, @sPrevSixMth, @sPrevTwoYear

		CREATE TABLE #sAgentActivityLst (
			wAgentCodeIn VARCHAR(14),
			wYearMth VARCHAR(6)
		)

		-- Previous 2 Year Rolling activity 
		INSERT INTO #sAgentActivityLst(
			wAgentCodeIn,
			wYearMth
		)
		SELECT ertd.wAgentCodeIn, 
			msp.wYear + msp.wMonth 
		FROM Rollsmary.dbo.eRollTranDtl ertd
		INNER JOIN Rollsmary.dbo.mSettlePeriod msp
			ON msp.wPeriodCodeIn = ertd.wPeriodCodeIn
		WHERE msp.wYear + msp.wMonth >= @sPrevTwoYear
		GROUP BY ertd.wAgentCodeIn, msp.wYear + msp.wMonth

		-- Previous 2 Year ChipB activity 
		INSERT INTO #sAgentActivityLst(
			wAgentCodeIn,
			wYearMth
		)
		SELECT ect.wAgentCodeIn, 
			msp.wYear + msp.wMonth 
		FROM Rollsmary.dbo.eChipTran ect
		INNER JOIN Rollsmary.dbo.mSettlePeriod msp
			ON msp.wPeriodCodeIn = ect.wPeriodCodeIn
		LEFT JOIN Rollsmary.dbo.eMonthlyInterest ecit
			ON ect.wGuid = ecit.wGuid
		LEFT JOIN Rollsmary_Archive.dbo.tmpDataSet_SetChipTran s
			ON ect.RowID = s.RowID
		WHERE ect.wType = 'B'
			AND ecit.RowID IS NULL
			AND s.RowID IS NULL
			AND ect.wIsInterest = 'N'
			AND msp.wYear + msp.wMonth >= @sPrevTwoYear
		GROUP BY ect.wAgentCodeIn, msp.wYear + msp.wMonth

		-- Previous 2 Year Return IOU or Penalty activity 
		INSERT INTO #sAgentActivityLst(
			wAgentCodeIn,
			wYearMth
		)
		SELECT eit.wAgentCodeIn, 
			msp.wYear + msp.wMonth 
		FROM Rollsmary.dbo.eIOUTran eit
		INNER JOIN Rollsmary.dbo.mSettlePeriod msp
			ON msp.wPeriodCodeIn = eit.wPeriodCodeIn
		WHERE RIGHT(eit.wTranType, 1) = 'R'
			AND msp.wYear + msp.wMonth >= @sPrevTwoYear
		GROUP BY eit.wAgentCodeIn, msp.wYear + msp.wMonth

		INSERT INTO #sAgentActivityLst(
			wAgentCodeIn,
			wYearMth
		)
		SELECT eip.wAgentCodeIn, 
			msp.wYear + msp.wMonth 
		FROM Rollsmary.dbo.eIOUPenalty eip
		INNER JOIN Rollsmary.dbo.mSettlePeriod msp
			ON msp.wPeriodCodeIn = eip.wPeriodCodeIn
		WHERE eip.wItemType = 'REPAYMENT'
			AND msp.wYear + msp.wMonth >= @sPrevTwoYear
		GROUP BY eip.wAgentCodeIn, msp.wYear + msp.wMonth

		-- Previous 2 Year Expense activity
		;WITH cteLimo AS (
			SELECT eet.RowID 
			FROM Rollsmary.dbo.eExpTran eet
			INNER JOIN Rollsmary.dbo.mSettlePeriod msp
				ON msp.wPeriodCodeIn = eet.wPeriodCodeIn
			WHERE msp.wYear + msp.wMonth >= @sPrevTwoYear
			AND eet.wExpGroup = 'LIMO' 
			AND eet.wAmount = 0
		)
		INSERT INTO #sAgentActivityLst(
			wAgentCodeIn,
			wYearMth
		)
		SELECT eet.wAgentCodeIn, 
			msp.wYear + msp.wMonth 
		FROM Rollsmary.dbo.eExpTran eet
		INNER JOIN Rollsmary.dbo.mSettlePeriod msp
			ON msp.wPeriodCodeIn = eet.wPeriodCodeIn
		LEFT JOIN cteLimo cl
			ON cl.RowID = eet.RowID
		WHERE msp.wYear + msp.wMonth >= @sPrevTwoYear
			AND cl.RowID IS NULL
		GROUP BY eet.wAgentCodeIn, msp.wYear + msp.wMonth

		-- Insert into AgentChipIntType Table
		;WITH cteAgentList AS (
			SELECT wAgentCodeIn, IIF(SUM(IIF(wYearMth >= @sPrevSixMth ,1 , 0)) = 0, 'HOLD_INT', 'CUR_INT') AS wChipIntType
			FROM #sAgentActivityLst
			GROUP BY wAgentCodeIn
		), cteCFAgentList AS (
			SELECT mai.wAgentCodeIn 
			FROM Rollsmary.dbo.mAgentIdentity mai
			WHERE mai.wType IN (
				'CF_NON_STANDARD','CF_INACTIVE'
			)
			AND mai.wValue = 'Y'
			GROUP BY mai.wAgentCodeIn
		)
		INSERT INTO dbo.AgentChipIntType
		(
		    AgentCodeIn,
		    YearMth,
		    ChipIntType,
		    UpdDT
		)
		SELECT ma.wAgentCodeIn, 
			@pYearMth,
			IIF(ccfal.wAgentCodeIn IS NOT NULL
				, 'EXPIRE_INT'
				, IIF(ca.wAgentCodeIn IS NULL, 'EXPIRE_INT', ca.wChipIntType)
			   ) AS wChipIntType,
			@sNow
		FROM Rollsmary.dbo.mAgent ma
		LEFT JOIN cteAgentList ca
			ON ca.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN cteCFAgentList ccfal
			ON ca.wAgentCodeIn = ccfal.wAgentCodeIn
		WHERE ma.wType = 'AGENT'
			AND ma.wStatus <> 'T'
			AND ma.wAgentLevel >= 3
			AND ma.wIsShareGrp <> 'Y'
			
		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			COMMIT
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
	        @sProcedureName = OBJECT_NAME(@@PROCID) + 'FAIL_SMS_WCF'

	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END

	    -- Write Log
	  	EXEC spa.WriteErrorLog 95, 95, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	IF OBJECT_ID('tempdb..#sAgentActivityLst') IS NOT NULL
		DROP TABLE #sAgentActivityLst	
END;

GO
