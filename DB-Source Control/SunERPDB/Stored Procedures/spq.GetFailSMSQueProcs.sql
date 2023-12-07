SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetFailSMSQueProcs]
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
    BEGIN TRANSACTION;

    SELECT ep.RowID,
           ep.CompNo,
           ep.SMSType,
           ep.ReferRID,
           ep.UUID,
           ep.JsonRequest,
           ep.JsonContent,
           ep.RecStatus,
           ep.CrtDT,
           ep.CrtBy,
           ep.CrtDT,
           ep.UpdBy,
           ep.Response,
           ep.Priority,
           ep.ActionDT
    FROM dbo.SMSQueProcs AS ep WITH (NOLOCK)
    WHERE (ep.RecStatus = 'F'
	OR (ep.FailCount > 0 AND ep.RecStatus = 'O'))
	ORDER BY ep.Priority, ep.CrtDT;

    COMMIT;
END;



GO
