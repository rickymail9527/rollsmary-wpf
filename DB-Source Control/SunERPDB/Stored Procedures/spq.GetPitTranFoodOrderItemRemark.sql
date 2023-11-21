SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranFoodOrderItemRemark]

/*
	exec [spq].[GetPitTranFoodOrderItemRemark] 880000001
	*/

	@pItemChoiceRID		BIGINT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sItemChoiceRID		BIGINT = @pItemChoiceRID
	/*
DECLARE @sResult TABLE
(	RowID BIGINT,
	ItemChoiceRemark NVARCHAR(1000),
	Remark NVARCHAR(1000),
	RecStatus CHAR(1),
    UpdBy BIGINT,
    UpdDT DATETIME2(7)
)
	--*/



		SELECT 
		icd.RowID,
		ic.Remark AS ItemChoiceRemark,
		icd.Remark AS Remark,
		icd.RecStatus,
		icd.UpdBy,
		icd.UpdDT
		FROM dbo.ItemChoice ic 
		INNER JOIN dbo.ItemChoiceDtl icd ON 1 = 1
		LEFT JOIN dbo.ItemChoiceRelate icr ON icr.ItemChoiceRID = ic.RowID
		AND icr.ItemChoiceDtlRID = icd.RowID
		WHERE ic.RowID = @sItemChoiceRID

	



	
END







GO
