SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SUN_SetAgentProfileCallPeriod] (
	/*
		******test1 SCHEMA  2019-06-19即將刪除 舊的AgentProfile SP,  已經不用,刪除Code後就將這個sp 改爲 test1 SCHEMA ********
		DECLARE @sErrCode INT = 0,
				@sErrMsg NVARCHAR(200)
		EXEC [apiSet].[SUN_SetAgentProfileCallPeriod] N'<DataSet><Record RowID="0" AgentCodeIn="1000050200" AuthAgentCodeIn="1000050201" UsrSMSTelRID="10000000882221" WeekDayList="0,1,2,3,4,5,6" StartTime="00:00" EndTime="23:49" TelStatus="A" RecStatus="A"/></DataSet>',0, @sErrCode OUTPUT, @sErrMsg OUTPUT
		SELECT @sErrCode, @sErrMsg

		Remark:個人化設定Api-->15.Set Agent Profile Call Period接收電話時段setAgentProfileCallPeroid
	*/
	@pXML XML,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN TRY
	SET NOCOUNT ON;

	DECLARE @vDataSet_SUN_SetAgentProfileCallPeriod TABLE(
		wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID BIGINT,
		AgentCodeIn VARCHAR(14),
		AuthAgentCodeIn VARCHAR(14),
		UsrSMSTelRID BIGINT,
		WeekDayList VARCHAR(50),
		StartTime TIME(7),
		EndTime TIME(7),
		TelStatus CHAR(1),
		RecStatus CHAR(1)
	)

	DECLARE @sBeginTranCount INT = 0,
			@sRecCount INT = 0,
	        @sCurrIndex INT = 1,
			@sUpdDt	DATETIME2(7) = dbo.fnUTC8Now()

	INSERT INTO @vDataSet_SUN_SetAgentProfileCallPeriod
	(
	    RowID,
	    AgentCodeIn,
	    AuthAgentCodeIn,
	    UsrSMSTelRID,
		WeekDayList,
		StartTime,
		EndTime,
		TelStatus,
	    RecStatus
	)
	SELECT
		RowID = ISNULL(T.tmp.value('@RowID', 'BIGINT'),T.tmp.value('@CallPeriodRID', 'BIGINT')), ---2019-01-14 因為API ApiSC/v1/SetRequestIDV2傳的是CallPeriodRID, 所以另多一個
		AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
		AuthAgentCodeIn = T.tmp.value('@AuthAgentCodeIn', 'VARCHAR(14)'),
		UsrSMSTelRID = T.tmp.value('@UsrSMSTelRID', 'BIGINT'),
		WeekDayList = T.tmp.value('@WeekDayList', 'VARCHAR(50)'),
		StartTime = T.tmp.value('@StartTime', 'TIME(7)'),
		EndTime = T.tmp.value('@EndTime', 'TIME(7)'),
        TelStatus = T.tmp.value('@TelStatus', 'CHAR(1)'),
		RecStatus = T.tmp.value('@RecStatus', 'CHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)

	SET @pErrCode = 0
	SET @pErrMsg = ''

	IF NOT EXISTS(SELECT 1 FROM @vDataSet_SUN_SetAgentProfileCallPeriod)
	BEGIN
		SET @pErrCode = 1000
		SET @pErrMsg = 'ERR_REQUIRED_ATTR_MISSING'
	END
	ELSE
	BEGIN
		IF EXISTS(SELECT 1 
				  FROM @vDataSet_SUN_SetAgentProfileCallPeriod ds
				  WHERE ISNULL(ds.AgentCodeIn,'') = '' OR
					    ISNULL(ds.AuthAgentCodeIn,'') = '' OR
						ISNULL(ds.UsrSMSTelRID,0) = 0 OR
						ISNULL(ds.WeekDayList,'') = '' OR
						ds.StartTime IS NULL OR
						ds.EndTime IS NULL OR
						ISNULL(ds.TelStatus,'') = '' OR
						ISNULL(ds.RecStatus,'') = '')
		BEGIN
			SET @pErrCode = 1000
			SET @pErrMsg = 'ERR_REQUIRED_ATTR_MISSING'
		END
		ELSE IF EXISTS(SELECT 1 
					   FROM @vDataSet_SUN_SetAgentProfileCallPeriod ds
					   LEFT JOIN dbo.AgentProfileCallPeriod apcp WITH(NOLOCK) ON apcp.RowID = ds.RowID
					   WHERE ISNULL(ds.RowID,0) > 0 AND apcp.RowID IS NULL
					   )
		BEGIN
			SET @pErrCode = 1001
			SET @pErrMsg = 'ERR_RECORD_NOT_EXISTS'
		END
		ELSE IF NOT EXISTS(SELECT 1 
					   FROM @vDataSet_SUN_SetAgentProfileCallPeriod ds
					   INNER JOIN RollsMary.dbo.eUsrSMSTel ust WITH(NOLOCK) ON ust.RowID = ds.UsrSMSTelRID
					   WHERE ust.wStatus <> 'T'
					   )
		BEGIN
			SET @pErrCode = 1001
			SET @pErrMsg = 'ERR_SMSRID_NOT_EXISTS'
		END
	END
	
	IF ISNULL(@pErrCode,0) = 0 AND ISNULL(@pErrMsg,'') = ''
	BEGIN
		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
		END

		DECLARE @sXMLStr NVARCHAR(MAX) = ''

		IF EXISTS(SELECT 1 FROM @vDataSet_SUN_SetAgentProfileCallPeriod WHERE ISNULL(RowID,0) = 0)
		BEGIN
			SELECT @sXMLStr = (
				SELECT 
					0 AS RowID,
					@sUpdDt AS CrtTimestamp,
					ds.AgentCodeIn,
				    ds.AuthAgentCodeIn,
				    ds.UsrSMSTelRID,
				    ds.WeekDayList,
				    ds.StartTime,
				    ds.EndTime,
					ds.TelStatus,
				    ds.RecStatus,
					100000001 AS UpdBy, --直接用Apps交易的經手人
					@sUpdDt AS UpdDT
				FROM @vDataSet_SUN_SetAgentProfileCallPeriod ds
				WHERE ISNULL(ds.RowID,0) = 0
				FOR XML RAW('Record'),
					ROOT('DataSet')
			)

			EXEC spa.SetAgentProfileCallPeriod @pXML = @sXMLStr,                 -- xml
			                                   @pActionType = 'I',            -- char(1)
			                                   @pMainCompNo = 0,             -- int
			                                   @pTestMode = 0,               -- int
			                                   @pNonceToken = '',            -- varchar(64)
			                                   @pReturnResultSet = 'N',       -- char(1)
			                                   @pErrCode = @pErrCode OUTPUT, -- int
			                                   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
        END
		
		IF EXISTS(SELECT 1 FROM @vDataSet_SUN_SetAgentProfileCallPeriod WHERE ISNULL(RowID,0) > 0)
		BEGIN
			SELECT @sXMLStr = (
				SELECT 
					ds.RowID AS RowID,
					apcp.CrtTimestamp,
					ds.AgentCodeIn,
					ds.AuthAgentCodeIn,
					ds.UsrSMSTelRID,
					ds.WeekDayList,
					ds.StartTime,
					ds.EndTime,
					ds.TelStatus,
					ds.RecStatus,
					100000001 AS UpdBy, --直接用Apps交易的經手人
					@sUpdDt AS UpdDT
				FROM @vDataSet_SUN_SetAgentProfileCallPeriod ds
				INNER JOIN dbo.AgentProfileCallPeriod apcp WITH(NOLOCK) ON apcp.RowID = ds.RowID
				WHERE ISNULL(ds.RowID,0) > 0
				FOR XML RAW('Record'),
					ROOT('DataSet')
			)

			EXEC spa.SetAgentProfileCallPeriod @pXML = @sXMLStr,                 -- xml
			                                   @pActionType = 'U',            -- char(1)
			                                   @pMainCompNo = 0,             -- int
			                                   @pTestMode = 0,               -- int
			                                   @pNonceToken = '',            -- varchar(64)
			                                   @pReturnResultSet = 'N',       -- char(1)
			                                   @pErrCode = @pErrCode OUTPUT, -- int
			                                   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 
		BEGIN
			IF @pTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
		END
	END
END TRY
BEGIN CATCH
	DECLARE 
        @sErrorNum INT, 
        @sCatchErrorMessage NVARCHAR(4000), 
        @xstate INT,
        @sProcedureName VARCHAR(100),
        @sRtnCodeLog INT,
        @sErrMessageLog NVARCHAR(4000)
        
		SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
    IF ISNULL(@pErrCode, 0) = 0 BEGIN
        SET @pErrCode = 999;
    END
    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
	
	IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
		EXEC spa.WriteErrorLog 0, 0, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
	END
	ELSE
		THROW
END CATCH
GO
