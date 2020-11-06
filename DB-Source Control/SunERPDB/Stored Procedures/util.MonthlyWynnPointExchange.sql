SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[MonthlyWynnPointExchange]
/*每月月底會Call一次sql schedules jo*/
/*exec  [SUNERP].[util].[MonthlyWynnPointExchange]*/
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE  @sNow  DATETIME2 = dbo.fnUTC8Now(),
			 @sNowYearMonth     VARCHAR(6) =  '',
			 @sAgentCodeIn		VARCHAR(14),
			 @sActionType		VARCHAR(30),
			 @sUpdBy			BIGINT,
			 @sCompNo			INT,
			 @sRowID			BIGINT,
			 @sSpParam			NVARCHAR(MAX);
        
	SET @sNowYearMonth =CONVERT(VARCHAR(4), YEAR(@sNow)) + CASE WHEN MONTH(@sNow)<10 THEN '0' ELSE '' END  + CONVERT(VARCHAR(4), MONTH(@sNow));
	SET @sActionType = 'SHARE_TO_NONSHARE';
    -- Insert statements for procedure here
	DECLARE awpsCursor CURSOR FOR
	----剔除掉在後續操作中將狀態從EXPIRED變為ACTIVE的AgentCodeIn記錄
	WITH cteExpiredRecord AS
	(
		SELECT * FROM SUNERP.dbo.AgentWynnPointSpecialSet awps WHERE awps.RecStatus = 'EXPIRED' AND awps.ExpiredYearMth =  @sNowYearMonth
	),
	cteActiveRecord AS
	(
		SELECT * FROM SUNERP.dbo.AgentWynnPointSpecialSet awps WHERE awps.RecStatus = 'ACTIVE' AND awps.EffectYearMth = @sNowYearMonth 
	),
	cteActiveAgent AS
	(
		SELECT ar.AgentCodeIn,ar.CompNo,ar.UpdBy FROM cteActiveRecord ar
			INNER JOIN cteExpiredRecord awps ON ar.AgentCodeIn = awps.AgentCodeIn
			WHERE  
			awps.RecStatus = 'EXPIRED' AND awps.ExpiredYearMth = @sNowYearMonth
			AND ar.CrtTimestamp > awps.CrtTimestamp AND ar.CrtTimestamp > awps.UpdDT 
	),
	cteExpired(AgentCodeIn,UpdBy,CompNo) AS
	(
		SELECT  er.AgentCodeIn,MAX(er.UpdBy),MAX(er.CompNo) FROM cteExpiredRecord er LEFT JOIN cteActiveAgent aa ON er.AgentCodeIn = aa.AgentCodeIn 
			WHERE aa.AgentCodeIn IS NULL 
			GROUP BY er.AgentCodeIn 
	)
	SELECT AgentCodeIn,CompNo,UpdBy FROM cteExpired 

	OPEN awpsCursor
	FETCH NEXT FROM awpsCursor INTO @sAgentCodeIn,@sCompNo,@sUpdBy
	WHILE @@FETCH_STATUS = 0 
	BEGIN
		SET @sSpParam = '@pAgentCodeIn='''+ CONVERT(VARCHAR(14),@sAgentCodeIn) + '''' +
						',@pActionType=''' + CONVERT(VARCHAR(30),@sActionType) + '''' +
						',@pUpdBy=''' + CONVERT(VARCHAR(20), @sUpdBy) + '''' +
						',@pYearMth=''' + CONVERT(VARCHAR(6),ISNULL(@sNowYearMonth,'''')) +  '''' +
						', @pErrCode=@pErrCode OUTPUT' + --@pErrCode same with [spa].[ExecuteQueProcs]
						', @pErrMsg=@pErrMsg OUTPUT' 	--@pErrMsg same with [spa].[ExecuteQueProcs]

		EXEC RollsMary.spa.GetRowId 10, 'eQueProcs', @sRowID OUTPUT
		--寫到 RollsMary.dbo.eQueProcs
		INSERT INTO RollsMary.dbo.eQueProcs
		(
			RowID,
			wCompNo,
			wProcsType,
			wSpName,
			wSpParam,
			wStatus,
			wCrtDt,
			wCrtBy,
			wUpdDt,
			wUpdBy,
			wResponse,
			wPriority
		)
		VALUES
		( 
			@sRowID,	--RowId bigint
			@sCompNo,	-- wCompNo - int
			'SETWYNNPOINTEXCHANGE',		-- wProcsType - varchar(50)
			'spa.SetWynnPointExchange',		-- wSpName - varchar(50)
			@sSpParam,		--wSpParam - nvarchar(max)
			'O',			-- wStatus - varchar(1)
			SYSDATETIME(), -- wCrtDt - datetime2(7)
			1000000000,             -- wCrtBy - bigint
			SYSDATETIME(), -- wUpdDt - datetime2(7)
			1000000000,             -- wUpdBy - bigint
			N'',           -- wResponse - nvarchar(max)
			5              -- wPriority - int
		)
	FETCH NEXT FROM awpsCursor INTO @sAgentCodeIn, @sCompNo,@sUpdBy
	END
	CLOSE awpsCursor
	DEALLOCATE awpsCursor
END

GO
