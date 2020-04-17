SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDailyExpSMSPointBal]
(
	@pAgentCodeIn varchar(14),
	@pLocationGrp VARCHAR(15),
	@pDate DateTime
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sDefaultMainCompNo INT
	DECLARE @sDefaultMainCageCodeIn VARCHAR(14)
	DECLARE @sYear AS VARCHAR(4)
	DECLARE @sMonth AS VARCHAR(2)
	DECLARE @sYearMth AS VARCHAR(6)
	DECLARE @sSettleYearMth AS VARCHAR(6)
	--DECLARE @sNewCutOffYearMth AS VARCHAR(6)
	Declare @sMthEndCount int

	DECLARE @sBFTranLst TABLE (
		wAgentCodeIn VARCHAR(14),
		wLocationGrp VARCHAR(15),
		wDrinkGrp CHAR(1) not null,
		wCurrCode VARCHAR(3),
		wAmount NUMERIC(22, 4) not null,
		wExpirePeriod VARCHAR(6)
	)
	--select * from @sBFTranLst return

	CREATE TABLE #sAgentLst (
		wAgentCodeIn varchar(14)
		UNIQUE Clustered (wAgentCodeIn)
	)

	CREATE TABLE #sAgentSMSLst (
		wAgentCodeIn varchar(14)
		UNIQUE Clustered (wAgentCodeIn)
	)

	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, @pLocationGrp)
	Select  @sDefaultMainCageCodeIn = wCageCodeIn From mCage Where wCompNo = @sDefaultMainCompNo and wCageCode ='001'

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONVERT(DATE, @pDate))
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArcheRollTran VARCHAR(1),
				@sUseArcheExpTran VARCHAR(1),
				@sUseArcheSettleTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONVERT(DATE, @pDate);
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime, -- varchar(20)
							@pUseArch = @sUseArcheRollTran OUTPUT;


		SET @sTable = 'eExpTran'
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime, -- varchar(20)
							@pUseArch = @sUseArcheExpTran OUTPUT;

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
		;WITH cteAllRollTranDtl AS
		(
			Select wAgentCodeIn, wCompNo, wCageCodeIn, wDate from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
			UNION ALL
			Select wAgentCodeIn, wCompNo, wCageCodeIn, wDate from dbo.eRollTranDtl WITH (nolock)
		)
		Insert into #sAgentSMSLst ( wAgentCodeIn )
		SELECT DISTINCT
			rtd.wAgentCodeIn
		FROM cteAllRollTranDtl rtd
		INNER JOIN mCompany mc
			ON rtd.wCompNo = mc.wCompNo
		INNER JOIN mCage cg
			ON cg.wCageCodeIn = rtd.wCageCodeIn
		inner join #sAgentLst ml
			on ml.wAgentCodeIn = rtd.wAgentCodeIn
		WHERE 
			CONVERT(DATE, wDate) = CONVERT(DATE, @pDate)
	
		--------



		;WITH　cteAllExpTran AS 
		(
			 SELECT wAgentCodeIn, wCompNo, wCageCodeIn, wDate FROM dbo.eExpTran AS eet
			 UNION ALL
			 SELECT wAgentCodeIn, wCompNo, wCageCodeIn, wDate FROM arch.vwExpTran AS vet WHERE @sUseArcheExpTran = 'Y'
		)
		Insert into #sAgentSMSLst ( wAgentCodeIn )
		SELECT DISTINCT
			e.wAgentCodeIn
		FROM cteAllExpTran e
		INNER JOIN mCompany mc
			ON e.wCompNo = mc.wCompNo
		INNER JOIN mCage cg
			ON cg.wCageCodeIn = e.wCageCodeIn
		inner join #sAgentLst ml
			on ml.wAgentCodeIn = e.wAgentCodeIn
		left join #sAgentSMSLst sml
			on sml.wAgentCodeIn = e.wAgentCodeIn
		WHERE 
			CONVERT(DATE, wDate) = CONVERT(DATE, @pDate)
			AND sml.wAgentCodeIn is null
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
				max(wDate) as wDate, wCompNo, wCageCodeIn
			from eCompShift
			where 
				wComplete = 0
				and wCompNo = @sDefaultMainCompNo
				and wCageCodeIn = @sDefaultMainCageCodeIn
			group by wCompNo, wCageCodeIn) cs
		on c.wCompNo = cs.wCompNo AND cg.wCageCodeIn = cs.wCageCodeIn
	WHERE
		wStartDate <= CONVERT(DATE,cs.wDate)
		AND wEndDate >= CONVERT(DATE,cs.wDate)

	set @sSettleYearMth = case when CONVERT(int,@sMonth) -1 < 1 then CAST(CONVERT(int,@sYear) - 1 AS VARCHAR(4)) else @sYear end +
						  case when CONVERT(int,@sMonth) -1 < 1 then '12' else RIGHT('00'+CAST(CONVERT(int,@sMonth) -1 AS VARCHAR(2)),2)  end

	--SET @sNewCutOffYearMth = CASE when CONVERT(int,@sMonth) +1 > 12 then CAST(CONVERT(int,@sYear) + 1 AS VARCHAR(4)) else @sYear end +
	--						 CASE when CONVERT(int,@sMonth) +1 > 12 then '1' else RIGHT('00'+CAST(CONVERT(int,@sMonth) +1 AS VARCHAR(2)),2)  END
    
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sSettleYearMth, '01'))

		SET @sTable = 'eSettleTran';
		SET @sDateTime = CONCAT(@sSettleYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime, -- varchar(20)
							@pUseArch = @sUseArcheSettleTran OUTPUT;
								
	--- Check if month end exist
	;WITH cteAllSettleTran AS (
	   SELECT wYearMth, wSettleLineGrp FROM dbo.eSettleTran AS est
	   UNION ALL
	   SELECT wYearMth, wSettleLineGrp FROM arch.vwSettleTran AS vst WHERE @sUseArcheSettleTran = 'Y'
     )
	Select @sMthEndCount=COUNT(*)
			From cteAllSettleTran s 
		Where s.wYearMth = @sSettleYearMth And s.wSettleLineGrp=''

	if (@sMthEndCount > 0) begin
		set @sSettleYearMth = @sYearMth
	end

	/*
	-- Get 月結扣分
	SELECT 
		ROW_NUMBER() over (order by estds.wAgentCodeIn ) as RowID,
		estds.wAgentCodeIn,
		esttr.wLocationGrp,
		estds.wDrinkGrp,
		estds.wCurrCode,
		SUM(estds.wPoint) AS wPoint
	into #DeduceExp
	FROM dbo.eSettleTran_TryRun esttr WITH (NOLOCK)
	INNER JOIN dbo.eSettleTranDtlSum_TryRun estds WITH (NOLOCK)
		ON esttr.wGuid = estds.wGuid
			AND estds.wAgentCodeIn = esttr.wAgentCodeIn
			AND estds.wSettleTranNo = esttr.wSettleTranNo
	INNER JOIN @AgentSMSLst a
		on a.wAgentCodeIn = esttr.wAgentCodeIn
	WHERE 
		esttr.wYearMth = @sSettleYearMth		
		AND estds.wProcessType IN ('BONUS_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT')
		AND estds.wTranType = 'H_PointDeExp'
		AND esttr.wSettleTranNo = estds.wRelateSettleTranNo
	GROUP BY estds.wAgentCodeIn,
		esttr.wLocationGrp,
		estds.wDrinkGrp,
		estds.wCurrCode

	;WITH cteCurrPoint AS (
		-- 本月分
		SELECT 
			estds.wAgentCodeIn,
			esttr.wLocationGrp,
			estds.wDrinkGrp,
			estds.wCurrCode,
			SUM(estds.wPoint) AS wAmount,
			@sNewCutOffYearMth AS wExpirePeriod
		FROM dbo.eSettleTran_TryRun esttr WITH (NOLOCK)
		INNER JOIN dbo.eSettleTranDtlSum_TryRun estds WITH (NOLOCK)
			ON esttr.wGuid = estds.wGuid
				AND estds.wAgentCodeIn = esttr.wAgentCodeIn
				AND estds.wSettleTranNo = esttr.wSettleTranNo
		INNER JOIN @AgentSMSLst a
			on a.wAgentCodeIn = esttr.wAgentCodeIn
		WHERE 
			esttr.wYearMth = @sSettleYearMth		
			AND estds.wProcessType IN ('CURRENT_POINT')
			AND estds.wTranType = 'H_PointExpDtl'
			AND esttr.wSettleTranNo = estds.wRelateSettleTranNo
		GROUP BY estds.wAgentCodeIn,
			esttr.wLocationGrp,
			estds.wDrinkGrp,
			estds.wCurrCode

		UNION
        
		-- eBFTran
		select			
			bf.wAgentCodeIn,
			m.wLocationGrp,
			m.wDrinkGrp,
			bf.wCurrCode,
			sum(isnull(bf.wInAmt, 0) - isnull(bf.wTotSetAmt, 0)) as wAmount,
			case when m.wDrinkGrp = '1' then '' else bf.wExpirePeriod end as wExpirePeriod
		from eBFTran bf
		inner join mCompany m
			on m.wCompNo = bf.wCompNo
		INNER JOIN @AgentSMSLst a
			on a.wAgentCodeIn = bf.wAgentCodeIn
		where 
			bf.wActionType = ''
			and bf.wItemGrp = 'DRINK'
			and bf.wStatus = 'O'
			and (bf.wExpirePeriod >= @sSettleYearMth
			or bf.wExpirePeriod = '')
			and (isnull(bf.wInAmt, 0) - isnull(bf.wTotSetAmt, 0)) <> 0
		group by
			bf.wAgentCodeIn,
			m.wLocationGrp,
			m.wDrinkGrp,
			bf.wCurrCode,
			bf.wExpirePeriod
	)
	-- Total分
	select
		ROW_NUMBER() over (ORDER BY wAgentCodeIn, wExpirePeriod) as RowID, 
		wAgentCodeIn,
		wLocationGrp,
		wDrinkGrp,
		wCurrCode,
		sum(wAmount) as wAmount,
		wExpirePeriod
	into #BFTranLst
	from cteCurrPoint cf	
	group by
		wAgentCodeIn,
		wLocationGrp,
		wDrinkGrp,
		wCurrCode,
		wExpirePeriod
	order by 
		wAgentCodeIn,
		wExpirePeriod


	DECLARE @sLoopDeduceExpStart int;
	DECLARE @sLoopDeduceExpCount int;
	select @sLoopDeduceExpCount = COUNT(*) from #DeduceExp

	SET @sLoopDeduceExpStart = 1
	WHILE @sLoopDeduceExpStart <= @sLoopDeduceExpCount
	BEGIN
		DECLARE @sAgentCodeIn varchar(14);
		DECLARE @sLocation varchar(15);
		DECLARE @sDrinkGrp int;
		DECLARE @sCurrCode varchar(3);
		DECLARE @sPoint NUMERIC(22, 4);

		DECLARE @cuPoint NUMERIC(22, 4);

		select 
			@sAgentCodeIn = wAgentCodeIn,
			@sLocation = wLocationGrp,
			@sDrinkGrp = wDrinkGrp,
			@sCurrCode = wCurrCode,
			@sPoint = wPoint
		from #DeduceExp where RowID = @sLoopDeduceExpStart

		DECLARE @sLoopBFTranStart int;
		DECLARE @sLoopBFTranCount int;

		select 
		@sLoopBFTranCount = count(*), @sLoopBFTranStart = min(RowID) 
		from #BFTranLst bfl
		where 
			bfl.wAgentCodeIn = @sAgentCodeIn
			and bfl.wLocationGrp = @sLocation
			and bfl.wDrinkGrp = @sDrinkGrp
			and bfl.wCurrCode = @sCurrCode

		set @sLoopBFTranCount = @sLoopBFTranCount + @sLoopBFTranStart
		WHILE @sLoopBFTranStart < @sLoopBFTranCount and @sPoint > 0
		BEGIN
			select @cuPoint = wAmount from #BFTranLst where RowID = @sLoopBFTranStart

			if (@cuPoint - @sPoint < 0) begin				
				set @sPoint = @sPoint - @cuPoint
				set @cuPoint = 0
			end else begin
				set @cuPoint = @cuPoint - @sPoint
				set @sPoint = 0
			end

			update #BFTranLst set wAmount = @cuPoint where RowID = @sLoopBFTranStart
			set @sLoopBFTranStart = @sLoopBFTranStart + 1
		END

		set @sLoopDeduceExpStart = @sLoopDeduceExpStart + 1;
	end
	
	;WITH cteBFTranLst 
	AS (
		select 
			wAgentCodeIn,
			case when wLocationGrp <> 'aust01' then '' else wLocationGrp end wLocationGrp,
			case when wCurrCode = 'PHP' then '0' else CONVERT(char(1), wDrinkGrp) end as wDrinkGrp,
			wCurrCode,
			wAmount,
			CONVERT(varchar(6), wExpirePeriod) as wExpirePeriod
		from #BFTranLst 
		where 
			wAmount > 0		
	)
	select 
		wAgentCodeIn,
		wLocationGrp,
		wDrinkGrp,
		wCurrCode,
		SUM(wAmount) as wAmount,
		wExpirePeriod
	from cteBFTranLst 
	group by
		wAgentCodeIn,
		wLocationGrp,
		wDrinkGrp,
		wCurrCode,
		wExpirePeriod
	*/

	;WITH cteBFTranLst 
	AS (
	SELECT 
		sptr.wAgentCodeIn,
		case when sptr.wLocationGrp <> 'aust01' then '' else sptr.wLocationGrp end wLocationGrp,
		case when sptr.wCurrCode = 'PHP' then '0' else CONVERT(char(1), sptr.wDrinkGrp) end as wDrinkGrp,
		sptr.wCurrCode,
		CASE WHEN (sptr.wDrinkGrp = 0) THEN
			sptr.wDrinkShare - sptr.wDrinkShareSettle
		ELSE
			sptr.wDrinkNonShare - sptr.wDrinkNonShareSettle
		END AS wAmount,
		sptr.wExpirePeriod
	FROM eSettleTranPointSum_TryRun sptr
	INNER JOIN #sAgentSMSLst a
			on a.wAgentCodeIn = sptr.wAgentCodeIn
	WHERE 
		sptr.wSettleYearMth = @sSettleYearMth
		AND (sptr.wExpirePeriod >= @sSettleYearMth OR sptr.wExpirePeriod = '' )
	)
	SELECT 
		wAgentCodeIn,
		wLocationGrp,
		wDrinkGrp,
		wCurrCode,
		SUM(wAmount) AS wAmount,
		wExpirePeriod
	FROM cteBFTranLst
	where 
		wAmount > 0
	GROUP BY
		wAgentCodeIn,
		wLocationGrp,
		wDrinkGrp,
		wCurrCode,
		wExpirePeriod


	--IF OBJECT_ID('tempdb..#BFTranLst') IS NOT NULL
	--	DROP TABLE #BFTranLst

	--IF OBJECT_ID('tempdb..#DeduceExp') IS NOT NULL
	--	DROP TABLE #DeduceExp

	IF OBJECT_ID('tempdb..#sAgentLst') IS NOT NULL
		DROP TABLE #sAgentLst
			
	IF OBJECT_ID('tempdb..#sAgentSMSLst') IS NOT NULL
		DROP TABLE #sAgentSMSLst

END
GO
