SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanControl_ByRefNo]
/*
	Description:
	************


	Remarks: 
	********
	現金借貸 : 到期日紀錄
	Example Execution:
	******************
	exec [spq].[GetCashLoanControl_ByRefNo] 'A146156'
	*/
    @pRefNo			VARCHAR(15) -- necessary
AS
BEGIN
    SET NOCOUNT ON;
--DECLARE
-- @pRefNo			VARCHAR(15) = 'H138373'

	/*
	DECLARE @sResult TABLE
	(
		RowID				BIGINT,
		RefNo				Varchar(15),
		RecDate				DATE,
		DueDate				DATE
		RecStatus			CHAR(1),	
		SignStatus			CHAR(1),	
		DocName				NVARCHAR(2000),
		DocumentRID			BIGINT
		
	)
	*/
	DECLARE @sRefNo VARCHAR(14) = @pRefNo


	SELECT 
	clc.RowID,
	clc.RefNo,
	clc.RecDate,
	clc.DueDate,
	clc.RecStatus,
	clc.SignStatus,
	ISNULL(STRING_AGG(ed.wDocName + '.' + ed.wDocExt, ','), '') As DocName
	FROM dbo.CashLoanControl AS clc
	LEFT JOIN RollsMary_Doc.dbo.eDocument AS ed
	ON ed.wRefRID = clc.RowID AND ed.wRefTable = 'CashLoanControl' AND ed.wStatus = 'A' AND ed.wSizeType = 'O'
	WHERE clc.RefNo = @sRefNo
	GROUP BY 
	clc.RowID,
	clc.RefNo,
	clc.RecDate,
	clc.DueDate,
	clc.RecStatus,
	clc.SignStatus
	ORDER BY clc.RecDate DESC


	
END
GO
