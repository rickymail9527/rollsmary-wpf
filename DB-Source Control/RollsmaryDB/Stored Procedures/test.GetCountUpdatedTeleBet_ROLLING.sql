SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[GetCountUpdatedTeleBet_ROLLING] (@pLatestUpdateTime DATETIME2)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT COUNT(*) AS wCount,
		max(m.wUpdDt) AS wUpdDt,
		m.wCompNo,
		MAX(u.wCName) AS wUpdByName
	FROM mCustomerTelebetLog m WITH (INDEX (PI_mCustomerTelebetLog03))
	LEFT JOIN mUsr u
		ON m.wUpdBy = u.RowID
	WHERE wRequestStatus <> 'F'
		AND m.wOperateType = 'CAGE'
		AND m.wType IN ('BUYCHIP', 'BUYCHIPONCE', 'RESERVATION')
		AND m.wCurDateTime > DATEADD(DAY, -2, GETDATE())
	--AND m.wUpdDt > @pLatestUpdateTime
	GROUP BY m.wCompNo
	ORDER BY max(m.wUpdDt) DESC
END
GO
