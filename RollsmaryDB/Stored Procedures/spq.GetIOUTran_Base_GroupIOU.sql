SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUTran_Base_GroupIOU]
/*
	Date : 2016-07-15
	Page : MarkerDtlV2
	版面: 綜合理財, 綜合借貸Popup, 貸款管理, B數管理, 海外貸款管理, 營運貸款管理 ,電投, 個人借貸管理, 查數易, 搜尋借貸
*/

	@pRowIDCSV		VARCHAR(MAX) = ''
AS
BEGIN	
				
	--DECLARE @Result TABLE(
	--	RowID BIGINT
	--	,RowID_Org BIGINT
	--	,wGuid VARCHAR(30)	
	--)

	--SELECT * FROM @Result;
	--RETURN

	CREATE TABLE #sIOURowID (
		RowID		BIGINT PRIMARY KEY
	);

	INSERT INTO #sIOURowID (RowID)
	SELECT CONVERT(BIGINT,item) FROM dbo.fnSplit(@pRowIDCSV, ',') WHERE item != '' GROUP BY item;
			
     WITH cteAllIOUTran AS (
		  SELECT RowID, wGuid, wRefNo, wTranType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wGuid, wRefNo, wTranType FROM arch.vwIOUTran AS vit
	),
	cteAllSpecialIOUTran AS (
		SELECT RowID, wGuid, wRefNo, wTranType FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wGuid, wRefNo, wTranType FROM arch.vwSpecialIOUTran AS vsit
	)
	SELECT rid.RowID, iouO.RowID AS RowID_Org, iouO.wGuid 
	FROM #sIOURowID rid
	INNER JOIN cteAllIOUTran iou
	ON rid.RowID = iou.RowID
	INNER JOIN cteAllIOUTran iouO
	ON iou.wRefNo = iouO.wRefNo
	AND RIGHT(iouO.wTranType,1) = 'O'

	UNION ALL
    
	SELECT rid.RowID, iouO.RowID AS RowID_Org, iouO.wGuid 
	FROM #sIOURowID rid
	INNER JOIN cteAllSpecialIOUTran iou
	ON rid.RowID = iou.RowID
	INNER JOIN cteAllSpecialIOUTran iouO
	ON iou.wRefNo = iouO.wRefNo
	AND RIGHT(iouO.wTranType,1) = 'O'

	IF object_id('tempdb..#sIOURowID') IS NOT NULL
	DROP TABLE #sIOURowID

END


GO
