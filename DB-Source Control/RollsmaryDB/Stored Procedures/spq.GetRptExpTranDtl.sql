SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFromDate)

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchExpTran VARCHAR(1);

		SET @sTable = 'eExpTran';
		SET @sDateTime = @pFromDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchExpTran OUTPUT;	--varchar(1)
	
	;WITH cteAllExpTran AS (
		  SELECT eet.wVoucherDt, eet.wInvoiceDateTime_CRM, eet.wExpDesc, eet.wAmount, eet.wAmountActual_CRM, eet.wExpGroup, eet.wRemark, eet.wPeriodCodeIn, eet.wCompNo, eet.wCageCodeIn,
		  eet.wAgentCodeIn, eet.wExpTypeCode, eet.wIsDeposit, eet.wIsDepositExposed, eet.wIsDepositDone, eet.wBookingRid, eet.wRefRid
		  FROM dbo.eExpTran AS eet
		  UNION ALL
		  SELECT vet.wVoucherDt, vet.wInvoiceDateTime_CRM, vet.wExpDesc, vet.wAmount, vet.wAmountActual_CRM, vet.wExpGroup, vet.wRemark, vet.wPeriodCodeIn, vet.wCompNo, vet.wCageCodeIn,
		  vet.wAgentCodeIn, vet.wExpTypeCode, vet.wIsDeposit, vet.wIsDepositExposed, vet.wIsDepositDone, vet.wBookingRid, vet.wRefRid
		  FROM arch.vwExpTran AS vet WHERE @sUseArchExpTran = 'Y'
	), cteAllDeposie AS (
		SELECT e.wVoucherDt, e.wInvoiceDateTime_CRM, c.wCName AS wCompCName, cg.wCName AS wCageCName,
			   a.wAgentCode_Display, a.wCName as wAgentCName,em.wCName AS wExpSubCName, e.wExpDesc, e.wAmount, e.wAmountActual_CRM, e.wExpGroup, 
			   IIF (CHARINDEX(N'代訂人電話',e.wRemark) > 0,SUBSTRING(e.wRemark,0,CHARINDEX(N'代訂人電話',e.wRemark)), e.wRemark) AS wRemark,
			   e.wBookingRid, e.wRefRid, e.wIsDeposit, e.wIsDepositDone, e.wPeriodCodeIn
		FROM cteAllExpTran e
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
			AND 
			(ISNULL(e.wIsDeposit, 'N') = 'N' OR (e.wIsDeposit = 'Y' AND (e.wIsDepositExposed = 'Y' OR e.wIsDepositDone = 'N')))  -- CRM 按金不是所有都匯出
	), cetSumDeposie AS (
		SELECT c.wBookingRid, c.wRefRid, c.wPeriodCodeIn, CASE WHEN ISNULL(SUM(ISNULL(c.wAmount, 0)), 0) = 0 THEN 'Y' ELSE 'N' END AS wIsHiddenDeposie 
		FROM cteAllDeposie AS c
		WHERE c.wIsDeposit = 'Y' AND c.wIsDepositDone = 'Y'
		GROUP BY c.wBookingRid, c.wRefRid, c.wPeriodCodeIn
	)
	SELECT d.wVoucherDt, d.wInvoiceDateTime_CRM, d.wCompCName, d.wCageCName, d.wAgentCode_Display, d.wAgentCName,d.wExpSubCName, d.wExpDesc, 
		   d.wAmount, d.wAmountActual_CRM, d.wExpGroup, d.wRemark
		FROM cteAllDeposie AS d 
			LEFT OUTER JOIN cetSumDeposie AS c ON d.wBookingRid = c.wBookingRid AND d.wRefRid = c.wRefRid AND d.wPeriodCodeIn = c.wPeriodCodeIn
		WHERE ISNULL(c.wIsHiddenDeposie, 'N') = 'N';
END

GO
