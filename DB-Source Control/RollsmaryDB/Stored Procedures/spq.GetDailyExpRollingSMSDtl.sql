SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetDailyExpRollingSMSDtl]
	@pAgentCodeIn varchar(14),
	@pLocationGrp VARCHAR(15),
	@pDate DATETIME
    
	/*
		消費SMS sp
	*/
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON

	DECLARE @sDefaultMainCompNo INT
	DECLARE @sDefaultMainCageCodeIn varchar(14)
	DECLARE @sYear AS VARCHAR(4)
	DECLARE @sMonth AS VARCHAR(2)
	DECLARE @sYearMth AS VARCHAR(6)
	DECLARE @sSettleYearMth AS VARCHAR(6)
	Declare @sMthEndCount INT;
	DECLARE @sDate DATE = CAST(@pDate AS DATE);

	DECLARE @sRtnTable TABLE (
		wDate DateTime,
		wSettleYearMth VARCHAR(6),
		wAgentCodeIn varchar(14),
		wAgentCode nvarchar(40),

		-- 轉碼數
		wMonthlyRollAmt_HKD NUMERIC(22, 4) not null,
		wMonthlyRollAmt_CNY NUMERIC(22, 4) not null,
		wMonthlyRollAmt_PHP NUMERIC(22, 4) not null,
		wMonthlyRollAmt_AUD NUMERIC(22, 4) not null,
		wMonthlyRollAmt_KRW NUMERIC(22, 4) not null,
		wMonthlyRollAmt_TWD NUMERIC(22, 4) not null,
		wMonthlyRollAmt_USD NUMERIC(22, 4) not null,
		wCMonthlyRollAmt NUMERIC(22, 4) not null,

		-- 積分
		wPointHKD_Share NUMERIC(22, 4) not null,
		wPointHKD_NonShare NUMERIC(22, 4) not null,
		wPointCNY_Share NUMERIC(22, 4) not null,
		wPointCNY_NonShare NUMERIC(22, 4) not null,
		wPointAUD NUMERIC(22, 4) not null,
		wPointPHP NUMERIC(22, 4) not null,

		-- 消費數
		wExpHKD_Share NUMERIC(22, 4) not null,
		wExpHKD_NonShare NUMERIC(22, 4) not null,
		wExpCNY_Share NUMERIC(22, 4) not null,
		wExpCNY_NonShare NUMERIC(22, 4) not null,
		wExpAUD NUMERIC(22, 4) not null,
		wExpPHP NUMERIC(22, 4) not null,
		wExpKRW NUMERIC(22, 4) not null,

		-- 卡消費
		wExpCard NUMERIC(22, 4) not null,

		-- 前累欠費
		wBfExpHKD NUMERIC(22, 4) not null,
		wBfExpCNY NUMERIC(22, 4) not null,
		wBfExpAUD NUMERIC(22, 4) not null,
		wBfExpPHP NUMERIC(22, 4) not null,
		wBfExpKRW NUMERIC(22, 4) not null
	)
	--select * from @sRtnTable return

	CREATE TABLE #sPointExpList (
		RowID BIGINT IDENTITY(1, 1) NOT NULL,
		wAgentCodeIn VARCHAR(14),
		wProcessType VARCHAR(20),
		wMacau_HKD_Share NUMERIC(22, 4) DEFAULT(0),
		wMacau_HKD_NonShare NUMERIC(22, 4) DEFAULT(0),
		wMacau_CNY_Share NUMERIC(22, 4) DEFAULT(0),
		wMacau_CNY_NonShare NUMERIC(22, 4) DEFAULT(0),
		wPhilips_PHP NUMERIC(22, 4) DEFAULT(0),
		wPhilips_HKD NUMERIC(22, 4) DEFAULT(0),
		wPhilips_CNY NUMERIC(22, 4) DEFAULT(0),
		wAust_AUD NUMERIC(22, 4) DEFAULT(0),
		wAust_HKD NUMERIC(22, 4) DEFAULT(0),
		wAust_CNY NUMERIC(22, 4) DEFAULT(0),
		wKorea_KRW NUMERIC(22, 4) DEFAULT(0),
		wKorea_CNY NUMERIC(22, 4) DEFAULT(0)
	)

	CREATE TABLE #sRollSum (		
		wAgentCodeIn VARCHAR(14),		
		wMonthlyRollAmt_HKD NUMERIC(22, 4) DEFAULT(0),
		wMonthlyRollAmt_CNY NUMERIC(22, 4) DEFAULT(0),
		wMonthlyRollAmt_PHP NUMERIC(22, 4) DEFAULT(0),
		wMonthlyRollAmt_AUD NUMERIC(22, 4) DEFAULT(0),
		wMonthlyRollAmt_KRW NUMERIC(22, 4) DEFAULT(0),
		wMonthlyRollAmt_TWD NUMERIC(22, 4) DEFAULT(0),
		wMonthlyRollAmt_USD NUMERIC(22, 4) DEFAULT(0),
		wCMonthlyRollAmt NUMERIC(22, 4) DEFAULT(0)
		UNIQUE Clustered (wAgentCodeIn)
	)

	CREATE TABLE #sAgentLst (
		wAgentCodeIn varchar(14)
		UNIQUE Clustered (wAgentCodeIn)
	)

	CREATE TABLE #sAgentSMSLst (
		wAgentCodeIn varchar(14)
		UNIQUE Clustered (wAgentCodeIn)
	)

	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, @pLocationGrp)
	Select @sDefaultMainCageCodeIn = wCageCodeIn From mCage Where wCompNo = @sDefaultMainCompNo and wCageCode ='001'

	if (ISNULL(@pAgentCodeIn, '') = '') begin
		-- Get Agent List without 外線
		insert into #sAgentLst ( wAgentCodeIn )
		SELECT 
			ma.wAgentCodeIn 	
		FROM dbo.mAgent ma
		LEFT JOIN dbo.mCompanyLineGrp mclg 
			ON mclg.wLineGrp = ma.wLineGrp 
			AND mclg.wExpireYearMth = ''
		WHERE 
			mclg.RowID IS NULL
			AND ma.wType = 'AGENT'
			AND ma.wAgentLevel >= 3
			AND ma.wStatus = 'A'

		-- Get Today agent List
		Insert into #sAgentSMSLst ( wAgentCodeIn )
		SELECT DISTINCT
			rtd.wAgentCodeIn
		FROM eRollTranDtl rtd
		INNER JOIN mCompany mc
			ON rtd.wCompNo = mc.wCompNo
		INNER JOIN mCage cg
			ON rtd.wCageCodeIn = cg.wCageCodeIn
		inner join #sAgentLst ml
			on ml.wAgentCodeIn = rtd.wAgentCodeIn
		WHERE 
			wDate = @sDate
	
		UNION
	
		SELECT DISTINCT
			e.wAgentCodeIn
		FROM eExpTran e
		INNER JOIN mCompany mc
			ON e.wCompNo = mc.wCompNo
		INNER JOIN mCage cg
			ON e.wCageCodeIn = cg.wCageCodeIn
		inner join #sAgentLst ml
			on ml.wAgentCodeIn = e.wAgentCodeIn
		WHERE 
			wDate = @sDate
	
	end 
	else
	begin
		Insert into #sAgentSMSLst ( wAgentCodeIn )
		SELECT @pAgentCodeIn
	end


	-- Get Month Period
	SELECT 
		@sYear = ms.wYear, 
		@sMonth = ms.wMonth,
		@sYearMth = ms.wYear + ms.wMonth
	FROM mSettlePeriod ms
	INNER JOIN mCompany c
		ON c.wCompNo = ms.wCompNo 
		AND c.wStatus = 'A'
	INNER JOIN mCage cg
		ON cg.wCageCodeIn = ms.wCageCodeIn
	INNER JOIN (
			select 
				max(wDate) as wDate, wCompNo , wCageCodeIn
			from eCompShift
			where 
				wComplete = 0
				and wCompNo = @sDefaultMainCompNo
				and wCageCodeIn = @sDefaultMainCageCodeIn
			group by wCompNo, wCageCodeIn) cs
		on c.wCompNo = cs.wCompNo AND cg.wCageCodeIn = cs.wCageCodeIn
	WHERE
		wStartDate <= cs.wDate
		AND wEndDate >= cs.wDate

	set @sSettleYearMth = case when CONVERT(int,@sMonth) -1 < 1 then CAST(CONVERT(int,@sYear) - 1 AS VARCHAR(4)) else @sYear end +
						  case when CONVERT(int,@sMonth) -1 < 1 then '12' else RIGHT('00'+CAST(CONVERT(int,@sMonth) -1 AS VARCHAR(2)),2)  end

	--- Check if month end exist
	Select @sMthEndCount=COUNT(*)
			From eSettleTran s 
		Where s.wYearMth = @sSettleYearMth And s.wSettleLineGrp=''

	if (@sMthEndCount > 0) begin
		set @sSettleYearMth = @sYearMth
	end

	;WITH cteCompany
	AS (
		SELECT 
			c.wCompNo,
			c.wCName,
			cg.wCageCodeIn,
			cg.wCName as wCageCName,
			wShareValue = (CASE WHEN wDrinkGrp = 0 THEN 1 ELSE 0 END),
			wNonShareValue = (CASE WHEN wDrinkGrp = 1 THEN 1 ELSE 0 END),
			wDrinkGrp,
			wLocationGrp
		FROM mCompany c
		INNER JOIN mCage cg
		ON cg.wCompNo = c.wCompNo
		),
	cteRoll
	AS (
		--Gen 當月有 Rolling 數的 Agent
		SELECT 
			wAgentCodeIn = ml.wLvlAgentCodeIn,
			rtd.wCurrCode,
			wMonthlyRollAmt = SUM(CASE WHEN ml.wAgentCodeIn = ml.wLvlAgentCodeIn THEN rtd.wRolling ELSE 0 end),
			wCMonthlyRollAmt = SUM(CASE WHEN ert.wStatus = 'C' THEN rtd.wRolling * rtd.wFxRate ELSE 0 END)
		FROM eRollTran ert
		INNER JOIN eRollTranDtl rtd
			ON ert.wTranNo = rtd.wTranNo
		INNER JOIN cteCompany cc
			ON rtd.wCompNo = cc.wCompNo
			AND rtd.wCageCodeIn = cc.wCageCodeIn
		INNER JOIN mAgentLevel ml
			ON ml.wAgentCodeIn = rtd.wAgentCodeIn
				AND ml.wExpireYearMth = ''
		INNER JOIN #sAgentSMSLst a
			on a.wAgentCodeIn = ml.wLvlAgentCodeIn
		WHERE 
			@sYear = rtd.wYear
			AND @sMonth = rtd.wMonth
			AND rtd.wDate <= @sDate
			AND ISNULL(ert.wShowType,'') in ('','BX', 'E')
		GROUP BY 
			ml.wLvlAgentCodeIn,
			rtd.wCurrCode
		),
	cteExpense
	AS (
		--Gen 當月有積分消費或咭的Agent
		SELECT 
			e.wAgentCodeIn,
			e.wCurCode as wCurrCode,
			wMthAmtShare = SUM(CASE WHEN e.wExpGroup != 'UO' And e.wExpType NOT In ('E') THEN isnull(wAmount, 0) ELSE 0 END * cc.wShareValue),			
			wMthAmtNonShare = SUM(CASE WHEN e.wExpGroup != 'UO' And e.wExpType NOT In ('E') THEN isnull(wAmount, 0) ELSE 0 END * cc.wNonShareValue),			
			wMthCardAmt = SUM(CASE WHEN e.wExpGroup = 'UO' And e.wExpType In ('E')THEN isnull(wAmount, 0) ELSE 0 END)
		FROM eExpTran e
		INNER JOIN mSettlePeriod s
			ON e.wPeriodCodeIn = s.wPeriodCodeIn
		INNER JOIN cteCompany cc
			ON cc.wCompNo = e.wCompNo
			AND cc.wCageCodeIn = e.wCageCodeIn
		INNER JOIN #sAgentSMSLst a
			on a.wAgentCodeIn = e.wAgentCodeIn
		WHERE 
			s.wYear = @sYear
			and s.wMonth = @sMonth
		GROUP BY 
			e.wAgentCodeIn,
			e.wCurCode
		)
	insert into #sRollSum (
		wAgentCodeIn,
		wMonthlyRollAmt_HKD,
		wMonthlyRollAmt_CNY,
		wMonthlyRollAmt_PHP,
		wMonthlyRollAmt_AUD,
		wMonthlyRollAmt_KRW,
		wMonthlyRollAmt_TWD,
		wMonthlyRollAmt_USD,
		wCMonthlyRollAmt
	)
	select 
		wAgentCodeIn = ISNULL(cr.wAgentCodeIn, ce.wAgentCodeIn),
		-- 轉碼數
		SUM(case when ISNULL(cr.wCurrCode, ce.wCurrCode) = 'HKD' then ISNULL(cr.wMonthlyRollAmt, 0) else 0 end) as wMonthlyRollAmt_HKD,
		SUM(case when ISNULL(cr.wCurrCode, ce.wCurrCode) = 'CNY' then ISNULL(cr.wMonthlyRollAmt, 0) else 0 end) as wMonthlyRollAmt_CNY,
		SUM(case when ISNULL(cr.wCurrCode, ce.wCurrCode) = 'PHP' then ISNULL(cr.wMonthlyRollAmt, 0) else 0 end) as wMonthlyRollAmt_PHP,
		SUM(case when ISNULL(cr.wCurrCode, ce.wCurrCode) = 'AUD' then ISNULL(cr.wMonthlyRollAmt, 0) else 0 end) as wMonthlyRollAmt_AUD,
		SUM(case when ISNULL(cr.wCurrCode, ce.wCurrCode) = 'KRW' then ISNULL(cr.wMonthlyRollAmt, 0) else 0 end) as wMonthlyRollAmt_KRW,
		SUM(case when ISNULL(cr.wCurrCode, ce.wCurrCode) = 'TWD' then ISNULL(cr.wMonthlyRollAmt, 0) else 0 end) as wMonthlyRollAmt_TWD,
		SUM(case when ISNULL(cr.wCurrCode, ce.wCurrCode) = 'USD' then ISNULL(cr.wMonthlyRollAmt, 0) else 0 end) as wMonthlyRollAmt_USD,
		SUM(ISNULL(cr.wCMonthlyRollAmt, 0)) as wCMonthlyRollAmt
	from cteRoll cr
	FULL OUTER JOIN cteExpense ce
		ON cr.wAgentCodeIn = ce.wAgentCodeIn
			AND cr.wCurrCode = ce.wCurrCode
	group by 
		ISNULL(cr.wAgentCodeIn, ce.wAgentCodeIn)

	-- Cal Point & Exp
	INSERT INTO #sPointExpList
	(
		wAgentCodeIn,
		wProcessType,
		wMacau_HKD_Share,
		wMacau_HKD_NonShare,
		wMacau_CNY_Share,
		wMacau_CNY_NonShare,
		wPhilips_PHP,
		wPhilips_HKD,
		wPhilips_CNY,
		wAust_AUD,
		wAust_HKD,
		wAust_CNY,
		wKorea_KRW,
		wKorea_CNY
	)
	SELECT 
		estds.wAgentCodeIn,
		estds.wProcessType,
		sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' THEN estds.wPoint ELSE 0 END)) AS wMacau_HKD_Share,
		sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '1' THEN estds.wPoint ELSE 0 END)) AS wMacau_HKD_NonShare,
		sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' THEN estds.wPoint ELSE 0 END)) AS wMacau_CNY_Share,
		sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '1' THEN estds.wPoint ELSE 0 END)) AS wMacau_CNY_NonShare,
		sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) AS wPhilips_PHP,
		sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) AS wPhilips_HKD,
		sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) AS wPhilips_CNY,
		sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) AS wAust_AUD,
		sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) AS wAust_HKD,
		sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) AS wAust_CNY,
		sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) AS wKorea_KRW,
		sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) AS wKorea_CNY
	FROM dbo.eSettleTran_TryRun esttr WITH (NOLOCK)
	INNER JOIN dbo.eSettleTranDtlSum_TryRun estds WITH (NOLOCK)
		ON esttr.wGuid = estds.wGuid
			AND estds.wAgentCodeIn = esttr.wAgentCodeIn
			AND estds.wSettleTranNo = esttr.wSettleTranNo
	INNER JOIN #sAgentSMSLst a
		on a.wAgentCodeIn = esttr.wAgentCodeIn
	WHERE 
		esttr.wYearMth = @sSettleYearMth
		AND estds.wProcessType IN ('BONUS_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'BF_TELB_POINT', 'CUR_TELB_POINT')
		AND estds.wTranType = 'H_PointExpDtl'
	GROUP BY 
		estds.wAgentCodeIn,
		estds.wProcessType

	----------------------------------------------------------------------
	-- Transform and insert expense data in temp table
	INSERT INTO #sPointExpList
	(
		wAgentCodeIn,
		wProcessType,
		wMacau_HKD_Share,
		wMacau_HKD_NonShare,
		wMacau_CNY_Share,
		wMacau_CNY_NonShare,
		wPhilips_PHP,
		wPhilips_HKD,
		wPhilips_CNY,
		wAust_AUD,
		wAust_HKD,
		wAust_CNY,
		wKorea_KRW,
		wKorea_CNY
	)
	SELECT 
		estds.wAgentCodeIn,
		estds.wProcessType,
		sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' AND estds.wPoint = 0 THEN estds.wExpense 
					WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' AND estds.wPoint < 0 THEN estds.wPoint * -1 
					ELSE 0 END)) AS wMacau_HKD_Share,
		sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '1' AND estds.wPoint = 0 THEN estds.wExpense 
					WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '1' AND estds.wPoint < 0 THEN estds.wPoint * -1 
					ELSE 0 END)) AS wMacau_HKD_NonShare,
		sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' AND estds.wPoint = 0 THEN estds.wExpense 
					WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' AND estds.wPoint < 0 THEN estds.wPoint * -1 
					ELSE 0 END)) AS wMacau_CNY_Share,
		sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '1' AND estds.wPoint = 0 THEN estds.wExpense 
					WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '1' AND estds.wPoint < 0 THEN estds.wPoint * -1 
					ELSE 0 END)) AS wMacau_CNY_NonShare,
		sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' AND estds.wPoint = 0 THEN estds.wExpense 
					WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' AND estds.wPoint < 0 THEN estds.wPoint * -1 
					ELSE 0 END)) AS wPhilips_PHP,
		sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' AND estds.wPoint = 0 THEN estds.wExpense 
					WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' AND estds.wPoint < 0 THEN estds.wPoint * -1 
					ELSE 0 END)) AS wPhilips_HKD,
		sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' AND estds.wPoint = 0 THEN estds.wExpense
					WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' AND estds.wPoint < 0 THEN estds.wPoint * -1  
					ELSE 0 END)) AS wPhilips_CNY,
		sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' AND estds.wPoint = 0 THEN estds.wExpense 
					WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' AND estds.wPoint < 0 THEN estds.wPoint * -1  
					ELSE 0 END)) AS wAust_AUD,
		sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' AND estds.wPoint = 0 THEN estds.wExpense 
					WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' AND estds.wPoint < 0 THEN estds.wPoint * -1  
					ELSE 0 END)) AS wAust_HKD,
		sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' AND estds.wPoint = 0 THEN estds.wExpense 
					WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' AND estds.wPoint < 0 THEN estds.wPoint * -1  
					ELSE 0 END)) AS wAust_CNY,
		sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' AND estds.wPoint = 0 THEN estds.wExpense 
					WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' AND estds.wPoint < 0 THEN estds.wPoint * -1  
					ELSE 0 END)) AS wKorea_KRW,
		sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'HKD' AND estds.wPoint = 0 THEN estds.wExpense 
					WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'HKD' AND estds.wPoint < 0 THEN estds.wPoint * -1  
					ELSE 0 END)) AS wKorea_CNY
	FROM dbo.eSettleTran_TryRun esttr WITH (NOLOCK)
	INNER JOIN dbo.eSettleTranDtlSum_TryRun estds WITH (NOLOCK)
		ON esttr.wGuid = estds.wGuid
			AND estds.wAgentCodeIn = esttr.wAgentCodeIn
			AND estds.wSettleTranNo = esttr.wSettleTranNo
	INNER JOIN #sAgentSMSLst a
		on a.wAgentCodeIn = esttr.wAgentCodeIn
	WHERE 
		esttr.wYearMth = @sSettleYearMth			
		AND estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP')
		AND estds.wTranType = 'H_PointExpDtl'
	GROUP BY 
		estds.wAgentCodeIn,
		estds.wProcessType
		
	----------------------------------------------------------------------
	-- EXP_REMAIN
	;WITH cteBeforeDeduceExp AS (
		SELECT 
			estds.wAgentCodeIn,
			esttr.wLocationGrp,
			estds.wProcessType,
			estds.wDrinkGrp,
			estds.wCurrCode,
			SUM(estds.wExpense) AS wExpense
		FROM dbo.eSettleTran_TryRun esttr WITH (NOLOCK)
		INNER JOIN dbo.eSettleTranDtlSum_TryRun estds WITH (NOLOCK)
			ON esttr.wGuid = estds.wGuid
				AND estds.wAgentCodeIn = esttr.wAgentCodeIn
				AND estds.wSettleTranNo = esttr.wSettleTranNo
		INNER JOIN #sAgentSMSLst a
			on a.wAgentCodeIn = esttr.wAgentCodeIn
		WHERE esttr.wYearMth = @sSettleYearMth				
			AND estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD')
			AND estds.wTranType = 'H_PointExpDtl'
		GROUP BY estds.wAgentCodeIn,
			esttr.wLocationGrp,
			estds.wProcessType,
			estds.wDrinkGrp,
			estds.wCurrCode
	), cteDeduceExp AS (
		SELECT 
			estds.wAgentCodeIn,
			esttr.wLocationGrp,
			estds.wProcessType,
			estds.wDrinkGrp,
			estds.wCurrCode,
			SUM(estds.wExpense) AS wExpense
		FROM dbo.eSettleTran_TryRun esttr WITH (NOLOCK)
		INNER JOIN dbo.eSettleTranDtlSum_TryRun estds WITH (NOLOCK)
			ON esttr.wGuid = estds.wGuid
				AND estds.wAgentCodeIn = esttr.wAgentCodeIn
				AND estds.wSettleTranNo = esttr.wSettleTranNo
		INNER JOIN #sAgentSMSLst a
			on a.wAgentCodeIn = esttr.wAgentCodeIn
		WHERE 
			esttr.wYearMth = @sSettleYearMth
			AND estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD')
			AND estds.wTranType = 'H_PointDeExp'
			AND esttr.wSettleTranNo = estds.wRelateSettleTranNo
		GROUP BY 
			estds.wAgentCodeIn,
			esttr.wLocationGrp,
			estds.wProcessType,
			estds.wDrinkGrp,
			estds.wCurrCode
	)
	INSERT INTO #sPointExpList
	(
		wAgentCodeIn,
		wProcessType,
		wMacau_HKD_Share,
		wMacau_HKD_NonShare,
		wMacau_CNY_Share,
		wMacau_CNY_NonShare,
		wPhilips_PHP,
		wPhilips_HKD,
		wPhilips_CNY,
		wAust_AUD,
		wAust_HKD,
		wAust_CNY,
		wKorea_KRW,
		wKorea_CNY
	)
	SELECT 
		cbde.wAgentCodeIn,
		'EXP_REMAIN' AS wProcessType,
		sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'HKD' AND cbde.wDrinkGrp = '0' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wMacau_HKD_Share,
		sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'HKD' AND cbde.wDrinkGrp = '1' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wMacau_HKD_NonShare,
		sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'CNY' AND cbde.wDrinkGrp = '0' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wMacau_CNY_Share,
		sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'CNY' AND cbde.wDrinkGrp = '1' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wMacau_CNY_NonShare,
		sum((CASE WHEN cbde.wLocationGrp IN ('philip01', 'philip02') AND cbde.wCurrCode = 'PHP' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wPhilips_PHP,
		sum((CASE WHEN cbde.wLocationGrp IN ('philip01', 'philip02') AND cbde.wCurrCode = 'HKD' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wPhilips_HKD,
		sum((CASE WHEN cbde.wLocationGrp IN ('philip01', 'philip02') AND cbde.wCurrCode = 'CNY' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wPhilips_CNY,
		sum((CASE WHEN cbde.wLocationGrp = 'aust01' AND cbde.wCurrCode = 'AUD' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wAust_AUD,
		sum((CASE WHEN cbde.wLocationGrp = 'aust01' AND cbde.wCurrCode = 'HKD' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wAust_HKD,
		sum((CASE WHEN cbde.wLocationGrp = 'aust01' AND cbde.wCurrCode = 'CNY' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wAust_CNY,
		sum((CASE WHEN cbde.wLocationGrp = 'kor01' AND cbde.wCurrCode = 'KRW' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wKorea_KRW,
		sum((CASE WHEN cbde.wLocationGrp = 'kor01' AND cbde.wCurrCode = 'HKD' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wKorea_CNY
	FROM cteBeforeDeduceExp cbde
	LEFT JOIN cteDeduceExp cde
		ON cbde.wAgentCodeIn = cde.wAgentCodeIn
			and cbde.wLocationGrp = cde.wLocationGrp
			AND cbde.wProcessType = cde.wProcessType
			AND cbde.wDrinkGrp = cde.wDrinkGrp
			AND cbde.wCurrCode = cde.wCurrCode
	GROUP BY 
		cbde.wAgentCodeIn

	----------------------------------------------------------------------
	-- POINT_REMAIN
	;WITH cteBeforeDeduceExp AS (
		SELECT 
			estds.wAgentCodeIn,
			esttr.wLocationGrp,
			estds.wProcessType,
			estds.wDrinkGrp,
			estds.wCurrCode,
			SUM(estds.wPoint) AS wPoint
		FROM dbo.eSettleTran_TryRun esttr WITH (NOLOCK)
		INNER JOIN dbo.eSettleTranDtlSum_TryRun estds WITH (NOLOCK)
			ON esttr.wGuid = estds.wGuid
				AND estds.wAgentCodeIn = esttr.wAgentCodeIn
				AND estds.wSettleTranNo = esttr.wSettleTranNo
		INNER JOIN #sAgentSMSLst a
			on a.wAgentCodeIn = esttr.wAgentCodeIn
		WHERE 
			esttr.wYearMth = @sSettleYearMth
			AND estds.wProcessType IN ('BONUS_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'BF_TELB_POINT', 'CUR_TELB_POINT')
			AND estds.wTranType = 'H_PointExpDtl'
		GROUP BY estds.wAgentCodeIn,
			esttr.wLocationGrp,
			estds.wProcessType,
			estds.wDrinkGrp,
			estds.wCurrCode
	), cteDeduceExp AS (
		SELECT 
			estds.wAgentCodeIn,
			esttr.wLocationGrp,
			estds.wProcessType,
			estds.wDrinkGrp,
			estds.wCurrCode,
			SUM(estds.wPoint) AS wPoint
		FROM dbo.eSettleTran_TryRun esttr WITH (NOLOCK)
		INNER JOIN dbo.eSettleTranDtlSum_TryRun estds WITH (NOLOCK)
			ON esttr.wGuid = estds.wGuid
				AND estds.wAgentCodeIn = esttr.wAgentCodeIn
				AND estds.wSettleTranNo = esttr.wSettleTranNo
		INNER JOIN #sAgentSMSLst a
			on a.wAgentCodeIn = esttr.wAgentCodeIn
		WHERE 
			esttr.wYearMth = @sSettleYearMth
			AND estds.wProcessType IN ('BONUS_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'BF_TELB_POINT', 'CUR_TELB_POINT')
			AND estds.wTranType = 'H_PointDeExp'
			AND esttr.wSettleTranNo = estds.wRelateSettleTranNo
		GROUP BY 
			estds.wAgentCodeIn,
			esttr.wLocationGrp,
			estds.wProcessType,
			estds.wDrinkGrp,
			estds.wCurrCode
	)
	INSERT INTO #sPointExpList
	(
		wAgentCodeIn,
		wProcessType,
		wMacau_HKD_Share,
		wMacau_HKD_NonShare,
		wMacau_CNY_Share,
		wMacau_CNY_NonShare,
		wPhilips_PHP,
		wPhilips_HKD,
		wPhilips_CNY,
		wAust_AUD,
		wAust_HKD,
		wAust_CNY,
		wKorea_KRW,
		wKorea_CNY
	)
	SELECT 
		cbde.wAgentCodeIn,
		'POINT_REMAIN' AS wProcessType,
		sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'HKD' AND cbde.wDrinkGrp = '0' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wMacau_HKD_Share,
		sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'HKD' AND cbde.wDrinkGrp = '1' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wMacau_HKD_NonShare,
		sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'CNY' AND cbde.wDrinkGrp = '0' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wMacau_CNY_Share,
		sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'CNY' AND cbde.wDrinkGrp = '1' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wMacau_CNY_NonShare,
		sum((CASE WHEN cbde.wLocationGrp IN ('philip01', 'philip02') AND cbde.wCurrCode = 'PHP' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wPhilips_PHP,
		sum((CASE WHEN cbde.wLocationGrp IN ('philip01', 'philip02') AND cbde.wCurrCode = 'HKD' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wPhilips_HKD,
		sum((CASE WHEN cbde.wLocationGrp IN ('philip01', 'philip02') AND cbde.wCurrCode = 'CNY' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wPhilips_CNY,
		sum((CASE WHEN cbde.wLocationGrp = 'aust01' AND cbde.wCurrCode = 'AUD' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wAust_AUD,
		sum((CASE WHEN cbde.wLocationGrp = 'aust01' AND cbde.wCurrCode = 'HKD' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wAust_HKD,
		sum((CASE WHEN cbde.wLocationGrp = 'aust01' AND cbde.wCurrCode = 'CNY' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wAust_CNY,
		sum((CASE WHEN cbde.wLocationGrp = 'kor01' AND cbde.wCurrCode = 'KRW' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wKorea_KRW,
		sum((CASE WHEN cbde.wLocationGrp = 'kor01' AND cbde.wCurrCode = 'CNY' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wKorea_CNY
	FROM cteBeforeDeduceExp cbde
	LEFT JOIN cteDeduceExp cde
		ON cbde.wAgentCodeIn = cde.wAgentCodeIn
			and cbde.wLocationGrp = cde.wLocationGrp
			AND cbde.wProcessType = cde.wProcessType
			AND cbde.wDrinkGrp = cde.wDrinkGrp
			AND cbde.wCurrCode = cde.wCurrCode
	GROUP BY 
		cbde.wAgentCodeIn


	;With ctePointExpSum 
	AS (
		select 
			pel.wAgentCodeIn,

			-- 積分
			SUM(case when pel.wProcessType in ( 'Bonus', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'BF_TELB_POINT', 'CUR_TELB_POINT' ) then pel.wMacau_HKD_Share + pel.wAust_HKD + pel.wPhilips_HKD
				else 0 end) as wPointHKD_Share,			  
			SUM(case when pel.wProcessType in ( 'Bonus', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'BF_TELB_POINT', 'CUR_TELB_POINT' ) then pel.wMacau_HKD_NonShare else 0 end) as wPointHKD_NonShare,
			SUM(case when pel.wProcessType in ( 'Bonus', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'BF_TELB_POINT', 'CUR_TELB_POINT' ) then pel.wMacau_CNY_Share + pel.wAust_CNY + pel.wKorea_CNY + pel.wPhilips_CNY
				else 0 end) as wPointCNY_Share,			  
			SUM(case when pel.wProcessType in ( 'Bonus', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'BF_TELB_POINT', 'CUR_TELB_POINT' ) then pel.wMacau_CNY_NonShare else 0 end) as wPointCNY_NonShare,
			SUM(case when pel.wProcessType in ( 'Bonus', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'BF_TELB_POINT', 'CUR_TELB_POINT' ) then pel.wAust_AUD else 0 end) as wPointAUD,
			SUM(case when pel.wProcessType in ( 'Bonus', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'BF_TELB_POINT', 'CUR_TELB_POINT' ) then pel.wPhilips_PHP else 0 end) as wPointPHP,


			-- 消費數
			SUM(case when pel.wProcessType = 'CUR_EXP' then pel.wMacau_HKD_Share + pel.wAust_HKD + pel.wPhilips_HKD
				else 0 end) as wExpHKD_Share,
			SUM(case when pel.wProcessType = 'CUR_EXP' then pel.wMacau_HKD_NonShare else 0 end) as wExpHKD_NonShare,
			SUM(case when pel.wProcessType = 'CUR_EXP' then pel.wMacau_CNY_Share + pel.wAust_CNY + pel.wKorea_CNY + pel.wPhilips_CNY
				else 0 end) as wExpCNY_Share,
			SUM(case when pel.wProcessType = 'CUR_EXP' then pel.wMacau_CNY_NonShare else 0 end) as wExpCNY_NonShare,
			SUM(case when pel.wProcessType = 'CUR_EXP' then pel.wAust_AUD else 0 end) as wExpAUD,
			SUM(case when pel.wProcessType = 'CUR_EXP' then pel.wPhilips_PHP else 0 end) as wExpPHP,
			SUM(case when pel.wProcessType = 'CUR_EXP' then pel.wKorea_KRW else 0 end) as wExpKRW,

			-- 卡消費
			SUM(case when pel.wProcessType = 'CUR_EXP_CARD' then pel.wMacau_HKD_Share else 0 end) as wExpCard,


			-- 前累欠費
			SUM(case when pel.wProcessType = 'BF_EXP' then pel.wMacau_HKD_Share + pel.wAust_HKD + pel.wPhilips_HKD + pel.wMacau_HKD_NonShare
				else 0 end) as wBfExpHKD,			
			SUM(case when pel.wProcessType = 'BF_EXP' then pel.wMacau_CNY_Share + pel.wAust_CNY + pel.wKorea_CNY + pel.wPhilips_CNY + pel.wMacau_CNY_NonShare
				else 0 end) as wBfExpCNY,
			SUM(case when pel.wProcessType = 'BF_EXP' then pel.wAust_AUD else 0 end) as wBfExpAUD,
			SUM(case when pel.wProcessType = 'BF_EXP' then pel.wPhilips_PHP else 0 end) as wBfExpPHP,
			SUM(case when pel.wProcessType = 'BF_EXP' then pel.wKorea_KRW else 0 end) as wBfExpKRW
		from #sPointExpList pel
		group by 
			pel.wAgentCodeIn
	)
	select 
		@sDate as wDate,
		CASE WHEN @sSettleYearMth = @sYearMth THEN '' ELSE @sSettleYearMth END AS wSettleYearMth,
		rs.wAgentCodeIn, 
		ma.wAgentCode,		

		-- 轉碼數		
		ISNULL(wMonthlyRollAmt_HKD, 0) as wMonthlyRollAmt_HKD,
		ISNULL(wMonthlyRollAmt_CNY, 0) as wMonthlyRollAmt_CNY,
		ISNULL(wMonthlyRollAmt_PHP, 0) as wMonthlyRollAmt_PHP,
		ISNULL(wMonthlyRollAmt_AUD, 0) as wMonthlyRollAmt_AUD,
		ISNULL(wMonthlyRollAmt_KRW, 0) as wMonthlyRollAmt_KRW,
		ISNULL(wMonthlyRollAmt_KRW, 0) as wMonthlyRollAmt_TWD,
		ISNULL(wMonthlyRollAmt_KRW, 0) as wMonthlyRollAmt_USD,
		ISNULL(CONVERT(NUMERIC(22, 4), wCMonthlyRollAmt), 0) as wCMonthlyRollAmt,		

		-- 積分
		ISNULL(wPointHKD_Share, 0) as wPointHKD_Share,
		ISNULL(wPointHKD_NonShare, 0) as wPointHKD_NonShare,
		ISNULL(wPointCNY_Share, 0) as wPointCNY_Share,
		ISNULL(wPointCNY_NonShare, 0) as wPointCNY_NonShare,
		ISNULL(wPointAUD, 0) as wPointAUD,
		ISNULL(wPointPHP, 0) as wPointPHP,

		-- 消費數
		ISNULL(wExpHKD_Share, 0) as wExpHKD_Share,
		ISNULL(wExpHKD_NonShare, 0) as wExpHKD_NonShare,
		ISNULL(wExpCNY_Share, 0) as wExpCNY_Share,
		ISNULL(wExpCNY_NonShare, 0) as wExpCNY_NonShare,
		ISNULL(wExpAUD, 0) as wExpAUD,
		ISNULL(wExpPHP, 0) as wExpPHP,
		ISNULL(wExpKRW, 0) as wExpKRW,

		-- 卡消費
		ISNULL(wExpCard, 0) as wExpCard,

		-- 前累欠費
		ISNULL(wBfExpHKD, 0) as wBfExpHKD,
		ISNULL(wBfExpCNY, 0) as wBfExpCNY,
		ISNULL(wBfExpAUD, 0) as wBfExpAUD,
		ISNULL(wBfExpPHP, 0) as wBfExpPHP,
		ISNULL(wBfExpKRW, 0) as wBfExpKRW
	from #sRollSum rs
	inner join ctePointExpSum pes
		on pes.wAgentCodeIn = rs.wAgentCodeIn
	inner join mAgent ma
		on ma.wAgentCodeIn = rs.wAgentCodeIn


	--IF OBJECT_ID('tempdb..#RollSum') IS NOT NULL
	--	DROP TABLE #RollSum

	IF OBJECT_ID('tempdb..#sAgentLst') IS NOT NULL
		DROP TABLE #sAgentLst
     IF OBJECT_ID('tempdb..#sAgentSMSLst') IS NOT NULL
		DROP TABLE #sAgentSMSLst
	IF OBJECT_ID('tempdb..#sPointExpList') IS NOT NULL
		DROP TABLE #sPointExpList
	IF OBJECT_ID('tempdb..#sRollSum') IS NOT NULL
		DROP TABLE #sRollSum
END





GO
