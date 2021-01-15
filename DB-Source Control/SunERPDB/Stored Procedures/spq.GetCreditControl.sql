SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControl]
/*
	Description:
	************

	Remarks: 
	********
	
	Example Execution:
	******************
	EXEC [spq].[GetCreditControl] '1000010180'

	*/
     @pAgentCodeIn VARCHAR(14)
AS
BEGIN
	SET NOCOUNT ON;
    /*
	DECLARE @sResult TABLE
	(
		AgentCodeIn				VARCHAR(14), 
		CrtTimestamp			datetime2(7), 
		CrtBy					BIGINT, 
		Remark					NVARCHAR(3000),
		Summary					NVARCHAR(3000)
	)
	*/
	DECLARE 		
	@sAgentCodeIn VARCHAR(14) = @pAgentCodeIn;

	SELECT AgentCodeIn ,
           CrtTimestamp ,
           CrtBy ,
           Remark,
		   Summary
		   FROM dbo.CreditControl WHERE AgentCodeIn = @sAgentCodeIn
		   AND RecStatus = 'A'

END
GO
