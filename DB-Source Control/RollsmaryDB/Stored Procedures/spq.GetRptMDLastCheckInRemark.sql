SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDLastCheckInRemark]
(
	@pAgentCodeIn varchar(14) = ''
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
	FROM eRollTran ert
	INNER JOIN eCustWinLossTran cwt ON cwt.wRollTranNo = ert.wTranNo
	WHERE ert.wAgentCodeIn = @pAgentCodeIn
	ORDER BY cwt.wRealStartTime DESC

	-----

	;WITH cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wInDateTime, wRolling, wCompNo, wCageCodeIn, wFxRate, wTranNo, wPeriodCodeIn
		-- UNION ALL
		-- Select RowID, wAgentCodeIn, wInDateTime, wRolling, wCompNo, wCageCodeIn, wFxRate, wTranNo, wPeriodCodeIn
		-- from arch.vwRollTran WITH (nolock)
		from dbo.eRollTran WITH (nolock)
	)
	SELECT DISTINCT rt.* INTO #sAllRollTranByAgentCodeIn
	FROM cteAllRollTran rt
	WHERE rt.wAgentCodeIn = @pAgentCodeIn

	-----

	;WITH cteAllCustWinLossTran AS (
		SELECT RowID, wRollTranNo, wRelateCustWLTranRID, wRealStartTime FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock) WHERE ecwlt.wRelateCustWLTranRID = 0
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

	SELECT LTRIM(RTRIM(@sRemark)) as wRemark

	IF OBJECT_ID('tempdb..#sAllRollTranByAgentCodeIn') IS NOT NULL
		DROP TABLE #sAllRollTranByAgentCodeIn
END
GO
