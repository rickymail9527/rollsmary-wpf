--Insert data into mSMSLexL1
IF NOT EXISTS(SELECT 1 FROM dbo.mSMSLexL1 WHERE wTemplateType = 'SMS_CRM_INV_CUSTWINLOSS_OPEN')
BEGIN
	INSERT INTO dbo.mSMSLexL1 (wSMSLex1Id, wTemplateType, wLang, wRecipientType, wTemplateDesc, wTemplateValue)
	VALUES  (NULL, -- wSMSLex1Id - int
	         'SMS_CRM_INV_CUSTWINLOSS_OPEN', -- wTemplateType - varchar(50)
	         'zh-TW', -- wLang - varchar(10)
	         5, -- wRecipientType - int
	         N'SMS CRM Template - 客人進場是否有存貨sms', -- wTemplateDesc - nvarchar(100)
	         N'戶口：<wReqAgentCode_Display> <wReqAgentName> 於<wServiceCounterName>進場,<wContent>存貨'  -- wTemplateValue - nvarchar(4000)
	         )
END

--Insert data into mSMSLexL2
IF NOT EXISTS(SELECT 1 FROM dbo.mSMSLexL2 WHERE wTemplateType = 'SMS_CRM_INV_CUSTWINLOSS_OPEN')
BEGIN
	INSERT INTO dbo.mSMSLexL2 (wSMSLex2Id, wTemplateType, wLang, wRecipientType, wTemplateName, wPreCondition, wIfCondition, wIfTrueTemplateValue,
	                        wIfFalseTemplateValue, wL2FunctionCall, wL3FormatCode, wPostPrependText, wPostAppendText, wRemarks, wIfTrueTemplateFunctionCall,
	                        wIfFalseTemplateFunctionCall, wFinalTemplateFunctionCall)
	VALUES  (NULL, -- wSMSLex2Id - int
	         'SMS_CRM_INV_CUSTWINLOSS_OPEN', -- wTemplateType - varchar(50)
	         'zh-TW', -- wLang - varchar(10)
	         5, -- wRecipientType - int
	         'wReqAgentCode_Display', -- wTemplateName - varchar(50)
	         NULL, -- wPreCondition - nvarchar(1000)
	         NULL, -- wIfCondition - nvarchar(1000)
	         NULL, -- wIfTrueTemplateValue - nvarchar(1000)
	         NULL, -- wIfFalseTemplateValue - nvarchar(1000)
	         N'SMS.wReqAgentCode_Display', -- wL2FunctionCall - nvarchar(500)
	         NULL, -- wL3FormatCode - nvarchar(100)
	         NULL, -- wPostPrependText - nvarchar(50)
	         NULL, -- wPostAppendText - nvarchar(50)
	         NULL, -- wRemarks - nvarchar(200)
	         NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	         NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	         NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	         ),
			(NULL, -- wSMSLex2Id - int
	         'SMS_CRM_INV_CUSTWINLOSS_OPEN', -- wTemplateType - varchar(50)
	         'zh-TW', -- wLang - varchar(10)
	         5, -- wRecipientType - int
	         'wReqAgentName', -- wTemplateName - varchar(50)
	         NULL, -- wPreCondition - nvarchar(1000)
	         NULL, -- wIfCondition - nvarchar(1000)
	         NULL, -- wIfTrueTemplateValue - nvarchar(1000)
	         NULL, -- wIfFalseTemplateValue - nvarchar(1000)
	         N'SMS.wReqAgentName', -- wL2FunctionCall - nvarchar(500)
	         NULL, -- wL3FormatCode - nvarchar(100)
	         NULL, -- wPostPrependText - nvarchar(50)
	         NULL, -- wPostAppendText - nvarchar(50)
	         NULL, -- wRemarks - nvarchar(200)
	         NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	         NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	         NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	         ),
			(NULL, -- wSMSLex2Id - int
	         'SMS_CRM_INV_CUSTWINLOSS_OPEN', -- wTemplateType - varchar(50)
	         'zh-TW', -- wLang - varchar(10)
	         5, -- wRecipientType - int
	         'wServiceCounterName', -- wTemplateName - varchar(50)
	         NULL, -- wPreCondition - nvarchar(1000)
	         NULL, -- wIfCondition - nvarchar(1000)
	         NULL, -- wIfTrueTemplateValue - nvarchar(1000)
	         NULL, -- wIfFalseTemplateValue - nvarchar(1000)
	         N'SMS.wServiceCounterName', -- wL2FunctionCall - nvarchar(500)
	         NULL, -- wL3FormatCode - nvarchar(100)
	         NULL, -- wPostPrependText - nvarchar(50)
	         NULL, -- wPostAppendText - nvarchar(50)
	         NULL, -- wRemarks - nvarchar(200)
	         NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	         NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	         NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	         ),
			(NULL, -- wSMSLex2Id - int
	         'SMS_CRM_INV_CUSTWINLOSS_OPEN', -- wTemplateType - varchar(50)
	         'zh-TW', -- wLang - varchar(10)
	         5, -- wRecipientType - int
	         'wContent', -- wTemplateName - varchar(50)
	         NULL, -- wPreCondition - nvarchar(1000)
	         NULL, -- wIfCondition - nvarchar(1000)
	         NULL, -- wIfTrueTemplateValue - nvarchar(1000)
	         NULL, -- wIfFalseTemplateValue - nvarchar(1000)
	         N'SMS.wContent', -- wL2FunctionCall - nvarchar(500)
	         NULL, -- wL3FormatCode - nvarchar(100)
	         NULL, -- wPostPrependText - nvarchar(50)
	         NULL, -- wPostAppendText - nvarchar(50)
	         NULL, -- wRemarks - nvarchar(200)
	         NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	         NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	         NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	         )
