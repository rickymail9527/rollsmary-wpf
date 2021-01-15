/**********重要, 先試Try一下,看修改了多少Record,再將ROLLBACK改爲COMMIT ***********/
--2019-04-18E城電投出碼確認更新舊的wSysRemark加上入場編號
---E城電投出碼確認, 存卡, MARKER, 存入公司戶口, 內部備註 加上入場編號 eg. [入場編號:3123456],將舊DATA 加上REMARK
/*
1.電投 MARKER 
2.電投 存卡
3.好E投 MARKER
4.好E投 存卡
*/
BEGIN TRAN
   --1.電投 MARKER 
	;WITH cteIOUResult AS(
		SELECT iou.RowID,iou.wGuid,ttdr.AdmissionID, iou.wSysRemark,
			    wNewSysRemark = ISNULL(iou.wSysRemark,'') + N'[入場編號:' + CAST(ttdr.AdmissionID AS VARCHAR(50) )+']' 
		FROM RollsMary.dbo.eIOUTran iou 
		INNER JOIN SUNERP.dbo.TelebetTranDtlFundInRef ttdr ON iou.wGuid = ttdr.UUID AND ttdr.ActionType = 'MARKER' 
		WHERE (iou.wSysRemark is NULL OR iou.wSysRemark  NOT LIKE N'%[[]入場編號:%') 
	)
	SELECT *
	INTO #sIOUResult
	FROM cteIOUResult;

	SELECT 'IOUResult' AS IOU,*  FROM #sIOUResult;

	UPDATE iou
	SET iou.wSysRemark = r.wNewSysRemark
	--select  result.*,iou.*	
	FROM RollsMary.dbo.eIOUTran iou
	INNER JOIN #sIOUResult r ON iou.RowID = r.RowID



  --2.電投 存卡

	;WITH cteChipTranResult AS(
		SELECT c.RowID,c.wGuid,ttdr.AdmissionID,
		c.wSysRemark,
		wNewSysRemark = ISNULL(c.wSysRemark,'') + N'[入場編號:' + CAST(ttdr.AdmissionID AS VARCHAR(50) )+']' 
		FROM RollsMary.dbo.eChipTran c 
		INNER JOIN SUNERP.dbo.TelebetTranDtlFundInRef ttdr ON c.wGuid = ttdr.UUID  AND ttdr.ActionType = 'CHIPB' 
		WHERE ( c.wSysRemark is NULL OR  c.wSysRemark NOT LIKE   N'%[[]入場編號:%' )   
	)
	SELECT *
	INTO #sChipTranResult
	FROM cteChipTranResult;

	SELECT 'ChipTran' AS ChipTran,* FROM #sChipTranResult

	UPDATE c
	SET c.wSysRemark = r.wNewSysRemark
	FROM RollsMary.dbo.eChipTran c
	INNER JOIN #sChipTranResult r ON c.RowID = r.RowID



   

	IF OBJECT_ID('tempdb..#sChipTranResult') IS NOT NULL
		DROP TABLE #sChipTranResult;
	IF OBJECT_ID('tempdb..#sIOUResult') IS NOT NULL
		DROP TABLE #sIOUResult
	

ROLLBACK
--COMMIT
