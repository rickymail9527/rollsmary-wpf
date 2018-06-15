SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentAssistance]
(
	@pAgentCodeIn	AS VARCHAR(14)
)
AS
BEGIN
	SELECT  wAgentCodeIn, wBdGroup, wPriResponseStaff, wPriResponseTel, wSecResponseStaff, wSecResponseTel, wMarketResponseStaff, wMarketResponseTel, wOverseaResponseStaff
		,wOverseaResponseTel, wSenseResponseStaff, wSenseResponseTel, wMainResponseStaff, wMainResponseTel, wUpdBy, wUpdDt 
		FROM dbo.mAgentAssistance
		WHERE wAgentCodeIn = @pAgentCodeIn;
END
GO
