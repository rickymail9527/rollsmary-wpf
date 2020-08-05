--mUsrSMSGroup Update
INSERT INTO dbo.mUsrSMSGroup
(
    wCompNo,
    wSMSGrp,
    wSMSType,
    wType,
    wDesc,
    wSeq
)
VALUES
(   0,   -- wCompNo - int
    'SMS_GRP_AGENTUPD',  -- wSMSGrp - varchar(50)
    'SMS_AGENTUPD',  -- wSMSType - varchar(50)
    'AGENT',  -- wType - varchar(10)
    N'戶口修改', -- wDesc - nvarchar(50)
    0    -- wSeq - int
    )
--mSMSLexL3 Update
INSERT INTO dbo.mSMSLexL3
(
    wSMSLex3Id,
    wTemplateType,
    wLang,
    wRecipientType,
    wTemplateName,
    wTemplateDesc,
    wValue
)
VALUES
(   0,   -- wSMSLex3Id - int
    'SMS_AGENTUPD',  -- wTemplateType - varchar(50)
    'zh-TW',  -- wLang - varchar(10)
    1,   -- wRecipientType - int
    N'txtAgentTelSMS_AgentUpd', -- wTemplateName - nvarchar(40)
    N'戶口修改號碼', -- wTemplateDesc - nvarchar(100)
    N'戶口修改號碼'  -- wValue - nvarchar(3000)
    )



