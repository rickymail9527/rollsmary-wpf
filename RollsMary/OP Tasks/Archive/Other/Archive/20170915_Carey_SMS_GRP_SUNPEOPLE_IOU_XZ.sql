
DECLARE @sUsrSMSTelXml XML

SET @sUsrSMSTelXml = 
(SELECT 0 AS RowID, 'I' AS RecordState,
NULL AS wAgentCodeIn, NULL AS wCustomerRid, 'MANAGE' AS wType, '' AS wUserLineGrp, 'SMS_GRP_SUNPEOPLE_IOU_Z' AS wSMSGrp, NULL AS wManageLvlAgentCodeIn,
'' AS  wDialCode, 
--'=bw53w' AS wTel--UAT
'=bw5D3' AS wTel
FOR XML RAW('Record'), ROOT('DataSet'))

SELECT @sUsrSMSTelXml

EXEC [spa].[SetUsrSMSTel]
	    @pXML		    = @sUsrSMSTelXml,
	    @pMainCompNo	= 10,
	    @pNonceToken	= null, 
	    @pErrCode		= null,
	    @pErrMsg		= null,
		@pRtnTable		= 'N'

SET @sUsrSMSTelXml = 
(SELECT 0 AS RowID, 'I' AS RecordState,
NULL AS wAgentCodeIn, NULL AS wCustomerRid, 'MANAGE' AS wType, '' AS wUserLineGrp, 'SMS_GRP_SUNPEOPLE_IOU_X' AS wSMSGrp, NULL AS wManageLvlAgentCodeIn,
'' AS  wDialCode, 
--'=bw53w' AS wTel--UAT
'=bw5D3' AS wTel
FOR XML RAW('Record'), ROOT('DataSet'))

SELECT @sUsrSMSTelXml

EXEC [spa].[SetUsrSMSTel]
	    @pXML		    = @sUsrSMSTelXml,
	    @pMainCompNo	= 10,
	    @pNonceToken	= null, 
	    @pErrCode		= null,
	    @pErrMsg		= null,
		@pRtnTable		= 'N'