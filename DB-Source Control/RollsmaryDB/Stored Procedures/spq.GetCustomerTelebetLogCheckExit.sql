SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerTelebetLogCheckExit]
	@pCompNo INT,
	@pCustId VARCHAR(25)
AS
	SELECT wRollingStatus
	FROM mCustomerTelebetLog
	WHERE wCompNo=@pCompNo  AND 
	      wCustomerID=@pCustId AND 
		  wType='CUSTLOG'
	ORDER BY wCurDateTime DESC
RETURN 0
GO
