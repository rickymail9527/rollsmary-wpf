SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditGroup_ByRowID]
	-- EXEC spq.GetCreditGroup_ByRowID 10000000010003
	/*
	OP 38358 戶口列表增加例會討論分類設定
	*/
	@pRowID		BIGINT
AS
BEGIN
	SET NOCOUNT ON;
	/*
		Create @result Table(
			RowID BIGINT, 
			CrtTimestamp DATETIME2(7), 
			GroupName NVARCHAR(100), 
			RecStatus CHAR(1), 		
			UpdBy BIGINT, 
			UpdDT DATETIME2(7)
		)
	--*/

	DECLARE @sRowID		BIGINT = @pRowID
	
	SELECT cg.RowID,
           cg.CrtTimestamp,
           cg.RecStatus,
           cg.GroupName,
           cg.UpdBy,
           cg.UpdDT FROM dbo.CreditGroup AS cg
		   WHERE cg.RowID = @sRowID

END
	
GO
