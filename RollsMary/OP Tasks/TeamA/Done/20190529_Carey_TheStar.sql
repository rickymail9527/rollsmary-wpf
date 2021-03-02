SELECT * 
--UPDATE mc SET mc.wEName = 'The Star'
FROM dbo.mCompany AS mc WHERE mc.wCompNo = 53

SELECT * 
--UPDATE mclg SET mclg.wLineGrpCompCName = N'???????', mclg.wCompCName_IOU = N'???????', mclg.wLineGrpCompEName = 'The Star Suncity'
FROM dbo.mCompanyLineGrp AS mclg WHERE mclg.wCompNo = 53

SELECT * 
--UPDATE mc SET mc.wCName = N'????', mc.wShortName = N'????', mc.wEName = 'Cage The Star'
FROM dbo.mCage AS mc WHERE mc.wCompNo = 53

