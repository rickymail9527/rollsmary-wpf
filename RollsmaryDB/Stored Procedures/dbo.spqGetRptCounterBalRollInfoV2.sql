SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetRptCounterBalRollInfoV2]
(
	/*
		exec dbo.spqGetRptCounterBalRollInfoV2 '25', '2014/08/10', '', 'T', 'T', 'HKD', 'A'
		exec dbo.spqGetRptCounterBalRollInfoV2 '10', '2014/08/10', '', 'F', 'F', 'HKD', 'A'
		exec dbo.spqGetRptCounterBalRollInfoV2 '26', '2014/01/07', '', '', '','',''
	*/
	@pCompanies		VARCHAR(200),
	@pDate			DATETIME,
	@pLineGrp 		nvarchar(10),
	@pIsAllLine		VARCHAR(1) = 'N', -- 是否睇曬所有線
	@pIsViewAll		VARCHAR(1) = 'N', --T/N 隱藏的..因為CHECK 到是會計才會可以看到所有 包括線/場
	--@pCurrCode		NVARCHAR(10),		--CurrCode Filter
	@pChipCode 		varchar(10),	
	@pShowType		VARCHAR(3)=''		-- ''=正常, 'B'=B數
)
AS
BEGIN
	
	DECLARE @TmpvwRollTranDtl2 TABLE (
		wCompNo			INT,
		wRolling		NUMERIC(22,4),
		wDate			DATETIME,
		wShift			VARCHAR(1),
		wCageCodeIn 	varchar(14),
		wAgentCodeIn 	varchar(14),
		wAgentCode		NVARCHAR(20),
		wCName			NVARCHAR(30), 
		wLineGrp 		nvarchar(10), 
		wViewGrp		NVARCHAR(10), 
		wPeriodCodeIn 	varchar(14) 
	)

	CREATE TABLE #TmpRollTranDtl (
		RowID			BIGINT,
		rType			VARCHAR(3),
		rRolling		NUMERIC(22,4),
		rDate			DATETIME,
		rShift			VARCHAR(1),
		rCageCodeIn 	varchar(14),
		rCompNo			INT,
		rAgentCodeIn 	varchar(14),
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
		rAgentCodeIn varchar(14)
	)

	DECLARE @TmpSettlePeriod TABLE (		
		rYearMth varchar(6),
		rPeriodCodeIn varchar(14)
	)
	
	DECLARE @TmpExcludeLineGrp TABLE (
		rCompNo		INT,
		rLineGrp nvarchar(10)
	)
	
	
	DECLARE @sYearMth varchar(6)	
	---
	INSERT INTO @TmpSettlePeriod(rYearMth, rPeriodCodeIn)
		SELECT wYear+wMonth, wPeriodCodeIn FROM mSettlePeriod WHERE @pDate BETWEEN wStartDate AND wEndDate 
		AND wCompNo IN (SELECT item FROM dbo.fnSplit(@pCompanies,','))
	
	SET @sYearMth = isnull((Select top 1 rYearMth from @TmpSettlePeriod order by rPeriodCodeIn),'')
	---
	INSERT INTO @TmpExcludeLineGrp(rCompNo,rLineGrp)
		SELECT rCompNo,rLineGrp FROM dbo.fnExcludeLineCompGrpByStr(@pCompanies, @sYearMth)
	---			

	;with cteRollTranDtl2 as (
		SELECT        rtd.RowID, rtd.wCompNo, rtd.wCageCodeIn, rtd.wTranNo, rtd.wSeqNo, rtd.wDate, rtd.wShift, rtd.wRollDateTime, rtd.wCashType, rtd.wRolling, rtd.wDailyBal, 
                         rtd.wMthBal, rtd.wRemark, rtd.wSetType, rtd.wUpdBy, rtd.wUpdDt, rtd.wPrtPage, rtd.wPrtRow, rtd.wSettleInstantTranNo, rt.wCardCode, rtd.wPeriodCodeIn, 
                         s.wYear + s.wMonth AS wYearMth, rt.wCurrCode, rt.wCounter, rt.wRolling AS wRollTranRolling, a.wAgentCodeIn, a.wAgentCode, a.wCName, 
                         c.wCName AS wCageCName, rtdrCAS.wRollInput AS wCashAmt, rtdrCAP.wRollInput AS wCapitalAmt, rtdrIOU.wRollInput AS wIOUAmt, rtdrCIO.wRollInput AS wCIOUAmt, 
                         rtdrCAS.wRollRatio AS wCashRatioAmt, rtdrCAP.wRollRatio AS wCapitalRatioAmt, rtdrIOU.wRollRatio AS wIOURatioAmt, rtdrCIO.wRollRatio AS wCIOURatioAmt, 
                         rtdrCAS.wRatio AS wCashRatio, rtdrCAP.wRatio AS wCapitalRatio, rtdrIOU.wRatio AS wIOURatio, rtdrCIO.wRatio AS wCIOURatio, u.wCName AS wUpdCName, 
                         a.wLineGrp, a.wViewGrp
		FROM            dbo.eRollTranDtl AS rtd LEFT OUTER JOIN
                         dbo.mCage AS c ON rtd.wCageCodeIn = c.wCageCodeIn LEFT OUTER JOIN
                         dbo.eRollTran AS rt ON rtd.wTranNo = rt.wTranNo LEFT OUTER JOIN
						 --#tmpRollCurrMapList AS cm ON cm.wCompNo = rtd.wCompNo AND cm.wCurrCode = rt.wCurrCode LEFT OUTER JOIN	
						 --#tmpRollCurrMapList AS cm ON cm.wCompNo = rtd.wCompNo AND cm.wCurrCode = rt.wChipCode LEFT OUTER JOIN	
                         dbo.mSettlePeriod AS s ON rtd.wCompNo = s.wCompNo AND rtd.wPeriodCodeIn = s.wPeriodCodeIn LEFT OUTER JOIN
                         dbo.eRollTranDtlRatio AS rtdrCAS ON rtdrCAS.wReferRID = rtd.RowID AND rtdrCAS.wRollTypeCode = 'C' LEFT OUTER JOIN
                         dbo.eRollTranDtlRatio AS rtdrCAP ON rtdrCAP.wReferRID = rtd.RowID AND rtdrCAP.wRollTypeCode = 'S' LEFT OUTER JOIN
                         dbo.eRollTranDtlRatio AS rtdrIOU ON rtdrIOU.wReferRID = rtd.RowID AND rtdrIOU.wRollTypeCode = 'I' LEFT OUTER JOIN
                         dbo.eRollTranDtlRatio AS rtdrCIO ON rtdrCIO.wReferRID = rtd.RowID AND rtdrCIO.wRollTypeCode = 'CI' LEFT OUTER JOIN
                         dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus = 'A' LEFT OUTER JOIN
                         dbo.mUsr AS u WITH (NOLOCK) ON u.RowID = rtd.wUpdBy
		--WHERE ISNULL(rt.wShowType,'') in ('','BX')
		WHERE ((ISNULL(rt.wShowType,'') in ('','BX','E') and @pShowType ='') or (@pShowType<>'' and ISNULL(rt.wShowType,'')=@pShowType ))
				--AND ((CASE WHEN cm.wCompNo is null THEN rt.wCurrCode ELSE cm.wMapCurrCode END) = @pCurrCode OR @pCurrCode = '')
				AND (rt.wChipCode = @pChipCode OR @pChipCode = '')
	)

	INSERT INTO @TmpvwRollTranDtl2(wRolling,wDate,wShift,wCageCodeIn,wCompNo,wAgentCodeIn,
			wAgentCode,wCName,wLineGrp,wViewGrp,wPeriodCodeIn)
		SELECT wRolling,wDate,wShift,wCageCodeIn,wCompNo,wAgentCodeIn,
				wAgentCode,wCName,wLineGrp,wViewGrp,wPeriodCodeIn FROM cteRollTranDtl2
				WHERE wCompNo IN (SELECT item FROM dbo.fnSplit(@pCompanies,',')) 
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
END




GO
