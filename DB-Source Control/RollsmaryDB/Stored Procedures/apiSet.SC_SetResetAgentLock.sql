SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [apiSet].[SC_SetResetAgentLock] (
	/*
		exec [apiSet].[SC_SetResetAgentLock] '1000010180',0, ''
	*/
	@pAgentCodeIn VARCHAR(14),
	@pAgentCodeIn_Auth VARCHAR(14),
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	/*
		版面：RollsMary.WebAPI.SC > SC_SetResetAgentLock
	*/
	SET NOCOUNT ON;

	--Declare @Result Table(
	--    RowID		BIGINT
	--)
	--Select * from @Result

	--return;

	DECLARE 
		@sMainCompNo INT = 99,
		@sBeginTranCount INT = 0,
		@sXMLStr XML

	Create TABLE #Api_ReturnRowID (
	    RowID		BIGINT
	)

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY

		SET @pAgentCodeIn_Auth = CASE WHEN @pAgentCodeIn = @pAgentCodeIn_Auth THEN '' ELSE @pAgentCodeIn_Auth END 

		DECLARE @sFreeAgentLock DATETIME2

		SELECT TOP 1 @sFreeAgentLock = eaatd.wStartDateTime FROM dbo.eApiAuthTranDtl eaatd WITH (NOLOCK)
			INNER JOIN dbo.eApiAuthTran eaat WITH (NOLOCK)
			ON eaatd.wRefRowID = eaat.RowID
			AND eaat.wAgentCodeIn = @pAgentCodeIn 
			AND eaat.wAgentCodeIn_Auth = @pAgentCodeIn_Auth
			AND eaatd.wProcessID = 'FREE_ACCOUNT_LOCK'
		ORDER BY eaatd.wStartDateTime desc

		SET @sFreeAgentLock = ISNULL(@sFreeAgentLock,'1900-01-01')
		
		SET @sXMLStr = ''
		SET @sXMLStr = (
			SELECT 
			TOP 1
			RowID = 0
			,eaatd.wRefRowID
			,wProcessID = 'FREE_ACCOUNT_LOCK'
			,wStartDateTime = dbo.fnUTC8Now()
			,wQueryStr = N'解鎖'
			FROM dbo.eApiAuthTranDtl eaatd WITH (NOLOCK)
			INNER JOIN dbo.eApiAuthTran eaat WITH (NOLOCK)
			ON eaatd.wRefRowID = eaat.RowID
			WHERE eaat.wAgentCodeIn = @pAgentCodeIn 
			AND eaat.wAgentCodeIn_Auth = @pAgentCodeIn_Auth
			AND eaatd.wStartDateTime >= @sFreeAgentLock 
			AND eaatd.wProcessID IN ('ACCOUNT_LOCK_3','ACCOUNT_LOCK_6','ACCOUNT_LOCK_9','ACCOUNT_LOCK_12','ACCOUNT_LOCK_15')
			ORDER BY eaatd.wStartDateTime desc											
			FOR
				XML RAW('Record'),
					ROOT('DataSet')
		);

		INSERT INTO #Api_ReturnRowID
		EXEC [spa].[SetApiAuthTranDtl] @sXMLStr, 'I', @sMainCompNo, '', @pErrCode OUTPUT, @pErrMsg OUTPUT;
			
		IF (@pErrCode != 0)
		BEGIN
			RAISERROR (@pErrMsg, 16, 1);     
		END	

		RETURN 0;			

	END TRY
	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID)

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END		
		if @pErrMsg<>@sCatchErrorMessage
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);	
					
	    IF (@sBeginTranCount = 0 AND @@trancount > 0) AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END

		-- Write Log
		EXEC spa.WriteErrorLog @sMainCompNo,
			@sMainCompNo,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH

			
END







GO
