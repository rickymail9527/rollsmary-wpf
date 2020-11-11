SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCompEnquiryTel] @pCompNo INT = 0
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH cteAllUsrSMSTel AS
    (
        SELECT eust.RowID,
               eust.wDialCode AS DialCode,
               eust.wTel      AS Tel,
               eust.wType     AS Type,
               eust.wSMSGrp   AS SMSGrp
        FROM RollsMary.dbo.eUsrSMSTel AS eust WITH (NOLOCK)
		WHERE eust.wStatus <> 'T'
    -- UNION ALL
    -- SELECT RowID, wDialCode, wTel, wType, wSMSGrp FROM arch.vwUsrSMSTel AS vust WITH (nolock)
    )
    SELECT '+' + eus.DialCode + '-' + eus.Tel AS Tel
    FROM cteAllUsrSMSTel AS eus
    WHERE eus.Type = 'MANAGE'
          AND eus.SMSGrp = 'SMS_GRP_MANAGE_ENQUIRYTEL_' + CAST(@pCompNo AS VARCHAR(10));
END;


GO
