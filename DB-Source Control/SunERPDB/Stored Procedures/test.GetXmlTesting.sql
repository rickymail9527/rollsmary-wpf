SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetXmlTesting]
/*
	Description:
	************
	This SP 

	Remarks: 
	********
	
	Example Execution:
	******************

	*/
   
AS
BEGIN
    
	SELECT
	AgentData AS TestingXml
	FROM sunerp.dbo.AgentAccFormTranLog
	WHERE RowID = 80000000010000

END
GO
