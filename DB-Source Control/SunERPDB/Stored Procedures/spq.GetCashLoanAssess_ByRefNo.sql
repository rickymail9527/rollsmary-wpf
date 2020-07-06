SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanAssess_ByRefNo]
(
	/*		
		版面: 信貸 - 聯絡紀錄 - 評估及意見

		exec spq.GetCashLoanAssess_ByRefNo 'A146156', 'N', 1, 20

	*/
	@pRefNo			VARCHAR(15), -- necessary
	@pShowAllStatus			CHAR(1),
	@pPageNum				INT,
	@pPageSize				INT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
	@sRefNo						VARCHAR(15) = @pRefNo, -- necessary
	@sShowAllStatus				CHAR(1) = @pShowAllStatus,
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;
	

	/*
    DECLARE @sRtnLst TABLE
    (
    	RowID							BIGINT,
		AssessDate						DATE,
        Assessors						nvarchar(20),
		AssessLocation					nvarchar(30),
		AssessRemark					nvarchar(2000),
		RecStatus						CHAR(1),
		RecordCount						INT
        
	);
	SELECT * FROM @sRtnLst return

	--*/
	;WITH cteCashLoanAssess AS (
	SELECT ROW_NUMBER() OVER (ORDER BY CrtTimestamp DESC) AS RowNum,
		   cla.RowID,
           cla.AssessDate,
           cla.Assessors,
           cla.AssessLocation,
           cla.AssessRemark, 
		   cla.RecStatus,
		   cla.CrtTimestamp 
	FROM dbo.CashLoanAssess cla
	WHERE RefNo = @sRefNo 
	AND (RecStatus = 'A' OR @sShowAllStatus = 'Y')
	), tCount AS (
		SELECT COUNT(*) AS RecordCount FROM cteCashLoanAssess
	)
	SELECT ccla.RowID,
           ccla.AssessDate ,
           ccla.Assessors ,
           ccla.AssessLocation ,
           ccla.AssessRemark,
		   ccla.RecStatus,
		   cnt.RecordCount 
	FROM cteCashLoanAssess ccla , tCount cnt
	ORDER BY ccla.RecStatus, ccla.AssessDate desc, ccla.CrtTimestamp desc
	OFFSET @sPageSize * ( @sPageNum - 1 ) ROWS
		   FETCH NEXT @sPageSize ROWS ONLY;
    
    
END


GO
