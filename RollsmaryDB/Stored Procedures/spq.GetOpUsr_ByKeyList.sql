SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOpUsr_ByKeyList]
	@pXML XML
AS
BEGIN
    SET NOCOUNT ON;
	DECLARE @sDocHandle	INT

	DECLARE @sKeyList TABLE (
	    RowID		BIGINT
	)

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	INSERT INTO
	    @sKeyList
	SELECT
	    RowID
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
	    RowID bigint
	)

	SELECT 
	    m.RowID, m.wCName, m.wName 
	FROM
	    mUsr m
	INNER JOIN @sKeyList t on t.RowID = m.RowID
END
GO
