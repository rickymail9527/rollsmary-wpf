SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCashLoanSolutionRtnAmtRecal]
/*
	Description:
	************
	有錯數果時 , 人手 CALL
	好似個更新回本回息金額btn咁 (GetUpdatedRtnAmtByCreditControlSolutionRID) 不過係update埋個table, update埋個status
	OP#38842 修改欠M標籤回款計算方式 (拎走贏錢還M)

	Remarks: 
	********
	可睇 一個AGENT /成個TABLE RECAL 

	Example Execution:
	******************

	DECLARE @pErrCode INT,
			@pErrMsg NVARCHAR(200);
	EXEC spa.SetCashLoanSolutionRtnAmtRecal		 @pRefNo = '',            -- varchar(14)
												 @pIsUpdate = 'N',               -- char(1)
												 @pErrCode = @pErrCode OUTPUT, -- int
												 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

	*/
    @pRefNo			VARCHAR(15) = '',
	@pIsUpdate		CHAR(1),
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
	
	--DECLARE
	--@pRefNo			VARCHAR(15) = '',
	--@pIsUpdate		CHAR(1),
	--@pErrCode		INT = 0 ,
 --   @pErrMsg		NVARCHAR(200) 

	/*
		0.1 Declare Variables
		0.2 Declare Tables
		0.3 insert IOU相關用既CurrList

	
		1.1 計番 StartDate - SolutionExpDate 還既錢, 過左TARGET未
		1.2 Update #sTmpCashLoanSolution
		1.3 Call SetCashLoanSolution
	

	*/	
	
	/*
	DECLARE @sResult TABLE
	(
		RowID				BIGINT, 
		CompNo				INT,
		CageCodeIn			VARCHAR(14),
		CrtTimestamp		DATETIME2(7),
		AgentCodeIn			VARCHAR(14),
		StartDate			DATE, -- added on 18/03/2020
		EndDate				DATE, -- added on 18/03/2020
		Solution			NVARCHAR(1000),
		Postpone			INT, -- added on 18/03/2020
		SolutionExpDate		DATE,
		SolutionStatus		VARCHAR(15),
		TargetRtnAmt		NUMERIC(18, 4), -- added on 18/03/2020
		TargetPenaltyRtnAmt NUMERIC(18, 4), -- added on 18/03/2020
		OverdueAmt			NUMERIC(18, 4), -- added on 18/03/2020
		RealRtnAmt			NUMERIC(18, 4), -- added on 18/03/2020
		RealPenaltyRtnAmt	NUMERIC(18, 4), -- added on 18/03/2020
		-- OP# 38519  分期方案管理
		ReturnType			VARCHAR(15), -- added on 15/05/2020
		TotalRtnAmt			NUMERIC(18,4),  -- added on 15/05/2020
		CurrPeriod			INT, -- added on 15/05/2020
		TotalPeriod			INT, -- added on 15/05/2020
		--
		RecStatus			CHAR(1),
		UpdBy				BIGINT,
	    UpdDT				DATETIME2(7)	
	)
	*/


	-- 0.1 Declare Variables
	DECLARE
	@sBeginTranCount			INT = 0,
	@sMainCompNo				INT = 99, -- set 死
	@sUpdBy						BIGINT = 1000000000,
	@sUpdDT						DATETIME2(7) = dbo.fnUTC8Now(),
	@sJson						NVARCHAR(MAX),
	@sBaseJson					NVARCHAR(MAX) = N'{"TestMode":0,"NonceToken":""}';

	-- 0.2 Declare Tables
	CREATE TABLE #sCurrRate_IOU (
		CurrCode	VARCHAR(3),
		ToCurrCode	VARCHAR(3),
		FxRate		NUMERIC(12,6),
		RateType	CHAR(1)
	)


	-- iouTran + special iouTran
	CREATE TABLE #sAllRtnIOU(
		SolutionRID			BIGINT,
		AmtHKD				NUMERIC(18,4),
		PenaltyRtnAmountHKD NUMERIC(18,4)
	)

	CREATE TABLE #sTmpCashLoanSolution(
		RowID  BIGINT,
		RefNo  varchar(15),
		CrtTimestamp  datetime2(7),
		StartDate  DATE,
		EndDate  DATE,
		Solution  nvarchar(1000),
		Postpone  INT,
		SolutionExpDate  DATE,
		SolutionStatus  varchar(15),
		TargetRtnAmt  numeric(18, 4),
		TargetPenaltyRtnAmt  numeric(18, 4),
		OverdueAmt  numeric(22, 4),
		RealRtnAmt  numeric(18, 4),
		RealPenaltyRtnAmt  numeric(18, 4),
		RecStatus  char(1),
		ReturnType  varchar(15),
		TotalRtnAmt  numeric(18, 4),
		CurrPeriod  INT,
		TotalPeriod  INT,
		UpdBy  BIGINT,
		UpdDT  datetime2(7)
	)


	-- 0.3 insert IOU相關用既CurrList
	INSERT INTO #sCurrRate_IOU
	(
	    CurrCode,
	    ToCurrCode,
	    FxRate,
	    RateType
	)	
	SELECT 
		wToCurr AS wCurrCode,
		wCurr AS wToCurrCode,
		1 / ISNULL(wFxRate,1) AS wFxRate,
		'D' AS wRateType
	FROM RollsMary.dbo.fnGetCurrListByDate('HKD','', @sUpdDT)



		INSERT INTO #sTmpCashLoanSolution
		(
		    RowID,
		    RefNo,
		    CrtTimestamp,
		    StartDate,
		    EndDate,
		    Solution,
		    Postpone,
		    SolutionExpDate,
		    SolutionStatus,
		    TargetRtnAmt,
		    TargetPenaltyRtnAmt,
		    OverdueAmt,
		    RealRtnAmt,
		    RealPenaltyRtnAmt,
		    RecStatus,
		    ReturnType,
		    TotalRtnAmt,
		    CurrPeriod,
		    TotalPeriod,
		    UpdBy,
		    UpdDT
		)
		SELECT cls.RowID,
               cls.RefNo,
               cls.CrtTimestamp,
               cls.StartDate,
               cls.EndDate,
               cls.Solution,
               cls.Postpone,
               cls.SolutionExpDate,
               cls.SolutionStatus,
               cls.TargetRtnAmt,
               cls.TargetPenaltyRtnAmt,
               cls.OverdueAmt,
               cls.RealRtnAmt,
               cls.RealPenaltyRtnAmt,
               cls.RecStatus,
               cls.ReturnType,
               cls.TotalRtnAmt,
               cls.CurrPeriod,
               cls.TotalPeriod,
               cls.UpdBy,
               cls.UpdDT FROM dbo.CashLoanSolution AS cls
		WHERE cls.RefNo = @pRefNo
		AND cls.RecStatus = 'A'



	-- 1.1 計番 StartDate - SolutionExpDate 還既錢, 過左TARGET未
	INSERT INTO #sAllRtnIOU
	(
		SolutionRID,
		AmtHKD,
		PenaltyRtnAmountHKD
	)
	SELECT 
	stcls.RowID AS SolutionRID,
	eit.wAmount * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1) AS AmtHKD,
	eit.wPenaltyRtnAmount * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1) AS PenaltyRtnAmountHKD
	FROM #sTmpCashLoanSolution AS stcls
	INNER JOIN RollsMary.dbo.eIOUTran eit
		ON eit.wRefNo = stcls.RefNo AND eit.wIOUType <> 'CH'
			AND RIGHT(eit.wTranType, 1) = 'R'	
			AND eit.wReturnType IN ('C', 'S', 'T')
	LEFT JOIN #sCurrRate_IOU scr 
		ON eit.wCurrCode = scr.CurrCode
	WHERE eit.wDate BETWEEN stcls.StartDate AND stcls.SolutionExpDate



	-- 1.2 Update #sTmpCashLoanSolution
	;WITH cteSumRtnIOU AS (
		SELECT 
		SolutionRID,
		SUM(AmtHKD) AS RealRtnAmt,
		SUM(PenaltyRtnAmountHKD) AS RealPenaltyRtnAmt
		FROM #sAllRtnIOU sari
		GROUP BY sari.SolutionRID
	)
	UPDATE stcls
	SET 
	SolutionStatus = CASE WHEN ISNULL(csri.RealRtnAmt, 0) >= stcls.TargetRtnAmt AND ISNULL(csri.RealPenaltyRtnAmt, 0) >= stcls.TargetPenaltyRtnAmt 
						THEN 'SUCCESS' ELSE
							CASE WHEN  stcls.SolutionExpDate >= @sUpdDT 
							THEN 'FOLLOWUP' 
							ELSE 'FAIL' END
						END,
	stcls.RealRtnAmt = ISNULL(csri.RealRtnAmt, 0 ),
	stcls.RealPenaltyRtnAmt = ISNULL(csri.RealPenaltyRtnAmt,0)
	FROM #sTmpCashLoanSolution AS stcls 
	LEFT JOIN cteSumRtnIOU csri
		ON csri.SolutionRID = stcls.RowID


	IF @pIsUpdate = 'Y'
	BEGIN
		SET @sBeginTranCount = @@trancount;
		SELECT @pErrCode = 0, @pErrMsg = '';
		BEGIN TRY
			-- Try to make the transaction scope as small as possible to reduce locking
			IF @sBeginTranCount = 0 BEGIN
        		BEGIN TRAN
			END

			-- 1.3  Call SetCashLoanSolution
			SET @sJson = ''
					SELECT @sJson =
					( SELECT  stccs.RowID,
							  stccs.RefNo,
							  stccs.CrtTimestamp,
							  stccs.StartDate,
							  stccs.EndDate,
							  stccs.Solution,
							  stccs.Postpone,
							  stccs.SolutionExpDate,
							  stccs.SolutionStatus,
							  stccs.TargetRtnAmt,
							  stccs.TargetPenaltyRtnAmt,
							  stccs.OverdueAmt,
							  ISNULL(stccs.RealRtnAmt, 0 ) AS RealRtnAmt,
							  ISNULL(stccs.RealPenaltyRtnAmt, 0 ) AS RealPenaltyRtnAmt,
							  stccs.RecStatus,
							  stccs.ReturnType,
							  stccs.TotalRtnAmt,
							  stccs.CurrPeriod,
							  stccs.TotalPeriod,
							  cls.UpdBy,
							  @sUpdDT AS UpdDT	,
							   'U' AS RecordState	
							  FROM #sTmpCashLoanSolution AS stccs
							  INNER JOIN dbo.CashLoanSolution AS cls 
							  ON cls.RowID = stccs.RowID
							  FOR JSON PATH, INCLUDE_NULL_VALUES)
						 
			IF @sJson IS NOT NULL 
			BEGIN
			EXEC spa.SetCashLoanSolution @pBaseJson = @sBaseJson,             -- nvarchar(max)
											@pJson = @sJson,                 -- nvarchar(max)
											@pMainCompNo = @sMainCompNo,             -- int
											@pIsReturnRID = 'N',           -- char(1)
											@pErrCode = @pErrCode OUTPUT, -- int
											@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			IF @pErrCode > 0
			BEGIN
				RAISERROR(@pErrMsg, 1, 1);
			END;
			END
	

		
	 
			 IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
				-- Testmode REMOVED					
				COMMIT;
			END

		END TRY
		BEGIN CATCH
			  DECLARE @sErrorNum INT ,
					@sCatchErrorMessage NVARCHAR(4000) ,
					@xstate INT ,
					@sProcedureName VARCHAR(100) ,
					@sRtnCodeLog INT ,
					@sErrMessageLog NVARCHAR(4000),
					@sErrorMessage		NVARCHAR(4000);
        
				SET @sErrorNum = ERROR_NUMBER();
				SET @sCatchErrorMessage = ERROR_MESSAGE();
				SET @xstate = XACT_STATE();
				SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
			IF ISNULL(@pErrCode, 0) = 0 BEGIN
        		SET @pErrCode = 999;
			END
			SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
			IF (@pErrMsg = '')
			SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
			--SELECT @pErrMsg
			PRINT @pErrMsg
			IF @sBeginTranCount = 0 BEGIN
				IF @xstate <> 0
				ROLLBACK;
			        
			-- Write Log
  			EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
			END
			ELSE
					THROW
		END CATCH
        

	END

		SELECT 
		stcls.RowID,
		stcls.RefNo,
		stcls.CrtTimestamp,
		stcls.StartDate,
		stcls.EndDate,
		stcls.Solution,
		stcls.Postpone,
		stcls.SolutionExpDate,
		stcls.SolutionStatus,
		stcls.TargetRtnAmt,
		stcls.TargetPenaltyRtnAmt,
		stcls.OverdueAmt,
		stcls.RealRtnAmt,
		stcls.RealPenaltyRtnAmt,
		stcls.RecStatus,
		stcls.ReturnType,
		stcls.TotalRtnAmt,
		stcls.CurrPeriod,
		stcls.TotalPeriod,
		stcls.UpdBy,
		stcls.UpdDT
		FROM #sTmpCashLoanSolution AS stcls



	IF OBJECT_ID('tempdb..#sCurrRate_IOU') IS NOT NULL
		DROP TABLE #sCurrRate_IOU

	IF OBJECT_ID('tempdb..#sTmpCashLoanSolution') IS NOT NULL
		DROP TABLE #sTmpCashLoanSolution

	IF OBJECT_ID('tempdb..#sAllRtnIOU') IS NOT NULL
		DROP TABLE #sAllRtnIOU

END
GO
