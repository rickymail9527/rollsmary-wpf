CREATE PROCEDURE [spq].[GetOutsideCompLst]
AS
BEGIN
    SET NOCOUNT ON;
	SELECT DISTINCT c.RowID
	FROM dbo.mOperateComp c
	WHERE c.wIsOutside = 'Y'
END
