SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDV4CreditControlContactLabel]
(@pAgentCodeIn AS VARCHAR(14))
AS
BEGIN

    SET NOCOUNT ON;

    WITH cteLastContact AS
    (
        SELECT MAX(eccc.wSeq) AS wMaxSeq
        FROM dbo.eCreditControlContact AS eccc
        WHERE eccc.wAgentCodeIn = @pAgentCodeIn
    )
    SELECT eccc.RowID AS wCCCRid,
           mal.wLabelCode,
           mal.wSeqNo,
           mal.wLabelTitle,
           mal.wBackGroundColorA,
           mal.wBackGroundColorB,
           mal.wForeGroundColor
    FROM dbo.eCreditControlContactDtl AS ecccd
    INNER JOIN dbo.eCreditControlContact AS eccc
        ON eccc.RowID = ecccd.wContactRID
    INNER JOIN cteLastContact AS clc
        ON clc.wMaxSeq = eccc.wSeq
    LEFT JOIN dbo.mAgentLabel AS mal
        ON mal.wLabelCode = ecccd.wLabel
	WHERE wLabelCode IS NOT NULL;
END;

GO
