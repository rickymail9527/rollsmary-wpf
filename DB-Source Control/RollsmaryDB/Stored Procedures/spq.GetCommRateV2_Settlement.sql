SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCommRateV2_Settlement]
(
	/*
		exec [spq].[GetCommRateV2_Settlement] 0, '', '201805', '9500029180', '', '', 'N', 'Y'
		exec [test].[GetCommRateV2_Settlement] 0, '', '201805', '9500029180', '', '', 'N', 'Y'
		exec spqGetCommRate 0, '201301', '1000010180', '1000010180', 'mac01', 'N'
		exec spqGetCommRate 0, '201301', '1000010180', '', 'mac01', 'N'
		exec spqGetCommRate 0, '201301', '1000010180', '', 'philip02', 'N'
		exec spqGetCommRate 0, '201301', '1000010180', '', '', 'N'
		exec spqGetCommRate 0, '201505', '', '', 'mac01', 'N'
		Select * from dbo.fnGetCommRateList(0, '201208', '1000010180', '', '', 'mac01', 'Y')	
		Select * from dbo.fnGetCommRateList(0, '201208', '', '', '', 'mac01', 'N')	

		***要1齊改的SP***
		***
		[dbo].[fnGetCommRate_Settlement]  係1樣, 要1齊改（沒有特批佣金差額)
		[spq].[GetCommRateV2_Settlement] 系1樣，要1齊改 (有特批佣金差額)
		[spq].[GetCommRateV2_ByAgentList] 系1樣，要1齊改 (有特批佣金差額，用於查某些Agent)
		***

		2019-04-02修改的佣金優先級別，最近本戶的優先級(剩下不夠的就算特批，本戶的優先級最高) ：本戶 >...> AA333 > AA22 > AA1
		2018-10-05 修改的佣金優先級別(級別最高的優先給， 剩下不夠的就算特批，本戶的優先級最高)
		2019-07-03 Turn速度 加上Index
		2019-07-04 去掉Delete #sRateList_Fn Where  wLvlAgentCodeIn != @pAgentCodeIn  因爲如果Param戶口時, 佣差會根據上下線來算, 如果Delete後, 佣差將會不正確
		2019-10-10_15:04:08 只出AGENTCODEIN = PASS 進來的AGENTCODEIN 
	*/
	@pCompNo int,
	@pCageCodeIn VARCHAR(14),
    @pYearMth varchar(6),
    @pAgentCodeIn varchar(14),
	@pDnAgentCodeIn varchar(14), -- 如果有入下線, 就指定睇一個下線既數
	@pLocationGrp varchar(15) = '',
	@pGetAll varchar(1),
	@pShowConfirmed VARCHAR(1) = 'Y'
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
  --  Create table #sIOUBonus
  --  (	            
		--wRid bigint not null,
  --      wRollTranNo varchar(14), 
  --      wHoldAgentCodeIn varchar(14), 
  --      wStatus varchar(2),
  --      wPartialPercentage numeric(16,6) null default 0,
  --      wBonusRate numeric(18,6) null default 0
  --      UNIQUE Clustered (wRollTranNo)
  --  );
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
		[wRewardsDrinkRate01] NUMERIC(18,6) NULL
	);
	CREATE TABLE #sRateList_Fn
    (
		wKey  INT IDENTITY(1,1),--2018-10-05
    	wCompNo int,
		wCageCodeIn VARCHAR(14),
    	wRollTypeCode varchar(10) NULL,
		wPlayType varchar(10) NULL,
		wChipCode varchar(10) NULL,
		wCurrCode varchar(3) NULL,			
		wAgentCodeIn varchar(14) NULL,
		wLvlAgentCodeIn varchar(14) NULL,
		wCommRate NUMERIC(18,6) default 0,
		wDrinkRate NUMERIC(18,6) default 0,
		wIsRewards VARCHAR(1) DEFAULT 'N',
		wStatus VARCHAR(1) DEFAULT 'O',
		wLevel INT,--2018-10-05用于算佣差
		wDiffRate NUMERIC(18,6) default 0 --2018-10-05
    );

	CREATE TABLE #sRateList_Fn_filter
    (
		wKey int ,--2018-10-05
    	wCompNo int,
		wCageCodeIn VARCHAR(14),
    	wRollTypeCode varchar(10) NULL,
		wPlayType varchar(10) NULL,
		wChipCode varchar(10) NULL,
		wCurrCode varchar(3) NULL,			
		wAgentCodeIn varchar(14) NULL,
		wLvlAgentCodeIn varchar(14) NULL,
		wCommRate NUMERIC(18,6) default 0,
		wDrinkRate NUMERIC(18,6) default 0,
		wIsRewards VARCHAR(1) DEFAULT 'N',
		wStatus VARCHAR(1) DEFAULT 'O',
		wLevel INT,--2018-10-05用于算佣差
		wDiffRate NUMERIC(18,6) default 0 --2018-10-05
    );
	--2019-07-03 Turn速度 加上 Index
	CREATE CLUSTERED INDEX IDX_RateList_Fn_filter_Key ON #sRateList_Fn_filter(wKey,wLevel)
	CREATE  INDEX IDX_RateList_Fn_filter_KeyList ON #sRateList_Fn_filter(wAgentCodeIn,wCompNo,wCageCodeIn,wRollTypeCode,wPlayType,wChipCode,wCurrCode,wLevel,wCommRate)

	CREATE TABLE #sAgentDefaultRateList
	(
		wIndex  INT IDENTITY(1,1),
		wAgentCodeIn VARCHAR(14),
		wCompNo int,
		wCageCodeIn VARCHAR(14),
    	wRollTypeCode varchar(10) NULL,
		wCurrCode varchar(3) NULL,	
		wChipCode VARCHAR(10) NULL,
		wPlayType VARCHAR(10) NULL,
		wCommRate NUMERIC(18,6) default 0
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
	--SELECT * FROM #sCompList_Fn return
	--------------------------------------------------------------------------------------	
	-- Get IOU Bonus Tran
		--Insert into #sIOUBonus
		--	Select RowID, wRollTranNo, wHoldAgentCodeIn, wStatus, wPartialPercentage, wDiffAmt From eIOUBonus
		--		Where (wStatus In ('C', 'I') and wCompleteYear = @sYear and wCompleteMonth = @sMonth) or wStatus = 'P'		
	--------------------------------------------------------------------------------------	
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
					v.wLineGrp, v.wStatus, v.wRewardsCodeIn01, v.wRewardsCommRate01, v.wRewardsDrinkRate01
			From #sAgentList_Fn as r
				inner Join cteAllSettleItemSet v on v.wCompNo = r.wCompNo AND v.wCageCodeIn = r.wCageCodeIn AND v.wRollTypeCode = r.wRollTypeCode And v.wAgentCodeIn = r.wAgentCodeIn				
			Where v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth) --And v.wStatus='C'	
	END
	/*
	ELSE IF (@pGetAll = 'B')
	BEGIN		
		-- Get Level Setting
		;With TmpAgentList as (
			Select rt.wCompNo, rt.wAgentCodeIn
			From eRollTranDtl rd 
				inner join eRollTran rt on rt.wTranNo = rd.wTranNo
				Left Join #sIOUBonus ib on ib.wRollTranNo = rt.wTranNo
			Where rd.wYear+rd.wMonth = @pYearMth And (rt.wStatus ='O' Or ib.wRollTranNo is not null)
			Group by rt.wCompNo, rt.wAgentCodeIn				
		)
		Insert into #sSettleItemSet_Fn
				Select v.RowID, v.wItemSetCodeIn, v.wCompNo, v.wPeriodCodeIn, isnull(v.wPlayType,''), v.wChipCode, v.wCurrCode, v.wSettleType, v.wType, v.wAgentCodeIn, v.wCompCodeIn, v.wAgentCodeIn01, 
						v.wAgentCodeIn02, v.wAgentCodeIn03, v.wAgentCodeIn04, v.wAgentCodeIn05, v.wAgentCodeIn06, v.wAgentCodeIn07, v.wIntroducerCodeIn01, 
						v.wIntroducerCodeIn02, v.wRollTypeCode, v.wCompCommRate, v.wCommRate01, v.wCommRate02, v.wCommRate03, v.wCommRate04, v.wCommRate05, 
						v.wCommRate06, v.wCommRate07, v.wIntroCommRate01, v.wIntroCommRate02, v.wCompDrinkRate, v.wDrinkRate01, v.wDrinkRate02, v.wDrinkRate03, 
						v.wDrinkRate04, v.wDrinkRate05, v.wDrinkRate06, v.wDrinkRate07, v.wIntroDrinkRate01, v.wIntroDrinkRate02,
						v.wLineGrp, v.wStatus
				From TmpAgentList as r
					inner Join eSettleItemSet v on v.wCompNo = r.wCompNo And v.wAgentCodeIn = r.wAgentCodeIn
				Where v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)	
	END
	*/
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
						v.wLineGrp, v.wStatus, v.wRewardsCodeIn01, v.wRewardsCommRate01, v.wRewardsDrinkRate01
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
						v.wLineGrp, v.wStatus, v.wRewardsCodeIn01, v.wRewardsCommRate01, v.wRewardsDrinkRate01
				From TmpAgentList as r
					inner Join cteAllSettleItemSet v on v.wAgentCodeIn = r.wAgentCodeIn
					inner Join #sCompList_Fn c on c.wCompNo = v.wCompNo AND c.wCageCodeIn = v.wCageCodeIn
				Where v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)
		END
	END	
	--- Set all Rate Setting to zero if Status is 'O'
	IF(@pShowConfirmed = 'Y')
	BEGIN
		Update #sSettleItemSet_Fn Set 
			wCompCommRate=0, 
			wCommRate01=0, wCommRate02=0, wCommRate03=0, wCommRate04=0, wCommRate05=0, wCommRate06=0, wCommRate07=0, wCommRate08=0, wCommRate09=0, wCommRate10=0,   
			wIntroCommRate01=0, wIntroCommRate02=0,
			wCompDrinkRate=0, 
			wDrinkRate01=0, wDrinkRate02=0, wDrinkRate03=0, wDrinkRate04=0, wDrinkRate05=0, wDrinkRate06=0, wDrinkRate07=0, wDrinkRate08=0, wDrinkRate09=0, wDrinkRate10=0,  
			wIntroDrinkRate01=0, wIntroDrinkRate02=0, wRewardsCommRate01=0, wRewardsDrinkRate01=0
		Where wStatus='O'
    END
	ELSE
	BEGIN


		Update #sSettleItemSet_Fn Set 
			wCompCommRate=0, 
			wCommRate01=0, wCommRate02=0, wCommRate03=0, wCommRate04=0, wCommRate05=0, wCommRate06=0, wCommRate07=0, wCommRate08=0, wCommRate09=0, wCommRate10=0,   
			wIntroCommRate01=0, wIntroCommRate02=0, wRewardsCommRate01=0
		Where wStatus='O'
	END
    
	------------------------------------------------------------------------------------------------------
	/*	
		 2019-04-02修改的佣金優先級別，最近本戶的優先級(剩下不夠的就算特批，本戶的優先級最高) ：本戶 >...> AA333 > AA22 > AA1
		2018-10-05 修改的佣金優先級別(級別最高的優先給， 剩下不夠的就算特批，本戶的優先級最高)： 		
		以下 Value值越大，優先級越高
	*/
	-- Level 0： -10(Value)  
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wCompCodeIn, isnull(wCompCommRate,0)/@sBase, isnull(wCompDrinkRate,0)/@sBase, 'N', wStatus,-10,0
			From #sSettleItemSet_Fn Where wCompCodeIn != '' --And (wCompCommRate <> 0  or wCompDrinkRate <>0)
	-- Level 1： 本戶14， 非本戶12
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn01, isnull(wCommRate01,0)/@sBase, isnull(wDrinkRate01,0)/@sBase, 'N', wStatus,CASE WHEN wAgentCodeIn = wAgentCodeIn01 THEN 14 ELSE 1 END,0
			From #sSettleItemSet_Fn Where wAgentCodeIn01 != '' --And (wCommRate01 <> 0  or wDrinkRate01 <>0)
	-- Level 2: 本戶14， 非本戶11
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn02, isnull(wCommRate02,0)/@sBase, isnull(wDrinkRate02,0)/@sBase, 'N', wStatus,CASE WHEN wAgentCodeIn = wAgentCodeIn02 THEN 14 ELSE 2 END,0
			From #sSettleItemSet_Fn Where wAgentCodeIn02 != '' --And (wCommRate02 <> 0  or wDrinkRate02 <>0)
	-- Level 3: 本戶14， 非本戶0
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn03, isnull(wCommRate03,0)/@sBase, isnull(wDrinkRate03,0)/@sBase, 'N', wStatus,CASE WHEN wAgentCodeIn = wAgentCodeIn03 THEN 14 ELSE 3 END,0
			From #sSettleItemSet_Fn Where wAgentCodeIn03 != '' --And (wCommRate03 <> 0  or wDrinkRate03 <>0)
	-- Level 4: 本戶14， 非本戶9
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn04, isnull(wCommRate04,0)/@sBase, isnull(wDrinkRate04,0)/@sBase, 'N', wStatus,CASE WHEN wAgentCodeIn = wAgentCodeIn04 THEN 14 ELSE 4 END,0
			From #sSettleItemSet_Fn Where wAgentCodeIn04 != '' --And (wCommRate04 <> 0  or wDrinkRate04 <>0)
	-- Level 5: 本戶14， 非本戶8
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn05, isnull(wCommRate05,0)/@sBase, isnull(wDrinkRate05,0)/@sBase, 'N', wStatus,CASE WHEN wAgentCodeIn = wAgentCodeIn05 THEN 14 ELSE 5 END,0
			From #sSettleItemSet_Fn Where wAgentCodeIn05 != '' --And (wCommRate05 <> 0  or wDrinkRate05 <>0)
	-- Level 6: 本戶14， 非本戶7
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn06, isnull(wCommRate06,0)/@sBase, isnull(wDrinkRate06,0)/@sBase, 'N', wStatus,CASE WHEN wAgentCodeIn = wAgentCodeIn06 THEN 14 ELSE 6 END,0
			From #sSettleItemSet_Fn Where wAgentCodeIn06 != '' --And (wCommRate06 <> 0  or wDrinkRate06 <>0)
	-- Level 7: 本戶14， 非本戶6
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn07, isnull(wCommRate07,0)/@sBase, isnull(wDrinkRate07,0)/@sBase, 'N', wStatus,CASE WHEN wAgentCodeIn = wAgentCodeIn07 THEN 14 ELSE 7 END,0
			From #sSettleItemSet_Fn Where wAgentCodeIn07 != '' --And (wCommRate07 <> 0  or wDrinkRate07 <>0)
	-- Level 8: 本戶14， 非本戶5
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn08, isnull(wCommRate08,0)/@sBase, isnull(wDrinkRate08,0)/@sBase, 'N', wStatus,CASE WHEN wAgentCodeIn = wAgentCodeIn08 THEN 14 ELSE 8 END,0
			From #sSettleItemSet_Fn Where wAgentCodeIn08 != ''
	-- Level 9: 本戶14， 非本戶4
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn09, isnull(wCommRate09,0)/@sBase, isnull(wDrinkRate09,0)/@sBase, 'N', wStatus,CASE WHEN wAgentCodeIn = wAgentCodeIn09 THEN 14 ELSE 9 END,0
			From #sSettleItemSet_Fn Where wAgentCodeIn09 != ''
	-- Level 10: 本戶14， 非本戶3
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn10, isnull(wCommRate10,0)/@sBase, isnull(wDrinkRate10,0)/@sBase, 'N', wStatus,CASE WHEN wAgentCodeIn = wAgentCodeIn10 THEN 14 ELSE 10 END,0
			From #sSettleItemSet_Fn Where wAgentCodeIn10 != ''
	-- Introducer 01: 本戶14， 非本戶2
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wIntroducerCodeIn01, isnull(wIntroCommRate01,0)/@sBase, isnull(wIntroDrinkRate01,0)/@sBase, 'N', wStatus,11,0
			From #sSettleItemSet_Fn Where wIntroducerCodeIn01 != '' --And (wIntroCommRate01 <> 0  or wIntroDrinkRate01 <>0)
	-- Introducer 02: 本戶14， 非本戶1
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wIntroducerCodeIn02, isnull(wIntroCommRate02,0)/@sBase, isnull(wIntroDrinkRate02,0)/@sBase, 'N', wStatus,12,0
			From #sSettleItemSet_Fn Where wIntroducerCodeIn02 != '' --And (wIntroCommRate02 <> 0  or wIntroDrinkRate02 <>0)
	-- Rewards 01: 本戶14， 非本戶-10
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wRewardsCodeIn01, isnull(wRewardsCommRate01,0)/@sBase, isnull(wRewardsDrinkRate01,0)/@sBase, 'Y', wStatus,-10,0
			From #sSettleItemSet_Fn Where wRewardsCodeIn01 != '' And (isnull(wRewardsCommRate01,0) <> 0  or isnull(wRewardsDrinkRate01,0) <>0)
	---
	------------------------------------------------------------------------------------------------------
	-- Update #sRateList_Fn set wCommRate = (isnull(wCommRate,0)/@sBase), wDrinkRate = (isnull(wDrinkRate,0)/@sBase)
	IF (@pDnAgentCodeIn != '') BEGIN
		Delete #sRateList_Fn Where wAgentCodeIn != @pDnAgentCodeIn
	 END

	/*
	2019-07-04 去掉Delete #sRateList_Fn Where  wLvlAgentCodeIn != @pAgentCodeIn
	  因爲如果Param戶口時, 佣差會根據上下線來算, 如果Delete後, 佣差將會不正確
	*/
	--IF (@pAgentCodeIn != '') BEGIN
	--	Delete #sRateList_Fn Where wLvlAgentCodeIn != @pAgentCodeIn
	--END	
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
	--WHERE wLocationGrp = 'mac01'

	--2018-10-05 处理佣差
	DECLARE @sEndDateStr VARCHAR(8)--, @pYearMth VARCHAR(6) = '201809'--, @sDefaultMainCompNo INT = 95, @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001'

	SELECT @sEndDateStr= Convert(varchar(8), wEndDate, 112) 
		FROM mSettlePeriod 
		 WHERE wCompNo=95 AND wCageCodeIn = '9500000001' And wYear + wMonth = @pYearMth


	;WITH cteSettleItemSet AS (
	 SELECT 
			esis.wCompNo,
			esis.wCageCodeIn,
			esis.wCurrCode,
			esis.wRollTypeCode,
			--2018-09-13 OP#21076->R#51786 佣金差LOGIC 修改
			esis.wCommRate02+esis.wCommRate10 AS wShareCommRate,
			esis.wCommRate10
		FROM dbo.eSettleItemSet esis
		WHERE esis.wType = 'D'
			AND esis.wExpireYearMth = ''
			AND esis.wLineGrp = ''
			AND esis.wRollTypeCode <> 'C'
	),cteHasCapital AS( --2018-10-04 Logic 修改 1.不論任何AGENT, 果個AGENT只要有股本係我地公司,我地就用佢的佣金SETTING 同 公司DEFAULT (股東+代理)佣金設定 黎COMPARE,2.其他CASE 就用佢的佣金SETTING 同 公司DEFAULT (代理)佣金設定 黎COMPARE
	 SELECT e.wAgentCodeIn AS wAgentCodeInCapital
       FROM dbo.eCreditTran e
       INNER JOIN (
              SELECT wAgentCodeIn,
                     e.wCurrCode,
                     max(wCurDateTime) AS wInputDateTime
              FROM dbo.eCreditTran e
              WHERE convert(VARCHAR(8), wCurDateTime, 112) <= @sEndDateStr
              GROUP BY wAgentCodeIn,
                     e.wCurrCode
              ) c
              ON e.wAgentCodeIn = c.wAgentCodeIn
                     AND e.wCurrCode = c.wCurrCode
                     AND e.wCurDateTime = c.wInputDateTime
       WHERE (
                     e.wCapitalAmt > 0
                     OR e.wForeignCapitalAmt > 0
                     )
              AND Convert(VARCHAR(8), e.wCurDateTime, 112) <= @sEndDateStr
       GROUP BY e.wAgentCodeIn
	),
	cteFilter AS(
		SELECT esis.wAgentCodeIn,
			esis.wCompNo,
           esis.wCageCodeIn,
		   esis.wRollTypeCode,
			CASE WHEN wLocationGrp NOT IN ('philip01', 'philip02', 'viet01', 'camb01') AND wLocationGrp <> 'mac01' THEN '' ELSE  esis.wCurrCode END AS wCurrCode,
			CASE WHEN wLocationGrp NOT IN ('philip01', 'philip02', 'viet01', 'camb01') THEN '' ELSE esis.wChipCode END AS wChipCode,
		  	ISNULL(esis.wPlayType,'') AS wPlayType,
           (CASE WHEN hcpt.wAgentCodeInCapital IS NOT NULL THEN csis.wShareCommRate ELSE csis.wCommRate10 END)/@sBase AS wCommRate,
		   ISNULL(esis.wCommRate01,0) +  ISNULL(esis.wCommRate02,0) +  ISNULL(esis.wCommRate03,0) +  ISNULL(esis.wCommRate04,0) +  ISNULL(esis.wCommRate05,0) +  
			ISNULL(esis.wCommRate06,0) +  ISNULL(esis.wCommRate07,0) +  ISNULL(esis.wCommRate08,0) +  ISNULL(esis.wCommRate09,0) +  ISNULL(esis.wCommRate10,0) +  ISNULL(esis.wIntroCommRate01,0) +  ISNULL(esis.wIntroCommRate02,0)  AS wLineCommRate
		FROM #sSettleItemSet_Fn AS esis
		LEFT JOIN cteSettleItemSet csis --為了處理原有貨幣的,后來刪除了,所以改為LEFT JOIN
			ON esis.wCompNo = csis.wCompNo
				AND esis.wCageCodeIn = csis.wCageCodeIn
				AND esis.wRollTypeCode = csis.wRollTypeCode
				AND esis.wCurrCode = csis.wCurrCode
		LEFT JOIN  cteHasCapital AS hcpt --2018-10-04 Logic 修改 1.不論任何AGENT, 果個AGENT只要有股本係我地公司,我地就用佢的佣金SETTING 同 公司DEFAULT (股東+代理)佣金設定 黎COMPARE,2.其他CASE 就用佢的佣金SETTING 同 公司DEFAULT (代理)佣金設定 黎COMPARE
		  ON esis.wAgentCodeIn = hcpt.wAgentCodeInCapital
		INNER JOIN dbo.mCompany mc
			ON esis.wCompNo = mc.wCompNo
	  WHERE  esis.wRollTypeCode <> 'C'
			AND esis.wType = 'I'
			AND esis.wStatus = 'C'
			AND esis.wRollTypeCode IN ('I','CI','S') 		
	)
	INSERT INTO  #sAgentDefaultRateList ( wAgentCodeIn,
	                                     wCompNo,
	                                     wCageCodeIn,
	                                     wRollTypeCode,
	                                     wCurrCode,
	                                     wChipCode,
	                                     wPlayType,
	                                     wCommRate )
					SELECT f.wAgentCodeIn,
                           f.wCompNo,
                           f.wCageCodeIn,
                           f.wRollTypeCode,
                           f.wCurrCode,
                           f.wChipCode,
                           f.wPlayType,
                           f.wCommRate
					  FROM cteFilter f
					  WHERE wLineCommRate > wCommRate
					  

