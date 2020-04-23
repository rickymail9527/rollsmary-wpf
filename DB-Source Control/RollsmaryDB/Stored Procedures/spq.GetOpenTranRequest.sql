SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOpenTranRequest] @pRowID BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    SELECT otr_t.RowID,
           otr_t.wCompNo,
           otr_t.wCageCodeIn,
           otr_t.wCurDateTime,
           otr_t.wTranType,
           otr_t.wAgentCodeIn,
           otr_t.wCustomerRid,
           otr_t.wMDUsrRid,
           otr_t.wStatus,
           otr_t.wRemark,
           otr_t.wSysRemark,
           otr_t.wCurrCode,
           otr_t.wAmount,
           otr_t.wAction,
           otr_t.wOperator,
           otr_t.wShowType,
           otr_t.wIsRead,
           otr_t.wIsIVR,
           otr_t.wIVRAuthBy,
           otr_t.wIVRAuthDt,
           otr_t.wCageAuthBy,
           otr_t.wGUID,
           otr_t.wUpdBy,
           otr_t.wUpdDt,
           'N' AS RecordState,
		   otr_t.wCageUpdBy,
		   otr_t.wCageUpdDt
    FROM dbo.eOpenTranRequest otr_t
    WHERE @pRowID = otr_t.RowID;
END;
GO
