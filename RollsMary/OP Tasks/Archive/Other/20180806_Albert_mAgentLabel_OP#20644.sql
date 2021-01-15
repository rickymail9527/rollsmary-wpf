
BEGIN TRAN
SELECT * FROM mAgentLabel
--UPDATE mAgentLabel SET wBackGroundColorA = '#808080', wBackGroundColorB = '#808080' 
WHERE wDepartmentCD = 'HOUSEKEEPER' AND wLabelCode = 'DENY_CONTACT'

COMMIT TRAN



