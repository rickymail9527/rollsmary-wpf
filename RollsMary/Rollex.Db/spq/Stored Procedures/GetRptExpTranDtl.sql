CREATE PROCEDURE [spq].[GetRptExpTranDtl]
(
	/*
		版面:報表-->轉碼系統-->消費報表-->消費明細報表
		exec [spq].[GetRptExpTranDtl] null ,null,'',''
	*/	
	@pFromDate		DATETIME,
	@pToDate		DATETIME,
	@pAgentCodeIn   VARCHAR (14),
	@pLineGrp		VARCHAR(10) --20170516 R#30577 加上wLineGrp處理	
)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT e.wVoucherDt, e.wInvoiceDateTime_CRM, c.wCName AS wCompCName, cg.wCName AS wCageCName,
		   a.wAgentCode_Display, a.wCName as wAgentCName,
		   em.wCName AS wExpSubCName, e.wExpDesc, e.wAmount, e.wAmountActual_CRM, e.wExpGroup, e.wRemark
	FROM dbo.eExpTran e
	INNER JOIN dbo.mSettlePeriod s on s.wPeriodCodeIn = e.wPeriodCodeIn
	LEFT OUTER JOIN dbo.mCompany AS c ON c.wCompNo = e.wCompNo
	LEFT OUTER JOIN dbo.mCage AS cg ON cg.wCageCodeIn = e.wCageCodeIn
	LEFT OUTER JOIN dbo.mAgent AS a WITH (NOLOCK) ON a.wAgentCodeIn = e.wAgentCodeIn AND a.wType = 'AGENT'
    LEFT OUTER JOIN dbo.mExpense AS em WITH (NOLOCK) ON em.wCompNo = e.wCompNo AND em.wCageCodeIn = e.wCageCodeIn
		AND em.wExpCode = e.wExpTypeCode AND em.wType = 'TYPE'  AND em.wLevel = 0
	WHERE 
		 (ISNULL(@pAgentCodeIn,'') = '' OR e.wAgentCodeIn = @pAgentCodeIn) AND
		 (@pFromDate IS NULL OR CONVERT(DATE,e.wVoucherDt) >= @pFromDate) AND
		 (@pToDate IS NULL OR CONVERT(DATE,e.wVoucherDt) <= @pToDate) AND
        (@pLineGrp = '' OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp)	--20170516 R#30577 加上wLineGrp處理	
END
