SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[CreateDefaultSettleItemSet]
(
	-- PHP wCompNo 33,34,36,37
	-- EXEC util.CreateDefaultSettleItemSet 33, 'PHP', 'PHP', 'LIVE', 130,5,115,5,0,0,0,0, ''
	-- EXEC util.CreateDefaultSettleItemSet 33, 'PHPA', 'HKD', 'LIVE', 200,5,180,5,0,0,0,0, ''
	-- EXEC util.CreateDefaultSettleItemSet 33, 'PHPA', 'CNY', 'LIVE', 205,5,185,5,0,0,0,0, ''
	-- EXEC util.CreateDefaultSettleItemSet 33, 'PHPA', 'CNY', 'TEL', 205,5,185,5,0,0,0,0, ''
	-- EXEC util.CreateDefaultSettleItemSet 33, 'HKD', 'CNY', 'TEL', 160,5,140,5,0,0,0,0, ''
	
	-- SELECT * from eSettleItemSet where wCompNo = 33 and wType ='D' order by wUpdDt DESC


	@pCompNo		INT,
	@pChipCode varchar(10),		-- eg PHPA,PHPB
	@pCurrCode		CHAR(3),			-- CNY,HKD
	@pPlayTypeStr	VARCHAR(100) = '',	-- '' for Normal case, if has different playtype, use , to split, eg. 'TEL,LIVE'
	@pCommRate_C	NUMERIC(14,6),
	@pDrinkRate_C	NUMERIC(14,6),
	@pCommRate_I	NUMERIC(14,6),		
	@pDrinkRate_I	NUMERIC(14,6),		
	@pCommRate_CI	NUMERIC(14,6),		
	@pDrinkRate_CI	NUMERIC(14,6),				
	@pCommRate_S	NUMERIC(14,6),		
	@pDrinkRate_S	NUMERIC(14,6),
	@pLineGrp nvarchar(10)
)
AS
BEGIN
SET NOCOUNT ON;

