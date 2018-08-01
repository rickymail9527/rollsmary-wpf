SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentCredit_tags]
(
	/*
		SUN CRM 1.5 GetAgentCredit_tags

		exec [apiGet].[SUNCRM_GetAgentCredit_tags] '1000010180'
	*/

	@pAgentCodeIn AS VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @ResultData TABLE (
	--	wAgentCodeIn VARCHAR(14),
	--	wLabel NVARCHAR(20),
	--	wSeq INT,
	--	wTextColor VARCHAR(20),
	--	wBGColor VARCHAR(20),
	--	wTitle NVARCHAR(100)
	--	);

	--SELECT * FROM @ResultData
	--RETURN

	--exec [spq].[GetAgentCreditLabel] '1000010180'
	EXEC spq.GetAgentCreditLabel  @pAgentCodeIn 
END

GO
