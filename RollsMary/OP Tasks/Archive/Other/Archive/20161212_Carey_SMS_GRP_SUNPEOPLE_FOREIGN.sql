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
 VALUES
 (
     -- RowID - bigint
     0, -- wCompNo - int
     'SMS_GRP_SUNPEOPLE_FOREIGN', -- wSMSGrp - varchar
     'SMS_FOREIGN_MANAGE', -- wSMSType - varchar
     'MANAGE', -- wType - varchar
     N'海外團SMS', -- wDesc - nvarchar
     1 -- wSeq - int
 )

 DECLARE @sUsrSMSGroupSetXml xml

SET @sUsrSMSGroupSetXml = 
(SELECT 0 AS RowID, 'SMS_GRP_SUNPEOPLE_FOREIGN' AS wSMSGrp,NULL AS wAgentCodeIn, NULL AS wCustomerRid, 'SUNPEOPLE' AS wOutputType, 'A' AS wStatus, 'I' AS RecordState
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
NULL AS wAgentCodeIn, NULL AS wCustomerRid, 'MANAGE' AS wType, '' AS wUserLineGrp, 'SMS_GRP_SUNPEOPLE_FOREIGN' AS wSMSGrp, NULL AS wManageLvlAgentCodeIn,
'' AS  wDialCode, 
'=bw56D' AS wTel
FOR XML RAW('Record'), ROOT('DataSet'))

SELECT @sUsrSMSTelXml

EXEC [spa].[SetUsrSMSTel]
	    @pXML		    = @sUsrSMSTelXml,
	    @pMainCompNo	= 10,
	    @pNonceToken	= null, 
	    @pErrCode		= null,
	    @pErrMsg		= null,
		@pRtnTable		= 'N'