SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [roli].[GetAgentSunBindingTel]
	@pAgentCodeIn		VARCHAR(14)
AS
BEGIN
	SET NOCOUNT ON;
	-- OP#40947 激活APP QR code 生成後3分鐘內有效，QR code使用後便會無效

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
	LEFT JOIN dbo.FinanceAppsLoginInfo fali
		ON fali.AgentCodeIn = eust.wAgentCodeIn
		AND fali.DialCode = eust.wDialCode
		AND fali.Tel = eust.wTel
		AND fali.IsActive = 'Y'
	WHERE
		eust.wAgentCodeIn = @sAgentCodeIn
		AND eust.wSMSGrp = 'TEL_GRP_APP'
		AND eust.wStatus <> 'T'
		AND fali.AgentCodeIn IS NULL

END
GO
