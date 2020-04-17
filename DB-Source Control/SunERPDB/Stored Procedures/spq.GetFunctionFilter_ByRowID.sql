SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetFunctionFilter_ByRowID](
	/*
		exec [spq].[GetFunctionFilter_ByRowID] 80000000011197
	*/
	@pRowID			BIGINT

)

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE
	@sRowID			BIGINT = @pRowID
	

/*
	DECLARE @sResult TABLE (
		RowID  bigint,
		FunctionCd  varchar(50),
		CrtTimestamp  datetime2(7),
		LineGrp  nvarchar(10),
		DeptCode  varchar(30),
		SeqNo  int,
		FilterName  nvarchar(100),
		FilterJson  nvarchar(3000),
		RecStatus   char(1),
		UpdBy		bigint,
		UpdByCName  nvarchar(30),
		UpdDT		datetime2(7)
	)	
	--*/
	
	
	SELECT ff.RowID ,
           FunctionCd ,
           CrtTimestamp ,
           LineGrp ,
           DeptCode ,
           SeqNo ,
           FilterName ,
           FilterJson ,
		   RecStatus, 
		   UpdBy,
		   mu.wCName AS UpdByCName,
		   UpdDT
           FROM dbo.FunctionFilter ff
		   INNER JOIN RollsMary.dbo.mUsr mu ON mu.RowID = ff.UpdBy
		   WHERE ff.RowID = @sRowID


	

		



END



GO
