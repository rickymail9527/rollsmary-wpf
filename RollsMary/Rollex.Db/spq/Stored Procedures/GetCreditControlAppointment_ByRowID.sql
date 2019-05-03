CREATE PROCEDURE [spq].[GetCreditControlAppointment_ByRowID]
(
	@pRowID BIGINT
)
AS
BEGIN 
	SET NOCOUNT ON;
	
	SELECT 
		RowID,
        wSeq,
        wDate,
        wAgentCodeIn,
        wType,
        wAmount,
        wAppointmentContent,
        wUpdBy,
        wUpdDt
	From dbo.eCreditControlAppointment ecca
	WHERE 
		ecca.RowID = @pRowID
	
END