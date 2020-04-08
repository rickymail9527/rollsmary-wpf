SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	信用監控管理
*/
CREATE PROCEDURE [test].[spqGetCreditControlLst] (
	/*
		exec test.spqGetCreditControlLst '1000010180','', 'N', '2015-10-07', '','', '','N','N',-2,'', '1911-01-01','N','N','N','N', '1000000001', 10, '',''
		exec dbo.spqGetCreditControlLst '','', 'N', '2014-04-22', '','', '','N','N',-2,'', '1911-01-01', '1000000001', 0, ''
		exec dbo.spqGetCreditControlLst '1000010180','', 'Y', '2014-04-23', '','', '','N','N',-999999,'', '1911-01-01', '1000000001', 0, ''
		exec dbo.spqGetCreditControlLst '','', 'Y', '2014-10-27', '','', '','N','N',-999999,'', '1911-01-01','Y','N','Y','N', '1000000001', 0, '',''
		exec dbo.spqGetCreditControlLst '','', 'N', '2015-05-01', '','', '','N','N',-2,'', '1911-01-01','N','N','N','N', '1000000001', 10, '',''

	*/
	@pAgentCodeIn AS varchar(18) = NULL,
	@pAgentCName AS NVARCHAR(30),
	@pShowSubLevel AS VARCHAR(1) = '', -- N = 單一 / Y = 包括下線 (顯示下線名)
	@pDate AS DATETIME = NULL,
	@pResponse AS NVARCHAR(20),
	@pStatus AS NVARCHAR(20),
	@pRemark AS NVARCHAR(100),
	@pBadDebt AS VARCHAR(1),
	@pFreeze AS VARCHAR(1),
	@pReturnDayRemind AS INT,
	@pShowAll AS VARCHAR(1), -- Y = Show All
	@pFollowDate AS DATETIME,
	@pNotHoldCommission AS VARCHAR(1) = 'N',
	@pDelay1_30Day AS VARCHAR(1) = 'Y',
	@pDelay31_60Day AS VARCHAR(1) = 'Y',
	@pDelayMore60Day AS VARCHAR(1) = 'Y',
	@pCageCodeIn AS VARCHAR(14),
	@pCompNo AS INT,
	@pLineGrp AS NVARCHAR(10),
	@pType AS VARCHAR(30)=''
	)
