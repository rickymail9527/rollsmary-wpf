INSERT INTO dbo.mUsrSMSGroup (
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
    0,					   -- wCompNo - int
    'SMS_GRP_SUNPEOPLE_CUSTWINLOSS_GAMBLERS_TRIP_V2', -- wSMSGrp - varchar
    'SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2',		   -- wSMSType - varchar
    'MANAGE',				   -- wType - varchar
    N'SunPeople 新玩家TRIP訊息',		   -- wDesc - nvarchar
    1					   -- wSeq - int
);

/************************************************************************************************************************************************/

DECLARE @sUsrSMSGroupSetXml XML;

SET @sUsrSMSGroupSetXml = (	SELECT
						    0 AS RowID,
						    'SMS_GRP_SUNPEOPLE_CUSTWINLOSS_GAMBLERS_TRIP_V2' AS wSMSGrp,
						    NULL AS wAgentCodeIn,
						    NULL AS wCustomerRid,
						    'SUNPEOPLE' AS wOutputType,
						    'A' AS wStatus,
						    'I' AS RecordState
						FOR XML RAW('Record'), ROOT('DataSet')
					 );

EXEC [spa].[SetUsrSMSGroupSet]
    @pXML = @sUsrSMSGroupSetXml,
    @pMainCompNo = 10,
    @pNonceToken = NULL,
    @pErrCode = NULL,
    @pErrMsg = NULL,
    @pRtnTable = 'N';

/************************************************************************************************************************************************/

DECLARE @sUsrSMSTelXml XML;

SET @sUsrSMSTelXml = (	SELECT
					    0 AS RowID,
					    'I' AS RecordState,
					    NULL AS wAgentCodeIn,
					    NULL AS wCustomerRid,
					    'MANAGE' AS wType,
					    '' AS wUserLineGrp,
					    'SMS_GRP_SUNPEOPLE_CUSTWINLOSS_GAMBLERS_TRIP_V2' AS wSMSGrp,
					    NULL AS wManageLvlAgentCodeIn,
					    '' AS wDialCode,
					    '=bw53w' AS wTel
					FOR XML RAW('Record'), ROOT('DataSet')
				 );

EXEC [spa].[SetUsrSMSTel]
    @pXML = @sUsrSMSTelXml,
    @pMainCompNo = 10,
    @pNonceToken = NULL,
    @pErrCode = NULL,
    @pErrMsg = NULL,
    @pRtnTable = 'N';