SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnChipTypeDesc] 
	(
	@pType VARCHAR(2),
	@pRptType VARCHAR(1),
	@pLang varchar(2)
	)
RETURNS NVARCHAR(20)
AS
BEGIN
	declare @sDesc nvarchar(20)

	set @sDesc = ''

	if @pLang ='EN' begin
		if @pRptType in ('B','S') begin
			set @sDesc = N''
		end
		else if @pRptType ='D' begin
			if @pType = 'I' begin
				set @sDesc = N'I'
			end
			else begin
				set @sDesc = N'B' 
			end
		end
	end
	else if @pLang ='TC' begin
		if @pRptType in ('B','S') begin
			set @sDesc = N''
		end
		else if @pRptType ='D' begin
			if @pType = 'I' begin
				set @sDesc = N'存單'
			end
			else begin
				set @sDesc = N'存卡' 
			end
		end
	end

	return @sDesc
END





GO
