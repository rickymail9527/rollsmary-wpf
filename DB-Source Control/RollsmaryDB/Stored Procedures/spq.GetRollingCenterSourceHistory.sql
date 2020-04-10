SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollingCenterSourceHistory]
	/*
		版面:一條龍管理 --> 一條龍管理修改
	*/
		@pBatchGuid AS VARCHAR(30)
	
	--exec [spq].[GetRollingCenterSourceHistory] '20180517160341687_1000_CRL','','','',''
AS
	SET NOCOUNT ON;

	WITH cteRoll	
	AS (
		SELECT rcd.RowID
			,rcd.wCompNo
			,rcd.wCageCodeIn
			,rcd.wCurDateTime
			,rcd.wBatchGuid
			,rcd.wGuid
			,rcd.wRefRid
			,rcd.wRefNo
			,rcd.wType
			,rcd.wTranType
			,rcd.wCurrCode
			,rcd.wAmount
			,rcd.wTotSetAmt
			,rcd.wSourceType
			,rcd.wStatus
			,rcd.wRemark
			,rcd.wCurrCode_Org
			,rcd.wFxRate
			,rcd.wCompNo_Org
			,rcd.wCageCodeIn_Org
			,rcd.wAgentCodeIn_Org
			,rcd.wAmount_Org
			,rcd.wSettleRid
			,CASE WHEN rc.wCurrCode = rcd.wCurrCode_Org THEN rcd.wTotSetAmt ELSE rcd.wTotSetAmt_Org END AS wTotSetAmt_Org
			,a.wAgentCodeIn
			,a.wAgentCode
			,a.wAgentCode_Display
			,a.wCName AS wAgentCName		
			,ca.wCName AS wCageCName
			,cao.wCName AS wCageCName_Org
		FROM eRollingCentre rc
		INNER JOIN eRollingCentreDtl rcd
			ON rc.wBatchGuid = rcd.wBatchGuid
		INNER JOIN mAgent a
			ON a.wAgentCodeIn = rc.wAgentCodeIn
		INNER JOIN dbo.mCage ca
			ON rcd.wCageCodeIn = ca.wCageCodeIn
		LEFT JOIN dbo.mCage cao
			ON rcd.wCageCodeIn_Org = cao.wCageCodeIn
		WHERE rcd.wType <> 'ROLLING'
			AND rcd.wBatchGuid = @pBatchGuid
		),
	cteRtnIOUTmp AS (
		SELECT cr.wRefRid,
               cr.wRefNo,
               cr.wType,
               SUM(cr.wAmount) AS wAmount,
               cr.wStatus       
		FROM cteRoll cr
		WHERE cr.wType = 'RTN_EIOU_TMP'
		AND cr.wStatus <> 'V'
		GROUP BY cr.wRefRid,
               cr.wRefNo,
               cr.wType,
			   cr.wStatus 
	),
	cteIOU AS (
		SELECT iou.RowID,iou.wRefNo, iou.wCurrCode, iou.wTotSetAmt, iou.wBorrower, iou.wAmount FROM dbo.eIOUTran iou 
		INNER JOIN cteRoll cr
		ON cr.wType = 'EIOU'
		AND cr.wRefRid = iou.RowID
		UNION ALL 
		SELECT viou.RowID, viou.wRefNo, viou.wCurrCode, viou.wTotSetAmt, viou.wBorrower, viou.wAmount FROM arch.vwIOUTran viou
		INNER JOIN cteRoll cr
		ON cr.wType = 'EIOU'
		AND cr.wRefRid = viou.RowID
	),
	cteIOUR
	AS (
		SELECT iou.RowID,
			iou.wRefNo,
			iou.wCurrCode,
			cr.wAmount - ISNULL(iou.wTotSetAmt, 0) AS wMarkerOutStanding,
			iou.wBorrower,
			CASE WHEN iou.wTotSetAmt = iou.wAmount THEN 'Y' ELSE 'N' END AS wIsReturn
		FROM cteRoll cr
		INNER JOIN cteIOU iou
			ON cr.wRefRid = iou.RowID
			AND cr.wType = 'EIOU'
	),
	cteSPIOU AS (
		SELECT iou.RowID,iou.wRefNo, iou.wCurrCode, iou.wTotSetAmt, '' AS wBorrower, iou.wAmount FROM dbo.eSpecialIOUTran iou 
		INNER JOIN cteRoll cr
		ON cr.wType = 'ESPIOU'
		AND cr.wRefRid = iou.RowID
		UNION ALL 
		SELECT viou.RowID, viou.wRefNo, viou.wCurrCode, viou.wTotSetAmt, '' AS wBorrower, viou.wAmount FROM arch.vwSpecialIOUTran viou
		INNER JOIN cteRoll cr
		ON cr.wType = 'ESPIOU'
		AND cr.wRefRid = viou.RowID
	),
	cteSPIOUR
	AS (
		SELECT iou.RowID,
			iou.wRefNo,
			iou.wCurrCode,
			cr.wAmount - ISNULL(iou.wTotSetAmt, 0) AS wMarkerOutStanding,
			iou.wBorrower,
			CASE WHEN iou.wTotSetAmt = iou.wAmount THEN 'Y' ELSE 'N' END AS wIsReturn
		FROM cteRoll cr
		INNER JOIN cteIOU iou
			ON cr.wRefRid = iou.RowID
			AND cr.wType = 'ESPIOU'
	)
	SELECT cr.RowID,
           cr.wCompNo,
           cr.wCageCodeIn,
           cr.wCurDateTime,
           cr.wBatchGuid,
           cr.wGuid,
           cr.wRefRid,
           cr.wRefNo,
           cr.wType,
           cr.wTranType,
           cr.wCurrCode,
           cr.wAmount,
           CASE WHEN cr.wType IN ('EIOU','ESPIOU') THEN ISNULL(irt.wAmount,0) ELSE cr.wTotSetAmt END AS wTotSetAmt,
           cr.wSourceType,
           CASE WHEN cr.wType IN ('EIOU','ESPIOU') THEN 
		   CASE WHEN ISNULL(ir.wIsReturn, spir.wIsReturn) = 'Y' AND ISNULL(irt.wAmount,0) < cr.wAmount THEN 'Y'
		   WHEN ISNULL(ir.wIsReturn, spir.wIsReturn) = 'N' AND ISNULL(irt.wAmount,0) = cr.wAmount THEN 'Z'
		   WHEN ISNULL(ir.wIsReturn, spir.wIsReturn) = 'Y' AND ISNULL(irt.wAmount,0) = cr.wAmount THEN 'S'
		   ELSE cr.wStatus END 
		   ELSE cr.wStatus END AS wStatus,
           cr.wRemark,
           cr.wCurrCode_Org,
           cr.wFxRate,
           cr.wCompNo_Org,
           cr.wCageCodeIn_Org,
           cr.wAgentCodeIn_Org,
           cr.wAmount_Org,
           cr.wSettleRid,
           CASE WHEN cr.wType IN ('EIOU','ESPIOU') THEN ISNULL(irt.wAmount,0) ELSE cr.wTotSetAmt_Org END AS wTotSetAmt_Org,
           cr.wAgentCodeIn,
           cr.wAgentCode,
           cr.wAgentCode_Display,
           cr.wAgentCName,
           cr.wCageCName,
           cr.wCageCName_Org,
		ISNULL(ir.wIsReturn, spir.wIsReturn) AS wIsReturn,
		ISNULL(ir.wMarkerOutStanding, spir.wMarkerOutStanding) AS wMarkerOutStanding,
		ISNULL(ir.wBorrower, spir.wBorrower) AS wBorrower
	FROM cteRoll cr
	LEFT JOIN cteIOUR ir
		ON cr.wRefRid = ir.RowID AND cr.wRefNo = ir.wRefNo
	LEFT JOIN cteSPIOUR spir
		ON cr.wRefRid = spir.RowID AND cr.wRefNo = spir.wRefNo
	LEFT JOIN cteRtnIOUTmp irt
		ON cr.wRefRid = irt.wRefRid AND cr.wRefNo = irt.wRefNo
	






GO
