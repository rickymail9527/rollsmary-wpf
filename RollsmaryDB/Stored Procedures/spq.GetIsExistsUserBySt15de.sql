SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIsExistsUserBySt15de]
( 
	@pSt15de		varchar(64),
	@pIsExists		bit OUTPUT
)
AS
BEGIN

	SET NOCOUNT ON

	IF EXISTS(SELECT * FROM [dbo].[mUsrLog] WHERE [wStaffCardActionCode] = @pSt15de) BEGIN
		SET @pIsExists = 1;
	END
	ELSE BEGIN
		SET @pIsExists = 0;
	END
END
GO
