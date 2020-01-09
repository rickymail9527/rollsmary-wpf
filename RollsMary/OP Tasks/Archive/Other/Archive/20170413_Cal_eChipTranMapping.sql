USE RollsMary

declare @sContext_info varbinary(128)
set @sContext_info = cast('skipTableLog' as varbinary(128))
set Context_info @sContext_info


DECLARE @sRecCount INT, @sRID BIGINT, @sStartRID BIGINT

SELECT @sRecCount = COUNT(*) FROM dbo.eChipTran ect WHERE ect.wType = 'I' AND ect.wTranType = 'CS' AND ISNULL(ect.wIOURefNo,'') != ''

EXEC spa.GetRowID_Mut '99', 'eChipTranMapping',@sRecCount, @pReturnRID = @sRID output;
SET @sStartRID = @sRID - (@sRecCount)

;WITH cte_ChipTran AS (
	SELECT RowID AS wChipTranRid, 'IOU' AS wType,ect.wIOURefNo FROM dbo.eChipTran ect WHERE ect.wType = 'I' AND ect.wTranType = 'CS' AND ISNULL(ect.wIOURefNo,'') != ''
)

--INSERT INTO dbo.eChipTranMapping
--        (
--		RowID,
--		wChipTranRid,
--		wType,
--		wRefRid,
--		wRefNo
--		)
SELECT @sStartRID + (ROW_NUMBER() over (order by RowID)) AS RowID,ct.wChipTranRid,ct.wType,eit.RowID AS wRefRid, ct.wIOURefNo AS wRefNo FROM cte_ChipTran ct 
INNER JOIN dbo.eIOUTran eit 
ON ct.wIOURefNo = eit.wRefNo
AND eit.wTranType IN ('IO','CIO','SO')