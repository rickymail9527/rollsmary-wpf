SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCounterRollingPrincipalDtl]
(
	@pTranNo AS 	VARCHAR(14)
)
AS
BEGIN
--EXEC	[spq].[GetCounterRollingPrincipalDtl] @pTranNo = N'1000280380'
SET NOCOUNT ON
	;With cteAllRollTran AS
	(
		Select wTranNo, wCardCode from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select wTranNo, wCardCode from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select vrtd.RowID, wAgentCodeIn, vrtd.wTranNo, ertdi.wIOURefNo, wRolling, wRollDateTime, wRemark, wIsMthInterestRoll, wIsLocalCapital, wSetType  
		FROM arch.vwRollTranDtl vrtd WITH (nolock)
		LEFT JOIN dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=vrtd.RowID
		UNION ALL
		Select erd.RowID, wAgentCodeIn, erd.wTranNo, ertdi.wIOURefNo, wRolling, wRollDateTime, wRemark, wIsMthInterestRoll, wIsLocalCapital, wSetType  
		FROM dbo.eRollTranDtl erd WITH (nolock)
		LEFT JOIN dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=erd.RowID
	), cteAllIOUTran AS (
	     SELECT RowID, wTranType, wRefNo, wAmount, wTotSetAmt FROM dbo.eIOUTran AS eit WITH (NOLOCK)
	     UNION ALL
	     SELECT RowID, wTranType, wRefNo, wAmount, wTotSetAmt FROM arch.vwIOUTran AS vit WITH (NOLOCK)
	)
	SELECT 
		ERD.RowID,
		(ISNULL(ma.wAgentCode_Display,'') + ISNULL(rt.wCardCode,'')) AS wAgentCardCodeDisplay,
		ma.wCName,
		ERD.wRolling/10000 as wRolling,
		ISNULL(EIT.wTranType,'CASH') as wTranType,
		EIT.wRefNo,
		EIT.wAmount/10000 as wAmount,
		EIT.wTotSetAmt/10000 as wTotSetAmt,
		ERD.wrollDateTime,
		ERD.wRemark,
		ERD.wIsMthInterestRoll,
		ERD.wIsLocalCapital 
	FROM 
		cteAllRollTranDtl as ERD 
	LEFT JOIN 
		cteAllIOUTran as EIT on  ERD.wIOURefNo=EIT.wRefNo
	LEFT JOIN
		cteAllRollTran rt ON rt.wTranNo = ERD.wTranNo
	LEFT JOIN
		mAgent ma ON ma.wAgentCodeIn = ERD.wAgentCodeIn
	WHERE
			ERD.wTranNo=@pTranNo
		AND
			(EIT.wTranType  IN ('SO','IO','CIO','PO') or ISNULL(EIT.wTranType,'CASH')='CASH')
		AND
			ERD.wSetType='KEY'
	ORDER BY wRollDateTime DESC
END



GO
