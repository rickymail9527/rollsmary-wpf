SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptMDBusinessAssit]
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
	--	wAgentCName nvarchar(50),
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
		rd.wAgentCodeIn wAgentCodeIn,
		Sum(rd.wRollingAPlayHKD)/@base as wTotRollAmt_All,
		Sum(rd.wRollingAPlayTypeCHKD)/@base as wCashRollC_All,
		Sum(rd.wRollingAPlayTypeSHKD)/@base as wCashRollS_All,
		Sum(rd.wRollingAPlayTypeIHKD)/@base as wIOURoll_All,
		Sum(rd.wRollingAPlayTypeCIHKD)/@base as wCIOURoll_All,
		SUM(rd.wRollingAPlayTypeMIHKD)/@base AS wMIOURoll_All,
	
		Sum((CASE WHEN mc.wLocation != 'macau' THEN rd.wRollingAPlayHKD ELSE 0 END))/@base as wTotRollAmt_WithoutMacau,
		Sum((CASE WHEN mc.wLocation != 'macau' THEN rd.wRollingAPlayTypeCHKD ELSE 0 END))/@base as wCashRollC_WithoutMacau,
		Sum((CASE WHEN mc.wLocation != 'macau' THEN rd.wRollingAPlayTypeSHKD ELSE 0 END))/@base as wCashRollS_WithoutMacau,
		Sum((CASE WHEN mc.wLocation != 'macau' THEN rd.wRollingAPlayTypeIHKD ELSE 0 END))/@base as wIOURoll_WithoutMacau,
		Sum((CASE WHEN mc.wLocation != 'macau' THEN rd.wRollingAPlayTypeCIHKD ELSE 0 END))/@base as wCIOURoll_WithoutMacau,
		SUM((CASE WHEN mc.wLocation != 'macau' THEN rd.wRollingAPlayTypeMIHKD ELSE 0 END))/@base AS wMIOURoll_WithoutMacau,

		Sum((CASE WHEN mc.wLocation = 'macau' AND rd.wCurrCode = 'CNY' THEN rd.wRollingAPlayHKD ELSE 0 END))/@base as wTotRollAmt_MacauCNY,
		Sum((CASE WHEN mc.wLocation = 'macau' AND rd.wCurrCode = 'CNY' THEN rd.wRollingAPlayTypeCHKD ELSE 0 END))/@base as wCashRollC_MacauCNY,
		Sum((CASE WHEN mc.wLocation = 'macau' AND rd.wCurrCode = 'CNY' THEN rd.wRollingAPlayTypeSHKD ELSE 0 END))/@base as wCashRollS_MacauCNY,
		Sum((CASE WHEN mc.wLocation = 'macau' AND rd.wCurrCode = 'CNY' THEN rd.wRollingAPlayTypeIHKD ELSE 0 END))/@base as wIOURoll_MacauCNY,
		Sum((CASE WHEN mc.wLocation = 'macau' AND rd.wCurrCode = 'CNY' THEN rd.wRollingAPlayTypeCIHKD ELSE 0 END))/@base as wCIOURoll_MacauCNY,
		SUM((CASE WHEN mc.wLocation = 'macau' AND rd.wCurrCode = 'CNY' THEN rd.wRollingAPlayTypeMIHKD ELSE 0 END))/@base AS wMIOURoll_MacauCNY

		FROM dbo.mAgentBalRollingDay AS rd
		INNER JOIN mCompany mc on rd.wCompNo = mc.wCompNo
		WHERE rd.wDate between @YrMthFrom and @YrMthTo
		GROUP BY  rd.wAgentCodeIn),
		ot as (
			SELECT 
				wAgentCodeIn,
				SUM(eotd.wRolling * (eotd.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate_Mth, (eotd.wCustFxRate / eotd.wCustFxRateDiv)))/@base AS wRollingHKD , 
				SUM(eotd.wWinLoss * (eotd.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate_Mth, (eotd.wCustFxRate / eotd.wCustFxRateDiv)))/@base AS wWinLoss  
				FROM opt.eOPTranDtlSection AS eotd
			LEFT JOIN #tmpCurrRate curr ON eotd.wCustCurrCode = curr.wCurrCode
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
		--ma.wAgentType,
		(SELECT mlu2.wTitle FROM fnGetAgentIdentity(ma.wAgentCodeIn) LEFT JOIN dbo.mLookUp AS mlu2 ON mlu2.wCode = wAgentIdentity AND mlu2.wType = 'AGENTIDENTITY') AS wAgentType,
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
