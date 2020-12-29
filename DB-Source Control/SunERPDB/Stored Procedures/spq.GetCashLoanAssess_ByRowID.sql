SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanAssess_ByRowID]
(
	--exec [spq].[GetCashLoanAssess_ByRowID] '10000000010000'
	@pRowID BIGINT
)
AS
BEGIN 
	SET NOCOUNT ON;
	DECLARE @sRowID BIGINT = @pRowID;
	
	/*
		CREATE TABLE @resultTable (
			RowID				BIGINT,
			RefNo				VARCHAR(15),
			CrtTimestamp		DATETIME2(7),
			AssessDate			DATE, -- 日期
			Assessors			nvarchar(20),
			AssessLocation		nvarchar(30), 
			AssessRemark		nvarchar(2000),
			RecStatus			CHAR(1),
			UpdBy				BIGINT,
			UpdDT				DATETIME2(7)

		)

		SELECT * from @resultTable RETURN;
	*/

	SELECT 
		cla.RowID,
		cla.RefNo,
		cla.CrtTimestamp,
		cla.AssessDate,
		cla.Assessors,
		cla.AssessLocation,
		cla.AssessRemark,
		cla.RecStatus,
        cla.UpdBy,
        cla.UpdDT
	FROM dbo.CashLoanAssess cla WITH (nolock)
	WHERE RowID = @sRowID

END 

GO
