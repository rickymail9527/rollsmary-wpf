SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetMthEndRptForeignRolling_V2] (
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

	SELECT ertd.wAgentCodeIn,
		-- IOU = IOU + CIOU
		(CASE WHEN ertdr.wRollTypeCode In ('I','CI') THEN 'I' ELSE ertdr.wRollTypeCode END) as wRollTypeCode,
		ertd.wCurrCode,
		SUM(ertdr.wRollRatio) AS wRollRatio
	FROM dbo.eRollTran ert
	INNER JOIN dbo.eRollTranDtl ertd
		ON ert.wTranNo = ertd.wTranNo
	INNER JOIN dbo.eRollTranDtlRatio ertdr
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
	AND ertd.wYear + ertd.wMonth = @pYearMth
		And ISNULL(ert.wShowType,'') IN ('', 'E')
		--AND ertdr.wRollTypeCode != 'CI'
	GROUP BY ertd.wAgentCodeIn
		,(CASE WHEN ertdr.wRollTypeCode In ('I','CI') THEN 'I' ELSE ertdr.wRollTypeCode END)
		,ertd.wCurrCode
END


GO
