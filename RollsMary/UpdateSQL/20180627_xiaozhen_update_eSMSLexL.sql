USE RollsMary
GO
-- 餐廳
BEGIN
   -- 增加貨幣
    INSERT INTO [dbo].[mSMSLexL2]([wSMSLex2Id], [wTemplateType], [wLang], [wRecipientType], [wTemplateName], [wPreCondition], [wIfCondition], [wIfTrueTemplateValue], [wIfFalseTemplateValue], [wL2FunctionCall], [wL3FormatCode], [wPostPrependText], [wPostAppendText], [wRemarks], [wIfTrueTemplateFunctionCall], [wIfFalseTemplateFunctionCall], [wFinalTemplateFunctionCall]) 
    VALUES (0, 'SMS_CRM_RESTAURANTBOOKING', 'zh-TW', 6, 'wCurrCode', NULL, NULL, NULL, NULL, N'SMS.wCurrCode', NULL, NULL, NULL, NULL, NULL, NULL, NULL);

    --修改
    UPDATE RollsMary.dbo.mSMSLexL2 SET wIfTrueTemplateValue=N'\r\n設有最低消費：<wCurrCode><wMinCharge>' WHERE wTemplateType = 'SMS_CRM_RESTAURANTBOOKING' AND wTemplateName='w2MinCharge'
   
END;