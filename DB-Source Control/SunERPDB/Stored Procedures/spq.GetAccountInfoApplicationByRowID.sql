SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAccountInfoApplicationByRowID](
/*

*/
	@pAccountInfoApplicationRid	BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;
	
	SELECT aia.RowID,
           aia.CompNo,
           aia.CageCodeIn,
           aia.AgentUpdateJson,
           aia.AgentExtUpdateJson,
           aia.AgentAuthAccessJson,
           aia.SensitiveAlteredStr,
           aia.AllAlteredStr,
           aia.AllAlteredManageStr,
           aia.NegativeSMSJson,
           aia.AgentTypeSMSStr,
		   aa.ExaminedBy,
		   aa.AgentCodeIn,
		   aa.RowID AS AgentAppRowID,
		   aia.AgentTelUpdateJson
	FROM dbo.AccountInfoApplication aia
	INNER JOIN dbo.AgentApplication AS aa ON aa.AppRID = aia.RowID AND aa.RecType = 'ACCTINFO_APP'
	WHERE aia.RowID = @pAccountInfoApplicationRid
END 




GO
