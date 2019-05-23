SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnChipTranTypeDesc] 
	(
	@pTranType VARCHAR(2),
	@pRptType VARCHAR(1),
	@pLang varchar(2)
	)
RETURNS NVARCHAR(20)
AS
BEGIN
	declare @sDesc nvarchar(20)

	set @sDesc = ''

	if @pLang ='EN' begin
		if @pRptType ='B' begin
			set @sDesc = N'B/F'
		end
		else if @pRptType ='S' begin
			set @sDesc = N'Summary'
		end
		else if @pRptType ='D' begin
			if @pTranType = 'CS' begin
				set @sDesc = N'Deposit'
			end
			else begin
				set @sDesc = N'Draw' 
			end
		end
	end
	else if @pLang ='TC' begin
		if @pRptType ='B' begin
			set @sDesc = N'承前'
		end
		else if @pRptType ='S' begin
			set @sDesc = N'結餘'
		end
		else if @pRptType ='D' begin
			if @pTranType = 'CS' begin
				set @sDesc = N'存入'
			end
			else begin
				set @sDesc = N'提取' 
			end
		end
	end

	return @sDesc
END





GO
