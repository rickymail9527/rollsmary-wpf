SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@_FmDateTime)

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

	
		SET @sTable = 'eRollTran';
		SET @sDateTime = @_FmDateTime;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;With cteAllRollTran AS
	(
		Select RowID, wTranNo, wAgentCodeIn from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wCompNo, wPeriodCodeIn, wRolling, wRollTranBal, wDailyBal, wMthBal, wRollDateTime, wCageCodeIn, wTranNo
		from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wCompNo, wPeriodCodeIn, wRolling, wRollTranBal, wDailyBal, wMthBal, wRollDateTime, wCageCodeIn, wTranNo 
		from dbo.eRollTranDtl WITH (nolock)
	)
	SELECT	rtd.RowID, rtd.wCompNo,wCageCName = c.wCName,a.wAgentCode,a.wCName,rtd.wPeriodCodeIn,a.wAgentCode_Old,
			rtd.wRolling,wRollTranRolling = rtd.wRollTranBal, rtd.wDailyBal,rtd.wMthBal,rtd.wRollDateTime
	FROM    cteAllRollTranDtl AS rtd WITH (NOLOCK) LEFT OUTER JOIN
			dbo.mCage AS c ON rtd.wCageCodeIn = c.wCageCodeIn LEFT OUTER JOIN
			cteAllRollTran AS rt WITH (NOLOCK) ON rtd.wTranNo = rt.wTranNo LEFT OUTER JOIN
			dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus = 'A'
	WHERE (@pCompNo = 0 OR @pCompNo = rtd.wCompNo)
	AND (a.wAgentCode = @pAgentCode OR a.wAgentCode_Old = @pAgentCode)
	AND rtd.wRollDateTime BETWEEN @_FmDateTime AND @_ToDateTime;
END
GO
