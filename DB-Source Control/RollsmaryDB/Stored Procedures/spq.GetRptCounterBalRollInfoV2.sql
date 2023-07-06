SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptCounterBalRollInfoV2]
(
	/*
		exec [spq].[GetRptCounterBalRollInfoV2] '26', '20140510','','T','T','CNYA',''


		exec [spq].[GetRptCounterBalRollInfoV2] 
			@pCompanies = '25', -- varchar(200)
			@pCageCodeIn = '2500000001',
			@pDate = '2014/01/07', -- datetime
			@pLineGrp = N'', -- nvarchar(10)
			@pIsAllLine = 'T', -- varchar(1)
			@pIsViewAll = 'T', -- varchar(1)
			@pCounterChipCode = '', -- varchar(10)
			@pShowType = '' -- varchar(3)

	2018-08-13 OP#20985 好E投櫃數表  1. A,B櫃 的籌碼 不用FILTER 走E, BE 的SHOWTYPE  2.好E投 EB 籌碼 一定要包 E+BE 的SHOWTYPE(Save到eCounterBal.wShowType='BE')
	2019-04-26 越南B數櫃數表需要特別HANDLE 越南(CompNo=51) E城 電投玩法的轉碼(ShowType=E) 因為都係HKDCNYB, 所以都需要跌入B數櫃數表	
	2019-11-21 OP#33389,利澳AB櫃數 Share用同一籌碼
	2021-11-08 OP#45443 [Cage] 越南會安場館美金碼籌碼代號更新

	*/
	@pCompanies				VARCHAR(200),
	@pCageCodeIn			VARCHAR(2000),
	@pDate					DATETIME,
	@pLineGrp				NVARCHAR(10),
	@pIsAllLine				VARCHAR(1) = 'N', -- 是否睇曬所有線
	@pIsViewAll				VARCHAR(1) = 'N', --T/N 隱藏的..因為CHECK 到是會計才會可以看到所有 包括線/場
	@pCounterChipCode		VARCHAR(10),	
	@pShowType				VARCHAR(3)=''		-- ''=正常, 'B'=B數 , EAB/TAB =好E投(顯示'E','BE'的數據)  
)
AS
BEGIN
	-- DBML
	/*
	DECLARE @TmpRollTranDtl TABLE
	(
		RowID			BIGINT,
		rType			NVARCHAR(3),
		rRolling		NUMERIC(22,4),
		rDate			DATETIME,
		rShift			NVARCHAR(1),
		rCageCodeIn		VARCHAR(14),
		rCompNo			INT,
		rAgentCodeIn	VARCHAR(14),
		rAgentCode		NVARCHAR(20),
		rAgentCName		NVARCHAR(30), 
		rShift1RollAmt	NUMERIC(22,4),
		rShift2RollAmt	NUMERIC(22,4),
		rShift3RollAmt	NUMERIC(22,4),
		rRollTodayAmt	NUMERIC(22,4),
		rRollTotAmt		NUMERIC(22,4),
		rCurrCode		VARCHAR(3)
	)

	SELECT * FROM @TmpRollTranDtl 
	RETURN 
	--*/

	DECLARE @TmpvwRollTranDtl2 TABLE (
		wCompNo			INT,
		wRolling		NUMERIC(22,4),
		wDate			DATETIME,
		wShift			VARCHAR(1),
		wCageCodeIn		VARCHAR(14),
		wAgentCodeIn	VARCHAR(14),
		wAgentCode		NVARCHAR(20),
		wCName			NVARCHAR(50), 
		wLineGrp		NVARCHAR(10), 
		wViewGrp		NVARCHAR(10), 
		wPeriodCodeIn	VARCHAR(14) 
	)	

	CREATE TABLE #TmpRollTranDtl (
		RowID			BIGINT,
		rType			NVARCHAR(3),
		rRolling		NUMERIC(22,4),
		rDate			DATETIME,
		rShift			NVARCHAR(1),
		rCageCodeIn		VARCHAR(14),
		rCompNo			INT,
		rAgentCodeIn	VARCHAR(14),
		rAgentCode		NVARCHAR(20),
		rAgentCName		NVARCHAR(50), 
		rShift1RollAmt	NUMERIC(22,4),
		rShift2RollAmt	NUMERIC(22,4),
		rShift3RollAmt	NUMERIC(22,4),
		rRollTodayAmt	NUMERIC(22,4),
		rRollTotAmt		NUMERIC(22,4),
		rCurrCode		VARCHAR(3)
	)



	DECLARE @TmpAgentLineGrp TABLE (
		rCompNo		INT,
		rAgentCodeIn	VARCHAR(14)
	)

	DECLARE @TmpSettlePeriod TABLE (		
		rYearMth VARCHAR(6),
		rPeriodCodeIn	VARCHAR(14)
	)
	
	DECLARE @TmpExcludeLineGrp TABLE (
		rCompNo		INT,
		rLineGrp	NVARCHAR(10)
	)

	DECLARE @sCompList TABLE
    (
        wCompNo int primary key
    );

	DECLARE @sCageList TABLE
    (
		wCageCodeIn VARCHAR(14) PRIMARY KEY
	)
	
	CREATE TABLE #TmpGroupCompSet (
		wCompNo				INT,
		wCounterChipCode	VARCHAR(10)
	)
	
	Insert into @sCompList Select distinct item from dbo.fnSplit(@pCompanies, ',');
    Delete from @sCompList Where wCompNo is NULL
    -------------------------------------------------------------------------------
	Insert into @sCageList Select distinct item from dbo.fnSplit(@pCageCodeIn, ',');
    Delete from @sCageList Where wCageCodeIn is NULL
    -------------------------------------------------------------------------------

	DECLARE @sYearMth					VARCHAR(6)
	DECLARE @sIsGroupCompSet			VARCHAR(1) = ''
	DECLARE @sGroupCount				INT

	SELECT 
		wLocationGrp
		,wChipCode
		,wCurrCode
		,wShowType
		,wCounterChipCode
	INTO #sRollCombo
	FROM mRollCombo
	GROUP BY 
		wLocationGrp
		,wChipCode
		,wCurrCode
		,wShowType
		,wCounterChipCode

	---
	INSERT INTO @TmpSettlePeriod(rYearMth, rPeriodCodeIn)
		SELECT wYear+wMonth, wPeriodCodeIn FROM mSettlePeriod WHERE @pDate BETWEEN wStartDate AND wEndDate 
		AND wCompNo IN (SELECT wCompNo FROM @sCompList)
		AND wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList)
	
	SET @sYearMth = isnull((Select top 1 rYearMth from @TmpSettlePeriod order by rPeriodCodeIn),'')
	---
	INSERT INTO @TmpExcludeLineGrp(rCompNo,rLineGrp)
		SELECT rCompNo,rLineGrp FROM dbo.fnExcludeLineCompGrpByStr(@pCompanies, @sYearMth)
	
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYearMth, '01'))

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		
		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@sYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	-- OP#17948 華克/仁川/悉尼/墨爾本AB數入同一個櫃數表
	-- 用Setting Table去Check, 之後加係table就可以, Set CompNo, 如果有指定ChipCode就入埋, 空白就全個Comp都去晒A櫃	

	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  31, ''				-- 墨爾本皇冠
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  35, ''				-- 韓國華克
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  42, ''				-- 韓國仁川
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  52, 'HKDCNYT'		-- 柬埔寨櫃數表電AB數合併，B數櫃不會出電B
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  53, ''				-- 悉尼星城
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  26, ''	            -- 2019-11-21 OP#33389,利澳AB櫃數 Share用同一籌碼
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  55, 'USD'	        -- 2021-11-08 OP#45443 [Cage] 越南會安場館美金碼籌碼代號更新

	SELECT @sGroupCount = COUNT(*) FROM #TmpGroupCompSet tgcs
	INNER JOIN @sCompList scl
		ON scl.wCompNo = tgcs.wCompNo
	WHERE 
		(tgcs.wCounterChipCode = @pCounterChipCode 
			OR tgcs.wCounterChipCode = '')

	-- @sIsGroupCompSet 空白就係分開AB數, 'Y' 就只入A數櫃
	IF (@sGroupCount > 0)
		SET @sIsGroupCompSet = 'Y'

	;with cteAllRollTran AS
	(
		Select RowID, wTranNo, wCurrCode, wCounter, wRolling, wAgentCodeIn, wShowType, wCardCode, wCompNo, wChipCode from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wCurrCode, wCounter, wRolling, wAgentCodeIn, wShowType, wCardCode, wCompNo, wChipCode  from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wRollDateTime, wCashType, wRolling, wDailyBal, 
               wMthBal, wRemark, wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wSettleInstantTranNo, wPeriodCodeIn 
		from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wRollDateTime, wCashType, wRolling, wDailyBal, 
               wMthBal, wRemark, wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wSettleInstantTranNo, wPeriodCodeIn  
		from dbo.eRollTranDtl WITH (nolock)
	), cteAllRollTranDtlRatio AS (
		SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput, wRatio FROM dbo.eRollTranDtlRatio AS ertdr
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput, wRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
	),
	cteRollTranDtl2 as (
		SELECT        rtd.RowID, rtd.wCompNo, rtd.wCageCodeIn, rtd.wTranNo, rtd.wSeqNo, rtd.wDate, rtd.wShift, rtd.wRollDateTime, rtd.wCashType, rtd.wRolling, rtd.wDailyBal, 
                         rtd.wMthBal, rtd.wRemark, rtd.wSetType, rtd.wUpdBy, rtd.wUpdDt, rtd.wPrtPage, rtd.wPrtRow, rtd.wSettleInstantTranNo, rt.wCardCode, rtd.wPeriodCodeIn, 
                         s.wYear + s.wMonth AS wYearMth, rt.wCurrCode, rt.wCounter, rt.wRolling AS wRollTranRolling, a.wAgentCodeIn, a.wAgentCode, a.wCName, 
                         c.wCName AS wCageCName, rtdrCAS.wRollInput AS wCashAmt, rtdrCAP.wRollInput AS wCapitalAmt, rtdrIOU.wRollInput AS wIOUAmt, rtdrCIO.wRollInput AS wCIOUAmt, rtdrMIO.wRollInput AS wMIOAmt, 
                         rtdrCAS.wRollRatio AS wCashRatioAmt, rtdrCAP.wRollRatio AS wCapitalRatioAmt, rtdrIOU.wRollRatio AS wIOURatioAmt, rtdrCIO.wRollRatio AS wCIOURatioAmt, rtdrMIO.wRollRatio AS wMIORatioAmt, 
                         rtdrCAS.wRatio AS wCashRatio, rtdrCAP.wRatio AS wCapitalRatio, rtdrIOU.wRatio AS wIOURatio, rtdrCIO.wRatio AS wCIOURatio, rtdrMIO.wRatio AS wMIORatio, u.wCName AS wUpdCName, 
                         a.wLineGrp, a.wViewGrp
		FROM            cteAllRollTran AS rt                          
                        INNER JOIN cteAllRollTranDtl AS rtd ON rtd.wTranNo = rt.wTranNo 
						INNER JOIN dbo.mCompany mcamp ON rt.wCompNo = mcamp.wCompNo
						INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wChipCode = rt.wChipCode AND rc.wCurrCode = rt.wCurrCode AND rc.wShowType = ISNULL(rt.wShowType,'')

						LEFT OUTER JOIN dbo.mCage AS c ON rtd.wCageCodeIn = c.wCageCodeIn                        
                        LEFT OUTER JOIN dbo.mSettlePeriod AS s ON rtd.wCompNo = s.wCompNo AND rtd.wPeriodCodeIn = s.wPeriodCodeIn 
                        LEFT OUTER JOIN cteAllRollTranDtlRatio AS rtdrCAS ON rtdrCAS.wReferRID = rtd.RowID AND rtdrCAS.wRollTypeCode = 'C' 
                        LEFT OUTER JOIN cteAllRollTranDtlRatio AS rtdrCAP ON rtdrCAP.wReferRID = rtd.RowID AND rtdrCAP.wRollTypeCode = 'S' 
                        LEFT OUTER JOIN cteAllRollTranDtlRatio AS rtdrIOU ON rtdrIOU.wReferRID = rtd.RowID AND rtdrIOU.wRollTypeCode = 'I' 
                        LEFT OUTER JOIN cteAllRollTranDtlRatio AS rtdrCIO ON rtdrCIO.wReferRID = rtd.RowID AND rtdrCIO.wRollTypeCode = 'CI'
                        LEFT OUTER JOIN cteAllRollTranDtlRatio AS rtdrMIO ON rtdrMIO.wReferRID = rtd.RowID AND rtdrMIO.wRollTypeCode = 'MI'
                        LEFT OUTER JOIN dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus <> 'T' 
                        LEFT OUTER JOIN dbo.mUsr AS u WITH (NOLOCK) ON u.RowID = rtd.wUpdBy
		WHERE 
			(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = ''OR (rt.wCompNo = 26 AND ISNULL(@pCounterChipCode,'') = 'HKDA' AND rc.wCounterChipCode = 'HKDB')) -- 2019-11-20 OP#33389,利澳AB櫃數 Share用同一籌碼
			AND (
					((
					-- 2019-04-26 越南B數櫃數表需要特別HANDLE 越南(CompNo=51) E城 電投玩法的轉碼(ShowType=E) 因為都係HKDCNYB, 所以都需要跌入B數櫃數表
						ISNULL(CASE WHEN (rt.wShowType = 'E' AND rt.wCompNo = 51) THEN 'BE' ELSE  rt.wShowType END, '') IN ('', 'E') --A數掉去去越南E城
						--ISNULL(rt.wShowType, '') IN ('', 'E')
						AND @pShowType = ''
						AND @sIsGroupCompSet = ''
						) OR 
						(@sIsGroupCompSet = 'Y'
							AND @pShowType = ''))
				  OR (
						(@pShowType = 'EAB' OR @pShowType = 'TAB')  --好E投
						AND (ISNULL(rt.wShowType, '') = @pShowType OR ISNULL(rt.wShowType, '') in ('BE','E'))
						AND @sIsGroupCompSet = ''
						)
					OR (
						@pShowType <> ''
						--- 2019-04-26 越南B數櫃數表需要特別HANDLE 越南(CompNo=51) E城 電投玩法的轉碼(ShowType=E) 因為都係HKDCNYB, 所以都需要跌入B數櫃數表
						AND (ISNULL(rt.wShowType, '') = @pShowType OR ISNULL(CASE WHEN (rt.wShowType = 'E' AND rt.wCompNo = 51) THEN 'BE' ELSE  rt.wShowType END, '') in ('BX','BG','BE'))
						--AND (ISNULL(rt.wShowType, '') = @pShowType OR ISNULL(rt.wShowType, '') in ('BX','BG','BE'))
						AND @sIsGroupCompSet = ''
						)					
					)
	)

	INSERT INTO @TmpvwRollTranDtl2(wRolling,wDate,wShift,wCageCodeIn,wCompNo,wAgentCodeIn,
			wAgentCode,wCName,wLineGrp,wViewGrp,wPeriodCodeIn)
		SELECT wRolling,wDate,wShift,wCageCodeIn,wCompNo,wAgentCodeIn,
				wAgentCode,wCName,wLineGrp,wViewGrp,wPeriodCodeIn FROM cteRollTranDtl2
				WHERE wCompNo IN (SELECT wCompNo FROM @sCompList) 
				AND wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList)
				AND wDate <= @pDate
				AND wPeriodCodeIn IN (SELECT rPeriodCodeIn FROM @TmpSettlePeriod)
				--AND (wCurrCode = @pCurrCode OR @pCurrCode = '')
	
	
	INSERT INTO #TmpRollTranDtl(rType,rRolling,rDate,rShift,rCageCodeIn,rCompNo,rAgentCodeIn,rAgentCode,rAgentCName)
		SELECT 'D',wRolling,wDate,wShift,wCageCodeIn,wCompNo,wAgentCodeIn,wAgentCode,wCName FROM @TmpvwRollTranDtl2
		WHERE 	
				(
					(@pIsViewAll = 'T' AND 
						(@pIsAllLine ='T' OR 
							(@pIsAllLine='F' AND 
								(			
									(@pLineGrp = ''
										AND CONVERT(NVARCHAR,wCompNo)+isnull(wLineGrp,'') NOT IN (SELECT CONVERT(NVARCHAR,rCompNo)+rLineGrp FROM @TmpExcludeLineGrp)
										AND CONVERT(NVARCHAR,wCompNo)+isnull(wViewGrp,'') NOT IN (SELECT CONVERT(NVARCHAR,rCompNo)+rLineGrp FROM @TmpExcludeLineGrp)
									) 
									OR 
									(wLineGrp =@pLineGrp Or wViewGrp=@pLineGrp)									
								)
							)
						) 
						OR
						(@pIsViewAll = 'F' AND 
							(
								(isnull(@pLineGrp,'') = '' 
									AND CONVERT(NVARCHAR,wCompNo)+isnull(wLineGrp,'') NOT IN (SELECT CONVERT(NVARCHAR,rCompNo)+rLineGrp FROM @TmpExcludeLineGrp) 
									AND CONVERT(NVARCHAR,wCompNo)+isnull(wViewGrp,'') NOT IN (SELECT CONVERT(NVARCHAR,rCompNo)+rLineGrp FROM @TmpExcludeLineGrp) 
								)
								OR 
								(wLineGrp =@pLineGrp Or wViewGrp=@pLineGrp)
							
							)
						)
					)
				)
		

	INSERT INTO #TmpRollTranDtl(rType,rAgentCodeIn,rAgentCode,rAgentCName,
			rShift1RollAmt,rShift2RollAmt,rShift3RollAmt,rRollTodayAmt ,rRollTotAmt )
		SELECT 'H',rAgentCodeIn,rAgentCode,MAX(rAgentCName),
			(SELECT SUM(a.rRolling) FROM  #TmpRollTranDtl a WHERE a.rAgentCodeIn=z.rAgentCodeIn AND a.rType='D' AND a.rDate=@pDate AND a.rShift='1')/10000,
			(SELECT SUM(b.rRolling) FROM  #TmpRollTranDtl b WHERE b.rAgentCodeIn=z.rAgentCodeIn AND b.rType='D' AND b.rDate=@pDate AND b.rShift='2')/10000,
			(SELECT SUM(c.rRolling) FROM  #TmpRollTranDtl c WHERE c.rAgentCodeIn=z.rAgentCodeIn AND c.rType='D' AND c.rDate=@pDate AND c.rShift='3')/10000,
			(SELECT SUM(d.rRolling) FROM  #TmpRollTranDtl d WHERE d.rAgentCodeIn=z.rAgentCodeIn AND d.rType='D' AND d.rDate=@pDate )/10000,
			(SELECT SUM(e.rRolling) FROM  #TmpRollTranDtl e WHERE e.rAgentCodeIn=z.rAgentCodeIn AND e.rType='D' )/10000
		FROM #TmpRollTranDtl z WHERE z.rType='D' 
		GROUP BY z.rAgentCodeIn,z.rAgentCode
	 
	SELECT * FROM #TmpRollTranDtl WHERE rType ='H' ORDER BY rAgentCode 

	IF OBJECT_ID('tempdb..#TmpRollTranDtl') IS NOT NULL
		DROP TABLE #TmpRollTranDtl
	IF OBJECT_ID('tempdb..#sRollCombo') IS NOT NULL 
		DROP TABLE #sRollCombo
	IF OBJECT_ID('tempdb..#TmpGroupCompSet') IS NOT NULL 
		DROP TABLE #TmpGroupCompSet
END
GO
