SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetExpTranCard_ByRowID]
(
	/*
		版面: 消費-->消費管理, 消費-->卡消費管理, 消費-->SUNPOS消費管理
		exec  [spq].[GetExpTranCard_ByRowID] 10000000012759,''
		--2020-08-07 OP#39220, 新會籍SunPos消費
	*/
	@pRowID Bigint,
	@pLineGrp nvarchar(10)
)
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteAllExpTran AS (
		  SELECT eet.RowID, eet.wCompNo, eet.wCageCodeIn, eet.wTranNo, eet.wDate, eet.wCurDateTime, eet.wShift, eet.wAgentCodeIn, eet.wCardCodeIn, eet.wCustName, 
		  eet.wShopName, eet.wExpTypeCode, eet.wExpTargetCode, eet.wExpCode, eet.wExpSubCode1, eet.wCurCode, eet.wRoomNo, eet.wRoomCfmCode, eet.wRoomBookDt,
		  eet.wForeignTranRefNo, eet.wRoomCheckInDt, eet.wRoomDeptDt, eet.wNight, eet.wUnit, eet.wPrice, eet.wRoomExpAmt, eet.wAmount, eet.wVoucherDt, eet.wRemark,
		  eet.wPeriodCodeIn, eet.wExpType, eet.wExpLocation, eet.wVoucherNo, eet.wExpGroup, eet.wDeductType, eet.wPrtPage, eet.wPrtRow, eet.wTotSetAmt,
		  eet.wUpdBy, eet.wUpdDt, eet.wExpSite, eet.wIsAdj, eet.wFxRateHKD, eet.wFxRateRMB, eet.wAmountActual_CRM, eet.wExtUpdBy, eet.wExpDesc, eet.wExpCategory, 
		  eet.wGuid, eet.wIsDeposit, eet.wIsDepositDone, eet.wProductCategory, eet.wProductDetail, eet.wBookingRid, eet.wBookingActionRid, eet.wIsDepositExposed, 
		  eet.wBookingStatus, eet.wAgentCodeIn_Auth
		  FROM dbo.eExpTran AS eet WITH (NOLOCK)
		  UNION ALL
		  SELECT vet.RowID, vet.wCompNo, vet.wCageCodeIn, vet.wTranNo, vet.wDate, vet.wCurDateTime, vet.wShift, vet.wAgentCodeIn, vet.wCardCodeIn, vet.wCustName, 
		  vet.wShopName, vet.wExpTypeCode, vet.wExpTargetCode, vet.wExpCode, vet.wExpSubCode1, vet.wCurCode, vet.wRoomNo, vet.wRoomCfmCode, vet.wRoomBookDt,
		  vet.wForeignTranRefNo, vet.wRoomCheckInDt, vet.wRoomDeptDt, vet.wNight, vet.wUnit, vet.wPrice, vet.wRoomExpAmt, vet.wAmount, vet.wVoucherDt, vet.wRemark,
		  vet.wPeriodCodeIn, vet.wExpType, vet.wExpLocation, vet.wVoucherNo, vet.wExpGroup, vet.wDeductType, vet.wPrtPage, vet.wPrtRow, vet.wTotSetAmt,
		  vet.wUpdBy, vet.wUpdDt, vet.wExpSite, vet.wIsAdj, vet.wFxRateHKD, vet.wFxRateRMB, vet.wAmountActual_CRM, vet.wExtUpdBy, vet.wExpDesc, vet.wExpCategory, 
		  vet.wGuid, vet.wIsDeposit, vet.wIsDepositDone, vet.wProductCategory, vet.wProductDetail, vet.wBookingRid, vet.wBookingActionRid, vet.wIsDepositExposed, 
		  vet.wBookingStatus, vet.wAgentCodeIn_Auth
		  FROM arch.vwExpTran AS vet WITH (NOLOCK)
	)
	SELECT  e.RowID,c.wLocation as wCompLocation ,c.wLocationGrp as wCompLocationGrp,e.wCompNo, e.wCageCodeIn, e.wTranNo, e.wDate, e.wCurDateTime, e.wShift, e.wAgentCodeIn, e.wCardCodeIn, e.wCustName, e.wShopName, 
			e.wExpTypeCode, em4.wCName, e.wExpTargetCode, e.wExpCode, e.wExpSubCode1, e.wCurCode, e.wRoomNo, e.wRoomCfmCode, e.wRoomBookDt,e.wForeignTranRefNo,
			e.wRoomCheckInDt, e.wRoomDeptDt, e.wNight, e.wUnit, convert(numeric(18,4),e.wPrice) as wPrice, e.wRoomExpAmt, e.wAmount, (CASE WHEN e.wAmount >= 0 THEN e.wAmount ELSE 0 END) 
			AS wInAmt, (CASE WHEN e.wAmount < 0 THEN e.wAmount * - 1 ELSE 0 END) AS wOutAmt, e.wExpLocation, e.wVoucherNo, e.wVoucherDt, e.wRemark, 
			e.wPeriodCodeIn, e.wExpType, e.wExpGroup, e.wDeductType, e.wPrtPage, e.wPrtRow, e.wUpdBy, e.wUpdDt, e.wCurDateTime AS wFmDateTime, 
			e.wCurDateTime AS wToDateTime, e.wDate AS wFmDate, e.wDate AS wToDate, e.wTotSetAmt, (CASE WHEN e.wAmount > 0 THEN (e.wAmount - e.wTotSetAmt) 
			ELSE 0 END) AS wOutstandAmt, e.wExpSite, e.wIsAdj, ac.wCardNo AS wMemberCardNo, c.wCName AS wCompCName, c.wEName AS wCompEName, cg.wCName AS wCageCName, cg.wEName AS wCageEName, 
			c.wSortSeq AS wCompSeq, p.wCName AS wUpdCName, p.wName AS wUpdEName, a.wAgentCode, a.wAgentCode_Old, a.wAgentCode_Src, 
			'|' + a.wAgentCode_Src + '|' + a.wAgentCode_Old + '|' AS wAgentCode_SrcStr, a.wCName AS wAgentCName, a.wEName AS wAgentEName, a.wUpLvlAgentCodeIn, 
			a.wAllLevelAgentCodeIn, a.wLineGrp, a.wViewGrp, em1.wCName AS wExpTargetCName, em1.wEName AS wExpTargetEName, em2.wCName AS wExpCName, 
			em2.wEName AS wExpEName, em3.wCName AS wExpSubCName, em3.wEName AS wExpSubEName, em1.wPrtGrp, ISNULL(em1.wCName, N'') 
			+ (CASE WHEN isnull(em1.wCName, '') <> '' AND isnull(em2.wCName, '') <> '' THEN ' - ' ELSE '' END) + (CASE WHEN em2.wCName IS NOT NULL 
			THEN em2.wCName ELSE '' END) + (CASE WHEN isnull(em2.wCName, '') <> '' AND isnull(em3.wCName, '') <> '' THEN ' - ' ELSE '' END) 
			+ (CASE WHEN em3.wCName IS NOT NULL THEN em3.wCName ELSE '' END) AS wExpDesc, sp.wYear + sp.wMonth AS wYearMth, 0 AS wUpdExpItem, 
            a.wAgentCode_Display, e.wFxRateHKD, e.wFxRateRMB, CONVERT(DATE,e.wVoucherDt) AS wFmVoucherDate,CONVERT(DATE,e.wVoucherDt) AS wToVoucherDate,
		  e.wExpCategory, e.wGuid, e.wIsDeposit, e.wIsDepositDone, e.wProductCategory, e.wProductDetail, e.wBookingRid, e.wBookingActionRid, e.wIsDepositExposed, e.wBookingStatus, e.wAgentCodeIn_Auth
	FROM   cteAllExpTran AS e LEFT OUTER JOIN
            dbo.mCompany AS c ON c.wCompNo = e.wCompNo LEFT OUTER JOIN
			dbo.mCage AS cg ON cg.wCageCodeIn = e.wCageCodeIn LEFT OUTER JOIN
            dbo.mUsr AS p WITH (NOLOCK) ON p.RowID = e.wUpdBy LEFT OUTER JOIN
            dbo.mAgent AS a WITH (NOLOCK) ON a.wAgentCodeIn = e.wAgentCodeIn AND a.wType = 'AGENT' LEFT OUTER JOIN
            dbo.mSettlePeriod AS sp ON sp.wPeriodCodeIn = e.wPeriodCodeIn LEFT OUTER JOIN
            dbo.mAgentCard AS ac WITH (NOLOCK) ON ac.wAgentCodeIn = e.wAgentCodeIn AND ac.wCardCodeIn = e.wCardCodeIn LEFT OUTER JOIN
			dbo.mExpense AS em1 WITH (NOLOCK) ON em1.wCompNo = e.wCompNo AND em1.wCageCodeIn = e.wCageCodeIn AND em1.wExpCode = e.wExpTargetCode AND em1.wType = 'TARGET' LEFT OUTER JOIN
            dbo.mExpense AS em2 WITH (NOLOCK) ON em2.wCompNo = e.wCompNo AND em2.wCageCodeIn = e.wCageCodeIn AND em2.wExpCode = e.wExpCode AND em2.wType = 'EXPITEM' LEFT OUTER JOIN
            dbo.mExpense AS em3 WITH (NOLOCK) ON em3.wCompNo = e.wCompNo AND em3.wCageCodeIn = e.wCageCodeIn AND em3.wExpCode = e.wExpSubCode1 AND em3.wType = 'EXPITEM' LEFT OUTER JOIN
            dbo.mExpense AS em4 WITH (NOLOCK) ON em4.wCompNo = e.wCompNo AND em4.wCageCodeIn = e.wCageCodeIn AND em4.wExpTypeCode = e.wExpTypeCode AND em4.wType = 'TYPE'
	WHERE (@pLineGrp = '' OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp) AND e.RowID = @pRowID

END
GO
