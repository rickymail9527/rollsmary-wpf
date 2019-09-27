DECLARE @UsrRecord XML=(SELECT RowID = 0, FlowType = 'MANAGE', UserLineGrp = '', 
                               DialCode = '', wSunPeopleID AS Tel, 
                                                           SMSGrp = 'SMS_GRP_SUNPEOPLE_MD_TRIP', 
                                                           Seq = 0, SunBinding = 'N', RefTable = 'wTeam',  
                                                           RowID AS RefRID,RecipientType = 5, IsHoldable = 'N',
                                                           RecordState = 'I' 
                FROM RollsMary.dbo.mteam AS ust FOR XML RAW('Record'), ROOT('DataSet'))
EXEC [spa].[SetUsrSMSTel] @UsrRecord,10,null,@pErrCode=0, @pErrMsg='', @pRtnTable= 'Y'