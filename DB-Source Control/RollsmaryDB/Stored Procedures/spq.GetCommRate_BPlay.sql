SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCommRate_BPlay]
(
	/*
		EXEC spq.GetCommRate_BPlay @pCompNo = 30,         -- int
                           @pCageCodeIn = '3000000001',    -- varchar(14)
                           @pYearMth = '201810',       -- varchar(6)
                           @pAgentCodeIn = '9500030021',   -- varchar(14)
                           @pDnAgentCodeIn = '9500030021', -- varchar(14)
                           @pLocationGrp = 'philip02',   -- varchar(15)
                           @pGetAll = 'Y',        -- varchar(1)
                           @pGetCompDefault = 'Y' -- varchar(1)

	*/
	@pCompNo int,
	@pCageCodeIn VARCHAR(14),
    @pYearMth varchar(6),
    @pAgentCodeIn varchar(14),
	@pDnAgentCodeIn varchar(14), -- 如果有入下線, 就指定睇一個下線既數
	@pLocationGrp varchar(15) = '',
	@pGetAll varchar(1),
	@pGetCompDefault VARCHAR(1) = 'Y'
)
AS
BEGIN
	/*
		1. if @pGetAll ='N' And @pAgentCodeIn ='', get Setting which have rolling Tran at @pYearMth Period
		2. if @pGetAll ='N' And @pAgentCodeIn !='', get Setting which have rolling Tran at @pYearMth Period and related to @pAgentCodeIn
		3. if @pGetAll ='Y', get all Setting base on condition
		4. if @pGetAll ='Y' And @pAgentCodeIn !='', get all Setting base on condition and related to @pAgentCodeIn
	*/
	SET NOCOUNT ON

    CREATE TABLE #sCompList_Fn
    (
    	wCompNo INT,
		wCageCodeIn VARCHAR(14)
    );
    CREATE TABLE #sAgentList_Fn
    (
		wCompNo int,
		wCageCodeIn VARCHAR(14),
    	wAgentCodeIn varchar(14),
    	wRollTypeCode varchar(10)
    );	
    CREATE TABLE #sSettleItemSet_Fn
    (
		[RowID] [bigint] NOT NULL,
		[wItemSetCodeIn] [varchar](14)  NOT NULL,
		[wCompNo] [int] NOT NULL,
		[wCageCodeIn] [varchar](14)  NOT NULL,
		[wPeriodCodeIn] [varchar](14)  NOT NULL,
		[wPlayType] [varchar](10) NULL,
		[wChipCode] [varchar](10) NULL,
		[wCurrCode] [varchar](3) NULL,		
		[wSettleType] [varchar](10)  NOT NULL,
		[wType] [varchar](5) NULL,
		[wAgentCodeIn] [varchar](14) NULL,
		[wCompCodeIn] [varchar](14)  NULL,
		[wAgentCodeIn01] [varchar](14)  NULL,
		[wAgentCodeIn02] [varchar](14)  NULL,
		[wAgentCodeIn03] [varchar](14)  NULL,
		[wAgentCodeIn04] [varchar](14)  NULL,
		[wAgentCodeIn05] [varchar](14)  NULL,
		[wAgentCodeIn06] [varchar](14)  NULL,
		[wAgentCodeIn07] [varchar](14)  NULL,
		[wAgentCodeIn08] [varchar](14)  NULL,
		[wAgentCodeIn09] [varchar](14)  NULL,
		[wAgentCodeIn10] [varchar](14)  NULL,
		[wIntroducerCodeIn01] [varchar](14)  NULL,
		[wIntroducerCodeIn02] [varchar](14)  NULL,
		[wRollTypeCode] [varchar](10)  NULL,
		[wCompCommRate] NUMERIC(18,6) NULL,
		[wCommRate01] NUMERIC(18,6) NULL,
		[wCommRate02] NUMERIC(18,6) NULL,
		[wCommRate03] NUMERIC(18,6) NULL,
		[wCommRate04] NUMERIC(18,6) NULL,
		[wCommRate05] NUMERIC(18,6) NULL,
		[wCommRate06] NUMERIC(18,6) NULL,
		[wCommRate07] NUMERIC(18,6) NULL,
		[wCommRate08] NUMERIC(18,6) NULL,
		[wCommRate09] NUMERIC(18,6) NULL,
		[wCommRate10] NUMERIC(18,6) NULL,
		[wIntroCommRate01] NUMERIC(18,6) NULL,
		[wIntroCommRate02] NUMERIC(18,6) NULL,
		[wCompDrinkRate] NUMERIC(18,6) NULL,
		[wDrinkRate01] NUMERIC(18,6) NULL,
		[wDrinkRate02] NUMERIC(18,6) NULL,
		[wDrinkRate03] NUMERIC(18,6) NULL,
		[wDrinkRate04] NUMERIC(18,6) NULL,
		[wDrinkRate05] NUMERIC(18,6) NULL,
		[wDrinkRate06] NUMERIC(18,6) NULL,
		[wDrinkRate07] NUMERIC(18,6) NULL,
		[wDrinkRate08] NUMERIC(18,6) NULL,
		[wDrinkRate09] NUMERIC(18,6) NULL,
		[wDrinkRate10] NUMERIC(18,6) NULL,
		[wIntroDrinkRate01] NUMERIC(18,6) NULL,
		[wIntroDrinkRate02] NUMERIC(18,6) NULL,
		[wLineGrp] nvarchar(10)  NULL,
		[wStatus] varchar(10)  NULL,
		[wRewardsCodeIn01] [varchar](14)  NULL,
		[wRewardsCommRate01] NUMERIC(18,6) NULL,
		[wRewardsDrinkRate01] NUMERIC(18,6) NULL,
		wIsDefault VARCHAR(1)
	);
	CREATE TABLE #sSettleItemSet_DEF
    (
		[RowID] [bigint] NOT NULL,
		[wItemSetCodeIn] [varchar](14)  NOT NULL,
		[wCompNo] [int] NOT NULL,
		[wCageCodeIn] [varchar](14)  NOT NULL,
		[wPeriodCodeIn] [varchar](14)  NOT NULL,
		[wPlayType] [varchar](10) NULL,
		[wChipCode] [varchar](10) NULL,
		[wCurrCode] [varchar](3) NULL,		
		[wSettleType] [varchar](10)  NOT NULL,
		[wType] [varchar](5) NULL,
		[wAgentCodeIn] [varchar](14) NULL,
		[wCompCodeIn] [varchar](14)  NULL,
		[wAgentCodeIn01] [varchar](14)  NULL,
		[wAgentCodeIn02] [varchar](14)  NULL,
		[wAgentCodeIn03] [varchar](14)  NULL,
		[wAgentCodeIn04] [varchar](14)  NULL,
		[wAgentCodeIn05] [varchar](14)  NULL,
		[wAgentCodeIn06] [varchar](14)  NULL,
		[wAgentCodeIn07] [varchar](14)  NULL,
		[wAgentCodeIn08] [varchar](14)  NULL,
		[wAgentCodeIn09] [varchar](14)  NULL,
		[wAgentCodeIn10] [varchar](14)  NULL,
		[wIntroducerCodeIn01] [varchar](14)  NULL,
		[wIntroducerCodeIn02] [varchar](14)  NULL,
		[wRollTypeCode] [varchar](10)  NULL,
		[wCompCommRate] NUMERIC(18,6) NULL,
		[wCommRate01] NUMERIC(18,6) NULL,
		[wCommRate02] NUMERIC(18,6) NULL,
		[wCommRate03] NUMERIC(18,6) NULL,
		[wCommRate04] NUMERIC(18,6) NULL,
		[wCommRate05] NUMERIC(18,6) NULL,
		[wCommRate06] NUMERIC(18,6) NULL,
		[wCommRate07] NUMERIC(18,6) NULL,
		[wCommRate08] NUMERIC(18,6) NULL,
		[wCommRate09] NUMERIC(18,6) NULL,
		[wCommRate10] NUMERIC(18,6) NULL,
		[wIntroCommRate01] NUMERIC(18,6) NULL,
		[wIntroCommRate02] NUMERIC(18,6) NULL,
		[wCompDrinkRate] NUMERIC(18,6) NULL,
		[wDrinkRate01] NUMERIC(18,6) NULL,
		[wDrinkRate02] NUMERIC(18,6) NULL,
		[wDrinkRate03] NUMERIC(18,6) NULL,
		[wDrinkRate04] NUMERIC(18,6) NULL,
		[wDrinkRate05] NUMERIC(18,6) NULL,
		[wDrinkRate06] NUMERIC(18,6) NULL,
		[wDrinkRate07] NUMERIC(18,6) NULL,
		[wDrinkRate08] NUMERIC(18,6) NULL,
		[wDrinkRate09] NUMERIC(18,6) NULL,
		[wDrinkRate10] NUMERIC(18,6) NULL,
		[wIntroDrinkRate01] NUMERIC(18,6) NULL,
		[wIntroDrinkRate02] NUMERIC(18,6) NULL,
		[wLineGrp] nvarchar(10)  NULL,
		[wStatus] varchar(10)  NULL,
		[wRewardsCodeIn01] [varchar](14)  NULL,
		[wRewardsCommRate01] NUMERIC(18,6) NULL,
		[wRewardsDrinkRate01] NUMERIC(18,6) NULL,		
	);
	CREATE TABLE #sRateList_Fn
    (
    	wCompNo int,
		wCageCodeIn VARCHAR(14),
    	wRollTypeCode varchar(10) NULL,
		wPlayType varchar(5) NULL,
		wChipCode varchar(10) NULL,
		wCurrCode varchar(3) NULL,			
		wAgentCodeIn varchar(14) NULL,
		wLvlAgentCodeIn varchar(14) NULL,
		wCommRate NUMERIC(18,6) default 0,
		wDrinkRate NUMERIC(18,6) default 0,
		wIsRewards VARCHAR(1) DEFAULT 'N',
		wIsDefault VARCHAR(1) DEFAULT 'N',
		wStatus VARCHAR(1) DEFAULT 'O' 
    );
	/* For edmx
	DECLARE @sRateList Table
    (
    	wCompNo int,
    	wRollTypeCode nvarchar(10) NULL,
		wAgentCodeIn varchar(14) NULL,
		wLvlAgentCodeIn varchar(14) NULL,
		wCommRate NUMERIC(18,6) default 0,
		wDrinkRate NUMERIC(18,6) default 0
    );
	Select wCompNo, wRollTypeCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate
		from @sRateList;return;
	*/
		
	--------------------------------------------------------------------------------------
	Declare @sBase int, @sYear varchar(4), @sMonth varchar(2)
	SET @sBase = 10000;
	SET @sYear = LEFT(@pYearMth, 4)
	SET @sMonth = RIGHT(@pYearMth, 2)

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheRollTran VARCHAR(1),
			@sUseArcheSettleItemSet VARCHAR(1),
			@sUseArcheSettleItemSetLevel VARCHAR(1);

	SET @sTable = 'eRollTran';
	SET @sDateTime = CONCAT(@pYearMth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRollTran OUTPUT; 

	SET @sTable = 'eSettleItemSet';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleItemSet OUTPUT;

	SET @sTable = 'eSettleItemSetLevel';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleItemSetLevel OUTPUT;
    --------------------------------------------------------------------------------------	
	IF (@pCompNo = 0 OR @pCageCodeIn = '')
	BEGIN
		Insert into #sCompList_Fn
		        ( wCompNo, wCageCodeIn )
			SELECT mc1.wCompNo, mc2.wCageCodeIn
			FROM mCompany mc1
			INNER JOIN dbo.mCage mc2
				ON mc2.wCompNo = mc1.wCompNo
			WHERE (
					@pLocationGrp = ''
					OR mc1.wLocationGrp = @pLocationGrp
					)
	END
	ELSE
	BEGIN	
		Insert into #sCompList_Fn Select @pCompNo, @pCageCodeIn
	END
	
	IF (@pGetAll = 'N')
	BEGIN		
		/** 
			Change to include all rolling RollTypecode (Normal or Bonus IOU) and not base on sum(rr.wRollRatio) <>0
			Remark: Need to Exclude IOUBonus when get wagentCodeIn+wRollTypeCode having sum(wRollRatio)<>0 
					because if IOUBonus is partial change to cash, then the remain part can use 月轉換 to Convert 
					eg. TranNo 0000001, IOU 100, 40 完成轉C, Remain IOU 60 月轉換 to SHARE 60, 
						1.  完成轉C: The TranNo 0000001 of RollTranDtlRatio have IOU 100, IOU -40, CASH 40	=> IOU 60, CASH 40
						2.  月轉換 : The New TranNo 0000002 of RollTranDtlRatio have IOU -60, SHARE 60		=> IOU -60, SHARE 60
					Wrong: include IOUBonus, TranNo 0000001 & TranNo 0000002 mix together to calculate then the result only remain
						   RollTypeCode CASH, SHARE (IOU 60 + IOU -60 = 0, CASH 40, SHARE 60) and it is not correct 
					Right: But the calculate need to split 2 Part to show, so the correct return rate are
						   Part 1: only IOUBonus Rolling, then return IOU, Cash Rate this when calculate iou bonus rolling
					       Part 2: exclude IOUBonus Rolling, then return IOU, Shre Rate this when calculate normal rolling
		**/

		IF (@pAgentCodeIn = '')
		BEGIN
			;With cteAllRollTran AS
			(
				Select RowID, wAgentCodeIn, wTranNo, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
				UNION ALL
				Select RowID, wAgentCodeIn, wTranNo, wShowType from dbo.eRollTran WITH (nolock)
			), cteAllRollTranDtl AS
			(
				Select RowID, wTranNo, wCompNo, wCageCodeIn, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
				UNION ALL
				Select RowID, wTranNo, wCompNo, wCageCodeIn, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
			), cteAllRollTranDtlRatio AS (
				SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
				UNION ALL
				SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArcheRollTran = 'Y'
			)
			Insert into #sAgentList_Fn
				Select rd.wCompNo, rd.wCageCodeIn, t.wAgentCodeIn, rr.wRollTypeCode
				From cteAllRollTranDtl rd
					inner Join cteAllRollTran t on t.wTranNo = rd.wTranNo
					inner Join cteAllRollTranDtlRatio rr on rr.wReferRID = rd.RowID
					--Left Join #sIOUBonus b on b.wRollTranNo = t.wTranNo
				Where rd.wYear = @sYear
						AND rd.wMonth = @sMonth
						AND ((rr.wRollRatio !=0 AND ISNULL(t.wShowType,'') in ('','E','BE'))
								--Or ISNULL(t.wShowType,'') in ('BX','B','BE')
								)
				Group by rd.wCompNo, rd.wCageCodeIn, t.wAgentCodeIn, rr.wRollTypeCode --, b.wRid Having (SUM(rr.wRollRatio)<>0 or b.wRid is not null)

			;With cteAllRollTran AS
			(
				Select RowID, wAgentCodeIn, wTranNo, wShowType, wRefNoBPlay from arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
				UNION ALL
				Select RowID, wAgentCodeIn, wTranNo, wShowType, wRefNoBPlay from dbo.eRollTran WITH (nolock)
			), cteAllRollTranDtl AS
			(
				Select RowID, wTranNo, wCompNo, wCageCodeIn, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
				UNION ALL
				Select RowID, wTranNo, wCompNo, wCageCodeIn, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
			), cteAllRollTranDtlRatio AS (
				SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
				UNION ALL
				SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArcheRollTran = 'Y'
			), cteBPlayList AS (
			--INSERT INTO #sAgentList_Fn
				SELECT bpd.wCompNo,
					mc.wCageCodeIn,
					bps.wBPlayAgentCodeIn AS wAgentCodeIn,
					(
						CASE WHEN isnull(bpd.wCapitalType, '') IN ('C', 'CM') THEN 'C' WHEN isnull(bpd.
									wCapitalType, '') IN ('M') THEN 'MI' ELSE bpd.wCapitalType END
						) AS wRollTypeCode
				From eBPlayTranSettle bps				
				inner join eRollTranDtlBPlay rbp on rbp.wReferRID = bps.wRollTranDtlRID And rbp.wBPlayTranRefNo = bps.wRefNo
				inner join eBPlayTranDtl bpd on bpd.RowID = rbp.wBPlayTranDtlRID	
				INNER JOIN dbo.mCage mc ON mc.wCompNo = bps.wCompNo
				Where bps.wType IN ('MTHCOMM', 'MTHCOMMRTN')
					AND bps.wRollTranYearMth = @sYear+@sMonth					
				Group by bpd.wCompNo,
					mc.wCageCodeIn,
					bps.wBPlayAgentCodeIn,
					(
						CASE WHEN isnull(bpd.wCapitalType, '') IN ('C', 'CM') THEN 'C' WHEN isnull(bpd.
									wCapitalType, '') IN ('M') THEN 'MI' ELSE bpd.wCapitalType END
						)
			)
			INSERT INTO #sAgentList_Fn
			SELECT cbpl.wCompNo ,
                   cbpl.wCageCodeIn ,
                   cbpl.wAgentCodeIn ,
                   cbpl.wRollTypeCode
			FROM cteBPlayList cbpl
			LEFT JOIN #sAgentList_Fn salf
				ON salf.wCompNo = cbpl.wCompNo
					AND salf.wCageCodeIn = cbpl.wCageCodeIn
					AND salf.wAgentCodeIn = cbpl.wAgentCodeIn
					AND salf.wRollTypeCode = cbpl.wRollTypeCode
			WHERE salf.wAgentCodeIn IS NULL

		END
		ELSE
		BEGIN
			-- With Down Line
			;With cteAllSettleItemSetLevel AS (
				SELECT wAgentCodeIn, wEffectYearMth, wExpireYearMth, wLvlAgentCodeIn FROM dbo.eSettleItemSetLevel AS esisl
				UNION ALL
				SELECT wAgentCodeIn, wEffectYearMth, wExpireYearMth, wLvlAgentCodeIn FROM arch.vwSettleItemSetLevel AS vsisl WHERE @sUseArcheSettleItemSetLevel = 'Y'
		     ),
			TmpSettleItemSetLevel as (
				Select wAgentCodeIn, wLvlAgentCodeIn from cteAllSettleItemSetLevel s
					Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth)
							And wLvlAgentCodeIn = @pAgentCodeIn
							And (@pDnAgentCodeIn = '' Or wAgentCodeIn = @pDnAgentCodeIn)
			),cteAllRollTran AS
			(
				Select RowID, wAgentCodeIn, wTranNo, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
				UNION ALL
				Select RowID, wAgentCodeIn, wTranNo, wShowType from dbo.eRollTran WITH (nolock)
			), cteAllRollTranDtl AS
			(
				Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCageCodeIn, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
				UNION ALL
				Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCageCodeIn, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
			), cteAllRollTranDtlRatio AS (
				SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
				UNION ALL
				SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArcheRollTran = 'Y'
			)
			Insert into #sAgentList_Fn
			Select rd.wCompNo, rd.wCageCodeIn, t.wAgentCodeIn, rr.wRollTypeCode
			From TmpSettleItemSetLevel v
				inner Join cteAllRollTranDtl rd on rd.wAgentCodeIn = v.wAgentCodeIn						
				inner Join cteAllRollTran t on t.wTranNo = rd.wTranNo
				inner Join cteAllRollTranDtlRatio rr on rr.wReferRID = rd.RowID 
				--Left Join #sIOUBonus b on b.wRollTranNo = t.wTranNo	
			Where rd.wYear = @sYear
					AND rd.wMonth = @sMonth
					AND ((rr.wRollRatio !=0 AND ISNULL(t.wShowType,'') in ('','E','BE'))
							--Or ISNULL(t.wShowType,'') in ('BX','B','BE')
							)							
			Group by rd.wCompNo, rd.wCageCodeIn, t.wAgentCodeIn, rr.wRollTypeCode  --, b.wRid Having (SUM(rr.wRollRatio)<>0 or b.wRid is not null)				
			
			;With cteAllSettleItemSetLevel AS (
				SELECT wAgentCodeIn, wEffectYearMth, wExpireYearMth, wLvlAgentCodeIn FROM dbo.eSettleItemSetLevel AS esisl
				UNION ALL
				SELECT wAgentCodeIn, wEffectYearMth, wExpireYearMth, wLvlAgentCodeIn FROM arch.vwSettleItemSetLevel AS vsisl WHERE @sUseArcheSettleItemSetLevel = 'Y'
		     ),
			TmpSettleItemSetLevel as (
				Select wAgentCodeIn, wLvlAgentCodeIn from cteAllSettleItemSetLevel s
					Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth)
							And wLvlAgentCodeIn = @pAgentCodeIn
							And (@pDnAgentCodeIn = '' Or wAgentCodeIn = @pDnAgentCodeIn)
			),cteAllRollTran AS
			(
				Select RowID, wAgentCodeIn, wRefNoBPlay, wTranNo FROM arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
				UNION ALL
				Select RowID, wAgentCodeIn, wRefNoBPlay, wTranNo from dbo.eRollTran WITH (nolock)
			), cteAllRollTranDtl AS
			(
				Select RowID, wCompNo, wCageCodeIn, wTranNo from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
				UNION ALL
				Select RowID, wCompNo, wCageCodeIn, wTranNo from dbo.eRollTranDtl WITH (nolock)
			), cteAllRollTranDtlRatio AS (
				SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
				UNION ALL
				SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArcheRollTran = 'Y'
			), cteBPlayList AS (
				--Insert into #sAgentList_Fn
				SELECT bpd.wCompNo,
					mc.wCageCodeIn,
					bps.wBPlayAgentCodeIn AS wAgentCodeIn,
					(
						CASE WHEN isnull(bpd.wCapitalType, '') IN ('C', 'CM') THEN 'C' WHEN isnull(bpd.
									wCapitalType, '') IN ('M') THEN 'MI' ELSE bpd.wCapitalType END
						) AS wRollTypeCode
				From eBPlayTranSettle bps				
				INNER JOIN TmpSettleItemSetLevel v ON v.wAgentCodeIn = bps.wBPlayAgentCodeIn
				inner join eRollTranDtlBPlay rbp on rbp.wReferRID = bps.wRollTranDtlRID And rbp.wBPlayTranRefNo = bps.wRefNo
				inner join eBPlayTranDtl bpd on bpd.RowID = rbp.wBPlayTranDtlRID	
				INNER JOIN dbo.mCage mc ON mc.wCompNo = bpd.wCompNo
				Where bps.wType IN ('MTHCOMM', 'MTHCOMMRTN')
					AND bps.wRollTranYearMth = @sYear+@sMonth					
				Group by bpd.wCompNo,
					mc.wCageCodeIn,
					bps.wBPlayAgentCodeIn,
					(
						CASE WHEN isnull(bpd.wCapitalType, '') IN ('C', 'CM') THEN 'C' WHEN isnull(bpd.
									wCapitalType, '') IN ('M') THEN 'MI' ELSE bpd.wCapitalType END
						)
			)
			INSERT INTO #sAgentList_Fn
			SELECT cbpl.wCompNo ,
                   cbpl.wCageCodeIn ,
                   cbpl.wAgentCodeIn ,
                   cbpl.wRollTypeCode
			FROM cteBPlayList cbpl
			LEFT JOIN #sAgentList_Fn salf
				ON salf.wCompNo = cbpl.wCompNo
					AND salf.wCageCodeIn = cbpl.wCageCodeIn
					AND salf.wAgentCodeIn = cbpl.wAgentCodeIn
					AND salf.wRollTypeCode = cbpl.wRollTypeCode
			WHERE salf.wAgentCodeIn IS NULL
		END
	END
