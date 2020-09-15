SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerRelate_ByCustomerRID]
	@pCustomerRID	BIGINT = 0
	/*
	OP 37002
	管理實名客人

	EXEC [spq].[GetCustomerRelate_ByCustomerRID] 10000000010002
	*/
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;



DECLARE @sCustomerRID VARCHAR(14) = @pCustomerRID

	/*
	DECLARE @sResult TABLE (
		CustomerRID		BIGINT, 
		AgentCodeIn		VARCHAR(14), 
		AgentCodeOld	NVARCHAR(20),
		AgentCName		NVARCHAR(50),
		IDNo			VARCHAR(50),
		BirthDate		DATE,
		RecStatus		CHAR(1), 
		RecType			VARCHAR(20),
		
	)
	--*/

	SELECT cr.CustomerRID,
           cr.AgentCodeIn,
		   ma.wAgentCode_Old AS AgentCodeOld,
		   ma.wCName AS AgentCName,
		   ma.wIDNo AS IDNo,
		   ma.wBirthDate AS BirthDate,
           cr.RecStatus,
           cr.RecType
		   FROM dbo.CustomerRelate AS cr
		   INNER JOIN RollsMary.dbo.mAgent AS ma
		   ON ma.wAgentCodeIn = cr.AgentCodeIn
		   WHERE cr.CustomerRID = @sCustomerRID
		   AND cr.RecStatus = 'A'
  

END


GO