END

--Insert data into mUsrSMSGroup
IF NOT EXISTS(SELECT 1 FROM dbo.mUsrSMSGroup WHERE wSMSType = 'SMS_CRM_INV_CUSTWINLOSS_OPEN')
BEGIN
 INSERT INTO dbo.mUsrSMSGroup(wCompNo ,wSMSGrp ,wSMSType ,wType ,wDesc ,wSeq)
 VALUES  (29 ,'SMS_GRP_CRM_INV_SUN_PEOPLE_29' , 'SMS_CRM_INV_CUSTWINLOSS_OPEN' ,'MANAGE' ,N'CRM-客人入場存貨提示' ,1),
         (21 ,'SMS_GRP_CRM_INV_SUN_PEOPLE_21' , 'SMS_CRM_INV_CUSTWINLOSS_OPEN' ,'MANAGE' ,N'CRM-客人入場存貨提示' ,1),
         (85,'SMS_GRP_CRM_INV_SUN_PEOPLE_85' , 'SMS_CRM_INV_CUSTWINLOSS_OPEN' ,'MANAGE' ,N'CRM-客人入場存貨提示' ,1),
         (27,'SMS_GRP_CRM_INV_SUN_PEOPLE_27' , 'SMS_CRM_INV_CUSTWINLOSS_OPEN' ,'MANAGE' ,N'CRM-客人入場存貨提示' ,1),
         (90,'SMS_GRP_CRM_INV_SUN_PEOPLE_90' , 'SMS_CRM_INV_CUSTWINLOSS_OPEN' ,'MANAGE' ,N'CRM-客人入場存貨提示' ,1),
         (40,'SMS_GRP_CRM_INV_SUN_PEOPLE_40' , 'SMS_CRM_INV_CUSTWINLOSS_OPEN' ,'MANAGE' ,N'CRM-客人入場存貨提示' ,1),
         (51,'SMS_GRP_CRM_INV_SUN_PEOPLE_51' , 'SMS_CRM_INV_CUSTWINLOSS_OPEN' ,'MANAGE' ,N'CRM-客人入場存貨提示' ,1),
         (25,'SMS_GRP_CRM_INV_SUN_PEOPLE_25' , 'SMS_CRM_INV_CUSTWINLOSS_OPEN' ,'MANAGE' ,N'CRM-客人入場存貨提示' ,1),
         (33,'SMS_GRP_CRM_INV_SUN_PEOPLE_33' , 'SMS_CRM_INV_CUSTWINLOSS_OPEN' ,'MANAGE' ,N'CRM-客人入場存貨提示' ,1),
         (34,'SMS_GRP_CRM_INV_SUN_PEOPLE_34' , 'SMS_CRM_INV_CUSTWINLOSS_OPEN' ,'MANAGE' ,N'CRM-客人入場存貨提示' ,1),
         (39,'SMS_GRP_CRM_INV_SUN_PEOPLE_39' , 'SMS_CRM_INV_CUSTWINLOSS_OPEN' ,'MANAGE' ,N'CRM-客人入場存貨提示' ,1),
         (10,'SMS_GRP_CRM_INV_SUN_PEOPLE_10' , 'SMS_CRM_INV_CUSTWINLOSS_OPEN' ,'MANAGE' ,N'CRM-客人入場存貨提示' ,1),
         (50,'SMS_GRP_CRM_INV_SUN_PEOPLE_50' , 'SMS_CRM_INV_CUSTWINLOSS_OPEN' ,'MANAGE' ,N'CRM-客人入場存貨提示' ,1),
         (28,'SMS_GRP_CRM_INV_SUN_PEOPLE_28' , 'SMS_CRM_INV_CUSTWINLOSS_OPEN' ,'MANAGE' ,N'CRM-客人入場存貨提示' ,1),
         (70,'SMS_GRP_CRM_INV_SUN_PEOPLE_70' , 'SMS_CRM_INV_CUSTWINLOSS_OPEN' ,'MANAGE' ,N'CRM-客人入場存貨提示' ,1),
         (18,'SMS_GRP_CRM_INV_SUN_PEOPLE_18' , 'SMS_CRM_INV_CUSTWINLOSS_OPEN' ,'MANAGE' ,N'CRM-客人入場存貨提示' ,1),
         (61,'SMS_GRP_CRM_INV_SUN_PEOPLE_61' , 'SMS_CRM_INV_CUSTWINLOSS_OPEN' ,'MANAGE' ,N'CRM-客人入場存貨提示' ,1),
         (23,'SMS_GRP_CRM_INV_SUN_PEOPLE_23' , 'SMS_CRM_INV_CUSTWINLOSS_OPEN' ,'MANAGE' ,N'CRM-客人入場存貨提示' ,1),
         (80,'SMS_GRP_CRM_INV_SUN_PEOPLE_80' , 'SMS_CRM_INV_CUSTWINLOSS_OPEN' ,'MANAGE' ,N'CRM-客人入場存貨提示' ,1),
         (43,'SMS_GRP_CRM_INV_SUN_PEOPLE_43' , 'SMS_CRM_INV_CUSTWINLOSS_OPEN' ,'MANAGE' ,N'CRM-客人入場存貨提示' ,1),
         (16,'SMS_GRP_CRM_INV_SUN_PEOPLE_16' , 'SMS_CRM_INV_CUSTWINLOSS_OPEN' ,'MANAGE' ,N'CRM-客人入場存貨提示' ,1),
         (86,'SMS_GRP_CRM_INV_SUN_PEOPLE_86' , 'SMS_CRM_INV_CUSTWINLOSS_OPEN' ,'MANAGE' ,N'CRM-客人入場存貨提示' ,1),
         (36,'SMS_GRP_CRM_INV_SUN_PEOPLE_36' , 'SMS_CRM_INV_CUSTWINLOSS_OPEN' ,'MANAGE' ,N'CRM-客人入場存貨提示' ,1)
