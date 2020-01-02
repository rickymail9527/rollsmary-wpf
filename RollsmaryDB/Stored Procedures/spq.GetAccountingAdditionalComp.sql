SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAccountingAdditionalComp] @pRowID BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    SELECT aac_t.RowID,
           aac_t.wCompNo,
           aac_t.wCurrCode,
           aac_t.wCompCName,
           aac_t.wLocationGrp,
           aac_t.wEffectYearMth,
           aac_t.wExpiryYearMth,
           aac_t.wType,
           aac_t.wGroup,
           aac_t.wStatus,
           aac_t.wCrtBy,
           aac_t.wCrtDt,
           aac_t.wUpdBy,
           aac_t.wUpdDt,
           'N' AS RecordState
    FROM dbo.mAccountingAdditionalComp aac_t
    WHERE @pRowID = aac_t.RowID;
END;
GO
