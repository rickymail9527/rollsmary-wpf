SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwCreditControlAppointment]
AS
SELECT
    ecca.RowID,
    ecca.wSeq,
    ecca.wDate,
    ecca.wAgentCodeIn,
    ecca.wType,
    ecca.wAmount,
    ecca.wAppointmentContent,
    ecca.wUpdBy,
    ecca.wUpdDt
FROM [RollsMary].[dbo].eCreditControlAppointment AS ecca
WHERE 1 = 0;








GO
