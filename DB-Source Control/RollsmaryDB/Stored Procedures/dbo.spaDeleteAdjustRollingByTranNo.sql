SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spaDeleteAdjustRollingByTranNo]
(
	@pShift4TranNo		NVARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON;
    
   	DELETE eRollTranDtlRatio WHERE wReferRid IN (SELECT RowId FROM eROllTranDtl WHERE wTranNo = @pShift4TranNo AND wShift = '4')
    DELETE eRollTranDtl WHERE wTranNo = @pShift4TranNo AND wShift = '4'
    DELETE eROllTran WHERE wTranNo = @pShift4TranNo AND wSHift = '4'
    
END



GO