BEGIN TRY

	DECLARE @sRid			BIGINT,
			@sRidCurr		BIGINT,
			@sCurDateTime	DATETIME2(7) = CAST('01 '+ RIGHT(CONVERT(CHAR(11),DATEADD(MONTH,-1,GETDATE()),113),8) AS datetime2(7))


	DECLARE @sAffix TABLE
	( 
	  wPlayType			varchar(100)
	  --,wRollTypeCode varchar(5)
	)

	INSERT INTO @sAffix
	SELECT item FROM dbo.fnSplit(@pPlayTypeStr,',')
	--SELECT a.item, b.item FROM dbo.fnSplit('CI,C,I,S',',') AS a
	--CROSS APPLY dbo.fnSplit(@pPlayTypeStr,',') AS b

	BEGIN TRANSACTION

	--Loop for insert according to wPlayType
	DECLARE @sCurrPlayType VARCHAR(10)
	SELECT @sCurrPlayType = min(wPlayType) from @sAffix
	WHILE @sCurrPlayType is not null
	BEGIN

		exec dbo.spaGetRowID @pCompNo, 'eSettleItemSet', 4, @sRidCurr output
		set @sRidCurr -= 3

		;With cteCurrencyPeriod AS (
			SELECT * FROM (SELECT wCurrCode, wToCurrCode, wFxRate, wYearMth, ROW_NUMBER() OVER (PARTITION BY wCurrCode+wToCurrCode ORDER BY ISNULL(wYearMth,'999999') DESC) RN FROM mCurrencyPeriod) cp 
			WHERE wCurrCode = @pCurrCode AND wToCurrCode = 'HKD' AND RN = 1
		)
		INSERT INTO [dbo].[eSettleItemSet]
           ([RowID],[wItemSetCodeIn],[wCompNo],[wPeriodCodeIn],[wChipCode],[wSettleType],[wType],[wAgentCodeIn],[wCompCodeIn]
		   ,[wAgentCodeIn01],[wAgentCodeIn02],[wAgentCodeIn03],[wAgentCodeIn04],[wAgentCodeIn05],[wAgentCodeIn06],[wAgentCodeIn07],[wAgentCodeIn08],[wAgentCodeIn09],[wAgentCodeIn10]
           ,[wIntroducerCodeIn01],[wIntroducerCodeIn02],[wRollTypeCode],[wCompCommRate]
           ,[wCommRate01],[wCommRate02],[wCommRate03],[wCommRate04],[wCommRate05],[wCommRate06],[wCommRate07],[wCommRate08],[wCommRate09],[wCommRate10]
           ,[wIntroCommRate01],[wIntroCommRate02],[wCompDrinkRate]
           ,[wDrinkRate01],[wDrinkRate02],[wDrinkRate03],[wDrinkRate04],[wDrinkRate05],[wDrinkRate06],[wDrinkRate07],[wDrinkRate08],[wDrinkRate09],[wDrinkRate10]
           ,[wIntroDrinkRate01],[wIntroDrinkRate02],[wStatus],[wUpdBy],[wUpdDt]
           ,[wDrinkToCashRate],[wDrinkPeriod],[wDrinkStatus],[wUpdBy_Drink],[wUpdDt_Drink],[wEffectYearMth],[wExpireYearMth],[wDrinkToCashRate_Share],[wLineGrp]
           ,[wAgentLevel01],[wAgentLevel02],[wAgentLevel03],[wAgentLevel04],[wAgentLevel05],[wAgentLevel06],[wAgentLevel07],[wAgentLevel08],[wAgentLevel09],[wAgentLevel10]
           ,[wCurrCode],[wFxRate],[wSettleCurrCode],[wRemark],[wPlayType],[wRewardsCodeIn01], [wRewardsCommRate01], [wRewardsDrinkRate01]
			)
		
		SELECT @sRidCurr, wItemSetCodeIn = CAST(@sRidCurr AS VARCHAR(14)), 
			wCompNo = @pCompNo, wPeriodCodeIn =	sp.wPeriodCodeIn, @pChipCode AS wChipCode, 'M' as wSettleType, 'D' as wType, '1000000000' as wAgentCodeIn, '1000000000' as wCompCodeIn,
			'','','','','','','','','','',
			'','','C', 0 as wCompCommRate,
			@pCommRate_C as wCommRate01, 0,0,0,0,0,0,0,0,0,
			0,0,0,
			@pDrinkRate_C AS wDrinkRate01, 0,0,0,0,0,0,0,0,0,
			0,0, 'O' AS wStatus, '1000000001' AS wUpdBy, GETDATE() as wUpdDt,
			0 as wDrinkToCashRate, 0 as wDrinkPeriod, 'O' AS wDrinkStatus, '1000000001' as wUpdBy_Drink, GETDATE() as wUpdDt_Drink, sp.wYear+sp.wMonth as wEffectYearMth, '' AS wExpireYearMth, 0 as wDrinkToCashRate_Share, @pLineGrp AS wLineGrp,
			NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,
			@pCurrCode as wCurrCode, cp.wFxRate, 'HKD' AS wSettleCurrCode, NULL AS wRemark, @sCurrPlayType AS wPlayType,'',0,0
		FROM cteCurrencyPeriod cp
		LEFT JOIN mSettlePeriod sp ON sp.wCompNo = @pCompNo AND @sCurDateTime BETWEEN sp.wStartDateTime and sp.wEndDateTime
		--LEFT JOIN @sAffix aff ON 1=1
		--WHERE cp.wCurrCode = @pCurrCode and cp.wToCurrCode = 'HKD' and cp.wYearMth =''
		UNION ALL
		--CI
		SELECT @sRidCurr+1, wItemSetCodeIn = CAST(@sRidCurr+1 AS VARCHAR(14)), 
			wCompNo = @pCompNo, wPeriodCodeIn =	sp.wPeriodCodeIn, @pChipCode, 'M' as wSettleType, 'D' as wType, '1000000000' as wAgentCodeIn, '1000000000' as wCompCodeIn,
			'','','','','','','','','','',
			'','','CI', 0 as wCompCommRate,
			@pCommRate_CI as wCommRate01, 0,0,0,0,0,0,0,0,0,
			0,0,0,
			@pDrinkRate_CI AS wDrinkRate01, 0,0,0,0,0,0,0,0,0,
			0,0, 'O' AS wStatus, '1000000001' AS wUpdBy, GETDATE() as wUpdDt,
			0 as wDrinkToCashRate, 0 as wDrinkPeriod, 'O' AS wDrinkStatus, '1000000001' as wUpdBy_Drink, GETDATE() as wUpdDt_Drink, sp.wYear+sp.wMonth as wEffectYearMth, '' AS wExpireYearMth, 0 as wDrinkToCashRate_Share, @pLineGrp AS wLineGrp,
			NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,
			@pCurrCode as wCurrCode, cp.wFxRate, 'HKD' AS wSettleCurrCode, NULL AS wRemark, @sCurrPlayType AS wPlayType,'',0,0
		FROM cteCurrencyPeriod cp
		LEFT JOIN mSettlePeriod sp ON sp.wCompNo = @pCompNo AND @sCurDateTime BETWEEN sp.wStartDateTime and sp.wEndDateTime
		--LEFT JOIN @sAffix aff ON 1=1
		--WHERE cp.wCurrCode = @pCurrCode and cp.wToCurrCode = 'HKD' and cp.wYearMth =''
		UNION ALL
		--I
		SELECT @sRidCurr+2, wItemSetCodeIn = CAST(@sRidCurr+2 AS VARCHAR(14)), 
			wCompNo = @pCompNo, wPeriodCodeIn =	sp.wPeriodCodeIn, @pChipCode, 'M' as wSettleType, 'D' as wType, '1000000000' as wAgentCodeIn, '1000000000' as wCompCodeIn,
			'','','','','','','','','','',
			'','','I', 0 as wCompCommRate,
			@pCommRate_I as wCommRate01, 0,0,0,0,0,0,0,0,0,
			0,0,0,
			@pDrinkRate_I AS wDrinkRate01, 0,0,0,0,0,0,0,0,0,
			0,0, 'O' AS wStatus, '1000000001' AS wUpdBy, GETDATE() as wUpdDt,
			0 as wDrinkToCashRate, 0 as wDrinkPeriod, 'O' AS wDrinkStatus, '1000000001' as wUpdBy_Drink, GETDATE() as wUpdDt_Drink, sp.wYear+sp.wMonth as wEffectYearMth, '' AS wExpireYearMth, 0 as wDrinkToCashRate_Share, @pLineGrp AS wLineGrp,
			NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,
			@pCurrCode as wCurrCode, cp.wFxRate, 'HKD' AS wSettleCurrCode, NULL AS wRemark, @sCurrPlayType AS wPlayType,'',0,0
		FROM cteCurrencyPeriod cp
		LEFT JOIN mSettlePeriod sp ON sp.wCompNo = @pCompNo AND @sCurDateTime BETWEEN sp.wStartDateTime and sp.wEndDateTime
		--LEFT JOIN @sAffix aff ON 1=1
		--WHERE cp.wCurrCode = @pCurrCode and cp.wToCurrCode = 'HKD' and cp.wYearMth =''
		UNION ALL
		--S
		SELECT @sRidCurr+3, wItemSetCodeIn = CAST(@sRidCurr+3 AS VARCHAR(14)), 
			wCompNo = @pCompNo, wPeriodCodeIn =	sp.wPeriodCodeIn, @pChipCode, 'M' as wSettleType, 'D' as wType, '1000000000' as wAgentCodeIn, '1000000000' as wCompCodeIn,
			'','','','','','','','','','',
			'','','S', 0 as wCompCommRate,
			@pCommRate_S as wCommRate01, 0,0,0,0,0,0,0,0,0,
			0,0,0,
			@pDrinkRate_S AS wDrinkRate01, 0,0,0,0,0,0,0,0,0,
			0,0, 'O' AS wStatus, '1000000001' AS wUpdBy, GETDATE() as wUpdDt,
			0 as wDrinkToCashRate, 0 as wDrinkPeriod, 'O' AS wDrinkStatus, '1000000001' as wUpdBy_Drink, GETDATE() as wUpdDt_Drink, sp.wYear+sp.wMonth as wEffectYearMth, '' AS wExpireYearMth, 0 as wDrinkToCashRate_Share, @pLineGrp AS wLineGrp,
			NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,
			@pCurrCode as wCurrCode, cp.wFxRate, 'HKD' AS wSettleCurrCode, NULL AS wRemark, @sCurrPlayType AS wPlayType,'',0,0
		FROM cteCurrencyPeriod cp
		LEFT JOIN mSettlePeriod sp ON sp.wCompNo = @pCompNo AND @sCurDateTime BETWEEN sp.wStartDateTime and sp.wEndDateTime
		--LEFT JOIN @sAffix aff ON 1=1
		--WHERE cp.wCurrCode = @pCurrCode and cp.wToCurrCode = 'HKD' and cp.wYearMth =''
		--SELECT * from mCurrencyPeriod where wCurrCode = 'HKD' and wToCurrCode = 'HKD'
	

		select @sCurrPlayType = min(wPlayType) from @sAffix where wPlayType > @sCurrPlayType
	END
		
	COMMIT
	RETURN 0
END TRY

BEGIN CATCH
	IF @@trancount <> 0
		ROLLBACK TRAN
		SELECT error_message()
	RETURN - 1
END CATCH

END



GO
