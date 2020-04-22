SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentCreateAndFollowUser]
( 
	@pAgentCodeIn VARCHAR(14)
	/*
	exec [spq].[GetAgentCreateAndFollowUser]'1000050185'
	*/
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sRtn TABLE (
		wCreateBy VARCHAR(15),
		wCreateByCName NVARCHAR(30),
		wFollowBy VARCHAR(15),
		wFollowByCName NVARCHAR(30)
	)

	INSERT INTO @sRtn
	        ( wCreateBy ,
	          wCreateByCName ,
	          wFollowBy ,
	          wFollowByCName
	        )
	SELECT ISNULL(mu.wUsrId, ''),
		ISNULL(mu.wCName, N''),
		ISNULL(mu2.wUsrId, mae.wFollowByUsrID),
		ISNULL(mu2.wCName, mae.wFollowByUsrID)
	FROM dbo.mAgent ma
	INNER JOIN dbo.mAgentExt mae
		ON mae.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN dbo.mUsr mu
		ON mu.RowID = ma.wUpdBy
	LEFT JOIN dbo.mUsr mu2
		ON mu2.wUsrId = mae.wFollowByUsrID
	WHERE ma.wAgentCodeIn = @pAgentCodeIn

		
	SELECT sr.wCreateBy ,
           sr.wCreateByCName ,
           sr.wFollowBy ,
           sr.wFollowByCName
	FROM @sRtn sr

END

GO
