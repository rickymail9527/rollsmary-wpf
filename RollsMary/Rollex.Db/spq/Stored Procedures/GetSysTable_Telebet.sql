
CREATE PROCEDURE [spq].[GetSysTable_Telebet] (
	@pItemCode VARCHAR(50),
	@pCompNo INT
	)
AS
BEGIN
	SELECT RowID,
		wItemCode,
		wDesc,
		wValue,
		wType,
		wCompNo,
		wLocationGrp
	FROM [dbo].[mSysTable]
	WHERE wItemCode = @pItemCode
		AND wCompNo = @pCompNo
	OPTION (RECOMPILE);
END;