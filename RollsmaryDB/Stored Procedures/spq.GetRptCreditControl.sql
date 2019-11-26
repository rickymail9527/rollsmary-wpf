SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptCreditControl] (
	/*	
		版面: 信用監控列表, 追數報表

		exec dbo.spqGetCreditControlReport '', '2014-01-17', 'Y','N','Y',-2,'', ''
		exec spq.GetRptCreditControl '', '2015-08-12', 'N','Y','N',-100,'Y','', ''
		exec spq.GetRptCreditControl '1000010180', '2015-07-17', 'N','N','N','100', 'N','',''
	*/
	@pAgentCodeIn varchar(14) = NULL,
	@pDate AS DATETIME = NULL,
	@pShowSubLevel AS VARCHAR(1) = '', -- N = 單一 / Y = 包括下線 (顯示下線名)
	@pBadDebt AS VARCHAR(1), --Y = Show BadDebt N = Not Show BadDebt
	@pFreeze AS VARCHAR(1),
	@pReturnDayRemind AS INT,
	@pNotHoldCommission AS VARCHAR(1) = 'N',
	@pShowAll AS VARCHAR(1), -- Y = Show All
	@pLineGrp nvarchar(10)
	)
AS
BEGIN
	SET NOCOUNT ON
	--DECLARE @sCreditControlList AS TABLE (
	CREATE TABLE #sCreditControlList (
		--RowID  bigint,
		wSite NVARCHAR(18),
		wAgentCodeIn varchar(14),
		wAgentCode NVARCHAR(20),
		wAgentCName NVARCHAR(50),
		wAgentCode_Display NVARCHAR(40),
		wUpAgentCodeIn varchar(14),
		wUpAgentCode NVARCHAR(20),
		wUpAgentCName NVARCHAR(30),
		wUpAgentCode_Display NVARCHAR(40),
		wGrpAgentCodeIn varchar(14),
		wGrpAgentCode NVARCHAR(20),
		wGrpAgentCName NVARCHAR(30),
		wGrpAgentCode_Display NVARCHAR(40),
		wGroupNo NVARCHAR(15),
		wLineGrp nvarchar(10),
		wOutstandingExpire NUMERIC(18, 4),
		wOutstandingNonExpire NUMERIC(18, 4),
		wPenalty NUMERIC(18, 4),
		wLstIOUDateTime DATETIME,
		wLstOverDueDay INT,
		wSort1 NVARCHAR(20),
		wSort2 NVARCHAR(20),
		wSort3 NVARCHAR(20)
		);

	--DECLARE @sAfterRtnList AS TABLE (
	CREATE TABLE #sAfterRtnList (
		wTranType varchar(5),
		wRefNo varchar(15),
		wAgentCodeIn varchar(14),
		wAfterSettleAmt NUMERIC(18, 4) DEFAULT 0
		);

	--DECLARE @sAfterSpecicalRtnList AS TABLE (
	CREATE TABLE #sAfterSpecicalRtnList (
		wTranType varchar(5),
		wRefNo varchar(15),
		wAgentCodeIn varchar(14),
		wAfterSettleAmt NUMERIC(18, 4) DEFAULT 0
		);

	--DECLARE @MarkertLst TABLE (
	--	wAgentSort BIGINT,
	--	wSort1 NVARCHAR(20),
	--	wUpAgentLstOverDueDay INT,	
	--	wAgentCodeIn varchar(14),
	--	wStdOutstandingExpire NUMERIC(18, 4),
	--	wStdNonOutstandingExpire NUMERIC(18, 4),
	--	wOperationOutstandingExpire NUMERIC(18, 4),
	--	wOperationNonOutstandingExpire NUMERIC(18, 4),
	--	wForeignnOutstandingExpire NUMERIC(18, 4),
	--	wForeignNonOutstandingExpire NUMERIC(18, 4),
	--	wForeignDetailOutstandingExpire NUMERIC(18, 4),
	--	wForeignDetailOutstandingNonExpire NUMERIC(18, 4),
	--	wFreezeAmt NUMERIC(18, 6),
	--	wPenalty NUMERIC(18, 4),
	--	wAgentCode NVARCHAR(20),
	--	wAgentCName NVARCHAR(50),
	--	wAgentCode_Display NVARCHAR(40),
	--	wUpAgentCodeIn varchar(14),
	--	wUpAgentCode NVARCHAR(20),
	--	wUpAgentCName NVARCHAR(30),
	--	wUpAgentCode_Display NVARCHAR(40),
	--	wGrpAgentCodeIn varchar(14),
	--	wGrpAgentCode NVARCHAR(20),
	--	wGrpAgentCName NVARCHAR(30),
	--	wGrpAgentCode_Display NVARCHAR(40),
	--	wCreateDate DATETIME,
	--	wResponse NVARCHAR(20),
	--	wRemark NVARCHAR(1000),
	--	wPaymentMethod NVARCHAR(1000),
	--	wPaymentRemark NVARCHAR(1000),
	--	wRemind NVARCHAR(1000),
	--	wStatus NVARCHAR(20),
	--	wDelayCount INT,
	--	wLstIOUDateTime DATETIME,
	--	wLstOverDueDay INT,
	--	wFollowDate DATETIME,
	--	wSite NVARCHAR(50)
	--	);
	--SELECT *
	--FROM @MarkertLst

	--DECLARE @sTmpGrpLevelList AS TABLE (
	CREATE TABLE #sTmpGrpLevelList (
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14)
		);

	--DECLARE @sTmpUpLevelList AS TABLE (
	CREATE TABLE #sTmpUpLevelList (
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14)
		);

	---------------------------------------------------------------------
	DECLARE @sAgentCount INT,
		@sEndDateTime AS DATETIME
	DECLARE @sCurrentDate DATETIME,
		@sCutOffDate DATETIME,
		@sYearMth varchar(6)
	DECLARE @sDefaultMainCompNo INT
	DECLARE @sDefaultMainCageCodeIn VARCHAR(14)
	DECLARE @sAgentLvl INT
	DECLARE @sDAgentLvl INT
	DECLARE @sGrpAgentLvl INT
	DECLARE @sCount INT = 0

	SET @sCurrentDate = (CASE WHEN @pDate > CONVERT(DATE, GETDATE()) THEN CONVERT(DATE, GETDATE()) ELSE @pDate END)
	SET @sCutOffDate = @pDate;
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, '')
	SELECT @sDefaultMainCageCodeIn = wCageCodeIn From mCage Where wCompNo = @sDefaultMainCageCodeIn And wCageCode='001'
	-- Get AgentLevel List
	SELECT @sYearMth = wYear + wMonth
	FROM mSettlePeriod
	WHERE wCompNo = @sDefaultMainCompNo And wCageCodeIn = @sDefaultMainCageCodeIn
		AND convert(DATE, GETDATE()) BETWEEN wStartDate AND wEndDate

	----
	IF @pAgentCodeIn != ''
	BEGIN
		DECLARE @IsShare VARCHAR(1) = 'N'

		SELECT @sDAgentLvl = wAgentLevel
		FROM mAgent
		WHERE wAgentCodeIn = @pAgentCodeIn

		IF @sDAgentLvl = 1
			OR @sDAgentLvl = 2
			OR @sDAgentLvl = 3
		BEGIN
			SET @sAgentLvl = 4
			SET @sGrpAgentLvl = 3
			SET @IsShare = 'Y'
		END
		ELSE
		BEGIN
			SET @sAgentLvl = @sDAgentLvl + 1
			SET @sGrpAgentLvl = @sDAgentLvl
		END

		IF @pShowSubLevel = 'Y'
		BEGIN
			INSERT #sTmpGrpLevelList
			SELECT mal.wAgentCodeIn,
				mal.wLvlAgentCodeIn
			FROM mAgentLevel mal
			WHERE mal.wAgentLevel = @sGrpAgentLvl
				AND (
					wEffectYearMth <= @sYearMth
					AND (
						wExpireYearMth = ''
						OR wExpireYearMth >= @sYearMth
						)
					)
				AND (
					mal.wLvlAgentCodeIn = @pAgentCodeIn
					OR (
						@IsShare = 'Y'
						AND mal.wLvlAgentCodeIn IN (
							SELECT mal2.wAgentCodeIn
							FROM mAgentLevel mal2
							WHERE (
									mal2.wEffectYearMth <= @sYearMth
									AND (
										mal2.wExpireYearMth = ''
										OR mal2.wExpireYearMth >= @sYearMth
										)
									)
								AND mal2.wLvlAgentCodeIn = @pAgentCodeIn
							)
						)
					)

			INSERT #sTmpUpLevelList
			SELECT mal.wAgentCodeIn,
				mal.wLvlAgentCodeIn
			FROM mAgentLevel mal
			WHERE (
					mal.wAgentLevel = @sAgentLvl
					OR (
						mal.wLvlAgentCodeIn = mal.wAgentCodeIn
						AND mal.wAgentLevel = @sAgentLvl - 1
						)
					)
				AND (
					wEffectYearMth <= @sYearMth
					AND (
						wExpireYearMth = ''
						OR wExpireYearMth >= @sYearMth
						)
					)
				AND mal.wLvlAgentCodeIn IN (
					SELECT wAgentCodeIn
					FROM #sTmpGrpLevelList
					)

			SELECT @sCount = COUNT(*)
			FROM mAgentLevel mal
			WHERE mal.wIsShareGrp = 'Y'
				AND mal.wShareLevel = '2'
				AND (wExpireYearMth = '')
				AND mal.wGroupHasCapital = 1
				AND mal.wAgentCodeIn = @pAgentCodeIn

			IF @sCount = 0
			BEGIN
				--Del 是在股東組中但屬於二線股東的Agent
				DELETE tmp
				FROM #sTmpUpLevelList tmp
				INNER JOIN mAgentLevel mal
					ON tmp.wAgentCodeIn = mal.wAgentCodeIn
				WHERE mal.wIsShareGrp = 'Y'
					AND mal.wShareLevel = '2'
					AND (
						wEffectYearMth <= @sYearMth
						AND (
							wExpireYearMth = ''
							OR wExpireYearMth >= @sYearMth
							)
						)
					AND mal.wGroupHasCapital = 1

				--Del 是在股東組中但屬於二線股東的Agent
				DELETE tmp
				FROM #sTmpGrpLevelList tmp
				INNER JOIN mAgentLevel mal
					ON tmp.wAgentCodeIn = mal.wAgentCodeIn
				WHERE mal.wIsShareGrp = 'Y'
					AND mal.wShareLevel = '2'
					AND (
						wEffectYearMth <= @sYearMth
						AND (
							wExpireYearMth = ''
							OR wExpireYearMth >= @sYearMth
							)
						)
					AND mal.wGroupHasCapital = 1
			END
		END
		ELSE
		BEGIN
			INSERT #sTmpUpLevelList
			SELECT mal.wAgentCodeIn,
				mal.wLvlAgentCodeIn
			FROM mAgentLevel mal
			WHERE (
					mal.wAgentLevel = @sAgentLvl
					OR (
						mal.wLvlAgentCodeIn = mal.wAgentCodeIn
						AND mal.wAgentLevel = @sAgentLvl - 1
						)
					)
				AND (
					wEffectYearMth <= @sYearMth
					AND (
						wExpireYearMth = ''
						OR wExpireYearMth >= @sYearMth
						)
					)
				AND wAgentCodeIn = @pAgentCodeIn
				AND wLvlAgentCodeIn = wAgentCodeIn

			INSERT #sTmpGrpLevelList
			SELECT mal.wAgentCodeIn,
				mal.wLvlAgentCodeIn
			FROM mAgentLevel mal
			WHERE mal.wAgentLevel = @sGrpAgentLvl
				AND (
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
		SET @sAgentLvl = 4
		SET @sGrpAgentLvl = 3

		INSERT #sTmpUpLevelList
		SELECT mal.wAgentCodeIn,
			mal.wLvlAgentCodeIn
		FROM mAgentLevel mal
		WHERE (
				mal.wAgentLevel = @sAgentLvl
				OR (
					mal.wLvlAgentCodeIn = mal.wAgentCodeIn
					AND mal.wAgentLevel = @sAgentLvl - 1
					)
				)
			AND (
				wEffectYearMth <= @sYearMth
				AND (
					wExpireYearMth = ''
					OR wExpireYearMth >= @sYearMth
					)
				)

		--Del 是在股東組中但屬於二線股東的Agent
		DELETE tmp
		FROM #sTmpUpLevelList tmp
		INNER JOIN mAgentLevel mal
			ON tmp.wAgentCodeIn = mal.wAgentCodeIn
		WHERE mal.wIsShareGrp = 'Y'
			AND mal.wShareLevel = '2'
			AND (
				wEffectYearMth <= @sYearMth
				AND (
					wExpireYearMth = ''
					OR wExpireYearMth >= @sYearMth
					)
				)
			AND mal.wGroupHasCapital = 1

		--INSERT 二線股東到股東組
		INSERT #sTmpUpLevelList
		SELECT mal.wAgentCodeIn,
			mal.wLvlAgentCodeIn
		FROM dbo.mAgentLevel mal
		INNER JOIN (
			SELECT mal.wAgentCodeIn,
				mal.wAgentLevel
			FROM mAgentLevel mal
			WHERE mal.wIsShareGrp = 'Y'
				AND mal.wShareLevel = '2'
				AND (
					wEffectYearMth <= @sYearMth
					AND (
						wExpireYearMth = ''
						OR wExpireYearMth >= @sYearMth
						)
					)
				AND mal.wGroupHasCapital = 1
			) am
			ON mal.wAgentLevel = am.wAgentLevel + 1
				AND mal.wLvlAgentCodeIn = am.wAgentCodeIn
				AND (
					wEffectYearMth <= @sYearMth
					AND (
						wExpireYearMth = ''
						OR wExpireYearMth >= @sYearMth
						)
					)

		INSERT #sTmpGrpLevelList
		SELECT mal.wAgentCodeIn,
			mal.wLvlAgentCodeIn
		FROM mAgentLevel mal
		WHERE mal.wAgentLevel = @sGrpAgentLvl
			AND (
				wEffectYearMth <= @sYearMth
				AND (
					wExpireYearMth = ''
					OR wExpireYearMth >= @sYearMth
					)
				)

		--Del 是在股東組中但屬於二線股東的Agent
		DELETE tmp
		FROM #sTmpGrpLevelList tmp
		INNER JOIN mAgentLevel mal
			ON tmp.wAgentCodeIn = mal.wAgentCodeIn
		WHERE mal.wIsShareGrp = 'Y'
			AND mal.wShareLevel = '2'
			AND (
				wEffectYearMth <= @sYearMth
				AND (
					wExpireYearMth = ''
					OR wExpireYearMth >= @sYearMth
					)
				)
			AND mal.wGroupHasCapital = 1

		--INSERT 二線股東到股東組
		INSERT #sTmpGrpLevelList
		SELECT mal.wAgentCodeIn,
			mal.wLvlAgentCodeIn
		FROM dbo.mAgentLevel mal
		WHERE mal.wIsShareGrp = 'Y'
			AND mal.wShareLevel = '2'
			AND (
				wEffectYearMth <= @sYearMth
				AND (
					wExpireYearMth = ''
					OR wExpireYearMth >= @sYearMth
					)
				)
			AND mal.wGroupHasCapital = 1
	END

	---------------------------------------------------------------------
	-- Get Return IOU List after the cutoffDate

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDate)

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchIOUTran VARCHAR(1);

		SET @sTable = 'eIOUTran';
		SET @sDateTime = @pDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchIOUTran OUTPUT;	--varchar(1)

	;WITH cteAllIOUTran AS (
		  SELECT wTranType, wRefNo, wAgentCodeIn, wAmountHKD, wCurDateTime FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wTranType, wRefNo, wAgentCodeIn, wAmountHKD, wCurDateTime FROM arch.vwIOUTran AS vit WHERE @sUseArchIOUTran = 'Y'
	)
	INSERT INTO #sAfterRtnList
	SELECT replace(e.wTranType, 'R', 'O'),
		e.wRefNo,
		e.wAgentCodeIn,
		sum(e.wAmountHKD)
	FROM cteAllIOUTran e
	INNER JOIN #sTmpGrpLevelList v
		ON v.wAgentCodeIn = e.wAgentCodeIn
	WHERE
		--(wDate > @pDate or (wDate = @pDate and wShift > @pShift))
		Convert(DATE, e.wCurDateTime) > @pDate
		AND e.wTranType IN ('SR', 'IR', 'CIR','PR')
		AND (
			@pAgentCodeIn = ''
			OR v.wLvlAgentCodeIn = @pAgentCodeIn
			)
	GROUP BY e.wTranType,
		e.wRefNo,
		e.wAgentCodeIn

	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wTranType, wRefNo, wAgentCodeIn, wAmountHKD, wType, wCurDateTime FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wTranType, wRefNo, wAgentCodeIn, wAmountHKD, wType, wCurDateTime FROM arch.vwSpecialIOUTran AS vsit
	)
	INSERT INTO #sAfterSpecicalRtnList
	SELECT replace(e.wTranType, 'R', 'O'),
		e.wRefNo,
		e.wAgentCodeIn,
		sum(e.wAmountHKD)
	FROM cteAllSpecialIOUTran e
	INNER JOIN #sTmpGrpLevelList v
		ON v.wAgentCodeIn = e.wAgentCodeIn
	WHERE
		--(wDate > @pDate or (wDate = @pDate and wShift > @pShift))
		e.wType IN ('F', 'Y')
		AND Convert(DATE, e.wCurDateTime) > @pDate
		AND e.wTranType IN ('SR', 'IR', 'CIR', 'TSR', 'CWR')
		AND (
			@pAgentCodeIn = ''
			OR v.wLvlAgentCodeIn = @pAgentCodeIn
			)
	GROUP BY e.wTranType,
		e.wRefNo,
		e.wAgentCodeIn;

	---------------------------------------------------------------------
	---------------------------------------------------------------------
	---Pently---------------------------------
	WITH cteAllIOUTran AS (
		  SELECT RowID, wCompNo, wCageCodeIn FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wCompNo, wCageCodeIn FROM arch.vwIOUTran AS vit
	)
	SELECT ip.wAgentCodeIn,
		sum(isnull(ip.wOutstandAmtHKD, 0)) AS wOutstandAmt
	INTO #tmpPently
	FROM vwIOUPenalty ip
	INNER JOIN #sTmpGrpLevelList v
		ON v.wAgentCodeIn = ip.wAgentCodeIn
	LEFT JOIN cteAllIOUTran i
		ON i.RowID = ip.wIOURid
	LEFT JOIN mCompany c
		ON c.wCompNo = i.wCompNo
	LEFT JOIN mCage cg
		ON cg.wCageCodeIn = i.wCageCodeIn
	WHERE ip.wActionType = ''
		AND ip.wDisable_Current != 1
		AND ip.wDisable_Permanent != 1
		--And (@pOutStandOnly = 'N' Or (@pOutStandOnly = 'Y' And ip.wStatus = 'O'))
		--And (@pIOURid=0 or (@pIOURid != 0 And ip.wIOURid = @pIOURid))
		AND ip.wStatus = 'O'
	GROUP BY ip.wAgentCodeIn
	HAVING sum(isnull(ip.wOutstandamt, 0)) <> 0;

	------------------------------------------
	WITH cteAllIOUTran AS (
		  SELECT wAgentCodeIn, wCheckOutDateTime, wCurDateTime, wCreditDay, wAmountHKD, wTotSetAmtHKD, wPenaltyRtnAmount,
		  wTranType, wRefNo, wStatus, wLastSettleDate, wBadDebt FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wAgentCodeIn, wCheckOutDateTime, wCurDateTime, wCreditDay, wAmountHKD, wTotSetAmtHKD, wPenaltyRtnAmount,
		  wTranType, wRefNo, wStatus, wLastSettleDate, wBadDebt FROM arch.vwIOUTran AS vit WHERE @sUseArchIOUTran = 'Y'
	)
	INSERT #sCreditControlList
	SELECT '' AS wSite,
		iou.wAgentCodeIn,
		ag.wAgentCode AS wAgentCode,
		ag.wCName AS wAgentCName,
		ag.wAgentCode_Display AS wAgentCode_Display,
		agu.wAgentCodeIn AS wUpAgentCodeIn,
		agu.wAgentCode AS wUpAgentCode,
		agu.wCName AS wUpAgentCName,
		agu.wAgentCode_Display AS wUpAgentCode_Display,
		agg.wAgentCodeIn AS wGrpAgentCodeIn,
		agg.wAgentCode AS wGrpAgentCode,
		agg.wCName AS wGrpAgentCName,
		agg.wAgentCode_Display AS wGrpAgentCode_Display,
		ag.wGroupNo,
		ag.wLineGrp,
		CASE WHEN (datediff(day, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate) + 1 - iou.wCreditDay) > 0 THEN (iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0)) + isnull(ir.wAfterSettleAmt, 0) ELSE 0 END AS wOutstandingExpire,
		CASE WHEN (datediff(day, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate) + 1 - iou.wCreditDay) > 0 THEN 0 ELSE (iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0)) + isnull(ir.wAfterSettleAmt, 0) END AS wOutstandingNonExpire,
		iou.wPenaltyRtnAmount,
		iou.wCurDateTime AS wLstIOUDateTime,
		datediff(day, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate) + 1 - iou.wCreditDay AS wLstOverDueDay,
		agu.wSort1,
		agu.wSort2,
		agu.wSort3
	FROM cteAllIOUTran iou
	INNER JOIN mAgent ag
		ON ag.wAgentCodeIn = iou.wAgentCodeIn
	LEFT JOIN #sAfterRtnList ir
		ON ir.wTranType = iou.wTranType
			AND ir.wRefNo = iou.wRefNo
			AND ir.wAgentCodeIn = iou.wAgentCodeIn
	LEFT JOIN #sTmpUpLevelList stull
		ON stull.wAgentCodeIn = ag.wAgentCodeIn
	--OR ml.wAgentCodeIn = ml.wLvlAgentCodeIn
	INNER JOIN mAgent agu
		ON agu.wAgentCodeIn = stull.wLvlAgentCodeIn
	LEFT JOIN #sTmpGrpLevelList stgll
		ON stgll.wAgentCodeIn = ag.wAgentCodeIn
	INNER JOIN mAgent agg
		ON agg.wAgentCodeIn = stgll.wLvlAgentCodeIn
	WHERE (iou.wTranType IN ('IO', 'CIO', 'SO','PO'))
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
			isnull(iou.wBadDebt, 'N') = @pBadDebt
			OR @pShowAll = 'Y'
			)

	--AND datediff(day, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate) + 1 - iou.wCreditDay >= @pReturnDayRemind
	--eSpecialIOUTran
	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wAgentCodeIn, wType, wCheckOutDateTime, wCreditDay, wAmountHKD, wPenaltyRtnAmount, wCurDateTime, wTranType,
		wRefNo, wStatus, wLastSettleDate, wBadDebt, wTotSetAmt
		FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wAgentCodeIn, wType, wCheckOutDateTime, wCreditDay, wAmountHKD, wPenaltyRtnAmount, wCurDateTime, wTranType,
		wRefNo, wStatus, wLastSettleDate, wBadDebt, wTotSetAmt 
		FROM arch.vwSpecialIOUTran AS vsit
	)
	INSERT #sCreditControlList
	SELECT (CASE WHEN iou.wType = 'Y' THEN 'Operation' WHEN iou.wType = 'F' THEN 'Foreign' ELSE '' END) AS wSite,
		iou.wAgentCodeIn,
		ag.wAgentCode AS wAgentCode,
		ag.wCName AS wAgentCName,
		ag.wAgentCode_Display AS wAgentCode_Display,
		agu.wAgentCodeIn AS wUpAgentCodeIn,
		agu.wAgentCode AS wUpAgentCode,
		agu.wCName AS wUpAgentCName,
		agu.wAgentCode_Display AS wUpAgentCode_Display,
		agg.wAgentCodeIn AS wGrpAgentCodeIn,
		agg.wAgentCode AS wGrpAgentCode,
		agg.wCName AS wGrpAgentCName,
		agg.wAgentCode_Display AS wGrpAgentCode_Display,
		ag.wGroupNo,
		ag.wLineGrp,
		CASE WHEN (datediff(day, CONVERT(DATE, iou.wCheckOutDateTime), @sCutOffDate) + 1 - iou.wCreditDay) > 0 THEN (iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0)) + isnull(ir.wAfterSettleAmt, 0) ELSE 0 END AS wOutstandingExpire,
		CASE WHEN (datediff(day, CONVERT(DATE, iou.wCheckOutDateTime), @sCutOffDate) + 1 - iou.wCreditDay) > 0 THEN 0 ELSE (iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0)) + isnull(ir.wAfterSettleAmt, 0) END AS wOutstandingNonExpire,
		iou.wPenaltyRtnAmount,
		iou.wCurDateTime AS wLstIOUDateTime,
		datediff(day, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate) + 1 - iou.wCreditDay AS wLstOverDueDay,
		agu.wSort1,
		agu.wSort2,
		agu.wSort3
	FROM cteAllSpecialIOUTran iou
	INNER JOIN mAgent ag
		ON ag.wAgentCodeIn = iou.wAgentCodeIn
	LEFT JOIN #sTmpUpLevelList stull
		ON stull.wAgentCodeIn = ag.wAgentCodeIn
	--OR ml.wAgentCodeIn = ml.wLvlAgentCodeIn
	LEFT JOIN #sAfterSpecicalRtnList ir
		ON ir.wTranType = iou.wTranType
			AND ir.wRefNo = iou.wRefNo
			AND ir.wAgentCodeIn = iou.wAgentCodeIn
	INNER JOIN mAgent agu
		ON agu.wAgentCodeIn = stull.wLvlAgentCodeIn
	LEFT JOIN #sTmpGrpLevelList stgll
		ON stgll.wAgentCodeIn = ag.wAgentCodeIn
	INNER JOIN mAgent agg
		ON agg.wAgentCodeIn = stgll.wLvlAgentCodeIn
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
			isnull(iou.wBadDebt, 'N') = @pBadDebt
			OR @pShowAll = 'Y'
			)
		--AND datediff(day, CONVERT(DATE, isnull(iou.wCheckOutDateTime, @pDate)), @pDate) + 1 - iou.wCreditDay >= @pReturnDayRemind
		------------------------------------------
		--Credit Detail(Foreign)
		;

	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wAgentCodeIn, wSite, wCheckOutDateTime, wCreditDay, wAmountHKD, wTotSetAmt, wTranType, wRefNo, wType,
		wStatus, wLastSettleDate, wBadDebt
		FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wAgentCodeIn, wSite, wCheckOutDateTime, wCreditDay, wAmountHKD, wTotSetAmt, wTranType, wRefNo, wType,
		wStatus, wLastSettleDate, wBadDebt 
		FROM arch.vwSpecialIOUTran AS vsit
	), stmpForeignDetail
	AS (
		SELECT iou.wAgentCodeIn,
			iou.wSite,
			CASE WHEN (datediff(day, CONVERT(DATE, iou.wCheckOutDateTime), @sCutOffDate) + 1 - iou.wCreditDay) > 0 THEN ((iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0)) + isnull(ir.wAfterSettleAmt, 0)) / 10000 ELSE 0 END AS wForeignDetailOutstandingExpire,
			CASE WHEN (datediff(day, CONVERT(DATE, iou.wCheckOutDateTime), @sCutOffDate) + 1 - iou.wCreditDay) > 0 THEN 0 ELSE ((iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0)) + isnull(ir.wAfterSettleAmt, 0)) / 10000 END AS wForeignDetailOutstandingNonExpire
		FROM cteAllSpecialIOUTran iou
		INNER JOIN mAgent ag
			ON ag.wAgentCodeIn = iou.wAgentCodeIn
		LEFT JOIN #sAfterSpecicalRtnList ir
			ON ir.wTranType = iou.wTranType
				AND ir.wRefNo = iou.wRefNo
				AND ir.wAgentCodeIn = iou.wAgentCodeIn
		INNER JOIN #sTmpGrpLevelList stgll
			ON stgll.wAgentCodeIn = ag.wAgentCodeIn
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
			AND iou.wSite != ''
			AND (
				isnull(iou.wBadDebt, 'N') = @pBadDebt
				OR @pShowAll = 'Y'
				)
			AND datediff(day, CONVERT(DATE, isnull(iou.wCheckOutDateTime, @pDate)), @pDate) + 1 - iou.wCreditDay >= @pReturnDayRemind
		)
	SELECT wAgentCodeIn,
		wSite,
		Sum(wForeignDetailOutstandingExpire) AS wForeignDetailOutstandingExpire,
		Sum(wForeignDetailOutstandingNonExpire) AS wForeignDetailOutstandingNonExpire
	INTO #sForeignDetail
	FROM stmpForeignDetail
	GROUP BY wAgentCodeIn,
		wSite

	------------------------------------------
	SELECT wSite,
		wAgentCodeIn,
		wAgentCode,
		wAgentCName,
		wAgentCode_Display,
		wUpAgentCodeIn,
		wUpAgentCode,
		wUpAgentCName,
		wUpAgentCode_Display,
		wGrpAgentCodeIn,
		wGrpAgentCode,
		wGrpAgentCName,
		wGrpAgentCode_Display,
		wSort1,
		wSort2,
		wSort3,
		Sum(wOutstandingExpire) / 10000 AS wOutstandingExpire,
		Sum(wOutstandingNonExpire) / 10000 AS wOutstandingNonExpire,
		Sum(wPenalty) / 10000 AS wPenaltyRtnAmount,
		MAX(wLstIOUDateTime) AS wLstIOUDateTime,
		MAX(wLstOverDueDay) AS wLstOverDueDay
	INTO #stmpCreditControlLst
	FROM #sCreditControlList
	GROUP BY wSite,
		wAgentCodeIn,
		wAgentCode,
		wAgentCName,
		wAgentCode_Display,
		wUpAgentCodeIn,
		wUpAgentCode,
		wUpAgentCName,
		wUpAgentCode_Display,
		wGrpAgentCodeIn,
		wGrpAgentCode,
		wGrpAgentCName,
		wGrpAgentCode_Display,
		wSort1,
		wSort2,
		wSort3

	;With cteAllCreditControl AS (
		SELECT RowID, wCurDateTime, wAgentCodeIn, wPaymentMethod, wPaymentRemark, wRemind, wRemark, wStatus, wDelayCount, wResponse,
		wFollowDate, wHoldCommission, wCrtBy
		FROM dbo.eCreditControl AS ecc WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wCurDateTime, wAgentCodeIn, wPaymentMethod, wPaymentRemark, wRemind, wRemark, wStatus, wDelayCount, wResponse,
		-- wFollowDate, wHoldCommission, wCrtBy 
		-- FROM arch.vwCreditControl AS vcc WITH (nolock)
	)
	SELECT ecc.*,
		ma.wCName AS wAgentName,
		ma.wAgentCode_Display
	INTO #stmpCreditControl
	FROM cteAllCreditControl AS ecc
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
			);

	WITH tmpCreditControlReport
	AS (
		SELECT ccl.wAgentCodeIn,
			CASE WHEN ccl.wSite = '' THEN ccl.wOutstandingExpire ELSE 0 END AS wStdOutstandingExpire,
			CASE WHEN ccl.wSite = '' THEN ccl.wOutstandingNonExpire ELSE 0 END AS wStdNonOutstandingExpire,
			CASE WHEN ccl.wSite = 'Operation' THEN ccl.wOutstandingExpire ELSE 0 END AS wOperationOutstandingExpire,
			CASE WHEN ccl.wSite = 'Operation' THEN ccl.wOutstandingNonExpire ELSE 0 END AS wOperationNonOutstandingExpire,
			CASE WHEN ccl.wSite = 'Foreign' THEN ccl.wOutstandingExpire ELSE 0 END AS wForeignnOutstandingExpire,
			CASE WHEN ccl.wSite = 'Foreign' THEN ccl.wOutstandingNonExpire ELSE 0 END AS wForeignNonOutstandingExpire,
			tp.wOutstandAmt AS wPenaltyRtnAmount,
			ccl.wAgentCode,
			ccl.wAgentCName,
			ccl.wAgentCode_Display,
			ccl.wUpAgentCodeIn,
			ccl.wUpAgentCode,
			ccl.wUpAgentCName,
			ccl.wUpAgentCode_Display,
			ccl.wGrpAgentCodeIn,
			ccl.wGrpAgentCode,
			ccl.wGrpAgentCName,
			ccl.wGrpAgentCode_Display,
			tcc.wCurDateTime AS wCreateDate,
			tcc.wPaymentMethod,
			tcc.wPaymentRemark,
			tcc.wRemind,
			tcc.wRemark,
			tcc.wStatus,
			tcc.wDelayCount,
			tcc.wResponse,
			tcc.wFollowDate,
			ccl.wSort1,
			ccl.wSort2,
			ccl.wSort3,
			tcc.wHoldCommission,
			uu.wCName AS wUpdByCName,
			ml.wTitle AS wSite,
			fd.wForeignDetailOutstandingExpire,
			fd.wForeignDetailOutstandingNonExpire,
			(
				SELECT MAX(wLstIOUDateTime)
				FROM #sCreditControlList AS tmpA
				WHERE tmpA.wAgentCodeIn = ccl.wAgentCodeIn
				GROUP BY wAgentCodeIn
				) AS wLstIOUDateTime,
			(
				SELECT MAX(wLstOverDueDay)
				FROM #sCreditControlList AS tmpA
				WHERE tmpA.wAgentCodeIn = ccl.wAgentCodeIn
				GROUP BY wAgentCodeIn
				) AS wLstOverDueDay
		FROM #stmpCreditControlLst AS ccl
		LEFT JOIN #stmpCreditControl AS tcc
			ON ccl.wAgentCodeIn = TCC.wAgentCodeIn
		LEFT OUTER JOIN dbo.mUsr AS uu
			ON tcc.wCrtBy = uu.RowID
		LEFT JOIN #sForeignDetail AS fd
			ON ccl.wAgentCodeIn = FD.wAgentCodeIn
		LEFT JOIN mLookUp AS ml
			ON fd.wSite = ml.wCode
				AND ml.wType IN ('IOUSITE','F_GAMESITE')
		LEFT JOIN #tmpPently AS tp
			ON tp.wAgentCodeIn = ccl.wAgentCodeIn
		),
	cteAllCapitalTranFreezeDtl AS (
			SELECT RowID,wIOUAgentCodeIn, wFreezeAmt, wSettleAmt FROM dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
			UNION ALL
			SELECT RowID,wIOUAgentCodeIn, wFreezeAmt, wSettleAmt FROM arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
		),
	cteFreeze
	AS (
		SELECT wIOUAgentCodeIn AS wAgentCodeIn,
			SUM(wFreezeAmt - wSettleAmt) AS wFreezeAmt
		FROM cteAllCapitalTranFreezeDtl
		WHERE wFreezeAmt - wSettleAmt > 0
		GROUP BY wIOUAgentCodeIn
		),
	cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wMthInterestAmt, wCapitalAmt, wMasterCasinoCreditAmt, wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wMthInterestAmt, wCapitalAmt, wMasterCasinoCreditAmt, wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
	),
	cteCredit
	AS (
		SELECT wAgentCodeIn, wMthInterestAmt, wCapitalAmt, wMasterCasinoCreditAmt, (wMthInterestAmt + wCapitalAmt + wMasterCasinoCreditAmt) AS wTotCreditAmt
		FROM cteAllCreditTran
		WHERE wStatus = 'O'
		)
	SELECT ROW_NUMBER() OVER (
			ORDER BY wSort1
			) AS wAgentSort,
		wSort1,
		tccr.wUpAgentLstOverDueDay,
		tcc.wAgentCodeIn,
		CONVERT(NUMERIC(18, 0), Sum(wStdOutstandingExpire)) AS wStdOutstandingExpire,
		CONVERT(NUMERIC(18, 0), Sum(wStdNonOutstandingExpire)) AS wStdNonOutstandingExpire,
		CONVERT(NUMERIC(18, 0), Sum(wOperationOutstandingExpire)) AS wOperationOutstandingExpire,
		CONVERT(NUMERIC(18, 0), Sum(wOperationNonOutstandingExpire)) AS wOperationNonOutstandingExpire,
		CONVERT(NUMERIC(18, 0), Sum(wForeignnOutstandingExpire)) AS wForeignnOutstandingExpire,
		CONVERT(NUMERIC(18, 0), Sum(wForeignNonOutstandingExpire)) AS wForeignNonOutstandingExpire,
		CONVERT(NUMERIC(18, 0), isnull(cf.wFreezeAmt / 10000, 0)) AS wFreezeAmt,
		CONVERT(NUMERIC(18, 1), isnull(wPenaltyRtnAmount / 10000, 0)) AS wPenalty,
		CONVERT(NUMERIC(18, 0), wForeignDetailOutstandingExpire) AS wForeignDetailOutstandingExpire,
		CONVERT(NUMERIC(18, 0), wForeignDetailOutstandingNonExpire) AS wForeignDetailOutstandingNonExpire,
		CONVERT(NUMERIC(18, 0), isnull(ab.wTotCreditAmt / 10000, 0)) AS wTotCreditAmt,
		wAgentCode,
		wAgentCName,
		wAgentCode_Display,
		tcc.wUpAgentCodeIn,
		wUpAgentCode,
		wUpAgentCName,
		wUpAgentCode_Display,
		wGrpAgentCodeIn,
		wGrpAgentCode,
		wGrpAgentCName,
		wGrpAgentCode_Display,
		wCreateDate,
		wPaymentMethod,
		wPaymentRemark,
		wRemind,
		wRemark,
		wStatus,
		wDelayCount,
		MAX(wLstIOUDateTime) AS wLstIOUDateTime,
		MAX(wLstOverDueDay) AS wLstOverDueDay,
		wResponse,
		wFollowDate,
		wUpdByCName,
		wSite
	FROM tmpCreditControlReport tcc
	LEFT JOIN (
		SELECT wUpAgentCodeIn,
			MAX(wLstOverDueDay) AS wUpAgentLstOverDueDay
		FROM tmpCreditControlReport
		GROUP BY wUpAgentCodeIn
		) tccr
		ON tccr.wUpAgentCodeIn = tcc.wUpAgentCodeIn
	LEFT JOIN cteFreeze AS cf
		ON tcc.wAgentCodeIn = cf.wAgentCodeIn
	LEFT JOIN cteCredit AS ab
		ON tcc.wAgentCodeIn = ab.wAgentCodeIn
	WHERE (
			@pShowAll = 'Y'
			OR (
				@pFreeze = 'N'
				OR cf.wAgentCodeIn IS NOT NULL
				)
			)
			AND 

			 (
			@pNotHoldCommission = 'N'
			OR ISNULL(wHoldCommission, 'N') != 'Y'
			)
	--AND tcc.wAgentCode_Display ='(AA) 001組 9812'
	GROUP BY tcc.wAgentCodeIn,
		tccr.wUpAgentLstOverDueDay,
		wForeignDetailOutstandingExpire,
		wForeignDetailOutstandingNonExpire,
		cf.wFreezeAmt,
		ab.wTotCreditAmt,
		wPenaltyRtnAmount,
		wAgentCode,
		wAgentCName,
		wAgentCode_Display,
		tcc.wUpAgentCodeIn,
		wUpAgentCode,
		wUpAgentCName,
		wUpAgentCode_Display,
		wGrpAgentCodeIn,
		wGrpAgentCode,
		wGrpAgentCName,
		wGrpAgentCode_Display,
		wCreateDate,
		wPaymentMethod,
		wPaymentRemark,
		wRemind,
		wRemark,
		wStatus,
		wDelayCount,
		wResponse,
		wFollowDate,
		wUpdByCName,
		wSite,
		wSort1,
		wSort2,
		wSort3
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

	--SELECT *
	--FROM #sCreditControlList
	--ORDER BY wAgentCodeIn
	--SELECT *
	--FROM #sTmpGrpLevelList stgll
	--ORDER BY stgll.wAgentCodeIn
	--SELECT *
	--FROM #sTmpUpLevelList stull
	--ORDER BY stull.wAgentCodeIn
	IF OBJECT_ID('tempdb..#sCreditControlList') IS NOT NULL
		DROP TABLE #sCreditControlList

	IF OBJECT_ID('tempdb..#sAfterRtnList') IS NOT NULL
		DROP TABLE #sAfterRtnList

	IF OBJECT_ID('tempdb..#sAfterSpecicalRtnList') IS NOT NULL
		DROP TABLE #sAfterSpecicalRtnList

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
END







GO
