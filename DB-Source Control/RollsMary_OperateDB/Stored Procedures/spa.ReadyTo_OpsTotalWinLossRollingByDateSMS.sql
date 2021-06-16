SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[ReadyTo_OpsTotalWinLossRollingByDateSMS]
	/*
		版面: OP#20440,OPSMAN SMS 的發送次序調整
		Remark：這個sp是不斷地check 報數by shift的有沒有完全發出去,發出去之後再發匯總的
	*/
	@pRowID BIGINT,
	@pIsBeginSMS VARCHAR(1) OUTPUT
AS
BEGIN
	DECLARE @pErrCode INT = 0,
		    @pErrMsg NVARCHAR(200)='OK',

			@sDbName VARCHAR(100),
			@sSql NVARCHAR(MAX),
			@sIsQueProcsDone CHAR(1) = 'N', --判斷eQueProcs是否執行完畢
			@sIsApiLogDone CHAR(1) = 'N', --判斷eApiLog是否執行完畢
			@sCompMainNo INT = 0,
			@sRowID BIGINT = 0,
			@sCurrDateTime DATETIME2 = dbo.fnUTC8Now()

	DECLARE @sApiLogCnt TABLE(
		wCnt INT
	)

	BEGIN TRY

		SET NOCOUNT ON;
		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
		BEGIN TRAN

		SET @pIsBeginSMS = 'N'

		IF NOT EXISTS(SELECT 1 FROM dbo.eQueProcs WHERE wProcsType = 'OPERATETABLEHISSMS' AND wSpParam LIKE N'%pIsShift=''Y''%')
		BEGIN
			SET @sIsQueProcsDone = 'Y'
		END

		SELECT @sDbName = db_name();
		SET @sSql = '
		DECLARE
			@pStatus varchar(1) = ''O'',
			@pApiName varchar(50) = ''OperateTableHisSMSToOpsMan'';

		SELECT COUNT(1) AS wCbt
		FROM 
			' + @sDbName + '_Sync.dbo.eApiLog al
		WHERE
    		al.wStatus = @pStatus
		AND 
			al.wApiName = @pApiName' 

		INSERT INTO @sApiLogCnt(wCnt)
		EXEC sp_executesql @sSql

		IF NOT EXISTS(SELECT 1 FROM @sApiLogCnt WHERE wCnt > 0)
		BEGIN
			SET @sIsApiLogDone = 'Y'
		END

		IF @sIsQueProcsDone = 'Y' AND @sIsApiLogDone = 'Y'
		BEGIN
			SET @sCompMainNo = 10

			EXEC spa.GetRowID @sCompMainNo, 'eQueProcs', @sRowID OUTPUT;

			INSERT INTO eQueProcs (RowID,wCompNo,wProcsType,wSpName,wSpParam,wStatus,wCrtBy,wCrtDt,wUpdBy,wUpdDt)
			SELECT @sRowID, wCompNo, 'OPSTOTALWINLOSSROLLINGBYDATESMS', 'spa.GenOpsTotalWinLossRollingByDate',
					wSpParam,'O',wCrtBy, @sCurrDateTime, wUpdBy, @sCurrDateTime
			FROM dbo.eQueProcs
			WHERE RowID = @pRowID

			UPDATE eQueProcs SET wStatus = 'C', wUpdDt = @sCurrDateTime WHERE  RowID = @pRowID;

			SET @pIsBeginSMS = 'Y'
		END
		ELSE
		BEGIN
			--需要更新時間，不然的話下次get不到
			UPDATE eQueProcs SET wUpdDt = @sCurrDateTime WHERE  RowID = @pRowID;
		END

		COMMIT
	END TRY
	BEGIN CATCH 
		IF @@TRANCOUNT <> 0 
			ROLLBACK


		DECLARE 
			@sErrorNum INT, 
			@sCatchErrorMessage NVARCHAR(4000), 
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000),
			@sQueProcsStatus VARCHAR(1) = 'F';

		SELECT 
			@sErrorNum = ERROR_NUMBER(), 
			@sCatchErrorMessage = ERROR_MESSAGE(), 
			@xstate = XACT_STATE(), 
			@sProcedureName = OBJECT_NAME(@@PROCID)

		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
	

		UPDATE eQueProcs SET wStatus = @sQueProcsStatus, wResponse = CONCAT('ErrorCode=',@pErrCode, ',ErrorMsg=',@pErrMsg),  wUpdDt = dbo.fnUTC8Now() WHERE  RowID = @pRowID;
		
	-- Write Log
		EXEC spa.WriteErrorLog 0, 0, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT

		RAISERROR(@pErrMsg, 16 , 1)
	END CATCH
END
GO
