SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMonthlyInterest]
	@pAgentCodeIn VARCHAR(14)
	,@pStatus VARCHAR(1)
AS
BEGIN
     WITH cteAllMonthlyInterest AS (
	   SELECT emi.RowID,
			emi.wCompNo,
			emi.wCageCodeIn,
			emi.wShift,
			emi.wAgentCodeIn,
			emi.wCapitalTranRid,
			emi.wCustomerRid,
			emi.wRefNo,
			emi.wDepositDateTime,
			emi.wInterestDate,
			emi.wCapitalAmount,
			emi.wRate,
			emi.wInterestAmount,
			emi.wTtlPenalty,
			emi.wChargePenalty,
			emi.wRealPenalty,
			emi.wRealInterestAmount,
			emi.wConfrimInterestAmount,
			emi.wConfrimPenalty,
			emi.wPeriodCodeIn,
			emi.wCurDateTime,
			emi.wRemark,
			emi.wStatus,
			emi.wCrtBy,
			emi.wUpdBy,
			emi.wUpdDt,
			emi.wPenaltyID,
			emi.wCurrCode,
			emi.wFxRate,
			emi.wTtlRolling,
			emi.wYearMth,
			emi.wTtlCapitalAmount,
			emi.wPoint,
			emi.wIsPartialPoint,
			emi.wPointID,
			emi.wOrgInterestAmount,
			emi.wConfrimPoint,
			emi.wOrgPoint,
			emi.wOrgChargePenalty,
			emi.wGuid,
			emi.wBFExpAmount,
			emi.wRealBFExpAmount,
			emi.wChargeBFExpAmount,
			emi.wConfrimBFExpAmount,
			emi.wBFExpCardAmount,
			emi.wRealBFExpCardAmount,
			emi.wChargeBFExpCardAmount,
			emi.wConfrimBFExpCardAmount FROM dbo.eMonthlyInterest AS emi
	   UNION ALL
	   SELECT vmi.RowID,
			vmi.wCompNo,
			vmi.wCageCodeIn,
			vmi.wShift,
			vmi.wAgentCodeIn,
			vmi.wCapitalTranRid,
			vmi.wCustomerRid,
			vmi.wRefNo,
			vmi.wDepositDateTime,
			vmi.wInterestDate,
			vmi.wCapitalAmount,
			vmi.wRate,
			vmi.wInterestAmount,
			vmi.wTtlPenalty,
			vmi.wChargePenalty,
			vmi.wRealPenalty,
			vmi.wRealInterestAmount,
			vmi.wConfrimInterestAmount,
			vmi.wConfrimPenalty,
			vmi.wPeriodCodeIn,
			vmi.wCurDateTime,
			vmi.wRemark,
			vmi.wStatus,
			vmi.wCrtBy,
			vmi.wUpdBy,
			vmi.wUpdDt,
			vmi.wPenaltyID,
			vmi.wCurrCode,
			vmi.wFxRate,
			vmi.wTtlRolling,
			vmi.wYearMth,
			vmi.wTtlCapitalAmount,
			vmi.wPoint,
			vmi.wIsPartialPoint,
			vmi.wPointID,
			vmi.wOrgInterestAmount,
			vmi.wConfrimPoint,
			vmi.wOrgPoint,
			vmi.wOrgChargePenalty,
			vmi.wGuid,
			vmi.wBFExpAmount,
			vmi.wRealBFExpAmount,
			vmi.wChargeBFExpAmount,
			vmi.wConfrimBFExpAmount,
			vmi.wBFExpCardAmount,
			vmi.wRealBFExpCardAmount,
			vmi.wChargeBFExpCardAmount,
			vmi.wConfrimBFExpCardAmount FROM arch.vwMonthlyInterest AS vmi
	)
	SELECT emi.RowID
		,emi.wCompNo
		,emi.wCageCodeIn
		,emi.wShift
		,emi.wAgentCodeIn
		,ma.wAgentCode_Display
		,ma.wCName AS wAgentCName
		,emi.wCapitalTranRid
		,emi.wCurrCode
		,emi.wFxRate
		,emi.wCustomerRid
		,emi.wRefNo
		,emi.wDepositDateTime
		,emi.wTtlRolling
		,emi.wTtlCapitalAmount
		,emi.wYearMth
		,emi.wPoint
		,ISNULL(emi.wOrgInterestAmount, 0.000) AS wOrgInterestAmount
		,ISNULL(emi.wConfrimPoint, 0.000) AS wConfrimPoint
		,emi.wIsPartialPoint
		,emi.wInterestDate
		,emi.wCapitalAmount
		,emi.wRate
		,emi.wInterestAmount
		,emi.wTtlPenalty
		,emi.wChargePenalty
		,emi.wRealPenalty
		,emi.wRealInterestAmount
		,emi.wConfrimInterestAmount
		,emi.wConfrimPenalty
		,emi.wPeriodCodeIn
		,emi.wCurDateTime
		,emi.wPenaltyID
		,emi.wRemark
		,emi.wGuid
		,emi.wStatus
		,emi.wCrtBy
		,emi.wUpdBy
		,emi.wUpdDt
		,emi.wOrgPoint
		,emi.wOrgChargePenalty
		,emi.wBFExpAmount
		,emi.wRealBFExpAmount
		,emi.wChargeBFExpAmount
		,emi.wConfrimBFExpAmount
		,emi.wBFExpCardAmount
		,emi.wRealBFExpCardAmount
		,emi.wChargeBFExpCardAmount
		,emi.wConfrimBFExpCardAmount
	FROM cteAllMonthlyInterest AS emi
	LEFT OUTER JOIN dbo.mAgent AS ma
		ON emi.wAgentCodeIn = ma.wAgentCodeIn
	WHERE (
			ISNULL(@pStatus,'') = ''
			OR emi.wStatus = @pStatus
			)
		AND (
			ISNULL(@pAgentCodeIn,'') = ''
			OR emi.wAgentCodeIn = @pAgentCodeIn
			)
END


GO
