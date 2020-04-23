SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwCreditControlContact]
AS
SELECT
    eccc.RowID,
    eccc.wSeq,
    eccc.wCompNo,
    eccc.wCageCodeIn,
    eccc.wCurDateTime,
    eccc.wDate,
    eccc.wShift,
    eccc.wPeriodCodeIn,
    eccc.wAgentCodeIn,
    eccc.wContactPersonRID,
    eccc.wRefNo,
    eccc.wType,
    eccc.wCallNo,
    eccc.wLocation,
    eccc.wContactDate,
    eccc.wIOURefNo,
    eccc.wResponse,
    eccc.wSolution,
    eccc.wRemark,
    eccc.wFollowDateTime,
    eccc.wAppointmentDate,
    eccc.wSolutionExpDate,
    eccc.wStatus,
    eccc.wIOUOutstanding,
    eccc.wIOUOutstandingF,
    eccc.wIOUOutstandingY,
    eccc.wIOUOverdue,
    eccc.wPenalty,
    eccc.wUpdBy,
    eccc.wUpdDt,
    eccc.wAppointmentStatus,
    eccc.wSolutionExtDay,
    eccc.wResponseStatus,
    eccc.wExpContactDate,
    eccc.wCannotContactDate,
    eccc.wAppointmentDay,
    eccc.wIsNotice,
    eccc.wIsSolution,
    eccc.wIsFailSolution,
    eccc.wIsCreditContract,
    eccc.wIsCashCheckNotice,
    eccc.wIsCheckNotice,
    eccc.wIsPromissoryNote,
    eccc.wIsCheck
FROM [RollsMary].[dbo].eCreditControlContact AS eccc
WHERE 1 = 0;








GO
