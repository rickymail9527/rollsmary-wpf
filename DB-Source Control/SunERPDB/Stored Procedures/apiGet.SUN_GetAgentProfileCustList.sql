SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAgentProfileCustList](
	@pAgentCodeIn	VARCHAR(14) = ''
	/*
		版面：個人化設定Api-->12.Get Agent Profile Cust List獨立客人批額列表getAgentProfileCustList
		
		EXEC [apiGet].[SUN_GetAgentProfileCustList] '1000010180'
	*/
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT cr.AgentCodeIn, cr.CustomerRID, CONCAT(c.CustName,IIF(ISNULL(c.NickName,'') = '','',CONCAT('(',c.NickName,')'))) AS CustName
	FROM dbo.CustomerRelate cr WITH(NOLOCK)
	INNER JOIN dbo.Customer c ON c.RowID = cr.CustomerRID
	WHERE cr.AgentCodeIn = @pAgentCodeIn AND
		  cr.RecStatus = 'A' AND
		  c.RecStatus = 'A'
END
GO
