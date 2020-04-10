SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [roli].[GetAgentAccFormTranByFormNumber]
/*
	Description:
	************
	This SP is used to get RowID and AgentType by FormNumber

	Remarks: 
	********
	
	Example Execution:
	******************
	EXEC [roli].[GetAgentAccFormTranByFormNumber]	@pFormNumber = 10000000010192
	
	*/
    -- inputs here
	@pFormNumber VARCHAR(20) = ''

AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
	@sFormNumber VARCHAR(20) = @pFormNumber;

	/*
	DECLARE @sResult TABLE (
		RowID			BIGINT, 
		AgentType		VARCHAR(10),
		AgentCodeOld	NVARCHAR(20),
		CName			NVARCHAR(50)

	)
	--*/
	
	;WITH cteAgentAccFormTran AS (
	SELECT RowID,
	AgentType,
	AgentCodeOld,
	aaft.AgentXML.value('(/DataSet/Record/@wCName)[1]','nvarchar(50)') AS CName ,
	aaft.AgentXML.value('(/DataSet/Record/@wGroupNo)[1]','nvarchar(15)') AS GroupNo ,
	aaft.AgentXML.value('(/DataSet/Record/@wIsShareGrp)[1]','varchar(1)') AS IsShareGrp ,
	aaft.AgentXML.value('(/DataSet/Record/@wAgentNo)[1]','nvarchar(20)') AS AgentNo ,
	aaft.AgentXML.value('(/DataSet/Record/@wShareGrp)[1]','nvarchar(10)') AS ShareGrp 
	FROM dbo.AgentAccFormTran aaft WHERE FormNumber = @pFormNumber
	),
	cteAgentCode_Old AS (
	 SELECT caacft.RowID, caacft.ShareGrp + caacft.AgentNo AS AgentCode_Old 
	 FROM cteAgentAccFormTran caacft 
	 WHERE ISNULL(caacft.GroupNo, '') != '' 
	 AND ISNULL(caacft.AgentCodeOld, '') = '' 
	 AND caacft.IsShareGrp != 'Y' 
	)

	SELECT caaft.RowID,
		   caaft.AgentType,
		   ISNULL(caco.AgentCode_Old, caaft.AgentCodeOld) AS AgentCodeOld,
		   caaft.CName
	FROM cteAgentAccFormTran caaft
	LEFT JOIN cteAgentCode_Old caco
		ON caco.RowID = caaft.RowID;

 
END


GO
