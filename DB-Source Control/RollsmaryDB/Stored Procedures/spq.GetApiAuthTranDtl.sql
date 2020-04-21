SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetApiAuthTranDtl]
	@pAgentCodeIn	VARCHAR(14),
	@pFromDate	datetime,
	@pToDate datetime
AS
BEGIN
	SET NOCOUNT ON;
	
	IF @@TRANCOUNT = 0
		SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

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

     ;WITH cteAllApiAuthTran AS (
	   SELECT RowID, wType, wProcessType, wAgentCodeIn, wCurDateTime FROM dbo.eApiAuthTran AS eaat
	   UNION ALL
	   SELECT RowID, wType, wProcessType, wAgentCodeIn, wCurDateTime FROM arch.vwApiAuthTran AS vaat WHERE @sUseArcheApiAuthTran = 'Y'
	), cteAllApiAuthTranDtl AS (
	   SELECT RowID, wRefRowID, wProcessID, wStartDateTime, wQueryStr FROM dbo.eApiAuthTranDtl AS eaatd
	   UNION ALL
	   SELECT RowID, wRefRowID, wProcessID, wStartDateTime, wQueryStr FROM arch.vwApiAuthTranDtl AS vaatd WHERE @sUseArcheApiAuthTran = 'Y'
	)
	SELECT eaatd.* FROM 
	cteAllApiAuthTranDtl eaatd
	INNER JOIN
	cteAllApiAuthTran eaat 
	ON eaatd.wRefRowID  = eaat.RowID
	WHERE eaat.wType = 'SUN' 
	AND eaat.wProcessType = 'setTransferCentre'
	AND eaatd.wProcessID IN ('RESPONSE_FAIL','RESPONSE_SUCCESS','ACCOUNT_LOCK')
	AND (eaat.wAgentCodeIn = @pAgentCodeIn or @pAgentCodeIn = '')
	AND(@pFromDate is null OR eaat.wCurDateTime >= @pFromDate)
	AND(@pToDate is null OR eaat.wCurDateTime < DATEADD(DAY, 1, @pToDate))

	OPTION  ( RECOMPILE );
		
END
GO
