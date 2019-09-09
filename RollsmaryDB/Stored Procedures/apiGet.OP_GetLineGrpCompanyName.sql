SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROC [apiGet].[OP_GetLineGrpCompanyName](
  /*
    版面：Queue SMS
    exec apiGet.[OP_GetLineGrpCompanyName] 10,''
  */
  	@pCompNo INT,
	@pLineGrp NVARCHAR(10)
)
AS
BEGIN
	SET NOCOUNT ON;
    
	 EXEC [spq].[GetLineGrpCompanyName] @pCompNo,@pLineGrp

END
GO
