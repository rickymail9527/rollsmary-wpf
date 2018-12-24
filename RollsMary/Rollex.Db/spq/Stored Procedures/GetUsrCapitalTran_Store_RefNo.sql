
CREATE PROCEDURE [spq].[GetUsrCapitalTran_Store_RefNo]
	(
	  @pRowID BIGINT = 0,
	  @pRefNo VARCHAR(15),
	  @pTranType CHAR(2)
	)
AS
	BEGIN
		SELECT
		--RowID, wCompNo, wCageCodeIn, wCurDateTime, wShift, wOrgDate, wTranType,wAgentCodeIn,wDepositor,wRefNo
		--	,wChipCode,wChipCode,wAmount, wAmount_ToNew,wDayIssueInterest,wType,wRemark,wStatus,wTotSetAmt,wGrpTotAmt,
		--	wPeriodCodeIn,w
			ect.RowID,
			ect.wCompNo,
			ect.wCageCodeIn,
			ect.wDate,
			ect.wCurDateTime,
			ect.wShift,
			ect.wOrgDate,
			ect.wTranType,
			ect.wAgentCodeIn,
			ISNULL(uA.wCName, '') AS wDepositor,
			uA.RowID AS wUsrRid,
			ect.wRefNo,
			ect.wChipCode,
			ect.wAmount,
			ect.wAmount_ToNew,
			ect.wDayIssueInterest,
			ect.wType,
			ect.wSysRemark,
			ect.wRemark,
			ect.wStatus,
			ect.wLastSettleDate,
			ect.wTotSetAmt,
			ect.wGrpTotAmt,
			ect.wPeriodCodeIn,
			ect.wPrtPage,
			ect.wPrtRow,
			ect.wLinkRefNo,
			ect.wGuid,
			ect.wUpdBy,
			ect.wUpdDt,
			ect.wIsInternal,
			ect.wIsInterest,
			ect.wInterestYearMth,
			ect.wAuthBy,
			ect.wCustomerRid,
			ect.wRate,
			ect.wIsIncludeCredit,
			ect.wVoidRid,
			ect.wIsVoid,
			ect.wIOURid,
			ect.wIOUType,
			ect.wIOURefNo,
			ect.wFreezeType,
			ect.wOperateRefNo,
			ect.wForeignRefNo,
			ect.wForeignTourNo,
			ect.wCurrCode,
			ect.wFxRate,
			ect.wAmountHKD,
			ect.wAmount_ToNewHKD,
			ect.wTotSetAmtHKD,
			ect.wGrpTotAmtHKD,
			ect.wToken,
			ect.wMType,
			ect.wBPlayRefNo,
			ect.wFBPlayRefNo,
			ect.wTelbSessionID,
			ect.wLineGrp,
			ect.wTelebetRid,
			ect.wTelebetSessionID,
			a.wCName AS wAgentCName,
			a.wAgentCode,
			cu.wCName AS wCurrCName,
			mc.wIDNo
		FROM
			dbo.eCapitalTran ect
			LEFT JOIN mAgent AS a
			ON ect.wAgentCodeIn = a.wAgentCodeIn
			LEFT OUTER JOIN dbo.mCurrency AS cu
			ON ect.wCurrCode = cu.wCurrCode
			LEFT OUTER JOIN dbo.mCustomer AS mc
			ON ect.wCustomerRid = mc.RowID
			INNER JOIN dbo.mUsrCapitalMapping AS mucm
			ON mucm.wCapitalTranRefNo = ect.wRefNo
			LEFT OUTER JOIN dbo.mUsr AS uA WITH ( NOLOCK )
			ON uA.RowID = mucm.wUsrRid
		WHERE
			( ect.RowID = @pRowID
			  OR @pRowID = 0 )
			AND ( ect.wRefNo = @pRefNo
				  OR @pRefNo = '' )
			AND ( ect.wTranType = @pTranType
				  OR @pTranType = '' );
	END;