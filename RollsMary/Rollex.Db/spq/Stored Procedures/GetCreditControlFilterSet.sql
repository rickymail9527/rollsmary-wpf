
CREATE PROCEDURE [spq].[GetCreditControlFilterSet]
(
	@pVersionNumber INT
	/*
		exec [spq].[GetCreditControlFilterSet] 3
	*/
)
AS
BEGIN
	SET NOCOUNT ON
	
	SELECT mccfs.RowID,
		mccfs.wVersionNumber,
		mccfs.wFilterType,
		mccfs.wFilterGrp,
		mccfs.wFilterSQLStr,
		mccfs.wDesc,
		mccfs.wDesc_Eng
	FROM dbo.mCreditControlFilterSet mccfs
	WHERE mccfs.wVersionNumber = @pVersionNumber

END