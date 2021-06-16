SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[OPDB_GetValue_UpdateRollTranDtlOperate]
	/*
	  版面:轉碼-->帳房轉碼-->左邊List的修改,轉碼-->轉碼管理-->左邊List的修改
	  Remark:為RollsMary的sp:UpdateRollTranDtlOperate獲取有關RollsMary_Operate的數據
	*/
	@pOperateRefNo			VARCHAR(MAX)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT wRowNum = ROW_NUMBER() OVER(ORDER BY refno.item), RowID = otd.RowID, wRefNo = refno.item
	FROM
		dbo.fnSplit(@pOperateRefNo, ',') refno
	LEFT JOIN
		dbo.eOperateTran AS ot INNER JOIN
		dbo.eOperateTranDtl AS otd ON ot.RowID = otd.wOperateTranRID AND (otd.wStatusOperate <= 5 OR (otd.wStatusOperate = '6' AND otd.wStatusPlace = '1')) 
	ON ot.wRefNo = refno.item
END
GO
