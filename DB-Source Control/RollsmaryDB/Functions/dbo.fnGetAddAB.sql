SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE FUNCTION [dbo].[fnGetAddAB]
(
	-- Add the parameters for the function here
	@pA VARCHAR(14),
	@pB VARCHAR(14),
	@pValue DECIMAL(18,4)
)
RETURNS DECIMAL(18,4)
AS
BEGIN
	-- Declare the return variable here
	DECLARE @rtn DECIMAL(18,4);

	IF @pA = @pB
	BEGIN
		SET @rtn = @pValue;
	END
	ELSE	
	BEGIN
		SET @rtn = 0;
	END

	-- Return the result of the function
	RETURN @rtn;

END
GO
