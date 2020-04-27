SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
Create PROCEDURE [apiGet].[SUN_GetAllowTransferLocation]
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
	
END







GO
