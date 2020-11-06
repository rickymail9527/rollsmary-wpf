SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAssetProjectTranList]
/*
	Description:
	************
	This SP 

	Remarks: 
	********
	logic 後補
	Example Execution:
	******************
	exec [spq].[GetAssetProjectTranList]  @pFilterJson = '{"RecStatus": "A","ReturnStatus": "FAIL"}'

	*/
    @pInJson			NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

--DECLARE @pInJson  NVARCHAR(MAX) = N'[{"RowID":10000000010000,"ProjectName":"澳門酒店11","LoanAgentCodeIn":"1000010317","RecStatus":"A","IsFail":"Y","AssetEstValue":30200000.0000,"IOURefNo":"A33164,A06331","TtlCurMthRcvAmt":500000.0000,"TtlCurMthRtnAmt":480000.0000,"TtlCurMthInterestAmt":20000.0000,"TtlIncomeAmt":20000.0000,"TtlRtnAmt":20000.0000,"TtlInterestAmt":0.0000}]'
	/*
	DECLARE @sResult TABLE
	(
		RowID					BIGINT,
		ProjectName				nvarchar(500), 
		RecStatus				char(1), -- 進度
		IsFail					char(1), -- 狀態
		AssetEstValue			NUMERIC(22,4), -- 公司估值
		TtlAmount				NUMERIC(22,4), -- 資產借貸
		OutStanding				NUMERIC(22,4), -- 尚欠
		TtlCurMthRcvAmt			NUMERIC(22,4), -- 本月應收金額
		TtlCurMthRtnAmt			NUMERIC(22,4), -- 本月應回本
		TtlCurMthInterestAmt	NUMERIC(22,4), -- 本月應回息
		TtlIncomeAmt			NUMERIC(22,4), -- 累計收益
		TtlRtnAmt				NUMERIC(22,4), -- 累計回本
		TtlInterestAmt			NUMERIC(22,4), -- 累計回息
		TtlExpRcvAmt				NUMERIC(22,4), -- 累計應收金額
		TtlExpRtnAmt				NUMERIC(22,4), -- 累計應回本
		TtlExpInterestAmt			NUMERIC(22,4), -- 累計應回息
	)

	Select * from @sResult 
	RETURN;
	*/

	CREATE TABLE #sMapResult (
		RowID					BIGINT,
		ProjectName				nvarchar(500), 
		LoanAgentCodeIn			VARCHAR(14),
		RecStatus				char(1), -- 進度
		IsFail					char(1), -- 狀態
		AssetEstValue			NUMERIC(22,4), -- 公司估值
		IOURefNo				nvarchar(2000), 
		TtlCurMthRcvAmt			NUMERIC(22,4), -- 本月應收金額
		TtlCurMthRtnAmt			NUMERIC(22,4), -- 本月應回本
		TtlCurMthInterestAmt	NUMERIC(22,4), -- 本月應回息
		TtlIncomeAmt			NUMERIC(22,4), -- 累計收益
		TtlRtnAmt				NUMERIC(22,4), -- 累計回本
		TtlInterestAmt			NUMERIC(22,4), -- 累計回息
		UpdDT					DATETIME2(7),
		ReturnAmtHKD			NUMERIC(18, 4), --for計尚欠
		TtlExpRcvAmt			NUMERIC(22,4), -- 累計應收金額
		TtlExpRtnAmt			NUMERIC(22,4), -- 累計應回本
		TtlExpInterestAmt		NUMERIC(22,4), -- 累計應回息
		AssetIOUAmt				NUMERIC(18, 4), -- 假M 單 資產借貸 -- added on 03/07/2020
		AssetIOUOutstanding		NUMERIC(18, 4)
	)

	
	CREATE TABLE #sCurrRate_IOU (
		CurrCode	VARCHAR(3),
		ToCurrCode	VARCHAR(3),
		FxRate		NUMERIC(12,6),
		RateType	CHAR(1)
	)

	--IOU相關用既CurrList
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
	FROM RollsMary.dbo.fnGetCurrListByDate('HKD', '', dbo.fnUTC8Now())

	IF (ISNULL(@pInJson,'') <> '')
	BEGIN
		INSERT INTO #sMapResult
		(
		    RowID,				
			ProjectName,			
			LoanAgentCodeIn,		
			RecStatus,			
			IsFail,				
			AssetEstValue,		
			IOURefNo,			
			TtlCurMthRcvAmt,		
			TtlCurMthRtnAmt,		
			TtlCurMthInterestAmt,
			TtlIncomeAmt,	
			TtlRtnAmt,			
			TtlInterestAmt,
			UpdDT,
			ReturnAmtHKD,
			TtlExpRcvAmt, 
			TtlExpRtnAmt, 
			TtlExpInterestAmt,
			AssetIOUAmt, -- added on 03/07/2020
			AssetIOUOutstanding
		)
		SELECT 
			RowID,				
			ProjectName,			
			LoanAgentCodeIn,		
			RecStatus,			
			IsFail,				
			AssetEstValue,		
			IOURefNo,			
			TtlCurMthRcvAmt,		
			TtlCurMthRtnAmt,		
			TtlCurMthInterestAmt,
			TtlIncomeAmt,	
			TtlRtnAmt,			
			TtlInterestAmt,
			UpdDT,
			ReturnAmtHKD,
			TtlExpRcvAmt, 
			TtlExpRtnAmt, 
			TtlExpInterestAmt,
			AssetIOUAmt, -- added on 03/07/2020
			AssetIOUOutstanding
		FROM OPENJSON (@pInJson) 
		WITH 
		(		
			RowID					BIGINT				'$.RowID',
			ProjectName				nvarchar(500)		'$.ProjectName',
			LoanAgentCodeIn			VARCHAR(14)			'$.LoanAgentCodeIn',
			RecStatus				char(1)				'$.RecStatus',
			IsFail					char(1)				'$.IsFail',
			AssetEstValue			NUMERIC(22,4)		'$.AssetEstValue',
			IOURefNo				nvarchar(2000)		'$.IOURefNo',
			TtlCurMthRcvAmt			NUMERIC(22,4)		'$.TtlCurMthRcvAmt',
			TtlCurMthRtnAmt			NUMERIC(22,4)		'$.TtlCurMthRtnAmt',
			TtlCurMthInterestAmt	NUMERIC(22,4)		'$.TtlCurMthInterestAmt',
			TtlIncomeAmt			NUMERIC(22,4)		'$.TtlIncomeAmt',
			TtlRtnAmt				NUMERIC(22,4)		'$.TtlRtnAmt',
			TtlInterestAmt			NUMERIC(22,4)		'$.TtlInterestAmt',
			UpdDT					DATETIME2(7)		'$.UpdDT',
			ReturnAmtHKD			NUMERIC(18,4)		'$.ReturnAmtHKD',
			TtlExpRcvAmt			NUMERIC(22,4)		'$.TtlExpRcvAmt',
			TtlExpRtnAmt			NUMERIC(22,4)		'$.TtlExpRtnAmt',
			TtlExpInterestAmt		NUMERIC(22,4)		'$.TtlExpInterestAmt',
			AssetIOUAmt				NUMERIC(18,4)		'$.AssetIOUAmt',
			AssetIOUOutstanding		NUMERIC(18,4)		'$.AssetIOUOutstanding'
		) 

			
	END
	
	;WITH IOURefNoList AS(
	SELECT smr.RowID, value AS IOURefNo FROM #sMapResult AS smr
	CROSS APPLY STRING_SPLIT(smr.IOURefNo, ',') AS ss),
	cteTmpIOUList AS (
		SELECT 
			iourl.RowID,
			eit.wRefNo,
			eit.wAgentCodeIn,
			eit.wFxRate,
			eit.wCurrCode,
			eit.wAmount,
			(eit.wAmount - eit.wTotSetAmt) AS wOutstanding,
			ISNULL(eit.wAmount, 0) * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scri.FxRate ELSE eit.wFxRate END, 1) AS AmountHKD,
			ISNULL((eit.wAmount - eit.wTotSetAmt), 0) * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scri.FxRate ELSE eit.wFxRate END, 1) AS OutstandingHKD,
			eit.wRateType,
			'Ref' AS RecType
		FROM RollsMary.dbo.eIOUTran eit
		INNER JOIN IOURefNoList iourl
			ON eit.wRefNo = iourl.IOURefNo
		LEFT JOIN #sCurrRate_IOU AS scri
		ON scri.CurrCode = eit.wCurrCode
		WHERE
			eit.wIOUType = 'CH'
			AND RIGHT(eit.wTranType, 1) = 'O'
		UNION ALL
		SELECT 
			smr.RowID,
			eit.wRefNo,
			eit.wAgentCodeIn,
			eit.wFxRate,
			eit.wCurrCode,
			eit.wAmount,
			(eit.wAmount - eit.wTotSetAmt) AS wOutstanding,
			ISNULL(eit.wAmount, 0) * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scri.FxRate ELSE eit.wFxRate END, 1) AS AmountHKD,
			ISNULL((eit.wAmount - eit.wTotSetAmt), 0) * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scri.FxRate ELSE eit.wFxRate END, 1) AS OutstandingHKD,
			eit.wRateType,
			'LoanAgent' AS RecType
		FROM RollsMary.dbo.eIOUTran eit		
		INNER join #sMapResult smr
		ON eit.wAgentCodeIn = smr.LoanAgentCodeIn
		LEFT JOIN #sCurrRate_IOU AS scri
		ON scri.CurrCode = eit.wCurrCode
		WHERE
			eit.wIOUType = 'CH'
			AND RIGHT(eit.wTranType, 1) = 'O'
	),
	cteIOUSum AS (
	SELECT ctl.RowID, SUM(ctl.AmountHKD) AS TtlAmount
	FROM cteTmpIOUList ctl
	GROUP BY ctl.RowID
	)

	SELECT smr.RowID,
           smr.ProjectName,
           smr.RecStatus,
           smr.IsFail,
           smr.AssetEstValue,
		   ISNULL(ctl.TtlAmount, 0) + smr.AssetIOUAmt AS TtlAmount,
		   CASE WHEN ISNULL(ctl.TtlAmount, 0) = 0 THEN 0 ELSE CASE WHEN ctl.TtlAmount - ISNULL(smr.ReturnAmtHKD, 0) < 0 THEN 0 ELSE ctl.TtlAmount - ISNULL(smr.ReturnAmtHKD, 0) END END + smr.AssetIOUOutstanding AS OutStanding,
		   --ISNULL(ctl.OutStanding, 0) AS OutStanding,
           --smr.IOURefNo,
           smr.TtlCurMthRcvAmt,
           smr.TtlCurMthRtnAmt,
           smr.TtlCurMthInterestAmt,
           smr.TtlIncomeAmt,
           smr.TtlRtnAmt,
           smr.TtlInterestAmt,
		   smr.TtlExpRcvAmt, 
		   smr.TtlExpRtnAmt, 
		   smr.TtlExpInterestAmt
		   FROM #sMapResult AS smr
		   LEFT JOIN cteIOUSum ctl
		   ON smr.RowID = ctl.RowID
		   ORDER BY smr.RecStatus , smr.UpdDT desc
	
		
	IF OBJECT_ID('tempdb..#sMapResult') IS NOT NULL
	DROP TABLE #sMapResult
	
	IF OBJECT_ID('tempdb..#sCurrRate_IOU') IS NOT NULL
	DROP TABLE #sCurrRate_IOU
	
END
GO
