SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetVerifyPokerRegister]
    (
		@pPokerNickName NVARCHAR(50),
		@pSessionRID BIGINT,
		@pErrCode INT OUTPUT,    
        @pErrMsg nvarchar(200) OUTPUT     

    )
AS 
    BEGIN	  

	IF (SELECT COUNT(1) FROM dbo.PokerAgent WHERE PokerNickName=@pPokerNickName)>0 BEGIN
		SET @pErrCode=2105;
		SET @pErrMsg='PokerNickName is already exist.'
		RETURN;
	END


	IF (ISNULL(@pSessionRID,0)=0)BEGIN
		SET @pErrCode=2104;
		SET @pErrMsg='need a guest session.'
		RETURN;
	END

	IF (SELECT UserType FROM dbo.PokerSession WHERE RowID=@pSessionRID)<>'guest' BEGIN
		SET @pErrCode=2107;
		SET @pErrMsg='it has to be a guest user.'
		RETURN;
	END

	SELECT ps.RowID AS PokerSessionRID,
           ps.AgentCodeIn,
		   ps.UserType,
           ps.AppName,
           ps.ExtToken,
           ps.IpAddr,
           ps.RecStatus,
           ps.UpdBy,
           ps.UpdDT,
           ps.VoidBy,
           ps.VoidDT        
	FROM dbo.PokerSession ps
	WHERE ps.RowID=@pSessionRID
	AND ps.RecStatus='A';
	 
    

    END
GO
