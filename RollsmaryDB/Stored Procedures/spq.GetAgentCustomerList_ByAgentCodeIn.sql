SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetAgentCustomerList_ByAgentCodeIn]
(
	@pAgentCodeIn varchar(14),
	@pType char(1) = ''
)
AS
BEGIN
	SET NOCOUNT ON

	--SELECT ma.wAgentCodeIn, ma.wAgentCode_Display, ma.wCName, ma.wEName, ma.wType
	--FROM dbo.mAgent ma
	--WHERE ((ma.wUpLvlAgentCodeIn = @pAgentCodeIn AND ma.wType = 'AUTH') OR (ma.wAgentCodeIn = @pAgentCodeIn AND ma.wType = 'AGENT'))
	--AND ma.wStatus = 'A'

	SELECT mc.RowID, mc.wCustCName, mc.wCustEName, mc.wAgentCodeIn, mc.wUpdDt
	FROM dbo.mCustomer mc
	WHERE mc.wAgentCodeIn = @pAgentCodeIn
	ORDER BY mc.wUpdDt DESC
END
GO
