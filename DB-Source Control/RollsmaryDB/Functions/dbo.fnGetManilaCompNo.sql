SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnGetManilaCompNo]
(
	/*
		Select * FROM  dbo.fnGetManilaCompNo()		
	*/
	
	
)
RETURNS
@sRateList Table
	(
		wCompNo INT
	)
AS
BEGIN
	----
	-- 33,34,36,37,38 (manila comp but 晨麗撲克王 no Rolling)
	INSERT @sRateList
	(
	    wCompNo
	)
	SELECT item FROM fnSplit((Select wValue from mSysTable Where wItemCode='MANILA_COMP'), ',')
	RETURN ;
END

GO
GRANT SELECT ON  [dbo].[fnGetManilaCompNo] TO [acssupport]
GO
GRANT VIEW DEFINITION ON  [dbo].[fnGetManilaCompNo] TO [acssupport]
GO
