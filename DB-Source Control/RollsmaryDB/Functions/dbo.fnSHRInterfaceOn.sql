SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnSHRInterfaceOn] 
	(
		/*
			Select dbo.fnSHRInterfaceOn('1000010016')	-- A
			Select dbo.fnSHRInterfaceOn('1000010180')	-- AA1
		*/
		@pAgentCodeIn varchar(14)	
	)
RETURNS VARCHAR(20)
AS
BEGIN
	DECLARE @sIsSHRInterfaceOn varchar(1) = 'N'
	DECLARE @sSHRMode VARCHAR(1) = 'N'
   	DECLARE @sAgentLevel VARCHAR(5) = '0'
	DECLARE @sAgentType VARCHAR(10) = ''	
	--
	SELECT @sSHRMode = wValue FROM mSysTable WHERE wItemCode = 'SHR_MODE' AND wType = 'COMP_CTRL'		
	SELECT @sAgentLevel = wAgentLevel, @sAgentType = wType FROM mAgent WHERE wAgentCodeIn = @pAgentCodeIn
    IF ISNULL(@pAgentCodeIn, '') != '' AND @sSHRMode = 'Y' AND @sAgentLevel = '1' And @sAgentType = 'AGENT' BEGIN
		SET @sIsSHRInterfaceOn ='Y'
	END
	--------------------------------------
	Return @sIsSHRInterfaceOn
END



GO
GRANT EXECUTE ON  [dbo].[fnSHRInterfaceOn] TO [ITUserSU]
GO
