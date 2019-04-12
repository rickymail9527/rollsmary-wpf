INSERT INTO dbo.mUsrSMSGroup
(
    --RowID - this column value is auto-generated
    wCompNo,
    wSMSGrp,
    wSMSType,
    wType,
    wDesc,
    wSeq
)
SELECT wCompNo,
'SMS_GRP_SUNPEOPLE_PLACE_AUSTRALIA',
'SMS_PLACE_LOCATION',
'MANAGE',
N'澳洲客戶數據及行程追蹤',
1
 FROM dbo.mCompany mc WHERE mc.wLocation = 'australia'

 DECLARE @sUsrSMSGroupSetXml XML

 SET @sUsrSMSGroupSetXml = 
(SELECT 0 AS RowID, 'SMS_GRP_SUNPEOPLE_PLACE_AUSTRALIA' AS wSMSGrp,NULL AS wAgentCodeIn, NULL AS wCustomerRid, 'SUNPEOPLE' AS wOutputType, 'A' AS wStatus, 'I' AS RecordState
FOR XML RAW('Record'), ROOT('DataSet'))

EXEC [spa].[SetUsrSMSGroupSet]
	    @pXML		    = @sUsrSMSGroupSetXml,
	    @pMainCompNo	= 10,
	    @pNonceToken	= null, 
	    @pErrCode		= null,
	    @pErrMsg		= null,
		@pRtnTable		= 'N'


DECLARE @sUsrSMSTelXml XML

SET @sUsrSMSTelXml = 
(SELECT 0 AS RowID, 'I' AS RecordState,
NULL AS wAgentCodeIn, NULL AS wCustomerRid, 'MANAGE' AS wType, '' AS wUserLineGrp, 'SMS_GRP_SUNPEOPLE_PLACE_AUSTRALIA' AS wSMSGrp, NULL AS wManageLvlAgentCodeIn,
'' AS  wDialCode, 
'=bw5CT' AS wTel
FOR XML RAW('Record'), ROOT('DataSet'))

SELECT @sUsrSMSTelXml

EXEC [spa].[SetUsrSMSTel]
	    @pXML		    = @sUsrSMSTelXml,
	    @pMainCompNo	= 10,
	    @pNonceToken	= null, 
	    @pErrCode		= null,
	    @pErrMsg		= null,
		@pRtnTable		= 'N'
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------