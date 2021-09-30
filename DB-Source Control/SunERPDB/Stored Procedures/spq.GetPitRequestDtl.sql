SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitRequestDtl]

/*
	exec [spq].[GetPitRequestDtl] 10000000010017
*/

	@pPitTranRequestRID			BIGINT

AS
BEGIN
	SET NOCOUNT ON;


	--    SELECT pr.AgentCodeIn,
	--pr.TranType, 
	--pr.IsIVR,
	--prd.RowID,
	--pr.RowID AS PitTranRequestRID,
	--prd.RollTranNo,
	--prd.RollType,
	--prd.ReferNo,
	--prd.CurrCode,
	--prd.Amt,
	--pr.ReferTable,
	--pr.ReferRID,
	--ISNULL((CASE WHEN ISNULL(ercd.wBatchGuid,'')<>'' THEN ercd.wBatchGuid ELSE ercd2.wBatchGuid end),ercd3.wBatchGuid) AS wBatchGuid
	--FROM dbo.PitTranRequest pr
	--	INNER JOIN dbo.PitTranRequestDtl prd
	--		ON pr.RowID = prd.PitTranRequestRID
	--	LEFT JOIN RollsMary.dbo.eRollingCentreDtl ercd
	--		ON prd.RollTranNo = ercd.wRefNo
	--		AND ercd.wType = 'ROLLING'
	--		AND ercd.wStatus = 'O'
	--		AND prd.RollTranNo <>''
	--	LEFT JOIN RollsMary.dbo.eRollingCentreDtl ercd2
	--	    ON prd.ReferNo = ercd2.wRefNo
	--		AND ercd2.wType = 'ECHIP_I' 
	--	    AND ercd2.wStatus = 'O'
	--		AND prd.ReferNo <>''
	--	LEFT JOIN RollsMary.dbo.eRollingCentreDtl ercd3
	--	    ON prd.PitTranRequestRID = ercd3.wRefRid
	--		AND ercd3.wType = 'PITREQUEST' 
	--		AND prd.ReferNo ='' AND ercd3.wStatus = 'C'
	--WHERE 
	--pr.RowID = @pPitTranRequestRID AND 	
 --   pr.TranType IN ('ADDCAPITAL','CHECKIN')
    ;WITH cteRtn AS(
    SELECT pr.AgentCodeIn,
		pr.TranType, 
		pr.IsIVR,
		prd.RowID,
		pr.RowID AS PitTranRequestRID,
		prd.RollTranNo,
		prd.RollType,
		prd.ReferNo,
		prd.CurrCode,
		prd.Amt,
		pr.ReferTable,
		pr.ReferRID,
		ercd.wBatchGuid AS wBatchGuid
	FROM dbo.PitTranRequest pr
	INNER JOIN dbo.PitTranRequestDtl prd
	ON pr.RowID = prd.PitTranRequestRID
	INNER JOIN RollsMary.dbo.eRollingCentreDtl ercd
	ON prd.RollTranNo = ercd.wRefNo AND ercd.wType = 'ROLLING' AND ercd.wStatus = 'O' AND prd.RollTranNo <>''
	WHERE pr.RowID = @pPitTranRequestRID AND pr.TranType IN ('ADDCAPITAL','CHECKIN')

	UNION ALL
	SELECT 
		pr.AgentCodeIn,
		pr.TranType, 
		pr.IsIVR,
		prd.RowID,
		pr.RowID AS PitTranRequestRID,
		prd.RollTranNo,
		prd.RollType,
		prd.ReferNo,
		prd.CurrCode,
		prd.Amt,
		pr.ReferTable,
		pr.ReferRID,
		ercd3.wBatchGuid AS wBatchGuid
	FROM dbo.PitTranRequest pr
	INNER JOIN dbo.PitTranRequestDtl prd
	ON pr.RowID = prd.PitTranRequestRID
    INNER JOIN RollsMary.dbo.eRollingCentreDtl ercd3
	ON prd.PitTranRequestRID = ercd3.wRefRid AND ercd3.wType = 'PITREQUEST' AND prd.ReferNo ='' AND ercd3.wStatus = 'C'
	WHERE pr.RowID = @pPitTranRequestRID AND pr.TranType IN ('ADDCAPITAL','CHECKIN')
   

   UNION ALL 
   SELECT 
		pr.AgentCodeIn,
		pr.TranType, 
		pr.IsIVR,
		prd.RowID,
		pr.RowID AS PitTranRequestRID,
		prd.RollTranNo,
		prd.RollType,
		prd.ReferNo,
		prd.CurrCode,
		prd.Amt,
		pr.ReferTable,
		pr.ReferRID,
		ercd2.wBatchGuid  AS wBatchGuid
	FROM dbo.PitTranRequest pr
	INNER JOIN dbo.PitTranRequestDtl prd ON pr.RowID = prd.PitTranRequestRID
    INNER JOIN RollsMary.dbo.eRollingCentreDtl ercd2 ON prd.ReferNo = ercd2.wRefNo AND ercd2.wType = 'ECHIP_I' AND ercd2.wStatus = 'O' AND prd.ReferNo <>''
	INNER JOIN dbo.PitTranRequestDtl prd2 ON prd.PitTranRequestRID = prd2.PitTranRequestRID
    WHERE pr.RowID = @pPitTranRequestRID AND pr.TranType IN ('ADDCAPITAL','CHECKIN')
	)
	SELECT 
		pr.AgentCodeIn,
		pr.TranType, 
		pr.IsIVR,
		prd.RowID,
		pr.RowID AS PitTranRequestRID,
		prd.RollTranNo,
		prd.RollType,
		prd.ReferNo,
		prd.CurrCode,
		prd.Amt,
		pr.ReferTable,
		pr.ReferRID,
		ISNULL(cteRtn.wBatchGuid,'') AS wBatchGuid
	FROM dbo.PitTranRequest pr
	INNER JOIN dbo.PitTranRequestDtl prd ON pr.RowID = prd.PitTranRequestRID
	LEFT JOIN cteRtn ON cteRtn.RowID = prd.RowID AND cteRtn.PitTranRequestRID = prd.PitTranRequestRID
	WHERE pr.RowID = @pPitTranRequestRID AND pr.TranType IN ('ADDCAPITAL','CHECKIN')
END




GO
