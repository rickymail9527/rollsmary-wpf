SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[CheckIfHoldSMS]
(
    @pSMSType  VARCHAR(50) = '',
    @pReferRID BIGINT = 0,
    @pXML      XML = NULL -- Other Data, if any
)
AS
BEGIN
    SET NOCOUNT ON;

	DECLARE @IsHold CHAR(1) = 'N'

    IF (@pSMSType IN ( 'PITTRAN', 'PITTRAN_TRIP' ))
    BEGIN
        SELECT @IsHold = CAST((CASE WHEN (ISNULL(emn.wOnSiteContactBy, 0) = 0 AND ISNULL(emn.wIsAbsent, 'Y') = 'Y') THEN 'Y' ELSE 'N' END) AS CHAR(1))
        FROM dbo.PitTran                        AS ecwlt
        INNER JOIN RollsMary.dbo.eRollTran      AS ert
            ON ert.wTranNo = ecwlt.RollTranNo
        INNER JOIN RollsMary.dbo.mAgentFollow   AS maf
            ON ert.wAgentCodeIn = maf.wAgentCodeIn
               AND maf.wStatus = 'A'
               AND maf.wYearMth = ''
        INNER JOIN RollsMary.dbo.mDepartment    AS md
            ON maf.wDeptRid = md.RowID
               AND md.wCode = 'DEVELOP'
        LEFT JOIN RollsMary.dbo.eMDContactNotes AS emn
            ON emn.wRollTranNo = ecwlt.RollTranNo
        WHERE ecwlt.PlayType <> 'TEL'
              AND ecwlt.PlayType <> 'TEL_RM'
              AND GETDATE() > '2018-07-01 11:00'
              AND ecwlt.RowID = @pReferRID;
    END;
    ELSE
    BEGIN
        SELECT @IsHold = 'N';
    END;

	SELECT ISNULL(@IsHold, 'N') AS IsHoldSend;
END;


GO
