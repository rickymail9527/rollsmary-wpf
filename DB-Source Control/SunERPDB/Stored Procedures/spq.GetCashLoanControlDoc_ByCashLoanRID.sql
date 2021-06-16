SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanControlDoc_ByCashLoanRID]
(
	--exec [spq].[GetCashLoanControlDoc_ByCashLoanRID] '10000000010000'
	@pCashLoanRID BIGINT
)
AS
BEGIN 
	SET NOCOUNT ON;
	DECLARE @sCashLoanRID BIGINT = @pCashLoanRID;
	
	/*
		CREATE TABLE @resultTable (
			RowID				BIGINT,
			RecGuid				VARCHAR(30), 
			UpdByCName			NVARCHAR(30),
			DocName				NVARCHAR(150),
			UpdDT				DATETIME2(7),
			RefTable			VARCHAR(50)

		)
		SELECT * from @resultTable RETURN;
	*/

	SELECT ed.RowID, 
	ed.wGuid AS RecGuid, 
	mu.wCName AS UpdByCName, 
	ed.wDocName + CASE WHEN ISNULL(ed.wDocExt, '') = '' THEN '' ELSE +'.' + ed.wDocExt END AS DocName,
	ed.wUpdDt AS UpdDT,
	'CashLoanControl' AS RefTable
	FROM RollsMary_Doc.dbo.eDocument AS ed
	INNER JOIN RollsMary.dbo.mUsr AS mu
	ON ed.wUpdBy = mu.RowID
	WHERE ed.wRefTable = 'CashLoanControl' 
	AND ed.wRefRID = @sCashLoanRID
	AND ed.wStatus = 'A'
	AND ed.wSizeType = 'O'

END 

GO
