SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetApiAuthTran]
	@pAgentCodeIn	VARCHAR(14),
	@pFromDate	datetime,
	@pToDate datetime
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFromDate)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheApiAuthTran VARCHAR(1);

	SET @sTable = 'eApiAuthTran';
	SET @sDateTime = @pFromDate;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheApiAuthTran OUTPUT; 	
							
	IF @@TRANCOUNT = 0
		SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

     WITH cteAllApiAuthTran AS (
	   SELECT RowID, wType, wProcessType, wAgentCodeIn, wAgentCodeIn_Auth, wCurDateTime, wReferGuid, wGuid, wOneTimePassword, 
	   wStatus, wFailCnt, wIVRFailCnt, wSysFailCnt, wResetOTPCnt 
	   FROM dbo.eApiAuthTran AS eaat
	   UNION ALL
	   SELECT RowID, wType, wProcessType, wAgentCodeIn, wAgentCodeIn_Auth, wCurDateTime, wReferGuid, wGuid, wOneTimePassword, 
	   wStatus, wFailCnt, wIVRFailCnt, wSysFailCnt, wResetOTPCnt  
	   FROM arch.vwApiAuthTran AS vaat WHERE @sUseArcheApiAuthTran = 'Y'
	)
	SELECT eaat.*, ag.wAgentCode_Display, ag.wCName, ag2.wCName AS wAuthCName FROM cteAllApiAuthTran eaat 
	INNER JOIN dbo.mAgent ag
	ON ag.wAgentCodeIn = eaat.wAgentCodeIn
	INNER JOIN dbo.mAgent ag2
	ON ag2.wAgentCodeIn = eaat.wAgentCodeIn_Auth
	WHERE eaat.wType = 'SUN' 
	AND eaat.wProcessType = 'setTransferCentre'
	AND (eaat.wAgentCodeIn = @pAgentCodeIn or @pAgentCodeIn = '')
	AND(@pFromDate is null OR eaat.wCurDateTime >= @pFromDate)
	AND(@pToDate is null OR eaat.wCurDateTime < DATEADD(DAY, 1, @pToDate))

	OPTION  ( RECOMPILE );
		
END


GO
