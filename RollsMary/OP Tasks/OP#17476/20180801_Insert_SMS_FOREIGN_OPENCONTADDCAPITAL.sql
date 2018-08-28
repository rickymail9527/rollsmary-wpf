IF NOT EXISTS
(
    SELECT 1
    FROM dbo.mUsrSMSGroup AS musg
    WHERE musg.wSMSType = 'SMS_FOREIGN_OPENCONTADDCAPITAL'
)
BEGIN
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
    ( 0, 'SMS_GRP_MANAGE_FOREIGN_TOUR', 'SMS_FOREIGN_OPENCONTADDCAPITAL', 'MANAGE', N'加彩續場', 1 ), 
    ( 0, 'SMS_GRP_ROLLING', 'SMS_FOREIGN_OPENCONTADDCAPITAL', 'AGENT', N'加彩續場', 3 );

END;