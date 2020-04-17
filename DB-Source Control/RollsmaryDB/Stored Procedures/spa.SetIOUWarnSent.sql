SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetIOUWarnSent]
(
	@pRowID				AS			bigint

)
AS
BEGIN
	SET NOCOUNT ON	
	
	UPDATE dbo.eIOUWarn
	SET
		dbo.eIOUWarn.wStatus = 'C', wSendDateTime = dbo.fnUTC8Now() --2018-05-18 OP#18509,借貸提示SMS發送時間顯示問題
	WHERE dbo.eIOUWarn.RowID = @pRowID
	
	SELECT @pRowID;
END

GO
