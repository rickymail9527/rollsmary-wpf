

SELECT * 
--UPDATE mlu SET wTitle = N'特批'
FROM dbo.mLookUp mlu WHERE mlu.wCode = 'BOSS_SPECIAL'

SELECT * 
--UPDATE mlu SET wLabelTitle = N'特批'
FROM dbo.mAgentLabel mlu WHERE mlu.wLabelCode = 'BOSS_SPECIAL'



IF NOT EXISTS( SELECT * FROM dbo.mAgentLabel mal WHERE mal.wLabelCode = 'NO_FOLLOW')
BEGIN
	INSERT into mAgentLabel values('zh-TW', 'DEVELOP', '', 'NO_FOLLOW', 270, N'新開戶未開工', '#7f7f7f', '#7f7f7f', '#FFFFFF')
END

IF NOT EXISTS( SELECT * FROM dbo.mAgentLabel mal WHERE mal.wLabelCode = 'STATUS_RECOVER')
BEGIN
	insert into mAgentLabel values('zh-TW', 'DEVELOP', '', 'STATUS_RECOVER', 270, N'復甦×', '#8bd053', '#8bd053', '#FFFFFF')
END