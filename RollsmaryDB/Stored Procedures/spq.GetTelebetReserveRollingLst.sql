SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTelebetReserveRollingLst] (
	@pCustomerID VARCHAR(25),
	@pAgentCodeIn VARCHAR(14),
	@pPlatform VARCHAR(20),
	@pPageNumber INT = 1,
	@pPageSize INT = 20
	--EXEC [spq].[GetTelebetReserveRollingLst] '', '1000031235', 1, 20
	)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	DECLARE @sCnt INT = 0;

	SELECT @sCnt = COUNT(1) 
	FROM dbo.mCustomerTelebetLog mctl
	LEFT JOIN dbo.mAgent ma
		ON mctl.wAgentCodeIn = ma.wAgentCodeIn
	WHERE mctl.wCustomerID LIKE '%' + @pCustomerID + '%'
		AND (mctl.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
		AND mctl.wType = 'RESERVATION'
		AND mctl.wRequestStatus = 'I'

	SELECT mctl.RowID,
		@sCnt AS wTotRec,
		mctl.wAgentCodeIn,
		(CASE WHEN ma.wAgentCode_Old = '' THEN ma.wAgentCode ELSE ma.wAgentCode_Old END) AS wAgentCode,
		mctl.wCustomerID,
		mc.wTelbCustomerNumID,
		mctl.wType,
		mctl.wRolling,
		mctl.wCompNo,
		mctl.wCustomerRid,
		mctl.wTelSMS,
		mctl.wCurrCode,
		mctl.wActivationDt,
		mctl.wIsVoiceCall
	FROM dbo.mCustomerTelebetLog mctl
	LEFT JOIN dbo.mCustomer mc 
		ON mctl.wCustomerRid = mc.RowID
	LEFT JOIN dbo.mAgent ma
		ON mctl.wAgentCodeIn = ma.wAgentCodeIn
	WHERE mctl.wCustomerID LIKE '%' + @pCustomerID + '%'
		AND (mctl.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
		AND mctl.wType = 'RESERVATION'
		AND mctl.wRequestStatus = 'I'
		AND (mc.wPlatform = @pPlatform OR @pPlatform = '')
	ORDER BY ISNULL(mctl.wCurDateTime, GETDATE()) DESC OFFSET (@pPageNumber - 1) * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY
END
GO
