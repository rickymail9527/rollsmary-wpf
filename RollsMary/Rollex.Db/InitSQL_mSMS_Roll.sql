/********* SMS_ROLLDAILY ************************************************/
--SMS_ROLLDAILY
--L1
INSERT INTO [dbo].[mSMSLexL1] ([wSMSLex1Id],[wTemplateType],[wLang] ,[wRecipientType] ,[wTemplateDesc] ,[wTemplateValue])
	VALUES(NULL, 'SMS_ROLLDAILY', 'zh-TW', 2, N'轉碼按場日結 - 戶主 - 繁體中文',N'<wtxtRollingTitle>:<wtxtUp><wCreateDate><wtxtAgent><wAgentCode>
<wClientCompRolling>
<wClientCurrRolling>
<wtxtDailyTotal>:<wDailyTotalStr>
<wtxtMthlyTotal>:<wMthlyTotalStr>
<wtxtSmsRemark>');

--L2
INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
    VALUES('SMS_ROLLDAILY','zh-TW',2,'wAgentCode','Rolling.wAgentCode',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL, NULL,NULL,NULL,NULL);

INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
    VALUES('SMS_ROLLDAILY','zh-TW',2,'wCreateDate','Rolling.wCreateDate',N'MM月dd日，早上 8 時，',NULL,NULL,NULL,NULL,NULL,NULL,NULL, NULL,NULL,NULL,NULL);

INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
    VALUES('SMS_ROLLDAILY','zh-TW',2,'wClientCompRolling','Rolling.wClientCompRolling',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL, NULL,NULL,NULL,NULL);


INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
    VALUES('SMS_ROLLDAILY','zh-TW',2,'wClientCurrRolling','Rolling.wClientCurrRolling',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL, NULL,NULL,NULL,NULL);

INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
    VALUES('SMS_ROLLDAILY','zh-TW',2,'wDailyTotalStr','Rolling.wDailyTotalStr',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL, NULL,NULL,NULL,NULL);

INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
    VALUES('SMS_ROLLDAILY','zh-TW',2,'wMthlyTotalStr','Rolling.wMthlyTotalStr',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL, NULL,NULL,NULL,NULL);

--L3
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILY', 'zh-TW', 2, 'txtRollingTitle', N' 太陽城轉碼里程- 繁體中文', N'太陽城轉碼里程');
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILY', 'zh-TW', 2, 'txtUp', N'截至- 繁體中文', N'截至');
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILY', 'zh-TW', 2, 'txtAgent', N'閣下戶口- 繁體中文', N'閣下戶口');
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILY', 'zh-TW', 2, 'txtDailyTotal', N'全日折港幣總轉碼- 繁體中文', N'全日折港幣總轉碼');
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILY', 'zh-TW', 2, 'txtMthlyTotal', N'全月折港幣總轉碼- 繁體中文', N'全月折港幣總轉碼');
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILY', 'zh-TW', 2, 'txtSmsRemark', N'短信後面的固定說明- 繁體中文', N'大展鴻圖，運籌帷幄
(如有錯漏,以帳房數據為準)
如有任何查詢，請致電聯絡我們。');

INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILY', 'zh-TW', 2, 'txtWholeDay', N' 全日- 繁體中文', N'全日');
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILY', 'zh-TW', 2, 'txtTotalRoll', N' 總轉碼- 繁體中文', N'總轉碼');
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILY', 'zh-TW', 2, 'txtTenK', N' 萬- 繁體中文', N'萬');
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILY', 'zh-TW', 2, 'txtMil', N' 百萬- 繁體中文', N'百萬');
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILY', 'zh-TW', 2, 'txtOneHundM', N' 百萬- 繁體中文', N'百萬');
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILY', 'zh-TW', 2, 'txtBillion', N'(十億) 繁體中文', N'(十億)');
--貨幣
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILY', 'zh-TW', 2, 'txtAUD', N' 澳幣- 繁體中文', N'澳幣');
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILY', 'zh-TW', 2, 'txtCNY', N'人民幣- 繁體中文', N'人民幣');
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILY', 'zh-TW', 2, 'txtHKD', N'港幣- 繁體中文', N'港幣');
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILY', 'zh-TW', 2, 'txtKRW', N'韓幣- 繁體中文', N'韓幣');
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILY', 'zh-TW', 2, 'txtMYR', N'馬幣- 繁體中文', N'馬幣');
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILY', 'zh-TW', 2, 'txtPHP', N'披索- 繁體中文', N'披索');
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILY', 'zh-TW', 2, 'txtSGD', N'坡幣- 繁體中文', N'坡幣');
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILY', 'zh-TW', 2, 'txtUSD', N'美金- 繁體中文', N'美金');
GO
/*********End SMS_ROLLDAILY ************************************************/

--SMS_ROLLDAILYSHARE
--L1
INSERT INTO [dbo].[mSMSLexL1] ([wSMSLex1Id],[wTemplateType],[wLang] ,[wRecipientType] ,[wTemplateDesc] ,[wTemplateValue])
	VALUES(NULL, 'SMS_ROLLDAILYSHARE', 'zh-TW', 2, N'轉碼按場日結 - 股東組 - 繁體中文',N'<wtxtRollingTitle><wtxtUp><wCutDate><wtxtShareGrp><wShareGrp><wtxtRolling><wRollingStr>
<wtxtShare><wShareStr><wtxtShareExt>
<wtxtShareMultiples><wShareMultiples><wtxtShareMultiplesExt>
<wtxtSmsRemark>');

--L2
INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
    VALUES('SMS_ROLLDAILYSHARE','zh-TW',2,'wCutDate','Rolling.wCutDate',N'MM月dd日',NULL,NULL,NULL,NULL,NULL,NULL,NULL, NULL,NULL,NULL,NULL);

INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
    VALUES('SMS_ROLLDAILYSHARE','zh-TW',2,'wShareGrp','Rolling.wShareGrp',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL, NULL,NULL,NULL,NULL);

INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
    VALUES('SMS_ROLLDAILYSHARE','zh-TW',2,'wRollingStr','Rolling.wRollingStr',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL, NULL,NULL,NULL,NULL);

INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
    VALUES('SMS_ROLLDAILYSHARE','zh-TW',2,'wShareStr','Rolling.wShareStr',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL, NULL,NULL,NULL,NULL);

INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
    VALUES('SMS_ROLLDAILYSHARE','zh-TW',2,'wShareMultiples','Rolling.wShareMultiples',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL, NULL,NULL,NULL,NULL);

--L3
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILYSHARE', 'zh-TW', 2, 'txtRollingTitle', N'短信前面的說明 - 繁體中文', N'太陽城集團股東轉碼提示:
老闆您好,');

INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILYSHARE', 'zh-TW', 2, 'txtUp', N' 截至- 繁體中文', N'截至');

INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILYSHARE', 'zh-TW', 2, 'txtShareGrp', N'閣下- 繁體中文', N'閣下');

INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILYSHARE', 'zh-TW', 2, 'txtRolling', N'轉碼- 繁體中文', N'團股東線之總轉碼為');

INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILYSHARE', 'zh-TW', 2, 'txtShare', N'股本數- 繁體中文', N'股本數');

INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILYSHARE', 'zh-TW', 2, 'txtShareMultiples', N'轉碼倍數- 繁體中文', N'今月累積之轉碼倍數為');

INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILYSHARE', 'zh-TW', 2, 'txtShareMultiplesExt', N' - 繁體中文', N'倍。');

INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILYSHARE', 'zh-TW', 2, 'txtSmsRemark', N'短信後面的固定說明- 繁體中文', N'如有任何查詢, 請至電會計部+853-28783870');

INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILYSHARE', 'zh-TW', 2, 'txtTenK', N' 萬- 繁體中文', N'萬');
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILYSHARE', 'zh-TW', 2, 'txtMil', N' 百萬- 繁體中文', N'百萬');
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILYSHARE', 'zh-TW', 2, 'txtOneHundM', N' 百萬- 繁體中文', N'百萬');
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_ROLLDAILYSHARE', 'zh-TW', 2, 'txtBillion', N'(十億) 繁體中文', N'(十億)');
GO