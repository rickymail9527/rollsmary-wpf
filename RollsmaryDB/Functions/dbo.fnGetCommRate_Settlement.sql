SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetCommRate_Settlement] (
    /*
		Select * from [dbo].[fnGetCommRate_Settlement](0, '201703', '1000010180', '', '', 'N', 'N')	

	***要1齊改的SP***
	***
	[dbo].[fnGetCommRate_Settlement]  係1樣, 要1齊改（沒有特批佣金差額)
	[spq].[GetCommRateV2_Settlement] 系1樣，要1齊改 (有特批佣金差額)
	[spq].[GetCommRateV2_ByAgentList] 系1樣，要1齊改 (有特批佣金差額，用於查某些Agent)
	***
	*/
    @pCompNo		INT,
	@pCageCodeIn VARCHAR(14),
    @pYearMth		VARCHAR(6),
    @pAgentCodeIn	VARCHAR(14),
    @pDnAgentCodeIn VARCHAR(14), -- 如果有入下線, 就指定睇一個下線既數
    @pLocationGrp	VARCHAR(15) = '',
    @pGetAll		VARCHAR(1),
    @pShowConfirmed VARCHAR(1)  = 'Y'
)
RETURNS @sRateList_Fn TABLE (
    wCompNo		INT,
    wCageCodeIn VARCHAR(14),
    wRollTypeCode	VARCHAR(10),
    wPlayType		VARCHAR(5),
    wChipCode		VARCHAR(10),
    wCurrCode		VARCHAR(3),
    wAgentCodeIn	VARCHAR(14),
    wLvlAgentCodeIn VARCHAR(14),
    wCommRate		NUMERIC(18, 6) DEFAULT 0,
    wDrinkRate		NUMERIC(18, 6) DEFAULT 0,
	wIsRewards		VARCHAR(1) DEFAULT 'N'
)
AS
BEGIN
    /*
		remark: if @pWithDownline ='Y' (include Downline)
		1. if @pGetAll ='N' And @pAgentCodeIn ='', get Setting which have rolling Tran at @pYearMth Period
		2. if @pGetAll ='N' And @pAgentCodeIn !='', get Setting which have rolling Tran at @pYearMth Period and related to @pAgentCodeIn 
		3. if @pGetAll ='NT' And @pAgentCodeIn !='', get Setting which have rolling Tran at @pYearMth Period and @pAgentCodeIn 's And 下線 Tree List 
		4. if @pGetAll ='Y', get all Setting base on condition
		5. if @pGetAll ='Y' And @pAgentCodeIn !='', get all Setting base on condition and related to @pAgentCodeIn
		
		** use variable table, it become very slow don't know why
		** not allow to use Temp Table at function
		** can't use where @pCompNo =0 or wCompNo=@pCompNo, it become very slow, and need to handle split
	*/
    DECLARE @sCompList_Fn TABLE (
		wCompNo INT,
		wCageCodeIn VARCHAR(14)
    );
    DECLARE @sAgentList_Fn TABLE (
	   wCompNo	  INT,
	   wCageCodeIn VARCHAR(14),
	   wAgentCodeIn  VARCHAR(14),
	   wRollTypeCode VARCHAR(10)
    );
    DECLARE @sSettleItemSet_Fn TABLE (
	   [RowID]			[BIGINT]		NOT NULL,
	   [wItemSetCodeIn]		[VARCHAR](14)	NOT NULL,
	   [wCompNo]			[INT]		NOT NULL,
	   [wCageCodeIn] [varchar](14)  NOT NULL,
	   [wPeriodCodeIn]		[VARCHAR](14)	NOT NULL,
	   [wPlayType]			[VARCHAR](10)	NULL,
	   [wChipCode]			[VARCHAR](10)	NULL,
	   [wCurrCode]			[VARCHAR](3)	NULL,
	   [wSettleType]		[VARCHAR](10)	NOT NULL,
	   [wType]			[VARCHAR](5)	NULL,
	   [wAgentCodeIn]		[VARCHAR](14)	NULL,
	   [wCompCodeIn]		[VARCHAR](14)	NULL,
	   [wAgentCodeIn01]		[VARCHAR](14)	NULL,
	   [wAgentCodeIn02]		[VARCHAR](14)	NULL,
	   [wAgentCodeIn03]		[VARCHAR](14)	NULL,
	   [wAgentCodeIn04]		[VARCHAR](14)	NULL,
	   [wAgentCodeIn05]		[VARCHAR](14)	NULL,
	   [wAgentCodeIn06]		[VARCHAR](14)	NULL,
	   [wAgentCodeIn07]		[VARCHAR](14)	NULL,
	   [wAgentCodeIn08]		[VARCHAR](14)	NULL,
	   [wAgentCodeIn09]		[VARCHAR](14)	NULL,
	   [wAgentCodeIn10]		[VARCHAR](14)	NULL,
	   [wIntroducerCodeIn01] [VARCHAR](14)	NULL,
	   [wIntroducerCodeIn02] [VARCHAR](14)	NULL,
	   [wRollTypeCode]		[VARCHAR](10)	NULL,
	   [wCompCommRate]		NUMERIC(18, 6) NULL,
	   [wCommRate01]		NUMERIC(18, 6) NULL,
	   [wCommRate02]		NUMERIC(18, 6) NULL,
	   [wCommRate03]		NUMERIC(18, 6) NULL,
	   [wCommRate04]		NUMERIC(18, 6) NULL,
	   [wCommRate05]		NUMERIC(18, 6) NULL,
	   [wCommRate06]		NUMERIC(18, 6) NULL,
	   [wCommRate07]		NUMERIC(18, 6) NULL,
	   [wCommRate08]		NUMERIC(18, 6) NULL,
	   [wCommRate09]		NUMERIC(18, 6) NULL,
	   [wCommRate10]		NUMERIC(18, 6) NULL,
	   [wIntroCommRate01]	NUMERIC(18, 6) NULL,
	   [wIntroCommRate02]	NUMERIC(18, 6) NULL,
	   [wCompDrinkRate]		NUMERIC(18, 6) NULL,
	   [wDrinkRate01]		NUMERIC(18, 6) NULL,
	   [wDrinkRate02]		NUMERIC(18, 6) NULL,
	   [wDrinkRate03]		NUMERIC(18, 6) NULL,
	   [wDrinkRate04]		NUMERIC(18, 6) NULL,
	   [wDrinkRate05]		NUMERIC(18, 6) NULL,
	   [wDrinkRate06]		NUMERIC(18, 6) NULL,
	   [wDrinkRate07]		NUMERIC(18, 6) NULL,
	   [wDrinkRate08]		NUMERIC(18, 6) NULL,
	   [wDrinkRate09]		NUMERIC(18, 6) NULL,
	   [wDrinkRate10]		NUMERIC(18, 6) NULL,
	   [wIntroDrinkRate01]	NUMERIC(18, 6) NULL,
	   [wIntroDrinkRate02]	NUMERIC(18, 6) NULL,
	   [wLineGrp]			NVARCHAR(10)	NULL,
	   [wStatus]			VARCHAR(10)	NULL,
	   [wRewardsCodeIn01] [varchar](14)  NULL,
	   [wRewardsCommRate01] NUMERIC(18,6) NULL,
	   [wRewardsDrinkRate01] NUMERIC(18,6) NULL
    );

    --------------------------------------------------------------------------------------
    --------------------------------------------------------------------------------------
    DECLARE
	   @sBase	 INT,
	   @sYear	 VARCHAR(4),
	   @sMonth VARCHAR(2);
    SET @sBase = 10000;
    SET @sYear = LEFT(@pYearMth, 4);
    SET @sMonth = SUBSTRING(@pYearMth, 5, 2);
    --------------------------------------------------------------------------------------	
    IF (@pCompNo = 0 OR @pCageCodeIn = '')
    BEGIN
		INSERT INTO @sCompList_Fn
		SELECT mc1.wCompNo,
			mc2.wCageCodeIn
		FROM mCompany mc1
		INNER JOIN dbo.mCage mc2
			ON mc2.wCompNo = mc1.wCompNo
		WHERE (
				@pLocationGrp = ''
				OR mc1.wLocationGrp = @pLocationGrp
				);
    END;
    ELSE
    BEGIN
	   INSERT INTO @sCompList_Fn SELECT @pCompNo, @pCageCodeIn;
    END;
    --SELECT * FROM @sCompList_Fn return
    --------------------------------------------------------------------------------------	
    -- Get IOU Bonus Tran
    --Insert into @sIOUBonus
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

		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(@pYearMth + '01')

		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);							

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pYearMth + '01';
		SELECT @sUseArchRollTran = dbo.fnGetUseArchTable( @sTable, @sDateTime,@sUseArchRollTran )

	   IF (@pAgentCodeIn = '')
	   BEGIN
		 

		  ;WITH cteAllRollTran AS
		   (
			  SELECT wAgentCodeIn, wTranNo, wShowType FROM arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			  UNION ALL
			  SELECT wAgentCodeIn, wTranNo, wShowType FROM dbo.eRollTran WITH (nolock)
		   ),
			   cteAllRollTranDtl AS
		   (
			  SELECT wCompNo, wCageCodeIn, wTranNo, RowID, wYear, wMonth FROM arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			  UNION ALL
			  SELECT wCompNo, wCageCodeIn, wTranNo, RowID, wYear, wMonth FROM dbo.eRollTranDtl WITH (nolock)
		   )
		  INSERT INTO @sAgentList_Fn
		  SELECT
			 rd.wCompNo,
			 rd.wCageCodeIn,
			 t.wAgentCodeIn,
			 rr.wRollTypeCode
		  FROM cteAllRollTranDtl rd
		  INNER JOIN cteAllRollTran t WITH (nolock) ON t.wTranNo = rd.wTranNo
		  INNER JOIN eRollTranDtlRatio rr ON rr.wReferRID = rd.RowID
		  --Left Join @sIOUBonus b on b.wRollTranNo = t.wTranNo
		  WHERE rd.wYear + rd.wMonth = @pYearMth
			   AND ((	  rr.wRollRatio != 0
					  AND ISNULL(t.wShowType, '') IN ('','E')
				   )
				   OR ISNULL(t.wShowType, '') IN ('BX', 'B','BE')
				  )
		  GROUP BY rd.wCompNo,
				 rd.wCageCodeIn,
				 t.wAgentCodeIn,
				 rr.wRollTypeCode; --, b.wRid Having (SUM(rr.wRollRatio)<>0 or b.wRid is not null)
	   END;
	   ELSE
	   BEGIN
		  -- With Down Line
		  ;WITH TmpSettleItemSetLevel AS
		   (
			  SELECT
				 wAgentCodeIn,
				 wLvlAgentCodeIn
			  FROM eSettleItemSetLevel s
			  WHERE s.wEffectYearMth <= @pYearMth
				   AND (	 s.wExpireYearMth = ''
						 OR s.wExpireYearMth >= @pYearMth
					  )
				   AND wLvlAgentCodeIn = @pAgentCodeIn
				   AND (	 @pDnAgentCodeIn = ''
						 OR wAgentCodeIn = @pDnAgentCodeIn
					  )
		   ),
			   cteAllRollTran AS
		   (
			  SELECT wAgentCodeIn, wTranNo, wShowType FROM arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			  UNION ALL
			  SELECT wAgentCodeIn, wTranNo, wShowType FROM dbo.eRollTran WITH (nolock)
		   ),
			   cteAllRollTranDtl AS
		   (
			  SELECT wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, RowID, wYear, wMonth FROM arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			  UNION ALL
			  SELECT wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, RowID, wYear, wMonth FROM dbo.eRollTranDtl WITH (nolock)
		   )
		  INSERT INTO @sAgentList_Fn
		  SELECT
			 rd.wCompNo,
			 rd.wCageCodeIn,
			 t.wAgentCodeIn,
			 rr.wRollTypeCode
		  FROM TmpSettleItemSetLevel v
		  INNER JOIN cteAllRollTranDtl rd WITH (nolock) ON rd.wAgentCodeIn = v.wAgentCodeIn
		  INNER JOIN cteAllRollTran t WITH (nolock) ON t.wTranNo = rd.wTranNo
		  INNER JOIN eRollTranDtlRatio rr ON rr.wReferRID = rd.RowID
		  --Left Join @sIOUBonus b on b.wRollTranNo = t.wTranNo	
		  WHERE rd.wYear + rd.wMonth = @pYearMth
			   AND ((	  rr.wRollRatio != 0
					  AND ISNULL(t.wShowType, '') IN ('','E')
				   )
				   OR ISNULL(t.wShowType, '') IN ('BX', 'B', 'BE')
				  )
		  GROUP BY rd.wCompNo,
				 rd.wCageCodeIn,
				 t.wAgentCodeIn,
				 rr.wRollTypeCode; --, b.wRid Having (SUM(rr.wRollRatio)<>0 or b.wRid is not null)					
	   END;
    END;
    --select * from @sIOUBonus
    --select * from @sAgentList_Fn;return;
    --------------------------------------------------------------------------------------
    IF (@pGetAll = 'N')
    BEGIN
	   INSERT INTO @sSettleItemSet_Fn
	   SELECT
		  v.RowID,
		  v.wItemSetCodeIn,
		  v.wCompNo,
		  v.wCageCodeIn,
		  v.wPeriodCodeIn,
		  ISNULL(v.wPlayType, ''),
		  v.wChipCode,
		  v.wCurrCode,
		  v.wSettleType,
		  v.wType,
		  v.wAgentCodeIn,
		  v.wCompCodeIn,
		  v.wAgentCodeIn01,
		  v.wAgentCodeIn02,
		  v.wAgentCodeIn03,
		  v.wAgentCodeIn04,
		  v.wAgentCodeIn05,
		  v.wAgentCodeIn06,
		  v.wAgentCodeIn07,
		  v.wAgentCodeIn08,
		  v.wAgentCodeIn09,
		  v.wAgentCodeIn10,
		  v.wIntroducerCodeIn01,
		  v.wIntroducerCodeIn02,
		  v.wRollTypeCode,
		  v.wCompCommRate,
		  v.wCommRate01,
		  v.wCommRate02,
		  v.wCommRate03,
		  v.wCommRate04,
		  v.wCommRate05,
		  v.wCommRate06,
		  v.wCommRate07,
		  v.wCommRate08,
		  v.wCommRate09,
		  v.wCommRate10,
		  v.wIntroCommRate01,
		  v.wIntroCommRate02,
		  v.wCompDrinkRate,
		  v.wDrinkRate01,
		  v.wDrinkRate02,
		  v.wDrinkRate03,
		  v.wDrinkRate04,
		  v.wDrinkRate05,
		  v.wDrinkRate06,
		  v.wDrinkRate07,
		  v.wDrinkRate08,
		  v.wDrinkRate09,
		  v.wDrinkRate10,
		  v.wIntroDrinkRate01,
		  v.wIntroDrinkRate02,
		  v.wLineGrp,
		  v.wStatus,
		  v.wRewardsCodeIn01,
		  v.wRewardsCommRate01,
		  v.wRewardsDrinkRate01
	   FROM @sAgentList_Fn AS r
	   INNER JOIN eSettleItemSet v ON v.wCompNo = r.wCompNo
								AND v.wCageCodeIn = r.wCageCodeIn
							    AND v.wRollTypeCode = r.wRollTypeCode
							    AND v.wAgentCodeIn = r.wAgentCodeIn
	   WHERE v.wEffectYearMth <= @pYearMth
		    AND (	  v.wExpireYearMth = ''
				  OR v.wExpireYearMth >= @pYearMth
			   ); --And v.wStatus='C'	
    END;
    ELSE
    BEGIN
	   IF (@pAgentCodeIn = '')
	   BEGIN
		  -- Get All Level Setting
		  INSERT INTO @sSettleItemSet_Fn
		  SELECT
			 v.RowID,
			 v.wItemSetCodeIn,
			 v.wCompNo,
			 v.wCageCodeIn,
			 v.wPeriodCodeIn,
			 ISNULL(v.wPlayType, ''),
			 v.wChipCode,
			 v.wCurrCode,
			 v.wSettleType,
			 v.wType,
			 v.wAgentCodeIn,
			 v.wCompCodeIn,
			 v.wAgentCodeIn01,
			 v.wAgentCodeIn02,
			 v.wAgentCodeIn03,
			 v.wAgentCodeIn04,
			 v.wAgentCodeIn05,
			 v.wAgentCodeIn06,
			 v.wAgentCodeIn07,
			 v.wAgentCodeIn08,
			 v.wAgentCodeIn09,
			 v.wAgentCodeIn10,
			 v.wIntroducerCodeIn01,
			 v.wIntroducerCodeIn02,
			 v.wRollTypeCode,
			 v.wCompCommRate,
			 v.wCommRate01,
			 v.wCommRate02,
			 v.wCommRate03,
			 v.wCommRate04,
			 v.wCommRate05,
			 v.wCommRate06,
			 v.wCommRate07,
			 v.wCommRate08,
			 v.wCommRate09,
			 v.wCommRate10,
			 v.wIntroCommRate01,
			 v.wIntroCommRate02,
			 v.wCompDrinkRate,
			 v.wDrinkRate01,
			 v.wDrinkRate02,
			 v.wDrinkRate03,
			 v.wDrinkRate04,
			 v.wDrinkRate05,
			 v.wDrinkRate06,
			 v.wDrinkRate07,
			 v.wDrinkRate08,
			 v.wDrinkRate09,
			 v.wDrinkRate10,
			 v.wIntroDrinkRate01,
			 v.wIntroDrinkRate02,
			 v.wLineGrp,
			 v.wStatus,
			 v.wRewardsCodeIn01,
			 v.wRewardsCommRate01,
			 v.wRewardsDrinkRate01
		  FROM @sCompList_Fn c
		  INNER JOIN eSettleItemSet v 
			ON v.wCompNo = c.wCompNo
				AND v.wCageCodeIn = c.wCageCodeIn
		  WHERE v.wEffectYearMth <= @pYearMth
			   AND (	 v.wExpireYearMth = ''
					 OR v.wExpireYearMth >= @pYearMth
				  );
	   END;
	   ELSE
	   BEGIN
		  -- Get All Level Setting
		  ;WITH TmpAgentList AS
		   (
			  SELECT wAgentCodeIn
			  FROM eSettleItemSetLevel s
			  WHERE s.wEffectYearMth <= @pYearMth
				   AND (	 s.wExpireYearMth = ''
						 OR s.wExpireYearMth >= @pYearMth
					  )
				   AND wLvlAgentCodeIn = @pAgentCodeIn
				   AND (	 @pDnAgentCodeIn = ''
						 OR wAgentCodeIn = @pDnAgentCodeIn
					  )
			  GROUP BY wAgentCodeIn
		   )
		  INSERT INTO @sSettleItemSet_Fn
		  SELECT
			 v.RowID,
			 v.wItemSetCodeIn,
			 v.wCompNo,
			 v.wCageCodeIn,
			 v.wPeriodCodeIn,
			 ISNULL(v.wPlayType, ''),
			 v.wChipCode,
			 v.wCurrCode,
			 v.wSettleType,
			 v.wType,
			 v.wAgentCodeIn,
			 v.wCompCodeIn,
			 v.wAgentCodeIn01,
			 v.wAgentCodeIn02,
			 v.wAgentCodeIn03,
			 v.wAgentCodeIn04,
			 v.wAgentCodeIn05,
			 v.wAgentCodeIn06,
			 v.wAgentCodeIn07,
			 v.wAgentCodeIn08,
			 v.wAgentCodeIn09,
			 v.wAgentCodeIn10,
			 v.wIntroducerCodeIn01,
			 v.wIntroducerCodeIn02,
			 v.wRollTypeCode,
			 v.wCompCommRate,
			 v.wCommRate01,
			 v.wCommRate02,
			 v.wCommRate03,
			 v.wCommRate04,
			 v.wCommRate05,
			 v.wCommRate06,
			 v.wCommRate07,
			 v.wCommRate08,
			 v.wCommRate09,
			 v.wCommRate10,
			 v.wIntroCommRate01,
			 v.wIntroCommRate02,
			 v.wCompDrinkRate,
			 v.wDrinkRate01,
			 v.wDrinkRate02,
			 v.wDrinkRate03,
			 v.wDrinkRate04,
			 v.wDrinkRate05,
			 v.wDrinkRate06,
			 v.wDrinkRate07,
			 v.wDrinkRate08,
			 v.wDrinkRate09,
			 v.wDrinkRate10,
			 v.wIntroDrinkRate01,
			 v.wIntroDrinkRate02,
			 v.wLineGrp,
			 v.wStatus,
			 v.wRewardsCodeIn01,
			 v.wRewardsCommRate01,
			 v.wRewardsDrinkRate01
		  FROM TmpAgentList AS r
		  INNER JOIN eSettleItemSet v ON v.wAgentCodeIn = r.wAgentCodeIn
		  INNER JOIN @sCompList_Fn c 
			  ON c.wCompNo = v.wCompNo
				AND c.wCageCodeIn = v.wCageCodeIn
		  WHERE v.wEffectYearMth <= @pYearMth
			   AND (	 v.wExpireYearMth = ''
					 OR v.wExpireYearMth >= @pYearMth
				  );
	   END;
    END;
    --- Set all Rate Setting to zero if Status is 'O'
    IF (@pShowConfirmed = 'Y')
    BEGIN
	   UPDATE @sSettleItemSet_Fn
	   SET
		  wCompCommRate = 0,
		  wCommRate01 = 0,
		  wCommRate02 = 0,
		  wCommRate03 = 0,
		  wCommRate04 = 0,
		  wCommRate05 = 0,
		  wCommRate06 = 0,
		  wCommRate07 = 0,
		  wCommRate08 = 0,
		  wCommRate09 = 0,
		  wCommRate10 = 0,
		  wIntroCommRate01 = 0,
		  wIntroCommRate02 = 0,
		  wCompDrinkRate = 0,
		  wDrinkRate01 = 0,
		  wDrinkRate02 = 0,
		  wDrinkRate03 = 0,
		  wDrinkRate04 = 0,
		  wDrinkRate05 = 0,
		  wDrinkRate06 = 0,
		  wDrinkRate07 = 0,
		  wDrinkRate08 = 0,
		  wDrinkRate09 = 0,
		  wDrinkRate10 = 0,
		  wIntroDrinkRate01 = 0,
		  wIntroDrinkRate02 = 0,
		  wRewardsCommRate01 = 0,
		  wRewardsDrinkRate01 = 0
	   WHERE wStatus = 'O';
    END;
    ELSE
    BEGIN
	   UPDATE @sSettleItemSet_Fn
	   SET
		  wCompCommRate = 0,
		  wCommRate01 = 0,
		  wCommRate02 = 0,
		  wCommRate03 = 0,
		  wCommRate04 = 0,
		  wCommRate05 = 0,
		  wCommRate06 = 0,
		  wCommRate07 = 0,
		  wCommRate08 = 0,
		  wCommRate09 = 0,
		  wCommRate10 = 0,
		  wIntroCommRate01 = 0,
		  wIntroCommRate02 = 0,
		  wRewardsCommRate01 = 0
	   WHERE wStatus = 'O';
    END;

    ------------------------------------------------------------------------------------------------------
    -- Level 0
    INSERT INTO @sRateList_Fn
    SELECT
	   wCompNo,
	   wCageCodeIn,
	   wRollTypeCode,
	   wPlayType,
	   wChipCode,
	   wCurrCode,
	   wAgentCodeIn,
	   wCompCodeIn,
	   ISNULL(wCompCommRate, 0) / @sBase,
	   ISNULL(wCompDrinkRate, 0) / @sBase,
	   'N'
    FROM @sSettleItemSet_Fn
    WHERE wCompCodeIn != ''; --And (wCompCommRate <> 0  or wCompDrinkRate <>0)
    -- Level 1
    INSERT INTO @sRateList_Fn
    SELECT
	   wCompNo,
	   wCageCodeIn,
	   wRollTypeCode,
	   wPlayType,
	   wChipCode,
	   wCurrCode,
	   wAgentCodeIn,
	   wAgentCodeIn01,
	   ISNULL(wCommRate01, 0) / @sBase,
	   ISNULL(wDrinkRate01, 0) / @sBase,
	   'N'
    FROM @sSettleItemSet_Fn
    WHERE wAgentCodeIn01 != ''; --And (wCommRate01 <> 0  or wDrinkRate01 <>0)
    -- Level 2
    INSERT INTO @sRateList_Fn
    SELECT
	   wCompNo,
	   wCageCodeIn,
	   wRollTypeCode,
	   wPlayType,
	   wChipCode,
	   wCurrCode,
	   wAgentCodeIn,
	   wAgentCodeIn02,
	   ISNULL(wCommRate02, 0) / @sBase,
	   ISNULL(wDrinkRate02, 0) / @sBase,
	   'N'
    FROM @sSettleItemSet_Fn
    WHERE wAgentCodeIn02 != ''; --And (wCommRate02 <> 0  or wDrinkRate02 <>0)
    -- Level 3
    INSERT INTO @sRateList_Fn
    SELECT
	   wCompNo,
	   wCageCodeIn,
	   wRollTypeCode,
	   wPlayType,
	   wChipCode,
	   wCurrCode,
	   wAgentCodeIn,
	   wAgentCodeIn03,
	   ISNULL(wCommRate03, 0) / @sBase,
	   ISNULL(wDrinkRate03, 0) / @sBase,
	   'N'
    FROM @sSettleItemSet_Fn
    WHERE wAgentCodeIn03 != ''; --And (wCommRate03 <> 0  or wDrinkRate03 <>0)
    -- Level 4
    INSERT INTO @sRateList_Fn
    SELECT
	   wCompNo,
	   wCageCodeIn,
	   wRollTypeCode,
	   wPlayType,
	   wChipCode,
	   wCurrCode,
	   wAgentCodeIn,
	   wAgentCodeIn04,
	   ISNULL(wCommRate04, 0) / @sBase,
	   ISNULL(wDrinkRate04, 0) / @sBase,
	   'N'
    FROM @sSettleItemSet_Fn
    WHERE wAgentCodeIn04 != ''; --And (wCommRate04 <> 0  or wDrinkRate04 <>0)
    -- Level 5
    INSERT INTO @sRateList_Fn
    SELECT
	   wCompNo,
	   wCageCodeIn,
	   wRollTypeCode,
	   wPlayType,
	   wChipCode,
	   wCurrCode,
	   wAgentCodeIn,
	   wAgentCodeIn05,
	   ISNULL(wCommRate05, 0) / @sBase,
	   ISNULL(wDrinkRate05, 0) / @sBase,
	   'N'
    FROM @sSettleItemSet_Fn
    WHERE wAgentCodeIn05 != ''; --And (wCommRate05 <> 0  or wDrinkRate05 <>0)
    -- Level 6
    INSERT INTO @sRateList_Fn
    SELECT
	   wCompNo,
	   wCageCodeIn,
	   wRollTypeCode,
	   wPlayType,
	   wChipCode,
	   wCurrCode,
	   wAgentCodeIn,
	   wAgentCodeIn06,
	   ISNULL(wCommRate06, 0) / @sBase,
	   ISNULL(wDrinkRate06, 0) / @sBase,
	   'N'
    FROM @sSettleItemSet_Fn
    WHERE wAgentCodeIn06 != ''; --And (wCommRate06 <> 0  or wDrinkRate06 <>0)
    -- Level 7
    INSERT INTO @sRateList_Fn
    SELECT
	   wCompNo,
	   wCageCodeIn,
	   wRollTypeCode,
	   wPlayType,
	   wChipCode,
	   wCurrCode,
	   wAgentCodeIn,
	   wAgentCodeIn07,
	   ISNULL(wCommRate07, 0) / @sBase,
	   ISNULL(wDrinkRate07, 0) / @sBase,
	   'N'
    FROM @sSettleItemSet_Fn
    WHERE wAgentCodeIn07 != ''; --And (wCommRate07 <> 0  or wDrinkRate07 <>0)
    -- Level 8
    INSERT INTO @sRateList_Fn
    SELECT
	   wCompNo,
	   wCageCodeIn,
	   wRollTypeCode,
	   wPlayType,
	   wChipCode,
	   wCurrCode,
	   wAgentCodeIn,
	   wAgentCodeIn08,
	   ISNULL(wCommRate08, 0) / @sBase,
	   ISNULL(wDrinkRate08, 0) / @sBase,
	   'N'
    FROM @sSettleItemSet_Fn
    WHERE wAgentCodeIn08 != '';
    -- Level 9
    INSERT INTO @sRateList_Fn
    SELECT
	   wCompNo,
	   wCageCodeIn,
	   wRollTypeCode,
	   wPlayType,
	   wChipCode,
	   wCurrCode,
	   wAgentCodeIn,
	   wAgentCodeIn09,
	   ISNULL(wCommRate09, 0) / @sBase,
	   ISNULL(wDrinkRate09, 0) / @sBase,
	   'N'
    FROM @sSettleItemSet_Fn
    WHERE wAgentCodeIn09 != '';
    -- Level 10
    INSERT INTO @sRateList_Fn
    SELECT
	   wCompNo,
	   wCageCodeIn,
	   wRollTypeCode,
	   wPlayType,
	   wChipCode,
	   wCurrCode,
	   wAgentCodeIn,
	   wAgentCodeIn10,
	   ISNULL(wCommRate10, 0) / @sBase,
	   ISNULL(wDrinkRate10, 0) / @sBase,
	   'N'
    FROM @sSettleItemSet_Fn
    WHERE wAgentCodeIn10 != '';
    -- Introducer 01
    INSERT INTO @sRateList_Fn
    SELECT
	   wCompNo,
	   wCageCodeIn,
	   wRollTypeCode,
	   wPlayType,
	   wChipCode,
	   wCurrCode,
	   wAgentCodeIn,
	   wIntroducerCodeIn01,
	   ISNULL(wIntroCommRate01, 0) / @sBase,
	   ISNULL(wIntroDrinkRate01, 0) / @sBase,
	   'N'
    FROM @sSettleItemSet_Fn
    WHERE wIntroducerCodeIn01 != ''; --And (wIntroCommRate01 <> 0  or wIntroDrinkRate01 <>0)
    -- Introducer 02
    INSERT INTO @sRateList_Fn
    SELECT
	   wCompNo,
	   wCageCodeIn,
	   wRollTypeCode,
	   wPlayType,
	   wChipCode,
	   wCurrCode,
	   wAgentCodeIn,
	   wIntroducerCodeIn02,
	   ISNULL(wIntroCommRate02, 0) / @sBase,
	   ISNULL(wIntroDrinkRate02, 0) / @sBase,
	   'N'
    FROM @sSettleItemSet_Fn
    WHERE wIntroducerCodeIn02 != ''; --And (wIntroCommRate02 <> 0  or wIntroDrinkRate02 <>0)
    -- Rewards 01
    INSERT INTO @sRateList_Fn
    SELECT
	   wCompNo,
	   wCageCodeIn,
	   wRollTypeCode,
	   wPlayType,
	   wChipCode,
	   wCurrCode,
	   wAgentCodeIn,
	   wRewardsCodeIn01,
	   ISNULL(wRewardsCommRate01, 0) / @sBase,
	   ISNULL(wRewardsDrinkRate01, 0) / @sBase,
	   'Y'
    FROM @sSettleItemSet_Fn
    WHERE wIntroducerCodeIn02 != ''; --And (wIntroCommRate02 <> 0  or wIntroDrinkRate02 <>0)
    ---
    ------------------------------------------------------------------------------------------------------
    -- Update @sRateList_Fn set wCommRate = (isnull(wCommRate,0)/@sBase), wDrinkRate = (isnull(wDrinkRate,0)/@sBase)
    IF (@pDnAgentCodeIn != '')
    BEGIN
	   DELETE @sRateList_Fn WHERE wAgentCodeIn != @pDnAgentCodeIn;
    END;
    IF (@pAgentCodeIn != '')
    BEGIN
	   DELETE @sRateList_Fn WHERE wLvlAgentCodeIn != @pAgentCodeIn;
    END;
    ---	

    UPDATE fn
    SET
	   wPlayType = '',
	   wChipCode = '',
	   wCurrCode = CASE WHEN wLocationGrp = 'mac01' THEN fn.wCurrCode ELSE '' END
    FROM @sRateList_Fn fn
    INNER JOIN dbo.mCompany mc ON fn.wCompNo = mc.wCompNo
    WHERE wLocationGrp NOT IN ('philip01', 'philip02', 'viet01', 'camb01');

    DELETE FROM @sRateList_Fn
    WHERE wCompNo IN (SELECT wCompNo FROM dbo.mCompany WHERE wLocationGrp IN ('philip01', 'philip02', 'viet01', 'camb01'))
		AND ISNULL(wPlayType, '') = '';
    --WHERE wLocationGrp = 'mac01'

    --Tmp Edit For 查數易
    --DELETE 
    --FROM @sRateList_Fn WHERE wCompNo IN (SELECT wCompNo FROM  dbo.mCompany
    --WHERE wLocationGrp = 'mac01') AND wCurrCode = 'CNY'

    RETURN;
END;




GO
