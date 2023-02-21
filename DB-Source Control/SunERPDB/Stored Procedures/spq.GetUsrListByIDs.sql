SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetUsrListByIDs]
(   
	  @pUserIDs VARCHAR(4000)
)
AS
BEGIN
SET NOCOUNT ON
	DECLARE @sUserIDs VARCHAR(4000)

	SET @sUserIDs = ISNULL(@pUserIDs, '')
	DECLARE @selectedUsrIDs TABLE(
		UsrID VARCHAR(15)
	)
	IF @sUserIDs <> ''
	BEGIN
	INSERT INTO
		@selectedUsrIDs
	SELECT item FROM dbo.fnSplit(@sUserIDs,'|') WHERE item <> ''
	END


	SELECT
		mu.wADAccount
	FROM
		[RollsMary].[dbo].[mUsr] mu
	WHERE
		@sUserIDs = '' OR EXISTS (SELECT 1 FROM @selectedUsrIDs su WHERE mu.wUsrId = su.UsrID)
END
GO