AS
BEGIN
	SET NOCOUNT ON

	CREATE TABLE #sCreditControlLst (
		--RowID  bigint,
		wSite VARCHAR(18),
		wAgentCodeIn varchar(14),
		wAgentCode NVARCHAR(20),
		wAgentCName NVARCHAR(30),
		wAgentCode_Display NVARCHAR(40),
		wUpAgentCodeIn varchar(14),
		wUpAgentCode_Display NVARCHAR(40),
		wUpAgentCName NVARCHAR(30),
		wGrpAgentCodeIn varchar(14),
		wGrpAgentCode NVARCHAR(20),
		wGrpAgentCName NVARCHAR(30),
		wGrpAgentCode_Display NVARCHAR(40),
		wGroupNo NVARCHAR(15),
		wLineGrp NVARCHAR(10),
		wOutstandingExpire NUMERIC(18, 4),
		wOutstandingNonExpire NUMERIC(18, 4),
		wLstOverDueDay INT,
		wLstIOUDateTime DATETIME,
		wSort1 NVARCHAR(20),
		wSort2 NVARCHAR(20),
		wSort3 NVARCHAR(20)
		);

	CREATE TABLE #sAfterRtnList (
		wTranType VARCHAR(5),
		wRefNo VARCHAR(15),
		wAgentCodeIn varchar(14),
		wAfterSettleAmt NUMERIC(18, 4) DEFAULT 0
		);

	CREATE TABLE #sAfterSpecicalRtnList (
		wTranType VARCHAR(5),
		wRefNo VARCHAR(15),
		wAgentCodeIn varchar(14),
		wAfterSettleAmt NUMERIC(18, 4) DEFAULT 0
		);

	--	Declare @MarkertLst TABLE
	--(
	--		RowID								BIGINT, --SortSeq
	--		wAgentSort							BIGINT,
	--		wAgentCodeIn						varchar(18), 
	--		wStdOutstandingExpire				NUMERIC(18,4), 
	--		wStdNonOutstandingExpire			NUMERIC(18,4),
	--		wStdOutstanding						NUMERIC(18,4), 
	--		wOperationOutstandingExpire			NUMERIC(18,4) , 
	--		wOperationNonOutstandingExpire		NUMERIC(18,4),
	--		wOperateOutstanding					NUMERIC(18,4),
	--		wForeignnOutstandingExpire			NUMERIC(18,4), 
	--		wForeignNonOutstandingExpire		NUMERIC(18,4),
	--		wForeignOutstanding					NUMERIC(18,4),
	--		wFreezeAmt							NUMERIC(18, 6),
	--		wGrpStdOutstandingExpire			NUMERIC(18,4), 
	--		wGrpStdNonOutstandingExpire			NUMERIC(18,4),
	--		wGrpOperationOutstandingExpire		NUMERIC(18,4) , 
	--		wGrpOperationNonOutstandingExpire	NUMERIC(18,4),
	--		wGrpForeignnOutstandingExpire		NUMERIC(18,4), 
	--		wGrpForeignNonOutstandingExpire		NUMERIC(18,4),
	--		wTtlOutStanding						NUMERIC(18,4),
	--		wPenalty							NUMERIC(18,4),
	--		wAgentCode							NVARCHAR(20) , 
	--		wAgentCName							NVARCHAR(30) , 
	--		wAgentCode_Display					NVARCHAR(40) , 
	--		wUpAgentCodeIn						varchar(18), 
	--		wUpAgentCName						NVARCHAR(30) , 
	--		wUpAgentCode_Display				NVARCHAR(40) , 
	--		wUpAgentCode_Show					NVARCHAR(70) ,
	--		wGrpAgentCodeIn						varchar(18), 
	--		wGrpAgentCode						NVARCHAR(20) , 
	--		wGrpAgentCName						NVARCHAR(30) , 
	--		wGrpAgentCode_Display				NVARCHAR(40) ,  
	--		wGrpAgentCode_Show					NVARCHAR(70) ,
	--		wCreateDate							DATETIME,
	--		wResponse							NVARCHAR(20), 
	--		wDelayCount							INT,
	--		wHoldCommission						NVARCHAR(1),
	--		wRemark								NVARCHAR(1000), 
	--		wStatus								NVARCHAR(20)COLLATE Chinese_Taiwan_Stroke_CI_AS ,
	--		wLstIOUDateTime						DATETIME,
	--		wLstOverDueDay						INT,
	--		wLstOverDueDayColor					NVARCHAR(5),
	--		wFollowDate							DATETIME,
	--		wtmpFollowDate						DATETIME,
	--		wtmpResponse						NVARCHAR(20), 
	--		wtmpDelayCount						INT,
	--		wtmpRemind							NVARCHAR(1000),
	--		wtmpPaymentMethod					NVARCHAR(1000),
	--		wtmpPaymentRemark					NVARCHAR(1000),
	--		wtmpRemark							NVARCHAR(1000), 
	--		wtmpStatus							NVARCHAR(20)COLLATE Chinese_Taiwan_Stroke_CI_AS ,
	--		wUpdByCName							NVARCHAR(10)COLLATE Chinese_Taiwan_Stroke_CI_AS ,
	--		wtmpCompNo							INT,
	--		wtmpCageCodeIn						NVARCHAR(20)COLLATE Chinese_Taiwan_Stroke_CI_AS ,
	--		wtmpwUserLineGrp					NVARCHAR(20)COLLATE Chinese_Taiwan_Stroke_CI_AS ,
	--		wtmpLocation						NVARCHAR(20),
	--		wMthInterestAmt						NUMERIC(18,4),
	--		wCapitalAmt							NUMERIC(18,4),
	--		wType								VARCHAR(30),
	--		wtmpType							VARCHAR(30)
	--);
	--Select * from @MarkertLst
	-- return

	CREATE TABLE #sTmpLevelList (
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wAgentLevel INT
		);

	---------------------------------------------------------------------
	DECLARE @sAgentCount INT,
		@sEndDateTime AS DATETIME
	DECLARE @sCurrentDate DATETIME,
		@sCutOffDate DATETIME,
		@sYearMth varchar(6)
	DECLARE @sDefaultMainCompNo INT

	SET @sCurrentDate = (CASE WHEN @pDate > CONVERT(DATE, GETDATE()) THEN CONVERT(DATE, GETDATE()) ELSE @pDate END)
	SET @sCutOffDate = @pDate;
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, '')

	DECLARE @sAgentLvl INT
	DECLARE @sDAgentLvl INT
	DECLARE @sGrpAgentLvl INT

	-- Get AgentLevel List
	SELECT @sYearMth = wYear + wMonth
	FROM mSettlePeriod
	WHERE wCompNo = @sDefaultMainCompNo
		AND convert(DATE, GETDATE()) BETWEEN wStartDate AND wEndDate

	----
	IF @pAgentCodeIn != ''
	BEGIN
		IF @pShowSubLevel = 'Y'
		BEGIN
			INSERT #sTmpLevelList
			SELECT vs.wAgentCodeIn,
				vs.wLvlAgentCodeIn,
				wAgentLevel
			FROM mAgentLevel vs
			WHERE (
					wEffectYearMth <= @sYearMth
					AND (
						wExpireYearMth = ''
						OR wExpireYearMth >= @sYearMth
						)
					)
				AND wLvlAgentCodeIn = @pAgentCodeIn
		END
		ELSE
		BEGIN
			INSERT #sTmpLevelList
			SELECT vs.wAgentCodeIn,
				vs.wLvlAgentCodeIn,
				wAgentLevel
			FROM mAgentLevel vs
			WHERE (
					wEffectYearMth <= @sYearMth
					AND (
						wExpireYearMth = ''
						OR wExpireYearMth >= @sYearMth
						)
					)
				AND wAgentCodeIn = @pAgentCodeIn
				AND wLvlAgentCodeIn = wAgentCodeIn
		END
	END
	ELSE
	BEGIN
		INSERT #sTmpLevelList
		SELECT vs.wAgentCodeIn,
			vs.wLvlAgentCodeIn,
			wAgentLevel
		FROM mAgentLevel vs
		WHERE (
				wEffectYearMth <= @sYearMth
				AND (
					wExpireYearMth = ''
					OR wExpireYearMth >= @sYearMth
					)
				)
			AND wLvlAgentCodeIn = wAgentCodeIn
	END

	IF @pAgentCodeIn = ''
	BEGIN
		SET @sAgentLvl = 4
		SET @sGrpAgentLvl = 3
	END
	ELSE
	BEGIN
		SELECT @sDAgentLvl = wAgentLevel
		FROM mAgent
		WHERE wAgentCodeIn = @pAgentCodeIn

		IF @sDAgentLvl = 1
			OR @sDAgentLvl = 2
			OR @sDAgentLvl = 3
		BEGIN
			SET @sAgentLvl = 4
			SET @sGrpAgentLvl = 3
		END
		ELSE
		BEGIN
			SET @sAgentLvl = @sDAgentLvl + 1
			SET @sGrpAgentLvl = @sDAgentLvl
		END
	END

	---Pently---------------------------------
	SELECT ip.wAgentCodeIn,
		sum(isnull(ip.wOutstandAmtHKD, 0)) AS wOutstandAmt
	INTO #stmpPently
	FROM vwIOUPenalty ip
	INNER JOIN #sTmpLevelList v
		ON v.wAgentCodeIn = ip.wAgentCodeIn
	LEFT JOIN eIOUTran i
		ON i.RowID = ip.wIOURid
	LEFT JOIN mCompany c
		ON c.wCompNo = i.wCompNo
	WHERE ip.wActionType = ''
		AND ip.wDisable_Current != 1
		AND ip.wDisable_Permanent != 1
		AND ip.wStatus = 'O'
	GROUP BY ip.wAgentCodeIn
	HAVING sum(isnull(ip.wOutstandamt, 0)) <> 0

	------------------------------------------
	---------------------------------------------------------------------
	-- Get Return IOU List after the cutoffDate
	INSERT INTO #sAfterRtnList
	SELECT replace(e.wTranType, 'R', 'O'),
		e.wRefNo,
		e.wAgentCodeIn,
		sum(e.wAmountHKD)
	FROM eIOUTran e
	INNER JOIN #sTmpLevelList v
		ON v.wAgentCodeIn = e.wAgentCodeIn
	WHERE
		--(wDate > @pDate or (wDate = @pDate and wShift > @pShift))
		Convert(DATE, e.wCurDateTime) > @pDate
		AND e.wTranType IN ('SR', 'IR', 'CIR')
		AND (
			@pAgentCodeIn = ''
			OR v.wLvlAgentCodeIn = @pAgentCodeIn
			)
	GROUP BY e.wTranType,
		e.wRefNo,
		e.wAgentCodeIn

	--
	INSERT INTO #sAfterSpecicalRtnList
	SELECT replace(e.wTranType, 'R', 'O'),
		e.wRefNo,
		e.wAgentCodeIn,
		sum(e.wAmountHKD)
	FROM eSpecialIOUTran e
	INNER JOIN #sTmpLevelList v
		ON v.wAgentCodeIn = e.wAgentCodeIn
	WHERE
		--(wDate > @pDate or (wDate = @pDate and wShift > @pShift))
		e.wType IN ('F', 'Y')
		AND Convert(DATE, e.wCheckOutDateTime) > @pDate
		AND e.wTranType IN ('SR', 'IR', 'CIR', 'TSR', 'CWR')
		AND (
			@pAgentCodeIn = ''
			OR v.wLvlAgentCodeIn = @pAgentCodeIn
			)
	GROUP BY e.wTranType,
		e.wRefNo,
		e.wAgentCodeIn

	---------------------------------------------------------------------
	INSERT #sCreditControlLst
	SELECT '' AS wSite,
		iou.wAgentCodeIn,
		ag.wAgentCode AS wAgentCode,
		ag.wCName AS wAgentCName,
		ag.wAgentCode_Display AS wAgentCode_Display,
		agu.wAgentCodeIn AS wUpAgentCodeIn,
		agu.wAgentCode_Display AS wUpAgentCode_Display,
		agu.wCName AS wUpAgentCName,
		agg.wAgentCodeIn AS wGrpAgentCodeIn,
		agg.wAgentCode AS wGrpAgentCode,
		agg.wCName AS wGrpAgentCName,
		agg.wAgentCode_Display AS wGrpAgentCode_Display,
		ag.wGroupNo,
		ag.wLineGrp,
		CASE WHEN (datediff(day, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate) + 1 - iou.wCreditDay) > 0 THEN (iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0)) + isnull(ir.wAfterSettleAmt, 0) ELSE 0 END AS wOutstandingExpire,
		CASE WHEN (datediff(day, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate) + 1 - iou.wCreditDay) > 0 THEN 0 ELSE (iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0)) + isnull(ir.wAfterSettleAmt, 0) END AS wOutstandingNonExpire,
		datediff(day, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate) + 1 - iou.wCreditDay AS wLstOverDueDay,
		ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) AS wLstIOUDateTime,
		agu.wSort1,
		agu.wSort2,
		agu.wSort3
	FROM eIOUTran iou
	INNER JOIN mAgent ag
		ON ag.wAgentCodeIn = iou.wAgentCodeIn
	LEFT JOIN #sAfterRtnList ir
		ON ir.wTranType = iou.wTranType
			AND ir.wRefNo = iou.wRefNo
			AND ir.wAgentCodeIn = iou.wAgentCodeIn
	--left  join mAgentLevel as ml on ml.wAgentCodeIn=ag.wAgentCodeIn and ml.wAgentLevel=ag.wAgentLevel-1
	LEFT JOIN mAgentLevel AS ml
		ON ml.wAgentCodeIn = ag.wAgentCodeIn
			AND (
				ml.wAgentLevel = @sAgentLvl
				OR (
					ml.wAgentCodeIn = ml.wLvlAgentCodeIn
					AND ml.wAgentLevel = @sGrpAgentLvl
					)
				)
	INNER JOIN mAgent agu
		ON agu.wAgentCodeIn = ml.wLvlAgentCodeIn
	INNER JOIN #sTmpLevelList AS v
		ON v.wAgentCodeIn = ag.wAgentCodeIn
	LEFT JOIN mAgentLevel AS mgl
		ON mgl.wAgentCodeIn = ag.wAgentCodeIn
			AND mgl.wAgentLevel = @sGrpAgentLvl
	INNER JOIN mAgent agg
		ON agg.wAgentCodeIn = mgl.wLvlAgentCodeIn
	WHERE (iou.wTranType IN ('IO', 'CIO', 'SO'))
		AND Convert(DATE, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) <= @pDate
		AND (
			(
				iou.wStatus = 'O'
				OR convert(DATE, iou.wLastSettleDate) > @pDate
				)
			OR (
				(
					@pShowAll = 'Y'
					OR @pFreeze = 'Y'
					)
				AND iou.wStatus = 'C'
				)
			)
		AND (
			(@pLineGrp = '')
			OR ag.wLineGrp = @pLineGrp
			)
		AND (
			mgl.wEffectYearMth <= @sYearMth
			AND (
				mgl.wExpireYearMth = ''
				OR mgl.wExpireYearMth >= @sYearMth
				)
			)
		AND (
			ml.wEffectYearMth <= @sYearMth
			AND (
				ml.wExpireYearMth = ''
				OR ml.wExpireYearMth >= @sYearMth
				)
			)
		AND (
			isnull(iou.wBadDebt, 'N') = @pBadDebt
			OR @pShowAll = 'Y'
			)
		AND datediff(day, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate) + 1 - iou.wCreditDay >= @pReturnDayRemind
	
	--Test

	select @pBadDebt
	select 	* from mAgentLevel AS mgl
		where mgl.wAgentCodeIn = @pAgentCodeIn
			AND mgl.wAgentLevel = @sGrpAgentLvl
	--select * from #sTmpLevelList 
	--select  @pReturnDayRemind, @sCutOffDate
	--Select * from #sCreditControlLst order by wAgentCodeIn
	--Select sum(wOutstandingExpire), sum(wOutstandingNonExpire) from #sCreditControlLst

	--eSpecialIOUTran
	INSERT #sCreditControlLst
	SELECT (CASE WHEN iou.wType = 'Y' THEN 'Operation' WHEN iou.wType = 'F' THEN 'Foregin' ELSE '' END) AS wSite,
		iou.wAgentCodeIn,
		ag.wAgentCode AS wAgentCode,
		ag.wCName AS wAgentCName,
		ag.wAgentCode_Display AS wAgentCode_Display,
		agu.wAgentCodeIn AS wUpAgentCodeIn,
		agu.wAgentCode_Display AS wUpAgentCode_Display,
		agu.wCName AS wUpAgentCName,
		agg.wAgentCodeIn AS wGrpAgentCodeIn,
		agg.wAgentCode AS wGrpAgentCode,
		agg.wCName AS wGrpAgentCName,
		agg.wAgentCode_Display AS wGrpAgentCode_Display,
		ag.wGroupNo,
		ag.wLineGrp,
		CASE WHEN (datediff(day, CONVERT(DATE, isnull(iou.wCheckOutDateTime, @pDate)), @sCutOffDate) + 1 - iou.wCreditDay) > 0 THEN (iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0)) + isnull(ir.wAfterSettleAmt, 0) ELSE 0 END AS wOutstandingExpire,
		CASE WHEN (datediff(day, CONVERT(DATE, isnull(iou.wCheckOutDateTime, @pDate)), @sCutOffDate) + 1 - iou.wCreditDay) > 0 THEN 0 ELSE (iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0)) + isnull(ir.wAfterSettleAmt, 0) END AS wOutstandingNonExpire,
		datediff(day, CONVERT(DATE, iou.wCurDateTime), @sCutOffDate) + 1 - iou.wCreditDay AS wLstOverDueDay,
		isnull(iou.wCheckOutDateTime, cast('1753-1-1' AS DATETIME)) AS wLstIOUDateTime,
		agu.wSort1,
		agu.wSort2,
		agu.wSort3
	FROM eSpecialIOUTran iou
	INNER JOIN mAgent ag
		ON ag.wAgentCodeIn = iou.wAgentCodeIn
	--left join  mAgentLevel as ml on ml.wAgentCodeIn=ag.wAgentCodeIn and ml.wAgentLevel=ag.wAgentLevel-1
	LEFT JOIN mAgentLevel AS ml
		ON ml.wAgentCodeIn = ag.wAgentCodeIn
			AND (
				ml.wAgentLevel = @sAgentLvl
				OR (
					ml.wAgentCodeIn = ml.wLvlAgentCodeIn
					AND ml.wAgentLevel = @sGrpAgentLvl
					)
				)
	LEFT JOIN #sAfterSpecicalRtnList ir
		ON ir.wTranType = iou.wTranType
			AND ir.wRefNo = iou.wRefNo
			AND ir.wAgentCodeIn = iou.wAgentCodeIn
	INNER JOIN mAgent agu
		ON agu.wAgentCodeIn = ml.wLvlAgentCodeIn
	INNER JOIN #sTmpLevelList AS v
		ON v.wAgentCodeIn = ag.wAgentCodeIn
	LEFT JOIN mAgentLevel AS mgl
		ON mgl.wAgentCodeIn = ag.wAgentCodeIn
			AND mgl.wAgentLevel = @sGrpAgentLvl
	INNER JOIN mAgent agg
		ON agg.wAgentCodeIn = mgl.wLvlAgentCodeIn
	WHERE iou.wType IN ('F', 'Y')
		AND (iou.wTranType IN ('IO', 'CIO', 'SO', 'TSO', 'CWO'))
		AND (Convert(DATE, isnull(iou.wCheckOutDateTime, @pDate)) <= @pDate)
		AND (
			(
				iou.wStatus = 'O'
				OR convert(DATE, iou.wLastSettleDate) > @pDate
				)
			OR (
				(
					@pShowAll = 'Y'
					OR @pFreeze = 'Y'
					)
				AND iou.wStatus = 'C'
				)
			)
		AND (
			(@pLineGrp = '')
			OR ag.wLineGrp = @pLineGrp
			)
		AND (
			mgl.wEffectYearMth <= @sYearMth
			AND (
				mgl.wExpireYearMth = ''
				OR mgl.wExpireYearMth >= @sYearMth
				)
			)
		AND (
			ml.wEffectYearMth <= @sYearMth
			AND (
				ml.wExpireYearMth = ''
				OR ml.wExpireYearMth >= @sYearMth
				)
			)
		AND (
			isnull(iou.wBadDebt, 'N') = @pBadDebt
			OR @pShowAll = 'Y'
			)
		AND datediff(day, CONVERT(DATE, isnull(iou.wCheckOutDateTime, @pDate)), @pDate) + 1 - iou.wCreditDay >= @pReturnDayRemind

	SELECT wSite,
		wAgentCodeIn,
		wAgentCode,
		wAgentCName,
		wAgentCode_Display,
		wUpAgentCodeIn,
		wUpAgentCode_Display,
		wUpAgentCName,
		wGrpAgentCodeIn,
		wGrpAgentCode,
		wGrpAgentCName,
		wGrpAgentCode_Display,
		wSort1,
		wSort2,
		wSort3,
		Sum(wOutstandingExpire) / 10000 AS wOutstandingExpire,
		Sum(wOutstandingNonExpire) / 10000 AS wOutstandingNonExpire,
		MAX(wLstOverDueDay) AS wLstOverDueDay,
		MAX(wLstIOUDateTime) AS wLstIOUDateTime
	INTO #stmpCreditControlLst
	FROM #sCreditControlLst
	GROUP BY wSite,
		wAgentCodeIn,
		wAgentCode,
		wAgentCName,
		wAgentCode_Display,
		wUpAgentCodeIn,
		wUpAgentCode_Display,
		wUpAgentCName,
		wGrpAgentCodeIn,
		wGrpAgentCode,
		wGrpAgentCName,
		wGrpAgentCode_Display,
		wSort1,
		wSort2,
		wSort3
		--SELECT * FROM #tmpMarketLst
		;

	WITH stmpCreditControl
	AS (
		SELECT ECC.*,
			ma.wCName AS wAgentName,
			ma.wAgentCode_Display
		FROM eCreditControl AS ECC
		INNER JOIN mAgent AS ma
			ON ECC.wAgentCodeIn = ma.wAgentCodeIn
		WHERE ecc.wCurDateTime = (
				SELECT max(wCurDateTime)
				FROM eCreditControl AS ect
				WHERE ect.wAgentCodeIn = ecc.wAgentCodeIn
					AND CONVERT(DATE, ect.wCurDateTime) <= @pDate
				GROUP BY ect.wAgentCodeIn
				)
			AND ecc.wCurDateTime = (
				SELECT max(wCurDateTime)
				FROM eCreditControl AS ect
				WHERE ect.wAgentCodeIn = ecc.wAgentCodeIn
					AND CONVERT(DATE, ect.wCurDateTime) <= @pDate
				GROUP BY ect.wAgentCodeIn
				)
		)
	SELECT tm.wAgentCodeIn,
		CASE WHEN tm.wSite = '' THEN tm.wOutstandingExpire ELSE 0 END AS wStdOutstandingExpire,
		CASE WHEN tm.wSite = '' THEN tm.wOutstandingNonExpire ELSE 0 END AS wStdNonOutstandingExpire,
		CASE WHEN tm.wSite = 'Operation' THEN tm.wOutstandingExpire ELSE 0 END AS wOperationOutstandingExpire,
		CASE WHEN tm.wSite = 'Operation' THEN tm.wOutstandingNonExpire ELSE 0 END AS wOperationNonOutstandingExpire,
		CASE WHEN tm.wSite = 'Foregin' THEN tm.wOutstandingExpire ELSE 0 END AS wForeignnOutstandingExpire,
		CASE WHEN tm.wSite = 'Foregin' THEN tm.wOutstandingNonExpire ELSE 0 END AS wForeignNonOutstandingExpire,
		tp.wOutstandAmt AS wPenaltyRtnAmount,
		tm.wAgentCode,
		tm.wAgentCName,
		tm.wAgentCode_Display,
		tm.wUpAgentCodeIn,
		tm.wUpAgentCode_Display,
		tm.wUpAgentCName,
		tm.wGrpAgentCodeIn,
		tm.wGrpAgentCode,
		tm.wGrpAgentCName,
		tm.wGrpAgentCode_Display,
		tcc.wCurDateTime AS wCreateDate,
		tcc.wRemind,
		tcc.wPaymentMethod,
		tcc.wPaymentRemark,
		tcc.wRemark,
		tcc.wStatus,
		tcc.wType,
		tcc.wResponse,
		tcc.wDelayCount,
		tcc.wFollowDate,
		tcc.wHoldCommission,
		tm.wSort1,
		tm.wSort2,
		tm.wSort3,
		uu.wCName AS wUpdByCName,
		(
			SELECT MAX(wLstOverDueDay)
			FROM #stmpCreditControlLst AS stmpA
			WHERE stmpA.wAgentCodeIn = tm.wAgentCodeIn
			GROUP BY wAgentCodeIn
			) AS wLstOverDueDay,
		(
			SELECT MAX(wLstIOUDateTime)
			FROM #stmpCreditControlLst AS stmpA
			WHERE stmpA.wAgentCodeIn = tm.wAgentCodeIn
			GROUP BY wAgentCodeIn
			) AS wLstIOUDateTime
	INTO #stmpCreditControlList
	FROM #stmpCreditControlLst AS tm
	LEFT JOIN stmpCreditControl AS tcc
		ON TM.wAgentCodeIn = TCC.wAgentCodeIn
	LEFT OUTER JOIN dbo.mUsr AS uu
		ON tcc.wCrtBy = uu.RowID
	LEFT JOIN #stmpPently AS tp
		ON tp.wAgentCodeIn = tm.wAgentCodeIn
			--------------------------
			--GrpUpAgent Total
			;

	WITH sgrpAgentTtl
	AS (
		SELECT wUpAgentCodeIn,
			Sum(wStdOutstandingExpire) AS wGrpStdOutstandingExpire,
			Sum(wStdNonOutstandingExpire) AS wGrpStdNonOutstandingExpire,
			Sum(wOperationOutstandingExpire) AS wGrpOperationOutstandingExpire,
			Sum(wOperationNonOutstandingExpire) AS wGrpOperationNonOutstandingExpire,
			Sum(wForeignnOutstandingExpire) AS wGrpForeignnOutstandingExpire,
			Sum(wForeignNonOutstandingExpire) AS wGrpForeignNonOutstandingExpire
		FROM #stmpCreditControlList
		WHERE (
				@pResponse = ''
				OR wResponse = @pResponse
				)
			AND (
				@pStatus = ''
				OR wStatus = @pStatus
				)
			AND (
				@pType = ''
				OR wType = @pType
				)
			AND (
				@pRemark = ''
				OR wRemark LIKE '%' + @pRemark + '%'
				)
			AND (
				@pFollowDate = '1911-01-01'
				OR CONVERT(DATE, wFollowDate) = @pFollowDate
				)
			AND (
				@pAgentCName = ''
				OR wAgentCName LIKE '%' + @pAgentCName + '%'
				)
		GROUP BY wUpAgentCodeIn
		HAVING (
				(
					@pShowAll = 'Y'
					OR @pFreeze = 'Y'
					)
				OR (
					Sum(wStdOutstandingExpire) != 0
					OR Sum(wOperationOutstandingExpire) != 0
					OR Sum(wForeignnOutstandingExpire) != 0
					OR Sum(wStdNonOutstandingExpire) != 0
					OR Sum(wOperationNonOutstandingExpire) != 0
					OR Sum(wForeignNonOutstandingExpire) != 0
					)
				)
		),
	cteFreeze
	AS (
		SELECT wIOUAgentCodeIn AS wAgentCodeIn,
			SUM(wFreezeAmtHKD - wSettleAmtHKD) AS wFreezeAmt
		FROM eCapitalTranFreezeDtl
		WHERE wFreezeAmt - wSettleAmt > 0
		GROUP BY wIOUAgentCodeIn
		),
	cteCredit
	AS (

	SELECT 
			ct.wAgentCodeIn,
        	SUM(CASE WHEN wCurrCode = 'HKD' THEN wCapitalAmt ELSE 0 END) + SUM(CASE WHEN wCurrCode <> 'HKD' THEN wForeignCapitalAmt * ct.wFxRate ELSE 0 END) AS wCapitalAmt,
			SUM(CASE WHEN wCurrCode = 'HKD' THEN wMthInterestAmt ELSE 0 END) AS wMthInterestAmt
        FROM 
        	eCreditTran ct WITH (NOLOCK)
        WHERE 
        	ct.wStatus='O'
		GROUP BY 
			ct.wAgentCodeIn
		)
	--------------------------
	SELECT
		--ROW_NUMBER() over( order by wGrpAgentCodeIn,wSort1,wSort2,wSort3,tcc.wAgentCodeIn) as RowID,
		ROW_NUMBER() OVER (
			ORDER BY wSort1,
				MAX(tcc.wLstOverDueDay)
			) AS RowID,
		ROW_NUMBER() OVER (
			ORDER BY wSort1,
				wSort2,
				wSort3
			) AS wAgentSort,
		tcc.wAgentCodeIn,
		Sum(tcc.wStdOutstandingExpire) AS wStdOutstandingExpire,
		Sum(tcc.wStdNonOutstandingExpire) AS wStdNonOutstandingExpire,
		Sum(tcc.wStdOutstandingExpire + tcc.wStdNonOutstandingExpire) AS wStdOutstanding,
		Sum(tcc.wOperationOutstandingExpire) AS wOperationOutstandingExpire,
		Sum(tcc.wOperationNonOutstandingExpire) AS wOperationNonOutstandingExpire,
		Sum(tcc.wOperationOutstandingExpire + tcc.wOperationNonOutstandingExpire) AS wOperateOutstanding,
		Sum(tcc.wForeignnOutstandingExpire) AS wForeignnOutstandingExpire,
		Sum(tcc.wForeignNonOutstandingExpire) AS wForeignNonOutstandingExpire,
		Sum(tcc.wForeignnOutstandingExpire + tcc.wForeignNonOutstandingExpire) AS wForeignOutstanding,
		MAX(isnull(cf.wFreezeAmt / 10000, 0)) AS wFreezeAmt,
		max(gat.wGrpStdOutstandingExpire) AS wGrpStdOutstandingExpire,
		max(gat.wGrpStdNonOutstandingExpire) AS wGrpStdNonOutstandingExpire,
		max(gat.wGrpOperationOutstandingExpire) AS wGrpOperationOutstandingExpire,
		max(gat.wGrpOperationNonOutstandingExpire) AS wGrpOperationNonOutstandingExpire,
		max(gat.wGrpForeignnOutstandingExpire) AS wGrpForeignnOutstandingExpire,
		max(gat.wGrpForeignNonOutstandingExpire) AS wGrpForeignNonOutstandingExpire,
		Sum(tcc.wStdOutstandingExpire) + Sum(wStdNonOutstandingExpire) + Sum(wOperationOutstandingExpire) + Sum(wOperationNonOutstandingExpire) + Sum(wForeignnOutstandingExpire) + Sum(wForeignNonOutstandingExpire) + isnull(wPenaltyRtnAmount / 10000, 0) AS wTtlOutStanding,
		tcc.wAgentCode,
		isnull(wPenaltyRtnAmount / 10000, 0) AS wPenalty,
		tcc.wAgentCName,
		tcc.wAgentCode_Display,
		tcc.wUpAgentCodeIn,
		tcc.wUpAgentCode_Display,
		tcc.wUpAgentCName,
		tcc.wUpAgentCode_Display + ' ' + wUpAgentCName AS wUpAgentCode_Show,
		tcc.wGrpAgentCodeIn,
		tcc.wGrpAgentCode,
		tcc.wGrpAgentCName,
		tcc.wGrpAgentCode_Display,
		tcc.wGrpAgentCode_Display + ' ' + wGrpAgentCName AS wGrpAgentCode_Show,
		tcc.wCreateDate,
		tcc.wRemark,
		tcc.wStatus,	
		MAX(tcc.wLstOverDueDay) AS wLstOverDueDay,
		CASE WHEN MAX(isnull(cf.wFreezeAmt / 10000, 0)) != 0 THEN 'YELL' ELSE CASE WHEN MAX(tcc.wLstOverDueDay) <= 30 THEN 'WHITE' WHEN MAX(tcc.wLstOverDueDay) >= 31
						AND MAX(tcc.wLstOverDueDay) <= 60 THEN 'BLUE' WHEN MAX(tcc.wLstOverDueDay) >= 61 THEN 'PINK' END END AS wLstOverDueDayColor,
		MAX(tcc.wLstIOUDateTime) AS wLstIOUDateTime,
		tcc.wResponse,
		tcc.wDelayCount,
		tcc.wFollowDate,
		tcc.wHoldCommission,
		tcc.wUpdByCName,
		'*' AS wtmpResponse,
		0 AS wtmpDelayCount,
		tcc.wPaymentMethod AS wtmpPaymentMethod,
		tcc.wPaymentRemark AS wtmpPaymentRemark,
		tcc.wRemind AS wtmpRemind,
		tcc.wRemark AS wtmpRemark,
		'*' AS wtmpStatus,
		NULL AS wtmpFollowDate,
		@pCompNo AS wtmpCompNo,
		@pCageCodeIn AS wtmpCageCodeIn,
		@pLineGrp AS wtmpwUserLineGrp,
		'' AS wtmpLocation,
		MAX(ISNULL(ab.wMthInterestAmt / 10000,0)) AS wMthInterestAmt,
		MAX(ISNULL(ab.wCapitalAmt / 10000,0)) AS wCapitalAmt,
		tcc.wType,
		'*' as wtmpType
	FROM #stmpCreditControlList tcc
	LEFT JOIN sgrpAgentTtl gat
		ON tcc.wUpAgentCodeIn = gat.wUpAgentCodeIn
	LEFT JOIN cteFreeze AS cf
		ON tcc.wAgentCodeIn = cf.wAgentCodeIn
	LEFT JOIN cteCredit AS ab
		ON tcc.wAgentCodeIn = ab.wAgentCodeIn
	WHERE (
			@pResponse = ''
			OR wResponse = @pResponse
			)
		AND (
			@pStatus = ''
			OR wStatus = @pStatus
			)
		AND (
			@pType = ''
			OR wType = @pType
			)
		AND (
			@pRemark = ''
			OR wRemark LIKE '%' + @pRemark + '%'
			)
		AND (
			@pFollowDate = '1911-01-01'
			OR CONVERT(DATE, wFollowDate) = @pFollowDate
			)
		AND (
			@pAgentCName = ''
			OR tcc.wAgentCName LIKE '%' + @pAgentCName + '%'
			)
		AND (
			@pShowAll = 'Y'
			OR (
				@pFreeze = 'N'
				OR cf.wAgentCodeIn IS NOT NULL
				)
			)
		--and 
		--	(@pHoldCommission = 'N' or wHoldCommission = @pHoldCommission)
		AND (
			@pNotHoldCommission = 'N'
			OR ISNULL(wHoldCommission, 'N') != 'Y'
			)
		AND (
			(
				@pDelay1_30Day = 'N'
				AND @pDelay31_60Day = 'N'
				AND @pDelayMore60Day = 'N'
				)
			OR (
				(
					@pDelay1_30Day = 'Y'
					AND tcc.wLstOverDueDay <= 30
					)
				OR (
					@pDelay31_60Day = 'Y'
					AND (
						tcc.wLstOverDueDay >= 31
						AND tcc.wLstOverDueDay <= 60
						)
					)
				OR (
					@pDelayMore60Day = 'Y'
					AND tcc.wLstOverDueDay >= 61
					)
				)
			)
	GROUP BY tcc.wAgentCodeIn,
		tcc.wAgentCode,
		cf.wFreezeAmt,
		tcc.wPenaltyRtnAmount,
		tcc.wAgentCName,
		tcc.wAgentCode_Display,
		tcc.wUpAgentCodeIn,
		tcc.wUpAgentCode_Display,
		tcc.wUpAgentCName,
		tcc.wGrpAgentCodeIn,
		tcc.wGrpAgentCode,
		tcc.wGrpAgentCName,
		tcc.wGrpAgentCode_Display,
		tcc.wCreateDate,
		tcc.wPaymentMethod,
		tcc.wPaymentRemark,
		tcc.wRemind,
		tcc.wRemark,
		tcc.wStatus,
		tcc.wType,
		tcc.wResponse,
		tcc.wDelayCount,
		tcc.wFollowDate,
		tcc.wHoldCommission,
		tcc.wUpdByCName,
		tcc.wSort1,
		tcc.wSort2,
		tcc.wSort3
	HAVING (
			(
				@pShowAll = 'Y'
				OR @pFreeze = 'Y'
				)
			OR (
				Sum(wStdOutstandingExpire) != 0
				OR Sum(wOperationOutstandingExpire) != 0
				OR Sum(wForeignnOutstandingExpire) != 0
				OR Sum(wStdNonOutstandingExpire) != 0
				OR Sum(wOperationNonOutstandingExpire) != 0
				OR Sum(wForeignNonOutstandingExpire) != 0
				)
			)
	--ORDER BY wGrpAgentCodeIn, 
	--		wSort1,
	--		wSort2,
	--		wSort3,
	--		wAgentCodeIn
	--Order by wAgentCodeIn
	ORDER BY wSort1,
		wLstOverDueDay

	IF OBJECT_ID('tempdb..#sCreditControlLst') IS NOT NULL
		DROP TABLE #sCreditControlLst

	IF OBJECT_ID('tempdb..#sAfterRtnList') IS NOT NULL
		DROP TABLE #sAfterRtnList

	IF OBJECT_ID('tempdb..#sAfterSpecicalRtnList') IS NOT NULL
		DROP TABLE #sAfterSpecicalRtnList

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
END



GO
