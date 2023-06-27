SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[SetSettleItemSetGenerate]
	/*
		新sp for Generate 佣金設定
		Old: [spa].[SetManilaSettleItemSet], [spa].[SettleItemSetCreate]
		New Rule:
		當Agent做轉碼時, 會check佢有無佣金設定, 如果無先Gen 1 set當前轉碼的設定

		-- Gen Missing
		[util].[SetSettleItemSetGenerateMissing] @sAgentCodeIn, @sYearMth, @sShowType, @sIsUpdate

		EXEC test.SetSettleItemSetGenerate 
			@pCompNo = 55,
			@pCageCodeIn = '5500000001',
			@pAgentCodeIn = '55000000010281',
			@pYearMth = '202305',
			@pCurrCode = 'HKD',
			@pFxRate = 1,
			@pChipCode = 'HKD',
			@pPlayType = '',
			@pShowType = '',
			@pUpdBy	= 0,
			@pUpdDt = dbo.fnUTC8Now()
	*/

	@pCompNo			INT,
	@pCageCodeIn		VARCHAR(14),
	@pAgentCodeIn		varchar(14),
	@pYearMth			VARCHAR(6),
	@pCurrCode			VARCHAR(3),
	@pFxRate			NUMERIC(12,6),
	@pChipCode			VARCHAR(10),
	@pPlayType			VARCHAR(10),
	@pShowType			VARCHAR(5),
	@pUpdBy				BIGINT,
	@pUpdDt				DATETIME,
	--@pAppRID			BIGINT,
	@pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;

	CREATE TABLE #sCompList 
	(	
		wCompNo				INT,
		wCageCodeIn			VARCHAR(14),
		wLocationGrp		VARCHAR(15),
		wSortSeq			INT
	);
	
	CREATE TABLE #sCompRollTypeList 
    (
		RowID				INT,
    	wCompNo				INT,
		wCageCodeIn			VARCHAR(14),		
		wRollTypeCode		varchar(5),
		wPeriodCodeIn		NVARCHAR(20),
		wIsUseLocalCurr		CHAR(1),
		wGenStatus			CHAR(1)
    );

	DECLARE 
		@vAgentCodeIn01			VARCHAR(14), 
		@vAgentCodeIn02			VARCHAR(14), 
		@vAgentCodeIn03			VARCHAR(14), 
		@vAgentCodeIn04			VARCHAR(14), 
		@vAgentCodeIn05			VARCHAR(14), 
		@vAgentCodeIn06			VARCHAR(14), 
		@vAgentCodeIn07			VARCHAR(14),
		@vAgentCodeIn08			VARCHAR(14), 
		@vAgentCodeIn09			VARCHAR(14), 
		@vAgentCodeIn10			VARCHAR(14),
		@vAgentLevel01			INT,	
		@vAgentLevel02			INT, 
		@vAgentLevel03			INT, 
		@vAgentLevel04			INT,
		@vAgentLevel05			INT, 
		@vAgentLevel06			INT, 
		@vAgentLevel07			INT, 
		@vAgentLevel08			INT, 
		@vAgentLevel09			INT, 
		@vAgentLevel10			INT,
		@vIntroducerCodeIn01	VARCHAR(14),
		@vIntroducerCodeIn02	VARCHAR(14),

		-- For insert table
		@wAgentCodeIn01			VARCHAR(14), 
		@wAgentCodeIn02			VARCHAR(14), 
		@wAgentCodeIn03			VARCHAR(14), 
		@wAgentCodeIn04			VARCHAR(14), 
		@wAgentCodeIn05			VARCHAR(14), 
		@wAgentCodeIn06			VARCHAR(14), 
		@wAgentCodeIn07			VARCHAR(14),
		@wAgentCodeIn08			VARCHAR(14), 
		@wAgentCodeIn09			VARCHAR(14), 
		@wAgentCodeIn10			VARCHAR(14)
		
	DECLARE	
		@wCompCommRate		NUMERIC(18,4), 
		@wCommRate01		NUMERIC(18,4), 
		@wCommRate02		NUMERIC(18,4), 
		@wCommRate03		NUMERIC(18,4), 
		@wCommRate04		NUMERIC(18,4), 
		@wCommRate05		NUMERIC(18,4), 
		@wCommRate06		NUMERIC(18,4), 
		@wCommRate07		NUMERIC(18,4),
		@wCommRate08		NUMERIC(18,4), 
		@wCommRate09		NUMERIC(18,4), 
		@wCommRate10		NUMERIC(18,4),
		@wIntroCommRate01	NUMERIC(18,4),	
		@wIntroCommRate02	NUMERIC(18,4), 
		@wCompDrinkRate		NUMERIC(18,4),
		@wDrinkRate01		NUMERIC(18,4), 
		@wDrinkRate02		NUMERIC(18,4), 
		@wDrinkRate03		NUMERIC(18,4), 
		@wDrinkRate04		NUMERIC(18,4), 
		@wDrinkRate05		NUMERIC(18,4),
		@wDrinkRate06		NUMERIC(18,4), 
		@wDrinkRate07		NUMERIC(18,4), 
		@wDrinkRate08		NUMERIC(18,4), 
		@wDrinkRate09		NUMERIC(18,4), 
		@wDrinkRate10		NUMERIC(18,4),  
		@wIntroDrinkRate01	NUMERIC(18,4), 
		@wIntroDrinkRate02	NUMERIC(18,4),		
		@wSettleCurrCode	VARCHAR(3), 
		@wRollTypeCode		VARCHAR(5), 
		@wIsUseLocalCurr	CHAR(1),
		@wRecStatus			CHAR(1),
		@wCompNo			INT,
		@wCageCodeIn		VARCHAR(14),
		@wPeriodCodeIn		VARCHAR(14),
		@wRewardsCommRate01 NUMERIC(18,4),	
		@wRewardsDrinkRate01 NUMERIC(18,4)

	CREATE TABLE #AgentSettleItemList (
		RowID					BIGINT
		,wItemSetCodeIn			VARCHAR(14)
		,wCompNo				INT
		,wPeriodCodeIn			VARCHAR(14)
		,wChipCode				VARCHAR(10)
		,wSettleType			VARCHAR(10)
		,wType					VARCHAR(5)
		,wAgentCodeIn			VARCHAR(14)
		,wCompCodeIn			VARCHAR(10)
		,wAgentCodeIn01			VARCHAR(14)
		,wAgentCodeIn02			VARCHAR(14)
		,wAgentCodeIn03			VARCHAR(14)
		,wAgentCodeIn04			VARCHAR(14)
		,wAgentCodeIn05			VARCHAR(14)
		,wAgentCodeIn06			VARCHAR(14)
		,wAgentCodeIn07			VARCHAR(14)
		,wAgentCodeIn08			VARCHAR(14)
		,wAgentCodeIn09			VARCHAR(14)
		,wAgentCodeIn10			VARCHAR(14)
		,wIntroducerCodeIn01	VARCHAR(14)
		,wIntroducerCodeIn02	VARCHAR(14)
		,wRollTypeCode			VARCHAR(5)
		,wCompCommRate			NUMERIC(18, 4)
		,wCommRate01			NUMERIC(18, 4)
		,wCommRate02			NUMERIC(18, 4)
		,wCommRate03			NUMERIC(18, 4)
		,wCommRate04			NUMERIC(18, 4)
		,wCommRate05			NUMERIC(18, 4)
		,wCommRate06			NUMERIC(18, 4)
		,wCommRate07			NUMERIC(18, 4)
		,wCommRate08			NUMERIC(18, 4)
		,wCommRate09			NUMERIC(18, 4)
		,wCommRate10			NUMERIC(18, 4)
		,wIntroCommRate01		NUMERIC(18, 4)
		,wIntroCommRate02		NUMERIC(18, 4)
		,wCompDrinkRate			NUMERIC(18, 4)
		,wDrinkRate01			NUMERIC(18, 4)
		,wDrinkRate02			NUMERIC(18, 4)
		,wDrinkRate03			NUMERIC(18, 4)
		,wDrinkRate04			NUMERIC(18, 4)
		,wDrinkRate05			NUMERIC(18, 4)
		,wDrinkRate06			NUMERIC(18, 4)
		,wDrinkRate07			NUMERIC(18, 4)
		,wDrinkRate08			NUMERIC(18, 4)
		,wDrinkRate09			NUMERIC(18, 4)
		,wDrinkRate10			NUMERIC(18, 4)
		,wIntroDrinkRate01		NUMERIC(18, 4)
		,wIntroDrinkRate02		NUMERIC(18, 4)
		,wStatus				CHAR(1)
		,wUpdBy					BIGINT
		,wUpdDt					DATETIME
		,wDrinkToCashRate		NUMERIC(18, 4)
		,wDrinkPeriod			INT
		,wDrinkStatus			CHAR(1)
		,wUpdBy_Drink			BIGINT
		,wUpdDt_Drink			DATETIME
		,wEffectYearMth			VARCHAR(6)
		,wExpireYearMth			VARCHAR(6)
		,wDrinkToCashRate_Share NUMERIC(18, 4)
		,wLineGrp				NVARCHAR(10)
		,wAgentLevel01			INT
		,wAgentLevel02			INT
		,wAgentLevel03			INT
		,wAgentLevel04			INT
		,wAgentLevel05			INT
		,wAgentLevel06			INT
		,wAgentLevel07			INT
		,wAgentLevel08			INT
		,wAgentLevel09			INT
		,wAgentLevel10			INT
		,wCurrCode				VARCHAR(3)
		,wFxRate				NUMERIC(12,6)
		,wSettleCurrCode		VARCHAR(3)
		,wRemark				NVARCHAR(100)
		,wPlayType				VARCHAR(10)
		,wCageCodeIn			VARCHAR(14)
		,wRewardsCodeIn01		VARCHAR(14)
		,wRewardsCommRate01		NUMERIC(18,4)
		,wRewardsDrinkRate01	NUMERIC(18,4)
	);

	CREATE TABLE #SetSettleItemList (
		SettleItemSetRID	    BIGINT,
		RowID					BIGINT
		,wItemSetCodeIn			VARCHAR(14)
		,wCompNo				INT
		,wPeriodCodeIn			VARCHAR(14)
		,wChipCode				VARCHAR(10)
		,wSettleType			VARCHAR(10)
		,wType					VARCHAR(5)
		,wAgentCodeIn			VARCHAR(14)
		,wCompCodeIn			VARCHAR(10)
		,wAgentCodeIn01			VARCHAR(14)
		,wAgentCodeIn02			VARCHAR(14)
		,wAgentCodeIn03			VARCHAR(14)
		,wAgentCodeIn04			VARCHAR(14)
		,wAgentCodeIn05			VARCHAR(14)
		,wAgentCodeIn06			VARCHAR(14)
		,wAgentCodeIn07			VARCHAR(14)
		,wAgentCodeIn08			VARCHAR(14)
		,wAgentCodeIn09			VARCHAR(14)
		,wAgentCodeIn10			VARCHAR(14)
		,wIntroducerCodeIn01	VARCHAR(14)
		,wIntroducerCodeIn02	VARCHAR(14)
		,wRollTypeCode			VARCHAR(5)
		,wCompCommRate			NUMERIC(18, 4)
		,wCommRate01			NUMERIC(18, 4)
		,wCommRate02			NUMERIC(18, 4)
		,wCommRate03			NUMERIC(18, 4)
		,wCommRate04			NUMERIC(18, 4)
		,wCommRate05			NUMERIC(18, 4)
		,wCommRate06			NUMERIC(18, 4)
		,wCommRate07			NUMERIC(18, 4)
		,wCommRate08			NUMERIC(18, 4)
		,wCommRate09			NUMERIC(18, 4)
		,wCommRate10			NUMERIC(18, 4)
		,wIntroCommRate01		NUMERIC(18, 4)
		,wIntroCommRate02		NUMERIC(18, 4)
		,wCompDrinkRate			NUMERIC(18, 4)
		,wDrinkRate01			NUMERIC(18, 4)
		,wDrinkRate02			NUMERIC(18, 4)
		,wDrinkRate03			NUMERIC(18, 4)
		,wDrinkRate04			NUMERIC(18, 4)
		,wDrinkRate05			NUMERIC(18, 4)
		,wDrinkRate06			NUMERIC(18, 4)
		,wDrinkRate07			NUMERIC(18, 4)
		,wDrinkRate08			NUMERIC(18, 4)
		,wDrinkRate09			NUMERIC(18, 4)
		,wDrinkRate10			NUMERIC(18, 4)
		,wIntroDrinkRate01		NUMERIC(18, 4)
		,wIntroDrinkRate02		NUMERIC(18, 4)
		,wStatus				CHAR(1)
		,wUpdBy					BIGINT
		,wUpdDt					DATETIME
		,wDrinkToCashRate		NUMERIC(18, 4)
		,wDrinkPeriod			INT
		,wDrinkStatus			CHAR(1)
		,wUpdBy_Drink			BIGINT
		,wUpdDt_Drink			DATETIME
		,wEffectYearMth			VARCHAR(6)
		,wExpireYearMth			VARCHAR(6)
		,wDrinkToCashRate_Share NUMERIC(18, 4)
		,wLineGrp				NVARCHAR(10)
		,wAgentLevel01			INT
		,wAgentLevel02			INT
		,wAgentLevel03			INT
		,wAgentLevel04			INT
		,wAgentLevel05			INT
		,wAgentLevel06			INT
		,wAgentLevel07			INT
		,wAgentLevel08			INT
		,wAgentLevel09			INT
		,wAgentLevel10			INT
		,wCurrCode				VARCHAR(3)
		,wFxRate				NUMERIC(12,6)
		,wSettleCurrCode		VARCHAR(3)
		,wRemark				NVARCHAR(100)
		,wPlayType				VARCHAR(10)
		,wCageCodeIn			VARCHAR(14)
		,wRewardsCodeIn01		VARCHAR(14)
		,wRewardsCommRate01		NUMERIC(18,4)
		,wRewardsDrinkRate01	NUMERIC(18,4)
	);

	DECLARE 
		@sLocationGrp			VARCHAR(15), 
		@sStatus				CHAR(1), 
		@sIsExternalLineGrp		CHAR(1), 
		@sIsExternalShareGrp	CHAR(1), 
		@sLineGrp				NVARCHAR(20), 
		@sShareGrp				NVARCHAR(20),
		@sIsGenBXSetting		CHAR(1) = 'N',
		@sBXChipCode			VARCHAR(10),
		@sIsDefaultStatus		CHAR(1) = 'Y',
		@sCompLineAgentCount	INT = 0,
		@sBeginTranCount	INT = 0


	SELECT @sLocationGrp = mc.wLocationGrp FROM dbo.mCompany mc WHERE mc.wCompNo = @pCompNo
	SELECT @sLineGrp = ma.wLineGrp, @sShareGrp = ma.wShareGrp FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	SET @sIsExternalLineGrp = CASE WHEN EXISTS(SELECT 1
                                    FROM  dbo.mCompanyLineGrp mclg
                                    WHERE mclg.wLineGrp = @sLineGrp
									AND mclg.wEffectYearMth <= @pYearMth 
									AND (wExpireYearMth='' or wExpireYearMth>= @pYearMth) 
									AND mclg.wIsExternalLineGrp = 'Y')
								THEN 'Y' ELSE 'N'
							   END
	SELECT @sIsExternalShareGrp = CASE WHEN EXISTS(SELECT 1
                                    FROM  dbo.mCompanyLineGrp mclg
                                    WHERE mclg.wLineGrp = @sShareGrp
									AND mclg.wEffectYearMth <= @pYearMth 
									AND (wExpireYearMth='' or wExpireYearMth>= @pYearMth) 
									AND mclg.wIsExternalLineGrp = 'Y')
								THEN 'Y' ELSE 'N'
							   END
	set @sStatus = 'O';
	SET @pPlayType = ISNULL(@pPlayType,'')

	
	;WITH cteCompLine AS (
		SELECT ma.wAgentCodeIn FROM dbo.mAgent ma
		WHERE ma.wAgentCode_Old IN ('AA', 'EE', 'EO', 'EEO', 'JJ', 'XX', 'ZZ', 'ZZS')
	)
	SELECT @sCompLineAgentCount = COUNT(ma.wAgentCodeIn) FROM dbo.mAgent ma
	INNER JOIN dbo.mAgentExt mae
		ON mae.wAgentCodeIn = ma.wAgentCodeIn
	INNER JOIN cteCompLine cl
		ON cl.wAgentCodeIn = ma.wUpLvlAgentCodeIn
	WHERE 
		ma.wAgentCodeIn = @pAgentCodeIn
		AND ma.wAgentLevel = 3
		AND mae.wIsCompRelate = 'Y'
		AND mae.wAgentCodeIn_CompRelate <> ''

	IF (@sCompLineAgentCount > 0) BEGIN
		SET @sIsDefaultStatus = 'N'
	END

	-- 如果係BX的話, 睇下ChipCode有無唔同, 如果唔同就拎返A數ChipCode出黎, Gen多1 Set A數Setting
	IF (@pShowType = 'BX') BEGIN
		-- 因為宜家同CurrCode會有多過1條, 所以要轉方法
		--SELECT @sBXChipCode = wChipCode FROM dbo.mRollCombo mrc WHERE mrc.wLocationGrp = @sLocationGrp AND mrc.wPlayType = @pPlayType AND mrc.wCurrCode = @pCurrCode AND mrc.wShowType = ''
		SELECT @sBXChipCode = mc.wSecretPlayGrpChip FROM dbo.mChip mc WHERE mc.wCompNo = @pCompNo AND mc.wCageCodeIn = @pCageCodeIn AND mc.wChipCode = @pChipCode AND mc.wStatus = 'A'
		SET @sIsGenBXSetting = CASE WHEN @sBXChipCode = @pChipCode THEN 'N' ELSE 'Y' END;
		SET @sIsDefaultStatus = 'Y'
	END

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

		-- philip02
		跟RollCombo
	*/

	SET @pChipCode = CASE WHEN @sLocationGrp IN ('mac01', 'kor01', 'aust01') THEN 'HKD' ELSE @pChipCode END;
	SET @pCurrCode = CASE WHEN @sLocationGrp IN ('kor01', 'aust01') THEN 'HKD' ELSE @pCurrCode END;
	SELECT @sLocationGrp = CASE WHEN wLocationGrp = 'philip01' THEN 'philip02' ELSE mc.wLocationGrp END FROM dbo.mCompany mc WHERE mc.wCompNo = @pCompNo

	IF @sIsGenBXSetting = 'Y' BEGIN
		DECLARE @vXML XML;
		SELECT @vXML=
			(SELECT 
					@pCompNo as pCompNo,
					@pCageCodeIn AS pCageCodeIn,
					@pAgentCodeIn AS pAgentCodeIn,
					@pYearMth AS pYearMth,
					@pCurrCode AS pCurrCode,
					@pFxRate AS pFxRate,
					@sBXChipCode AS pChipCode,
					@pPlayType AS pPlayType,
					'' AS pShowType,
					@pUpdBy AS pUpdBy,
					@pUpdDt AS pUpdDt
			FOR XML RAW('Record'), ROOT('DataSet'))

		EXEC [spa].[SetQueProcs] 'SETSETTLEITEMSET', @vXML, 0, ''
	END

	INSERT INTO #sCompList ( wCompNo, wCageCodeIn, wLocationGrp, wSortSeq )
	SELECT m.wCompNo, mc.wCageCodeIn, m.wLocationGrp, m.wSortSeq FROM dbo.mCompany m
	INNER JOIN dbo.mCage mc
		ON mc.wCompNo = m.wCompNo
	WHERE 
		m.wLocationGrp = @sLocationGrp
		OR @sLocationGrp = 'philip02' AND m.wLocationGrp IN ('philip01', 'philip02')
		

	IF NOT EXISTS (SELECT esis.RowID FROM dbo.eSettleItemSet esis WHERE 
					esis.wAgentCodeIn = @pAgentCodeIn 
					AND ISNULL(esis.wPlayType,'') = @pPlayType 
					AND esis.wChipCode = @pChipCode
					AND esis.wCurrCode = @pCurrCode
					AND esis.wCompNo = @pCompNo
					AND esis.wCageCodeIn = @pCageCodeIn
					AND esis.wType = 'I' 
					AND esis.wEffectYearMth <= @pYearMth 
					AND (wExpireYearMth='' or wExpireYearMth>= @pYearMth)) AND ISNULL(@sIsExternalLineGrp,'N') = 'N' AND ISNULL(@sIsExternalShareGrp,'N') = 'N'
	BEGIN
		if @pShowType in ('B', 'BX', 'BG') AND @sLocationGrp IN ('philip01', 'philip02', 'viet01', 'camb01')
		begin
			set @sStatus = 'C';
		END
		
		DECLARE @vRowID bigint
		declare @vCompCodeIn nvarchar(10) = '';

		--SET @pPeriodCodeIn = CAST(@pCompNo AS VARCHAR) + RIGHT(@pPeriodCodeIn,10)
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
		select @vAgentCodeIn01 = isnull([1],''), @vAgentCodeIn02 = isnull([2],''), @vAgentCodeIn03 = isnull([3],''), @vAgentCodeIn04 = isnull([4],''), 
				@vAgentCodeIn05 = isnull([5],''), @vAgentCodeIn06 = isnull([6],''), @vAgentCodeIn07 = isnull([7],''), @vAgentCodeIn08 = isnull([8],''),
				@vAgentCodeIn09 = isnull([9],''),@vAgentCodeIn10 = isnull([10],''),
				@vAgentLevel01 = [101], @vAgentLevel02 = [102], @vAgentLevel03 = [103], @vAgentLevel04 = [104], @vAgentLevel05 = [105],
				@vAgentLevel06 = [106], @vAgentLevel07 = [107], @vAgentLevel08 = [108], @vAgentLevel09 = [109], @vAgentLevel10 = [110]
			From Agentlevel a Left Join AgentLevel01 b on a.wAgentCodeIn=b.wAgentCodeIn

		-- Get IntroducerCodeIn
		SELECT @vIntroducerCodeIn01 = esisl.wLvlAgentCodeIn FROM dbo.eSettleItemSetLevel esisl
		WHERE 
			esisl.wAgentCodeIn = @pAgentCodeIn
			AND esisl.wType = 'INTRO1'
			AND (esisl.wEffectYearMth <= @pYearMth And (esisl.wExpireYearMth = '' Or esisl.wExpireYearMth >= @pYearMth))

		-- Set wAgentCodeIn_CompRelate 落去 IntroducerCodeIn02
		SELECT @vIntroducerCodeIn02 = esisl.wLvlAgentCodeIn FROM dbo.eSettleItemSetLevel esisl
		WHERE 
			esisl.wAgentCodeIn = @pAgentCodeIn
			AND esisl.wType = 'INTRO2'
			AND (esisl.wEffectYearMth <= @pYearMth And (esisl.wExpireYearMth = '' Or esisl.wExpireYearMth >= @pYearMth))
		
		if @vAgentCodeIn10 = '' begin	
			if @vAgentCodeIn03 = @pAgentCodeIn And (@vAgentLevel03 - @vAgentLevel02)=1 begin			
				-- if same sharelevel
				set @vAgentCodeIn10 = @vAgentCodeIn03
				set @vAgentLevel10 = @vAgentLevel03
				set @vAgentCodeIn03 = ''
				set @vAgentLevel03 = null;
			end		
			if @vAgentCodeIn04 = @pAgentCodeIn begin
				set @vAgentCodeIn10 = @vAgentCodeIn04
				set @vAgentLevel10 = @vAgentLevel04
				set @vAgentCodeIn04 = ''
				set @vAgentLevel04 = null;
			end
			if @vAgentCodeIn05 = @pAgentCodeIn begin
				set @vAgentCodeIn10 = @vAgentCodeIn05
				set @vAgentLevel10 = @vAgentLevel05
				set @vAgentCodeIn05 = ''; 
				set @vAgentLevel05 = null;                   
			end
			if @vAgentCodeIn06 = @pAgentCodeIn begin
				set @vAgentCodeIn10 = @vAgentCodeIn06 
				set @vAgentLevel10 = @vAgentLevel06
				set @vAgentCodeIn06 = '';
				set @vAgentLevel06 = null;
			end
			if @vAgentCodeIn07 = @pAgentCodeIn begin
				set @vAgentCodeIn10 = @vAgentCodeIn07
				set @vAgentLevel10 = @vAgentLevel07
				set @vAgentCodeIn07 = ''
				set @vAgentLevel07 = null;
			end
			if @vAgentCodeIn08 = @pAgentCodeIn begin
				set @vAgentCodeIn10 = @vAgentCodeIn08
				set @vAgentLevel10 = @vAgentLevel08
				set @vAgentCodeIn08 = ''; 
				set @vAgentLevel08 = null;                   
			end
			if @vAgentCodeIn09 = @pAgentCodeIn begin
				set @vAgentCodeIn10 = @vAgentCodeIn09 
				set @vAgentLevel10 = @vAgentLevel09
				set @vAgentCodeIn09 = '';
				set @vAgentLevel09 = null;
			end
		END

		SELECT @vAgentCodeIn10;

		SET @vIntroducerCodeIn01 = ISNULL(@vIntroducerCodeIn01, '')
		SET @vIntroducerCodeIn02 = ISNULL(@vIntroducerCodeIn02, '')
				
		if exists(select RowID from mAgent where wAgentCodeIn='1000000000') begin
			set @vCompCodeIn='1000000000';
		END

		INSERT INTO #sCompRollTypeList ( RowID, wCompNo, wCageCodeIn, wRollTypeCode, wPeriodCodeIn, wIsUseLocalCurr, wGenStatus )
		SELECT 
			ROW_NUMBER() OVER (order by wSortSeq),
			mc.wCompNo, 
			mc.wCageCodeIn,
			mr.wRollTypeCode,
			msp.wPeriodCodeIn,
			(CASE WHEN 
				(isnull(ms.wValue, '') != '' And
				(Select count(*) from mAgentLevel Where wAgentCodeIn = @pAgentCodeIn And wLvlAgentCodeIn In 
				(SELECT item as wUpperAgentCodeIn FROM dbo.fnSplit(ms.wValue,',') Where item!='')) > 0) 
			THEN 'Y' else 'N' END) as wIsUseLocalCurr,
			CASE WHEN @sIsDefaultStatus = 'Y' OR (@sIsDefaultStatus <> 'Y' AND mr.wRollTypeCode NOT IN ('C', 'CI')) THEN @sStatus ELSE 'C' END
		FROM dbo.mRollType mr
		INNER JOIN #sCompList mc 
			ON mc.wCompNo = mr.wCompNo
		INNER JOIN dbo.mSettlePeriod msp
			ON msp.wCompNo = mc.wCompNo
			AND msp.wCageCodeIn = mc.wCageCodeIn
		LEFT JOIN mSysTable ms
			on ms.wLocationGrp = mc.wLocationGrp
			and ms.wItemCode = 'LINE_SETTLE_USE_LOCALCURR'
		where 
			mr.wStatus = 'A'
			AND msp.wYear + msp.wMonth = @pYearMth
		order by 
			mc.wSortSeq

		/*
			insert table into temp table to speed up
		*/
		INSERT INTO #AgentSettleItemList
				( RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn,
					wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06,
					wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02,
					wRollTypeCode, wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06,
					wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02, wCompDrinkRate,
					wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07,
					wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt,
					wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth,
					wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05,
					wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, wCurrCode, wFxRate,
					wSettleCurrCode, wRemark, wPlayType, wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01 )
		Select RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn,
				wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07,
				wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode,
				wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07,
				wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, wDrinkRate01,
				wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09,
				wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod,
				wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp,
				wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07,
				wAgentLevel08, wAgentLevel09, wAgentLevel10, wCurrCode, wFxRate, wSettleCurrCode, wRemark, wPlayType,
				wCageCodeIn , wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01
		FROM eSettleItemSet 
		Where 
			wType='I' 
			AND (wEffectYearMth <= @pYearMth And (wExpireYearMth = '' Or wExpireYearMth >= @pYearMth)) 
			AND wAgentCodeIn = @pAgentCodeIn 
			AND wCurrCode = @pCurrCode 
			AND wChipCode = @pChipCode 
			AND ISNULL(wPlayType, '') = @pPlayType

		INSERT INTO #AgentSettleItemList
				( RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn,
					wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06,
					wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02,
					wRollTypeCode, wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06,
					wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02, wCompDrinkRate,
					wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07,
					wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt,
					wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth,
					wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05,
					wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, wCurrCode, wFxRate,
					wSettleCurrCode, wRemark, wPlayType, wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01 )
		SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn,
				wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07,
				wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode,
				wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07,
				wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, wDrinkRate01,
				wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09,
				wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod,
				wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp,
				wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07,
				wAgentLevel08, wAgentLevel09, wAgentLevel10, wCurrCode, wFxRate, wSettleCurrCode, wRemark, wPlayType,
				wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01
		from eSettleItemSet WITH (NOLOCK)
		where 
			wType= 'D' 
			AND wLineGrp = ''						
			AND (wEffectYearMth <= @pYearMth And (wExpireYearMth = '' Or wExpireYearMth >= @pYearMth))
			AND wChipCode = @pChipCode 
			AND wCurrCode = @pCurrCode 
			AND ISNULL(wPlayType, '') = @pPlayType


		-- Start to get Setting
		declare @sLoopStart int = 0,
				@sLoopCount INT = (SELECT COUNT(*)	FROM #sCompRollTypeList)
		WHILE (@sLoopStart < @sLoopCount)
		BEGIN
			SELECT 
				@wCompNo = wCompNo, 
				@wCageCodeIn = wCageCodeIn,
				@wRollTypeCode = wRollTypeCode, 
				@wPeriodCodeIn = wPeriodCodeIn, 
				@wIsUseLocalCurr = wIsUseLocalCurr,
				@wRecStatus = wGenStatus
			FROM #sCompRollTypeList
			where RowID = @sLoopStart+1;

			IF (Select count(RowID) from #AgentSettleItemList WITH (NOLOCK)
					Where wExpireYearMth='' And wType='I' And wCompNo = @wCompNo AND wCageCodeIn = @wCageCodeIn And wAgentCodeIn = @pAgentCodeIn And 
						wCurrCode = @pCurrCode And wChipCode = @pChipCode And ISNULL(wPlayType, '') = @pPlayType And wRollTypeCode = @wRollTypeCode)=0 
			BEGIN

				--FIND Def CommRate
				select top 1 @vRowID = RowID, @wCompCommRate = wCompCommRate, @wCommRate01 = wCommRate01, 
					@wCommRate02 = (CASE WHEN @vAgentCodeIn02 != ''
									THEN (CASE WHEN @vIntroducerCodeIn02 = '' THEN wCommRate02 ELSE 0 END)
											+ (CASE WHEN @vAgentCodeIn10 = '' THEN wCommRate03+ 
											wCommRate04+ wCommRate05+ wCommRate06+ wCommRate07+ 
											isnull(wCommRate08, 0)+ isnull(wCommRate09, 0)+ isnull(wCommRate10, 0) ELSE 0 END)
									ELSE 0 END),
					@wCommRate03 = (CASE WHEN @vAgentCodeIn03 != '' THEN wCommRate03 ELSE 0 END),
					@wCommRate04 = (CASE WHEN @vAgentCodeIn04 != '' THEN wCommRate04 ELSE 0 END), 
					@wCommRate05 = (CASE WHEN @vAgentCodeIn05 != '' THEN wCommRate05 ELSE 0 END), 
					@wCommRate06 = (CASE WHEN @vAgentCodeIn06 != '' THEN wCommRate06 ELSE 0 END), 
					@wCommRate07 = (CASE WHEN @vAgentCodeIn07 != '' THEN isnull(wCommRate07, 0) ELSE 0 END), 
					@wCommRate08 = (CASE WHEN @vAgentCodeIn08 != '' THEN isnull(wCommRate08, 0)ELSE 0 END), 
					@wCommRate09 = (CASE WHEN @vAgentCodeIn09 != '' THEN isnull(wCommRate09, 0) ELSE 0 END), 
					@wCommRate10 = (CASE WHEN @vAgentCodeIn10 != '' THEN 
										(CASE WHEN @vAgentCodeIn02 = '' THEN wCommRate02 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn03 = '' THEN wCommRate03 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn04 = '' THEN wCommRate04 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn05 = '' THEN wCommRate05 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn06 = '' THEN wCommRate06 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn07 = '' THEN isnull(wCommRate07, 0) ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn08 = '' THEN isnull(wCommRate08, 0) ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn09 = '' THEN isnull(wCommRate09, 0) ELSE 0 END) +
										wCommRate10
									ELSE 0 END),
					@wIntroCommRate01 = wIntroCommRate01, 
					@wIntroCommRate02 = CASE WHEN @vIntroducerCodeIn02 != '' THEN wCommRate02 ELSE wIntroCommRate02 END,
					@wCompDrinkRate = wCompDrinkRate, @wDrinkRate01 = wDrinkRate01, 
					@wDrinkRate02 = (CASE WHEN @vAgentCodeIn02 != ''
									THEN (CASE WHEN @vIntroducerCodeIn02 = '' THEN wDrinkRate02 ELSE wIntroDrinkRate02 END)
											+ (CASE WHEN @vAgentCodeIn10 = '' THEN wDrinkRate03+ 
											wDrinkRate04+ wDrinkRate05+ wDrinkRate06+ wDrinkRate07 
											+ wDrinkRate08+ wDrinkRate09+ wDrinkRate10 ELSE 0 END)
									ELSE 0 END),	
					@wDrinkRate03 = (CASE WHEN @vAgentCodeIn03 != '' THEN wDrinkRate03 ELSE 0 END),
					@wDrinkRate04 = (CASE WHEN @vAgentCodeIn04 != '' THEN wDrinkRate04 ELSE 0 END),
					@wDrinkRate05 = (CASE WHEN @vAgentCodeIn05 != '' THEN wDrinkRate05 ELSE 0 END),
					@wDrinkRate06 = (CASE WHEN @vAgentCodeIn06 != '' THEN wDrinkRate06 ELSE 0 END),
					@wDrinkRate07 = (CASE WHEN @vAgentCodeIn07 != '' THEN isnull(wDrinkRate07, 0) ELSE 0 END),
					@wDrinkRate08 = (CASE WHEN @vAgentCodeIn08 != '' THEN isnull(wDrinkRate08, 0) ELSE 0 END),
					@wDrinkRate09 = (CASE WHEN @vAgentCodeIn09 != '' THEN isnull(wDrinkRate09, 0) ELSE 0 END),
					@wDrinkRate10 = (CASE WHEN @vAgentCodeIn10 != '' THEN 		  
										(CASE WHEN @vAgentCodeIn02 = '' THEN wDrinkRate02 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn03 = '' THEN wDrinkRate03 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn04 = '' THEN wDrinkRate04 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn05 = '' THEN wDrinkRate05 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn06 = '' THEN wDrinkRate06 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn07 = '' THEN isnull(wDrinkRate07, 0) ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn08 = '' THEN isnull(wDrinkRate08, 0) ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn09 = '' THEN isnull(wDrinkRate09, 0) ELSE 0 END) +
										wDrinkRate10 
									ELSE 0 END),
					@wIntroDrinkRate01 = wIntroDrinkRate01, 
					@wIntroDrinkRate02 = CASE WHEN @vIntroducerCodeIn02 != '' THEN wDrinkRate02 ELSE wIntroDrinkRate02 END,
					@wRewardsCommRate01 = wRewardsCommRate01,
					@wRewardsDrinkRate01 = wRewardsDrinkRate01
				from #AgentSettleItemList WITH (NOLOCK)
				where wCompNo = @wCompNo AND wCageCodeIn = @wCageCodeIn and wSettleType = 'M' and wType= 'D' 
					and wRollTypeCode = @wRollTypeCode and wLineGrp = ''						
					and (wEffectYearMth <= @pYearMth And (wExpireYearMth = '' Or wExpireYearMth >= @pYearMth))
					AND wChipCode = @pChipCode AND wCurrCode = @pCurrCode AND ISNULL(wPlayType, '') = @pPlayType
				order by wPeriodCodeIn DESC

				SET @wCompCommRate = ISNULL(@wCompCommRate,0)
				SET @wAgentCodeIn01 = ISNULL(@vAgentCodeIn01, '')
				SET @wAgentCodeIn02 = ISNULL(@vAgentCodeIn02, '')
				SET @wAgentCodeIn03 = ISNULL(@vAgentCodeIn03, '')
				SET @wAgentCodeIn04 = ISNULL(@vAgentCodeIn04, '')
				SET @wAgentCodeIn05 = ISNULL(@vAgentCodeIn05, '')
				SET @wAgentCodeIn06 = ISNULL(@vAgentCodeIn06, '')
				SET @wAgentCodeIn07 = ISNULL(@vAgentCodeIn07, '')
				SET @wAgentCodeIn08 = ISNULL(@vAgentCodeIn08, '')
				SET @wAgentCodeIn09 = ISNULL(@vAgentCodeIn09, '')
				SET @wAgentCodeIn10 = ISNULL(@vAgentCodeIn10, '')
				SET @wCommRate01 = ISNULL(@wCommRate01,0)
				SET @wCommRate02 = ISNULL(@wCommRate02,0)
				SET @wCommRate03 = ISNULL(@wCommRate03,0)
				SET @wCommRate04 = ISNULL(@wCommRate04,0)
				SET @wCommRate05 = ISNULL(@wCommRate05,0)
				SET @wCommRate06 = ISNULL(@wCommRate06,0)
				SET @wCommRate07 = ISNULL(@wCommRate07,0)
				SET @wCommRate08 = ISNULL(@wCommRate08,0) 
				SET @wCommRate09 = ISNULL(@wCommRate09,0) 
				SET @wCommRate10 = ISNULL(@wCommRate10,0)
				SET @wIntroCommRate01 = ISNULL(@wIntroCommRate01,0)
				SET @wIntroCommRate02 = ISNULL(@wIntroCommRate02,0) 
				SET @wCompDrinkRate = ISNULL(@wCompDrinkRate,0)
				SET @wDrinkRate01 = ISNULL(@wDrinkRate01,0)
				SET @wDrinkRate02 = ISNULL(@wDrinkRate02,0)
				SET @wDrinkRate03 = ISNULL(@wDrinkRate03,0)
				SET @wDrinkRate04 = ISNULL(@wDrinkRate04,0)
				SET @wDrinkRate05 = ISNULL(@wDrinkRate05,0)
				SET @wDrinkRate06 = ISNULL(@wDrinkRate06,0)
				SET @wDrinkRate07 = ISNULL(@wDrinkRate07,0) 
				SET @wDrinkRate08 = ISNULL(@wDrinkRate08,0)
				SET @wDrinkRate09 = ISNULL(@wDrinkRate09,0)
				SET @wDrinkRate10 = ISNULL(@wDrinkRate10,0)
				SET @wIntroDrinkRate01 = ISNULL(@wIntroDrinkRate01,0)
				SET @wIntroDrinkRate02 = ISNULL(@wIntroDrinkRate02,0)
				SET @wSettleCurrCode = ISNULL(@wSettleCurrCode,0)
				SET @wRewardsCommRate01 = ISNULL(@wRewardsCommRate01,0)
				SET @wRewardsDrinkRate01 = ISNULL(@wRewardsDrinkRate01,0)

				exec spa.GetRowID @pCompNo, 'eSettleItemSet', @vRowID output

				INSERT INTO #SetSettleItemList
					([RowID],[wItemSetCodeIn],[wCompNo],[wPeriodCodeIn],[wCurrCode],[wFxRate],[wChipCode],[wSettleType],[wType],[wAgentCodeIn],[wCompCodeIn]
					,[wAgentCodeIn01],[wAgentCodeIn02],[wAgentCodeIn03],[wAgentCodeIn04],[wAgentCodeIn05],[wAgentCodeIn06],[wAgentCodeIn07]
					,[wAgentCodeIn08],[wAgentCodeIn09],[wAgentCodeIn10]
					,[wIntroducerCodeIn01],[wIntroducerCodeIn02],[wRollTypeCode],[wCompCommRate]
					,[wCommRate01],[wCommRate02],[wCommRate03],[wCommRate04],[wCommRate05],[wCommRate06],[wCommRate07],[wCommRate08],[wCommRate09],[wCommRate10]
					,[wIntroCommRate01],[wIntroCommRate02],[wCompDrinkRate]
					,[wDrinkRate01],[wDrinkRate02],[wDrinkRate03],[wDrinkRate04],[wDrinkRate05],[wDrinkRate06],[wDrinkRate07],[wDrinkRate08],[wDrinkRate09],[wDrinkRate10]
					,[wIntroDrinkRate01],[wIntroDrinkRate02],[wStatus],[wUpdBy],[wUpdDt]
					,[wDrinkToCashRate],[wDrinkPeriod],[wDrinkStatus],[wUpdBy_Drink],[wUpdDt_Drink]
					,[wEffectYearMth],[wExpireYearMth],[wDrinkToCashRate_Share],[wLineGrp], [wAgentLevel01], [wAgentLevel02]
					,[wAgentLevel03],[wAgentLevel04],[wAgentLevel05],[wAgentLevel06],[wAgentLevel07],[wAgentLevel08],[wAgentLevel09],[wAgentLevel10]
					,[wSettleCurrCode],[wPlayType], [wCageCodeIn], [wRewardsCodeIn01],[wRewardsCommRate01],[wRewardsDrinkRate01])
				Select 
					@vRowID,'' ,@wCompNo, @wPeriodCodeIn, @pCurrCode, @pFxRate,  @pChipCode, 'M', 'I', @pAgentCodeIn, @vCompCodeIn 
					,@wAgentCodeIn01, @wAgentCodeIn02, @wAgentCodeIn03, @wAgentCodeIn04, @wAgentCodeIn05, @wAgentCodeIn06, @wAgentCodeIn07 
					,@wAgentCodeIn08, @wAgentCodeIn09, @wAgentCodeIn10 
					,@vIntroducerCodeIn01, @vIntroducerCodeIn02, @wRollTypeCode, @wCompCommRate 
					,@wCommRate01, @wCommRate02, @wCommRate03, @wCommRate04, @wCommRate05, @wCommRate06, @wCommRate07, @wCommRate08, @wCommRate09, @wCommRate10  
					,@wIntroCommRate01, @wIntroCommRate02, @wCompDrinkRate 
					,@wDrinkRate01, @wDrinkRate02, @wDrinkRate03, @wDrinkRate04, @wDrinkRate05, @wDrinkRate06, @wDrinkRate07, @wDrinkRate08, @wDrinkRate09, @wDrinkRate10 
					,@wIntroDrinkRate01, @wIntroDrinkRate02, @wRecStatus, 1000000000, @pUpdDt 
					,0, 0, 'O', 1000000000, @pUpdDt 
					,@pYearMth, '', 0, '', @vAgentLevel01, @vAgentLevel02, @vAgentLevel03, @vAgentLevel04
					,@vAgentLevel05, @vAgentLevel06, @vAgentLevel07,@vAgentLevel08, @vAgentLevel09, @vAgentLevel10, null,@pPlayType, @wCageCodeIn
					,@pAgentCodeIn, @wRewardsCommRate01, @wRewardsDrinkRate01
			END

			SET @sLoopStart = @sLoopStart + 1
		END	
	END

	IF NOT EXISTS (SELECT esis.RowID FROM dbo.eSettleItemSet esis WHERE 
					ISNULL(esis.wPlayType,'') = @pPlayType 
					AND esis.wChipCode = @pChipCode
					AND esis.wCurrCode = @pCurrCode
					AND esis.wCompNo = @pCompNo
					AND esis.wCageCodeIn = @pCageCodeIn
					AND esis.wType = 'OD' 
					AND esis.wEffectYearMth <= @pYearMth 
					AND esis.wLineGrp = @sLineGrp
					AND (wExpireYearMth='' or wExpireYearMth>= @pYearMth)) AND ISNULL(@sIsExternalLineGrp,'N') = 'Y' 
	BEGIN
		IF ((SELECT COUNT(1) FROM #sCompRollTypeList scrtl) = 0)
		BEGIN
			INSERT INTO #sCompRollTypeList ( RowID, wCompNo, wCageCodeIn, wRollTypeCode, wPeriodCodeIn, wIsUseLocalCurr, wGenStatus )
			SELECT 
				ROW_NUMBER() OVER (order by wSortSeq),
				mc.wCompNo, 
				mc.wCageCodeIn,
				mr.wRollTypeCode,
				msp.wPeriodCodeIn,
				(CASE WHEN 
					(isnull(ms.wValue, '') != '' And
					(Select count(*) from mAgentLevel Where wAgentCodeIn = @pAgentCodeIn And wLvlAgentCodeIn In 
					(SELECT item as wUpperAgentCodeIn FROM dbo.fnSplit(ms.wValue,',') Where item!='')) > 0) 
				THEN 'Y' else 'N' END) as wIsUseLocalCurr,
				@sStatus
			FROM dbo.mRollType mr
			INNER JOIN #sCompList mc 
				ON mc.wCompNo = mr.wCompNo
			INNER JOIN dbo.mSettlePeriod msp
				ON msp.wCompNo = mc.wCompNo
				AND msp.wCageCodeIn = mc.wCageCodeIn
			LEFT JOIN mSysTable ms
				on ms.wLocationGrp = mc.wLocationGrp
				and ms.wItemCode = 'LINE_SETTLE_USE_LOCALCURR'
			where 
				mr.wStatus = 'A'
				AND msp.wYear + msp.wMonth = @pYearMth
			order by 
				mc.wSortSeq
		END

		INSERT INTO #AgentSettleItemList
			( RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn,
				wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06,
				wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02,
				wRollTypeCode, wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06,
				wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02, wCompDrinkRate,
				wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07,
				wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt,
				wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth,
				wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05,
				wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, wCurrCode, wFxRate,
				wSettleCurrCode, wRemark, wPlayType, wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01 )
		Select RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn,
				wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07,
				wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode,
				wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07,
				wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, wDrinkRate01,
				wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09,
				wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod,
				wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp,
				wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07,
				wAgentLevel08, wAgentLevel09, wAgentLevel10, wCurrCode, wFxRate, wSettleCurrCode, wRemark, wPlayType,
				wCageCodeIn , wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01
		FROM eSettleItemSet 
		Where 
			wType='OD' 
			AND (wEffectYearMth <= @pYearMth And (wExpireYearMth = '' Or wExpireYearMth >= @pYearMth)) 
			AND wLineGrp = @sLineGrp 
			AND wCurrCode = @pCurrCode 
			AND wChipCode = @pChipCode 
			AND ISNULL(wPlayType, '') = @pPlayType

		IF ((SELECT COUNT(1) FROM dbo.eSettleItemSet esis where 
				wType= 'D' 
				AND wLineGrp = ''						
				AND (wEffectYearMth <= @pYearMth And (wExpireYearMth = '' Or wExpireYearMth >= @pYearMth))
				AND wChipCode = @pChipCode 
				AND wCurrCode = @pCurrCode 
				AND ISNULL(wPlayType, '') = @pPlayType) = 0)
		BEGIN
			INSERT INTO #AgentSettleItemList
				( RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn,
					wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06,
					wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02,
					wRollTypeCode, wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06,
					wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02, wCompDrinkRate,
					wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07,
					wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt,
					wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth,
					wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05,
					wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, wCurrCode, wFxRate,
					wSettleCurrCode, wRemark, wPlayType, wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01 )
			SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn,
					wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07,
					wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode,
					wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07,
					wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, wDrinkRate01,
					wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09,
					wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod,
					wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp,
					wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07,
					wAgentLevel08, wAgentLevel09, wAgentLevel10, wCurrCode, wFxRate, wSettleCurrCode, wRemark, wPlayType,
					wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01
			from eSettleItemSet WITH (NOLOCK)
			where 
				wType= 'D' 
				AND wLineGrp = ''						
				AND (wEffectYearMth <= @pYearMth And (wExpireYearMth = '' Or wExpireYearMth >= @pYearMth))
				AND wChipCode = @pChipCode 
				AND wCurrCode = @pCurrCode 
				AND ISNULL(wPlayType, '') = @pPlayType
		END

		declare @sODLoopStart int = 0,
			@sODLoopCount INT = (SELECT COUNT(*)	FROM #sCompRollTypeList)
		WHILE (@sODLoopStart < @sODLoopCount)
		BEGIN
			SELECT 
				@wCompNo = wCompNo, 
				@wCageCodeIn = wCageCodeIn,
				@wRollTypeCode = wRollTypeCode, 
				@wPeriodCodeIn = wPeriodCodeIn, 
				@wIsUseLocalCurr = wIsUseLocalCurr,
				@wRecStatus = wGenStatus
			FROM #sCompRollTypeList
			where RowID = @sODLoopStart+1;

			IF (Select count(RowID) from #AgentSettleItemList WITH (NOLOCK)
					Where wExpireYearMth='' And wType='OD' And wCompNo = @wCompNo AND wCageCodeIn = @wCageCodeIn And wLineGrp = @sLineGrp And 
						wCurrCode = @pCurrCode And wChipCode = @pChipCode And ISNULL(wPlayType, '') = @pPlayType And wRollTypeCode = @wRollTypeCode)=0 
			BEGIN

				--FIND Def CommRate
				select top 1 @vRowID = RowID, @wCompCommRate = wCompCommRate, @wCommRate01 = wCommRate01, 
					@wCommRate02 = (CASE WHEN @vAgentCodeIn02 != ''
									THEN (CASE WHEN @vIntroducerCodeIn02 = '' THEN wCommRate02 ELSE 0 END)
											+ (CASE WHEN @vAgentCodeIn10 = '' THEN wCommRate03+ 
											wCommRate04+ wCommRate05+ wCommRate06+ wCommRate07+ 
											isnull(wCommRate08, 0)+ isnull(wCommRate09, 0)+ isnull(wCommRate10, 0) ELSE 0 END)
									ELSE 0 END),
					@wCommRate03 = (CASE WHEN @vAgentCodeIn03 != '' THEN wCommRate03 ELSE 0 END),
					@wCommRate04 = (CASE WHEN @vAgentCodeIn04 != '' THEN wCommRate04 ELSE 0 END), 
					@wCommRate05 = (CASE WHEN @vAgentCodeIn05 != '' THEN wCommRate05 ELSE 0 END), 
					@wCommRate06 = (CASE WHEN @vAgentCodeIn06 != '' THEN wCommRate06 ELSE 0 END), 
					@wCommRate07 = (CASE WHEN @vAgentCodeIn07 != '' THEN isnull(wCommRate07, 0) ELSE 0 END), 
					@wCommRate08 = (CASE WHEN @vAgentCodeIn08 != '' THEN isnull(wCommRate08, 0)ELSE 0 END), 
					@wCommRate09 = (CASE WHEN @vAgentCodeIn09 != '' THEN isnull(wCommRate09, 0) ELSE 0 END), 
					@wCommRate10 = (CASE WHEN @vAgentCodeIn10 != '' THEN 
										(CASE WHEN @vAgentCodeIn02 = '' THEN wCommRate02 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn03 = '' THEN wCommRate03 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn04 = '' THEN wCommRate04 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn05 = '' THEN wCommRate05 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn06 = '' THEN wCommRate06 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn07 = '' THEN isnull(wCommRate07, 0) ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn08 = '' THEN isnull(wCommRate08, 0) ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn09 = '' THEN isnull(wCommRate09, 0) ELSE 0 END) +
										wCommRate10
									ELSE 0 END),
					@wIntroCommRate01 = wIntroCommRate01, 
					@wIntroCommRate02 = CASE WHEN @vIntroducerCodeIn02 != '' THEN wCommRate02 ELSE wIntroCommRate02 END,
					@wCompDrinkRate = wCompDrinkRate, @wDrinkRate01 = wDrinkRate01, 
					@wDrinkRate02 = (CASE WHEN @vAgentCodeIn02 != ''
									THEN (CASE WHEN @vIntroducerCodeIn02 = '' THEN wDrinkRate02 ELSE wIntroDrinkRate02 END)
											+ (CASE WHEN @vAgentCodeIn10 = '' THEN wDrinkRate03+ 
											wDrinkRate04+ wDrinkRate05+ wDrinkRate06+ wDrinkRate07 
											+ wDrinkRate08+ wDrinkRate09+ wDrinkRate10 ELSE 0 END)
									ELSE 0 END),	
					@wDrinkRate03 = (CASE WHEN @vAgentCodeIn03 != '' THEN wDrinkRate03 ELSE 0 END),
					@wDrinkRate04 = (CASE WHEN @vAgentCodeIn04 != '' THEN wDrinkRate04 ELSE 0 END),
					@wDrinkRate05 = (CASE WHEN @vAgentCodeIn05 != '' THEN wDrinkRate05 ELSE 0 END),
					@wDrinkRate06 = (CASE WHEN @vAgentCodeIn06 != '' THEN wDrinkRate06 ELSE 0 END),
					@wDrinkRate07 = (CASE WHEN @vAgentCodeIn07 != '' THEN isnull(wDrinkRate07, 0) ELSE 0 END),
					@wDrinkRate08 = (CASE WHEN @vAgentCodeIn08 != '' THEN isnull(wDrinkRate08, 0) ELSE 0 END),
					@wDrinkRate09 = (CASE WHEN @vAgentCodeIn09 != '' THEN isnull(wDrinkRate09, 0) ELSE 0 END),
					@wDrinkRate10 = (CASE WHEN @vAgentCodeIn10 != '' THEN 		  
										(CASE WHEN @vAgentCodeIn02 = '' THEN wDrinkRate02 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn03 = '' THEN wDrinkRate03 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn04 = '' THEN wDrinkRate04 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn05 = '' THEN wDrinkRate05 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn06 = '' THEN wDrinkRate06 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn07 = '' THEN isnull(wDrinkRate07, 0) ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn08 = '' THEN isnull(wDrinkRate08, 0) ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn09 = '' THEN isnull(wDrinkRate09, 0) ELSE 0 END) +
										wDrinkRate10 
									ELSE 0 END),
					@wIntroDrinkRate01 = wIntroDrinkRate01, 
					@wIntroDrinkRate02 = CASE WHEN @vIntroducerCodeIn02 != '' THEN wDrinkRate02 ELSE wIntroDrinkRate02 END,
					@wRewardsCommRate01 = wRewardsCommRate01,
					@wRewardsDrinkRate01 = wRewardsDrinkRate01
				from #AgentSettleItemList WITH (NOLOCK)
				where wCompNo = @wCompNo AND wCageCodeIn = @wCageCodeIn and wSettleType = 'M' and wType= 'D' 
					and wRollTypeCode = @wRollTypeCode and wLineGrp = ''						
					and (wEffectYearMth <= @pYearMth And (wExpireYearMth = '' Or wExpireYearMth >= @pYearMth))
					AND wChipCode = @pChipCode AND wCurrCode = @pCurrCode AND ISNULL(wPlayType, '') = @pPlayType
				order by wPeriodCodeIn DESC

				SET @wCompCommRate = ISNULL(@wCompCommRate,0)
				SET @wCommRate01 = ISNULL(@wCommRate01,0)
				SET @wCommRate02 = ISNULL(@wCommRate02,0)
				SET @wCommRate03 = ISNULL(@wCommRate03,0)
				SET @wCommRate04 = ISNULL(@wCommRate04,0)
				SET @wCommRate05 = ISNULL(@wCommRate05,0)
				SET @wCommRate06 = ISNULL(@wCommRate06,0)
				SET @wCommRate07 = ISNULL(@wCommRate07,0)
				SET @wCommRate08 = ISNULL(@wCommRate08,0) 
				SET @wCommRate09 = ISNULL(@wCommRate09,0) 
				SET @wCommRate10 = ISNULL(@wCommRate10,0)
				SET @wIntroCommRate01 = ISNULL(@wIntroCommRate01,0)
				SET @wIntroCommRate02 = ISNULL(@wIntroCommRate02,0) 
				SET @wCompDrinkRate = ISNULL(@wCompDrinkRate,0)
				SET @wDrinkRate01 = ISNULL(@wDrinkRate01,0)
				SET @wDrinkRate02 = ISNULL(@wDrinkRate02,0)
				SET @wDrinkRate03 = ISNULL(@wDrinkRate03,0)
				SET @wDrinkRate04 = ISNULL(@wDrinkRate04,0)
				SET @wDrinkRate05 = ISNULL(@wDrinkRate05,0)
				SET @wDrinkRate06 = ISNULL(@wDrinkRate06,0)
				SET @wDrinkRate07 = ISNULL(@wDrinkRate07,0) 
				SET @wDrinkRate08 = ISNULL(@wDrinkRate08,0)
				SET @wDrinkRate09 = ISNULL(@wDrinkRate09,0)
				SET @wDrinkRate10 = ISNULL(@wDrinkRate10,0)
				SET @wIntroDrinkRate01 = ISNULL(@wIntroDrinkRate01,0)
				SET @wIntroDrinkRate02 = ISNULL(@wIntroDrinkRate02,0)
				SET @wSettleCurrCode = ISNULL(@wSettleCurrCode,0)
				SET @wRewardsCommRate01 = ISNULL(@wRewardsCommRate01,0)
				SET @wRewardsDrinkRate01 = ISNULL(@wRewardsDrinkRate01,0)

				exec spa.GetRowID @pCompNo, 'eSettleItemSet', @vRowID output

				INSERT INTO #SetSettleItemList
					([RowID],[wItemSetCodeIn],[wCompNo],[wPeriodCodeIn],[wCurrCode],[wFxRate],[wChipCode],[wSettleType],[wType],[wAgentCodeIn],[wCompCodeIn]
					,[wAgentCodeIn01],[wAgentCodeIn02],[wAgentCodeIn03],[wAgentCodeIn04],[wAgentCodeIn05],[wAgentCodeIn06],[wAgentCodeIn07]
					,[wAgentCodeIn08],[wAgentCodeIn09],[wAgentCodeIn10]
					,[wIntroducerCodeIn01],[wIntroducerCodeIn02],[wRollTypeCode],[wCompCommRate]
					,[wCommRate01],[wCommRate02],[wCommRate03],[wCommRate04],[wCommRate05],[wCommRate06],[wCommRate07],[wCommRate08],[wCommRate09],[wCommRate10]
					,[wIntroCommRate01],[wIntroCommRate02],[wCompDrinkRate]
					,[wDrinkRate01],[wDrinkRate02],[wDrinkRate03],[wDrinkRate04],[wDrinkRate05],[wDrinkRate06],[wDrinkRate07],[wDrinkRate08],[wDrinkRate09],[wDrinkRate10]
					,[wIntroDrinkRate01],[wIntroDrinkRate02],[wStatus],[wUpdBy],[wUpdDt]
					,[wDrinkToCashRate],[wDrinkPeriod],[wDrinkStatus],[wUpdBy_Drink],[wUpdDt_Drink]
					,[wEffectYearMth],[wExpireYearMth],[wDrinkToCashRate_Share],[wLineGrp], [wAgentLevel01], [wAgentLevel02]
					,[wAgentLevel03],[wAgentLevel04],[wAgentLevel05],[wAgentLevel06],[wAgentLevel07],[wAgentLevel08],[wAgentLevel09],[wAgentLevel10]
					,[wSettleCurrCode],[wPlayType], [wCageCodeIn], [wRewardsCodeIn01],[wRewardsCommRate01],[wRewardsDrinkRate01])
				Select 
					@vRowID,'' ,@wCompNo, @wPeriodCodeIn, @pCurrCode, @pFxRate,  @pChipCode, 'M', 'OD', '', @vCompCodeIn 
					,'', '', '', '', '', '', '' 
					,'', '', '' 
					,'', '', @wRollTypeCode, @wCompCommRate 
					,@wCommRate01, @wCommRate02, @wCommRate03, @wCommRate04, @wCommRate05, @wCommRate06, @wCommRate07, @wCommRate08, @wCommRate09, @wCommRate10  
					,@wIntroCommRate01, @wIntroCommRate02, @wCompDrinkRate 
					,@wDrinkRate01, @wDrinkRate02, @wDrinkRate03, @wDrinkRate04, @wDrinkRate05, @wDrinkRate06, @wDrinkRate07, @wDrinkRate08, @wDrinkRate09, @wDrinkRate10 
					,@wIntroDrinkRate01, @wIntroDrinkRate02, @wRecStatus, 1000000000, @pUpdDt 
					,0, 0, 'O', 1000000000, @pUpdDt 
					,@pYearMth, '', 0, @sLineGrp, @vAgentLevel01, @vAgentLevel02, @vAgentLevel03, @vAgentLevel04
					,@vAgentLevel05, @vAgentLevel06, @vAgentLevel07,@vAgentLevel08, @vAgentLevel09, @vAgentLevel10, null,@pPlayType, @wCageCodeIn
					,'', @wRewardsCommRate01, @wRewardsDrinkRate01
			END

			SET @sODLoopStart = @sODLoopStart + 1
		END	
	END

	IF NOT EXISTS (SELECT esis.RowID FROM dbo.eSettleItemSet esis WHERE 
					ISNULL(esis.wPlayType,'') = @pPlayType 
					AND esis.wChipCode = @pChipCode
					AND esis.wCurrCode = @pCurrCode
					AND esis.wCompNo = @pCompNo
					AND esis.wCageCodeIn = @pCageCodeIn
					AND esis.wType = 'OD' 
					AND esis.wEffectYearMth <= @pYearMth 
					AND esis.wLineGrp = @sShareGrp
					AND (wExpireYearMth='' or wExpireYearMth>= @pYearMth)) AND ISNULL(@sIsExternalShareGrp,'N') = 'Y' 
	BEGIN
		IF ((SELECT COUNT(1) FROM #sCompRollTypeList scrtl) = 0)
		BEGIN
			INSERT INTO #sCompRollTypeList ( RowID, wCompNo, wCageCodeIn, wRollTypeCode, wPeriodCodeIn, wIsUseLocalCurr, wGenStatus )
			SELECT 
				ROW_NUMBER() OVER (order by wSortSeq),
				mc.wCompNo, 
				mc.wCageCodeIn,
				mr.wRollTypeCode,
				msp.wPeriodCodeIn,
				(CASE WHEN 
					(isnull(ms.wValue, '') != '' And
					(Select count(*) from mAgentLevel Where wAgentCodeIn = @pAgentCodeIn And wLvlAgentCodeIn In 
					(SELECT item as wUpperAgentCodeIn FROM dbo.fnSplit(ms.wValue,',') Where item!='')) > 0) 
				THEN 'Y' else 'N' END) as wIsUseLocalCurr,
				@sStatus
			FROM dbo.mRollType mr
			INNER JOIN #sCompList mc 
				ON mc.wCompNo = mr.wCompNo
			INNER JOIN dbo.mSettlePeriod msp
				ON msp.wCompNo = mc.wCompNo
				AND msp.wCageCodeIn = mc.wCageCodeIn
			LEFT JOIN mSysTable ms
				on ms.wLocationGrp = mc.wLocationGrp
				and ms.wItemCode = 'LINE_SETTLE_USE_LOCALCURR'
			where 
				mr.wStatus = 'A'
				AND msp.wYear + msp.wMonth = @pYearMth
			order by 
				mc.wSortSeq
		END

		INSERT INTO #AgentSettleItemList
			( RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn,
				wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06,
				wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02,
				wRollTypeCode, wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06,
				wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02, wCompDrinkRate,
				wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07,
				wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt,
				wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth,
				wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05,
				wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, wCurrCode, wFxRate,
				wSettleCurrCode, wRemark, wPlayType, wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01 )
		Select RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn,
				wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07,
				wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode,
				wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07,
				wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, wDrinkRate01,
				wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09,
				wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod,
				wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp,
				wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07,
				wAgentLevel08, wAgentLevel09, wAgentLevel10, wCurrCode, wFxRate, wSettleCurrCode, wRemark, wPlayType,
				wCageCodeIn , wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01
		FROM eSettleItemSet 
		Where 
			wType='OD' 
			AND (wEffectYearMth <= @pYearMth And (wExpireYearMth = '' Or wExpireYearMth >= @pYearMth)) 
			AND wLineGrp = @sShareGrp 
			AND wCurrCode = @pCurrCode 
			AND wChipCode = @pChipCode 
			AND ISNULL(wPlayType, '') = @pPlayType

		IF ((SELECT COUNT(1) FROM dbo.eSettleItemSet esis where 
				wType= 'D' 
				AND wLineGrp = ''						
				AND (wEffectYearMth <= @pYearMth And (wExpireYearMth = '' Or wExpireYearMth >= @pYearMth))
				AND wChipCode = @pChipCode 
				AND wCurrCode = @pCurrCode 
				AND ISNULL(wPlayType, '') = @pPlayType) = 0)
		BEGIN
			INSERT INTO #AgentSettleItemList
				( RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn,
					wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06,
					wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02,
					wRollTypeCode, wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06,
					wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02, wCompDrinkRate,
					wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07,
					wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt,
					wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth,
					wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05,
					wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, wCurrCode, wFxRate,
					wSettleCurrCode, wRemark, wPlayType, wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01 )
			SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn,
					wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07,
					wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode,
					wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07,
					wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, wDrinkRate01,
					wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09,
					wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod,
					wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp,
					wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07,
					wAgentLevel08, wAgentLevel09, wAgentLevel10, wCurrCode, wFxRate, wSettleCurrCode, wRemark, wPlayType,
					wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01
			from eSettleItemSet WITH (NOLOCK)
			where 
				wType= 'D' 
				AND wLineGrp = ''						
				AND (wEffectYearMth <= @pYearMth And (wExpireYearMth = '' Or wExpireYearMth >= @pYearMth))
				AND wChipCode = @pChipCode 
				AND wCurrCode = @pCurrCode 
				AND ISNULL(wPlayType, '') = @pPlayType
		END

		declare @sODSLoopStart int = 0,
			@sODSLoopCount INT = (SELECT COUNT(*)	FROM #sCompRollTypeList)
		WHILE (@sODSLoopStart < @sODSLoopCount)
		BEGIN
			SELECT 
				@wCompNo = wCompNo, 
				@wCageCodeIn = wCageCodeIn,
				@wRollTypeCode = wRollTypeCode, 
				@wPeriodCodeIn = wPeriodCodeIn, 
				@wIsUseLocalCurr = wIsUseLocalCurr,
				@wRecStatus = wGenStatus
			FROM #sCompRollTypeList
			where RowID = @sODSLoopStart+1;

			IF (Select count(RowID) from #AgentSettleItemList WITH (NOLOCK)
					Where wExpireYearMth='' And wType='OD' And wCompNo = @wCompNo AND wCageCodeIn = @wCageCodeIn And wLineGrp = @sShareGrp And 
						wCurrCode = @pCurrCode And wChipCode = @pChipCode And ISNULL(wPlayType, '') = @pPlayType And wRollTypeCode = @wRollTypeCode)=0 
			BEGIN

				--FIND Def CommRate
				select top 1 @vRowID = RowID, @wCompCommRate = wCompCommRate, @wCommRate01 = wCommRate01, 
					@wCommRate02 = (CASE WHEN @vAgentCodeIn02 != ''
									THEN (CASE WHEN @vIntroducerCodeIn02 = '' THEN wCommRate02 ELSE 0 END)
											+ (CASE WHEN @vAgentCodeIn10 = '' THEN wCommRate03+ 
											wCommRate04+ wCommRate05+ wCommRate06+ wCommRate07+ 
											isnull(wCommRate08, 0)+ isnull(wCommRate09, 0)+ isnull(wCommRate10, 0) ELSE 0 END)
									ELSE 0 END),
					@wCommRate03 = (CASE WHEN @vAgentCodeIn03 != '' THEN wCommRate03 ELSE 0 END),
					@wCommRate04 = (CASE WHEN @vAgentCodeIn04 != '' THEN wCommRate04 ELSE 0 END), 
					@wCommRate05 = (CASE WHEN @vAgentCodeIn05 != '' THEN wCommRate05 ELSE 0 END), 
					@wCommRate06 = (CASE WHEN @vAgentCodeIn06 != '' THEN wCommRate06 ELSE 0 END), 
					@wCommRate07 = (CASE WHEN @vAgentCodeIn07 != '' THEN isnull(wCommRate07, 0) ELSE 0 END), 
					@wCommRate08 = (CASE WHEN @vAgentCodeIn08 != '' THEN isnull(wCommRate08, 0)ELSE 0 END), 
					@wCommRate09 = (CASE WHEN @vAgentCodeIn09 != '' THEN isnull(wCommRate09, 0) ELSE 0 END), 
					@wCommRate10 = (CASE WHEN @vAgentCodeIn10 != '' THEN 
										(CASE WHEN @vAgentCodeIn02 = '' THEN wCommRate02 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn03 = '' THEN wCommRate03 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn04 = '' THEN wCommRate04 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn05 = '' THEN wCommRate05 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn06 = '' THEN wCommRate06 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn07 = '' THEN isnull(wCommRate07, 0) ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn08 = '' THEN isnull(wCommRate08, 0) ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn09 = '' THEN isnull(wCommRate09, 0) ELSE 0 END) +
										wCommRate10
									ELSE 0 END),
					@wIntroCommRate01 = wIntroCommRate01, 
					@wIntroCommRate02 = CASE WHEN @vIntroducerCodeIn02 != '' THEN wCommRate02 ELSE wIntroCommRate02 END,
					@wCompDrinkRate = wCompDrinkRate, @wDrinkRate01 = wDrinkRate01, 
					@wDrinkRate02 = (CASE WHEN @vAgentCodeIn02 != ''
									THEN (CASE WHEN @vIntroducerCodeIn02 = '' THEN wDrinkRate02 ELSE wIntroDrinkRate02 END)
											+ (CASE WHEN @vAgentCodeIn10 = '' THEN wDrinkRate03+ 
											wDrinkRate04+ wDrinkRate05+ wDrinkRate06+ wDrinkRate07 
											+ wDrinkRate08+ wDrinkRate09+ wDrinkRate10 ELSE 0 END)
									ELSE 0 END),	
					@wDrinkRate03 = (CASE WHEN @vAgentCodeIn03 != '' THEN wDrinkRate03 ELSE 0 END),
					@wDrinkRate04 = (CASE WHEN @vAgentCodeIn04 != '' THEN wDrinkRate04 ELSE 0 END),
					@wDrinkRate05 = (CASE WHEN @vAgentCodeIn05 != '' THEN wDrinkRate05 ELSE 0 END),
					@wDrinkRate06 = (CASE WHEN @vAgentCodeIn06 != '' THEN wDrinkRate06 ELSE 0 END),
					@wDrinkRate07 = (CASE WHEN @vAgentCodeIn07 != '' THEN isnull(wDrinkRate07, 0) ELSE 0 END),
					@wDrinkRate08 = (CASE WHEN @vAgentCodeIn08 != '' THEN isnull(wDrinkRate08, 0) ELSE 0 END),
					@wDrinkRate09 = (CASE WHEN @vAgentCodeIn09 != '' THEN isnull(wDrinkRate09, 0) ELSE 0 END),
					@wDrinkRate10 = (CASE WHEN @vAgentCodeIn10 != '' THEN 		  
										(CASE WHEN @vAgentCodeIn02 = '' THEN wDrinkRate02 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn03 = '' THEN wDrinkRate03 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn04 = '' THEN wDrinkRate04 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn05 = '' THEN wDrinkRate05 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn06 = '' THEN wDrinkRate06 ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn07 = '' THEN isnull(wDrinkRate07, 0) ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn08 = '' THEN isnull(wDrinkRate08, 0) ELSE 0 END) +
										(CASE WHEN @vAgentCodeIn09 = '' THEN isnull(wDrinkRate09, 0) ELSE 0 END) +
										wDrinkRate10 
									ELSE 0 END),
					@wIntroDrinkRate01 = wIntroDrinkRate01, 
					@wIntroDrinkRate02 = CASE WHEN @vIntroducerCodeIn02 != '' THEN wDrinkRate02 ELSE wIntroDrinkRate02 END,
					@wRewardsCommRate01 = wRewardsCommRate01,
					@wRewardsDrinkRate01 = wRewardsDrinkRate01
				from #AgentSettleItemList WITH (NOLOCK)
				where wCompNo = @wCompNo AND wCageCodeIn = @wCageCodeIn and wSettleType = 'M' and wType= 'D' 
					and wRollTypeCode = @wRollTypeCode and wLineGrp = ''						
					and (wEffectYearMth <= @pYearMth And (wExpireYearMth = '' Or wExpireYearMth >= @pYearMth))
					AND wChipCode = @pChipCode AND wCurrCode = @pCurrCode AND ISNULL(wPlayType, '') = @pPlayType
				order by wPeriodCodeIn DESC

				SET @wCompCommRate = ISNULL(@wCompCommRate,0)
				SET @wCommRate01 = ISNULL(@wCommRate01,0)
				SET @wCommRate02 = ISNULL(@wCommRate02,0)
				SET @wCommRate03 = ISNULL(@wCommRate03,0)
				SET @wCommRate04 = ISNULL(@wCommRate04,0)
				SET @wCommRate05 = ISNULL(@wCommRate05,0)
				SET @wCommRate06 = ISNULL(@wCommRate06,0)
				SET @wCommRate07 = ISNULL(@wCommRate07,0)
				SET @wCommRate08 = ISNULL(@wCommRate08,0) 
				SET @wCommRate09 = ISNULL(@wCommRate09,0) 
				SET @wCommRate10 = ISNULL(@wCommRate10,0)
				SET @wIntroCommRate01 = ISNULL(@wIntroCommRate01,0)
				SET @wIntroCommRate02 = ISNULL(@wIntroCommRate02,0) 
				SET @wCompDrinkRate = ISNULL(@wCompDrinkRate,0)
				SET @wDrinkRate01 = ISNULL(@wDrinkRate01,0)
				SET @wDrinkRate02 = ISNULL(@wDrinkRate02,0)
				SET @wDrinkRate03 = ISNULL(@wDrinkRate03,0)
				SET @wDrinkRate04 = ISNULL(@wDrinkRate04,0)
				SET @wDrinkRate05 = ISNULL(@wDrinkRate05,0)
				SET @wDrinkRate06 = ISNULL(@wDrinkRate06,0)
				SET @wDrinkRate07 = ISNULL(@wDrinkRate07,0) 
				SET @wDrinkRate08 = ISNULL(@wDrinkRate08,0)
				SET @wDrinkRate09 = ISNULL(@wDrinkRate09,0)
				SET @wDrinkRate10 = ISNULL(@wDrinkRate10,0)
				SET @wIntroDrinkRate01 = ISNULL(@wIntroDrinkRate01,0)
				SET @wIntroDrinkRate02 = ISNULL(@wIntroDrinkRate02,0)
				SET @wSettleCurrCode = ISNULL(@wSettleCurrCode,0)
				SET @wRewardsCommRate01 = ISNULL(@wRewardsCommRate01,0)
				SET @wRewardsDrinkRate01 = ISNULL(@wRewardsDrinkRate01,0)

				exec spa.GetRowID @pCompNo, 'eSettleItemSet', @vRowID output

				INSERT INTO #SetSettleItemList
					([RowID],[wItemSetCodeIn],[wCompNo],[wPeriodCodeIn],[wCurrCode],[wFxRate],[wChipCode],[wSettleType],[wType],[wAgentCodeIn],[wCompCodeIn]
					,[wAgentCodeIn01],[wAgentCodeIn02],[wAgentCodeIn03],[wAgentCodeIn04],[wAgentCodeIn05],[wAgentCodeIn06],[wAgentCodeIn07]
					,[wAgentCodeIn08],[wAgentCodeIn09],[wAgentCodeIn10]
					,[wIntroducerCodeIn01],[wIntroducerCodeIn02],[wRollTypeCode],[wCompCommRate]
					,[wCommRate01],[wCommRate02],[wCommRate03],[wCommRate04],[wCommRate05],[wCommRate06],[wCommRate07],[wCommRate08],[wCommRate09],[wCommRate10]
					,[wIntroCommRate01],[wIntroCommRate02],[wCompDrinkRate]
					,[wDrinkRate01],[wDrinkRate02],[wDrinkRate03],[wDrinkRate04],[wDrinkRate05],[wDrinkRate06],[wDrinkRate07],[wDrinkRate08],[wDrinkRate09],[wDrinkRate10]
					,[wIntroDrinkRate01],[wIntroDrinkRate02],[wStatus],[wUpdBy],[wUpdDt]
					,[wDrinkToCashRate],[wDrinkPeriod],[wDrinkStatus],[wUpdBy_Drink],[wUpdDt_Drink]
					,[wEffectYearMth],[wExpireYearMth],[wDrinkToCashRate_Share],[wLineGrp], [wAgentLevel01], [wAgentLevel02]
					,[wAgentLevel03],[wAgentLevel04],[wAgentLevel05],[wAgentLevel06],[wAgentLevel07],[wAgentLevel08],[wAgentLevel09],[wAgentLevel10]
					,[wSettleCurrCode],[wPlayType], [wCageCodeIn], [wRewardsCodeIn01],[wRewardsCommRate01],[wRewardsDrinkRate01])
				Select 
					@vRowID,'' ,@wCompNo, @wPeriodCodeIn, @pCurrCode, @pFxRate,  @pChipCode, 'M', 'OD', '', @vCompCodeIn 
					,'', '', '', '', '', '', '' 
					,'', '', '' 
					,'', '', @wRollTypeCode, @wCompCommRate 
					,@wCommRate01, @wCommRate02, @wCommRate03, @wCommRate04, @wCommRate05, @wCommRate06, @wCommRate07, @wCommRate08, @wCommRate09, @wCommRate10  
					,@wIntroCommRate01, @wIntroCommRate02, @wCompDrinkRate 
					,@wDrinkRate01, @wDrinkRate02, @wDrinkRate03, @wDrinkRate04, @wDrinkRate05, @wDrinkRate06, @wDrinkRate07, @wDrinkRate08, @wDrinkRate09, @wDrinkRate10 
					,@wIntroDrinkRate01, @wIntroDrinkRate02, @wRecStatus, 1000000000, @pUpdDt 
					,0, 0, 'O', 1000000000, @pUpdDt 
					,@pYearMth, '', 0, @sShareGrp, @vAgentLevel01, @vAgentLevel02, @vAgentLevel03, @vAgentLevel04
					,@vAgentLevel05, @vAgentLevel06, @vAgentLevel07,@vAgentLevel08, @vAgentLevel09, @vAgentLevel10, null,@pPlayType, @wCageCodeIn
					,'', @wRewardsCommRate01, @wRewardsDrinkRate01
			END

			SET @sODSLoopStart = @sODSLoopStart + 1
		END	
	END

	-- Start insert table
	IF (SELECT COUNT(ssil.RowID) FROM #SetSettleItemList ssil) > 0
	BEGIN
		SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
		BEGIN TRY
			IF @sBeginTranCount = 0
			BEGIN
				BEGIN TRAN;
			END;			
			Declare @sRecCount int, @sRID bigint, @sStartRID bigint
			Select @sRecCount = count(*)+1 From #SetSettleItemList s;		
			EXEC spa.GetRowID_Mut @pCompNo, 'eSettleItemSet',@sRecCount, @pReturnRID = @sRID output;
			SET @sStartRID = @sRID - (@sRecCount-1)
			UPDATE  updateTarget
			SET     SettleItemSetRID = SettleItemSetRIDGen
			FROM
			(
				SELECT  SettleItemSetRID, @sStartRID + (ROW_NUMBER() over (order by RowID)) AS SettleItemSetRIDGen
				FROM    #SetSettleItemList tmp
			) AS updateTarget;

			INSERT INTO dbo.eSettleItemSet
					( RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn,
						wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06,
						wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02,
						wRollTypeCode, wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06,
						wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02, wCompDrinkRate,
						wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07,
						wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt,
						wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth,
						wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05,
						wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, wCurrCode, wFxRate,
						wSettleCurrCode, wRemark, wPlayType, wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01 )
			SELECT  SettleItemSetRID, ssil.wItemSetCodeIn, ssil.wCompNo, ssil.wPeriodCodeIn, ssil.wChipCode, ssil.wSettleType, ssil.wType,
					ssil.wAgentCodeIn, ssil.wCompCodeIn, ssil.wAgentCodeIn01, ssil.wAgentCodeIn02, ssil.wAgentCodeIn03,
					ssil.wAgentCodeIn04, ssil.wAgentCodeIn05, ssil.wAgentCodeIn06, ssil.wAgentCodeIn07, ssil.wAgentCodeIn08,
					ssil.wAgentCodeIn09, ssil.wAgentCodeIn10, ssil.wIntroducerCodeIn01, ssil.wIntroducerCodeIn02, ssil.wRollTypeCode,
					ssil.wCompCommRate, ssil.wCommRate01, ssil.wCommRate02, ssil.wCommRate03, ssil.wCommRate04, ssil.wCommRate05,
					ssil.wCommRate06, ssil.wCommRate07, ssil.wCommRate08, ssil.wCommRate09, ssil.wCommRate10, ssil.wIntroCommRate01,
					ssil.wIntroCommRate02, ssil.wCompDrinkRate, ssil.wDrinkRate01, ssil.wDrinkRate02, ssil.wDrinkRate03,
					ssil.wDrinkRate04, ssil.wDrinkRate05, ssil.wDrinkRate06, ssil.wDrinkRate07, ssil.wDrinkRate08, ssil.wDrinkRate09,
					ssil.wDrinkRate10, ssil.wIntroDrinkRate01, ssil.wIntroDrinkRate02, ssil.wStatus, ssil.wUpdBy, ssil.wUpdDt,
					ssil.wDrinkToCashRate, ssil.wDrinkPeriod, ssil.wDrinkStatus, ssil.wUpdBy_Drink, ssil.wUpdDt_Drink,
					ssil.wEffectYearMth, ssil.wExpireYearMth, ssil.wDrinkToCashRate_Share, ssil.wLineGrp, ssil.wAgentLevel01,
					ssil.wAgentLevel02, ssil.wAgentLevel03, ssil.wAgentLevel04, ssil.wAgentLevel05, ssil.wAgentLevel06,
					ssil.wAgentLevel07, ssil.wAgentLevel08, ssil.wAgentLevel09, ssil.wAgentLevel10, ssil.wCurrCode, ssil.wFxRate,
					ssil.wSettleCurrCode, ssil.wRemark, ssil.wPlayType, ssil.wCageCodeIn , ssil.wRewardsCodeIn01, ssil.wRewardsCommRate01, ssil.wRewardsDrinkRate01
			FROM #SetSettleItemList ssil

			--IF @pAppRID > 0
			--BEGIN
			--	DECLARE @sSettleItemSetRIDs VARCHAR(MAX)
		
			--	SELECT
			--		@sSettleItemSetRIDs = STRING_AGG(SettleItemSetRID, '|')
			--	FROM
			--		#SetSettleItemList
			--	EXEC [SUNERP].[spa].[SetSpecificCommissionApplicationSettleItemSetMap] @pAppRID = @pAppRID,
			--																		   @pSettleItemSetRIDs = @sSettleItemSetRIDs,
			--																		   @pUpdBy = @pUpdBy,
			--																		   @pUpdDt = @pUpdDt,
			--																		   @pMainCompNo = @pCompNo,
			--																		   @pErrCode = @pErrCode OUTPUT, -- int
			--																		   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
            
			--	IF @pErrCode <> 0
			--	BEGIN
			--		RAISERROR(@pErrMsg,16,1);
			--	END	

			--END
			IF @sBeginTranCount = 0
				AND @@trancount > 0
			BEGIN
				--COMMIT;
				ROLLBACK;
			END;
		END TRY
		BEGIN CATCH
			DECLARE @sErrorNum INT,
					@sCatchErrorMessage NVARCHAR(4000),
					@sProcedureName VARCHAR(100),
					@sRtnCodeLog INT,
					@sErrMessageLog NVARCHAR(4000),
					@xstate INT;
                
			SET @sProcedureName = OBJECT_NAME(@@PROCID);
			SET @sErrorNum = ERROR_NUMBER();
			SET @sCatchErrorMessage = ERROR_MESSAGE();
			SET @xstate = XACT_STATE();
        

			IF ISNULL(@pErrCode, 0) = 0
			BEGIN
				SET @pErrCode = 999;
			END;
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

			IF @sBeginTranCount = 0
			BEGIN
				IF @xstate <> 0
					ROLLBACK;

				-- Write Log
				EXEC spa.WriteErrorLog @pCompNo, @pCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
			END;
			ELSE
				THROW;
		END CATCH;
	END

	IF OBJECT_ID('tempdb..#sCompRollTypeList') IS NOT NULL
		DROP TABLE #sCompRollTypeList

	IF OBJECT_ID('tempdb..#sCompList') IS NOT NULL
		DROP TABLE #sCompList			

	IF OBJECT_ID('tempdb..#SetSettleItemList') IS NOT NULL
		DROP TABLE #SetSettleItemList	

	IF OBJECT_ID('tempdb..#AgentSettleItemList') IS NOT NULL
		DROP TABLE #AgentSettleItemList	
END

GO
