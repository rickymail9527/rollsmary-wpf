SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditBadDebtExcludeLst]
	/*
		壞帳白名單列表List
		exec [spq].[GetCreditBadDebtExcludeLst]		
	*/
AS
BEGIN 
	SET NOCOUNT ON;

	/*
		DECLARE @RtnResult TABLE  (
			RowID					BIGINT,
			AgentCodeIn				VARCHAR(14),
			AgentCodeDisplay		NVARCHAR(30),
			AgentName				NVARCHAR(100),
			UpdDT					DATETIME2(7),
			UpdBy					BIGINT,
			UpdByName				NVARCHAR(30)
		)
	--*/

	SELECT
		cbdel.RowID,
		cbdel.AgentCodeIn,
		ma.wAgentCode_Display AS AgentCodeDisplay,
		ma.wCName + CASE WHEN ISNULL(ma.wNickName, '') = '' THEN '' ELSE ' (' + ISNULL(ma.wNickName, '') + ')' END AS AgentName,		
		cbdel.UpdDT,
		cbdel.UpdBy,
		ISNULL(mu.wCName, '') AS UpdByName
	FROM dbo.CreditBadDebtExcludeLst cbdel	
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = cbdel.AgentCodeIn
	LEFT JOIN RollsMary.dbo.mUsr mu
		ON mu.RowID = cbdel.UpdBy
	WHERE 
		cbdel.RecStatus = 'A'
		
END
GO
