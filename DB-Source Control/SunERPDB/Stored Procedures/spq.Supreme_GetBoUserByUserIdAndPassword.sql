SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

Create PROCEDURE [spq].[Supreme_GetBoUserByUserIdAndPassword]
(						  
   @pUsrId VARCHAR(20) ,
   @pPwd VARCHAR(200)
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT RowID FROM RollsMary.dbo.mUsr
	WHERE wUsrId=@pUsrId AND wPass=@pPwd 
END
GO
