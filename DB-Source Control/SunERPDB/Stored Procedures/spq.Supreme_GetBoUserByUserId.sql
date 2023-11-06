SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

Create PROCEDURE [spq].[Supreme_GetBoUserByUserId]
(						  
   @pUsrId VARCHAR(20) 
)
AS
BEGIN
	SET NOCOUNT ON;
						 
	SELECT RowID FROM RollsMary.dbo.mUsr
	WHERE  wUsrId=@pUsrId	 	

END
GO