--select * from #sIOUBonus
--select * from #sAgentList_Fn;return;
    --------------------------------------------------------------------------------------
	IF (@pGetAll = 'N')
	BEGIN
		WITH cteAllSettleItemSet AS (
			 SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wPlayType, wChipCode, wCurrCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, 
					wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, 
					wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
					wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate, 
					wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, 
					wCommRate08, wCommRate09, wCommRate10, 
					wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
					wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
					wDrinkRate08, wDrinkRate09, wDrinkRate10, 
					wIntroDrinkRate01, wIntroDrinkRate02,
					wLineGrp, wStatus, wEffectYearMth, wExpireYearMth, wCageCodeIn, esis.wRewardsCodeIn01, esis.wRewardsCommRate01, esis.wRewardsDrinkRate01
			 FROM dbo.eSettleItemSet AS esis
			 UNION ALL
			 SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wPlayType, wChipCode, wCurrCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, 
					wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, 
					wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
					wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate, 
					wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, 
					wCommRate08, wCommRate09, wCommRate10, 
					wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
					wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
					wDrinkRate08, wDrinkRate09, wDrinkRate10, 
					wIntroDrinkRate01, wIntroDrinkRate02,
					wLineGrp, wStatus, wEffectYearMth, wExpireYearMth, wCageCodeIn, vsis.wRewardsCodeIn01, vsis.wRewardsCommRate01, vsis.wRewardsDrinkRate01
			 FROM arch.vwSettleItemSet AS vsis WHERE @sUseArcheSettleItemSet = 'Y'
		)
		Insert into #sSettleItemSet_Fn
			Select v.RowID, v.wItemSetCodeIn, v.wCompNo, v.wCageCodeIn, v.wPeriodCodeIn, isnull(v.wPlayType,''), v.wChipCode, v.wCurrCode, v.wSettleType, v.wType, v.wAgentCodeIn, v.wCompCodeIn, 
					v.wAgentCodeIn01, v.wAgentCodeIn02, v.wAgentCodeIn03, v.wAgentCodeIn04, v.wAgentCodeIn05, v.wAgentCodeIn06, v.wAgentCodeIn07, 
					v.wAgentCodeIn08, v.wAgentCodeIn09, v.wAgentCodeIn10, 
					v.wIntroducerCodeIn01, v.wIntroducerCodeIn02, v.wRollTypeCode, v.wCompCommRate, 
					v.wCommRate01, v.wCommRate02, v.wCommRate03, v.wCommRate04, v.wCommRate05, v.wCommRate06, v.wCommRate07, 
					v.wCommRate08, v.wCommRate09, v.wCommRate10, 
					v.wIntroCommRate01, v.wIntroCommRate02, v.wCompDrinkRate, 
					v.wDrinkRate01, v.wDrinkRate02, v.wDrinkRate03, v.wDrinkRate04, v.wDrinkRate05, v.wDrinkRate06, v.wDrinkRate07, 
					v.wDrinkRate08, v.wDrinkRate09, v.wDrinkRate10, 
					v.wIntroDrinkRate01, v.wIntroDrinkRate02,
					v.wLineGrp, v.wStatus, v.wRewardsCodeIn01, v.wRewardsCommRate01, v.wRewardsDrinkRate01, CASE WHEN v.wStatus = 'C' THEN 'N' ELSE 'Y' END AS wIsDefault
			From #sAgentList_Fn as r
				inner Join cteAllSettleItemSet v on v.wCompNo = r.wCompNo AND v.wCageCodeIn = r.wCageCodeIn AND v.wRollTypeCode = r.wRollTypeCode And v.wAgentCodeIn = r.wAgentCodeIn				
			Where v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth) --And v.wStatus='C'	
	END	
	ELSE
	BEGIN
		IF (@pAgentCodeIn = '')
		BEGIN
			-- Get All Level Setting
			WITH cteAllSettleItemSet AS (
				SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wPlayType, wChipCode, wCurrCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, 
					    wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, 
					    wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
					    wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate, 
					    wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, 
					    wCommRate08, wCommRate09, wCommRate10, 
					    wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
					    wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
					    wDrinkRate08, wDrinkRate09, wDrinkRate10, 
					    wIntroDrinkRate01, wIntroDrinkRate02,
					    wLineGrp, wStatus, wEffectYearMth, wExpireYearMth, wCageCodeIn, esis.wRewardsCodeIn01, esis.wRewardsCommRate01, esis.wRewardsDrinkRate01
				FROM dbo.eSettleItemSet AS esis
				UNION ALL
				SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wPlayType, wChipCode, wCurrCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, 
					    wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, 
					    wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
					    wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate, 
					    wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, 
					    wCommRate08, wCommRate09, wCommRate10, 
					    wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
					    wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
					    wDrinkRate08, wDrinkRate09, wDrinkRate10, 
					    wIntroDrinkRate01, wIntroDrinkRate02,
					    wLineGrp, wStatus, wEffectYearMth, wExpireYearMth, wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01
				FROM arch.vwSettleItemSet AS vsis WHERE @sUseArcheSettleItemSet = 'Y'
		     )
			Insert into #sSettleItemSet_Fn
				Select v.RowID, v.wItemSetCodeIn, v.wCompNo, v.wCageCodeIn, v.wPeriodCodeIn, isnull(v.wPlayType,''), v.wChipCode, v.wCurrCode, v.wSettleType, v.wType, v.wAgentCodeIn, v.wCompCodeIn, 
						v.wAgentCodeIn01, v.wAgentCodeIn02, v.wAgentCodeIn03, v.wAgentCodeIn04, v.wAgentCodeIn05, v.wAgentCodeIn06, v.wAgentCodeIn07,
						v.wAgentCodeIn08, v.wAgentCodeIn09, v.wAgentCodeIn10,  
						v.wIntroducerCodeIn01, v.wIntroducerCodeIn02, v.wRollTypeCode, v.wCompCommRate, 
						v.wCommRate01, v.wCommRate02, v.wCommRate03, v.wCommRate04, v.wCommRate05, v.wCommRate06, v.wCommRate07, 
						v.wCommRate08, v.wCommRate09, v.wCommRate10, 
						v.wIntroCommRate01, v.wIntroCommRate02, v.wCompDrinkRate, 
						v.wDrinkRate01, v.wDrinkRate02, v.wDrinkRate03, v.wDrinkRate04, v.wDrinkRate05, v.wDrinkRate06, v.wDrinkRate07, 
						v.wDrinkRate08, v.wDrinkRate09, v.wDrinkRate10, 						
						v.wIntroDrinkRate01, v.wIntroDrinkRate02,
						v.wLineGrp, v.wStatus, v.wRewardsCodeIn01, v.wRewardsCommRate01, v.wRewardsDrinkRate01, CASE WHEN v.wStatus = 'C' THEN 'N' ELSE 'Y' END AS wIsDefault
				From  #sCompList_Fn c 
				inner Join cteAllSettleItemSet v on v.wCompNo = c.wCompNo AND v.wCageCodeIn = c.wCageCodeIn
				Where v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)
		END
		ELSE 
		BEGIN
			-- Get All Level Setting
			;With cteAllSettleItemSetLevel AS (
				SELECT wAgentCodeIn, wEffectYearMth, wExpireYearMth, wLvlAgentCodeIn FROM dbo.eSettleItemSetLevel AS esisl
				UNION ALL
				SELECT wAgentCodeIn, wEffectYearMth, wExpireYearMth, wLvlAgentCodeIn FROM arch.vwSettleItemSetLevel AS vsisl WHERE @sUseArcheSettleItemSetLevel = 'Y'
		     ),
		 	TmpAgentList as (
				Select wAgentCodeIn from cteAllSettleItemSetLevel s
					Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth)
							And wLvlAgentCodeIn = @pAgentCodeIn
							And (@pDnAgentCodeIn = '' Or wAgentCodeIn = @pDnAgentCodeIn)
					Group by wAgentCodeIn
			),
			cteAllSettleItemSet AS (
				SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wPlayType, wChipCode, wCurrCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, 
					    wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, 
					    wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
					    wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate, 
					    wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, 
					    wCommRate08, wCommRate09, wCommRate10, 
					    wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
					    wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
					    wDrinkRate08, wDrinkRate09, wDrinkRate10, 
					    wIntroDrinkRate01, wIntroDrinkRate02,
					    wLineGrp, wStatus, wEffectYearMth, wExpireYearMth, wCageCodeIn, esis.wRewardsCodeIn01, esis.wRewardsCommRate01, esis.wRewardsDrinkRate01
				FROM dbo.eSettleItemSet AS esis
				UNION ALL
				SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wPlayType, wChipCode, wCurrCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, 
					    wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, 
					    wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
					    wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate, 
					    wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, 
					    wCommRate08, wCommRate09, wCommRate10, 
					    wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
					    wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
					    wDrinkRate08, wDrinkRate09, wDrinkRate10, 
					    wIntroDrinkRate01, wIntroDrinkRate02,
					    wLineGrp, wStatus, wEffectYearMth, wExpireYearMth, wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01
				FROM arch.vwSettleItemSet AS vsis WHERE @sUseArcheSettleItemSet = 'Y'
		     )
			Insert into #sSettleItemSet_Fn
				Select v.RowID, v.wItemSetCodeIn, v.wCompNo, v.wCageCodeIn, v.wPeriodCodeIn, isnull(v.wPlayType,''), v.wChipCode, v.wCurrCode, v.wSettleType, v.wType, v.wAgentCodeIn, v.wCompCodeIn, 
						v.wAgentCodeIn01, v.wAgentCodeIn02, v.wAgentCodeIn03, v.wAgentCodeIn04, v.wAgentCodeIn05, v.wAgentCodeIn06, v.wAgentCodeIn07, 
						v.wAgentCodeIn08, v.wAgentCodeIn09, v.wAgentCodeIn10, 
						v.wIntroducerCodeIn01, v.wIntroducerCodeIn02, v.wRollTypeCode, v.wCompCommRate, 
						v.wCommRate01, v.wCommRate02, v.wCommRate03, v.wCommRate04, v.wCommRate05, v.wCommRate06, v.wCommRate07, 
						v.wCommRate08, v.wCommRate09, v.wCommRate10, 
						v.wIntroCommRate01, v.wIntroCommRate02, v.wCompDrinkRate, 
						v.wDrinkRate01, v.wDrinkRate02, v.wDrinkRate03, v.wDrinkRate04, v.wDrinkRate05, v.wDrinkRate06, v.wDrinkRate07, 
						v.wDrinkRate08, v.wDrinkRate09, v.wDrinkRate10, 
						v.wIntroDrinkRate01, v.wIntroDrinkRate02,
						v.wLineGrp, v.wStatus, v.wRewardsCodeIn01, v.wRewardsCommRate01, v.wRewardsDrinkRate01, CASE WHEN v.wStatus = 'C' THEN 'N' ELSE 'Y' END AS wIsDefault
				From TmpAgentList as r
					inner Join cteAllSettleItemSet v on v.wAgentCodeIn = r.wAgentCodeIn
					inner Join #sCompList_Fn c on c.wCompNo = v.wCompNo AND c.wCageCodeIn = v.wCageCodeIn
				Where v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)
		END
	END	
	--- update setting if Status is 'O'
	IF(@pGetCompDefault = 'Y')
	BEGIN
		DECLARE @sAgentCodeIn02 VARCHAR(14) = '';

		;with AgentLevel as (
			select wAgentCodeIn, [1], [2], [3], [4], [5], [6], [7], [8], [9], [10]
				from (
						select wAgentCodeIn, wExpireYearMth, wLvlAgentCodeIn, wIsShareGrp, 
							(wAgentLevel-isnull(wShareLevel,0)) as wAgentLevelSet From mAgentLevel
							where wAgentCodeIn = @pAgentCodeIn and wExpireYearMth = '' And isnull(wIsShareGrp,'') != 'Y'
						) as p
				pivot (min(wLvlAgentCodeIn) for wAgentLevelSet in ([1], [2], [3], [4], [5], [6], [7], [8], [9], [10])) as pLevel
			
			)
		, AgentLevel01 as (
			select wAgentCodeIn, [101], [102], [103], [104], [105], [106], [107], [108], [109], [110]
				from (
						select  wAgentCodeIn, wExpireYearMth, wIsShareGrp, 
							wAgentLevel, 100+(wAgentLevel-isnull(wShareLevel,0)) as wAgentLevelSet From mAgentLevel	
							where wAgentCodeIn = @pAgentCodeIn and wExpireYearMth = '' And isnull(wIsShareGrp,'') != 'Y'
						) as p
				pivot (min(wAgentLevel) for wAgentLevelSet in ([101], [102], [103], [104], [105], [106], [107], [108], [109], [110])) as pLevel				
			)
		select @sAgentCodeIn02 = isnull([2],'')
		From Agentlevel a Left Join AgentLevel01 b on a.wAgentCodeIn=b.wAgentCodeIn


		;WITH cteAllSettleItemSet AS (
			SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wPlayType, wChipCode, wCurrCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, 
					wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, 
					wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
					wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate, 
					wCommRate01, 
					(wCommRate02 + esis.wCommRate03 + esis.wCommRate03 + esis.wCommRate04 + esis.wCommRate05 + esis.wCommRate06 + esis.wCommRate07 + esis.wCommRate08 + esis.wCommRate09 + esis.wCommRate10) AS wCommRate02, 
					wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, 
					wCommRate08, wCommRate09, wCommRate10, 
					wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
					wDrinkRate01, 
					(wDrinkRate02 + wDrinkRate03 + wDrinkRate04 + wDrinkRate05 + wDrinkRate06 + wDrinkRate07 + wDrinkRate08 + wDrinkRate09 + wDrinkRate10) AS wDrinkRate02, 
					wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
					wDrinkRate08, wDrinkRate09, wDrinkRate10, 
					wIntroDrinkRate01, wIntroDrinkRate02,
					wLineGrp, wStatus, wEffectYearMth, wExpireYearMth, wCageCodeIn, esis.wRewardsCodeIn01, esis.wRewardsCommRate01, esis.wRewardsDrinkRate01
			FROM dbo.eSettleItemSet AS esis
			WHERE 
				esis.wType = 'D' AND esis.wEffectYearMth <= @pYearMth And (esis.wExpireYearMth='' or esis.wExpireYearMth>= @pYearMth) AND esis.wLineGrp = '' AND esis.wCompNo = @pCompNo AND esis.wCageCodeIn = @pCageCodeIn
				
			UNION ALL

			SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wPlayType, wChipCode, wCurrCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, 
					wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, 
					wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
					wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate, 
					wCommRate01, 
					(wCommRate02 + wCommRate03 + wCommRate03 + wCommRate04 + wCommRate05 + wCommRate06 + wCommRate07 + wCommRate08 + wCommRate09 + wCommRate10) AS wCommRate02, 
					wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, 
					wCommRate08, wCommRate09, wCommRate10, 
					wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
					wDrinkRate01, 
					(wDrinkRate02 + wDrinkRate03 + wDrinkRate04 + wDrinkRate05 + wDrinkRate06 + wDrinkRate07 + wDrinkRate08 + wDrinkRate09 + wDrinkRate10) AS wDrinkRate02, 
					wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
					wDrinkRate08, wDrinkRate09, wDrinkRate10, 
					wIntroDrinkRate01, wIntroDrinkRate02,
					wLineGrp, wStatus, wEffectYearMth, wExpireYearMth, wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01
			FROM arch.vwSettleItemSet AS vsis 
			WHERE 
				@sUseArcheSettleItemSet = 'Y' AND vsis.wType = 'D' AND vsis.wEffectYearMth <= @pYearMth And (vsis.wExpireYearMth='' or vsis.wExpireYearMth>= @pYearMth) AND vsis.wLineGrp = '' AND vsis.wCompNo = @pCompNo AND vsis.wCageCodeIn = @pCageCodeIn
		)
		INSERT INTO #sSettleItemSet_DEF
		(
		    RowID,
		    wItemSetCodeIn,
		    wCompNo,
		    wCageCodeIn,
		    wPeriodCodeIn,
		    wPlayType,
		    wChipCode,
		    wCurrCode,
		    wSettleType,
		    wType,
		    wAgentCodeIn,
		    wCompCodeIn,
		    wAgentCodeIn01,
		    wAgentCodeIn02,
		    wAgentCodeIn03,
		    wAgentCodeIn04,
		    wAgentCodeIn05,
		    wAgentCodeIn06,
		    wAgentCodeIn07,
		    wAgentCodeIn08,
		    wAgentCodeIn09,
		    wAgentCodeIn10,
		    wIntroducerCodeIn01,
		    wIntroducerCodeIn02,
		    wRollTypeCode,
		    wCompCommRate,
		    wCommRate01,
		    wCommRate02,
		    wCommRate03,
		    wCommRate04,
		    wCommRate05,
		    wCommRate06,
		    wCommRate07,
		    wCommRate08,
		    wCommRate09,
		    wCommRate10,
		    wIntroCommRate01,
		    wIntroCommRate02,
		    wCompDrinkRate,
		    wDrinkRate01,
		    wDrinkRate02,
		    wDrinkRate03,
		    wDrinkRate04,
		    wDrinkRate05,
		    wDrinkRate06,
		    wDrinkRate07,
		    wDrinkRate08,
		    wDrinkRate09,
		    wDrinkRate10,
		    wIntroDrinkRate01,
		    wIntroDrinkRate02,
		    wLineGrp,
		    wStatus,
		    wRewardsCodeIn01,
		    wRewardsCommRate01,
		    wRewardsDrinkRate01
		)
		SELECT 
			def.RowID,
            def.wItemSetCodeIn,
            def.wCompNo,
			def.wCageCodeIn,
            def.wPeriodCodeIn,
            def.wPlayType,
            def.wChipCode,
            def.wCurrCode,
            def.wSettleType,
            def.wType,
            def.wAgentCodeIn,
            def.wCompCodeIn,
            def.wAgentCodeIn01,
            def.wAgentCodeIn02,
            def.wAgentCodeIn03,
            def.wAgentCodeIn04,
            def.wAgentCodeIn05,
            def.wAgentCodeIn06,
            def.wAgentCodeIn07,
            def.wAgentCodeIn08,
            def.wAgentCodeIn09,
            def.wAgentCodeIn10,
            def.wIntroducerCodeIn01,
            def.wIntroducerCodeIn02,
            def.wRollTypeCode,
            def.wCompCommRate,
            def.wCommRate01,
            def.wCommRate02,
            def.wCommRate03,
            def.wCommRate04,
            def.wCommRate05,
            def.wCommRate06,
            def.wCommRate07,
            def.wCommRate08,
            def.wCommRate09,
            def.wCommRate10,
            def.wIntroCommRate01,
            def.wIntroCommRate02,
            def.wCompDrinkRate,
            def.wDrinkRate01,
            def.wDrinkRate02,
            def.wDrinkRate03,
            def.wDrinkRate04,
            def.wDrinkRate05,
            def.wDrinkRate06,
            def.wDrinkRate07,
            def.wDrinkRate08,
            def.wDrinkRate09,
            def.wDrinkRate10,
            def.wIntroDrinkRate01,
            def.wIntroDrinkRate02,
            def.wLineGrp,
            def.wStatus,           
            def.wRewardsCodeIn01,
            def.wRewardsCommRate01,
            def.wRewardsDrinkRate01 
		FROM cteAllSettleItemSet def



		INSERT INTO #sSettleItemSet_Fn
		(
		    RowID,
		    wItemSetCodeIn,
		    wCompNo,
		    wCageCodeIn,
		    wPeriodCodeIn,
		    wPlayType,
		    wChipCode,
		    wCurrCode,
		    wSettleType,
		    wType,
		    wAgentCodeIn,
		    wCompCodeIn,
		    wAgentCodeIn01,
		    wAgentCodeIn02,
		    wAgentCodeIn03,
		    wAgentCodeIn04,
		    wAgentCodeIn05,
		    wAgentCodeIn06,
		    wAgentCodeIn07,
		    wAgentCodeIn08,
		    wAgentCodeIn09,
		    wAgentCodeIn10,
		    wIntroducerCodeIn01,
		    wIntroducerCodeIn02,
		    wRollTypeCode,
		    wCompCommRate,
		    wCommRate01,
		    wCommRate02,
		    wCommRate03,
		    wCommRate04,
		    wCommRate05,
		    wCommRate06,
		    wCommRate07,
		    wCommRate08,
		    wCommRate09,
		    wCommRate10,
		    wIntroCommRate01,
		    wIntroCommRate02,
		    wCompDrinkRate,
		    wDrinkRate01,
		    wDrinkRate02,
		    wDrinkRate03,
		    wDrinkRate04,
		    wDrinkRate05,
		    wDrinkRate06,
		    wDrinkRate07,
		    wDrinkRate08,
		    wDrinkRate09,
		    wDrinkRate10,
		    wIntroDrinkRate01,
		    wIntroDrinkRate02,
		    wLineGrp,
		    wStatus,
		    wRewardsCodeIn01,
		    wRewardsCommRate01,
		    wRewardsDrinkRate01,
		    wIsDefault
		)
		SELECT
			casi.RowID,
			casi.wItemSetCodeIn,
			casi.wCompNo,
			casi.wCageCodeIn,
			casi.wPeriodCodeIn,
			casi.wPlayType,
			casi.wChipCode,
			casi.wCurrCode,
			casi.wSettleType,
			casi.wType,
			@pAgentCodeIn AS wAgentCodeIn,
			'' AS wCompCodeIn,
			'' AS wAgentCodeIn01,
			CASE WHEN @sAgentCodeIn02 = @pAgentCodeIn THEN @sAgentCodeIn02 ELSE '' END AS wAgentCodeIn02,
			'' AS wAgentCodeIn03,
			'' AS wAgentCodeIn04,
			'' AS wAgentCodeIn05,
			'' AS wAgentCodeIn06,
			'' AS wAgentCodeIn07,
			'' AS wAgentCodeIn08,
			'' AS wAgentCodeIn09,
			CASE WHEN @sAgentCodeIn02 <> @pAgentCodeIn THEN @pAgentCodeIn ELSE '' END AS wAgentCodeIn10,
			'' AS wIntroducerCodeIn01,
			'' AS wIntroducerCodeIn02,
			casi.wRollTypeCode,
			casi.wCompCommRate,
			casi.wCommRate01,
			casi.wCommRate02,
			casi.wCommRate03,
			casi.wCommRate04,
			casi.wCommRate05,
			casi.wCommRate06,
			casi.wCommRate07,
			casi.wCommRate08,
			casi.wCommRate09,
			casi.wCommRate10,
			casi.wIntroCommRate01,
			casi.wIntroCommRate02,

			casi.wCompDrinkRate,
			casi.wDrinkRate01,
			casi.wDrinkRate02,
			casi.wDrinkRate03,
			casi.wDrinkRate04,
			casi.wDrinkRate05,
			casi.wDrinkRate06,
			casi.wDrinkRate07,
			casi.wDrinkRate08,
			casi.wDrinkRate09,
			casi.wDrinkRate10,
			casi.wIntroDrinkRate01,
			casi.wIntroDrinkRate02,

			'' AS wLineGrp,
			'O' AS wStatus,

			@pAgentCodeIn AS wRewardsCodeIn01,
			casi.wRewardsCommRate01,
			casi.wRewardsDrinkRate01,

			'Y' AS wIsDefault
		FROM #sSettleItemSet_DEF casi
		LEFT JOIN #sSettleItemSet_Fn ssisf
			ON casi.wRollTypeCode = ssisf.wRollTypeCode
			AND ISNULL(casi.wPlayType, '') = ssisf.wPlayType
			AND casi.wChipCode = ssisf.wChipCode
			AND casi.wCurrCode = ssisf.wCurrCode
			AND casi.wCompNo = ssisf.wCompNo
			AND casi.wCageCodeIn = ssisf.wCageCodeIn
		WHERE
			ssisf.RowID IS NULL


		UPDATE ssisf
		SET 
			ssisf.wCommRate01 = ssisd.wCommRate01,
			ssisf.wCommRate02 = ssisd.wCommRate02,
			ssisf.wCommRate03 = ssisd.wCommRate03,
			ssisf.wCommRate04 = ssisd.wCommRate04,
			ssisf.wCommRate05 = ssisd.wCommRate05,
			ssisf.wCommRate06 = ssisd.wCommRate06,
			ssisf.wCommRate07 = ssisd.wCommRate07,
			ssisf.wCommRate08 = ssisd.wCommRate08,
			ssisf.wCommRate09 = ssisd.wCommRate09,
			ssisf.wCommRate10 = ssisd.wCommRate10,

			ssisf.wDrinkRate01 = ssisd.wDrinkRate01,
			ssisf.wDrinkRate02 = ssisd.wDrinkRate02,
			ssisf.wDrinkRate03 = ssisd.wDrinkRate03,
			ssisf.wDrinkRate04 = ssisd.wDrinkRate04,
			ssisf.wDrinkRate05 = ssisd.wDrinkRate05,
			ssisf.wDrinkRate06 = ssisd.wDrinkRate06,
			ssisf.wDrinkRate07 = ssisd.wDrinkRate07,
			ssisf.wDrinkRate08 = ssisd.wDrinkRate08,
			ssisf.wDrinkRate09 = ssisd.wDrinkRate09,
			ssisf.wDrinkRate10 = ssisd.wDrinkRate10
		FROM #sSettleItemSet_Fn ssisf
		INNER JOIN #sSettleItemSet_DEF ssisd
			ON ssisd.wRollTypeCode = ssisf.wRollTypeCode
			AND ISNULL(ssisd.wPlayType, '') = ssisf.wPlayType
			AND ssisd.wChipCode = ssisf.wChipCode
			AND ssisd.wCurrCode = ssisf.wCurrCode
			AND ssisd.wCompNo = ssisf.wCompNo
			AND ssisd.wCageCodeIn = ssisf.wCageCodeIn
		WHERE 
			ssisf.wIsDefault = 'Y'
			AND (
				ssisd.wCommRate01 < ssisf.wCommRate01 OR
				ssisd.wCommRate02 < ssisf.wCommRate02 OR
				ssisd.wCommRate03 < ssisf.wCommRate03 OR
				ssisd.wCommRate04 < ssisf.wCommRate04 OR
				ssisd.wCommRate05 < ssisf.wCommRate05 OR
				ssisd.wCommRate06 < ssisf.wCommRate06 OR
				ssisd.wCommRate07 < ssisf.wCommRate07 OR
				ssisd.wCommRate08 < ssisf.wCommRate08 OR
				ssisd.wCommRate09 < ssisf.wCommRate09 OR
                ssisd.wCommRate10 < ssisf.wCommRate10 OR
                
				ssisd.wDrinkRate01 < ssisf.wDrinkRate01 OR 
				ssisd.wDrinkRate02 < ssisf.wDrinkRate02 OR 
				ssisd.wDrinkRate03 < ssisf.wDrinkRate03 OR 
				ssisd.wDrinkRate04 < ssisf.wDrinkRate04 OR 
				ssisd.wDrinkRate05 < ssisf.wDrinkRate05 OR 
				ssisd.wDrinkRate06 < ssisf.wDrinkRate06 OR 
				ssisd.wDrinkRate07 < ssisf.wDrinkRate07 OR 
				ssisd.wDrinkRate08 < ssisf.wDrinkRate08 OR 
				ssisd.wDrinkRate09 < ssisf.wDrinkRate09 OR 
				ssisd.wDrinkRate10 < ssisf.wDrinkRate10
				)
    END	

	------------------------------------------------------------------------------------------------------
	-- Level 0
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wCompCodeIn, isnull(wCompCommRate,0)/@sBase, isnull(wCompDrinkRate,0)/@sBase, 'N', wIsDefault, wStatus
			From #sSettleItemSet_Fn Where wCompCodeIn != '' --And (wCompCommRate <> 0  or wCompDrinkRate <>0)
	-- Level 1
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn01, isnull(wCommRate01,0)/@sBase, isnull(wDrinkRate01,0)/@sBase, 'N', wIsDefault, wStatus
			From #sSettleItemSet_Fn Where wAgentCodeIn01 != '' --And (wCommRate01 <> 0  or wDrinkRate01 <>0)
	-- Level 2
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn02, isnull(wCommRate02,0)/@sBase, isnull(wDrinkRate02,0)/@sBase, 'N', wIsDefault, wStatus
			From #sSettleItemSet_Fn Where wAgentCodeIn02 != '' --And (wCommRate02 <> 0  or wDrinkRate02 <>0)
	-- Level 3
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn03, isnull(wCommRate03,0)/@sBase, isnull(wDrinkRate03,0)/@sBase, 'N', wIsDefault, wStatus
			From #sSettleItemSet_Fn Where wAgentCodeIn03 != '' --And (wCommRate03 <> 0  or wDrinkRate03 <>0)
	-- Level 4
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn04, isnull(wCommRate04,0)/@sBase, isnull(wDrinkRate04,0)/@sBase, 'N', wIsDefault, wStatus
			From #sSettleItemSet_Fn Where wAgentCodeIn04 != '' --And (wCommRate04 <> 0  or wDrinkRate04 <>0)
	-- Level 5
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn05, isnull(wCommRate05,0)/@sBase, isnull(wDrinkRate05,0)/@sBase, 'N', wIsDefault, wStatus
			From #sSettleItemSet_Fn Where wAgentCodeIn05 != '' --And (wCommRate05 <> 0  or wDrinkRate05 <>0)
	-- Level 6
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn06, isnull(wCommRate06,0)/@sBase, isnull(wDrinkRate06,0)/@sBase, 'N', wIsDefault, wStatus
			From #sSettleItemSet_Fn Where wAgentCodeIn06 != '' --And (wCommRate06 <> 0  or wDrinkRate06 <>0)
	-- Level 7
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn07, isnull(wCommRate07,0)/@sBase, isnull(wDrinkRate07,0)/@sBase, 'N', wIsDefault, wStatus
			From #sSettleItemSet_Fn Where wAgentCodeIn07 != '' --And (wCommRate07 <> 0  or wDrinkRate07 <>0)
	-- Level 8
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn08, isnull(wCommRate08,0)/@sBase, isnull(wDrinkRate08,0)/@sBase, 'N', wIsDefault, wStatus
			From #sSettleItemSet_Fn Where wAgentCodeIn08 != ''
	-- Level 9
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn09, isnull(wCommRate09,0)/@sBase, isnull(wDrinkRate09,0)/@sBase, 'N', wIsDefault, wStatus
			From #sSettleItemSet_Fn Where wAgentCodeIn09 != ''
	-- Level 10
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn10, isnull(wCommRate10,0)/@sBase, isnull(wDrinkRate10,0)/@sBase, 'N', wIsDefault, wStatus
			From #sSettleItemSet_Fn Where wAgentCodeIn10 != ''
	-- Introducer 01
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wIntroducerCodeIn01, isnull(wIntroCommRate01,0)/@sBase, isnull(wIntroDrinkRate01,0)/@sBase, 'N', wIsDefault, wStatus
			From #sSettleItemSet_Fn Where wIntroducerCodeIn01 != '' --And (wIntroCommRate01 <> 0  or wIntroDrinkRate01 <>0)
	-- Introducer 02
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wIntroducerCodeIn02, isnull(wIntroCommRate02,0)/@sBase, isnull(wIntroDrinkRate02,0)/@sBase, 'N', wIsDefault, wStatus
			From #sSettleItemSet_Fn Where wIntroducerCodeIn02 != '' --And (wIntroCommRate02 <> 0  or wIntroDrinkRate02 <>0)
	-- Rewards 01
	Insert into #sRateList_Fn
		select s.wCompNo, s.wCageCodeIn, s.wRollTypeCode, s.wPlayType, s.wChipCode, s.wCurrCode, s.wAgentCodeIn, s.wRewardsCodeIn01, isnull(s.wRewardsCommRate01,0)/@sBase, isnull(s.wRewardsDrinkRate01,0)/@sBase, 'Y', wIsDefault, s.wStatus
		From #sSettleItemSet_Fn s 
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = s.wCompNo	
		WHERE wRewardsCodeIn01 != '' And (isnull(wRewardsCommRate01,0) <> 0  or isnull(wRewardsDrinkRate01,0) <>0) AND mc.wLocationGrp = 'viet01'
	---
	------------------------------------------------------------------------------------------------------
	-- Update #sRateList_Fn set wCommRate = (isnull(wCommRate,0)/@sBase), wDrinkRate = (isnull(wDrinkRate,0)/@sBase)
	IF (@pDnAgentCodeIn != '') BEGIN
		Delete #sRateList_Fn Where wAgentCodeIn != @pDnAgentCodeIn
	END
	IF (@pAgentCodeIn != '') BEGIN
		Delete #sRateList_Fn Where wLvlAgentCodeIn != @pAgentCodeIn
	END	
	---	
	
	UPDATE fn
	SET wPlayType = '',
		wChipCode = '',
		wCurrCode = CASE WHEN wLocationGrp = 'mac01' THEN fn.wCurrCode ELSE '' END
	FROM #sRateList_Fn fn
	INNER JOIN dbo.mCompany mc
		ON fn.wCompNo = mc.wCompNo
	WHERE wLocationGrp NOT IN ('philip01', 'philip02', 'viet01', 'camb01')


	DELETE
	FROM #sRateList_Fn  WHERE wCompNo IN (SELECT wCompNo FROM  dbo.mCompany WHERE wLocationGrp IN ('philip01','philip02','viet01','camb01'))
	AND ISNULL(wPlayType,'') = ''

	--// OP#23600 股東組佣金食津設定表 參考 A數的sp：[spq].[GetCommRateV2_Settlement] ---------------
    IF ( @pAgentCodeIn <> '' )
    BEGIN
        DECLARE @sShareCommSet VARCHAR(14)= '';
        WITH    cteAgentLevel 
                    AS ( SELECT   wAgentCodeIn ,
                                mal.wAgentLevel ,
                                mal.wLvlAgentCodeIn ,
                                mal.wIsShareGrp
                        FROM     dbo.mAgentLevel mal WITH ( NOLOCK )
                        WHERE    mal.wAgentCodeIn = @pAgentCodeIn
                                AND mal.wEffectYearMth <= @pYearMth
                                AND ( mal.wExpireYearMth = ''
                                        OR mal.wExpireYearMth >= @pYearMth
                                    )
                        ),
                cteSettleItemDrinkSet
                    AS ( SELECT   esids.wAgentCodeIn
                        FROM     dbo.eSettleItemDrinkSet esids WITH ( NOLOCK )
                                INNER JOIN cteAgentLevel l ON l.wLvlAgentCodeIn = esids.wAgentCodeIn
                                                                AND esids.wStatus = 'O'
                        GROUP BY esids.wAgentCodeIn
                        ),
                cteSettleItemSet
                    AS ( SELECT   l.wAgentCodeIn ,
                                l.wLvlAgentCodeIn ,
                                CASE WHEN l.wIsShareGrp = 'Y' THEN (100 - l.wAgentLevel) * -1
                                        ELSE l.wAgentLevel
                                END AS wSort
                        FROM     cteAgentLevel l
                                INNER JOIN cteSettleItemDrinkSet esids ON l.wLvlAgentCodeIn = esids.wAgentCodeIn
                        )
            SELECT TOP 1
                    @sShareCommSet = wLvlAgentCodeIn
            FROM    cteSettleItemSet
            ORDER BY wSort DESC;

        IF ISNULL(@sShareCommSet, '') <> ''
            BEGIN
                WITH    cteItemDrinkSet
                            AS ( SELECT   esids.wCageCodeIn ,
                                        esids.wCompNo ,
                                        esids.wCurrCode ,
                                        esids.wRollTypeCode ,
                                        esids.wDefaultCommRate ,
                                        esids.wDefaultPoint
                                FROM     dbo.eSettleItemDrinkSet esids WITH ( NOLOCK )
                                WHERE    esids.wStatus = 'O'
                                        AND esids.wAgentCodeIn = @sShareCommSet
                                )
                    UPDATE  srlf
                    SET     srlf.wCommRate = s.wDefaultCommRate / @sBase ,
                            srlf.wDrinkRate = s.wDefaultPoint / @sBase
                    FROM    #sRateList_Fn srlf
                            INNER JOIN cteItemDrinkSet s ON s.wCompNo = srlf.wCompNo
                                                            AND s.wCageCodeIn = srlf.wCageCodeIn
                                                            AND s.wCompNo = srlf.wCompNo
                                                            AND s.wCurrCode = srlf.wCurrCode
                                                            AND s.wRollTypeCode = srlf.wRollTypeCode
                    WHERE   srlf.wAgentCodeIn = @pAgentCodeIn
                            AND srlf.wStatus = 'O'
							AND srlf.wIsRewards = 'N';
            END;
			
    END; 


	-- #25362 2019-02-01 EP線唔計禮遇金
	IF (SELECT LEFT(ma.wShareGrp, 2) FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn) = 'EP'
	BEGIN		
		DELETE
		FROM #sRateList_Fn
		WHERE wIsRewards = 'Y'
	END 


	Select DISTINCT s.wCompNo, s.wCageCodeIn, s.wRollTypeCode, s.wPlayType, s.wChipCode, s.wCurrCode, s.wAgentCodeIn, s.wLvlAgentCodeIn, s.wCommRate, s.wDrinkRate, s.wIsRewards, s.wIsDefault
	from #sRateList_Fn s
	

	IF OBJECT_ID('tempdb..#sCompList_Fn') IS NOT NULL
		DROP TABLE #sCompList_Fn
	IF OBJECT_ID('tempdb..#sAgentList_Fn') IS NOT NULL
		DROP TABLE #sAgentList_Fn
	IF OBJECT_ID('tempdb..#sSettleitemset_Fn') IS NOT NULL
		DROP TABLE #sSettleitemset_Fn
	IF OBJECT_ID('tempdb..#sRateList_Fn') IS NOT NULL
		DROP TABLE #sRateList_Fn
	IF OBJECT_ID('tempdb..#sSettleItemSet_DEF') IS NOT NULL
		DROP TABLE #sSettleItemSet_DEF
END





GO
