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
    'SMS_GRP_SUNPEOPLE_ROLLING', -- wSMSGrp - varchar
    'SMS_ROLLING_CASH',		   -- wSMSType - varchar
    'MANAGE',				   -- wType - varchar
    N'現金轉碼',				   -- wDesc - nvarchar
    1					   -- wSeq - int
),
(
    -- RowID - bigint
    0,					   -- wCompNo - int
    'SMS_GRP_SUNPEOPLE_ROLLING', -- wSMSGrp - varchar
    'SMS_ROLLING_CASH_RTN',	   -- wSMSType - varchar
    'MANAGE',				   -- wType - varchar
    N'現金退碼',				   -- wDesc - nvarchar
    2					   -- wSeq - int
),
(
    -- RowID - bigint
    0,					   -- wCompNo - int
    'SMS_GRP_SUNPEOPLE_ROLLING', -- wSMSGrp - varchar
    'SMS_TABLEROLL',		   -- wSMSType - varchar
    'MANAGE',				   -- wType - varchar
    N'轉碼及上下數',				   -- wDesc - nvarchar
    3					   -- wSeq - int
);

/************************************************************************************************************************************************/

DECLARE @sUsrSMSGroupSetXml XML;

SET @sUsrSMSGroupSetXml = (	SELECT
						    0 AS RowID,
						    'SMS_GRP_SUNPEOPLE_ROLLING' AS wSMSGrp,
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
					    'SMS_GRP_SUNPEOPLE_ROLLING' AS wSMSGrp,
					    NULL AS wManageLvlAgentCodeIn,
					    '' AS wDialCode,
					    '=bw5D4' AS wTel /** LIVE : =bw5D4 **/
					FOR XML RAW('Record'), ROOT('DataSet')
				 );

EXEC [spa].[SetUsrSMSTel]
    @pXML = @sUsrSMSTelXml,
    @pMainCompNo = 10,
    @pNonceToken = NULL,
    @pErrCode = NULL,
    @pErrMsg = NULL,
    @pRtnTable = 'N';