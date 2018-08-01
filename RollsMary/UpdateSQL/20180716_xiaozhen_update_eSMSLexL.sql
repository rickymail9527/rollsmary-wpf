USE [RollsMary]
GO

BEGIN
    -- 更新SMS模板
    UPDATE dbo.mSMSLexL1 SET wTemplateValue = N'<w2HeaderTitle>\r\n預訂編號：<wRefNo>\r\n<wServiceCounterName><w2ExpTitle><w2RoomNo>\r\n消費日期：<wExpDtStr>\r\n總金額：<wCurrcode><wTotalAmt>\r\n如需查詢，請致電<wServiceCounterTel>，謝謝！\r\n負責員工：<wReqByName>' WHERE wTemplateType = 'SMS_CRM_ADDITIONALEXPENSESBOOKING'
  -- 增加房號相關記錄
    INSERT INTO [dbo].[mSMSLexL2]([wSMSLex2Id], [wTemplateType], [wLang], [wRecipientType], [wTemplateName], [wPreCondition], [wIfCondition], [wIfTrueTemplateValue], [wIfFalseTemplateValue], [wL2FunctionCall], [wL3FormatCode], [wPostPrependText], [wPostAppendText], [wRemarks], [wIfTrueTemplateFunctionCall], [wIfFalseTemplateFunctionCall], [wFinalTemplateFunctionCall]) 
    VALUES (0, 'SMS_CRM_ADDITIONALEXPENSESBOOKING', 'zh-TW', 6, 'wRoomBookingRid', NULL, NULL, NULL, NULL, N'SMS.wRoomBookingRid', NULL, NULL, NULL, NULL, NULL, NULL,NULL);
    INSERT INTO [dbo].[mSMSLexL2]([wSMSLex2Id], [wTemplateType], [wLang], [wRecipientType], [wTemplateName], [wPreCondition], [wIfCondition], [wIfTrueTemplateValue], [wIfFalseTemplateValue], [wL2FunctionCall], [wL3FormatCode], [wPostPrependText], [wPostAppendText], [wRemarks], [wIfTrueTemplateFunctionCall], [wIfFalseTemplateFunctionCall], [wFinalTemplateFunctionCall]) 
    VALUES (0, 'SMS_CRM_ADDITIONALEXPENSESBOOKING', 'zh-TW', 6, 'wRoomNo', NULL, NULL, NULL, NULL, N'SMS.wRoomNo', NULL, NULL, NULL, NULL, NULL, NULL,NULL);
    INSERT INTO [dbo].[mSMSLexL2]([wSMSLex2Id], [wTemplateType], [wLang], [wRecipientType], [wTemplateName], [wPreCondition], [wIfCondition], [wIfTrueTemplateValue], [wIfFalseTemplateValue], [wL2FunctionCall], [wL3FormatCode], [wPostPrependText], [wPostAppendText], [wRemarks], [wIfTrueTemplateFunctionCall], [wIfFalseTemplateFunctionCall], [wFinalTemplateFunctionCall]) 
    VALUES (0, 'SMS_CRM_ADDITIONALEXPENSESBOOKING', 'zh-TW', 6, 'w2RoomNo', NULL, N'SMS.wRoomBookingRid>0', N'\r\n房號：<wRoomNo>', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL,NULL);
   
     -- 更新SMS模板
    UPDATE dbo.mSMSLexL1 SET wTemplateValue = N'<w2HeaderTitle>\r\n預訂編號：<wRefNo>\r\n<wServiceCounterName><w2ExpTitle><w2RoomNo>\r\n消費日期：<wExpDtStr>\r\n總金額：<wCurrcode><wTotalAmt>\r\n如需查詢，請致電<wServiceCounterTel>，謝謝！\r\n負責員工：<wReqByName>' WHERE wTemplateType = 'SMS_CRM_ADDITIONALEXPENSESBOOKING_REFUND'
  -- 增加房號相關記錄
    INSERT INTO [dbo].[mSMSLexL2]([wSMSLex2Id], [wTemplateType], [wLang], [wRecipientType], [wTemplateName], [wPreCondition], [wIfCondition], [wIfTrueTemplateValue], [wIfFalseTemplateValue], [wL2FunctionCall], [wL3FormatCode], [wPostPrependText], [wPostAppendText], [wRemarks], [wIfTrueTemplateFunctionCall], [wIfFalseTemplateFunctionCall], [wFinalTemplateFunctionCall]) 
    VALUES (0, 'SMS_CRM_ADDITIONALEXPENSESBOOKING_REFUND', 'zh-TW', 6, 'wRoomBookingRid', NULL, NULL, NULL, NULL, N'SMS.wRoomBookingRid', NULL, NULL, NULL, NULL, NULL, NULL,NULL);
    INSERT INTO [dbo].[mSMSLexL2]([wSMSLex2Id], [wTemplateType], [wLang], [wRecipientType], [wTemplateName], [wPreCondition], [wIfCondition], [wIfTrueTemplateValue], [wIfFalseTemplateValue], [wL2FunctionCall], [wL3FormatCode], [wPostPrependText], [wPostAppendText], [wRemarks], [wIfTrueTemplateFunctionCall], [wIfFalseTemplateFunctionCall], [wFinalTemplateFunctionCall]) 
    VALUES (0, 'SMS_CRM_ADDITIONALEXPENSESBOOKING_REFUND', 'zh-TW', 6, 'wRoomNo', NULL, NULL, NULL, NULL, N'SMS.wRoomNo', NULL, NULL, NULL, NULL, NULL, NULL,NULL);
    INSERT INTO [dbo].[mSMSLexL2]([wSMSLex2Id], [wTemplateType], [wLang], [wRecipientType], [wTemplateName], [wPreCondition], [wIfCondition], [wIfTrueTemplateValue], [wIfFalseTemplateValue], [wL2FunctionCall], [wL3FormatCode], [wPostPrependText], [wPostAppendText], [wRemarks], [wIfTrueTemplateFunctionCall], [wIfFalseTemplateFunctionCall], [wFinalTemplateFunctionCall]) 
    VALUES (0, 'SMS_CRM_ADDITIONALEXPENSESBOOKING_REFUND', 'zh-TW', 6, 'w2RoomNo', NULL, N'SMS.wRoomBookingRid>0', N'\r\n房號：<wRoomNo>', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL,NULL);
END;