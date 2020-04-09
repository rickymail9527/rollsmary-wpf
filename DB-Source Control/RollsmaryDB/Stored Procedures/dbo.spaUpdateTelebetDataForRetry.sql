SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spaUpdateTelebetDataForRetry] (
	/*
		exec dbo.spaUpdateTelebetDataForRetry 40463, 0, 'BUYCHIP', '', ''
	*/
	@pTelbLogRid		BIGINT,
	@pSessionID			BIGINT,
	@pType				VARCHAR(30), -- BUYCHIP, BUYCHIPONCE
	@pRtnCode			VARCHAR(4) OUTPUT,
	@pMessage			NVARCHAR(500) OUTPUT
	)
AS
BEGIN TRY
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @sCnt			INT;
	DECLARE @vLogInfo		VARCHAR(300);
	DECLARE @sRollTranId	bigint;

	SET @vLogInfo = CONCAT (
			'pTelbLogRid=', @pTelbLogRid,
			'&pSessionID=', @pSessionID,
			'&pType=', @pType
			);

	SELECT @sCnt = COUNT(1)
	FROM dbo.mCustomerTelebetLog mctl
	WHERE mctl.RowID = @pTelbLogRid
		AND mctl.wCallBackStatus IN ('F', 'O')

	IF (@sCnt = 1)
	BEGIN
		IF (@pType = 'BUYCHIPONCE')
		BEGIN
			BEGIN TRAN t1

			-- 一次性買碼 Buy chip once
			-----------------------------------------------------------
			--Update customer telebet log data (Request, CUSTLOG)
			UPDATE mctl
			SET mctl.wSessionID = @pSessionID,
				mctl.wCallBackStatus = 'S',
				@sRollTranId = mctl.wRollTranID
			FROM dbo.mCustomerTelebetLog mctl
			WHERE mctl.RowID = @pTelbLogRid

			UPDATE mctl
			SET mctl.wSessionID = @pSessionID
			FROM dbo.mCustomerTelebetLog mctl
			WHERE mctl.wRollTranID = @sRollTranId
				AND mctl.wType = 'CUSTLOG'
			-----------------------------------------------------------
			--Update eRollTran table data
			UPDATE ert
			SET ert.wTelbSessionID = Cast(@pSessionID AS VARCHAR(35))
			FROM dbo.mCustomerTelebetLog mctl
			INNER JOIN dbo.eRollTran ert
				ON mctl.wRollTranID = ert.RowID
			WHERE mctl.RowID = @pTelbLogRid

			--Update eRollTranDtl table data
			UPDATE ertd
			SET ertd.wTelbSessionID = Cast(@pSessionID AS VARCHAR(35)) + '_' + Cast(@pTelbLogRid AS VARCHAR(35))
			FROM dbo.mCustomerTelebetLog mctl
			INNER JOIN dbo.eRollTran ert
				ON mctl.wRollTranID = ert.RowID
			INNER JOIN dbo.eRollTranDtl ertd
				ON ertd.wTranNo = ert.wTranNo
			WHERE mctl.RowID = @pTelbLogRid

			--Update eIOUTran table data
			UPDATE ei
			SET ei.wTelbSessionID = Cast(@pSessionID AS VARCHAR(35)) + '_' + Cast(@pTelbLogRid AS VARCHAR(35))
			FROM dbo.mCustomerTelebetLog mctl
			INNER JOIN dbo.eIOUTran ei
				ON mctl.RowID = Cast((
							SELECT TOP 1 item
							FROM dbo.fnSplit(ei.wTelbSessionID, '_') fs
							ORDER BY fs.RowId DESC
							) AS BIGINT)
					AND isnull(ei.wTelbSessionID, '') <> ''
			WHERE mctl.RowID = @pTelbLogRid

			--Update eCapitalTran table data
			UPDATE ect
			SET ect.wTelbSessionID = Cast(@pSessionID AS VARCHAR(35)) + '_' + Cast(@pTelbLogRid AS VARCHAR(35))
			FROM dbo.mCustomerTelebetLog mctl
			INNER JOIN dbo.eCapitalTran ect
				ON mctl.RowID = Cast((
							SELECT TOP 1 item
							FROM dbo.fnSplit(ect.wTelbSessionID, '_') fs
							ORDER BY fs.RowId DESC
							) AS BIGINT)
					AND isnull(ect.wTelbSessionID, '') <> ''
			WHERE mctl.RowID = @pTelbLogRid

			--Update eBPlayTran table data
			UPDATE ebpt
			SET ebpt.wTelbSessionID = Cast(@pSessionID AS VARCHAR(35)) + '_' + Cast(@pTelbLogRid AS VARCHAR(35))
			FROM dbo.mCustomerTelebetLog mctl
			INNER JOIN dbo.eBPlayTran ebpt
				ON mctl.RowID = Cast((
							SELECT TOP 1 item
							FROM dbo.fnSplit(ebpt.wTelbSessionID, '_') fs
							ORDER BY fs.RowId DESC
							) AS BIGINT)
					AND isnull(ebpt.wTelbSessionID, '') <> ''
			WHERE mctl.RowID = @pTelbLogRid

			-----------------------------------------------------------
			COMMIT TRAN t1
		END
		ELSE
		BEGIN
			BEGIN TRAN t1

			-- 買碼 Buy chip
			-----------------------------------------------------------
			--Update customer telebet log data
			UPDATE mctl
			SET mctl.wCallBackStatus = 'S'
			FROM dbo.mCustomerTelebetLog mctl
			WHERE mctl.RowID = @pTelbLogRid

			-----------------------------------------------------------
			COMMIT TRAN t1
		END
		SET @pRtnCode = '0001'
		SET @pMessage = 'Success'

		PRINT 'RtnCode: ' + CAST(@pRtnCode AS VARCHAR(20))
		PRINT 'Message: ' + @pMessage

		GOTO SPReturn;
	END
	ELSE
	BEGIN
		SET @pRtnCode = '999'
		SET @pMessage = 'No fail record.'

		PRINT 'RtnCode: ' + CAST(@pRtnCode AS VARCHAR(20))
		PRINT 'Message: ' + @pMessage

		GOTO SPReturn;
	END

	RETURN;

	SPReturn:
	EXEC [spa].[WriteApiLog] @pCompNo = 0,
		@pApiName = N'UpdateTelebetDataForRetry',
		@pQueryStr = '',
		@pPostData = @vLogInfo,
		@pTranType = 'O',
		@pSrc = 'Rollex',
		@pResponse = @pMessage,
		@pFailCnt = 0,
		@pReferRID = @pTelbLogRid,
		@pStatus = 'C',
		@pActionDt = NULL,
		@pType = ''
END TRY

BEGIN CATCH
	ROLLBACK

	DECLARE @sErrorMsg NVARCHAR(500)

	SET @sErrorMsg = @vLogInfo + CHAR(13) + CHAR(10) + 'SP ErrorMsg: ' + ERROR_MESSAGE()

	EXEC spa.WriteErrorLog 0,
		0,
		N'UpdateTelebetDataForRetry',
		@sErrorMsg,
		0,
		''
		/* 
		SELECT
			ERROR_NUMBER() AS ErrorNumber,
			ERROR_SEVERITY() AS ErrorSeverity,
			ERROR_STATE() AS ErrorState,
			ERROR_PROCEDURE() AS ErrorProcedure,
			ERROR_LINE() AS ErrorLine,
			ERROR_MESSAGE() AS ErrorMessage
	*/
END CATCH
GO
