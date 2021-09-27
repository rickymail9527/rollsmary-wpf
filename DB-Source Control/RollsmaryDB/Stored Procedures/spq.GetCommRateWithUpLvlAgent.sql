SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCommRateWithUpLvlAgent]
(
	/*
		EXEC spq.GetCommRateWithUpLvlAgent 
			@pAgentCodeIn = '1000055773', -- varchar(14)
			@pLvlAgentCodeIn = '1000050066', -- varchar(14)
			@pCompNo = 30, -- int
			@pCageCodeIn = '3000000001', -- varchar(14)
			@pYearMth = '201802', -- varchar(6)
			@pRollTypeCode = 'C', -- varchar(10)
			@pChipCode = 'HKDCNYA', -- varchar(10)
			@pCurrCode = 'CNY', -- varchar(3)
			@pPlayType = 'TEL', -- varchar(10)
			@pShowConfirmed = 'Y' -- varchar(1)
	*/
	@pAgentCodeIn			VARCHAR(14),
	@pLvlAgentCodeIn		VARCHAR(14),
	@pCompNo				INT,
	@pCageCodeIn			VARCHAR(14),
	@pYearMth				VARCHAR(6),
	@pRollTypeCode			VARCHAR(10),
	@pChipCode				VARCHAR(10),
	@pCurrCode				VARCHAR(3),
	@pPlayType				VARCHAR(10),
	@pGetCompDefault		VARCHAR(1)
)
AS
BEGIN
	SET NOCOUNT ON

    CREATE TABLE #sSettleItemSet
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

	CREATE TABLE #sRateList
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
		wLevel INT
    );

	-- Update Setting
	/*
		--mac01
		ChipCode -- HKD
		CurrCode -- HKD, CNY

		-- kor01
		ChipCode -- HKD
		CurrCode -- HKD

		-- aust01
		ChipCode -- HKD
		CurrCode -- HKD

		-- philip02, viet01, camb01
		跟RollCombo
	*/

	DECLARE 	
		@sAgentLevel		INT, 
		@sAgentUpLvl		INT, 
		@sBase				INT,
		@sLocationGrp		VARCHAR(15)


	SET @sBase = 10000;
	SELECT @sLocationGrp = mc.wLocationGrp FROM dbo.mCompany mc WHERE mc.wCompNo = @pCompNo
	SET @pChipCode = CASE WHEN @sLocationGrp IN ('mac01', 'kor01', 'aust01') THEN 'HKD' ELSE @pChipCode END;
	SET @pCurrCode = CASE WHEN @sLocationGrp IN ('kor01', 'aust01') THEN 'HKD' ELSE @pCurrCode END;
	SET @pPlayType = CASE WHEN @sLocationGrp IN ('mac01', 'kor01', 'aust01') THEN '' ELSE @pPlayType END;

	INSERT INTO #sSettleItemSet
			( RowID, wItemSetCodeIn, wCompNo, wCageCodeIn, wPeriodCodeIn, wPlayType, wChipCode, wCurrCode, wSettleType,
				wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04,
				wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10,
				wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate, wCommRate01, wCommRate02,
				wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10,
				wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04,
				wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01,
				wIntroDrinkRate02, wLineGrp, wStatus, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01 )
	SELECT esis.RowID, esis.wItemSetCodeIn, esis.wCompNo, esis.wCageCodeIn, esis.wPeriodCodeIn, esis.wPlayType, esis.wChipCode, esis.wCurrCode, esis.wSettleType, 
			esis.wType, esis.wAgentCodeIn, esis.wCompCodeIn, esis.wAgentCodeIn01, esis.wAgentCodeIn02, esis.wAgentCodeIn03,
			esis.wAgentCodeIn04, esis.wAgentCodeIn05, esis.wAgentCodeIn06, esis.wAgentCodeIn07, esis.wAgentCodeIn08,
			esis.wAgentCodeIn09, esis.wAgentCodeIn10, esis.wIntroducerCodeIn01, esis.wIntroducerCodeIn02, esis.wRollTypeCode,
			esis.wCompCommRate, esis.wCommRate01, esis.wCommRate02, esis.wCommRate03, esis.wCommRate04, esis.wCommRate05,
			esis.wCommRate06, esis.wCommRate07, esis.wCommRate08, esis.wCommRate09, esis.wCommRate10, esis.wIntroCommRate01,
			esis.wIntroCommRate02, esis.wCompDrinkRate, esis.wDrinkRate01, esis.wDrinkRate02, esis.wDrinkRate03,
			esis.wDrinkRate04, esis.wDrinkRate05, esis.wDrinkRate06, esis.wDrinkRate07, esis.wDrinkRate08, esis.wDrinkRate09,
			esis.wDrinkRate10, esis.wIntroDrinkRate01, esis.wIntroDrinkRate02, esis.wLineGrp,esis.wStatus, esis.wRewardsCodeIn01,
			esis.wRewardsCommRate01, esis.wRewardsDrinkRate01 
	FROM dbo.eSettleItemSet esis
	WHERE 
		esis.wCompNo = @pCompNo
		AND esis.wCageCodeIn = @pCageCodeIn
		AND esis.wAgentCodeIn = @pAgentCodeIn
		AND esis.wEffectYearMth <= @pYearMth
		AND (esis.wExpireYearMth = '' OR esis.wExpireYearMth >= @pYearMth)
		AND esis.wRollTypeCode = @pRollTypeCode
		AND esis.wChipCode = @pChipCode
		AND esis.wCurrCode = @pCurrCode
		AND ISNULL(esis.wPlayType, '') = @pPlayType


	--- update setting if Status is 'O'
	IF(@pGetCompDefault = 'Y')
	BEGIN
		;WITH cteAllSettleItemSet AS (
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
			WHERE esis.wType = 'D' AND esis.wEffectYearMth <= @pYearMth And (esis.wExpireYearMth='' or esis.wExpireYearMth>= @pYearMth) AND esis.wLineGrp = ''			
		)		
		UPDATE ssisf
		SET 
			ssisf.wCompCommRate = casi.wCompCommRate,
			ssisf.wCommRate01 = casi.wCommRate01,
			ssisf.wCommRate02 = casi.wCommRate02,
			ssisf.wCommRate03 = casi.wCommRate03,
			ssisf.wCommRate04 = casi.wCommRate04,
			ssisf.wCommRate05 = casi.wCommRate05,
			ssisf.wCommRate06 = casi.wCommRate06,
			ssisf.wCommRate07 = casi.wCommRate07,
			ssisf.wCommRate08 = casi.wCommRate08,
			ssisf.wCommRate09 = casi.wCommRate09,
			ssisf.wCommRate10 = casi.wCommRate10,
			ssisf.wIntroCommRate01 = casi.wIntroCommRate01,
			ssisf.wIntroCommRate02 = casi.wIntroCommRate02,

			ssisf.wCompDrinkRate = casi.wCompDrinkRate,
			ssisf.wDrinkRate01 = casi.wDrinkRate01,
			ssisf.wDrinkRate02 = casi.wDrinkRate02,
			ssisf.wDrinkRate03 = casi.wDrinkRate03,
			ssisf.wDrinkRate04 = casi.wDrinkRate04,
			ssisf.wDrinkRate05 = casi.wDrinkRate05,
			ssisf.wDrinkRate06 = casi.wDrinkRate06,
			ssisf.wDrinkRate07 = casi.wDrinkRate07,
			ssisf.wDrinkRate08 = casi.wDrinkRate08,
			ssisf.wDrinkRate09 = casi.wDrinkRate09,
			ssisf.wDrinkRate10 = casi.wDrinkRate10,
			ssisf.wIntroDrinkRate01 = casi.wIntroDrinkRate01,
			ssisf.wIntroDrinkRate02 = casi.wIntroDrinkRate02,

			ssisf.wRewardsCommRate01 = casi.wRewardsCommRate01,
			ssisf.wRewardsDrinkRate01 = casi.wRewardsDrinkRate01
		FROM #sSettleItemSet ssisf
		INNER JOIN cteAllSettleItemSet casi
			ON casi.wRollTypeCode = ssisf.wRollTypeCode
			AND ISNULL(casi.wPlayType, '') = ssisf.wPlayType
			AND casi.wChipCode = ssisf.wChipCode
			AND casi.wCurrCode = ssisf.wCurrCode
			AND casi.wCompNo = ssisf.wCompNo
			AND casi.wCageCodeIn = ssisf.wCageCodeIn
		WHERE
			ssisf.wStatus = 'O'
    END
	ELSE
	BEGIN
			
		Update #sSettleItemSet Set 
			wCompCommRate=0, 
			wCommRate01=0, wCommRate02=0, wCommRate03=0, wCommRate04=0, wCommRate05=0, wCommRate06=0, wCommRate07=0, wCommRate08=0, wCommRate09=0, wCommRate10=0,   
			wIntroCommRate01=0, wIntroCommRate02=0,
			wCompDrinkRate=0, 
			wDrinkRate01=0, wDrinkRate02=0, wDrinkRate03=0, wDrinkRate04=0, wDrinkRate05=0, wDrinkRate06=0, wDrinkRate07=0, wDrinkRate08=0, wDrinkRate09=0, wDrinkRate10=0,  
			wIntroDrinkRate01=0, wIntroDrinkRate02=0, wRewardsCommRate01=0, wRewardsDrinkRate01=0
		Where wStatus='O'
	END

	------------------------------------------------------------------------------------------------------
	-- Level 0
	Insert into #sRateList ( wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate, wLevel )
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wCompCodeIn, isnull(wCompCommRate,0)/@sBase, isnull(wCompDrinkRate,0)/@sBase, 0
			From #sSettleItemSet Where wCompCodeIn != '' --And (wCompCommRate <> 0  or wCompDrinkRate <>0)
	-- Level 1
	Insert into #sRateList ( wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate, wLevel )
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn01, isnull(wCommRate01,0)/@sBase, isnull(wDrinkRate01,0)/@sBase, 1
			From #sSettleItemSet Where wAgentCodeIn01 != '' --And (wCommRate01 <> 0  or wDrinkRate01 <>0)
	-- Level 2
	Insert into #sRateList ( wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate, wLevel )
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn02, isnull(wCommRate02,0)/@sBase, isnull(wDrinkRate02,0)/@sBase, 2
			From #sSettleItemSet Where wAgentCodeIn02 != '' --And (wCommRate02 <> 0  or wDrinkRate02 <>0)
	-- Level 3
	Insert into #sRateList ( wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate, wLevel )
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn03, isnull(wCommRate03,0)/@sBase, isnull(wDrinkRate03,0)/@sBase, 3
			From #sSettleItemSet Where wAgentCodeIn03 != '' --And (wCommRate03 <> 0  or wDrinkRate03 <>0)
	-- Level 4
	Insert into #sRateList ( wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate, wLevel )
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn04, isnull(wCommRate04,0)/@sBase, isnull(wDrinkRate04,0)/@sBase, 4
			From #sSettleItemSet Where wAgentCodeIn04 != '' --And (wCommRate04 <> 0  or wDrinkRate04 <>0)
	-- Level 5
	Insert into #sRateList ( wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate, wLevel )
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn05, isnull(wCommRate05,0)/@sBase, isnull(wDrinkRate05,0)/@sBase, 5
			From #sSettleItemSet Where wAgentCodeIn05 != '' --And (wCommRate05 <> 0  or wDrinkRate05 <>0)
	-- Level 6
	Insert into #sRateList ( wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate, wLevel )
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn06, isnull(wCommRate06,0)/@sBase, isnull(wDrinkRate06,0)/@sBase, 6
			From #sSettleItemSet Where wAgentCodeIn06 != '' --And (wCommRate06 <> 0  or wDrinkRate06 <>0)
	-- Level 7
	Insert into #sRateList ( wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate, wLevel )
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn07, isnull(wCommRate07,0)/@sBase, isnull(wDrinkRate07,0)/@sBase, 7
			From #sSettleItemSet Where wAgentCodeIn07 != '' --And (wCommRate07 <> 0  or wDrinkRate07 <>0)
	-- Level 8
	Insert into #sRateList ( wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate, wLevel )
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn08, isnull(wCommRate08,0)/@sBase, isnull(wDrinkRate08,0)/@sBase, 8
			From #sSettleItemSet Where wAgentCodeIn08 != ''
	-- Level 9
	Insert into #sRateList ( wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate, wLevel )
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn09, isnull(wCommRate09,0)/@sBase, isnull(wDrinkRate09,0)/@sBase, 9
			From #sSettleItemSet Where wAgentCodeIn09 != ''
	-- Level 10
	Insert into #sRateList ( wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate, wLevel )
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn10, isnull(wCommRate10,0)/@sBase, isnull(wDrinkRate10,0)/@sBase, 10
			From #sSettleItemSet Where wAgentCodeIn10 != ''
	---- Introducer 01
	--Insert into #sRateList ( wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate, wLevel )
	--	select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wIntroducerCodeIn01, isnull(wIntroCommRate01,0)/@sBase, isnull(wIntroDrinkRate01,0)/@sBase, 98
	--		From #sSettleItemSet Where wIntroducerCodeIn01 != ''
	---- Introducer 02
	--Insert into #sRateList ( wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate, wLevel )
	--	select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wIntroducerCodeIn02, isnull(wIntroCommRate02,0)/@sBase, isnull(wIntroDrinkRate02,0)/@sBase, 99
	--		From #sSettleItemSet Where wIntroducerCodeIn02 != ''


	SELECT @sAgentLevel = srl.wLevel FROM #sRateList srl
	WHERE srl.wAgentCodeIn = srl.wLvlAgentCodeIn
	GROUP BY srl.wLevel

	SELECT @sAgentUpLvl = srl.wLevel FROM #sRateList srl
	WHERE srl.wLvlAgentCodeIn = @pLvlAgentCodeIn
	GROUP BY srl.wLevel


	SELECT 
		srl.wCompNo, 
		srl.wCageCodeIn, 		
		srl.wAgentCodeIn,
		srl.wLvlAgentCodeIn, 
		srl.wCommRate, 
		srl.wDrinkRate,
		srl.wLevel
	FROM #sRateList srl
	WHERE 
		srl.wLevel > ISNULL(@sAgentUpLvl, 1) 
		AND srl.wLevel < @sAgentLevel

	IF OBJECT_ID('tempdb..#sSettleitemset') IS NOT NULL
		DROP TABLE #sSettleitemset

	IF OBJECT_ID('tempdb..#sRateList') IS NOT NULL
		DROP TABLE #sRateList
END
GO
