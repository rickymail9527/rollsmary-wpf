SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptMDLastCheckInRemark]
(
	@pAgentCodeIn VARCHAR(14) = ''
)
AS
BEGIN
	/*
	exec [spq].[GetRptMDLastCheckInRemark] '1000010180'

	ref: [apiGet].[GetSMSCustWinLoss]
	*/

	SET NOCOUNT ON;

	DECLARE @sRemark NVARCHAR(1000) = ''

	select @sRemark as wRemark return;

	DECLARE @sNowDt DATETIME2(7) = dbo.fnUTC8Now()

	DECLARE @sIsCageFirst CHAR(1)
	DECLARE @sIsGrpFirst CHAR(1)
	DECLARE @sThisMonthGrpCount INT = 0
	DECLARE @sDaysAfterLastCheckIn INT = 0

	-----

	SELECT TOP 1 @sIsCageFirst = ert.wIsCageFirst
		,@sIsGrpFirst = ert.wIsGrpFirst
	FROM RollsMary.dbo.eRollTran ert
	INNER JOIN PitTran pt ON pt.RollTranNo = ert.wTranNo
	WHERE ert.wAgentCodeIn = @pAgentCodeIn
	ORDER BY pt.CheckInDT DESC

	-----

	;WITH cteAllRollTran AS
	(
		SELECT RowID, wAgentCodeIn, wInDateTime, wRolling, wCompNo, wCageCodeIn, wFxRate, wTranNo, wPeriodCodeIn
		-- UNION ALL
		-- Select RowID, wAgentCodeIn, wInDateTime, wRolling, wCompNo, wCageCodeIn, wFxRate, wTranNo, wPeriodCodeIn
		-- from arch.vwRollTran WITH (nolock)
		FROM RollsMary.dbo.eRollTran WITH (NOLOCK)
	)
	SELECT DISTINCT rt.* INTO #sAllRollTranByAgentCodeIn
	FROM cteAllRollTran rt
	WHERE rt.wAgentCodeIn = @pAgentCodeIn

	-----

	;WITH cteAllCustWinLossTran AS (
		SELECT RowID, RollTranNo AS wRollTranNo, '' AS wRelateCustWLTranRID, CheckInDT As wRealStartTime FROM PitTran AS pt WITH (NOLOCK) --WHERE ecwlt.wRelateCustWLTranRID = 0
		-- UNION ALL
		-- SELECT RowID, wRollTranNo, wRelateCustWLTranRID, wRealStartTime FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock)
	)
	SELECT @sThisMonthGrpCount = COUNT(1),
		@sDaysAfterLastCheckIn = DATEDIFF(DAY, MAX(ecwlt.wRealStartTime), @sNowDt)
	FROM #sAllRollTranByAgentCodeIn art WITH(NOLOCK)
	INNER JOIN cteAllCustWinLossTran ecwlt WITH (NOLOCK) ON ecwlt.wRollTranNo = art.wTranNo
	WHERE art.wAgentCodeIn = @pAgentCodeIn
	AND art.wPeriodCodeIn LIKE '%' + CONVERT(VARCHAR(6), @sNowDt, 112) + '%'
	-- AND ecwlt.wRelateCustWLTranRID = 0

	-----

	-- SET @sIsCageFirst = 'Y'
	-- SET @sIsGrpFirst = 'Y'
	-- SET @sThisMonthGrpCount = 30
	-- SET @sDaysAfterLastCheckIn = 31

	-----

	IF(@sIsGrpFirst = 'Y')
	BEGIN
		SET @sRemark = @sRemark + N'首次集團 '
	END	

	IF(@sThisMonthGrpCount >= 1)
	BEGIN
		SET @sRemark = @sRemark + N'本月入場第' + CONVERT(NVARCHAR(10), @sThisMonthGrpCount) + N'場 '
	END

	IF(ISNULL(@sDaysAfterLastCheckIn, 0) > 30)
	BEGIN
		SET @sRemark = @sRemark + N'上次入場 <' + CONVERT(NVARCHAR(10), @sDaysAfterLastCheckIn) + N'> 天前到訪 '
	END

	SELECT LTRIM(RTRIM(@sRemark)) AS wRemark

	IF OBJECT_ID('tempdb..#sAllRollTranByAgentCodeIn') IS NOT NULL
		DROP TABLE #sAllRollTranByAgentCodeIn
END

GO