--Loop Agent Default & 算佣差
   DECLARE @sLoop INT ,
			@sRunRecord INT,
			@sKey INT,
			@sLevel int;
   DECLARE @sAgentCodeIn VARCHAR(14),
			@sCompNo INT,
			@sCageCodeIn  VARCHAR(14),
			@sRollTypeCode VARCHAR(10),
			@sPlayType VARCHAR(10),
			@sChipCode VARCHAR(10),
			@sCurrCode VARCHAR(3),
			@sDefaultCommRate  DECIMAL(18,6),
			@sSubCommRate  DECIMAL(18,6);


   SELECT @sLoop = 1, @sRunRecord = COUNT(1) FROM #sAgentDefaultRateList;
  -- SELECT @sRunRecord , COUNT(1) FROM #sRateList_Fn;
   INSERT INTO #sRateList_Fn_filter ( wKey,wCompNo,
                                      wCageCodeIn,
                                      wRollTypeCode,
                                      wPlayType,
                                      wChipCode,
                                      wCurrCode,
                                      wAgentCodeIn,
                                      wLvlAgentCodeIn,
                                      wCommRate,
                                      wDrinkRate,
                                      wIsRewards,
                                      wStatus,
                                      wLevel,
                                      wDiffRate )
							SELECT	f.wKey,f.wCompNo,
								f.wCageCodeIn,
								f.wRollTypeCode,
								wPlayType,
								wChipCode,
								f.wCurrCode,
								f.wAgentCodeIn,
								f.wLvlAgentCodeIn,
								wCommRate,
								wDrinkRate,
								wIsRewards,
								f.wStatus,
								f.wLevel,
								wDiffRate 
							FROM #sRateList_Fn AS f
							INNER JOIN	dbo.mAgent ma ON f.wAgentCodeIn = ma.wAgentCodeIn
							WHERE wCommRate <> 0
								AND wIsRewards = 'N'
								AND ma.wLineGrp NOT IN ('C','G','M','K','U','R')
								AND ma.wShareGrp NOT IN ('OJ','OW','JZU','OZU')
								--AND ma.wShareGrp NOT IN (
								--	SELECT ma.wShareGrp
								--	FROM dbo.mAgentLevel mal
								--	INNER JOIN dbo.mAgent ma
								--		ON ma.wAgentCodeIn = mal.wAgentCodeIn
								--	WHERE mal.wLvlAgentCodeIn = '9500026671' --ZCD
								--		AND mal.wExpireYearMth = ''
								--	GROUP BY ma.wShareGrp
								--	)
								AND ma.wAgentCodeIn NOT IN ( -- Temp Use for 201811 MthEnd
									'9500026786'
								)

   --demo
  -- SET @sRunRecord = 10
   --SELECT TOP 10 * FROM #sAgentDefaultRateList
   declare @sLastRunTime AS datetime2 = dbo.fnUTC8Now();
   WHILE @sLoop <= @sRunRecord
   BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn,
				@sCompNo = wCompNo,
				@sCageCodeIn = wCageCodeIn,
				@sRollTypeCode = wRollTypeCode,
				@sPlayType = wPlayType,
				@sChipCode = wChipCode,
				@sCurrCode = wCurrCode,
				@sDefaultCommRate = wCommRate
			FROM #sAgentDefaultRateList
			WHERE wIndex  = @sLoop;
	     SET @sLevel = 15;
		 WHILE @sLevel >= 0
		 BEGIN
			SET @sKey = NULL;
			 SELECT TOP 1 @sKey = r.wKey, @sSubCommRate = r.wCommRate,@sLevel = r.wLevel
				FROM #sRateList_Fn_filter AS r
				WHERE r.wAgentCodeIn = @sAgentCodeIn AND r.wCompNo = @sCompNo AND r.wCageCodeIn = @sCageCodeIn AND r.wRollTypeCode = @sRollTypeCode AND r.wPlayType = @sPlayType
					AND r.wChipCode = @sChipCode AND r.wCurrCode = @sCurrCode AND 
					r.wLevel < @sLevel AND r.wCommRate <> 0 AND r.wLevel >=0
					ORDER BY r.wLevel desc;
               
			  -- SELECT @sLevel,@sKey, * FROM #sRateList_Fn AS r WHERE r.wAgentCodeIn = @sAgentCodeIn AND r.wCompNo = @sCompNo AND r.wCageCodeIn = @sCageCodeIn AND r.wRollTypeCode = @sRollTypeCode AND r.wPlayType = @sPlayType
					--AND r.wChipCode = @sChipCode AND r.wCurrCode = @sCurrCode ;

			  UPDATE r
				SET r.wDiffRate = CASE WHEN wCommRate > IIF(@sDefaultCommRate < 0, 0,@sDefaultCommRate) THEN  wCommRate - IIF(@sDefaultCommRate < 0, 0,@sDefaultCommRate) ELSE 0 END 
				FROM #sRateList_Fn_filter AS r
				WHERE wKey = @sKey AND r.wLevel >=0

				SET @sDefaultCommRate = @sDefaultCommRate - @sSubCommRate;

			 
				IF ISNULL(@sLevel,0) = 0  OR @sKey IS NULL
				BEGIN	
					SET @sLevel = -1
				END	


		END
		SET @sLoop = @sLoop + 1;
   END

   UPDATE r
	   SET r.wDiffRate =  f.wDiffRate
	  FROM #sRateList_Fn AS r
	  INNER JOIN #sRateList_Fn_filter AS f ON r.wKey = f.wKey
	  WHERE r.wIsRewards = 'N'
  -- print(CONCAT('Start', DATEDIFF(MILLISECOND,@sLastRunTime,dbo.fnUTC8Now())))
	--Tmp Edit For 查數易
	--DELETE 
	--FROM #sRateList_Fn WHERE wCompNo IN (SELECT wCompNo FROM  dbo.mCompany
	--WHERE wLocationGrp = 'mac01') AND wCurrCode = 'CNY'
		
	-- OP#20069 未確認的用Default 股東組佣金食津設定表
	/*
	IF(@pShowConfirmed <> 'Y' AND @pAgentCodeIn <> '')
	BEGIN 
		DECLARE @sShareGroupAgentCodeIn VARCHAR(14) = ''
		DECLARE @sShareGroup NVARCHAR(10) = N''

		SELECT @sShareGroup = ma.wShareGrp 
		FROM dbo.mAgent ma
		WHERE ma.wAgentCodeIn = @pAgentCodeIn

		SELECT @sShareGroupAgentCodeIn = ma.wAgentCodeIn 
		FROM dbo.mAgent ma
		WHERE ma.wIsShareGrp = 'Y'
			AND ma.wShareGrp = @sShareGroup

		UPDATE srlf
		SET srlf.wCommRate = esids.wDefaultCommRate / 10000
		--SELECT srlf.*,esids.* 
		FROM dbo.eSettleItemDrinkSet esids
		INNER JOIN #sRateList_Fn srlf
			ON srlf.wAgentCodeIn = @sShareGroupAgentCodeIn
				AND srlf.wCompNo = esids.wCompNo
				AND srlf.wCageCodeIn = esids.wCageCodeIn
		WHERE srlf.wAgentCodeIn = @pAgentCodeIn
			AND srlf.wStatus = 'O'
			AND esids.wStatus = 'O'
	END 
	*/

	--// OP#20069 股東組佣金食津設定表   ---------------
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
                                AND srlf.wStatus = 'O';			
                END;
			
        END; 
	--//-------------------------------


	Select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate,wDiffRate, wDrinkRate, wIsRewards
		from #sRateList_Fn --WHERE wDiffRate <> 0
		 WHERE ISNULL(@pAgentCodeIn,'') = '' OR wAgentCodeIn = @pAgentCodeIn --2019-10-10_15:04:08 只出AGENTCODEIN = PASS 進來的AGENTCODEIN 

	IF OBJECT_ID('tempdb..#sCompList_Fn') IS NOT NULL
		DROP TABLE #sCompList_Fn
	IF OBJECT_ID('tempdb..#sAgentList_Fn') IS NOT NULL
		DROP TABLE #sAgentList_Fn
	IF OBJECT_ID('tempdb..#sSettleitemset_Fn') IS NOT NULL
		DROP TABLE #sSettleitemset_Fn
	IF OBJECT_ID('tempdb..#sRateList_Fn') IS NOT NULL
		DROP TABLE #sRateList_Fn

	IF OBJECT_ID('tempdb..#sAgentDefaultRateList') IS NOT NULL
		DROP TABLE #sAgentDefaultRateList;
	IF OBJECT_ID('tempdb..#sRateList_Fn_filter') IS NOT NULL
		DROP TABLE #sRateList_Fn_filter;

END









GO
