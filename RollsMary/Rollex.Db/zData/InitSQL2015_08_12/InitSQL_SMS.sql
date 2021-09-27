go
INSERT INTO [dbo].[mSMSLexL1] ([wSMSLex1Id],[wTemplateType],[wLang] ,[wRecipientType] ,[wTemplateDesc] ,
		[wTemplateValue])
     VALUES(NULL,'SMS_IOU', 'zh-TW',1,N'SMS Template - IOU',
			N'<wCageName> 
			<wUpLvlAgentCode>  <wAgentCode> <wAgentCName>
			單號碼: <wMarkerRefNo>
			借款人: <wBorrower>
			<txtWithdrawM>: <wMarkerAmount>
			<tDetail>
			備註: <wRemark>
			跟單員工: <wUpdByCName>
			<wAuthBy>
			入數日期: <wCurDateTime>')
GO

INSERT INTO [dbo].[mSMSLexL2]
           ([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,
			[wSMSLex2Id],[wPreCondition],[wIfCondition],[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,
			[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall],[wFinalTemplateFunctionCall])
     VALUES
           ('SMS_IOU','zh-TW','1','wBorrower','vwIOU.wBorrower',null,
		   NULL,NULL,NULL,NULL,NULL,NULL,NULL,
		   NULL,NULL,NULL,NULL)
GO
INSERT INTO [dbo].[mSMSLexL2]
           ([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,
			[wSMSLex2Id],[wPreCondition],[wIfCondition],[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,
			[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall],[wFinalTemplateFunctionCall])
     VALUES
           ('SMS_IOU','zh-TW','1','wMarkerRefNo','vwIOU.wRefNo',null,
		   NULL,NULL,NULL,NULL,NULL,NULL,NULL,
		   NULL,NULL,NULL,NULL)
GO
--- 開戶SMS初版 - 街客
INSERT INTO [dbo].[mSMSLexL1] ([wSMSLex1Id],[wTemplateType],[wLang] ,[wRecipientType] ,[wTemplateDesc] ,[wTemplateValue])
	VALUES(NULL, 'SMS_WELCOME', 'zh-TW', 8, N'開戶SMS初版 - 街客 - 繁體中文', N'歡迎您<wAgentCode>，<wAgentCName><w2Title>加入太陽城集團。太陽城貴賓會遍佈澳門及海外，澳門地區包括：星際、永利1、2、3、永利太陽城、新葡京、美高梅金星、鉅星及美高梅33、金沙、凱旋門1F、2F、蘭桂坊、銀河1、2、3、新濠皇冠、威尼斯人、四季、金沙城、新濠鋒。海外廳包括：澳洲墨爾本皇冠；韓國華克山莊；菲律賓晨麗；菲律賓新濠、菲律賓卡卡灣。本集團為閣下提供一系列尊尚優越的配套服務，包括：貴賓會服務、全球酒店預訂、各類活動門票、餐飲娛樂消費等。同時，太陽城集團已為閣下提供尊貴太陽城卡，該卡能於全球BTM網路消費，令閣下更方便地管理個人戶口；而海外專員會為閣下安排海外娛樂行程及辦理各國簽證等；本集團更隆重推出太陽城專屬手機應用程式，方便閣下能隨時隨地掌握個人戶口情況。

詳情請致電：
24小時客戶服務熱線(澳門): +853 6633 6600  (菲律賓): +63 2299 1000 
會籍部熱線(澳門)：		+853 8891 1818 /  (菲律賓) +63 917 839 4930 / 
+63 917 838 6009');
INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
    VALUES('SMS_WELCOME','zh-TW',8,'wAgentCode','AGENT.wAgentCode',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL, NULL,NULL,NULL,NULL);
GO
INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
     VALUES('SMS_WELCOME','zh-TW',8,'wAgentCName','AGENT.wAgentCName',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL, NULL,NULL,NULL,NULL);
GO
INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
     VALUES('SMS_WELCOME','zh-TW',8,'w2Title','',NULL,NULL,NULL,'AGENT.wSex == "F"','<wtxtFemale>','<w2MTitle>',NULL,NULL, NULL,NULL,NULL,NULL);
GO
INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
     VALUES('SMS_WELCOME','zh-TW',8,'w2MTitle','',NULL,NULL,NULL,'AGENT.wSex == "M"','<wtxtMale>','',NULL,NULL, NULL,NULL,NULL,NULL);
GO
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_WELCOME', 'zh-TW', 8, 'txtFemale', N'女士 - 繁體中文', N'女士');
GO
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_WELCOME', 'zh-TW', 8, 'txtMale', N'男士 - 繁體中文', N'先生');
GO

INSERT INTO [dbo].[mSMSLexL1] ([wSMSLex1Id],[wTemplateType],[wLang] ,[wRecipientType] ,[wTemplateDesc] ,[wTemplateValue])
	VALUES(NULL, 'SMS_WELCOME', 'en-US', 8, N'開戶SMS初版 - 街客 - 英文', N'<w2Title> <wAgentCName> of <wAgentCode> of your company is welcomed to join Suncity Group. Suncity has VIP clubs in Macau and overseas countries. In Macau, VIP clubs include StarWorld, Wynn 1, 2, 3, Wynn Suncity, Grand Lisboa, MGM Venus, Star and MGM 33, Sands, L''Arc 1F, 2F, LKF, Galaxy Macau 1, 2, 3, COD Crown, The Venetian, Four Seasons, Cotai Sands, and Altira Macau. Overseas VIP clubs include: Crown Melbourne, Australia; Korean Walkerhill; Philippines Solaire; Philippines COD, and Philippines Cagayan. The Group offers you a series of superior supporting services, including: VIP Services, hotel booking globally, event tickets, dining and entertainment consumption. At the same time, Suncity Group provides you with a VIP Suncity Card, which can be used for BTM network consumption worldwide, so that you will be able to manage your personal account expediently; our overseas specialists will arrange overseas entertainment travel and handle visa application of various countries for you; the Group has launched Suncity Mobile App, allowing you to learn the details of your personal account anytime anywhere.

For more information, please call:
24-hour customer service hotline (Macau): +853 6633 6600 (Philippines): +63 2299 1000
Membership Hotline (Macau): 		+853 8891 1818 / (Philippines): +63 917 839 4930 /
+63 917 838 6009
');
INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
    VALUES('SMS_WELCOME','en-US',8,'wAgentCode','AGENT.wAgentCode',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL, NULL,NULL,NULL,NULL);
GO
INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
     VALUES('SMS_WELCOME','en-US',8,'wAgentCName','AGENT.wAgentCName',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL, NULL,NULL,NULL,NULL);
GO
INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
     VALUES('SMS_WELCOME','en-US',8,'w2Title','',NULL,NULL,NULL,'AGENT.wSex == "F"','<wtxtFemale>','<w2MTitle>',NULL,NULL, NULL,NULL,NULL,NULL);
GO
INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
     VALUES('SMS_WELCOME','en-US',8,'w2MTitle','',NULL,NULL,NULL,'AGENT.wSex == "M"','<wtxtMale>','',NULL,NULL, NULL,NULL,NULL,NULL);
GO
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_WELCOME', 'en-US', 8, 'txtFemale', N'女士 - 英文', 'Ms.');
GO
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_WELCOME', 'en-US', 8, 'txtMale', N'男士 - 英文', 'Mr.');
GO

INSERT INTO [dbo].[mSMSLexL1] ([wSMSLex1Id],[wTemplateType],[wLang] ,[wRecipientType] ,[wTemplateDesc] ,[wTemplateValue])
	VALUES(NULL, 'SMS_WELCOME', 'zh-CN', 8, N'開戶SMS初版 - 街客 - 簡體中文', N'欢迎您<wAgentCode>， <wAgentCName><w2Title>加入太阳城集团。太阳城贵宾会遍布澳门及海外，澳门地区包括：星际、永利1、2、3、永利太阳城、新葡京、美高梅金星、巨星及美高梅33、金沙、凯旋门1F、2F、兰桂坊、银河1、2、3、新濠皇冠、威尼斯人、四季、金沙城、新濠锋。海外厅包括：澳洲墨尔本皇冠；韩国华克山庄；菲律宾晨丽；菲律宾新濠、菲律宾卡卡湾。本集团为阁下提供一系列尊尚优越的配套服务，包括：贵宾会服务、全球酒店预订、各类活动门票、餐饮娱乐消费等。同时，太阳城集团已为阁下提供尊贵太阳城卡，该卡能于全球BTM网络消费，令阁下更方便地管理个人户口；而海外专员会为阁下安排海外娱乐行程及办理各国签证等；本集团更隆重推出太阳城专属手机应用程式，方便阁下能随时随地掌握个人户口情况。

详情请致电：
24小时客户服务热线(澳门): +853 6633 6600  (菲律宾): +63 2299 1000 
会籍部热线(澳门)：		+853 8891 1818 /  (菲律宾) +63 917 839 4930 / 
+63 917 838 6009
');
INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
    VALUES('SMS_WELCOME','zh-CN',8,'wAgentCode','AGENT.wAgentCode',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL, NULL,NULL,NULL,NULL);
GO
INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
     VALUES('SMS_WELCOME','zh-CN',8,'wAgentCName','AGENT.wAgentCName',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL, NULL,NULL,NULL,NULL);
GO
INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
     VALUES('SMS_WELCOME','zh-CN',8,'w2Title','',NULL,NULL,NULL,'AGENT.wSex == "F"','<wtxtFemale>','<w2MTitle>',NULL,NULL, NULL,NULL,NULL,NULL);
GO
INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
     VALUES('SMS_WELCOME','zh-CN',8,'w2MTitle','',NULL,NULL,NULL,'AGENT.wSex == "M"','<wtxtMale>','',NULL,NULL, NULL,NULL,NULL,NULL);
GO
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_WELCOME', 'zh-CN', 8, 'txtFemale', N'女士 - 簡體中文', N'女士');
GO
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_WELCOME', 'zh-CN', 8, 'txtMale', N'男士 - 簡體中文', N'先生');
GO

INSERT INTO [dbo].[mSMSLexL1] ([wSMSLex1Id],[wTemplateType],[wLang] ,[wRecipientType] ,[wTemplateDesc] ,[wTemplateValue])
	VALUES(NULL, 'SMS_WELCOME', 'ko-KR', 8, N'開戶SMS初版 - 街客 - 韓文', N'회사 <wAgentCode>, <wAgentCName><w2Title>의 선시티 그룹 가입을 환영합니다. 선시티 VIP는 마카오 및 해외 곳곳에 퍼져 있으며, 마카오 지역에는 스타월드, 윈1, 2, 3, 윈 선시티, 그랜드 리스보아, MGM 금성, MGM거성 및 MGM 33, 샌즈, 개선문1F, 2F, 란꾸이방, 갤럭시1, 2, 3, COD크라운, 베네시안, 포시즌스, SSC쉐라톤, 알티라가 있습니다. 해외에는 호주 멜버른 크라운, 한국 워커힐, 필리핀 솔레오, 필리핀 COD, 필리핀 카카완이 있습니다. 저희 선시티 그룹은 귀하께 럭셔리한 최상의 서비스를 제공하며 여기에는 VIP 서비스, 전 세계 호텔 예약, 각종 이벤트 티켓, 식음료 엔터테인먼트 소비 등이 포함됩니다. 동시에 선시티 그룹은 귀하를 위해 소중한 선시티카드를 제공하며 이 카드는 전 세계 BTM 네트워크에서 사용할 수 있어 더욱 쉽게 개인 계정을 관리할 수 있습니다. 해외에서는 담당 직원이 귀하를 위해 해외 엔터테인먼트 일정 및 각종 비자 처리 등을 해결해 드립니다. 본 그룹은 선시티 전용 모바일 앱을 출시하여 귀하께서 언제든지 개인 계정 상황을 파악할 수 있도록 합니다.

자세한 사항 전화 문의:
24시간 고객 서비스 전화(마카오): +853 6633 6600  (필리핀): +63 2299 1000 
멤버쉽부 전화(마카오)：		+853 8891 1818 /  (필리핀) +63 917 839 4930 / 
+63 917 838 6009
');
INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
    VALUES('SMS_WELCOME','ko-KR',8,'wAgentCode','AGENT.wAgentCode',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL, NULL,NULL,NULL,NULL);
GO
INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
     VALUES('SMS_WELCOME','ko-KR',8,'wAgentCName','AGENT.wAgentCName',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL, NULL,NULL,NULL,NULL);
GO
INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
     VALUES('SMS_WELCOME','ko-KR',8,'w2Title','',NULL,NULL,NULL,'AGENT.wSex == "F"','<wtxtFemale>','<w2MTitle>',NULL,NULL, NULL,NULL,NULL,NULL);
GO
INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
     VALUES('SMS_WELCOME','ko-KR',8,'w2MTitle','',NULL,NULL,NULL,'AGENT.wSex == "M"','<wtxtMale>','',NULL,NULL, NULL,NULL,NULL,NULL);
GO
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_WELCOME', 'ko-KR', 8, 'txtFemale', N'女士 - 韓文', 'Ms.');
GO
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_WELCOME', 'ko-KR', 8, 'txtMale', N'男士 - 韓文', 'Mr.');
GO

INSERT INTO [dbo].[mSMSLexL1] ([wSMSLex1Id],[wTemplateType],[wLang] ,[wRecipientType] ,[wTemplateDesc] ,[wTemplateValue])
	VALUES(NULL, 'SMS_WELCOME', 'th-TH', 8, N'開戶SMS初版 - 街客 - 泰文', N'ขอต้อนรับ<w2Title> <wAgentCName>, <wAgentCode> ของบริษัทท่านเพื่อเข้าร่วมซันซิตี้ กรุ๊ป  ซึ่งทางซันซิตี้ มีชมรม VIP ในมาเก๊าและต่างประเทศ ในมาเก๊า ชมรม VIP ประกอบด้วย สตาร์เวิลด์, Wynn 1, Wynn2, Wynn3, Wynn ซันซิตี้, Grand Lisboa, MGM วีนัท, สตาร์ และ MGM33, Sands, L''Arc 1F, 2F, LKF, แกแลตซี่ มาเก๊า 1, 2, 3, COD Crown, เวเนเชี่ยน, โฟซีซัน, Cotai Sand, และ Altira  มาเก๊า   ชมรม VIP คลับในต่างประเทศ ประกอบด้วย Crown มาลิบู, ประเทศออสเตเรีย ; ประเทศเกาหลี วอร์เกอร์ฮิว; ประเทศฟิลิปปินส์ โซแลต์; COD, และ คากายาน   โดยทางบริษัทขอเสนอชุดการให้บริการชั้นเยี่ยม ซึ่งรวมถึงการให้บริการ VIP การจองโรงแรมทั่วโลก บัตรผ่านประตูของกิจกรรมต่าง ๆ การใช้จ่ายด้านการรับประทานอาหารและความบันเทิง เป็นต้น และในขณะเดียวกัน ซันซิตี้ กรุ๊ป ยังได้เตรียมการ์ดอันสูงศักดิ์ของซันซิตี้ ให้กับท่านด้วย ซึ่งการ์ดดังกล่าวสามารถใช้จ่ายผ่านทางเครือข่ายBTM ได้ทั่วโลก จึงทำให้ท่านมีความสะดวกยิ่งขึ้นในการดูแลจัดการบัญชีส่วนตัวของท่านเอง สำหรับสมาชิกในต่างประเทศ จะช่วยท่านวางแผนการท่องเที่ยวในต่างประเทศและช่วยขอวีซ่าของประเทศต่าง ๆ  ทางบริษัทยังได้เปิดตัวโปรแกรมสำหรับใช้บนมือถือเฉพาะ ซันซิตี้ เพื่อให้ท่านสามารถรับทราบสภาพบัญชีส่วนตัวของท่านเองได้ทุกที่ทุกเวลา
รายละเอียดกรุณาติดต่อ
สายด่วนบริการลูกค้า 24 ชม. (มาเก๊า) : +853 6633 6600  (ฟิลิปปินส์) +63 2299 1000 
สายด่วนแผนกสมาชิกคลับ(มาเก๊า)：		+853 8891 1818 /  (ฟิลิปปินส์) +63 917 839 4930 / 
+63 917 838 6009
');
INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
    VALUES('SMS_WELCOME','th-TH',8,'wAgentCode','AGENT.wAgentCode',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL, NULL,NULL,NULL,NULL);
GO
INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
     VALUES('SMS_WELCOME','th-TH',8,'wAgentCName','AGENT.wAgentCName',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL, NULL,NULL,NULL,NULL);
GO
INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
     VALUES('SMS_WELCOME','th-TH',8,'w2Title','',NULL,NULL,NULL,'AGENT.wSex == "F"','<wtxtFemale>','<w2MTitle>',NULL,NULL, NULL,NULL,NULL,NULL);
GO
INSERT INTO [dbo].[mSMSLexL2]([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,[wSMSLex2Id],[wPreCondition],[wIfCondition]
	,[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall]
	,[wFinalTemplateFunctionCall])
     VALUES('SMS_WELCOME','th-TH',8,'w2MTitle','',NULL,NULL,NULL,'AGENT.wSex == "M"','<wtxtMale>','',NULL,NULL, NULL,NULL,NULL,NULL);
GO
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_WELCOME', 'th-TH', 8, 'txtFemale', N'女士 - 泰文', N'นาง');
GO
INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_WELCOME', 'th-TH', 8, 'txtMale', N'男士 - 泰文', N'นาย');
GO


INSERT INTO [dbo].[mSMSLexL1] ([wSMSLex1Id],[wTemplateType],[wLang] ,[wRecipientType] ,[wTemplateDesc] ,[wTemplateValue])
	VALUES(NULL, 'SMS_OPERATE_DAILY', 'zh-TW', 6, N'營運每日訊息表', 
	N'太股公司<w2OperateDateTime>報表:
	是日交易單數:<wCurNoOfTran>單;
	是日結帳單數:<wCurNoOfSettleCur>單;
	是日結帳前單數:<wCurNoOfSettleBF>單;
	總結帳單數:<wTotalNoOfSettle>單;
	客戶贏單數:<wNoOfCustWin>單;
	客戶輸單數:<wNoOfCustLoss>單;
	沒結帳單數:<wCurNoOfOutstand>單;
	累積未結單數:<wTotalNoOfOutstand>單;
	是日轉碼數:<wCurRolling>;
	累積轉碼數:<wTotalRolling>;
	經手人:<wUpdateBy>' 
	);
	SELECT * from [dbo].[mSMSLexL3] WHERE wtemplateType = 'SMS_OPERATE_DAILY'

INSERT INTO [dbo].[mSMSLexL2]
           ([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,
			[wSMSLex2Id],[wPreCondition],[wIfCondition],[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,
			[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall],[wFinalTemplateFunctionCall])
     VALUES
           ('SMS_OPERATE_DAILY','zh-TW', 6,'w2OperateDateTime',null,null,
		   NULL,'param.pDate!=null',NULL,'<wMonth><wtxtMonth><wDay><wtxtDay>',NULL,NULL,NULL,
		   NULL,NULL,NULL,NULL)

INSERT INTO [dbo].[mSMSLexL2]
           ([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,
			[wSMSLex2Id],[wPreCondition],[wIfCondition],[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,
			[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall],[wFinalTemplateFunctionCall])
     VALUES
           ('SMS_OPERATE_DAILY','zh-TW', 6,'wMonth','ConvertDateFormat(AsDateTime(param.pDate),"MM","N")',null,
		   NULL,NULL,NULL,NULL,NULL,NULL,NULL,
		   NULL,NULL,NULL,NULL)

INSERT INTO [dbo].[mSMSLexL2]
           ([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,
			[wSMSLex2Id],[wPreCondition],[wIfCondition],[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,
			[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall],[wFinalTemplateFunctionCall])
     VALUES
           ('SMS_OPERATE_DAILY','zh-TW', 6,'wDay','ConvertDateFormat(AsDateTime(param.pDate),"dd","N")',null,
		   NULL,NULL,NULL,NULL,NULL,NULL,NULL,
		   NULL,NULL,NULL,NULL)

INSERT INTO [dbo].[mSMSLexL2]
           ([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,
			[wSMSLex2Id],[wPreCondition],[wIfCondition],[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,
			[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall],[wFinalTemplateFunctionCall])
     VALUES
           ('SMS_OPERATE_DAILY','zh-TW', 6,'wCurNoOfTran','operateTran.wCurNoOfTran',null,
		   NULL,NULL,NULL,NULL,NULL,NULL,NULL,
		   NULL,NULL,NULL,NULL)

INSERT INTO [dbo].[mSMSLexL2]
           ([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,
			[wSMSLex2Id],[wPreCondition],[wIfCondition],[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,
			[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall],[wFinalTemplateFunctionCall])
     VALUES
           ('SMS_OPERATE_DAILY','zh-TW', 6,'wCurNoOfSettleCur','operateTran.wCurNoOfSettleCur',null,
		   NULL,NULL,NULL,NULL,NULL,NULL,NULL,
		   NULL,NULL,NULL,NULL)

INSERT INTO [dbo].[mSMSLexL2]
           ([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,
			[wSMSLex2Id],[wPreCondition],[wIfCondition],[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,
			[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall],[wFinalTemplateFunctionCall])
     VALUES
           ('SMS_OPERATE_DAILY','zh-TW', 6,'wCurNoOfSettleBF','operateTran.wCurNoOfSettleBF',null,
		   NULL,NULL,NULL,NULL,NULL,NULL,NULL,
		   NULL,NULL,NULL,NULL)

INSERT INTO [dbo].[mSMSLexL2]
           ([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,
			[wSMSLex2Id],[wPreCondition],[wIfCondition],[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,
			[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall],[wFinalTemplateFunctionCall])
     VALUES
           ('SMS_OPERATE_DAILY','zh-TW', 6,'wTotalNoOfSettle','operateTran.wTotalNoOfSettle',null,
		   NULL,NULL,NULL,NULL,NULL,NULL,NULL,
		   NULL,NULL,NULL,NULL)

INSERT INTO [dbo].[mSMSLexL2]
           ([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,
			[wSMSLex2Id],[wPreCondition],[wIfCondition],[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,
			[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall],[wFinalTemplateFunctionCall])
     VALUES
           ('SMS_OPERATE_DAILY','zh-TW', 6,'wNoOfCustWin','operateTran.wNoOfCustWin',null,
		   NULL,NULL,NULL,NULL,NULL,NULL,NULL,
		   NULL,NULL,NULL,NULL)

INSERT INTO [dbo].[mSMSLexL2]
           ([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,
			[wSMSLex2Id],[wPreCondition],[wIfCondition],[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,
			[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall],[wFinalTemplateFunctionCall])
     VALUES
           ('SMS_OPERATE_DAILY','zh-TW', 6,'wNoOfCustLoss','operateTran.wNoOfCustLoss',null,
		   NULL,NULL,NULL,NULL,NULL,NULL,NULL,
		   NULL,NULL,NULL,NULL)

INSERT INTO [dbo].[mSMSLexL2]
           ([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,
			[wSMSLex2Id],[wPreCondition],[wIfCondition],[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,
			[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall],[wFinalTemplateFunctionCall])
     VALUES
           ('SMS_OPERATE_DAILY','zh-TW', 6,'wCurNoOfOutstand','operateTran.wCurNoOfOutstand',null,
		   NULL,NULL,NULL,NULL,NULL,NULL,NULL,
		   NULL,NULL,NULL,NULL)

INSERT INTO [dbo].[mSMSLexL2]
           ([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,
			[wSMSLex2Id],[wPreCondition],[wIfCondition],[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,
			[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall],[wFinalTemplateFunctionCall])
     VALUES
           ('SMS_OPERATE_DAILY','zh-TW', 6,'wTotalNoOfOutstand','operateTran.wTotalNoOfOutstand',null,
		   NULL,NULL,NULL,NULL,NULL,NULL,NULL,
		   NULL,NULL,NULL,NULL)

INSERT INTO [dbo].[mSMSLexL2]
           ([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,
			[wSMSLex2Id],[wPreCondition],[wIfCondition],[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,
			[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall],[wFinalTemplateFunctionCall])
     VALUES
           ('SMS_OPERATE_DAILY','zh-TW', 6,'wUpdateBy','operateTran.wUpdateByName',null,
		   NULL,NULL,NULL,NULL,NULL,NULL,NULL,
		   NULL,NULL,NULL,NULL)

INSERT INTO [dbo].[mSMSLexL2]
           ([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,
			[wSMSLex2Id],[wPreCondition],[wIfCondition],[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,
			[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall],[wFinalTemplateFunctionCall])
     VALUES
           ('SMS_OPERATE_DAILY','zh-TW', 6,'wCurRolling','AsDecimal(operateTran.wCurRolling).ToString("#,##0.##;(#,##0.##);0")',null,
		   NULL,NULL,NULL,NULL,NULL,NULL,NULL,
		   NULL,NULL,NULL,NULL)

INSERT INTO [dbo].[mSMSLexL2]
           ([wTemplateType], [wLang],[wRecipientType],[wTemplateName] ,[wL2FunctionCall],[wL3FormatCode] ,
			[wSMSLex2Id],[wPreCondition],[wIfCondition],[wIfTrueTemplateValue],[wIfFalseTemplateValue],[wPostPrependText] ,[wPostAppendText] ,
			[wRemarks],[wIfTrueTemplateFunctionCall],[wIfFalseTemplateFunctionCall],[wFinalTemplateFunctionCall])
     VALUES
           ('SMS_OPERATE_DAILY','zh-TW', 6,'wTotalRolling','AsDecimal(operateTran.wTotalRolling).ToString("#,##0.##;(#,##0.##);0")',null,
		   NULL,NULL,NULL,NULL,NULL,NULL,NULL,
		   NULL,NULL,NULL,NULL)

INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_OPERATE_DAILY', 'zh-TW', 6, 'txtMonth', N'月 - 繁體中文', N'月');
GO

INSERT INTO [dbo].[mSMSLexL3]([wSMSLex3Id],[wTemplateType],[wLang],[wRecipientType],[wTemplateName],[wTemplateDesc],[wValue])
	VALUES(NULL,'SMS_OPERATE_DAILY', 'zh-TW', 6, 'txtDay', N'日 - 繁體中文', N'日');
GO
