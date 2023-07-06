SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCounterBalV3_RollingAmt] (
	/*
	2019-04-26 越南B數櫃數表需要特別HANDLE 越南(CompNo=51) E城 電投玩法的轉碼(ShowType=E) 因為都係HKDCNYB, 所以都需要跌入B數櫃數表
	2019-11-21 OP#33389,利澳AB櫃數 Share用同一籌碼
		exec spq.GetCounterBalV3_RollingAmt 10,'1000010180', '2018-01-12 00:00:00', '3', N'','B','HKDB','MONTH'
	2021-11-08 OP#45443 [Cage] 越南會安場館美金碼籌碼代號更新

	*/
	@pCompNo			INT,
	@pCageCodeIn		VARCHAR(14),
	@pDate				DATETIME,
	@pShift				VARCHAR(1),
	@pLineGrp			NVARCHAR(10),
	@pShowType			VARCHAR(3)='',	-- ''=正常, B=B數, EAB,TAB=好E投(但Save到eCounterBal.wShowType='BE')
	@pCounterChipCode	VARCHAR(10),	--Check in mRollCombo
	@pRangeType			VARCHAR(10)		--本更/本日/本月    SHIFT/DAY/MONTH
	)
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @sStartDate					DATE,
		    @sEndDate					DATE,	
			@sIsCounterExcludeLineGrp	INT,
			@sIsGroupCompSet			VARCHAR(1) = '',
			@sGroupCount				INT,
			@sLineGrp					NVARCHAR(10),
			@sCounterExcludeLineGrp		NVARCHAR(MAX),
			@sPeriodCodeIn				VARCHAR(14),
			@sYearMth					VARCHAR(6),
			@sFxRate					NUMERIC(12,6)
	
	DECLARE @rtn TABLE (
		RowID BIGINT,
		wType VARCHAR(10),
		wCounterType VARCHAR(1),
		wCurrCode VARCHAR(3),
		wCurrCName NVARCHAR(10),
		wChipCode VARCHAR(10),
		wChipCName NVARCHAR(10),
		wRolling NUMERIC(18, 4),
		wRollingCurrAmt NUMERIC(18, 4),
		wRollingHKD NUMERIC(18, 4)
		)

	/*for demo
	SELECT * FROM @rtn RETURN;
	*/

	SET @pDate = CONVERT(DATE , @pDate)	-- fix bug sometime the parameter of pdate include time

	SELECT @sPeriodCodeIn = wPeriodCodeIn, @sYearMth = wYear + wMonth 
	FROM mSettlePeriod 
	WHERE wCompNo = @pCompNo AND 
		  wCageCodeIn = @pCageCodeIn AND 
		  @pDate BETWEEN wStartDate AND wEndDate

	SELECT 
		wLocationGrp,
		wChipCode,
		wCurrCode,
		wShowType,
		wCounterChipCode
	INTO #sRollCombo
	FROM mRollCombo
	GROUP BY wLocationGrp
	,wChipCode
	,wCurrCode
	,wShowType
	,wCounterChipCode

	IF RTRIM(@pLineGrp) <> ''
	BEGIN
		SET @sIsCounterExcludeLineGrp = 1
		SET @sLineGrp = @pLineGrp 
	END
	ELSE
	BEGIN
		SET @sIsCounterExcludeLineGrp = 0
		SET @sLineGrp = ''
	END

	CREATE TABLE #tmpRollSum (
		RowID			INT identity(1,1) not null,
		wDate			DATETIME,
		wShift			VARCHAR(1),
		wShowType       VARCHAR(3),
		wCurrCode       VARCHAR(3),
		wCurrCName      NVARCHAR(20),
		wChipCode		VARCHAR(10),
		wChipCName		NVARCHAR(30),
		wRolling		NUMERIC(18,4),
		wRollingCurrAmt NUMERIC(18, 4),
		wRollingHKD		NUMERIC(18, 4)
	)

	CREATE TABLE #TmpAgentLineGrp(
		rAgentCodeIn	VARCHAR(14)
	)


	CREATE TABLE #TmpGroupCompSet (
		wCompNo				INT,
		wCounterChipCode	VARCHAR(10)
	)

	SELECT @sStartDate= wStartDate,@sEndDate = wEndDate FROM mSettlePeriod 
	WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn AND @pDate BETWEEN wStartDate AND wEndDate
	
	SET @sCounterExcludeLineGrp = ''
    SELECT 
    	@sCounterExcludeLineGrp = wCounterExcludeLineGrp 
    FROM 
    	mCompanyLineGrp g 
    WHERE 
    	g.wLineGrp = '' AND 
		g.wCompNo = @pCompNo AND 
		g.wCageCodeIn = @pCageCodeIn AND
		(g.wEffectYearMth <= @sYearMth AND (g.wExpireYearMth='' or g.wExpireYearMth>= @sYearMth))
	
	IF RTRIM(@sCounterExcludeLineGrp) <> ''
	BEGIN
		INSERT INTO #TmpAgentLineGrp(rAgentCodeIn)
			SELECT wAgentCodeIn 
				FROM mAgent ag
				INNER JOIN (SELECT item AS wLineGrp FROM dbo.fnSplit(@sCounterExcludeLineGrp,',')) AS ex on ex.wLineGrp In (ag.wLineGrp, ag.wViewGrp)
	END

	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  31, ''				-- 墨爾本皇冠
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  35, ''				-- 韓國華克
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  42, ''				-- 韓國仁川
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  52, 'HKDCNYT'		-- 柬埔寨櫃數表電AB數合併，B數櫃不會出電B
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  53, ''				-- 悉尼星城
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  26, ''	            -- 2019-11-21 OP#33389,利澳AB櫃數 Share用同一籌碼
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  55, 'USD'	        -- 2021-11-08 OP#45443 [Cage] 越南會安場館美金碼籌碼代號更新


	SELECT @sGroupCount = COUNT(*) FROM #TmpGroupCompSet tgcs
	WHERE 
		tgcs.wCompNo = @pCompNo
		AND (tgcs.wCounterChipCode = @pCounterChipCode 
			OR tgcs.wCounterChipCode = '')

	-- @sIsGroupCompSet 空白就係分開AB數, 'Y' 就只入A數櫃
	IF (@sGroupCount > 0)
		SET @sIsGroupCompSet = 'Y'

	IF @sIsCounterExcludeLineGrp > 0 
	BEGIN
		IF @pShowType=''
		BEGIN
			INSERT INTO #tmpRollSum (wDate, wShift, wShowType, wCurrCode, wCurrCName, wChipCode, wChipCName, wRolling, wRollingCurrAmt, wRollingHKD)
			SELECT rd.wDate, rd.wShift, rt.wShowType, rt.wCurrCode,  mcc.wCName, rt.wChipCode, mc.wCName, SUM(rd.wRolling),SUM(ISNULL((rd.wRolling), 0) * rd.wFxRateChip) AS wRollingCurrAmt,
					SUM(ISNULL(rd.wRollingHKD, 0)) AS wRollingHKD  
				FROM eRollTranDtl rd WITH (nolock)
					INNER JOIN eRollTran rt WITH (nolock) on rd.wTranNo = rt.wTranNo 
					INNER JOIN mAgent ag on rt.wAgentCodeIn = ag.wAgentCodeIn
					INNER JOIN dbo.mCompany mcamp ON rt.wCompNo = mcamp.wCompNo
					INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wChipCode = rt.wChipCode AND rc.wCurrCode = rt.wCurrCode AND rc.wShowType = ISNULL(rt.wShowType,'')
					LEFT JOIN dbo.mChip mc ON rt.wChipCode = mc.wChipCode AND mc.wCompNo = @pCompNo AND mc.wCageCodeIn = @pCageCodeIn AND mc.wStatus = 'A'
					LEFT JOIN dbo.mCurrency mcc ON mcc.wCurrCode = rd.wCurrCode
				WHERE	((rd.wDate >= @sStartDate AND rd.wDate < @pDate) or
						(rd.wDate = @pDate AND rd.wShift <= @pShift) )
				AND		rt.wCompNo = @pCompNo 
				AND		rd.wCageCodeIn = @pCageCodeIn
				AND		(ag.wLineGrp=@sLineGrp or ag.wViewGrp=@sLineGrp)
				-- 2019-04-26 越南B數櫃數表需要特別HANDLE 越南(CompNo=51) E城 電投玩法的轉碼(ShowType=E) 因為都係HKDCNYB, 所以都需要跌入B數櫃數表
				AND		((ISNULL(CASE WHEN (rt.wShowType = 'E' AND rt.wCompNo = 51) THEN 'BE' ELSE rt.wShowType END,'') IN ('','E') AND @sIsGroupCompSet = '') OR @sIsGroupCompSet = 'Y') 
				--AND		((ISNULL(rt.wShowType,'') IN ('','E') AND @sIsGroupCompSet = '') OR @sIsGroupCompSet = 'Y') 
				--AND		((ISNULL(rt.wShowType,'') IN ('', 'E')) OR (@pCounterChipCode = 'HKDCNYT' AND @pCompNo = 52) OR (@pCompNo = 53)) --柬埔寨櫃數表電AB數合併，B數櫃不會出電B
		
				AND		(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '' OR (rt.wCompNo = 26 AND ISNULL(@pCounterChipCode,'') = 'HKDA' AND rc.wCounterChipCode = 'HKDB')) -- 2019-11-20 OP#33389,利澳AB櫃數 Share用同一籌碼
				GROUP BY rd.wDate, rd.wShift, rt.wShowType, rt.wCurrCode,  mcc.wCName, rt.wChipCode, mc.wCName
		END
		ELSE
		BEGIN
			INSERT INTO #tmpRollSum (wDate, wShift, wShowType, wCurrCode, wCurrCName, wChipCode, wChipCName, wRolling, wRollingCurrAmt, wRollingHKD)
			SELECT rd.wDate, rd.wShift, CASE WHEN (rt.wShowType = 'E' AND rt.wCompNo = 51) THEN 'BE' ELSE  rt.wShowType END, rt.wCurrCode,  mcc.wCName, rt.wChipCode, mc.wCName, SUM(rd.wRolling),SUM(ISNULL((rd.wRolling), 0) * rd.wFxRateChip) AS wRollingCurrAmt,
					SUM(ISNULL(rd.wRollingHKD, 0)) AS wRollingHKD 
				FROM eRollTranDtl rd WITH (nolock)
					INNER JOIN eRollTran rt WITH (nolock) on rd.wTranNo = rt.wTranNo 
					INNER JOIN mAgent ag on rt.wAgentCodeIn = ag.wAgentCodeIn
					INNER JOIN dbo.mCompany mcamp ON rt.wCompNo = mcamp.wCompNo
					INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wChipCode = rt.wChipCode AND rc.wCurrCode = rt.wCurrCode AND rc.wShowType = ISNULL(rt.wShowType,'')
					LEFT JOIN dbo.mChip mc ON rd.wCompNo = mc.wCompNo AND mc.wCageCodeIn = rd.wCageCodeIn AND rt.wChipCode = mc.wChipCode AND mc.wStatus = 'A'
					LEFT JOIN dbo.mCurrency mcc
					ON mcc.wCurrCode = rd.wCurrCode
				WHERE	((rd.wDate >= @sStartDate AND rd.wDate < @pDate) or
						(rd.wDate = @pDate AND rd.wShift <= @pShift) )
				AND		rt.wCompNo = @pCompNo
				AND		rd.wCageCodeIn = @pCageCodeIn
				AND		(ag.wLineGrp=@sLineGrp or ag.wViewGrp=@sLineGrp)
				AND		(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '' OR (rt.wCompNo = 26 AND ISNULL(@pCounterChipCode,'') = 'HKDA' AND rc.wCounterChipCode = 'HKDB')) -- 2019-11-20 OP#33389,利澳AB櫃數 Share用同一籌碼
				AND		((ISNULL(rt.wShowType,'')=@pShowType OR ((@pShowType='EAB' OR @pShowType='TAB') AND ISNULL(rt.wShowType,'') IN ('E','BE')) OR (@pShowType='B' AND ISNULL(CASE WHEN (rt.wShowType = 'E' AND rt.wCompNo = 51) THEN 'BE' ELSE  rt.wShowType END,'') IN ('BX','BG','BE'))) AND @sIsGroupCompSet = '')
				--AND		((rc.wCounterChipCode != 'HKDCNYT' AND rt.wCompNo != 52)) --柬埔寨櫃數表電AB數合併，B數櫃不會出電B
				--AND		(rt.wCompNo != 53) --星城全部貨幣都歸A數櫃
				GROUP BY rd.wDate, rd.wShift, CASE WHEN (rt.wShowType = 'E' AND rt.wCompNo = 51) THEN 'BE' ELSE  rt.wShowType END, rt.wCurrCode,  mcc.wCName, rt.wChipCode, mc.wCName
		END
	END
	ELSE
    BEGIN
		IF @pShowType =''
		BEGIN
			INSERT INTO #tmpRollSum (wDate, wShift, wShowType, wCurrCode, wCurrCName, wChipCode, wChipCName, wRolling, wRollingCurrAmt, wRollingHKD)
			SELECT rd.wDate, rd.wShift, rt.wShowType, rt.wCurrCode,  mcc.wCName, rt.wChipCode, mc.wCName, SUM(rd.wRolling),SUM(ISNULL((rd.wRolling), 0) * rd.wFxRateChip) AS wRollingCurrAmt,
					SUM(ISNULL(rd.wRollingHKD, 0)) AS wRollingHKD 
				FROM dbo.eRollTranDtl rd WITH (nolock)
					INNER JOIN dbo.eRollTran rt WITH (nolock) on rd.wTranNo = rt.wTranNo 
					INNER JOIN dbo.mCompany mcamp ON rt.wCompNo = mcamp.wCompNo
					INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wChipCode = rt.wChipCode AND rc.wCurrCode = rt.wCurrCode AND rc.wShowType = ISNULL(rt.wShowType,'')
					LEFT JOIN dbo.mChip mc ON rt.wChipCode = mc.wChipCode AND mc.wCompNo = @pCompNo AND mc.wCageCodeIn = @pCageCodeIn AND mc.wStatus = 'A'
					LEFT JOIN #TmpAgentLineGrp tal ON tal.rAgentCodeIn = rt.wAgentCodeIn
					LEFT JOIN dbo.mCurrency mcc
					ON mcc.wCurrCode = rd.wCurrCode
				WHERE	((rd.wDate >= @sStartDate AND rd.wDate < @pDate) or
						(rd.wDate = @pDate AND rd.wShift <= @pShift) )
				AND		rt.wCompNo = @pCompNo
				AND		rd.wCageCodeIn = @pCageCodeIn
				--AND		rt.wAgentCodeIn NOT IN (SELECT b.rAgentCodeIn FROM #TmpAgentLineGrp b)
				AND		ISNULL(tal.rAgentCodeIn,'') = ''
				--AND		((ISNULL(rt.wShowType,'') IN ('', 'E')) OR (@pCounterChipCode = 'HKDCNYT' AND @pCompNo = 52) OR (@pCompNo = 53)) --柬埔寨櫃數表電AB數合併，B數櫃不會出電B
				AND		((ISNULL(CASE WHEN (rt.wShowType = 'E' AND rt.wCompNo = 51) THEN 'BE' ELSE  rt.wShowType END,'') IN ('','E') AND @sIsGroupCompSet = '') OR @sIsGroupCompSet = 'Y') 
				AND		(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '' OR (rt.wCompNo = 26 AND ISNULL(@pCounterChipCode,'') = 'HKDA' AND rc.wCounterChipCode = 'HKDB')) -- 2019-11-20 OP#33389,利澳AB櫃數 Share用同一籌碼					
				GROUP BY rd.wDate, rd.wShift, rt.wShowType, rt.wCurrCode,  mcc.wCName, rt.wChipCode, mc.wCName 
		END
		ELSE
		BEGIN
			INSERT INTO #tmpRollSum (wDate, wShift, wShowType, wCurrCode, wCurrCName, wChipCode, wChipCName, wRolling, wRollingCurrAmt, wRollingHKD)
			SELECT rd.wDate, rd.wShift, CASE WHEN (rt.wShowType = 'E' AND rt.wCompNo = 51) THEN 'BE' ELSE  rt.wShowType END, rt.wCurrCode,  mcc.wCName, rt.wChipCode, mc.wCName, SUM(rd.wRolling),SUM(ISNULL((rd.wRolling), 0) * rd.wFxRateChip) AS wRollingCurrAmt,
					SUM(ISNULL(rd.wRollingHKD, 0)) AS wRollingHKD 
				FROM dbo.eRollTranDtl rd WITH (NOLOCK)
					INNER JOIN dbo.eRollTran rt WITH (NOLOCK) ON rd.wTranNo = rt.wTranNo 
					INNER JOIN dbo.mCompany mcamp ON rt.wCompNo = mcamp.wCompNo
					INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wChipCode = rt.wChipCode AND rc.wCurrCode = rt.wCurrCode AND rc.wShowType = ISNULL(rt.wShowType,'')
					LEFT JOIN dbo.mChip mc ON rt.wChipCode = mc.wChipCode AND mc.wCompNo = @pCompNo AND mc.wCageCodeIn = @pCageCodeIn AND mc.wStatus = 'A'
					LEFT JOIN #TmpAgentLineGrp tal ON tal.rAgentCodeIn = rt.wAgentCodeIn
					LEFT JOIN dbo.mCurrency mcc ON mcc.wCurrCode = rd.wCurrCode
				WHERE	((rd.wDate >= @sStartDate AND rd.wDate < @pDate) or
						(rd.wDate = @pDate AND rd.wShift <= @pShift) )
				AND		rt.wCompNo = @pCompNo
				AND		rd.wCageCodeIn = @pCageCodeIn
				--AND		rt.wAgentCodeIn NOT IN (SELECT b.rAgentCodeIn FROM #TmpAgentLineGrp b)
				AND		ISNULL(tal.rAgentCodeIn,'') = '' 
				AND		(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '' OR (rt.wCompNo = 26 AND ISNULL(@pCounterChipCode,'') = 'HKDA' AND rc.wCounterChipCode = 'HKDB')) -- 2019-11-20 OP#33389,利澳AB櫃數 Share用同一籌碼
				AND		((ISNULL(rt.wShowType,'')=@pShowType OR ((@pShowType='EAB' OR @pShowType='TAB') AND ISNULL(rt.wShowType,'') IN ('E','BE')) OR (@pShowType='B' AND ISNULL(CASE WHEN (rt.wShowType = 'E' AND rt.wCompNo = 51) THEN 'BE' ELSE  rt.wShowType END,'') IN ('BX','BG','BE'))) AND @sIsGroupCompSet = '')
				--AND		((rc.wCounterChipCode != 'HKDCNYT' AND rt.wCompNo != 52)) --柬埔寨櫃數表電AB數合併，B數櫃不會出電B
				--AND		(rt.wCompNo != 53) --星城全部貨幣都歸A數櫃
				GROUP BY rd.wDate, rd.wShift, CASE WHEN (rt.wShowType = 'E' AND rt.wCompNo = 51) THEN 'BE' ELSE  rt.wShowType END, rt.wCurrCode,  mcc.wCName, rt.wChipCode, mc.wCName 
		END
	END


	INSERT INTO @rtn (
		wType,
		wCounterType,
		wCurrCode,
		wCurrCName,
		wChipCode,
		wChipCName,
		wRolling,
		wRollingCurrAmt,
		wRollingHKD
		)
	SELECT 'Chip', 
		(CASE WHEN ISNULL(ertd.wShowType, '') IN ('', 'BX', 'E') THEN 'A' WHEN ISNULL(ertd.wShowType, '') IN ('B','BG', 'BE') THEN 'B' ELSE '' END) AS wCounter,
		ertd.wCurrCode,
		ertd.wCurrCName,
		ertd.wChipCode,
		ertd.wChipCName,
		SUM(ISNULL(ertd.wRolling, 0)) AS wRolling,
		SUM(ISNULL((ertd.wRollingCurrAmt), 0)) AS wRollingCurrAmt,
		SUM(ISNULL(ertd.wRollingHKD, 0)) AS wRollingHKD
	FROM #tmpRollSum ertd
	WHERE (
		   (@pRangeType = 'SHIFT' AND ertd.wDate = @pDate AND ertd.wShift = @pShift) OR
		   (@pRangeType = 'DAY' AND ertd.wDate = @pDate) OR
		   (@pRangeType = 'MONTH')
		  )
	GROUP BY (CASE WHEN ISNULL(ertd.wShowType, '') IN ('', 'BX', 'E') THEN 'A' WHEN ISNULL(ertd.wShowType, '') IN ('B','BG', 'BE') THEN 'B' ELSE '' END),
		ertd.wCurrCode,
		ertd.wCurrCName,
		ertd.wChipCode,
		ertd.wChipCName 
	
	SELECT * FROM @rtn
	
	IF OBJECT_ID('tempdb..#sRollCombo') IS NOT NULL 
		DROP TABLE #sRollCombo

	IF OBJECT_ID('tempdb..#tmpRollSum') IS NOT NULL
		DROP TABLE #tmpRollSum

	IF OBJECT_ID('tempdb..#TmpAgentLineGrp') IS NOT NULL 
		DROP TABLE #TmpAgentLineGrp

	IF OBJECT_ID('tempdb..#TmpGroupCompSet') IS NOT NULL 
		DROP TABLE #TmpGroupCompSet
END
GO
