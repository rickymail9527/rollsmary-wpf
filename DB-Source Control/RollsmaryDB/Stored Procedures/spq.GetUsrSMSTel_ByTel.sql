SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetUsrSMSTel_ByTel]
	@pAgentCodeIn VARCHAR(20),
	@pTel VARCHAR(20)
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteUsrSMSTel AS (
		SELECT eust.wStatus
		FROM dbo.eUsrSMSTel AS eust WITH (NOLOCK)
		WHERE eust.wStatus <> 'T'
		AND eust.wAgentCodeIn = @pAgentCodeIn
		AND eust.wTel = @pTel
		AND eust.wSMSGrp = 'TEL_GRP_APP'
	)
	SELECT ust.wStatus
	FROM cteUsrSMSTel ust
END
GO
