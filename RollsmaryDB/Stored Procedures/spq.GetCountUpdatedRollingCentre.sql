SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCountUpdatedRollingCentre] (
	/*
		Remark:用於顯示RollsMary MainPage 最下面的場面提示燈的數字
	*/
	@pLatestUpdateTime DATETIME2
)
AS
BEGIN
    SET NOCOUNT ON;
	
	;WITH cteRollingOutstanding AS (
		SELECT wBatchGuid FROM eRollingCentreDtl 
		WHERE 
			wStatus = 'O' 
			AND wType IN ('ECHIP_B', 'EIOU')
	),
	cteRollingCenter AS (
		SELECT 
			rc.wBatchGuid,
			rc.wCompNo,
			rc.wUpdDt
		FROM cteRollingOutstanding  os
		INNER JOIN eRollingCentre rc 
			ON os.wBatchGuid = rc.wBatchGuid
		INNER JOIN eRollingCentreDtl dtl
			ON rc.wBatchGuid = dtl.wBatchGuid		
		GROUP BY 
			rc.wBatchGuid,
			rc.wCompNo,
			rc.wUpdDt
	),
    cteRCRollingDetail AS (
		SELECT 
			rcd.wBatchGuid,
            rcd.wRefNo,
            CASE WHEN rcd_out.RowID IS NULL THEN 'O' ELSE 'C' END AS wStatus
        FROM cteRollingCenter cf
		INNER JOIN dbo.eRollingCentreDtl rcd
			ON cf.wBatchGuid = rcd.wBatchGuid
		LEFT JOIN eRollingCentreDtl rcd_out
			ON rcd_out.wType = 'CHECKOUT'
			AND rcd.wRefNo = rcd_out.wRefNo
        WHERE 
			rcd.wType = 'ROLLING' 
			AND rcd.wStatus <> 'V' 
        GROUP BY 
			rcd.wBatchGuid,
            rcd.wRefNo,
			rcd_out.RowID
	),
    cteRCRolling AS (
		SELECT 
			crcrcd.wBatchGuid,
            MAX(CASE WHEN crcrcd.wStatus = 'O' THEN 'O' ELSE 'C' END) AS wStatus
        FROM cteRCRollingDetail crcrcd
        LEFT JOIN eRollTran rt
            ON rt.wTranNo = crcrcd.wRefNo
        GROUP BY crcrcd.wBatchGuid
	)
	SELECT 
        rc.wCompNo,
		MAX(rc.wUpdDt) AS wUpdDt,
		COUNT(rc.wUpdDt) AS wCount
    FROM cteRollingCenter rc
    INNER JOIN cteRCRolling crcr
        ON crcr.wBatchGuid = rc.wBatchGuid
	WHERE
		crcr.wStatus = 'O'
		AND rc.wUpdDt > @pLatestUpdateTime
    GROUP BY 
		rc.wCompNo
		
	
END;





GO
