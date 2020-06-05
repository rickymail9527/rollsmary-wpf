SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[OPDB_GetValue_BindingOperateRefNo]
/*
	當前營運狀態 (StatusOperate)
	1:設定中,2:要求開場,3:要求修改,4:要求取消,5:要求加彩,6:要求離場,7:要求修改佔成, 8:已發離場訊息,9:已取消,10:已離場,11:已結算
	(2 [statusPlace=2], 3 > 1, 4 > 9, 6 > 10)
		
	當前場面狀態 (StatusPlace)
	1:未確認,2:已確認,3:不批準  

	版面：獲取最新未離場的eOperateTranDtl的RowID,因為每一場都可以綁定營運卡

	EXEC [apiGet].[OPDB_GetValue_BindingOperateRefNo] 'YTA100246'
*/
	@pOperateRefNo VARCHAR(20)
AS
BEGIN
	SET NOCOUNT ON

	SELECT eotd.RowID, eot.wRefNo
	FROM dbo.eOperateTran eot WITH(NOLOCK)
    INNER JOIN dbo.eOperateTranDtl eotd ON eotd.wOperateTranRID = eot.RowID
	WHERE eot.wRefNo = @pOperateRefNo AND
	      eotd.wStatusOperate <= 5 OR (eotd.wStatusOperate = '6' AND eotd.wStatusPlace = '1') OR eotd.wStatusOperate = 7
END
GO
