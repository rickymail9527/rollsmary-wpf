SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCustomerTelebetLogUsingExtNo] (
	/*
EXEC spq.GetCustomerTelebetLog_Telebet 33, ''
*/
	@pCompNo INT
	)
AS
SELECT mctl.RowID,
	(mc.wTelbCustomerID + (CASE WHEN mctl.wRollingStatus = 3 THEN + N' (未登入)' ELSE '' END)) AS wTelbCustomerID,
	mc.wCustCName,
	mctl.wExtNo,
	ma.wAgentCode,
	mctl.wReservedBy
FROM dbo.mCustomerTelebetLog mctl
INNER JOIN dbo.mAgent ma
	ON ma.wAgentCodeIn = mctl.wAgentCodeIn
INNER JOIN dbo.mCustomer mc
	ON mc.RowID = mctl.wCustomerRid
WHERE mctl.wCompNo = @pCompNo
	AND mctl.wType = 'CUSTLOG'
	AND mctl.wRollingStatus NOT IN ('2', '9')
	AND ISNULL(mctl.wExtNo, '0') <> '0'
ORDER BY mctl.wCurDateTime DESC
GO
