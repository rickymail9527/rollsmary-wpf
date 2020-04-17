SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnAcctTypeToNum] 
	(
	@pAcctType VARCHAR(20)
	)
RETURNS int
AS
BEGIN
	declare @sAcctNum int

	set @sAcctNum = 0

	if @pAcctType = 'NEW' set @sAcctNum = 0
	else If @pAcctType = 'NORMAL' set @sAcctNum = 1
	else if @pAcctType = 'GOLDEN' set @sAcctNum = 2
	else if @pAcctType = 'VIP' set @sAcctNum = 3
	else if @pAcctType = 'VVIP' set @sAcctNum = 4
    else if ISNUMERIC(@pAcctType) = 1 SET @sAcctNum = CAST(@pAcctType AS INT)
	else set @sAcctNum = 0

	return @sAcctNum

END


GO
