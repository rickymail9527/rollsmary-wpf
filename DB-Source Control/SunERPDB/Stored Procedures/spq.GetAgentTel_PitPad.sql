SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentTel_PitPad]
/*
	Description:
	************
	This SP is used to get tel no of agent for pitpad

	Remarks: 
	********
	
	Example Execution:
	******************
	-- 1000049462
	-- EXEC spq.GetAgentTel_PitPad	'1000049462'

	*/
    @pAgentCodeIn VARCHAR(14)
AS
BEGIN

	DECLARE @sAgentCodeIn INT = @pAgentCodeIn
	
	SELECT TOP(1)
		eust.wAgentCodeIn AS AgentCodeIn, 
		eust.wTel AS Tel ,
		eust.wDialCode AS DialCode
	FROM Rollsmary.dbo.eUsrSMSTel eust
	WHERE 
		eust.wAgentCodeIn = @sAgentCodeIn
		AND eust.wSMSGrp = 'TEL_GRP_TEL' 
		--AND eust.wStatus <> 'T'
	ORDER BY eust.wSeq

END
GO
