SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnIOUTranTypeDesc]
(
	@pTranType varchar(5) -- CIO, CIR, SO, SR, IO, IR
)
RETURNS nvarchar(10)
AS
BEGIN
	declare @sType nvarchar(10)
	set @sType = 
		case 
			when  @pTranType in ('CIO','CIR') then N'公司 U'
			when  @pTranType in ('IO','IR') then N'IOU'
			when  @pTranType in ('SO','SR') then N'股本'
			when  @pTranType in ('TSO','TSR') then N'暫存'
			when  @pTranType in ('CWO','CWR') then N'客人未取'
			else @pTranType 
		end
	-- Return the result of the function
	RETURN @sType

END


GO
