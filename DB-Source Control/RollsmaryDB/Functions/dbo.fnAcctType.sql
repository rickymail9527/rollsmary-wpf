SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnAcctType] 
	(
	@pType nvarchar(20),
	@pLang varchar(2)
	)
RETURNS NVARCHAR(20)
AS
BEGIN
	declare @sAcctType nvarchar(20)

	set @sAcctType = ''

	if @pLang ='EN' begin
		if @pType = N'新開戶' set @sAcctType = N'NEW'
		else if @pType = N'基本戶' set @sAcctType = N'NORMAL'
		else if @pType = N'金卡' set @sAcctType = N'GOLDEN'
		else if @pType = N'VIP' set @sAcctType = N'VIP'
		else if @pType = N'VVIP' set @sAcctType = N'VVIP'
		else set @sAcctType = ''
	end
	else if @pLang ='TC' begin
		if @pType = 'NEW' set @sAcctType = N'新開戶'
		else if @pType = 'NORMAL' set @sAcctType = N'基本戶'
		else if @pType = 'GOLDEN' set @sAcctType = N'金卡'
		else if @pType = 'VIP' set @sAcctType = N'VIP'
		else if @pType = 'VVIP' set @sAcctType = N'VVIP'
		else set @sAcctType = ''
	end

	return @sAcctType
END




GO
