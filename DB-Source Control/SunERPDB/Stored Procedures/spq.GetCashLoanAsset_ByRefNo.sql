SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanAsset_ByRefNo]
/*

*/
(
	-- exec [spq].[GetCashLoanAsset_ByRefNo] 'A146156', 1, 20
	@pRefNo			AS VARCHAR(15),
	@pPageNum		AS int,
	@pPageSize		AS int
)
AS
BEGIN 
	SET NOCOUNT ON;

--DECLARE
--	@pRefNo			AS VARCHAR(15) = 'A146156',
--	@pPageNum		AS INT = 1,
--	@pPageSize		AS INT = 20
    
	DECLARE @sRefNo  VARCHAR(15) = @pRefNo,
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;
	/*
		CREATE TABLE @resultTable (
			RowID bigint, 
			ContactRID bigint, 			
			RecDate Date,  
			RecStartDate Date,
			RecRemark NVARCHAR(2000), 
			UpdBy BIGINT, -- 
			UpdByCName NVARCHAR(30),
			RecordCount int
		)

	*/
	
	WITH cteCashLoanContactDtl AS (
		SELECT 
			clcd.RowID,
            clcd.ContactRID,
            clcd.RecDate,
            clcd.RecStartDate,
            clcd.RecRemark,
            clcd.UpdBy,
			ISNULL(mu.wCName, '') AS UpdByCName,
			@pRefNo AS RefNo
		FROM dbo.CashLoanContact AS clc
		INNER JOIN dbo.CashLoanContactDtl AS clcd WITH (nolock)
		ON clc.RowID = clcd.ContactRID
		LEFT JOIN RollsMary.dbo.mUsr AS mu
		ON clcd.UpdBy = mu.RowID
		WHERE 
		clc.RefNo = @sRefNo
		AND clcd.RecType = 'ASSET'
		AND clc.RecStatus = 'A'
	),
	tCount AS (
		SELECT COUNT(*) AS RecordCount FROM cteCashLoanContactDtl
	)
		
	SELECT 
           clcd.RowID,
           clcd.ContactRID,
           clcd.RecDate,
           clcd.RecStartDate,
           clcd.RecRemark,
           clcd.UpdBy,
           clcd.UpdByCName,
		   clcd.RefNo,
           cnt.RecordCount
	FROM cteCashLoanContactDtl clcd, tCount cnt
	ORDER BY clcd.RecStartDate DESC
	OFFSET (@sPageNum -1) *@sPageSize ROWS
		FETCH NEXT @sPageSize ROWS ONLY;
END 

GO
