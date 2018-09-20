IF NOT EXISTS
(
    SELECT 1
    FROM dbo.mUsrSMSGroup AS musg
    WHERE musg.wSMSGrp = 'SMS_GRP_MDMONITORLST_AGENT_NOTSTANDARDCONTACT'
          AND musg.wSMSType = 'SMS_MDMONITORLST_AGENT_NOTSTANDARDCONTACT'
          AND musg.wType = 'MANAGE'
)
    INSERT INTO dbo.mUsrSMSGroup
    (
        wCompNo,
        wSMSGrp,
        wSMSType,
        wType,
        wDesc,
        wSeq
    )
    VALUES
    (0, 'SMS_GRP_MDMONITORLST_AGENT_NOTSTANDARDCONTACT', 'SMS_MDMONITORLST_AGENT_NOTSTANDARDCONTACT', 'MANAGE', N'代理業績不達標', 1);

IF NOT EXISTS
(
    SELECT 1
    FROM dbo.mUsrSMSGroup AS musg
    WHERE musg.wSMSGrp = 'SMS_GRP_MDMONITORLST_AGENT_DINNERMEETING'
          AND musg.wSMSType = 'SMS_MDMONITORLST_AGENT_DINNERMEETING'
          AND musg.wType = 'MANAGE'
)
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
    (0, 'SMS_GRP_MDMONITORLST_AGENT_DINNERMEETING', 'SMS_MDMONITORLST_AGENT_DINNERMEETING', 'MANAGE', N'玩家業績不達標', 1);

IF NOT EXISTS
(
    SELECT 1
    FROM dbo.mUsrSMSGroup AS musg
    WHERE musg.wSMSGrp = 'SMS_GRP_MDMONITORLST_PLAYER_DINNERMEETING'
          AND musg.wSMSType = 'SMS_MDMONITORLST_PLAYER_DINNERMEETING'
          AND musg.wType = 'MANAGE'
)
    INSERT INTO dbo.mUsrSMSGroup
    (
        wCompNo,
        wSMSGrp,
        wSMSType,
        wType,
        wDesc,
        wSeq
    )
    VALUES
    (0, 'SMS_GRP_MDMONITORLST_PLAYER_DINNERMEETING', 'SMS_MDMONITORLST_PLAYER_DINNERMEETING', 'MANAGE', N'玩家 約見/飯局名單', 1);

IF NOT EXISTS
(
    SELECT 1
    FROM dbo.mUsrSMSGroup AS musg
    WHERE musg.wSMSGrp = 'SMS_GRP_MDMONITORLST_PLAYER_NOTSTANDARDCONTACT'
          AND musg.wSMSType = 'SMS_MDMONITORLST_PLAYER_NOTSTANDARDCONTACT'
          AND musg.wType = 'MANAGE'
)
    INSERT INTO dbo.mUsrSMSGroup
    (
        wCompNo,
        wSMSGrp,
        wSMSType,
        wType,
        wDesc,
        wSeq
    )
    VALUES
    (0, 'SMS_GRP_MDMONITORLST_PLAYER_NOTSTANDARDCONTACT', 'SMS_MDMONITORLST_PLAYER_NOTSTANDARDCONTACT', 'MANAGE', N'代理 約見/飯局名單', 1);

/************************************************************************************************************************************************/

DECLARE @sUsrSMSGroupSetXml XML;

