SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOpUsr_ByStrKeyList]
	@pKeyList  VARCHAR(MAX)	
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sKeyList AS table(
		RowID bigint
	);

	INSERT INTO @sKeyList(RowID)
	SELECT item FROM dbo.fnSplitMax(@pKeyList,',');

    -- Insert statements for procedure here
	SELECT u.RowID,wCName, wName 
		FROM [dbo].[mUsr] AS u INNER JOIN
			 @sKeyList AS k ON u.RowID = k.RowID;

END
GO
