/*------------------------------------------------------------------------
	1 SMSFlowSet
---------------------------------------------------------------------------*/
DECLARE @sUsrSMSFlowSetXml xml

SET @sUsrSMSFlowSetXml = 
(SELECT 
	0  AS RowID, -- bigint
    'CF_APPLICATION_SUMMARY' AS SMSType, -- varchar(50)
    'CF_APPLICATION_SUMMARY' AS TemplateType, -- varchar(50)
    'MANAGE' AS FlowType, -- varchar(10)
    'A' AS RecStatus, -- char(1)
    'N' AS FollowTeamStatus, -- char(1)
    'N' AS FollowUsrStatus, -- char(1)
    N'' AS LineGrp, -- nvarchar(10)
    '' AS DeptCode, -- varchar(30)
    5 AS RecipientType, -- int
    'N' AS FollowIsMain, -- char(1)
    '' AS Sender, -- varchar(50)
	'I' AS RecordState
FOR XML RAW('Record'), ROOT('DataSet'))

DECLARE @pErrCode INT,
        @pErrMsg NVARCHAR(200);
EXEC spa.SetSMSFlowSet @pXML = @sUsrSMSFlowSetXml,                 -- xml
                       @pMainCompNo = 99,             -- int
                       @pTestMode = 0,               -- int
                       @pNonceToken = '',            -- varchar(64)
                       @pErrCode = @pErrCode OUTPUT, -- int
                       @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)


/*------------------------------------------------------------------------
	2 UsrSMSGroup
---------------------------------------------------------------------------*/
 INSERT INTO dbo.UsrSMSGroup
 (
     --RowID - this column value is auto-generated
     CompNo,
     SMSGrp,
     SMSType,
     FlowType,
     Description,
     Seq,
	 QueryStr
 )
 VALUES
 (
     -- RowID - bigint
     0, -- wCompNo - int
     'SMS_GRP_CF_APPLICATION_SUMMARY', -- wSMSGrp - varchar
     'CF_APPLICATION_SUMMARY', -- wSMSType - varchar
     'MANAGE', -- wType - varchar
     N'監控訊息 - 查數易戶口查詢操作', -- wDesc - nvarchar
     1, -- wSeq - int
	 ''
 )


/*------------------------------------------------------------------------
	3 UsrSMSGroupSet
---------------------------------------------------------------------------*/
 DECLARE @sUsrSMSGroupSetXml xml

SET @sUsrSMSGroupSetXml = 
(SELECT 0 AS RowID, 'SMS_GRP_CF_APPLICATION_SUMMARY' AS SMSGrp, NULL AS AgentCodeIn, NULL AS CustomerRid, 'SUNPEOPLE' AS OutputType, 'A' AS RecStatus, 'I' AS RecordState
FOR XML RAW('Record'), ROOT('DataSet'))

DECLARE @pErrCode1 INT,
        @pErrMsg1 NVARCHAR(200);
EXEC [spa].[SetUsrSMSGroupSet] @pXML = @sUsrSMSGroupSetXml,                  -- xml
                               @pMainCompNo = 10,              -- int
                               @pNonceToken = '',             -- varchar(64)
                               @pErrCode = @pErrCode1 OUTPUT, -- int
                               @pErrMsg = @pErrMsg1 OUTPUT,   -- nvarchar(200)
                               @pRtnTable = 'N'                -- char(1)

SELECT @pErrMsg1

--DECLARE @pReturnRID BIGINT;
--EXEC spa.GetRowID @pCompNo = 10,                    -- int
--                  @pTableName = 'UsrSMSGroupSet',                -- varchar(50)
--                  @pReturnRID = @pReturnRID OUTPUT -- bigint


--EXEC util.RecalSequences @pTableName = N'UsrSMSGroupSet' -- nvarchar(2000)



/*------------------------------------------------------------------------
	4 UsrSMSTelXml
---------------------------------------------------------------------------*/
DECLARE @sUsrSMSTelXml XML

SET @sUsrSMSTelXml = 
(SELECT 0 AS RowID, 'I' AS RecordState,
NULL AS AgentCodeIn, NULL AS CustomerRid, 'MANAGE' AS FlowType, '' AS UserLineGrp, 'SMS_GRP_CF_APPLICATION_SUMMARY' AS SMSGrp, NULL AS ManageLvlAgentCodeIn, 0 AS Seq, 'N' AS SunBinding, 5 AS RecipientType, 'N' AS IsHoldable,
'' AS  DialCode, 
'=bw53x' AS Tel  --UAT
--'=bw5IO' AS wTel --LIVE
FOR XML RAW('Record'), ROOT('DataSet'))

SELECT @sUsrSMSTelXml

EXEC [spa].[SetUsrSMSTel]
	    @pXML		    = @sUsrSMSTelXml,
	    @pMainCompNo	= 10,
	    @pNonceToken	= null, 
	    @pErrCode		= null,
	    @pErrMsg		= null,
		@pRtnTable		= 'N'
SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO