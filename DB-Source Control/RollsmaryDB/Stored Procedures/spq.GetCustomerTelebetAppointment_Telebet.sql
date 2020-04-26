SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCustomerTelebetAppointment_Telebet] (
/*
	EXEC spq.GetCustomerTelebetTran_Telebet 33, 'CAGE', ''
*/
	@pCompNo INT,
	@pOperateType VARCHAR(10),
	@pLineGrp NVARCHAR(10)
	)
AS
SELECT *
FROM dbo.mCustomerTelebetLog mctl
LEFT JOIN dbo.mAgent ma
	ON ma.wAgentCodeIn = mctl.wAgentCodeIn
WHERE mctl.wCompNo = @pCompNo
	AND mctl.wRequestStatus = 'I'
	AND mctl.wType = 'RESERVATION'
	AND mctl.wType = 'CAGE'
	AND (
		ma.wLineGrp = @pLineGrp
		OR @pLineGrp = ''
		)
ORDER BY mctl.wCurDateTime DESC
GO
