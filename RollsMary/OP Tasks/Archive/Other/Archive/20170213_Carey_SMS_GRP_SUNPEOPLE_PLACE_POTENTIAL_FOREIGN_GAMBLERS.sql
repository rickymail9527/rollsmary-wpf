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
     'SMS_GRP_SUNPEOPLE_PLACE_POTENTIAL_FOREIGN_GAMBLERS', -- wSMSGrp - varchar
     'SMS_PLACE_POTENTIAL_FOREIGN_GAMBLERS', -- wSMSType - varchar
     'MANAGE', -- wType - varchar
     N'場面巨額訊息(海外玩家)', -- wDesc - nvarchar
     1 -- wSeq - int
 )

 DECLARE @sUsrSMSGroupSetXml xml

SET @sUsrSMSGroupSetXml = 
(SELECT 0 AS RowID, 'SMS_GRP_SUNPEOPLE_PLACE_POTENTIAL_FOREIGN_GAMBLERS' AS wSMSGrp,NULL AS wAgentCodeIn, NULL AS wCustomerRid, 'SUNPEOPLE' AS wOutputType, 'A' AS wStatus, 'I' AS RecordState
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
NULL AS wAgentCodeIn, NULL AS wCustomerRid, 'MANAGE' AS wType, '' AS wUserLineGrp, 'SMS_GRP_SUNPEOPLE_PLACE_POTENTIAL_FOREIGN_GAMBLERS' AS wSMSGrp, NULL AS wManageLvlAgentCodeIn,
'' AS  wDialCode, 
--'=bw54h' AS wTel
'=bw59F' AS wTel
FOR XML RAW('Record'), ROOT('DataSet'))

SELECT @sUsrSMSTelXml

EXEC [spa].[SetUsrSMSTel]
	    @pXML		    = @sUsrSMSTelXml,
	    @pMainCompNo	= 10,
	    @pNonceToken	= null, 
	    @pErrCode		= null,
	    @pErrMsg		= null,
		@pRtnTable		= 'N'