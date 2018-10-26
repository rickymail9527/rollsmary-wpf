SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	Exec spqOperateRegistrationInfo 'YTA014235'
*/
CREATE PROCEDURE [dbo].[spqOperateRegistrationInfo] (@pRefNo varchar(20))
AS
BEGIN
	SET NOCOUNT ON;

	SELECT eari.wAgentCodeIn, eari.wRegistrationID
	FROM dbo.eOperateTran eot
	LEFT JOIN dbo.eOperateTranComp eotc
		ON eot.RowID = eotc.wOperateTranRID
	LEFT JOIN dbo.mOperateCompDtl mocd
		ON eotc.wOperateCompRID = mocd.wOperateCompRID
			AND ISNULL(mocd.wAgentCodeIn, '') <> ''
	LEFT JOIN eAppsRegistrationInfo eari
		ON eari.wAgentCodeIn = mocd.wAgentCodeIn
	WHERE eot.wRefNo = @pRefNo
		AND mocd.wUseAppNotify = 'Y'
		AND eari.wAppsID = 'RollexOperate'
		AND (
			eari.wStatus = 'A'
			OR eari.wStatus = 'S'
			)
	GROUP BY eari.wAgentCodeIn, eari.wRegistrationID
END



GO