END

--Insert data into [eUsrSMSGroupSet]
declare @sRowID					BIGINT = 0
declare @sLoopStart				INT = 1;

 DECLARE @sDataSet_SetUsrSMSGroupSet AS TABLE (
        wRowNum INT,
        RowID BIGINT, 
        wSMSGrp VARCHAR(50), 
        wAgentCodeIn VARCHAR(14), 
        wCustomerRid BIGINT, 
        wOutputType VARCHAR(10), 
        wStatus CHAR(1)
    );

 INSERT INTO @sDataSet_SetUsrSMSGroupSet(wRowNum,RowID,wSMSGrp ,wAgentCodeIn ,wCustomerRid ,wOutputType ,wStatus)
 VALUES  (1,0,'SMS_GRP_CRM_INV_SUN_PEOPLE_29' , NULL ,NULL ,N'SUNPEOPLE' ,'A'),
         (2,0,'SMS_GRP_CRM_INV_SUN_PEOPLE_21' , NULL ,NULL ,N'SUNPEOPLE' ,'A'),
         (3,0,'SMS_GRP_CRM_INV_SUN_PEOPLE_85' , NULL ,NULL ,N'SUNPEOPLE' ,'A'),
         (4,0,'SMS_GRP_CRM_INV_SUN_PEOPLE_27' , NULL ,NULL ,N'SUNPEOPLE' ,'A'),
         (5,0,'SMS_GRP_CRM_INV_SUN_PEOPLE_90' , NULL ,NULL ,N'SUNPEOPLE' ,'A'),
         (6,0,'SMS_GRP_CRM_INV_SUN_PEOPLE_40' , NULL ,NULL ,N'SUNPEOPLE' ,'A'),
         (7,0,'SMS_GRP_CRM_INV_SUN_PEOPLE_51' , NULL ,NULL ,N'SUNPEOPLE' ,'A'),
         (8,0,'SMS_GRP_CRM_INV_SUN_PEOPLE_25' , NULL ,NULL ,N'SUNPEOPLE' ,'A'),
         (9,0,'SMS_GRP_CRM_INV_SUN_PEOPLE_33' , NULL ,NULL ,N'SUNPEOPLE' ,'A'),
         (10,0,'SMS_GRP_CRM_INV_SUN_PEOPLE_34' , NULL ,NULL ,N'SUNPEOPLE' ,'A'),
         (11,0,'SMS_GRP_CRM_INV_SUN_PEOPLE_39' , NULL ,NULL ,N'SUNPEOPLE' ,'A'),
         (12,0,'SMS_GRP_CRM_INV_SUN_PEOPLE_10' , NULL ,NULL ,N'SUNPEOPLE' ,'A'),
         (13,0,'SMS_GRP_CRM_INV_SUN_PEOPLE_50' , NULL ,NULL ,N'SUNPEOPLE' ,'A'),
         (14,0,'SMS_GRP_CRM_INV_SUN_PEOPLE_28' , NULL ,NULL ,N'SUNPEOPLE' ,'A'),
         (15,0,'SMS_GRP_CRM_INV_SUN_PEOPLE_70' , NULL ,NULL ,N'SUNPEOPLE' ,'A'),
         (16,0,'SMS_GRP_CRM_INV_SUN_PEOPLE_18' , NULL ,NULL ,N'SUNPEOPLE' ,'A'),
         (17,0,'SMS_GRP_CRM_INV_SUN_PEOPLE_61' , NULL ,NULL ,N'SUNPEOPLE' ,'A'),
         (18,0,'SMS_GRP_CRM_INV_SUN_PEOPLE_23' , NULL ,NULL ,N'SUNPEOPLE' ,'A'),
         (19,0,'SMS_GRP_CRM_INV_SUN_PEOPLE_80' , NULL ,NULL ,N'SUNPEOPLE' ,'A'),
         (20,0,'SMS_GRP_CRM_INV_SUN_PEOPLE_43' , NULL ,NULL ,N'SUNPEOPLE' ,'A'),
         (21,0,'SMS_GRP_CRM_INV_SUN_PEOPLE_16' , NULL ,NULL ,N'SUNPEOPLE' ,'A'),
         (22,0,'SMS_GRP_CRM_INV_SUN_PEOPLE_86' , NULL ,NULL ,N'SUNPEOPLE' ,'A'),
         (23,0,'SMS_GRP_CRM_INV_SUN_PEOPLE_36' , NULL ,NULL ,N'SUNPEOPLE' ,'A');

    SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @sDataSet_SetUsrSMSGroupSet))
				BEGIN

					 BEGIN
					
						EXEC spa.GetRowId 10, 'eUsrSMSGroupSet', @sRowID OUTPUT					
				
						INSERT INTO 
							[dbo].[eUsrSMSGroupSet](RowID, wSMSGrp, wAgentCodeIn, wCustomerRid, wOutputType, wStatus)
						SELECT
								@sRowID, ds.wSMSGrp, ds.wAgentCodeIn, ds.wCustomerRid, ds.wOutputType, ds.wStatus
                               
						FROM
							@sDataSet_SetUsrSMSGroupSet ds
                         WHERE  wRowNum = @sLoopStart 
                      END
                            Set @sLoopStart = @sLoopStart + 1
                END