SET @sUsrSMSGroupSetXml =
(
    SELECT *
    FROM
    (
        SELECT 0 AS RowID,
               'SMS_GRP_MDMONITORLST_AGENT_NOTSTANDARDCONTACT' AS wSMSGrp,
               NULL AS wAgentCodeIn,
               NULL AS wCustomerRid,
               'SUNPEOPLE' AS wOutputType,
               'A' AS wStatus,
               'I' AS RecordState
        UNION
        SELECT 0 AS RowID,
               'SMS_GRP_MDMONITORLST_AGENT_DINNERMEETING' AS wSMSGrp,
               NULL AS wAgentCodeIn,
               NULL AS wCustomerRid,
               'SUNPEOPLE' AS wOutputType,
               'A' AS wStatus,
               'I' AS RecordState
        UNION
        SELECT 0 AS RowID,
               'SMS_GRP_MDMONITORLST_PLAYER_DINNERMEETING' AS wSMSGrp,
               NULL AS wAgentCodeIn,
               NULL AS wCustomerRid,
               'SUNPEOPLE' AS wOutputType,
               'A' AS wStatus,
               'I' AS RecordState
        UNION
        SELECT 0 AS RowID,
               'SMS_GRP_MDMONITORLST_PLAYER_NOTSTANDARDCONTACT' AS wSMSGrp,
               NULL AS wAgentCodeIn,
               NULL AS wCustomerRid,
               'SUNPEOPLE' AS wOutputType,
               'A' AS wStatus,
               'I' AS RecordState
    ) AS d
    FOR XML RAW('Record'), ROOT('DataSet')
);

--SELECT @sUsrSMSGroupSetXml;

EXEC spa.SetUsrSMSGroupSet @pXML = @sUsrSMSGroupSetXml,
                           @pMainCompNo = 10,
                           @pNonceToken = NULL,
                           @pErrCode = NULL,
                           @pErrMsg = NULL,
                           @pRtnTable = 'N';

/************************************************************************************************************************************************/

DECLARE @sUsrSMSTelXml XML;

SET @sUsrSMSTelXml =
(
    SELECT *
    FROM
    (
        SELECT 0 AS RowID,
               'I' AS RecordState,
               NULL AS wAgentCodeIn,
               NULL AS wCustomerRid,
               'MANAGE' AS wType,
               '' AS wUserLineGrp,
               'SMS_GRP_MDMONITORLST_AGENT_NOTSTANDARDCONTACT' AS wSMSGrp,
               NULL AS wManageLvlAgentCodeIn,
               '' AS wDialCode,
               '=bw585' AS wTel
        UNION
        SELECT 0 AS RowID,
               'I' AS RecordState,
               NULL AS wAgentCodeIn,
               NULL AS wCustomerRid,
               'MANAGE' AS wType,
               '' AS wUserLineGrp,
               'SMS_GRP_MDMONITORLST_AGENT_DINNERMEETING' AS wSMSGrp,
               NULL AS wManageLvlAgentCodeIn,
               '' AS wDialCode,
               '=bw5Kg' AS wTel
        UNION
        SELECT 0 AS RowID,
               'I' AS RecordState,
               NULL AS wAgentCodeIn,
               NULL AS wCustomerRid,
               'MANAGE' AS wType,
               '' AS wUserLineGrp,
               'SMS_GRP_MDMONITORLST_PLAYER_DINNERMEETING' AS wSMSGrp,
               NULL AS wManageLvlAgentCodeIn,
               '' AS wDialCode,
               '=bw5Kh' AS wTel
        UNION
        SELECT 0 AS RowID,
               'I' AS RecordState,
               NULL AS wAgentCodeIn,
               NULL AS wCustomerRid,
               'MANAGE' AS wType,
               '' AS wUserLineGrp,
               'SMS_GRP_MDMONITORLST_PLAYER_NOTSTANDARDCONTACT' AS wSMSGrp,
               NULL AS wManageLvlAgentCodeIn,
               '' AS wDialCode,
               '=bw58A' AS wTel
    ) AS d
    FOR XML RAW('Record'), ROOT('DataSet')
);

--SELECT @sUsrSMSTelXml;

EXEC spa.SetUsrSMSTel @pXML = @sUsrSMSTelXml,
                      @pMainCompNo = 10,
                      @pNonceToken = NULL,
                      @pErrCode = NULL,
                      @pErrMsg = NULL,
                      @pRtnTable = 'N';