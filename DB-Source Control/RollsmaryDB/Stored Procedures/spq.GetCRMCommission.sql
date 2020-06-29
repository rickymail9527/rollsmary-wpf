SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCRMCommission]
(
	/*		
		exec spqGetCRMCommission '1000010016','201401'
		exec spqGetCRMCommission '1000015893','201301'
		exec spqGetCRMCommission '1000029859','201301'
		exec spqGetCRMCommission '1000041553','201406'
		;

		--2020-06-23 OP#29498 佣金設定優化 (跟貨幣), eSettleItemSet改爲eSettleItemSetV2,  去掉wChipCode，wPlayType這兩個Field
	*/
	@pAgentCodeIn AS VARCHAR(14),
	@pYearMth AS VARCHAR(6)
	

)
AS
BEGIN
	SET NOCOUNT ON;
	--佣金比例
	WITH cteAllSettleItemSet AS (
		 SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wCurrCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, 
				wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, 
				wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
				wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate, 
				wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, 
				wCommRate08, wCommRate09, wCommRate10, 
				wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
				wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
				wDrinkRate08, wDrinkRate09, wDrinkRate10, 
				wIntroDrinkRate01, wIntroDrinkRate02,
				wLineGrp, wStatus, wEffectYearMth, wExpireYearMth, wCageCodeIn
		 FROM dbo.eSettleItemSetV2 AS esis
		 UNION ALL
		 SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wCurrCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, 
				wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, 
				wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
				wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate, 
				wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, 
				wCommRate08, wCommRate09, wCommRate10, 
				wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
				wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
				wDrinkRate08, wDrinkRate09, wDrinkRate10, 
				wIntroDrinkRate01, wIntroDrinkRate02,
				wLineGrp, wStatus, wEffectYearMth, wExpireYearMth, wCageCodeIn
		 FROM arch.vwSettleItemSetV2 AS vsis
	)
	SELECT 		
		sis.wCompNo,

		wCommRateC10	= MAX(CASE WHEN  sis.wRollTypeCode  = 'C' THEN sis.wCommRate10 ELSE 0 END),
		wDrinkRateC10	= MAX(CASE WHEN  sis.wRollTypeCode  = 'C' THEN sis.wDrinkRate10 ELSE 0 END),
		wCommRateI10	= MAX(CASE WHEN  sis.wRollTypeCode  = 'I' THEN sis.wCommRate10 ELSE 0 END),
		wDrinkRateI10	= MAX(CASE WHEN  sis.wRollTypeCode  = 'I' THEN sis.wDrinkRate10 ELSE 0 END),
		wCommRateCI10	= MAX(CASE WHEN  sis.wRollTypeCode  = 'CI' THEN sis.wCommRate10 ELSE 0 END),
		wDrinkRateCI10	= MAX(CASE WHEN  sis.wRollTypeCode  = 'CI' THEN sis.wDrinkRate10 ELSE 0 END),
		wCommRateS10	= MAX(CASE WHEN  sis.wRollTypeCode  = 'S' THEN sis.wCommRate10 ELSE 0 END),
		wDrinkRateS10	= MAX(CASE WHEN  sis.wRollTypeCode  = 'S' THEN sis.wDrinkRate10 ELSE 0 END),

		wCommRateC09	= MAX(CASE WHEN  sis.wRollTypeCode  = 'C' THEN sis.wCommRate09 ELSE 0 END),
		wDrinkRateC09	= MAX(CASE WHEN  sis.wRollTypeCode  = 'C' THEN sis.wDrinkRate09 ELSE 0 END),
		wCommRateI09	= MAX(CASE WHEN  sis.wRollTypeCode  = 'I' THEN sis.wCommRate09 ELSE 0 END),
		wDrinkRateI09	= MAX(CASE WHEN  sis.wRollTypeCode  = 'I' THEN sis.wDrinkRate09 ELSE 0 END),
		wCommRateCI09	= MAX(CASE WHEN  sis.wRollTypeCode  = 'CI' THEN sis.wCommRate09 ELSE 0 END),
		wDrinkRateCI09	= MAX(CASE WHEN  sis.wRollTypeCode  = 'CI' THEN sis.wDrinkRate09 ELSE 0 END),
		wCommRateS09	= MAX(CASE WHEN  sis.wRollTypeCode  = 'S' THEN sis.wCommRate09 ELSE 0 END),
		wDrinkRateS09	= MAX(CASE WHEN  sis.wRollTypeCode  = 'S' THEN sis.wDrinkRate09 ELSE 0 END),

		wCommRateC08	= MAX(CASE WHEN  sis.wRollTypeCode  = 'C' THEN sis.wCommRate08 ELSE 0 END),
		wDrinkRateC08	= MAX(CASE WHEN  sis.wRollTypeCode  = 'C' THEN sis.wDrinkRate08 ELSE 0 END),
		wCommRateI08	= MAX(CASE WHEN  sis.wRollTypeCode  = 'I' THEN sis.wCommRate08 ELSE 0 END),
		wDrinkRateI08	= MAX(CASE WHEN  sis.wRollTypeCode  = 'I' THEN sis.wDrinkRate08 ELSE 0 END),
		wCommRateCI08	= MAX(CASE WHEN  sis.wRollTypeCode  = 'CI' THEN sis.wCommRate08 ELSE 0 END),
		wDrinkRateCI08	= MAX(CASE WHEN  sis.wRollTypeCode  = 'CI' THEN sis.wDrinkRate08 ELSE 0 END),
		wCommRateS08	= MAX(CASE WHEN  sis.wRollTypeCode  = 'S' THEN sis.wCommRate08 ELSE 0 END),
		wDrinkRateS08	= MAX(CASE WHEN  sis.wRollTypeCode  = 'S' THEN sis.wDrinkRate08 ELSE 0 END),

		wCommRateC07	= MAX(CASE WHEN  sis.wRollTypeCode  = 'C' THEN sis.wCommRate07 ELSE 0 END),
		wDrinkRateC07	= MAX(CASE WHEN  sis.wRollTypeCode  = 'C' THEN sis.wDrinkRate07 ELSE 0 END),
		wCommRateI07	= MAX(CASE WHEN  sis.wRollTypeCode  = 'I' THEN sis.wCommRate07 ELSE 0 END),
		wDrinkRateI07	= MAX(CASE WHEN  sis.wRollTypeCode  = 'I' THEN sis.wDrinkRate07 ELSE 0 END),
		wCommRateCI07	= MAX(CASE WHEN  sis.wRollTypeCode  = 'CI' THEN sis.wCommRate07 ELSE 0 END),
		wDrinkRateCI07	= MAX(CASE WHEN  sis.wRollTypeCode  = 'CI' THEN sis.wDrinkRate07 ELSE 0 END),
		wCommRateS07	= MAX(CASE WHEN  sis.wRollTypeCode  = 'S' THEN sis.wCommRate07 ELSE 0 END),
		wDrinkRateS07	= MAX(CASE WHEN  sis.wRollTypeCode  = 'S' THEN sis.wDrinkRate07 ELSE 0 END),
        
        wCommRateC06	= MAX(CASE WHEN  sis.wRollTypeCode  = 'C' THEN sis.wCommRate06 ELSE 0 END),
		wDrinkRateC06	= MAX(CASE WHEN  sis.wRollTypeCode  = 'C' THEN sis.wDrinkRate06 ELSE 0 END),
		wCommRateI06	= MAX(CASE WHEN  sis.wRollTypeCode  = 'I' THEN sis.wCommRate06 ELSE 0 END),
		wDrinkRateI06	= MAX(CASE WHEN  sis.wRollTypeCode  = 'I' THEN sis.wDrinkRate06 ELSE 0 END),
		wCommRateCI06	= MAX(CASE WHEN  sis.wRollTypeCode  = 'CI' THEN sis.wCommRate06 ELSE 0 END),
		wDrinkRateCI06	= MAX(CASE WHEN  sis.wRollTypeCode  = 'CI' THEN sis.wDrinkRate06 ELSE 0 END),
		wCommRateS06	= MAX(CASE WHEN  sis.wRollTypeCode  = 'S' THEN sis.wCommRate06 ELSE 0 END),
		wDrinkRateS06	= MAX(CASE WHEN  sis.wRollTypeCode  = 'S' THEN sis.wDrinkRate06 ELSE 0 END),
        
        wCommRateC05	= MAX(CASE WHEN  sis.wRollTypeCode  = 'C' THEN sis.wCommRate05 ELSE 0 END),
		wDrinkRateC05	= MAX(CASE WHEN  sis.wRollTypeCode  = 'C' THEN sis.wDrinkRate05 ELSE 0 END),
		wCommRateI05	= MAX(CASE WHEN  sis.wRollTypeCode  = 'I' THEN sis.wCommRate05 ELSE 0 END),
		wDrinkRateI05	= MAX(CASE WHEN  sis.wRollTypeCode  = 'I' THEN sis.wDrinkRate05 ELSE 0 END),
		wCommRateCI05	= MAX(CASE WHEN  sis.wRollTypeCode  = 'CI' THEN sis.wCommRate05 ELSE 0 END),
		wDrinkRateCI05	= MAX(CASE WHEN  sis.wRollTypeCode  = 'CI' THEN sis.wDrinkRate05 ELSE 0 END),
		wCommRateS05	= MAX(CASE WHEN  sis.wRollTypeCode  = 'S' THEN sis.wCommRate05 ELSE 0 END),
		wDrinkRateS05	= MAX(CASE WHEN  sis.wRollTypeCode  = 'S' THEN sis.wDrinkRate05 ELSE 0 END),
        
        wCommRateC04	= MAX(CASE WHEN  sis.wRollTypeCode  = 'C' THEN sis.wCommRate04 ELSE 0 END),
		wDrinkRateC04	= MAX(CASE WHEN  sis.wRollTypeCode  = 'C' THEN sis.wDrinkRate04 ELSE 0 END),
		wCommRateI04	= MAX(CASE WHEN  sis.wRollTypeCode  = 'I' THEN sis.wCommRate04 ELSE 0 END),
		wDrinkRateI04	= MAX(CASE WHEN  sis.wRollTypeCode  = 'I' THEN sis.wDrinkRate04 ELSE 0 END),
		wCommRateCI04	= MAX(CASE WHEN  sis.wRollTypeCode  = 'CI' THEN sis.wCommRate04 ELSE 0 END),
		wDrinkRateCI04	= MAX(CASE WHEN  sis.wRollTypeCode  = 'CI' THEN sis.wDrinkRate04 ELSE 0 END),
		wCommRateS04	= MAX(CASE WHEN  sis.wRollTypeCode  = 'S' THEN sis.wCommRate04 ELSE 0 END),
		wDrinkRateS04	= MAX(CASE WHEN  sis.wRollTypeCode  = 'S' THEN sis.wDrinkRate04 ELSE 0 END),
        
        wCommRateC03	= MAX(CASE WHEN  sis.wRollTypeCode  = 'C' THEN sis.wCommRate03 ELSE 0 END),
		wDrinkRateC03	= MAX(CASE WHEN  sis.wRollTypeCode  = 'C' THEN sis.wDrinkRate03 ELSE 0 END),
		wCommRateI03	= MAX(CASE WHEN  sis.wRollTypeCode  = 'I' THEN sis.wCommRate03 ELSE 0 END),
		wDrinkRateI03	= MAX(CASE WHEN  sis.wRollTypeCode  = 'I' THEN sis.wDrinkRate03 ELSE 0 END),
		wCommRateCI03	= MAX(CASE WHEN  sis.wRollTypeCode  = 'CI' THEN sis.wCommRate03 ELSE 0 END),
		wDrinkRateCI03	= MAX(CASE WHEN  sis.wRollTypeCode  = 'CI' THEN sis.wDrinkRate03 ELSE 0 END),
		wCommRateS03	= MAX(CASE WHEN  sis.wRollTypeCode  = 'S' THEN sis.wCommRate03 ELSE 0 END),
		wDrinkRateS03	= MAX(CASE WHEN  sis.wRollTypeCode  = 'S' THEN sis.wDrinkRate03 ELSE 0 END),
        
        wCommRateC02	= MAX(CASE WHEN  sis.wRollTypeCode  = 'C' THEN sis.wCommRate02 ELSE 0 END),
		wDrinkRateC02	= MAX(CASE WHEN  sis.wRollTypeCode  = 'C' THEN sis.wDrinkRate02 ELSE 0 END),
		wCommRateI02	= MAX(CASE WHEN  sis.wRollTypeCode  = 'I' THEN sis.wCommRate02 ELSE 0 END),
		wDrinkRateI02	= MAX(CASE WHEN  sis.wRollTypeCode  = 'I' THEN sis.wDrinkRate02 ELSE 0 END),
		wCommRateCI02	= MAX(CASE WHEN  sis.wRollTypeCode  = 'CI' THEN sis.wCommRate02 ELSE 0 END),
		wDrinkRateCI02	= MAX(CASE WHEN  sis.wRollTypeCode  = 'CI' THEN sis.wDrinkRate02 ELSE 0 END),
		wCommRateS02	= MAX(CASE WHEN  sis.wRollTypeCode  = 'S' THEN sis.wCommRate02 ELSE 0 END),
		wDrinkRateS02	= MAX(CASE WHEN  sis.wRollTypeCode  = 'S' THEN sis.wDrinkRate02 ELSE 0 END),
        
        wCommRateC01	= MAX(CASE WHEN  sis.wRollTypeCode  = 'C' THEN sis.wCommRate01 ELSE 0 END),
		wDrinkRateC01	= MAX(CASE WHEN  sis.wRollTypeCode  = 'C' THEN sis.wDrinkRate01 ELSE 0 END),
		wCommRateI01	= MAX(CASE WHEN  sis.wRollTypeCode  = 'I' THEN sis.wCommRate01 ELSE 0 END),
		wDrinkRateI01	= MAX(CASE WHEN  sis.wRollTypeCode  = 'I' THEN sis.wDrinkRate01 ELSE 0 END),
		wCommRateCI01	= MAX(CASE WHEN  sis.wRollTypeCode  = 'CI' THEN sis.wCommRate01 ELSE 0 END),
		wDrinkRateCI01	= MAX(CASE WHEN  sis.wRollTypeCode  = 'CI' THEN sis.wDrinkRate01 ELSE 0 END),
		wCommRateS01	= MAX(CASE WHEN  sis.wRollTypeCode  = 'S' THEN sis.wCommRate01 ELSE 0 END),
		wDrinkRateS01	= MAX(CASE WHEN  sis.wRollTypeCode  = 'S' THEN sis.wDrinkRate01 ELSE 0 END)
	FROM 
		cteAllSettleItemSet sis
    INNER JOIN
    	dbo.mCompany c ON sis.wCompNo = c.wCompNo
	WHERE 
		sis.wAgentCodeIn = @pAgentCodeIn
	AND
		(sis.wEffectYearMth <= @pYearMth AND (sis.wExpireYearMth = '' OR sis.wExpireYearMth <= @pYearMth))
	AND
		sis.wStatus = 'C'
    AND
    	c.wStatus = 'A'
	GROUP BY
       	sis.wCompNo

END


GO
