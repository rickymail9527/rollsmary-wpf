UPDATE mqn
SET mqn.wAnalyseCmd = 'SELECT m.RowID, m.wDate, m.wShift, m.wCurDateTime, m.wAgentCodeIn, m.wCustomerID, m.wSessionID, m.wRollTranID, m.wType, m.wRequestStatus, m.wRollingStatus, m.wResponse, m.wUpdDt, m.wRolling, m.wExtNo, m.wCompNo, m.wOperateType, m.wCallBackStatus, m.wCreditType, m.wCustomerRid, m.wTelSMS, m.wCurrCode, m.wUpdby, m.wInProgress, m.wActivationDt FROM dbo.mCustomerTelebetLog m WHERE m.wType IN (''RESERVATION'', ''BUYCHIP'', ''BUYCHIPONCE'')'
--select *
FROM dbo.mQueryNotification mqn
WHERE mqn.RowID = 10031