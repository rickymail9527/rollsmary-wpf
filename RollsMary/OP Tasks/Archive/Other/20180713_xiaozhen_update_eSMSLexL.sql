USE [RollsMary]
GO
-- 船票
BEGIN
    -- 更新SMS模板
    UPDATE dbo.mSMSLexL1 SET wTemplateValue = N'<w2CoordinatorName>\r\n[船票]\r\n<w2RefNoName>：<wRefNo>\r\n<wServiceCounterName><wTicketTypeInfo>\r\n艙等：<wClass><w2PassengerName>\r\n總金額：<wCurrCode><wTotalAmt>\r\n如需查詢，請致電<wServiceCounterTel>，謝謝！\r\n負責員工：<wReqByName><w2URLAddress>' WHERE wTemplateType = 'SMS_CRM_FERRYBOOKING'
  -- 增加編號名稱
   INSERT INTO [dbo].[mSMSLexL2]([wSMSLex2Id], [wTemplateType], [wLang], [wRecipientType], [wTemplateName], [wPreCondition], [wIfCondition], [wIfTrueTemplateValue], [wIfFalseTemplateValue], [wL2FunctionCall], [wL3FormatCode], [wPostPrependText], [wPostAppendText], [wRemarks], [wIfTrueTemplateFunctionCall], [wIfFalseTemplateFunctionCall], [wFinalTemplateFunctionCall]) 
    VALUES (0, 'SMS_CRM_FERRYBOOKING', 'zh-TW', 6, 'w2RefNoName', N'', N'!string.IsNullOrEmpty(SMS.wURLAddress)', N'預訂編號', N'取票密碼', NULL, NULL, NULL, NULL, NULL, NULL, NULL,NULL);
   
   
END;