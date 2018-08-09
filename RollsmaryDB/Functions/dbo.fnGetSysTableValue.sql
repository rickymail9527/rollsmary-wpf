SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetSysTableValue] (
	
	@pItemCode		VARCHAR(40),
    @pCompNo		INT = 0,
    @pLocationGrp	VARCHAR(15) = ''
)
RETURNS NVARCHAR(3000)
AS
BEGIN
	DECLARE @rtn AS NVARCHAR(3000) = NULL
    
    SELECT @rtn = wValue FROM mSysTable WHERE wItemCode=@pItemCode AND wCompNo = @pCompNo AND wLocationGrp = @pLocationGrp
    
    IF @rtn IS NULL
    	SELECT @rtn = wValue FROM mSysTable WHERE wItemCode=@pItemCode AND wCompNo = 0 AND wLocationGrp = @pLocationGrp

    IF @rtn IS NULL
    	SELECT @rtn = wValue FROM mSysTable WHERE wItemCode=@pItemCode AND wCompNo = 0 AND wLocationGrp = ''
        
    RETURN ISNULL(@rtn, '')
END


GO
