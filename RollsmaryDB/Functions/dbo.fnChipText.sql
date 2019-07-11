SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnChipText] 
	(
	@pChipCode varchar(10),
	@pCompNo INT
	)
RETURNS NVARCHAR(10)
AS
BEGIN
	declare @sChipText nvarchar(20)
	declare @sDefaultMainCompNo int
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')

	set @sChipText = ''
	set @pCompNo = @sDefaultMainCompNo

	set @sChipText = isnull((select wCName from mChip where wCompNo=@pCompNo and wChipCode=@pChipCode),'')

	return @sChipText
END


GO
