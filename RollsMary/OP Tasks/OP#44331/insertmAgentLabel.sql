-- insertmAgentLabel.sql
USE [RollsMary]
BEGIN
INSERT INTO dbo.mAgentLabel
(
[wLang],
[wDepartmentCD]   ,
[wLineGrp] ,
[wLabelCode] ,
[wSeqNo] ,
[wLabelTitle]  ,
[wBackGroundColorA]  ,
[wBackGroundColorB] ,
[wForeGroundColor] 
)
VALUES 
('zh-TW', 'HOUSEKEEPER', '', 'FIELD_SERVICE', 310 , N'只提供現場服務','#BDD7EE','#BDD7EE','#000000'),
('zh-TW', 'HOUSEKEEPER', '', 'LANGUAGE_SERVICE', 310 , N'語言不通可接觸','#FFE699','#FFE699','#000000')
END

SELECT * 
FROM dbo.mAgentLabel AS al
WHERE al.wLabelCode IN ('HOUSEKEEPER')

