SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnAcctTypeNumToText] 
	(
	@pAcctNum int,
	@pLang varchar(2)
	)
RETURNS NVARCHAR(20)
AS
BEGIN
	declare @sAcctType nvarchar(20)

	set @sAcctType = ''

	if @pLang ='EN' begin
		if @pAcctNum = 0 set @sAcctType = N'NEW'
		else if @pAcctNum = 1 set @sAcctType = N'NORMAL'
		else if @pAcctNum = 2 set @sAcctType = N'GOLDEN'
		else if @pAcctNum = 3 set @sAcctType = N'VIP'
		else if @pAcctNum = 4 set @sAcctType = N'VVIP'
		else set @sAcctType = ''
	end
	else if @pLang ='TC' begin
		if @pAcctNum = 0 set @sAcctType = N'新開戶'
		else if @pAcctNum = 1 set @sAcctType = N'基本戶'
		else if @pAcctNum = 2 set @sAcctType = N'金卡'
		else if @pAcctNum = 3 set @sAcctType = N'VIP'
		else if @pAcctNum = 4 set @sAcctType = N'VVIP'
		else set @sAcctType = ''
	end

	return @sAcctType
END





GO
