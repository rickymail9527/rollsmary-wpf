 IF (SELECT COUNT(1) FROM [RollsMary].[dbo].[mSMSLexL2] WHERE wTemplateType='SMS_ROLLTRAN_EXPIRED_HOLD' AND wTemplateName='w2IsCashCustomer')=0
  BEGIN  
  INSERT INTO [dbo].[mSMSLexL2]
  (
      [wSMSLex2Id],
      [wTemplateType],
      [wLang],
      [wRecipientType],
      [wTemplateName],
      [wPreCondition],
      [wIfCondition],
      [wIfTrueTemplateValue],
      [wIfFalseTemplateValue],
      [wL2FunctionCall],
      [wL3FormatCode],
      [wPostPrependText],
      [wPostAppendText],
      [wRemarks],
      [wIfTrueTemplateFunctionCall],
      [wIfFalseTemplateFunctionCall],
      [wFinalTemplateFunctionCall]
  )
  VALUES
  (   NULL,   -- wSMSLex2Id - int
      'SMS_ROLLTRAN_EXPIRED_HOLD',  -- wTemplateType - varchar(50)
      'zh-TW',  -- wLang - varchar(10)
      5,   -- wRecipientType - int
      'w2IsCashCustomer',  -- wTemplateName - varchar(50)
      N'', -- wPreCondition - nvarchar(1000)
      N'HOLD.wRollTranDtlCount>0', -- wIfCondition - nvarchar(1000)
      N'[現金客]\r\n', -- wIfTrueTemplateValue - nvarchar(1000)
      N'', -- wIfFalseTemplateValue - nvarchar(1000)
      N'', -- wL2FunctionCall - nvarchar(500)
      NULL, -- wL3FormatCode - nvarchar(100)
      NULL, -- wPostPrependText - nvarchar(50)
      NULL, -- wPostAppendText - nvarchar(50)
      NULL, -- wRemarks - nvarchar(200)
      NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
      NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
      NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
      )
  END

  