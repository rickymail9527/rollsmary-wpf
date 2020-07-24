SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollTran_BPlay]
(
	@pBPlayTranDtlRID			bigint
)
AS
BEGIN
	SET NOCOUNT ON;
    
	;With cteAllRollTran AS
	(
		Select RowID, wRolling from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wRolling from dbo.eRollTran WITH (nolock)
	),
	cteAllRollTranDtlBPlay AS (
		SELECT wTranNo, wBPlayTranDtlRID FROM dbo.eRollTranDtlBPlay AS ertdbp
		UNION ALL
		SELECT wTranNo, wBPlayTranDtlRID FROM arch.vwRollTranDtlBPlay AS vrtdbp
     )
	SELECT ISNULL(wRolling,0) AS wRolling FROM cteAllRollTranDtlBPlay rtdb INNER JOIN cteAllRollTran rt ON rtdb.wTranNo = rt.RowID WHERE wBPlayTranDtlRID = @pBPlayTranDtlRID
    
END


GO
