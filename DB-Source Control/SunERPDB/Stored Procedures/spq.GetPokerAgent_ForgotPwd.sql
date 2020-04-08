SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerAgent_ForgotPwd]
    (
		@pAreaCode BIGINT,
		@pPhoneNo BIGINT
    )
AS 
BEGIN	  

	SELECT pa.RowID, pa.PokerNickName
	FROM dbo.PokerAgent AS pa
	WHERE Tel = CAST(@pAreaCode AS VARCHAR(10)) + '-' + CAST(@pPhoneNo AS VARCHAR(50))
		
END;



GO
