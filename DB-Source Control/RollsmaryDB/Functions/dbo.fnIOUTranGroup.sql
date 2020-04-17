SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnIOUTranGroup]
(
	@pTranType varchar(5) -- CIO, CIR, SO, SR, IO, IR
)
RETURNS varchar(5)
AS
BEGIN
	declare @sType varchar(5)
	-- Add the T-SQL statements to compute the return value here
	set @sType = 
		case 
			when  @pTranType in ('CIO','CIR') then 'CI'
			when  @pTranType in ('IO','IR') then 'I'
			when  @pTranType in ('SO','SR') then 'S'
			when  @pTranType in ('TSO','TSR') then 'TS'
			when  @pTranType in ('CWO','CWR') then 'CW'
			else ''
		end
	-- Return the result of the function
	RETURN @sType

END


GO
