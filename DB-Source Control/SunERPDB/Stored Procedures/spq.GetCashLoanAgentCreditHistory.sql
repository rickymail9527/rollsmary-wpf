SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanAgentCreditHistory]
/*
	Description:
	************
	(個人借貸批額)
	This SP is used to get the credit history of an Agent from dbo.eCreditTran and dbo.eCreditTranPreset 

	Remarks: 
	********
	reference SP: [RollsMary].[spq].[GetMDCreditHistory] 

	Example Execution:
	******************
	EXEC [spq].[GetCashLoanAgentCreditHistory] 'A146156', '202003' , 1 , 20
	
	*/
    @pRefNo  VARCHAR(15),
    @pYearMth	   VARCHAR(6),
	@pPageNum INT,
	@pPageSize INT

AS
BEGIN
     SET NOCOUNT ON;

--DECLARE
--    @pRefNo        VARCHAR(15) = 'A146156',
--    @pYearMth	   VARCHAR(6) = '202003',
--	@pPageNum INT = 1,
--	@pPageSize INT = -1

	DECLARE 
		@sRefNo			VARCHAR(14) = @pRefNo,
		@sYearMth		VARCHAR(6) = @pYearMth,
		@sPageSize		INT = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
		@sPageNum		INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END,
		@sAgentCodeIn	VARCHAR(14) = ''


	/*
		DECLARE @RtnResult TABLE  (
			CreditStartDate		DATE,
			CreditEndDate		DATE,
			CurrCode			VARCHAR(3),
			CashLoanAmt			NUMERIC(18, 4),
			CashLoanAmtHKD		NUMERIC(18, 4),
			CapitalAmt			NUMERIC(18, 4),
			CapitalAmtHKD		NUMERIC(18, 4),		
			URemark				VARCHAR(20),
			AppointmentContent	nvarchar(2000) --約見內容
		)
	*/


	SELECT @sAgentCodeIn = eit.wAgentCodeIn 
	FROM RollsMary.dbo.eIOUTran eit
	WHERE 
		eit.wRefNo = @sRefNo
		AND RIGHT(eit.wTranType, 1) = 'O'


	;WITH cteAppointment AS (
		SELECT 
			ROW_NUMBER() OVER(PARTITION BY cle.InputDate ORDER BY cle.UpdDT DESC) AS RowNum, 
			cle.InputDate,
			cle.ExtContent
		FROM dbo.CashLoanExt AS cle 
		WHERE
			cle.RefNo = @sRefNo
			AND cle.RecType = 'APPOINTMENT'
	), 
	cteTmpRtn AS (
		SELECT
			DISTINCT
			ect.wCreateDate AS CreditStartDate,
			NULL AS CreditEndDate,
			ect.wCurrCode AS CurrCode,
			ISNULL(ect.wCashLoanAmt, 0) AS CashLoanAmt,
			ISNULL( CAST(ect.wCashLoanAmt * fgcla.wFxRate AS NUMERIC(18, 4)), 0) AS CashLoanAmtHKD,
			ISNULL(ect.wCapitalAmt, 0) AS CapitalAmt,
			ISNULL(CAST(ect.wCapitalAmt * fgcla.wFxRate AS NUMERIC(18, 4)), 0) AS CapitalAmtHKD,  
			ISNULL(ect.wURemark, '') AS URemark
		FROM RollsMary.dbo.eCreditTran AS ect
		LEFT JOIN RollsMary.dbo.fnGetCurrList_All('', 'HKD', @sYearMth, '') AS fgcla 
			ON fgcla.wCurrCode = ect.wCurrCode
		WHERE 
			ect.wAgentCodeIn = @sAgentCodeIn
			AND ISNULL(ect.wCashLoanAmtDiff, 0) <> 0
	),
	cteResult AS (
		SELECT 
			ctr.CreditStartDate,
            ctr.CreditEndDate,
            ctr.CurrCode,
            ctr.CashLoanAmt,
            ctr.CashLoanAmtHKD,
            ctr.CapitalAmt,
            ctr.CapitalAmtHKD,
            ctr.URemark,
            ISNULL(ta.ExtContent, '') AS AppointmentContent			 
		FROM cteTmpRtn ctr 
		LEFT JOIN cteAppointment ta
			ON ta.InputDate = ctr.CreditStartDate
			AND ta.RowNum = 1
	),
	tCount AS (
		SELECT count (*) AS RecordCount FROM cteResult
	)
	SELECT 
		tr.CreditStartDate,
		tr.CreditEndDate,
		tr.CurrCode,
		tr.CashLoanAmt,
		tr.CashLoanAmtHKD,
		tr.CapitalAmt,
		tr.CapitalAmtHKD,
		tr.URemark,
		tr.AppointmentContent,
		tc.RecordCount
	FROM cteResult tr, tCount tc
	ORDER BY
		CreditStartDate DESC
		OFFSET @sPageSize * (@sPageNum - 1) ROWS
		FETCH NEXT @sPageSize ROWS ONLY

END
GO
