SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetCRMCommission]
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
	SELECT 		
		sis.wCompNo,

		wCommRateC10	= MAX(CASE WHEN  wRollTypeCode  = 'C' THEN wCommRate10 ELSE 0 END),
		wDrinkRateC10	= MAX(CASE WHEN  wRollTypeCode  = 'C' THEN wDrinkRate10 ELSE 0 END),
		wCommRateI10	= MAX(CASE WHEN  wRollTypeCode  = 'I' THEN wCommRate10 ELSE 0 END),
		wDrinkRateI10	= MAX(CASE WHEN  wRollTypeCode  = 'I' THEN wDrinkRate10 ELSE 0 END),
		wCommRateCI10	= MAX(CASE WHEN  wRollTypeCode  = 'CI' THEN wCommRate10 ELSE 0 END),
		wDrinkRateCI10	= MAX(CASE WHEN  wRollTypeCode  = 'CI' THEN wDrinkRate10 ELSE 0 END),
		wCommRateS10	= MAX(CASE WHEN  wRollTypeCode  = 'S' THEN wCommRate10 ELSE 0 END),
		wDrinkRateS10	= MAX(CASE WHEN  wRollTypeCode  = 'S' THEN wDrinkRate10 ELSE 0 END),

		wCommRateC09	= MAX(CASE WHEN  wRollTypeCode  = 'C' THEN wCommRate09 ELSE 0 END),
		wDrinkRateC09	= MAX(CASE WHEN  wRollTypeCode  = 'C' THEN wDrinkRate09 ELSE 0 END),
		wCommRateI09	= MAX(CASE WHEN  wRollTypeCode  = 'I' THEN wCommRate09 ELSE 0 END),
		wDrinkRateI09	= MAX(CASE WHEN  wRollTypeCode  = 'I' THEN wDrinkRate09 ELSE 0 END),
		wCommRateCI09	= MAX(CASE WHEN  wRollTypeCode  = 'CI' THEN wCommRate09 ELSE 0 END),
		wDrinkRateCI09	= MAX(CASE WHEN  wRollTypeCode  = 'CI' THEN wDrinkRate09 ELSE 0 END),
		wCommRateS09	= MAX(CASE WHEN  wRollTypeCode  = 'S' THEN wCommRate09 ELSE 0 END),
		wDrinkRateS09	= MAX(CASE WHEN  wRollTypeCode  = 'S' THEN wDrinkRate09 ELSE 0 END),

		wCommRateC08	= MAX(CASE WHEN  wRollTypeCode  = 'C' THEN wCommRate08 ELSE 0 END),
		wDrinkRateC08	= MAX(CASE WHEN  wRollTypeCode  = 'C' THEN wDrinkRate08 ELSE 0 END),
		wCommRateI08	= MAX(CASE WHEN  wRollTypeCode  = 'I' THEN wCommRate08 ELSE 0 END),
		wDrinkRateI08	= MAX(CASE WHEN  wRollTypeCode  = 'I' THEN wDrinkRate08 ELSE 0 END),
		wCommRateCI08	= MAX(CASE WHEN  wRollTypeCode  = 'CI' THEN wCommRate08 ELSE 0 END),
		wDrinkRateCI08	= MAX(CASE WHEN  wRollTypeCode  = 'CI' THEN wDrinkRate08 ELSE 0 END),
		wCommRateS08	= MAX(CASE WHEN  wRollTypeCode  = 'S' THEN wCommRate08 ELSE 0 END),
		wDrinkRateS08	= MAX(CASE WHEN  wRollTypeCode  = 'S' THEN wDrinkRate08 ELSE 0 END),

		wCommRateC07	= MAX(CASE WHEN  wRollTypeCode  = 'C' THEN wCommRate07 ELSE 0 END),
		wDrinkRateC07	= MAX(CASE WHEN  wRollTypeCode  = 'C' THEN wDrinkRate07 ELSE 0 END),
		wCommRateI07	= MAX(CASE WHEN  wRollTypeCode  = 'I' THEN wCommRate07 ELSE 0 END),
		wDrinkRateI07	= MAX(CASE WHEN  wRollTypeCode  = 'I' THEN wDrinkRate07 ELSE 0 END),
		wCommRateCI07	= MAX(CASE WHEN  wRollTypeCode  = 'CI' THEN wCommRate07 ELSE 0 END),
		wDrinkRateCI07	= MAX(CASE WHEN  wRollTypeCode  = 'CI' THEN wDrinkRate07 ELSE 0 END),
		wCommRateS07	= MAX(CASE WHEN  wRollTypeCode  = 'S' THEN wCommRate07 ELSE 0 END),
		wDrinkRateS07	= MAX(CASE WHEN  wRollTypeCode  = 'S' THEN wDrinkRate07 ELSE 0 END),
        
        wCommRateC06	= MAX(CASE WHEN  wRollTypeCode  = 'C' THEN wCommRate06 ELSE 0 END),
		wDrinkRateC06	= MAX(CASE WHEN  wRollTypeCode  = 'C' THEN wDrinkRate06 ELSE 0 END),
		wCommRateI06	= MAX(CASE WHEN  wRollTypeCode  = 'I' THEN wCommRate06 ELSE 0 END),
		wDrinkRateI06	= MAX(CASE WHEN  wRollTypeCode  = 'I' THEN wDrinkRate06 ELSE 0 END),
		wCommRateCI06	= MAX(CASE WHEN  wRollTypeCode  = 'CI' THEN wCommRate06 ELSE 0 END),
		wDrinkRateCI06	= MAX(CASE WHEN  wRollTypeCode  = 'CI' THEN wDrinkRate06 ELSE 0 END),
		wCommRateS06	= MAX(CASE WHEN  wRollTypeCode  = 'S' THEN wCommRate06 ELSE 0 END),
		wDrinkRateS06	= MAX(CASE WHEN  wRollTypeCode  = 'S' THEN wDrinkRate06 ELSE 0 END),
        
        wCommRateC05	= MAX(CASE WHEN  wRollTypeCode  = 'C' THEN wCommRate05 ELSE 0 END),
		wDrinkRateC05	= MAX(CASE WHEN  wRollTypeCode  = 'C' THEN wDrinkRate05 ELSE 0 END),
		wCommRateI05	= MAX(CASE WHEN  wRollTypeCode  = 'I' THEN wCommRate05 ELSE 0 END),
		wDrinkRateI05	= MAX(CASE WHEN  wRollTypeCode  = 'I' THEN wDrinkRate05 ELSE 0 END),
		wCommRateCI05	= MAX(CASE WHEN  wRollTypeCode  = 'CI' THEN wCommRate05 ELSE 0 END),
		wDrinkRateCI05	= MAX(CASE WHEN  wRollTypeCode  = 'CI' THEN wDrinkRate05 ELSE 0 END),
		wCommRateS05	= MAX(CASE WHEN  wRollTypeCode  = 'S' THEN wCommRate05 ELSE 0 END),
		wDrinkRateS05	= MAX(CASE WHEN  wRollTypeCode  = 'S' THEN wDrinkRate05 ELSE 0 END),
        
        wCommRateC04	= MAX(CASE WHEN  wRollTypeCode  = 'C' THEN wCommRate04 ELSE 0 END),
		wDrinkRateC04	= MAX(CASE WHEN  wRollTypeCode  = 'C' THEN wDrinkRate04 ELSE 0 END),
		wCommRateI04	= MAX(CASE WHEN  wRollTypeCode  = 'I' THEN wCommRate04 ELSE 0 END),
		wDrinkRateI04	= MAX(CASE WHEN  wRollTypeCode  = 'I' THEN wDrinkRate04 ELSE 0 END),
		wCommRateCI04	= MAX(CASE WHEN  wRollTypeCode  = 'CI' THEN wCommRate04 ELSE 0 END),
		wDrinkRateCI04	= MAX(CASE WHEN  wRollTypeCode  = 'CI' THEN wDrinkRate04 ELSE 0 END),
		wCommRateS04	= MAX(CASE WHEN  wRollTypeCode  = 'S' THEN wCommRate04 ELSE 0 END),
		wDrinkRateS04	= MAX(CASE WHEN  wRollTypeCode  = 'S' THEN wDrinkRate04 ELSE 0 END),
        
        wCommRateC03	= MAX(CASE WHEN  wRollTypeCode  = 'C' THEN wCommRate03 ELSE 0 END),
		wDrinkRateC03	= MAX(CASE WHEN  wRollTypeCode  = 'C' THEN wDrinkRate03 ELSE 0 END),
		wCommRateI03	= MAX(CASE WHEN  wRollTypeCode  = 'I' THEN wCommRate03 ELSE 0 END),
		wDrinkRateI03	= MAX(CASE WHEN  wRollTypeCode  = 'I' THEN wDrinkRate03 ELSE 0 END),
		wCommRateCI03	= MAX(CASE WHEN  wRollTypeCode  = 'CI' THEN wCommRate03 ELSE 0 END),
		wDrinkRateCI03	= MAX(CASE WHEN  wRollTypeCode  = 'CI' THEN wDrinkRate03 ELSE 0 END),
		wCommRateS03	= MAX(CASE WHEN  wRollTypeCode  = 'S' THEN wCommRate03 ELSE 0 END),
		wDrinkRateS03	= MAX(CASE WHEN  wRollTypeCode  = 'S' THEN wDrinkRate03 ELSE 0 END),
        
        wCommRateC02	= MAX(CASE WHEN  wRollTypeCode  = 'C' THEN wCommRate02 ELSE 0 END),
		wDrinkRateC02	= MAX(CASE WHEN  wRollTypeCode  = 'C' THEN wDrinkRate02 ELSE 0 END),
		wCommRateI02	= MAX(CASE WHEN  wRollTypeCode  = 'I' THEN wCommRate02 ELSE 0 END),
		wDrinkRateI02	= MAX(CASE WHEN  wRollTypeCode  = 'I' THEN wDrinkRate02 ELSE 0 END),
		wCommRateCI02	= MAX(CASE WHEN  wRollTypeCode  = 'CI' THEN wCommRate02 ELSE 0 END),
		wDrinkRateCI02	= MAX(CASE WHEN  wRollTypeCode  = 'CI' THEN wDrinkRate02 ELSE 0 END),
		wCommRateS02	= MAX(CASE WHEN  wRollTypeCode  = 'S' THEN wCommRate02 ELSE 0 END),
		wDrinkRateS02	= MAX(CASE WHEN  wRollTypeCode  = 'S' THEN wDrinkRate02 ELSE 0 END),
        
        wCommRateC01	= MAX(CASE WHEN  wRollTypeCode  = 'C' THEN wCommRate01 ELSE 0 END),
		wDrinkRateC01	= MAX(CASE WHEN  wRollTypeCode  = 'C' THEN wDrinkRate01 ELSE 0 END),
		wCommRateI01	= MAX(CASE WHEN  wRollTypeCode  = 'I' THEN wCommRate01 ELSE 0 END),
		wDrinkRateI01	= MAX(CASE WHEN  wRollTypeCode  = 'I' THEN wDrinkRate01 ELSE 0 END),
		wCommRateCI01	= MAX(CASE WHEN  wRollTypeCode  = 'CI' THEN wCommRate01 ELSE 0 END),
		wDrinkRateCI01	= MAX(CASE WHEN  wRollTypeCode  = 'CI' THEN wDrinkRate01 ELSE 0 END),
		wCommRateS01	= MAX(CASE WHEN  wRollTypeCode  = 'S' THEN wCommRate01 ELSE 0 END),
		wDrinkRateS01	= MAX(CASE WHEN  wRollTypeCode  = 'S' THEN wDrinkRate01 ELSE 0 END)
	FROM 
		dbo.eSettleItemSetV2 sis
    INNER JOIN
    	mCompany c ON sis.wCompNo = c.wCompNo
	WHERE 
		wAgentCodeIn = @pAgentCodeIn
	AND
		(wEffectYearMth <= @pYearMth AND (wExpireYearMth = '' OR wExpireYearMth <= @pYearMth))
	AND
		sis.wStatus = 'C'
    AND
    	c.wStatus = 'A'
	GROUP BY
       	sis.wCompNo

END




GO
