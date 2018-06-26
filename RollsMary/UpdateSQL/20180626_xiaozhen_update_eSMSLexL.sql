USE [RollsMary]
GO
-- 船票
BEGIN
    -- 更新SMS模板
    UPDATE dbo.mSMSLexL1 SET wTemplateValue = N'<w2CoordinatorName>\r\n[船票]\r\n取票密碼：<wRefNo>\r\n<wServiceCounterName><wTicketTypeInfo>\r\n艙等：<wClass><w2PassengerName>\r\n總金額：<wCurrCode><wTotalAmt>\r\n如需查詢，請致電<wServiceCounterTel>，謝謝！\r\n負責員工：<wReqByName><w2URLAddress>' WHERE wTemplateType = 'SMS_CRM_FERRYBOOKING'
  -- 增加URL類型、URL地址
    INSERT INTO [dbo].[mSMSLexL2]([wSMSLex2Id], [wTemplateType], [wLang], [wRecipientType], [wTemplateName], [wPreCondition], [wIfCondition], [wIfTrueTemplateValue], [wIfFalseTemplateValue], [wL2FunctionCall], [wL3FormatCode], [wPostPrependText], [wPostAppendText], [wRemarks], [wIfTrueTemplateFunctionCall], [wIfFalseTemplateFunctionCall], [wFinalTemplateFunctionCall]) 
    VALUES (0, 'SMS_CRM_FERRYBOOKING', 'zh-TW', 6, 'wURLType', NULL, NULL, NULL, NULL, N'SMS.wURLType', NULL, NULL, NULL, NULL, NULL, NULL, NULL);
    INSERT INTO [dbo].[mSMSLexL2]([wSMSLex2Id], [wTemplateType], [wLang], [wRecipientType], [wTemplateName], [wPreCondition], [wIfCondition], [wIfTrueTemplateValue], [wIfFalseTemplateValue], [wL2FunctionCall], [wL3FormatCode], [wPostPrependText], [wPostAppendText], [wRemarks], [wIfTrueTemplateFunctionCall], [wIfFalseTemplateFunctionCall], [wFinalTemplateFunctionCall]) 
    VALUES (0, 'SMS_CRM_FERRYBOOKING', 'zh-TW', 6, 'wURLAddress', NULL, NULL, NULL, NULL, N'SMS.wURLAddress', NULL, NULL, NULL, NULL, NULL, NULL, NULL);
    INSERT INTO [dbo].[mSMSLexL2]([wSMSLex2Id], [wTemplateType], [wLang], [wRecipientType], [wTemplateName], [wPreCondition], [wIfCondition], [wIfTrueTemplateValue], [wIfFalseTemplateValue], [wL2FunctionCall], [wL3FormatCode], [wPostPrependText], [wPostAppendText], [wRemarks], [wIfTrueTemplateFunctionCall], [wIfFalseTemplateFunctionCall], [wFinalTemplateFunctionCall]) 
    VALUES (0, 'SMS_CRM_FERRYBOOKING', 'zh-TW', 6, 'w2URLAddress', N'!string.IsNullOrEmpty(SMS.wURLAddress)', N'(SMS.wURLType == "QRCODE")', N'\r\n\r\n請點擊以下網址取得二維碼登船：\r\n<wURLAddress>', N'\r\n\r\n請點擊以下網址取得確認信換船票：\r\n<wURLAddress>', NULL, NULL, NULL, NULL, NULL, NULL, NULL,NULL);
   

 -- 更新SMS模板
    UPDATE dbo.mSMSLexL1 SET wTemplateValue = N'<w2CoordinatorName>\r\n[船票退票]\r\n取票密碼：<wRefNo>\r\n<wServiceCounterName><wTicketTypeInfo>\r\n艙等：<wClass><w2PassengerName>\r\n退回總金額：<wCurrCode><wTotalAmt>\r\n如需查詢，請致電<wServiceCounterTel>，謝謝！\r\n負責員工：<wReqByName><w2URLAddress>' WHERE wTemplateType = 'SMS_CRM_FERRYBOOKING_CANCEL'
   -- 增加URL類型、URL地址
    INSERT INTO [dbo].[mSMSLexL2]([wSMSLex2Id], [wTemplateType], [wLang], [wRecipientType], [wTemplateName], [wPreCondition], [wIfCondition], [wIfTrueTemplateValue], [wIfFalseTemplateValue], [wL2FunctionCall], [wL3FormatCode], [wPostPrependText], [wPostAppendText], [wRemarks], [wIfTrueTemplateFunctionCall], [wIfFalseTemplateFunctionCall], [wFinalTemplateFunctionCall]) 
    VALUES (0, 'SMS_CRM_FERRYBOOKING_CANCEL', 'zh-TW', 6, 'wURLType', NULL, NULL, NULL, NULL, N'SMS.wURLType', NULL, NULL, NULL, NULL, NULL, NULL, NULL);
    INSERT INTO [dbo].[mSMSLexL2]([wSMSLex2Id], [wTemplateType], [wLang], [wRecipientType], [wTemplateName], [wPreCondition], [wIfCondition], [wIfTrueTemplateValue], [wIfFalseTemplateValue], [wL2FunctionCall], [wL3FormatCode], [wPostPrependText], [wPostAppendText], [wRemarks], [wIfTrueTemplateFunctionCall], [wIfFalseTemplateFunctionCall], [wFinalTemplateFunctionCall]) 
    VALUES (0, 'SMS_CRM_FERRYBOOKING_CANCEL', 'zh-TW', 6, 'wURLAddress', NULL, NULL, NULL, NULL, N'SMS.wURLAddress', NULL, NULL, NULL, NULL, NULL, NULL, NULL);
    INSERT INTO [dbo].[mSMSLexL2]([wSMSLex2Id], [wTemplateType], [wLang], [wRecipientType], [wTemplateName], [wPreCondition], [wIfCondition], [wIfTrueTemplateValue], [wIfFalseTemplateValue], [wL2FunctionCall], [wL3FormatCode], [wPostPrependText], [wPostAppendText], [wRemarks], [wIfTrueTemplateFunctionCall], [wIfFalseTemplateFunctionCall], [wFinalTemplateFunctionCall]) 
    VALUES (0, 'SMS_CRM_FERRYBOOKING_CANCEL', 'zh-TW', 6, 'w2URLAddress', N'!string.IsNullOrEmpty(SMS.wURLAddress)', N'(SMS.wURLType == "QRCODE")', N'\r\n\r\n請點擊以下網址取得二維碼登船：\r\n<wURLAddress>', N'\r\n\r\n請點擊以下網址取得確認信換船票：\r\n<wURLAddress>', NULL, NULL, NULL, NULL, NULL, NULL, NULL,NULL);
   
END;