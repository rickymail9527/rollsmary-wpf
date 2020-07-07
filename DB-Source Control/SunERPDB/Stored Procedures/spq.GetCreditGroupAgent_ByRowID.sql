SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditGroupAgent_ByRowID]
	-- EXEC spq.GetCreditGroupAgent_ByRowID 10000000010000
	/*
	OP 38358 戶口列表增加例會討論分類設定
	*/
	@pRowID		BIGINT
AS
BEGIN
	SET NOCOUNT ON;
	/*
		Create @result Table(
			RowID BIGINT, 
			GroupRID BIGINT, 
			CrtTimestamp DATETIME2(7), 
			AgentCodeIn  VARCHAR(14),			
			RecStatus CHAR(1), 		
			UpdBy BIGINT, 
			UpdDT DATETIME2(7),
			AgentCodeDisplay NVARCAHR(30)
		)
	--*/

	DECLARE @sRowID		BIGINT = @pRowID
	
	SELECT cga.RowID,
           cga.GroupRID,
           cga.CrtTimestamp,
           cga.AgentCodeIn,
           cga.RecStatus,
           cga.UpdBy,
           cga.UpdDT ,
		   ma.wAgentCode_Display AS AgentCodeDisplay
		   FROM dbo.CreditGroupAgent AS cga
		   INNER JOIN RollsMary.dbo.mAgent AS ma
		   ON ma.wAgentCodeIn = cga.AgentCodeIn		   
		   WHERE cga.RowID = @sRowID

END
	
GO
