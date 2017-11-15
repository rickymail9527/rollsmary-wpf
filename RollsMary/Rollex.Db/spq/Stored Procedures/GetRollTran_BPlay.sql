CREATE PROCEDURE [spq].[GetRollTran_BPlay]
(
	@pBPlayTranDtlRID			bigint
)
AS
BEGIN
	SET NOCOUNT ON;
    
	SELECT ISNULL(wRolling,0) AS wRolling FROM dbo.eRollTranDtlBPlay rtdb INNER JOIN dbo.eRollTran rt ON rtdb.wTranNo = rt.RowID WHERE wBPlayTranDtlRID = @pBPlayTranDtlRID
    
END