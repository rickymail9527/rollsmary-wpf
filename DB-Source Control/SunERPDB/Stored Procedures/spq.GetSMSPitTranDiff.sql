SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSPitTranDiff]
(
    @pPitTranRID AS BIGINT,
    @pUUID AS       VARCHAR(30)
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sIsTableUp CHAR(1),
            @sTableUpAmt NUMERIC(18, 4),
            @sRolling NUMERIC(18, 4),
            @sWinLoss NUMERIC(18, 4);

    WITH cteOldRec AS
    (
        SELECT ROW_NUMBER() OVER (ORDER BY pts.CrtTimestamp DESC) AS RN,
               pts.IsTableUp,
               pts.TableUpAmt
        FROM dbo.PitTranSeat AS pts
        WHERE pts.PitTranRID = @pPitTranRID
              AND pts.UUID < @pUUID
    )
    SELECT @sIsTableUp  = cor.IsTableUp,
           @sTableUpAmt = cor.TableUpAmt
    FROM cteOldRec AS cor
    WHERE cor.RN = 1;

    WITH cteOldRec AS
    (
        SELECT ROW_NUMBER() OVER (ORDER BY pts.CrtTimestamp DESC) AS RN,
               pts.Rolling,
               pts.WinLoss
        FROM dbo.PitTranRoll AS pts
        WHERE pts.PitTranRID = @pPitTranRID
              AND pts.UUID < @pUUID
    )
    SELECT @sRolling = cor.Rolling,
           @sWinLoss = cor.WinLoss
    FROM cteOldRec AS cor
    WHERE cor.RN = 1;

    WITH ctePreUpdBy AS
    (
        SELECT ROW_NUMBER() OVER (ORDER BY pts.CrtTimestamp DESC) AS RN,
               pts.CheckInSMS,
               pts.CheckOutSMS,
               pts.EditSMS,
               pts.AddCapitalSMS,
               pts.PotentialSMS,
               pts.FollowSMS,
               pts.UpdBy,
               pts.UpdDT
        FROM dbo.PitTranSMS AS pts
        WHERE pts.PitTranRID = @pPitTranRID
              AND pts.UUID < @pUUID
              AND
              (
                  pts.CheckInSMS = 'Y'
                  OR pts.CheckOutSMS = 'Y'
                  OR pts.AddCapitalSMS = 'Y'
              )
    ),
         cteOldRec AS
    (
        SELECT ROW_NUMBER() OVER (ORDER BY ptl.UpdDT DESC) AS RN,
               ptl.OperateType,
               ptl.AgentType,
			   ptl.PitAuthType,
               ptl.CapitalRemark,
               ptl.LeaveRemark,
               ptl.CurrCode,
               ptl.CustName,
			   ptl.CustType,
			   ptl.CustBirthDate,
               ptl.StartDT,
               ptl.EndDT,
               CAST('' AS NVARCHAR(4000))                  AS SMSRemark,
               CAST('' AS CHAR(1))                         AS RecStatus
        FROM dbo.PitTranLog AS ptl
        WHERE ptl.PitTranRID = @pPitTranRID
              AND ptl.UUID < @pUUID
    )
    SELECT cor.OperateType,
           cor.AgentType,
		   cor.PitAuthType,
           cor.CapitalRemark,
           cor.LeaveRemark,
           cor.CurrCode,
           cor.CustName,
		   cor.CustType,
		   cor.CustBirthDate,
           cor.StartDT,
           cor.EndDT,
           cor.SMSRemark,
           cor.RecStatus,
           @sIsTableUp  AS IsTableUp,
           @sTableUpAmt AS TableUpAmt,
           @sRolling    AS Rolling,
           @sWinLoss    AS WinLoss,
           prb.CheckInSMS,
           prb.CheckOutSMS,
           prb.EditSMS,
           prb.AddCapitalSMS,
           prb.PotentialSMS,
           prb.FollowSMS,
           prb.UpdBy,
           prb.UpdDT,
           mu.wCName    AS UpdByCName,
           mu.wUsrId    AS UsrId
    FROM ctePreUpdBy              AS prb
    INNER JOIN Rollsmary.dbo.mUsr AS mu
        ON mu.RowID = prb.UpdBy
    LEFT JOIN cteOldRec           AS cor
        ON prb.RN = cor.RN
    WHERE prb.RN = 1;

END;






GO
