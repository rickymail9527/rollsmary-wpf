SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleItemSet_Agent]
(
	--2020-06-23 OP#29498 佣金設定優化 (跟貨幣), eSettleItemSet改爲eSettleItemSetV2,  去掉wChipCode，wPlayType這兩個Field
	@pAgentCode		NVARCHAR(20),
	@pYearMth		varchar(6)
)
AS
BEGIN
	DECLARE @sAgentCodeIn varchar(14) = '';

	SELECT TOP 1 @sAgentCodeIn = wAgentCodeIn FROM dbo.mAgent WHERE (wAgentCode = @pAgentCode OR wAgentCode_Old = @pAgentCode) AND wType = 'AGENT' AND wStatus IN ('A','I');

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleItemSet VARCHAR(1);

		SET @sTable = 'eSettleItemSetV2';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSettleItemSet OUTPUT;	--varchar(1)

	;WITH cteAllSettleItemSet AS (
	   SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04
		,wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate
		,wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02
		,wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01
		,wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share
		,wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, wCurrCode
		,wFxRate, wSettleCurrCode, wRemark
	   FROM dbo.eSettleItemSetV2 AS esis

	   UNION ALL
	   
	   SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04
		,wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate
		,wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02
		,wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01
		,wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share
		,wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, wCurrCode
		,wFxRate, wSettleCurrCode, wRemark
	   FROM arch.vwSettleItemSetV2 AS vsis WHERE @sUseArchSettleItemSet = 'Y'
	)
     SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04
		,wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate
		,wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02
		,wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01
		,wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share
		,wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, wCurrCode
		,wFxRate, wSettleCurrCode, wRemark
		FROM cteAllSettleItemSet	
		WHERE wAgentCodeIn = @sAgentCodeIn AND wStatus = 'C' AND (wEffectYearMth <= @pYearMth And (wExpireYearMth = '' OR wExpireYearMth >= @pYearMth));
END

GO
