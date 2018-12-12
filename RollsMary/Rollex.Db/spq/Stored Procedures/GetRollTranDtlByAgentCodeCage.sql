CREATE PROCEDURE [spq].[GetRollTranDtlByAgentCodeCage]
(
	@pAgentCode NVARCHAR(20),
	@pCompNo		INT,
	@pYearMth	VARCHAR(6)
)
AS
BEGIN
	DECLARE @_FmDateTime AS DATETIME = CONVERT(DATETIME,@pYearMth + '01');
	SET @_FmDateTime = ISNULL(@_FmDateTime, DATEADD(HOUR,8 ,GETUTCDATE()));
	DECLARE @_ToDateTime AS DATETIME = DATEADD(MONTH,1,@_FmDateTime);

	SELECT	rtd.RowID, rtd.wCompNo,wCageCName = c.wCName,a.wAgentCode,a.wCName,rtd.wPeriodCodeIn,a.wAgentCode_Old,
			rtd.wRolling,wRollTranRolling = rtd.wRollTranBal, rtd.wDailyBal,rtd.wMthBal,rtd.wRollDateTime
	FROM    dbo.eRollTranDtl AS rtd LEFT OUTER JOIN
			dbo.mCage AS c ON rtd.wCageCodeIn = c.wCageCodeIn LEFT OUTER JOIN
			dbo.eRollTran AS rt ON rtd.wTranNo = rt.wTranNo LEFT OUTER JOIN
			dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus = 'A'
	WHERE (@pCompNo = 0 OR @pCompNo = rtd.wCompNo)
	AND (a.wAgentCode = @pAgentCode OR a.wAgentCode_Old = @pAgentCode)
	AND rtd.wRollDateTime BETWEEN @_FmDateTime AND @_ToDateTime;
END