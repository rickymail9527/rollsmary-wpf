SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanLitigate_ByRowID]
/*
	Description:
	************
	This SP Get records from  dbo.CashLoanLitigate

	Remarks: 
	********
	現金借貸 -> 訴訟POPUP


	Example Execution:
	******************
	exec spq.GetCashLoanLitigate_ByRowID  10000000010000
	*/
    @pRowID BIGINT
AS
BEGIN
    SET NOCOUNT ON;
	
	DECLARE 
	@sRowID BIGINT = @pRowID

	/*
	DECLARE @sResult TABLE
	(
		RowID					BIGINT,
		RefNo					varchar(15),
		CrtTimestamp			DATETIME2(7),
		LitigateStartDate		DATE,		-- 開始訴訟日期
		LitigateEndDate			DATE,		-- 訴訟結束日期
		CaseLocation			NVARCHAR(200),		-- 案件地區
		CaseRefNo				VARCHAR(50),		-- 案件編號
		LitigateRemark			NVARCHAR(2000),		-- 備註
		LawFirm					NVARCHAR(2000),		-- 律師樓
		LoanCertCurrCode		VARCHAR(3),			-- 借款憑證CurrCode
		LoanCertAmt				NUMERIC(18,4),		-- 借款憑證金額
		CaseInterestCurrCode	VARCHAR(3),			-- 案件利益CurrCode
		CaseInterestAmt			NUMERIC(18,4),		-- 案件利益值
		RecStatus				CHAR(1),
		UpdBy					BIGINT,
	    UpdDT					DATETIME2(7),
		AgentCodeDisplay		NVARCHAR(30)
	)
	*/

	SELECT
	cll.RowID,
    cll.RefNo,
    cll.CrtTimestamp,
    cll.LitigateStartDate,
    cll.LitigateEndDate,
    cll.CaseLocation,
    cll.CaseRefNo,
    cll.LitigateRemark,
    cll.LawFirm,
    cll.LoanCertCurrCode,
    cll.LoanCertAmt,
    cll.CaseInterestCurrCode,
    cll.CaseInterestAmt,
    cll.RecStatus,
    cll.UpdBy,
    cll.UpdDT,
	ma.wAgentCode_Display AS AgentCodeDisplay
	FROM dbo.CashLoanLitigate AS cll
	INNER JOIN RollsMary.dbo.mAgentIOU AS mai
	ON mai.wRefNo = cll.RefNo
	INNER JOIN RollsMary.dbo.mAgent AS ma
	ON ma.wAgentCodeIn = mai.wAgentCodeIn
	WHERE
	cll.RowID = @sRowID
		
	

		

END
GO
