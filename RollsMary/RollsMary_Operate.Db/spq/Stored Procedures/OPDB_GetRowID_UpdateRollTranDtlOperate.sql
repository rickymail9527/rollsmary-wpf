CREATE PROCEDURE [spq].[OPDB_GetRowID_UpdateRollTranDtlOperate]
	@pOperateRefNo			VARCHAR(MAX),
	@pOperateDtlRowID		VARCHAR(MAX) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	SET @pOperateDtlRowID = '';
	IF ISNULL(@pOperateRefNo,'')=''
		SELECT @pOperateDtlRowID = '';
	ELSE
		SELECT @pOperateDtlRowID = STUFF(
			(SELECT ',' + CONVERT(VARCHAR(20),ISNULL(otd.RowID,0))
			FROM
				dbo.fnSplit(@pOperateRefNo, ',') refno
			LEFT JOIN
				dbo.eOperateTran AS ot INNER JOIN
				dbo.eOperateTranDtl AS otd ON ot.RowID = otd.wOperateTranRID AND (otd.wStatusOperate <= 5 OR (otd.wStatusOperate = '6' AND otd.wStatusPlace = '1')) 
			ON ot.wRefNo = refno.item
			FOR XML PATH('')),1,1,'');

END
