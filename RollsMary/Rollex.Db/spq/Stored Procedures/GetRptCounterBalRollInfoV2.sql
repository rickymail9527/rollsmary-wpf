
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
	*/
	@pCompanies				VARCHAR(200),
	@pCageCodeIn			VARCHAR(2000),
	@pDate					DATETIME,
	@pLineGrp				NVARCHAR(10),
	@pIsAllLine				VARCHAR(1) = 'N', -- 是否睇曬所有線
	@pIsViewAll				VARCHAR(1) = 'N', --T/N 隱藏的..因為CHECK 到是會計才會可以看到所有 包括線/場
	@pCounterChipCode		VARCHAR(10),	
	@pShowType				VARCHAR(3)=''		-- ''=正常, 'B'=B數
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
		wCName			NVARCHAR(30), 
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
		rAgentCName		NVARCHAR(30), 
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
	
	
	Insert into @sCompList Select distinct item from dbo.fnSplit(@pCompanies, ',');
    Delete from @sCompList Where wCompNo is NULL
    -------------------------------------------------------------------------------
	Insert into @sCageList Select distinct item from dbo.fnSplit(@pCageCodeIn, ',');
    Delete from @sCageList Where wCageCodeIn is NULL
    -------------------------------------------------------------------------------

	DECLARE @sYearMth VARCHAR(6)	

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
	---			

	;with cteRollTranDtl2 as (
		SELECT        rtd.RowID, rtd.wCompNo, rtd.wCageCodeIn, rtd.wTranNo, rtd.wSeqNo, rtd.wDate, rtd.wShift, rtd.wRollDateTime, rtd.wCashType, rtd.wRolling, rtd.wDailyBal, 
                         rtd.wMthBal, rtd.wRemark, rtd.wSetType, rtd.wUpdBy, rtd.wUpdDt, rtd.wPrtPage, rtd.wPrtRow, rtd.wSettleInstantTranNo, rt.wCardCode, rtd.wPeriodCodeIn, 
                         s.wYear + s.wMonth AS wYearMth, rt.wCurrCode, rt.wCounter, rt.wRolling AS wRollTranRolling, a.wAgentCodeIn, a.wAgentCode, a.wCName, 
                         c.wCName AS wCageCName, rtdrCAS.wRollInput AS wCashAmt, rtdrCAP.wRollInput AS wCapitalAmt, rtdrIOU.wRollInput AS wIOUAmt, rtdrCIO.wRollInput AS wCIOUAmt, rtdrMIO.wRollInput AS wMIOAmt, 
                         rtdrCAS.wRollRatio AS wCashRatioAmt, rtdrCAP.wRollRatio AS wCapitalRatioAmt, rtdrIOU.wRollRatio AS wIOURatioAmt, rtdrCIO.wRollRatio AS wCIOURatioAmt, rtdrMIO.wRollRatio AS wMIORatioAmt, 
                         rtdrCAS.wRatio AS wCashRatio, rtdrCAP.wRatio AS wCapitalRatio, rtdrIOU.wRatio AS wIOURatio, rtdrCIO.wRatio AS wCIOURatio, rtdrMIO.wRatio AS wMIORatio, u.wCName AS wUpdCName, 
                         a.wLineGrp, a.wViewGrp
		FROM            dbo.eRollTran AS rt                          
                        INNER JOIN dbo.eRollTranDtl AS rtd ON rtd.wTranNo = rt.wTranNo 
						INNER JOIN dbo.mCompany mcamp ON rt.wCompNo = mcamp.wCompNo
						INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wChipCode = rt.wChipCode AND rc.wCurrCode = rt.wCurrCode AND rc.wShowType = ISNULL(rt.wShowType,'')

						LEFT OUTER JOIN dbo.mCage AS c ON rtd.wCageCodeIn = c.wCageCodeIn                        
                        LEFT OUTER JOIN dbo.mSettlePeriod AS s ON rtd.wCompNo = s.wCompNo AND rtd.wPeriodCodeIn = s.wPeriodCodeIn 
                        LEFT OUTER JOIN dbo.eRollTranDtlRatio AS rtdrCAS ON rtdrCAS.wReferRID = rtd.RowID AND rtdrCAS.wRollTypeCode = 'C' 
                        LEFT OUTER JOIN dbo.eRollTranDtlRatio AS rtdrCAP ON rtdrCAP.wReferRID = rtd.RowID AND rtdrCAP.wRollTypeCode = 'S' 
                        LEFT OUTER JOIN dbo.eRollTranDtlRatio AS rtdrIOU ON rtdrIOU.wReferRID = rtd.RowID AND rtdrIOU.wRollTypeCode = 'I' 
                        LEFT OUTER JOIN dbo.eRollTranDtlRatio AS rtdrCIO ON rtdrCIO.wReferRID = rtd.RowID AND rtdrCIO.wRollTypeCode = 'CI'
                        LEFT OUTER JOIN dbo.eRollTranDtlRatio AS rtdrMIO ON rtdrMIO.wReferRID = rtd.RowID AND rtdrMIO.wRollTypeCode = 'MI'
                        LEFT OUTER JOIN dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus = 'A' 
                        LEFT OUTER JOIN dbo.mUsr AS u WITH (NOLOCK) ON u.RowID = rtd.wUpdBy
		WHERE ((ISNULL(rt.wShowType,'') = '' and @pShowType ='') or (@pShowType<>'' and ISNULL(rt.wShowType,'')<>'' ))
				AND		(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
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
END