SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentExtUpdate_byAgentCodeIn]
	@pAgentCodeIn VARCHAR(14)
AS
	SET NOCOUNT ON;
	SELECT
		mae.wAgentCodeIn,
		u.wUsrId AS wUsrID,
		u.wCName AS wUsrCName
	FROM
		dbo.mAgentExt AS mae
		LEFT JOIN dbo.mUsr AS u WITH ( NOLOCK ) ON mae.wUpdBy = u.RowID
	WHERE
		mae.wAgentCodeIn = @pAgentCodeIn;

	RETURN 0;
GO
