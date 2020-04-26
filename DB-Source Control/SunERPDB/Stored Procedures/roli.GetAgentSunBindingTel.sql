SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [roli].[GetAgentSunBindingTel]
	@pAgentCodeIn		VARCHAR(14)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sAgentCodeIn		VARCHAR(14) = @pAgentCodeIn
	/*
	DECLARE @sResult TABLE (		
		AgentCodeIn		VARCHAR(14) ,
		DialCode		VARCHAR(5),
		Tel				VARCHAR(20),
		Seq				INT,
		CountryCode		CHAR(3)
	)
	--*/
	SELECT 
		eust.wAgentCodeIn AS AgentCodeIn,
		eust.wDialCode AS DialCode,
		eust.wTel AS Tel,
		eust.wSeq AS Seq,
		eust.wCountryCode AS CountryCode
	FROM RollsMary.dbo.eUsrSMSTel eust
	WHERE
		eust.wAgentCodeIn = @sAgentCodeIn
		AND eust.wSMSGrp = 'TEL_GRP_APP'
		AND eust.wStatus <> 'T'

END
GO
