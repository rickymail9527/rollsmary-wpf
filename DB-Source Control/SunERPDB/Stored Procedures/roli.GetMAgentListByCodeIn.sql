SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [roli].[GetMAgentListByCodeIn]
/*
	Description:
	************
	This SP is used for a internal API in rolipad-server

	Remarks: 
	********
	
	Example Execution:
	******************
	EXEC SUNERP.roli.GetMAgentListByCodeIn	@pAgentCodeIn,
											@pErrCode = '',
											@pErrMsg = ''			
*/
	@pAgentCodeIn	VARCHAR(14)
AS
BEGIN
    SELECT 
		RowID,
		wShareGrp,
		wGroupNo,
		wAgentLevel,
		wLineGrp
	FROM RollsMary.dbo.mAgent
	WHERE wAgentCodeIn = @pAgentCodeIn
END
GO
