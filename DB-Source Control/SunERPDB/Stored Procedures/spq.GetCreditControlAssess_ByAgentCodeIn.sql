SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlAssess_ByAgentCodeIn]
(
	/*		
		版面: 信貸 - 聯絡紀錄 - 評估及意見

		exec spq.GetCreditControlAssess_ByAgentCodeIn '1000040033', '',  1, 20

	*/
	@pAgentCodeIn			VARCHAR(14), -- necessary
	@pDept					VARCHAR(15) = '',
	@pPageNum				INT,
	@pPageSize				INT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
	@sAgentCodeIn			VARCHAR(14) = @pAgentCodeIn, -- necessary
	@sDept					VARCHAR(15) = @pDept,
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) <= 0 THEN 10 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;
	

	/*
    DECLARE @sRtnLst TABLE
    (
    	AssessDate						DATE,
        Assessors						nvarchar(20),
		AssessLocation					nvarchar(30),
		AssessRemark					nvarchar(2000),
		RecordCount						INT
        
	);
	SELECT * FROM @sRtnLst return

	--*/
	;WITH cteCreditControlAssess AS (
	SELECT ROW_NUMBER() OVER (ORDER BY CrtTimestamp DESC) AS RowNum,
		   RowID,
           AssessDate ,
           Assessors ,
           AssessLocation ,
           AssessRemark, 
		   CrtTimestamp 
	FROM dbo.CreditControlAssess 
	WHERE AgentCodeIn = @sAgentCodeIn 
	AND (Dept = @sDept OR ISNULL(@sDept,'') = '')
	AND RecStatus = 'A'
	), tCount AS (
		SELECT COUNT(*) AS RecordCount FROM cteCreditControlAssess
	)
	SELECT ccca.RowID,
           ccca.AssessDate ,
           ccca.Assessors ,
           ccca.AssessLocation ,
           ccca.AssessRemark,
		   cnt.RecordCount 
	FROM cteCreditControlAssess ccca , tCount cnt
	ORDER BY AssessDate, CrtTimestamp desc
	OFFSET @sPageSize * ( @sPageNum - 1 ) ROWS
		   FETCH NEXT @sPageSize ROWS ONLY;
    
    
END


GO
