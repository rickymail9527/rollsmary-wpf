SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerByPitTranRID](
	/*
		exec [spq].[GetCustomerByPitTranRID] 10000000010011,'1600031718'
	*/
	@pPitTranRID			BIGINT,
	@pAgentCodeIn			VARCHAR(14)
)

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE
	@sPitTranRID			BIGINT = @pPitTranRID,
	@sAgentCodeIn			VARCHAR(14) = @pAgentCodeIn

/*
	DECLARE @sResult TABLE (
		CustomerRID				BIGINT,
		CustName				NVARCHAR(50),
		CustNickname			NVARCHAR(50),
		AgentRowID				BIGINT,
		AgentCode				NVARCHAR(20),
		AgentCodeIn				VARCHAR(14),
		AgentCodeDisplay		NVARCHAR(30),
		AgentCName				NVARCHAR(50),
		UpdBy 					BIGINT,
	)	
	--*/
	
	;WITH cteAgent AS (
		SELECT TOP 1 a.RowID, 
	    a.wAgentCode AS AgentCode, 
		a.wAgentCodeIn AS AgentCodeIn, 
		a.wAgentCode_Display AS AgentCodeDisplay, 
		a.wCName AS CName
	FROM [RollsMary].dbo.mAgent a
	WHERE  a.wAgentCodeIn=@sAgentCodeIn
	AND wStatus='A'AND wType = 'AGENT'
	)

	SELECT c.RowID AS CustomerRID, c.CustName, c.NickName AS CustNickname, ca.RowID AS AgentRowID, ca.AgentCode, ca.AgentCodeIn, ca.AgentCodeDisplay, ca.CName AS AgentCName, ptc.UpdBy 
	FROM dbo.Customer c 
	INNER JOIN dbo.PitTranCust ptc ON ptc.PitTranRID = @sPitTranRID AND ptc.ReferRID = c.RowID
	INNER JOIN cteAgent ca ON ca.AgentCodeIn = @sAgentCodeIn

	 




END






GO
