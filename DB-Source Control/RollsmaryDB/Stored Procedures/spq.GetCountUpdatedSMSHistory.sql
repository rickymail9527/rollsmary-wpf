SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCountUpdatedSMSHistory]
(@pLatestUpdateTime DATETIME2)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 'RollsMary' AS DBName,
           ISNULL(eSD.wAgentCodeIn, '') AS AgentCodeIn,
           ISNULL(eSD.wTel, '') AS Tel,
           eSD.wSendDateTime AS SendDateTime,
           ISNULL(eS.wType,'') AS SMSType,
           CASE
               WHEN eS.wType IN ( 'SMS_TRANSFER_CENTRE' ) THEN
                   9990
               WHEN eS.wType IN ( 'SMS_IOUWARN' ) THEN
                   9991
               WHEN eS.wType IN ( 'SMS_IOU', 'SMS_IOURTN', 'SMS_IOURTN_FOREIGN', 'SMS_IOURTN_OPERATE',
                                  'SMS_IOU_HOLDCARD', 'SMS_IOURTN_HOLDCARD'
                                ) THEN
                   9992
               ELSE
                   IIF(ISNULL(eS.wCompNo, 0) = 0, 95, eS.wCompNo)
           END AS CompNo,
           eS.RowID AS MessageId,
           eSM.wMessage AS Message,
           'I' AS RecordState
    FROM RollsMary.dbo.eSMSDtl eSD
        INNER JOIN RollsMary.dbo.eSMS eS
            ON eSD.wRefRowID = eS.RowID
        INNER JOIN RollsMary.dbo.eSMSMessage eSM
            ON eSM.wRefRowID = eS.RowID
               AND eSD.wLang = eSM.wLang
    WHERE (ISNULL(eSD.wSMSProvider, '') <> 'INT')
          AND eSD.wSendSMS = 'Y'
          AND eS.wType NOT IN ( 'SMS_ONETIME_PW', 'SFV2_ONETIME_PASSWORD', 'SFV2_IVR_INPUT' )
          AND (ISNULL(eS.wSendType, '') <> 'MANAGE')
          AND eSD.wSendDateTime > @pLatestUpdateTime
    GROUP BY eSD.wAgentCodeIn,
             eSD.wTel,
             eSD.wSendDateTime,
             eS.wType,
             eS.wCompNo,
             eS.RowID,
             eSM.wLang,
             eSM.wMessage;
END;
GO
