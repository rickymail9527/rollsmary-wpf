SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMapUserName]
(
	--exec [spq].[GetMapUserName] N'{"UserRowID": 1000000000}'
	@pInJson			NVARCHAR(MAX)
)
AS
BEGIN 
	SET NOCOUNT ON;

	/*
		DECLARE @sResult TABLE
		(
			UserRowID				BIGINT
		)
	*/
	
	CREATE TABLE #sUserList (
		UserRowID				BIGINT
	)

	IF (ISNULL(@pInJson,'') <> '')
	BEGIN
		INSERT INTO #sUserList
		(
		    UserRowID
		)
		SELECT 
			UserRowID
		FROM OPENJSON (@pInJson) 
		WITH 
		(
			UserRowID		BIGINT		'$.UserRowID'
		) 
	END

	SELECT 
		sul.UserRowID,
		ISNULL(mu.wCName, '') AS UserName
	FROM #sUserList sul
	LEFT JOIN RollsMary.dbo.mUsr mu
		ON sul.UserRowID = mu.RowID

	
	IF OBJECT_ID('tempdb..#sUserList') IS NOT NULL
		DROP TABLE #sUserList
END
GO
