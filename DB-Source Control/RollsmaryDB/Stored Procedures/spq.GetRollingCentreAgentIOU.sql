SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spq].[GetRollingCentreAgentIOU]
	/*
		版面:一條龍管理修改->離場
	*/
	@pAgentCodeIn AS VARCHAR(14) = NULL,
	@pRateType AS CHAR (1),
	@pCurrCode AS VARCHAR(3) = NULL
	
AS
	SET NOCOUNT ON;
	BEGIN

		SELECT * FROM mAgentIOU 
		WHERE wAgentCodeIn = @pAgentCodeIn
		AND wRateType = @pRateType
		AND (
			 (@pRateType = 'D' AND wCurrCode = @pCurrCode)
			 OR
			 (@pRateType = 'M' AND wSourceCurrCode = @pCurrCode)
			 )
	END
GO
