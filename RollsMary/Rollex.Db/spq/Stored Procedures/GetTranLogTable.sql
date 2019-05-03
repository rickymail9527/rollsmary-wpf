CREATE PROCEDURE [spq].[GetTranLogTable]
AS
	SET NOCOUNT ON;
	SELECT wDataCode,wCName
	FROM dbo.mTranLogTable
	ORDER BY wSort 
RETURN 0
