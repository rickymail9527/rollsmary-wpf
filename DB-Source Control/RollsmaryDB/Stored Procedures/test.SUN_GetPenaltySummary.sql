SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[SUN_GetPenaltySummary]
(
	/*	
	"
		exec apiGet.SUN_GetPenaltySummary '1000010180', 'HKD', 'A'
	*/
	@pAgentCodeIn	varchar(14),
	@pCurrCode		varchar(3)='',
	@pShowType		varchar(1)=''		-- 'A'= All, 'P'=Personal, 'S'=Sub-Agent
)
AS
BEGIN
	SET NOCOUNT ON;

	PRINT '#START:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
	--dbml
	
	--declare @sRtnLst as TABLE
	--( 
	--	wType_TT		VARCHAR(50),
	--	wType			varchar(15),
	--	wCurDateTime	datetime2(7),
	--	wAgentCodeIn	varchar(14),
	--	wBorrowerCName	nvarchar(30),
	--	wRefNo			varchar(30),
	--	wCurrCode_TT	VARCHAR(50),
	--	wCurrCode		varchar(3),
	--	wAmount			numeric(18,4),
	--	wPenaltyAmt		numeric(18,4)
	-- );
	--select * from  @sRtnLst
	--return
	
	
	CREATE table #sTranLst 
	(
		wType			varchar(15),
		wCurDateTime	datetime2(7),
		wAgentCodeIn	varchar(14),
		wBorrowerCName	nvarchar(30),
		wRefNo			varchar(30),
		wCurrCode		varchar(3),
		wAmount			numeric(18,4),
		wPenaltyAmt		numeric(18,4)
	)
	create table #subAgentCodeIn
	(
		wAgentCodeIn varchar(14),			-- Agent
		UNIQUE Clustered (wAgentCodeIn)
    )

	------------------------------------------------------------------------------------------------------------

	CREATE table #sBF_BackDayOutstanding
	(		
		wRefNo			varchar(30)
	)
	CREATE NONCLUSTERED INDEX IDX_BF_BackDayOutstanding ON #sBF_BackDayOutstanding (wRefNo)

	CREATE table #sBF_BackDayTotSetAmt
	(		
		wRefNo			varchar(30),
		wAmount			numeric(18,4)
	)
	CREATE NONCLUSTERED INDEX IDX_BF_BackDayTotSetAmt ON #sBF_BackDayTotSetAmt (wRefNo)

	CREATE TABLE #sBF_BackDayPenalty 
	(
		wIOURid bigint, 
		wRefNo  varchar(30),  
		wPenaltyAmt numeric(18, 4)
	)
	CREATE NONCLUSTERED INDEX IDX_BF_BackDayPenalty ON #sBF_BackDayPenalty (wRefNo)

	CREATE TABLE #sBF_BackDayPenaltyReturn
	(
		wIOURid bigint, 
		wRefNo  varchar(30),  
		wPenaltySettleAmt numeric(18, 4)
	)
	CREATE NONCLUSTERED INDEX IDX_BF_BackDayPenaltyReturn ON #sBF_BackDayPenaltyReturn (wRefNo)
	------------------------------------------

	CREATE table #sCurr_BackDayOutstanding
	(		
		wRefNo			varchar(30)
	)
	CREATE NONCLUSTERED INDEX IDX_Curr_BackDayOutstanding ON #sCurr_BackDayOutstanding (wRefNo)

	CREATE table #sCurr_BackDayTotSetAmt
	(		
		wRefNo			varchar(30),
		wAmount			numeric(18,4)
	)
	CREATE NONCLUSTERED INDEX IDX_Curr_BackDayTotSetAmt ON #sCurr_BackDayTotSetAmt (wRefNo)

	CREATE TABLE #sCurr_BackDayPenalty 
	(
		wIOURid bigint, 
		wRefNo  varchar(30),  
		wPenaltyAmt numeric(18, 4)
	)
	CREATE NONCLUSTERED INDEX IDX_Curr_BackDayPenalty ON #sCurr_BackDayPenalty (wRefNo)

	CREATE TABLE #sCurr_BackDayPenaltyReturn
	(
		wIOURid bigint, 
		wRefNo  varchar(30),  
		wPenaltySettleAmt numeric(18, 4)
	)
	CREATE NONCLUSTERED INDEX IDX_Curr_BackDayPenaltyReturn ON #sCurr_BackDayPenaltyReturn (wRefNo)

	---------------------------------------------------------------------------------------------------------------

	DECLARE @sAgentCodeIn VARCHAR(14)

	DECLARE @sYearMth VARCHAR(6)
	DECLARE @sStartDateTime DATETIME2(7)
	DECLARE @sEndDateTime DATETIME2(7)
	DECLARE @sPrevYearMth VARCHAR(6)
	DECLARE @sPrevDateTime DATETIME2(7)


	IF @@SERVERNAME = 'V2-DB01'
	BEGIN
		SET @sYearMth = '201406';
	END
	ELSE
	BEGIN
		SET @sYearMth =convert(varchar(6), dbo.fnUTC8Now(), 112)
	END

	SELECT @sAgentCodeIn = CASE WHEN wType = 'AGENT' THEN ma.wAgentCodeIn ELSE ma.wUpLvlAgentCodeIn END FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn

	SELECT @sStartDateTime = wStartDateTime,
	@sEndDateTime = wEndDateTime
	FROM mSettlePeriod m WITH (NOLOCK)
	INNER JOIN mCompany c WITH (NOLOCK)
		ON c.wCompNo = m.wCompNo
	WHERE m.wYear + m.wMonth = @sYearMth AND c.wMain = 1

	SET @sPrevYearMth = convert(VARCHAR(6), DATEADD(month, - 1, CONVERT(DATETIME, @sYearMth + '01', 112)), 112)

	SELECT @sPrevDateTime = wEndDateTime
	FROM mSettlePeriod m WITH (NOLOCK)
	INNER JOIN mCompany c WITH (NOLOCK)
		ON c.wCompNo = m.wCompNo
	WHERE m.wYear + m.wMonth = @sPrevYearMth AND c.wMain = 1

	---------------------------------------------------------------------------------------------------------------
	PRINT '#2:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
	IF @pShowType IN ('A', 'S')
	BEGIN
		-- 本月 /本月前
		INSERT INTO #subAgentCodeIn (wAgentCodeIn)
		SELECT wAgentCodein
		FROM dbo.mAgentLevel WITH (INDEX (PK_Agent) NOLOCK)
		WHERE wLvlAgentCodeIn = @pAgentCodeIn
			AND (
				(
					wExpireYearMth >= @sYearMth
					AND wEffectYearMth <= @sYearMth
					)
				OR isNull(wExpireYearMth, '') = ''
				)
			AND (
				@pShowType = 'A'
				OR (
					@pShowType = 'S'
					AND wAgentCodeIn != @pAgentCodeIn
					)
				)
		GROUP BY wAgentCodein
	END
	ELSE IF @pShowType = 'P' -- Agent Only
	BEGIN
		INSERT INTO #subAgentCodeIn (wAgentCodeIn)
		SELECT @pAgentCodeIn AS wAgentCodeIn
	END

	--SELECT * FROM #subAgentCodeIn
	PRINT '#3:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
	---------------------------------------------------------------------------------------------------------------

	SELECT * INTO #sIOUTran FROM dbo.eIOUTran eit WHERE 0=1
	CREATE NONCLUSTERED INDEX IDX_IOUTran ON #sIOUTran (wAgentCodeIn,wTranType,wCurDateTime,wStatus,wLastSettleDate)
	CREATE NONCLUSTERED INDEX IDX_IOUTran_RefNo ON #sIOUTran (wRefNo,wTranType,wCurrCode)

	SELECT * INTO #sSPIOUTran FROM dbo.eSpecialIOUTran eit WHERE 0=1
	CREATE NONCLUSTERED INDEX IDX_SPIOUTran ON #sSPIOUTran (wAgentCodeIn,wTranType,wCurDateTime,wCheckOutDateTime,wStatus,wLastSettleDate)
	CREATE NONCLUSTERED INDEX IDX_DPIOUTran_RefNo ON #sSPIOUTran (wRefNo,wTranType,wCurrCode)

	--Get IOU ---------------------------------------------------
	INSERT INTO #sIOUTran
	SELECT iou.*  
	FROM eIOUTran iou WITH (INDEX (eIOUTran_idx))
	INNER JOIN #subAgentCodeIn ag 
	ON iou.wAgentCodeIn = ag.wAgentCodeIn
		
	INSERT INTO #sSPIOUTran
	SELECT iou.* 
	FROM dbo.eSpecialIOUTran iou 
	INNER JOIN #subAgentCodeIn ag 
	ON iou.wAgentCodeIn = ag.wAgentCodeIn 
	
	--SELECT COUNT(*) FROM #sIOUTran
	--SELECT COUNT(*) FROM #sSPIOUTran
	PRINT '#4:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
	---------------------------------------------------------------------------------------------------------------

	SELECT * INTO #sIOUPenalty FROM dbo.eIOUPenalty eip WHERE 0=1
	CREATE NONCLUSTERED INDEX IDX_IOUPenalty ON #sIOUPenalty (wAgentCodeIn,wStatus,wPeriodCodeIn)

	INSERT INTO #sIOUPenalty
	SELECT ioup.* 
	FROM dbo.eIOUPenalty ioup 
	INNER JOIN #subAgentCodeIn ag 
	ON ioup.wAgentCodeIn = ag.wAgentCodeIn 
	PRINT '#5:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
	---------------------------------------------------------------------------------------------------------------

	INSERT INTO #sBF_BackDayOutstanding (wRefNo)
	SELECT iou.wRefNo
	FROM #sIOUTran iou WITH (INDEX (IDX_IOUTran))
	WHERE iou.wTranType IN ('SO', 'IO', 'CIO')
		AND iou.wCurDateTime <= @sPrevDateTime
		AND (iou.wStatus = 'O' OR (iou.wStatus = 'C' AND iou.wLastSettleDate >= @sPrevDateTime))
		AND (@pCurrCode = '' OR iou.wCurrCode = @pCurrCode)
	GROUP BY iou.wRefNo
	UNION ALL
	SELECT iou.wRefNo
	FROM #sSPIOUTran iou WITH (INDEX (IDX_SPIOUTran))
	WHERE iou.wTranType IN ('SO', 'IO', 'CIO')
		AND ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime) <= @sPrevDateTime
		AND (iou.wStatus = 'O' OR (iou.wStatus = 'C' AND iou.wLastSettleDate >= @sPrevDateTime))
		AND (@pCurrCode = '' OR iou.wCurrCode = @pCurrCode)
	GROUP BY iou.wRefNo

	--SELECT * FROM #sBF_BackDayOutstanding
	PRINT '#6:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
	---------------------------------------------------------------------------------------------

	INSERT INTO #sBF_BackDayTotSetAmt (wRefNo,wAmount)
	SELECT
		iou.wRefNo, SUM(wAmount) AS wAmount
	FROM #sIOUTran iou WITH (INDEX (IDX_IOUTran))
	WHERE iou.wTranType IN ('SR','IR','CIR')
		AND iou.wCurDateTime <=@sPrevDateTime	
		AND (@pCurrCode='' or iou.wCurrCode =@pCurrCode)	
    GROUP BY iou.wRefNo 
	UNION ALL
	SELECT
		iou.wRefNo, SUM(wAmount) AS wAmount
	FROM #sSPIOUTran iou WITH (INDEX (IDX_SPIOUTran))
	WHERE iou.wTranType IN ('SR','IR','CIR')
		AND ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime) <=@sPrevDateTime	
		AND (@pCurrCode='' or iou.wCurrCode =@pCurrCode)	
    GROUP BY iou.wRefNo 

	--SELECT * FROM #sBF_BackDayTotSetAmt
	PRINT '#7:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
	---------------------------------------------------------------------------------------------

	INSERT INTO #sBF_BackDayPenalty (wIOURid,wRefNo,wPenaltyAmt)
	SELECT iouP.wIOURid,
		iouP.wRefNo,
		SUM(ROUND(iouPD.wCurPenalty, 4)) AS wPenaltyAmt
	FROM #sIOUPenalty iouP WITH (INDEX (IDX_IOUPenalty) NOLOCK)
	INNER JOIN dbo.eIOUPenaltyDtl iouPD WITH (INDEX (PI_eIOUPenaltyDtl01) NOLOCK)
		ON iouP.RowID = iouPD.wPenaltyRID
			AND iouPD.wStatus = 'A'
	WHERE 
		iouP.wActionType = ''
		AND iouP.wMType IN ('IOU', 'Y', 'F')
		AND iouP.wDisable_Current = 0
		AND iouP.wDisable_Permanent = 0
		AND iouPD.wYearMth <= @sPrevYearMth
		AND iouP.wStatus = 'O'			
		AND (@pCurrCode = '' OR iouP.wCurrCode = @pCurrCode)
		AND iouPD.wStatus = 'A'
	GROUP BY iouP.wIOURid, iouP.wRefNo

	--SELECT * FROM #sBF_BackDayPenalty
	PRINT '#8:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
	---------------------------------------------------------------------------------------------

	INSERT INTO #sBF_BackDayPenaltyReturn (wIOURid,wRefNo,wPenaltySettleAmt)
	SELECT iouP.wIOURid,
		iouP.wRefNo,
		SUM(ROUND(iouPS.wAmount, 4)) AS wPenaltySettleAmt
	FROM #sIOUPenalty iouP WITH (INDEX (IDX_IOUPenalty) NOLOCK)
	INNER JOIN eioupenaltysettle iouPS WITH (NOLOCK)
		ON iouPS.wPenaltyRID = iouP.Rowid
	INNER JOIN dbo.mSettlePeriod m WITH (NOLOCK)
		ON m.wPeriodCodeIn = iouP.wPeriodCodeIn
	WHERE iouP.wAgentCodeIn IN (
			SELECT wAgentCodeIn
			FROM #subAgentCodeIn
			)
		AND iouPS.wType IN ('ADJ', 'ME')
		AND iouPS.wMType IN ('IOU', 'Y', 'F')
		AND iouP.wDisable_Current = 0
		AND iouP.wDisable_Permanent = 0
		AND iouP.wStatus = 'O'
		AND m.wYear + m.wMonth < @sYearMth
		AND (
			@pCurrCode = ''
			OR iouP.wCurrCode = @pCurrCode
			)
	GROUP BY iouP.wIOURid,
			iouP.wRefNo


	--SELECT * FROM #sBF_BackDayPenaltyReturn
	PRINT '#9:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
	---------------------------------------------------------------------------------------------

	;WITH cteRelatedRefNo_Source AS (
		SELECT wRefNo FROM #sBF_BackDayOutstanding	
		UNION
		SELECT wRefNo FROM #sBF_BackDayPenalty
	), cteRelatedRefNo AS (
		SELECT DISTINCT wRefNo FROM cteRelatedRefNo_Source
	)
  
	INSERT INTO #sTranLst (
		wType,
		wAgentCodeIn,
		wCurDateTime,
		wBorrowerCName,
		wRefNo,
		wCurrCode,
		wAmount,
		wPenaltyAmt
		)

	SELECT 'BF' AS wType,
		iou.wAgentCodeIn,
		iou.wCurDateTime,
		cust.wCustCName AS wBorrowerCName,
		iou.wRefNo,
		iou.wCurrCode,
		(iou.wAmount - ISNULL(bdIOU.wAmount, 0)) AS wAmount, -- 未歸還本金
		(ISNULL(iouP.wPenaltyAmt, 0) - ISNULL(iouPR.wPenaltySettleAmt, 0)) AS wPenaltyAmt -- 罰息
	FROM #sIOUTran iou WITH (INDEX (IDX_IOUTran_RefNo) NOLOCK)
	INNER JOIN cteRelatedRefNo crn WITH (NOLOCK)
		ON CRN.wRefNo = iou.wRefNo
	LEFT JOIN #sBF_BackDayPenalty iouP WITH (NOLOCK)
		ON iou.wRefNo = iouP.wRefNo
	LEFT JOIN #sBF_BackDayPenaltyReturn iouPR WITH (NOLOCK)
		ON iouP.wIOURid = iouPR.wIOURid
	LEFT JOIN #sBF_BackDayTotSetAmt bdIOU WITH (NOLOCK)
		ON iou.wRefNo = bdIOU.wRefNo
	LEFT JOIN dbo.mCustomer cust WITH (NOLOCK)
		ON cust.RowID = iou.wCustomerRid
	WHERE iou.wTranType IN ('SO', 'IO', 'CIO')
		AND
		(ISNULL(iouP.wPenaltyAmt, 0) - ISNULL(iouPR.wPenaltySettleAmt, 0)) > 0
		AND (
			@pCurrCode = ''
			OR iou.wCurrCode = @pCurrCode
			)

	UNION ALL

	SELECT 'BF' AS wType,
		iou.wAgentCodeIn,
		iou.wCurDateTime,
		cust.wCustCName AS wBorrowerCName,
		iou.wRefNo,
		iou.wCurrCode,
		(iou.wAmount - ISNULL(bdIOU.wAmount, 0)) AS wAmount, -- 未歸還本金
		(ISNULL(iouP.wPenaltyAmt, 0) - ISNULL(iouPR.wPenaltySettleAmt, 0)) AS wPenaltyAmt -- 罰息
	FROM #sSPIOUTran iou WITH (INDEX (IDX_DPIOUTran_RefNo) NOLOCK)
	INNER JOIN cteRelatedRefNo crn WITH (NOLOCK)
		ON CRN.wRefNo = iou.wRefNo
	LEFT JOIN #sBF_BackDayPenalty iouP WITH (NOLOCK)
		ON iou.wRefNo = iouP.wRefNo
	LEFT JOIN #sBF_BackDayPenaltyReturn iouPR WITH (NOLOCK)
		ON iouP.wIOURid = iouPR.wIOURid
	LEFT JOIN #sBF_BackDayTotSetAmt bdIOU WITH (NOLOCK)
		ON iou.wRefNo = bdIOU.wRefNo
	LEFT JOIN dbo.mCustomer cust WITH (NOLOCK)
		ON cust.RowID = iou.wCustomerRid
	WHERE iou.wTranType IN ('SO', 'IO', 'CIO')
		AND
		(ISNULL(iouP.wPenaltyAmt, 0) - ISNULL(iouPR.wPenaltySettleAmt, 0)) > 0
		AND (
			@pCurrCode = ''
			OR iou.wCurrCode = @pCurrCode
			)

	--SELECT * FROM #sTranLst
	PRINT '#10:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
	---------------------------------------------------------------------------------------------------------------

	INSERT INTO #sCurr_BackDayOutstanding (wRefNo)
	SELECT iou.wRefNo
	FROM #sIOUTran iou WITH (INDEX (IDX_IOUTran) NOLOCK)
	WHERE iou.wTranType IN ('SO', 'IO', 'CIO')
		AND iou.wCurDateTime BETWEEN @sStartDateTime AND @sEndDateTime
		AND (
			iou.wStatus = 'O'
			OR (
				iou.wStatus = 'C'
				AND iou.wLastSettleDate >= @sEndDateTime
				)
			)
		AND (
			@pCurrCode = ''
			OR iou.wCurrCode = @pCurrCode
			)
	GROUP BY iou.wRefNo

	UNION ALL

	SELECT iou.wRefNo
	FROM #sSPIOUTran iou WITH (INDEX (IDX_SPIOUTran) NOLOCK)
	WHERE iou.wTranType IN ('SO', 'IO', 'CIO')
		AND iou.wCurDateTime BETWEEN @sStartDateTime AND @sEndDateTime
		AND (
			iou.wStatus = 'O'
			OR (
				iou.wStatus = 'C'
				AND iou.wLastSettleDate >= @sEndDateTime
				)
			)
		AND (
			@pCurrCode = ''
			OR iou.wCurrCode = @pCurrCode
			)
	GROUP BY iou.wRefNo
      
	--SELECT * FROM #sCurr_BackDayOutstanding
	PRINT '#11:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
	---------------------------------------------------------------------------------------------

	INSERT INTO #sCurr_BackDayTotSetAmt (wRefNo,wAmount)
	SELECT iou.wRefNo,
		SUM(wAmount) AS wAmount
	FROM #sIOUTran iou WITH (INDEX (IDX_IOUTran) NOLOCK)
	WHERE iou.wTranType IN ('SR', 'IR', 'CIR')
		AND wCurDateTime BETWEEN '1900-01-01' AND @sEndDateTime
		AND (
			@pCurrCode = ''
			OR iou.wCurrCode = @pCurrCode
			)
	GROUP BY iou.wRefNo

	UNION ALL

	SELECT iou.wRefNo,
		SUM(wAmount) AS wAmount
	FROM #sSPIOUTran iou WITH (INDEX (IDX_SPIOUTran) NOLOCK)
	WHERE iou.wTranType IN ('SR', 'IR', 'CIR')
		AND wCurDateTime BETWEEN '1900-01-01' AND @sEndDateTime
		AND (
			@pCurrCode = ''
			OR iou.wCurrCode = @pCurrCode
			)
	GROUP BY iou.wRefNo

	--SELECT * FROM #sCurr_BackDayTotSetAmt
	PRINT '#12:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
	---------------------------------------------------------------------------------------------
	INSERT INTO #sCurr_BackDayPenalty (wIOURid,wRefNo,wPenaltyAmt)
	SELECT iouP.wIOURid,
		iouP.wRefNo,
		SUM(ROUND(iouPD.wCurPenalty, 4)) AS wPenaltyAmt
	FROM #sIOUPenalty iouP WITH (INDEX (IDX_IOUPenalty) NOLOCK)
	INNER JOIN dbo.eIOUPenaltyDtl iouPD WITH (INDEX (PI_eIOUPenaltyDtl02) NOLOCK)
		ON iouPD.wStatus = 'A'
			AND iouP.RowID = iouPD.wPenaltyRID
	WHERE iouP.wActionType = ''
		AND iouP.wMType IN ('IOU', 'Y', 'F')
		AND iouP.wDisable_Current = 0
		AND iouP.wDisable_Permanent = 0
		AND iouPD.wYearMth = @sYearMth
		AND (iouP.wStatus = 'O')
		AND (
			@pCurrCode = ''
			OR iouP.wCurrCode = @pCurrCode
			)
		AND iouPD.wStatus = 'A'
	GROUP BY iouP.wIOURid,
		iouP.wRefNo

	--SELECT * FROM #sCurr_BackDayPenalty
	PRINT '#13:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
	---------------------------------------------------------------------------------------------

	INSERT INTO #sCurr_BackDayPenaltyReturn (wIOURid,wRefNo,wPenaltySettleAmt)
	SELECT iouP.wIOURid,
		iouP.wRefNo,
		SUM(ROUND(iouPS.wAmount, 4)) AS wPenaltySettleAmt
	FROM #sIOUPenalty iouP WITH (INDEX (IDX_IOUPenalty) NOLOCK)
	INNER JOIN dbo.mSettlePeriod m WITH (INDEX (PK_Period) NOLOCK)
		ON m.wPeriodCodeIn = iouP.wPeriodCodeIn
	INNER JOIN eioupenaltysettle iouPS WITH (NOLOCK)
		ON iouPS.wPenaltyRID = iouP.Rowid
	WHERE iouPS.wType IN ('ADJ', 'ME')
		AND iouPS.wMType IN ('IOU', 'Y', 'F')
		AND iouP.wStatus = 'O'
		AND iouP.wDisable_Current = 0
		AND iouP.wDisable_Permanent = 0
		AND m.wYear + m.wMonth = @sYearMth
		AND (
			@pCurrCode = ''
			OR iouP.wCurrCode = @pCurrCode
			)
	GROUP BY iouP.wIOURid,
		iouP.wRefNo

	--SELECT * FROM #sCurr_BackDayPenaltyReturn
	PRINT '#14:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
	---------------------------------------------------------------------------------------------

	;with cteRelatedRefNo_Source AS (
        SELECT wRefNo FROM #sCurr_BackDayOutstanding
        UNION
        SELECT wRefNo FROM #sCurr_BackDayPenalty
    ), cteRelatedRefNo AS (
		SELECT DISTINCT wRefNo FROM cteRelatedRefNo_Source
	)
    
	INSERT INTO #sTranLst (wType,wAgentCodeIn,wCurDateTime,wBorrowerCName,wRefNo,wCurrCode,wAmount,wPenaltyAmt)
	SELECT 'CURRENT' AS wType,
		iou.wAgentCodeIn,
		iou.wCurDateTime,
		cust.wCustCName AS wBorrowerCName,
		iou.wRefNo,
		iou.wCurrCode,
		(iou.wAmount - ISNULL(bdIOU.wAmount, 0)) AS wAmount, -- 未歸還本金
		(ISNULL(iouP.wPenaltyAmt, 0) - ISNULL(iouPR.wPenaltySettleAmt, 0)) AS wPenaltyAmt -- 罰息
	FROM #sIOUTran iou WITH (INDEX (IDX_IOUTran_RefNo) NOLOCK)
	INNER JOIN cteRelatedRefNo crn WITH (NOLOCK)
		ON iou.wRefNo = crn.wRefNo
	LEFT JOIN #sCurr_BackDayPenalty iouP WITH (NOLOCK)
		ON iou.wRefNo = iouP.wRefNo
	LEFT JOIN #sCurr_BackDayPenaltyReturn iouPR WITH (NOLOCK)
		ON iouP.wIOURid = iouPR.wIOURid
	LEFT JOIN #sCurr_BackDayTotSetAmt bdIOU WITH (NOLOCK)
		ON iou.wRefNo = bdIOU.wRefNo
	LEFT JOIN dbo.mCustomer cust WITH (INDEX (PK_mCustomer) NOLOCK)
		ON cust.RowID = iou.wCustomerRid
	WHERE iou.wTranType IN ('SO', 'IO', 'CIO')
		AND (ISNULL(iouP.wPenaltyAmt, 0) - ISNULL(iouPR.wPenaltySettleAmt, 0)) > 0
		AND (
			@pCurrCode = ''
			OR iou.wCurrCode = @pCurrCode
			)
	UNION ALL
	SELECT 'CURRENT' AS wType,
		iou.wAgentCodeIn,
		iou.wCurDateTime,
		cust.wCustCName AS wBorrowerCName,
		iou.wRefNo,
		iou.wCurrCode,
		(iou.wAmount - ISNULL(bdIOU.wAmount, 0)) AS wAmount, -- 未歸還本金
		(ISNULL(iouP.wPenaltyAmt, 0) - ISNULL(iouPR.wPenaltySettleAmt, 0)) AS wPenaltyAmt -- 罰息
	FROM #sSPIOUTran iou WITH (INDEX (IDX_DPIOUTran_RefNo) NOLOCK)
	INNER JOIN cteRelatedRefNo crn WITH (NOLOCK)
		ON iou.wRefNo = crn.wRefNo
	LEFT JOIN #sCurr_BackDayPenalty iouP WITH (NOLOCK)
		ON iou.wRefNo = iouP.wRefNo
	LEFT JOIN #sCurr_BackDayPenaltyReturn iouPR WITH (NOLOCK)
		ON iouP.wIOURid = iouPR.wIOURid
	LEFT JOIN #sCurr_BackDayTotSetAmt bdIOU WITH (NOLOCK)
		ON iou.wRefNo = bdIOU.wRefNo
	LEFT JOIN dbo.mCustomer cust WITH (INDEX (PK_mCustomer) NOLOCK)
		ON cust.RowID = iou.wCustomerRid
	WHERE iou.wTranType IN ('SO', 'IO', 'CIO')
		AND (ISNULL(iouP.wPenaltyAmt, 0) - ISNULL(iouPR.wPenaltySettleAmt, 0)) > 0
		AND (
			@pCurrCode = ''
			OR iou.wCurrCode = @pCurrCode
			)

	--SELECT * FROM #sTranLst
	PRINT '#15:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
	---------------------------------------------------------------------------------------------------------------

	SELECT *,
		'TT_MARKER_TYPE' AS wType_TT,
		'TT_CURRENCY' AS wCurrCode_TT
	FROM #sTranLst
	ORDER BY wCurDateTime DESC,
		wType,
		wAgentCodeIn

	--SELECT wAgentCodeIn, wType, sum(wpenaltyamt)
	--FROM #sTranLst
	----ORDER BY wCurDateTime DESC,
	--Group by wAgentCodeIn, wType 
	--Order by wAgentCodeIn, wType
	PRINT '#END:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

	IF OBJECT_ID('tempdb..#sTranLst') IS NOT NULL
		DROP TABLE #sTranLst

	IF OBJECT_ID('tempdb..#subAgentCodeIn') IS NOT NULL
		DROP TABLE #subAgentCodeIn

	IF OBJECT_ID('tempdb..#sIOUTran') IS NOT NULL
		DROP TABLE #sIOUTran

	IF OBJECT_ID('tempdb..#sSPIOUTran') IS NOT NULL
		DROP TABLE #sSPIOUTran

	IF OBJECT_ID('tempdb..#sIOUPenalty') IS NOT NULL
		DROP TABLE #sIOUPenalty

	IF OBJECT_ID('tempdb..#sBF_BackDayOutstanding') IS NOT NULL
		DROP TABLE #sBF_BackDayOutstanding

	IF OBJECT_ID('tempdb..#sBF_BackDayTotSetAmt') IS NOT NULL
		DROP TABLE #sBF_BackDayTotSetAmt

	IF OBJECT_ID('tempdb..#sBF_BackDayPenalty') IS NOT NULL
		DROP TABLE #sBF_BackDayPenalty

	IF OBJECT_ID('tempdb..#sBF_BackDayPenaltyReturn') IS NOT NULL
		DROP TABLE #sBF_BackDayPenaltyReturn

	IF OBJECT_ID('tempdb..#sCurr_BackDayOutstanding') IS NOT NULL
		DROP TABLE #sCurr_BackDayOutstanding

	IF OBJECT_ID('tempdb..#sCurr_BackDayTotSetAmt') IS NOT NULL
		DROP TABLE #sCurr_BackDayTotSetAmt

	IF OBJECT_ID('tempdb..#sCurr_BackDayPenalty') IS NOT NULL
		DROP TABLE #sCurr_BackDayPenalty

	IF OBJECT_ID('tempdb..#sCurr_BackDayPenaltyReturn') IS NOT NULL
		DROP TABLE #sCurr_BackDayPenaltyReturn

END
GO
