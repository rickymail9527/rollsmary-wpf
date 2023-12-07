SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptExpTranByFilter]
(
	/*
	EXEC	[spq].[GetRptExpTranByFilter] @pCompNo = 0, 	@pCageCodeIn = N' ',@pAgentCodeIn = N'4000029818',  @pExpTypeCode = N'',
					@pFDate = '2016-01-01',	@pTDate = '2016-03-31',	@pPrtGrp = N'',@pVoucherNo = N'',	@pStartWithRoomNo = N'',	@pExpGroup = N'',
					@pExpSite = N'',	@pLineGrp = N'',	@pLocationGrp = N'',	@pCurrCode = N'' , @pLang = 'zh-TW'
	*/	
	@pCompNo		int,
	@pCageCodeIn	varchar(14),
	@pAgentCodeIn	varchar(14),
	@pExpTypeCode	varchar(30),
	@pFDate			datetime,
	@pTDate			datetime,
	@pPrtGrp		nvarchar(5),
	@pVoucherNo		nvarchar(400),
	@pStartWithRoomNo	nvarchar(200),
	@pExpGroup		varchar(10),
	@pExpSite		varchar(10),
	@pLineGrp		nvarchar(10),
	@pLocationGrp	varchar(15),
	@pCurrCode		varchar(3),
	@pLang			varchar(10)
)
AS
BEGIN

	--set @pCompNo=0
	--set @pCageCodeIn=''
	--set @pAgentCodeIn=''
	--set @pExpTypeCode=''
	--set @pFDate=null
	--set @pTDate=null
	--set @pPrtGrp=''
	--set @pVoucherNo=''
	--set @pStartWithRoomNo=''
	--set @pExpGroup=''
	--set @pExpSite=''
	--set @pLineGrp=''
	--set @pLocationGrp=''
	--set @pCurrCode=''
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
			    eet.wAmountActual_CRM,
			    eet.wIsDeposit,
				eet.wIsDepositDone,
				eet.wIsDepositExposed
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
			    vet.wAmountActual_CRM,
			    vet.wIsDeposit,
				vet.wIsDepositDone,
				vet.wIsDepositExposed
			    FROM arch.vwExpTran AS vet WITH (NOLOCK)
	),
	cteVwExpTran AS
	(
	   SELECT        e.RowID,c.wLocation AS wCompLocation ,c.wLocationGrp AS wCompLocationGrp,e.wCompNo, comp.wTitle as wCompNo_LANG, e.wCageCodeIn, e.wTranNo, e.wDate, e.wCurDateTime, e.wShift, e.wAgentCodeIn, e.wCardCodeIn, e.wCustName, e.wShopName, 
                         e.wExpTypeCode, em4.wCName, e.wExpTargetCode, e.wExpCode, e.wExpSubCode1, e.wCurCode, e.wRoomNo, e.wRoomCfmCode, e.wRoomBookDt,e.wForeignTranRefNo,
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
						 ,e.wAmountActual_CRM,e.wInvoiceDateTime_CRM,e.wExtUpdBy,e.wExpDesc AS wOrgExpDesc,
						 cast(0 as numeric(18,4)) as wAgentExpTotal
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
				  dbo.mExpense AS em4 WITH (NOLOCK) ON em4.wCompNo = e.wCompNo AND em4.wCageCodeIn = e.wCageCodeIn AND em4.wExpTypeCode = e.wExpTypeCode AND em4.wType = 'TYPE' Left join
				  dbo.mLookUpLang as comp on comp.wType = 'TT_COMPANY' and comp.wCode = e.wCompNo and comp.wLang = @pLang left join
				  dbo.mLookUpLang as expense on expense.wType = 'TT_EXP_TYPE' and expense.wCode = e.wExpTypeCode and expense.wLang = @pLang
		WHERE
			(e.wIsDeposit = 'N' OR e.wIsDepositExposed = 'Y') OR
			(e.wIsDeposit = 'Y' AND e.wIsDepositDone = 'N')
	)
	SELECT * FROM cteVwExpTran
	WHERE (@pCompNo = -1 OR @pCompNo = 0 OR cteVwExpTran.wCompNo = @pCompNo)
		AND (ISNULL(@pCageCodeIn,'') = '' OR cteVwExpTran.wCageCodeIn = @pCageCodeIn)
		AND (ISNULL(@pAgentCodeIn,'') = '' OR cteVwExpTran.wAgentCodeIn = @pAgentCodeIn)
		AND (ISNULL(@pExpTypeCode,'') = '' OR cteVwExpTran.wExpTypeCode = @pExpTypeCode)
		AND (@pFDate IS NULL OR cteVwExpTran.wFmVoucherDate >= @pFDate)
		AND (@pTDate IS NULL OR cteVwExpTran.wToVoucherDate <= @pTDate)
		AND (ISNULL(@pPrtGrp,'') = '' OR cteVwExpTran.wPrtGrp = @pPrtGrp)
		AND (ISNULL(@pVoucherNo,'') = '' OR cteVwExpTran.wVoucherNo = @pVoucherNo)
		AND (ISNULL(@pStartWithRoomNo,'') = '' OR cteVwExpTran.wRoomNo LIKE (@pStartWithRoomNo + '%'))
		AND (@pExpGroup IS NULL OR (@pExpGroup = '' AND cteVwExpTran.wExpGroup != 'UO') OR (@pExpGroup != '' AND cteVwExpTran.wExpGroup = @pExpGroup))
		AND (@pExpSite IS NULL OR @pExpSite = 'ALL' OR cteVwExpTran.wExpSite = @pExpSite)
		AND (ISNULL(@pLineGrp,'') = '' OR cteVwExpTran.wLineGrp = @pLineGrp OR cteVwExpTran.wViewGrp = @pLineGrp)
		AND (ISNULL(@pLocationGrp,'')='' OR cteVwExpTran.wCompLocationGrp=@pLocationGrp)
		AND (ISNULL(@pCurrCode, '')='' or cteVwExpTran.wCurCode=@pCurrCode)
END
GO
