SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[GetExpDefault]
--string pExpTypeCode, string pExpTargetCode, string pExpCode, string pExpSubCode1
	@pExpTypeCode varchar(30),
	@pExpTargetCode varchar(30),
	@pExpCode varchar(30),
	@pExpSubCode1 varchar(30),
	@oPrice decimal(18,4) OUTPUT
AS
BEGIN
	SET @oPrice = 0;
	SELECT TOP 1 @oPrice= wPrice FROM vwExpense 
	WHERE wExpTypeCode = @pExpTypeCode AND wExpTargetCode = @pExpTargetCode AND wExpCode = @pExpCode AND wExpSubCode1 = @pExpSubCode1;
END

GO
