SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSDtl_Queue] @pRowId BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
    BEGIN TRANSACTION;

    SELECT sd.RowID,
           sd.RefRowID,
           sd.AgentCodeIn,
           sd.Tel,
           sd.SendDateTime,
           sd.RecStatus,
           sd.TranID,
           sd.ReportDateTime,
           sd.DoneDateTime,
           sd.Lang,
           sd.SeqNo,
           sd.AppsID,
           sd.AppsStatus,
           sd.AppReadStatus,
           sd.SendSMS,
           sd.SMSProvider,
           sd.Archive
    FROM dbo.SMSDtl AS sd
    WHERE sd.RowID = @pRowId;

    COMMIT;
END;
GO
