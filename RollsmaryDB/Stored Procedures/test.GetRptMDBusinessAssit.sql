SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[GetRptMDBusinessAssit]
	@YrMthFrom DATE,
	@YrMthTo DATE,
	@AgentType VARCHAR(20),
	@MDOnly VARCHAR(1)
	AS
BEGIN
	SET NOCOUNT ON;
	
	 --for dbml
	--DECLARE @RtnTable TABLE (
	--	wAgentCodeIn varchar(14),
	--	wAgentCode nvarchar(20),
	--	wAgentCode_Display nvarchar(20),
	--	wAgentCName nvarchar(20),
	--	wAgentLevel int,
	--	wUpperAgentCode nvarchar(20),
	--	wAgentType nvarchar(20),
	--	wTotRollAmt_All NUMERIC(22,4),
	--	wCashRollC_All NUMERIC(22,4),
	--	wCashRollS_All NUMERIC(22,4),
	--	wIOURoll_All NUMERIC(22,4),
	--	wCIOURoll_All NUMERIC(22,4),
	--	wMIOURoll_All  NUMERIC(22,4),
	--	wTotRollAmt_WithoutMacau NUMERIC(22,4),
	--	wCashRollC_WithoutMacau NUMERIC(22,4),
	--	wCashRollS_WithoutMacau NUMERIC(22,4),
	--	wIOURoll_WithoutMacau NUMERIC(22,4),
	--	wCIOURoll_WithoutMacau NUMERIC(22,4),
	--	wMIOURoll_WithoutMacau NUMERIC(22,4),
	--	wTotRollAmt_MacauCNY NUMERIC(22,4),
	--	wCashRollC_MacauCNY NUMERIC(22,4),
	--	wCashRollS_MacauCNY NUMERIC(22,4),
	--	wIOURoll_MacauCNY NUMERIC(22,4),
	--	wCIOURoll_MacauCNY NUMERIC(22,4),
	--	wMIOURoll_MacauCNY NUMERIC(22,4),
	--	wRollingHKD NUMERIC(22,4),
	--	wWinLoss NUMERIC(22,4)
	--)
	--return select * from @RtnTable


	DECLARE @base NUMERIC = 10000;

	DECLARE @MDFollow TABLE (
		wAgentCodeIn VARCHAR(14)
	)

	DECLARE @sDeptRid BIGINT
	SELECT @sDeptRid = md.RowID FROM dbo.mDepartment md
	WHERE md.wUserLineGrp = ''
	AND md.wCode = 'DEVELOP'

	INSERT INTO @MDFollow (wAgentCodeIn)
		SELECT distinct maf.wAgentCodeIn FROM dbo.mAgentFollow maf
		WHERE maf.wDeptRid = @sDeptRid
		AND maf.wStatus = 'A'

	--Get Currency Rate------------------------------------------------------
	CREATE TABLE #tmpCurrRate (
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate DECIMAL(18, 6),
		wFxRateDivide DECIMAL(18, 6),
		wFxRate_Mth DECIMAL(18, 6),
		wFxRateDivide_Mth DECIMAL(18, 6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
		)

	INSERT INTO #tmpCurrRate
	SELECT * FROM [dbo].[fnGetCurrList_All]('', 'HKD', '', '')

	----------------------------------------------------------------------------


	;WITH rtt as (
	SELECT 
		rt.wAgentCodeIn wAgentCodeIn,
		Sum(wRollRatio * rd.wFxRate)/@base as wTotRollAmt_All,
		Sum((CASE WHEN wRollTypeCode In ('C') THEN wRollRatio * rd.wFxRate ELSE 0 END))/@base as wCashRollC_All,
		Sum((CASE WHEN wRollTypeCode In ('S') THEN wRollRatio* rd.wFxRate ELSE 0 END))/@base as wCashRollS_All,
		Sum((CASE WHEN wRollTypeCode In ('I') THEN wRollRatio* rd.wFxRate ELSE 0 END))/@base as wIOURoll_All,
		Sum((CASE WHEN wRollTypeCode In ('CI') THEN wRollRatio* rd.wFxRate ELSE 0 END))/@base as wCIOURoll_All,
		SUM((CASE WHEN wRollTypeCode IN ('MI') THEN wRollRatio* rd.wFxRate ELSE 0 END))/@base AS wMIOURoll_All,
	
		Sum((CASE WHEN mc.wLocation != 'macau' THEN wRollRatio* rd.wFxRate ELSE 0 END))/@base as wTotRollAmt_WithoutMacau,
		Sum((CASE WHEN wRollTypeCode In ('C') AND mc.wLocation != 'macau' THEN wRollRatio* rd.wFxRate ELSE 0 END))/@base as wCashRollC_WithoutMacau,
		Sum((CASE WHEN wRollTypeCode In ('S') AND mc.wLocation != 'macau' THEN wRollRatio* rd.wFxRate ELSE 0 END))/@base as wCashRollS_WithoutMacau,
		Sum((CASE WHEN wRollTypeCode In ('I') AND mc.wLocation != 'macau' THEN wRollRatio* rd.wFxRate ELSE 0 END))/@base as wIOURoll_WithoutMacau,
		Sum((CASE WHEN wRollTypeCode In ('CI') AND mc.wLocation != 'macau' THEN wRollRatio* rd.wFxRate ELSE 0 END))/@base as wCIOURoll_WithoutMacau,
		SUM((CASE WHEN wRollTypeCode IN ('MI') AND mc.wLocation != 'macau' THEN wRollRatio* rd.wFxRate ELSE 0 END))/@base AS wMIOURoll_WithoutMacau,

		Sum((CASE WHEN mc.wLocation = 'macau' AND rt.wCurrCode = 'CNY' THEN wRollRatio* rd.wFxRate ELSE 0 END))/@base as wTotRollAmt_MacauCNY,
		Sum((CASE WHEN wRollTypeCode In ('C') AND mc.wLocation = 'macau' AND rt.wCurrCode = 'CNY' THEN wRollRatio* rd.wFxRate ELSE 0 END))/@base as wCashRollC_MacauCNY,
		Sum((CASE WHEN wRollTypeCode In ('S') AND mc.wLocation = 'macau' AND rt.wCurrCode = 'CNY' THEN wRollRatio* rd.wFxRate ELSE 0 END))/@base as wCashRollS_MacauCNY,
		Sum((CASE WHEN wRollTypeCode In ('I') AND mc.wLocation = 'macau' AND rt.wCurrCode = 'CNY' THEN wRollRatio* rd.wFxRate ELSE 0 END))/@base as wIOURoll_MacauCNY,
		Sum((CASE WHEN wRollTypeCode In ('CI') AND mc.wLocation = 'macau' AND rt.wCurrCode = 'CNY' THEN wRollRatio* rd.wFxRate ELSE 0 END))/@base as wCIOURoll_MacauCNY,
		SUM((CASE WHEN wRollTypeCode IN ('MI') AND mc.wLocation = 'macau' AND rt.wCurrCode = 'CNY' THEN wRollRatio* rd.wFxRate ELSE 0 END))/@base AS wMIOURoll_MacauCNY

		FROM eRollTranDtl rd
		INNER JOIN eRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
		INNER JOIN eRollTran rt on rt.wTranNo = rd.wTranNo
		INNER JOIN mCompany mc on rd.wCompNo = mc.wCompNo
		WHERE
		ISNULL(rt.wShowType,'') in ('','BX','E')
		AND rt.wCardCode not in ('R','RY')
		AND rd.wDate between @YrMthFrom and @YrMthTo
		AND (rd.wSettleInstantTranNo IS null OR rd.wSettleInstantTranNo = '')
		GROUP BY  rt.wAgentCodeIn),
		ot as (
			SELECT 
				wAgentCodeIn,
				SUM(eotd.wRolling * (eotd.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate_Mth, (eotd.wCustFxRate / eotd.wCustFxRateDiv)))/@base AS wRollingHKD , 
				SUM(eotd.wWinLoss * (eotd.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate_Mth, (eotd.wCustFxRate / eotd.wCustFxRateDiv)))/@base AS wWinLoss  
				FROM eOperateTranDtl eotd
			LEFT JOIN #tmpCurrRate curr	ON eotd.wCustCurrCode = curr.wCurrCode
			WHERE eotd.wStatusOperate = '10'
			AND eotd.wDate between @YrMthFrom and @YrMthTo
			group by eotd.wAgentCodeIn
		)
	SELECT 
		ma.wAgentCodeIn wAgentCodeIn,
		ma.wAgentCode wAgentCode,
		ma.wAgentCode_Display wAgentCode_Display,
		mal.wAgentLevel wAgentLevel,
		mat.wAgentCode_Display wUpperAgentCode,
		ma.wCName wAgentCName,
		ma.wAgentType,
		ISNULL(wTotRollAmt_All,0) wTotRollAmt_All,
		ISNULL(wCashRollC_All,0) wCashRollC_All,
		ISNULL(wCashRollS_All,0) wCashRollS_All,
		ISNULL(wIOURoll_All,0) wIOURoll_All,
		ISNULL(wCIOURoll_All,0) wCIOURoll_All,
		ISNULL(wMIOURoll_All,0) wMIOURoll_All ,
		ISNULL(wTotRollAmt_WithoutMacau, 0) wTotRollAmt_WithoutMacau,
		ISNULL(wCashRollC_WithoutMacau,0) wCashRollC_WithoutMacau,
		ISNULL(wCashRollS_WithoutMacau,0) wCashRollS_WithoutMacau,
		ISNULL(wIOURoll_WithoutMacau,0) wIOURoll_WithoutMacau,
		ISNULL(wCIOURoll_WithoutMacau,0) wCIOURoll_WithoutMacau,
		ISNULL(wMIOURoll_WithoutMacau,0) wMIOURoll_WithoutMacau,
		ISNULL(wTotRollAmt_MacauCNY , 0 ) wTotRollAmt_MacauCNY,
		ISNULL(wCashRollC_MacauCNY,0) wCashRollC_MacauCNY,
		ISNULL(wCashRollS_MacauCNY,0) wCashRollS_MacauCNY,
		ISNULL(wIOURoll_MacauCNY,0) wIOURoll_MacauCNY,
		ISNULL(wCIOURoll_MacauCNY,0) wCIOURoll_MacauCNY,
		ISNULL(wMIOURoll_MacauCNY,0) wMIOURoll_MacauCNY,
		ISNULL(wRollingHKD,0) wRollingHKD,
		ISNULL(wWinLoss,0) wWinLoss
		FROM mAgent ma 
	INNER JOIN mAgentLevel mal on mal.wAgentCodeIn = ma.wAgentCodeIn and mal.wLvlAgentCodeIn = ma.wAgentCodeIn and mal.wExpireYearMth = ''
	LEFT JOIN mAgentLevel malt on malt.wAgentCodeIn = ma.wAgentCodeIn and malt.wExpireYearMth = '' and malt.wAgentLevel = (mal.wAgentLevel - 1)
	LEFT JOIN mAgent mat on mat.wAgentCodeIn = malt.wLvlAgentCodeIn
	LEFT JOIN rtt on rtt.wAgentCodeIn = ma.wAgentCodeIn 
	LEFT JOIN ot on ot.wAgentCodeIn = ma.wAgentCodeIn
	where  ma.wAgentType = @AgentType and ma.wStatus IN ('A','I')
	AND ((@MDOnly = 'Y' AND ma.wAgentCodeIn in (select wAgentCodeIn from @MDFollow)) OR @MDOnly != 'Y') 
	ORDER BY ma.wAgentCodeIn
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate
END
GO
