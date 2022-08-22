CREATE PROCEDURE [spq].[GetChipTranInterestRowID_ByBatchNo]
	@pBatchNo	varchar(30) = 'zzzzzzzzzzzzzzz'
AS
BEGIN
	CREATE TABLE #tmpChipTranInterestRowID(
	RowID bigint,
	wSMSRowID bigint
	)
	
	INSERT INTO #tmpChipTranInterestRowID
		(RowID, wSMSRowID)
	SELECT 
	   ect.RowID,es.RowID
	FROM [dbo].eChipTran ect WITH (NOLOCK)
	LEFT JOIN 
		dbo.eSMS es WITH (NOLOCK)
	ON 
		es.wReferRid = ect.RowID AND es.wType = 'SMS_MONTHLYINT'
	WHERE ect.wGuid = @pBatchNo

	SELECT RowID FROM #tmpChipTranInterestRowID tctiri WHERE ISNULL(tctiri.wSMSRowID,0) = 0
END
