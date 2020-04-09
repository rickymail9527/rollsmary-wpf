SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnGetCompRelateAgentCodeIn]
(
	/*
		select dbo.fnGetCompRelateAgentCodeIn(0, 'ZZ')
		select dbo.fnGetCompRelateAgentCodeIn(70, 'ZZ')
		select dbo.fnGetCompRelateAgentCodeIn(60, 'ZZ')
	*/
	-- Add the parameters for the function here
	@pCompNo INT,
	@pShareGrp NVARCHAR(10)
)
RETURNS VARCHAR(14)
AS
BEGIN
	-- Declare the return variable here
	DECLARE @sAgentCodeIn VARCHAR(14) = '',
			@sIsCompRelate VARCHAR(1) = 'N';

	SELECT @sIsCompRelate = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_COMPRELATE'

	SELECT @sAgentCodeIn = scrl.wAgentCodeIn 
	FROM dbo.mAgentCompRelate scrl WITH (NOLOCK)
	WHERE 
		@sIsCompRelate = 'Y'
		AND scrl.wIsDefault = 'Y'
		AND scrl.wCompNo = @pCompNo
		AND scrl.wShareGrp = @pShareGrp

	-- Return the result of the function
	RETURN @sAgentCodeIn

END
GO
