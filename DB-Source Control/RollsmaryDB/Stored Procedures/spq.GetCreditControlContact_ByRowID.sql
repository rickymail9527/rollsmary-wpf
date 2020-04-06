SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlContact_ByRowID]
(
	@pRowID			BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;
    
	With cteAllCreditControlContact AS (
		SELECT RowID, wSeq, wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift, wPeriodCodeIn, wAgentCodeIn, wContactPersonRID, 
		wRefNo, wType, wCallNo, wLocation, wContactDate, wIOURefNo, wResponse, wSolution, wRemark, wFollowDateTime, 
		wAppointmentDate, wSolutionExpDate, wStatus, wIOUOutstanding, wIOUOutstandingF, wIOUOutstandingY, wIOUOverdue, wPenalty, 
		wUpdBy, wUpdDt, wAppointmentStatus, wSolutionExtDay, wResponseStatus, wExpContactDate, wCannotContactDate, 
		wAppointmentDay, wIsNotice, wIsSolution, wIsFailSolution, wIsCreditContract, wIsCashCheckNotice, wIsCheckNotice, 
		wIsPromissoryNote, wIsCheck FROM dbo.eCreditControlContact AS eccc WITH (nolock)
		UNION ALL
		SELECT RowID, wSeq, wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift, wPeriodCodeIn, wAgentCodeIn, wContactPersonRID, 
		wRefNo, wType, wCallNo, wLocation, wContactDate, wIOURefNo, wResponse, wSolution, wRemark, wFollowDateTime, 
		wAppointmentDate, wSolutionExpDate, wStatus, wIOUOutstanding, wIOUOutstandingF, wIOUOutstandingY, wIOUOverdue, wPenalty, 
		wUpdBy, wUpdDt, wAppointmentStatus, wSolutionExtDay, wResponseStatus, wExpContactDate, wCannotContactDate, 
		wAppointmentDay, wIsNotice, wIsSolution, wIsFailSolution, wIsCreditContract, wIsCashCheckNotice, wIsCheckNotice, 
		wIsPromissoryNote, wIsCheck FROM arch.vwCreditControlContact AS vccc WITH (nolock)
	)
	SELECT
		*,
		wIOUOutstadningTTL = wIOUOutstanding + wIOUOutstandingF + wIOUOutstandingY
	FROM
		cteAllCreditControlContact
    WHERE
    	RowID = @pRowID
END


GO
