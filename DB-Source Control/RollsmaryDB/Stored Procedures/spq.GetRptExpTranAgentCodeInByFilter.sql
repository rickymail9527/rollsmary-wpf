SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptExpTranAgentCodeInByFilter]
(
	/*
	 版面:消費管理-->匯出(報表)

	 2019-10-08_12:06:27 OP#33560 消費à消費管理 導出報表數據有誤 改爲跟卡消費管理([spq].[GetExpTranCard] wDate Filter)
	*/
	@pCompNo		int,
	@pCageCodeIn	varchar(14),
	@pExpTypeCode	varchar(30),
	@pExpCategory	varchar(30),
	@pFDate			datetime,
	@pTDate			datetime,
	@pPrtGrp		nvarchar(5),
	@pVoucherNo		nvarchar(400),
	@pStartWithRoomNo	nvarchar(200),
	@pExpGroup		varchar(10),
	@pExpSite		varchar(10),
	@pLineGrp		nvarchar(10)
)
AS
BEGIN
	--SET @pCompNo = ISNULL(@pCompNo,0)
	--SET @pLineGrp = ISNULL(@pLineGrp,'')
	--SET @pCageCodeIn = ISNULL(@pCageCodeIn,'')
	--SET @pExpTypeCode = ISNULL(@pExpTypeCode,'')
	--SET @pPrtGrp = ISNULL(@pPrtGrp,'')
	--SET @pVoucherNo = ISNULL(@pVoucherNo,'')
	--SET @pStartWithRoomNo = ISNULL(@pStartWithRoomNo,'')
	--SET @pExpGroup = ISNULL(@pExpGroup,'')
	--SET @pExpSite = ISNULL(@pExpSite,'ALL')
	-- SELECT COUNT(rOWID) FROM vwExpTran
	;WITH cteAllExpTran AS (
		  SELECT eet.RowID,
			    eet.wCompNo,
			    eet.wCageCodeIn,
			    eet.wTranNo,
			    eet.wDate,
			    eet.wCurDateTime,
			    eet.wShift,
			    eet.wAgentCodeIn,
			    eet.wCardCodeIn,
			    eet.wCustName,
			    eet.wRequestAgentCodeIn,
			    eet.wShopName,
			    eet.wExpTypeCode,
				eet.wExpCategory,
			    eet.wExpTargetCode,
			    eet.wExpCode,
			    eet.wExpSubCode1,
			    eet.wCurCode,
			    eet.wRoomNo,
			    eet.wRoomCfmCode,
			    eet.wRoomBookDt,
			    eet.wRoomCheckInDt,
			    eet.wRoomDeptDt,
			    eet.wNight,
			    eet.wUnit,
			    eet.wPrice,
			    eet.wRoomExpAmt,
			    eet.wAmount,
			    eet.wExpLocation,
			    eet.wVoucherNo,
			    eet.wVoucherDt,
			    eet.wRemark,
			    eet.wPeriodCodeIn,
			    eet.wExpType,
			    eet.wExpGroup,
			    eet.wDeductType,
			    eet.wPrtPage,
			    eet.wPrtRow,
			    eet.wTotSetAmt,
			    eet.wUpdBy,
			    eet.wUpdDt,
			    eet.wRefRid,
			    eet.wReferId,
			    eet.wExpSite,
			    eet.wReferUpdBy,
			    eet.wEliteCodeIn,
			    eet.wSettleInstantTranNo,
			    eet.wIsAdj,
			    eet.wForeignTranRefNo,
			    eet.wFxRateHKD,
			    eet.wFxRateRMB,
			    eet.wExpDesc,
			    eet.wExtUpdBy,
			    eet.wInvoiceDateTime_CRM,
			    eet.wAmountActual_CRM 
			    FROM dbo.eExpTran AS eet WITH (NOLOCK)
		  UNION ALL
		  SELECT vet.RowID,
			    vet.wCompNo,
			    vet.wCageCodeIn,
			    vet.wTranNo,
			    vet.wDate,
			    vet.wCurDateTime,
			    vet.wShift,
			    vet.wAgentCodeIn,
			    vet.wCardCodeIn,
			    vet.wCustName,
			    vet.wRequestAgentCodeIn,
			    vet.wShopName,
			    vet.wExpTypeCode,
				vet.wExpCategory,
			    vet.wExpTargetCode,
			    vet.wExpCode,
			    vet.wExpSubCode1,
			    vet.wCurCode,
			    vet.wRoomNo,
			    vet.wRoomCfmCode,
			    vet.wRoomBookDt,
			    vet.wRoomCheckInDt,
			    vet.wRoomDeptDt,
			    vet.wNight,
			    vet.wUnit,
			    vet.wPrice,
			    vet.wRoomExpAmt,
			    vet.wAmount,
			    vet.wExpLocation,
			    vet.wVoucherNo,
			    vet.wVoucherDt,
			    vet.wRemark,
			    vet.wPeriodCodeIn,
			    vet.wExpType,
			    vet.wExpGroup,
			    vet.wDeductType,
			    vet.wPrtPage,
			    vet.wPrtRow,
			    vet.wTotSetAmt,
			    vet.wUpdBy,
			    vet.wUpdDt,
			    vet.wRefRid,
			    vet.wReferId,
			    vet.wExpSite,
			    vet.wReferUpdBy,
			    vet.wEliteCodeIn,
			    vet.wSettleInstantTranNo,
			    vet.wIsAdj,
			    vet.wForeignTranRefNo,
			    vet.wFxRateHKD,
			    vet.wFxRateRMB,
			    vet.wExpDesc,
			    vet.wExtUpdBy,
			    vet.wInvoiceDateTime_CRM,
			    vet.wAmountActual_CRM 
			    FROM arch.vwExpTran AS vet WITH (NOLOCK)
	),
	cteVwExpTran AS
	(
	   SELECT        e.RowID,c.wLocation AS wCompLocation ,c.wLocationGrp AS wCompLocationGrp,e.wCompNo, e.wCageCodeIn, e.wTranNo, e.wDate, e.wCurDateTime, e.wShift, e.wAgentCodeIn, e.wCardCodeIn, e.wCustName, e.wShopName, 
                         e.wExpTypeCode, e.wExpCategory, em4.wCName, e.wExpTargetCode, e.wExpCode, e.wExpSubCode1, e.wCurCode, e.wRoomNo, e.wRoomCfmCode, e.wRoomBookDt,e.wForeignTranRefNo,
                         e.wRoomCheckInDt, e.wRoomDeptDt, e.wNight, e.wUnit, CONVERT(NUMERIC(18,4),e.wPrice) AS wPrice, e.wRoomExpAmt, e.wAmount, (CASE WHEN e.wAmount >= 0 THEN e.wAmount ELSE 0 END) 
                         AS wInAmt, (CASE WHEN e.wAmount < 0 THEN e.wAmount * - 1 ELSE 0 END) AS wOutAmt, e.wExpLocation, e.wVoucherNo, e.wVoucherDt, e.wRemark, 
                         e.wPeriodCodeIn, e.wExpType, e.wExpGroup, e.wDeductType, e.wPrtPage, e.wPrtRow, e.wUpdBy, e.wUpdDt, e.wCurDateTime AS wFmDateTime, 
                         e.wCurDateTime AS wToDateTime, e.wDate AS wFmDate, e.wDate AS wToDate, e.wTotSetAmt, (CASE WHEN e.wAmount > 0 THEN (e.wAmount - e.wTotSetAmt) 
                         ELSE 0 END) AS wOutstandAmt, e.wExpSite, e.wIsAdj, ac.wCardNo AS wMemberCardNo, c.wCName AS wCompCName, c.wEName AS wCompEName, cg.wCName AS wCageCName, cg.wEName AS wCageEName,
                         c.wSortSeq AS wCompSeq, p.wCName AS wUpdCName, p.wName AS wUpdEName, a.wAgentCode, a.wAgentCode_Old, a.wAgentCode_Src, 
                         '|' + a.wAgentCode_Src + '|' + a.wAgentCode_Old + '|' AS wAgentCode_SrcStr, a.wCName AS wAgentCName, a.wEName AS wAgentEName, a.wUpLvlAgentCodeIn, 
                         a.wAllLevelAgentCodeIn, a.wLineGrp, a.wViewGrp, em1.wCName AS wExpTargetCName, em1.wEName AS wExpTargetEName, em2.wCName AS wExpCName, 
                         em2.wEName AS wExpEName, em3.wCName AS wExpSubCName, em3.wEName AS wExpSubEName, em1.wPrtGrp, ISNULL(em1.wCName, N'') 
                         + (CASE WHEN ISNULL(em1.wCName, '') <> '' AND ISNULL(em2.wCName, '') <> '' THEN ' - ' ELSE '' END) + (CASE WHEN em2.wCName IS NOT NULL 
                         THEN em2.wCName ELSE '' END) + (CASE WHEN ISNULL(em2.wCName, '') <> '' AND ISNULL(em3.wCName, '') <> '' THEN ' - ' ELSE '' END) 
                         + (CASE WHEN em3.wCName IS NOT NULL THEN em3.wCName ELSE '' END) AS wExpDesc, sp.wYear + sp.wMonth AS wYearMth, 0 AS wUpdExpItem, 
                         a.wAgentCode_Display, e.wFxRateHKD, e.wFxRateRMB, CONVERT(DATE,e.wVoucherDt) AS wFmVoucherDate,CONVERT(DATE,e.wVoucherDt) AS wToVoucherDate
						 ,e.wAmountActual_CRM,e.wInvoiceDateTime_CRM,e.wExtUpdBy,e.wExpDesc AS wOrgExpDesc
	   FROM          cteAllExpTran AS e LEFT OUTER JOIN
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
	)
	SELECT * FROM cteVwExpTran ept
	WHERE (@pCompNo = -1 OR @pCompNo = 0 OR ept.wCompNo = @pCompNo)
		AND (ISNULL(@pCageCodeIn,'') = '' OR ept.wCageCodeIn = @pCageCodeIn)
		--AND (pAgentCode = '' OR (wAgentCode = pAgentCode OR wAgentCode_Old = pAgentCode OR wAgentCode_Src = pAgentCode OR wAgentCode_Display = pAgentCode) )
		--AND (ISNULL(@pAgentCodeIn,'') = '' OR wAgentCodeIn = @pAgentCodeIn)
		AND (ISNULL(@pExpTypeCode,'') = '' OR ept.wExpTypeCode = @pExpTypeCode)
		AND (ISNULL(@pExpCategory,'') = '' OR ept.wExpCategory = @pExpCategory)
	 /*--2019-10-08_12:06:27 OP#33560 消費à消費管理 導出報表數據有誤 改爲跟卡消費管理([spq].[GetExpTranCard] wDate Filter) 
		-- 原本用的是wFmVoucherDate wToVoucherDate, 改爲&  wDate Filter: @pFromDate <= e.wDate AND @pToDate > e.wDate)
		AND (@pFDate IS NULL OR ept.wFmVoucherDate >= @pFDate)
		AND (@pTDate IS NULL OR ept.wToVoucherDate <= @pTDate)
	*/
		AND  (@pFDate IS NULL OR @pFDate <= ept.wDate) --2019-10-08_12:06:27 OP#33560 
		AND (@pTDate IS NULL OR @pTDate > ept.wDate) --2019-10-08_12:06:27 OP#33560 
		AND (ISNULL(@pPrtGrp,'') = '' OR ept.wPrtGrp = @pPrtGrp)
		AND (ISNULL(@pVoucherNo,'') = '' OR ept.wVoucherNo = @pVoucherNo)
		AND (ISNULL(@pStartWithRoomNo,'') = '' OR ept.wRoomNo LIKE (@pStartWithRoomNo + '%'))
		AND (@pExpGroup IS NULL OR (@pExpGroup = '' AND ept.wExpGroup != 'UO') OR (@pExpGroup != '' AND ept.wExpGroup = @pExpGroup))
		AND (@pExpSite IS NULL OR @pExpSite = 'ALL' OR ept.wExpSite = @pExpSite)
		AND (ISNULL(@pLineGrp,'') = '' OR ept.wLineGrp = @pLineGrp OR ept.wViewGrp = @pLineGrp)
	
END
GO
