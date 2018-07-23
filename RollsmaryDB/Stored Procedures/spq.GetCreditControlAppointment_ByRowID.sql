SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlAppointment_ByRowID]
(
	@pRowID BIGINT
)
AS
BEGIN 
	SET NOCOUNT ON;
	
	WITH cteAllCreditControlAppointment AS (
		SELECT RowID, wSeq, wDate, wAgentCodeIn, wType, wAmount, wAppointmentContent, wUpdBy, wUpdDt FROM dbo.eCreditControlAppointment AS ecca WITH (nolock)
		UNION ALL
		SELECT RowID, wSeq, wDate, wAgentCodeIn, wType, wAmount, wAppointmentContent, wUpdBy, wUpdDt FROM arch.vwCreditControlAppointment AS vcca WITH (nolock)
	)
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
	From cteAllCreditControlAppointment ecca
	WHERE 
		ecca.RowID = @pRowID
	
END 
GO
