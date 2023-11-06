SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCountUpdatedSMSHistory]
(@pLatestUpdateTime DATETIME2)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 'SUNERP' AS DBName,
           ISNULL(SD.AgentCodeIn, '') AS AgentCodeIn,
           ISNULL(SD.Tel, '') AS Tel,
           SD.SendDateTime AS SendDateTime,
           ISNULL(S.[Type], '') AS SMSType,
           CASE
               WHEN S.[Type] IN ( 'SMS_TRANSFER_CENTRE' ) THEN
                   9990
               WHEN S.[Type] IN ( 'SMS_IOUWARN' ) THEN
                   9991
               WHEN S.[Type] IN ( 'SMS_IOU', 'SMS_IOURTN', 'SMS_IOURTN_FOREIGN', 'SMS_IOURTN_OPERATE',
                                  'SMS_IOU_HOLDCARD', 'SMS_IOURTN_HOLDCARD'
                                ) THEN
                   9992
               ELSE
                   IIF(ISNULL(S.CompNo, 0) = 0, 95, S.CompNo)
           END AS CompNo,
           S.RowID AS MessageId,
           SM.Message AS Message,
           'I' AS RecordState
    FROM SUNERP.dbo.SMSDtl SD
        INNER JOIN SUNERP.dbo.SMS S
            ON SD.RefRowID = S.RowID
        INNER JOIN SUNERP.dbo.SMSMessage SM
            ON SM.RefRowID = S.RowID
               AND SD.Lang = SM.Lang
    WHERE (ISNULL(SD.SMSProvider, '') <> 'INT')
          AND SD.SendSMS = 'Y'
          AND S.[Type] NOT IN ( 'SMS_ONETIME_PW', 'SFV2_ONETIME_PASSWORD', 'SFV2_IVR_INPUT' ) --AND wLineGrp = '' 
          AND (ISNULL(S.SendType, '') <> 'MANAGE')
          AND SD.SendDateTime > @pLatestUpdateTime
    GROUP BY SD.AgentCodeIn,
             SD.Tel,
             SD.SendDateTime,
             S.[Type],
             S.CompNo,
             S.RowID,
             SM.Lang,
             SM.[Message];
END;
GO