--Insert data into [eUsrSMSTel]
declare @sRowID_2					BIGINT = 0
declare @sLoopStart_2				INT = 1;

 DECLARE @sDataSet_SetUsrSMSTel AS TABLE (
        wRowNum INT,
        RowID BIGINT, 
		wAgentCodeIn VARCHAR(14), 
		wCustomerRid VARCHAR(14), 
		wType VARCHAR(10), 
		wUserLineGrp NVARCHAR(10), 
		wDialCode VARCHAR(5), 
		wTel VARCHAR(20), 
		wSMSGrp VARCHAR(50), 
		wSeq INT,
		wManageLvlAgentCodeIn VARCHAR(14), 
		wCountryCode CHAR(3),
		RecordState VARCHAR(1)
    );

 INSERT INTO @sDataSet_SetUsrSMSTel(wRowNum,RowID,wAgentCodeIn ,wCustomerRid,wType,wUserLineGrp,wDialCode,wTel,wSMSGrp,wSeq,wManageLvlAgentCodeIn,wCountryCode)
 VALUES  (1,0, NULL,NULL,'MANAGE','','',N'=bw5Lt','SMS_GRP_CRM_INV_SUN_PEOPLE_29' , 0 ,NULL ,NULL),
         (2,0, NULL,NULL,'MANAGE','','',N'=bw5Lp','SMS_GRP_CRM_INV_SUN_PEOPLE_21' , 0 ,NULL ,NULL),
         (3,0, NULL,NULL,'MANAGE','','',N'=bw5Lu','SMS_GRP_CRM_INV_SUN_PEOPLE_85' , 0 ,NULL ,NULL),
         (4,0, NULL,NULL,'MANAGE','','',N'=bw5Lv','SMS_GRP_CRM_INV_SUN_PEOPLE_27' , 0 ,NULL ,NULL),
         (5,0, NULL,NULL,'MANAGE','','',N'=bw5Lw','SMS_GRP_CRM_INV_SUN_PEOPLE_90' , 0 ,NULL ,NULL),
         (6,0, NULL,NULL,'MANAGE','','',N'=bw5Lq','SMS_GRP_CRM_INV_SUN_PEOPLE_40' , 0 ,NULL ,NULL),
         (7,0, NULL,NULL,'MANAGE','','',N'=bw5Lx','SMS_GRP_CRM_INV_SUN_PEOPLE_51' , 0 ,NULL ,NULL),
         (8,0, NULL,NULL,'MANAGE','','',N'=bw5Lr','SMS_GRP_CRM_INV_SUN_PEOPLE_25' , 0 ,NULL ,NULL),
         (9,0, NULL,NULL,'MANAGE','','',N'=bw5Ly','SMS_GRP_CRM_INV_SUN_PEOPLE_33' , 0 ,NULL ,NULL),
         (10,0,NULL,NULL,'MANAGE','','',N'=bw5Ly','SMS_GRP_CRM_INV_SUN_PEOPLE_34' , 0 ,NULL ,NULL),
         (11,0,NULL,NULL,'MANAGE','','',N'=bw5Ly','SMS_GRP_CRM_INV_SUN_PEOPLE_39' , 0 ,NULL ,NULL),
         (12,0,NULL,NULL,'MANAGE','','',N'=bw5Lo','SMS_GRP_CRM_INV_SUN_PEOPLE_10' , 0 ,NULL ,NULL),
         (13,0,NULL,NULL,'MANAGE','','',N'=bw5Lz','SMS_GRP_CRM_INV_SUN_PEOPLE_50' , 0 ,NULL ,NULL),
         (14,0,NULL,NULL,'MANAGE','','',N'=bw5L0','SMS_GRP_CRM_INV_SUN_PEOPLE_28' , 0 ,NULL ,NULL),
         (15,0,NULL,NULL,'MANAGE','','',N'=bw5L1','SMS_GRP_CRM_INV_SUN_PEOPLE_70' , 0 ,NULL ,NULL),
         (16,0,NULL,NULL,'MANAGE','','',N'=bw5L2','SMS_GRP_CRM_INV_SUN_PEOPLE_18' , 0 ,NULL ,NULL),
         (17,0,NULL,NULL,'MANAGE','','',N'=bw5L2','SMS_GRP_CRM_INV_SUN_PEOPLE_61' , 0 ,NULL ,NULL),
         (18,0,NULL,NULL,'MANAGE','','',N'=bw5L3','SMS_GRP_CRM_INV_SUN_PEOPLE_23' , 0 ,NULL ,NULL),
         (19,0,NULL,NULL,'MANAGE','','',N'=bw5L4','SMS_GRP_CRM_INV_SUN_PEOPLE_80' , 0 ,NULL ,NULL),
         (20,0,NULL,NULL,'MANAGE','','',N'=bw5L5','SMS_GRP_CRM_INV_SUN_PEOPLE_43' , 0 ,NULL ,NULL),
         (21,0,NULL,NULL,'MANAGE','','',N'=bw5Ls','SMS_GRP_CRM_INV_SUN_PEOPLE_16' , 0 ,NULL ,NULL),
         (22,0,NULL,NULL,'MANAGE','','',N'=bw5Ls','SMS_GRP_CRM_INV_SUN_PEOPLE_86' , 0 ,NULL ,NULL),
         (23,0,NULL,NULL,'MANAGE','','',N'=bw5L6','SMS_GRP_CRM_INV_SUN_PEOPLE_36' , 0 ,NULL ,NULL);

    SET @sLoopStart_2 = 1
				WHILE (@sLoopStart_2 <= (SELECT COUNT(*) FROM @sDataSet_SetUsrSMSTel))
				BEGIN

					 BEGIN
					
						EXEC spa.GetRowId 10, 'eUsrSMSTel', @sRowID_2 OUTPUT					
				
						INSERT INTO 
							[dbo].[eUsrSMSTel](RowID,wAgentCodeIn, wCustomerRid, wType, wUserLineGrp, wDialCode, wTel, wSMSGrp, wSeq, wManageLvlAgentCodeIn, wCountryCode)
						SELECT
									@sRowID_2,ds.wAgentCodeIn, ds.wCustomerRid, ds.wType, ds.wUserLineGrp, ds.wDialCode, ds.wTel, ds.wSMSGrp, ISNULL(ds.wSeq, 0), ds.wManageLvlAgentCodeIn, ds.wCountryCode
                               
						FROM
							@sDataSet_SetUsrSMSTel ds
                         WHERE  wRowNum = @sLoopStart_2
                      END
                            Set @sLoopStart_2 = @sLoopStart_2 + 1
                END
