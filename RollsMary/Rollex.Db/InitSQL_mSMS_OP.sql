INSERT INTO [dbo].[mSMSLexL2]
           ([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,
			[wSMSLex2Id],[wPreCondition],[wIfCondition],[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,
			[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall],[wFinalTemplateFunctionCall])
     VALUES
           ('SMS_OPERATE_OPEN','GLOBAL', 5,'wDateChi1','DateTime.UtcNow.AddHours(8)',N'yyyy年MM月dd�?,
		   NULL,NULL,NULL,NULL,NULL,NULL,NULL,
		   NULL,NULL,NULL,NULL)
		   
		   
INSERT INTO [dbo].[mSMSLexL2]
           ([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,
			[wSMSLex2Id],[wPreCondition],[wIfCondition],[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,
			[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall],[wFinalTemplateFunctionCall])
     VALUES
           ('SMS_OPERATE_OPEN','GLOBAL', 5, 'wCapital','opstatus.wCapital',NULL,
		   NULL,NULL,NULL,NULL,NULL,NULL,NULL,
		   NULL,NULL,NULL,NULL)
		   
		   
		   		   