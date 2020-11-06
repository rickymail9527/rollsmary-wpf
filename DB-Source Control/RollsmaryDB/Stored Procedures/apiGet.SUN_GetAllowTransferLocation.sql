SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAllowTransferLocation]
(	
	@pAgentCodeIn		VARCHAR(14)=''
	, @pCurrCode		VARCHAR(3)
)
AS
BEGIN

	SELECT mc.wLocation FROM mAgentBal bal 
	INNER JOIN dbo.mCompany mc
	ON bal.wCompNo = mc.wCompNo
	WHERE bal.wAgentCodeIn = @pAgentCodeIn
	AND bal.wCurrCode = @pCurrCode
	AND bal.wStoreCashChip > 0 
	GROUP BY mc.wLocation
	ORDER BY 
		CASE WHEN mc.wLocation = 'australia' THEN 4
			WHEN mc.wLocation = 'cambodia' THEN 6
			WHEN mc.wLocation = 'korea' THEN 3
			WHEN mc.wLocation = 'macau' THEN 1
			WHEN mc.wLocation = 'philippines' THEN 2
			WHEN mc.wLocation = 'vietnam' THEN 5
			ELSE 7 END 
		
END







GO
