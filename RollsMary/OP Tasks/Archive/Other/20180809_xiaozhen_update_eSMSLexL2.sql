USE [RollsMary]
GO

BEGIN
   
  -- 增加其他消費的狀態
    INSERT INTO [dbo].[mSMSLexL2]([wSMSLex2Id], [wTemplateType], [wLang], [wRecipientType], [wTemplateName], [wPreCondition], [wIfCondition], [wIfTrueTemplateValue], [wIfFalseTemplateValue], [wL2FunctionCall], [wL3FormatCode], [wPostPrependText], [wPostAppendText], [wRemarks], [wIfTrueTemplateFunctionCall], [wIfFalseTemplateFunctionCall], [wFinalTemplateFunctionCall]) 
    VALUES (0, 'SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY', 'zh-TW', 6, 'wAdditionExpBookingStatus', NULL, NULL, NULL, NULL, N'SMS.wAdditionExpBookingStatus', NULL, NULL, NULL, NULL, NULL, NULL,NULL);
 
  -- 更新是否顯示“新增手續費總值”
   UPDATE dbo.mSMSLexL2 SET wIfCondition = N'(SMS.wChargeAmount) >0 && (SMS.wAdditionExpBookingStatus)=="C"' WHERE wTemplateType='SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY' AND wTemplateName='w2ChargeAmount'
  
  END;