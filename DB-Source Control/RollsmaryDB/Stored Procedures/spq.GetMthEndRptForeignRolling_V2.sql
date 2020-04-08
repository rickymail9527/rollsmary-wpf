SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMthEndRptForeignRolling_V2](
	/*	
		exec spqGetMthEndRptForeignRolling_V2 '201405', '1000010180','aust01'
		
	*/
	@pYearMth VARCHAR(6),
	@pAgentCodeIn varchar(14),
	@pLocationGrp VARCHAR(15) = ''
	)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sYear VARCHAR(4)
	DECLARE @sMonth VARCHAR(2)

	SELECT @sYear = LEFT(@pYearMth, 4)
	SELECT @sMonth = RIGHT(@pYearMth, 2)

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

	;With cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wCompNo, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArch = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wCompNo, wShowType from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wAgentCodeIn, wCurrCode, wTranNo, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArch = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wCurrCode, wTranNo, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
	),
	cteAllRollTranDtlRatio AS (
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArch = 'Y'
	)
	SELECT ertd.wAgentCodeIn,
		-- IOU = IOU + CIOU
		(CASE WHEN ertdr.wRollTypeCode In ('I','CI') THEN 'I' ELSE ertdr.wRollTypeCode END) as wRollTypeCode,
		ertd.wCurrCode,
		SUM(ertdr.wRollRatio) AS wRollRatio
	FROM cteAllRollTran ert
	INNER JOIN cteAllRollTranDtl ertd
		ON ert.wTranNo = ertd.wTranNo
	INNER JOIN cteAllRollTranDtlRatio ertdr
		ON ertd.RowID = ertdr.wReferRID	
	INNER JOIN dbo.mAgentLevel mal
		ON ert.wAgentCodeIn = mal.wAgentCodeIn
			AND (
				wEffectYearMth <= @pYearMth
				AND (
					wExpireYearMth = ''
					OR wExpireYearMth >= @pYearMth
					)
				)
			AND mal.wLvlAgentCodeIn = @pAgentCodeIn
	INNER JOIN dbo.mCompany mc
		ON ert.wCompNo = mc.wCompNo
	WHERE (
		(
			mc.wLocationGrp IN ('philip01', 'philip02')
			AND @pLocationGrp = 'philip02'
			)
		OR (
			mc.wLocationGrp = @pLocationGrp
			AND @pLocationGrp <> 'philip02'
			)
		)
	AND ertd.wYear = @sYear
	AND ertd.wMonth = @sMonth
		And ISNULL(ert.wShowType,'') IN ('', 'E')
		--AND ertdr.wRollTypeCode != 'CI'
	GROUP BY ertd.wAgentCodeIn
		,(CASE WHEN ertdr.wRollTypeCode In ('I','CI') THEN 'I' ELSE ertdr.wRollTypeCode END)
		,ertd.wCurrCode
END
GO
