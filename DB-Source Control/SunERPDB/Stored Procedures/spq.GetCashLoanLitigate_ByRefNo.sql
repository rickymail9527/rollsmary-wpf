SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanLitigate_ByRefNo]
/*
	Description:
	************


	Remarks: 
	********
	現金借貸 : 訴訟記錄
	Example Execution:
	******************
		exec [spq].[GetCashLoanLitigate_ByRefNo] 'A145073', 1 , 10
	*/
    @pRefNo			VARCHAR(15), -- necessary
	@pPageNum		INT,
	@pPageSize		INT
AS
BEGIN
    SET NOCOUNT ON;

--DECLARE
--    @pRefNo			VARCHAR(15) = 'A145073', -- necessary
--	@pPageNum		INT = 1,
--	@pPageSize		INT = 10

	/*
	DECLARE @sResult TABLE
	(
		RowID				BIGINT,
		LitigateStartDate	datetime2(7),
		CaseRefNo			varchar(50),
		CaseLocation		nvarchar(200),
		LoanCertCurrCode	varchar(3),
		LoanCertAmt			NUMERIC(18,4),	
		LastUpDate			DATE,
		RecRemark			nvarchar(2000),
		RecordCount			INT
	)
	*/
	DECLARE @sRefNo VARCHAR(14) = @pRefNo,
	@sPageSize	INT = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
	@sPageNum	INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;


	 ;WITH cteResult AS (
	 SELECT
		   ccl.RowID,			
		   ccl.LitigateStartDate,
		   ccl.CaseRefNo,			
		   ccl.CaseLocation	,	
		   ccl.LoanCertCurrCode	,
		   ccl.LoanCertAmt,
		   ccl.LitigateEndDate
	FROM   dbo.CashLoanLitigate	 AS ccl		   
	WHERE  ccl.RefNo = @sRefNo
	AND ccl.RecStatus = 'A'
	)
	, cteDtl AS (
		SELECT ROW_NUMBER() OVER ( PARTITION BY ccld.LitigateRID 
							   ORDER BY ccld.RecDate  DESC , ccld.CrtTimestamp DESC  ) AS RowNum ,
		ccld.LitigateRID, ccld.RecDate, ccld.RecRemark FROM dbo.CashLoanLitigateDtl AS ccld
		INNER JOIN cteResult cr
		ON cr.RowID = ccld.LitigateRID
		WHERE ccld.RecStatus = 'A'
	
	)
	, cteRtn AS(
	SELECT ctr.RowID,
           ctr.LitigateStartDate,
           ctr.CaseRefNo,
           ctr.CaseLocation,
           ctr.LoanCertCurrCode,
           ctr.LoanCertAmt	,
		   cdl.RecDate AS LastUpDate,
		   ISNULL(cdl.RecRemark, '') AS RecRemark,
		   ctr.LitigateEndDate
	FROM cteResult ctr
	LEFT JOIN  cteDtl cdl
	ON ctr.RowID = cdl.LitigateRID AND cdl.RowNum = 1
	)
	,cteCount AS (
	SELECT COUNT(1) As RecordCount 
	FROM cteRtn
	)
	

	SELECT ctr.RowID,
           ctr.LitigateStartDate,
           ctr.CaseRefNo,
           ctr.CaseLocation,
           ctr.LoanCertCurrCode,
           ctr.LoanCertAmt,
           ctr.LastUpDate,
           ctr.RecRemark,
		   ctr.LitigateEndDate,
           cc.RecordCount FROM cteRtn ctr, cteCount cc
	ORDER BY LitigateStartDate DESC
	OFFSET @sPageSize * (@sPageNum - 1) ROWS
	FETCH NEXT @sPageSize ROWS ONLY

	
END
GO
