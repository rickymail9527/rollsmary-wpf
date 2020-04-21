SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spq].[GetCustomerCountTelebetTran] (
	/*
		exec spq.GetCustomerCountTelebetTran 36, 'CAGE'
	*/
	@pCompNo AS INT,
	@pOperateType AS VARCHAR(10)
	)
AS
BEGIN
	SET NOCOUNT ON

	--SELECT COUNT (*) FROM  mCustomerTelebetLog Where wCompNo = @pCompNo and wRequestStatus='I' AND wOperateType = @pOperateType AND wType <> 'PLAYEXIT'
	SELECT COUNT(1) AS cnt,
		MAX(mctl.wCurDateTime) AS wUpdateDate
	FROM RollsMary.dbo.mCustomerTelebetLog mctl
	WHERE mctl.wCompNo = @pCompNo
		AND mctl.wRequestStatus = 'I'
		AND mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE', 'RESERVATION')
		AND (
			(
				ISNULL(mctl.wActivationDt, mctl.wCurDateTime) < DATEADD(HOUR, 1, GETDATE())
				AND @pOperateType = 'CAGE'
				)
			OR (
				ISNULL(mctl.wActivationDt, mctl.wCurDateTime) < DATEADD(MINUTE, 15, GETDATE())
				AND @pOperateType = 'PLACE'
				)
			)
END
GO
