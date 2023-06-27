SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetChipTranInterestRowID_ByBatchNo]
	@pBatchNo	varchar(30) = 'zzzzzzzzzzzzzzz'
AS
BEGIN
	--CREATE TABLE #tmpChipTranInterestRowID(
	--RowID bigint,
	--wSMSRowID bigint
	--)
	
	;With cteAllSMS AS
	(
		Select RowID, wReferRid , wType from eSMS With (nolock)
		UNION ALL
		Select RowID, wReferRid , wType from arch.vwSMS With (nolock)
	),  
	cteAllChipTran AS (
		SELECT RowID, wGuid FROM dbo.eChipTran AS ect WITH (nolock) WHERE ect.wTranType = 'CS'
		UNION ALL
		SELECT RowID, wGuid FROM arch.vwChipTran AS vct WITH (nolock) WHERE vct.wTranType = 'CS'
	)
	--INSERT INTO #tmpChipTranInterestRowID
	--	(RowID, wSMSRowID)
	SELECT 
	   ect.RowID AS RowID--, es.RowID AS wSMSRowID
	FROM cteAllChipTran ect WITH (NOLOCK)
	LEFT JOIN 
		cteAllSMS es WITH (NOLOCK)
	ON 
		es.wReferRid = ect.RowID AND es.wType = 'SMS_MONTHLYINT'
	WHERE ect.wGuid = @pBatchNo AND ISNULL(es.RowID,0) = 0

	--SELECT RowID FROM #tmpChipTranInterestRowID tctiri WHERE ISNULL(tctiri.wSMSRowID,0) = 0
END

GO
