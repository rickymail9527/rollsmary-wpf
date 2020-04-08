SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[UpdateTelbStatus_LMF]
	@pLogType NVARCHAR(20), -- BUYCHIP / BUYCHIPONCE / PLAYEXIT / CUSTLOG; LOGIN move to spqGetTelbCustLogin
	@pTelebetRid BIGINT,
	@pOperateType VARCHAR(10), -- CAGE / PLACE
	@pTelbCustId VARCHAR(25),
	@pSessionID BIGINT = - 1,
	@pRollTranID BIGINT = - 1,
	@pRolling DECIMAL(18, 4),
	@pRtnStatus CHAR(1),
	@pRtnResponse VARCHAR(MAX),
	@pUpdBy BIGINT,
	@pCurrCode VARCHAR(3),
	@pCallBackStatus CHAR(1),
	@pRtnCode VARCHAR(10) = '' OUTPUT,
	@pMessage NVARCHAR(2000) = '' OUTPUT

	/*
	exec spa.UpdateTelbStatus 'BUYCHIPONCE', 41937, 'CAGE', 'AA0910-0157', 12010, 3002805964, 10000, 'S', '', 1000002506, 'CNY', 'S', '', ''
	*/

AS
BEGIN
	--SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    
	BEGIN TRY
		DECLARE @pRtnCode_sub VARCHAR(10),
			@pErrMessage_sub NVARCHAR(2000),
			@pRtnRequestRid_sub bigint,
			@pRtnSessionID_sub bigint

		DECLARE @sTelbRequestRid bigint
		DECLARE @sTelbRequestRidStr varChar(25)

		DECLARE @sTelbSessionID bigint
		DECLARE @sTelbCustomerID varchar(25)

		DECLARE @sRollTranId bigint

		Declare @sProc nvarchar(50) = 'UpdateTelbStatus'
		----------------------------------------------------------------------------------

		SET @pLogType = UPPER(@pLogType)
		SET @pOperateType = UPPER(@pOperateType)
		SET @pRtnStatus = UPPER(@pRtnStatus)

		IF(@pTelebetRid IS NOT NULL)
		BEGIN
			SELECT @sTelbRequestRid = mctl.RowID,
				@sTelbSessionID = mctl.wSessionID,
				@sTelbCustomerID = mctl.wCustomerID
			FROM dbo.mCustomerTelebetLog mctl
			WHERE mctl.RowID = @pTelebetRid

		END
		SET @sTelbRequestRidStr = CAST(@sTelbRequestRid AS varchar(25))

		--EXEC spa.ActionTelebetMovement 'U', @pLogType, @pOperateType, @pTelbCustId, @sTelbSessionID, @pRollTranID, @pRolling, null, null, null, null, @pCurrCode, @pRtnStatus, @sTelbRequestRidStr, @pUpdBy, @pRtnCode_sub, @pErrMessage_sub, @pRtnRequestRid_sub, @pRtnSessionID_sub
		
		IF (@pRtnStatus = 'S')
		BEGIN
			IF (@pLogType = 'BUYCHIPONCE')
			BEGIN
				BEGIN TRANSACTION 

				-- 一次性買碼 Buy chip once
				-----------------------------------------------------------
				--Update customer telebet log data (Request, CUSTLOG)
				UPDATE mctl
				SET mctl.wSessionID = @pSessionID,
					mctl.wCallBackStatus = @pCallBackStatus,
					@sRollTranId = mctl.wRollTranID
				FROM dbo.mCustomerTelebetLog mctl
				WHERE mctl.RowID = @sTelbRequestRid

				UPDATE mctl
				SET mctl.wSessionID = @pSessionID
				FROM dbo.mCustomerTelebetLog mctl
				WHERE mctl.wRollTranID = @sRollTranId
					AND mctl.wType = 'CUSTLOG'
				-----------------------------------------------------------
				--Update eRollTran table data
				IF EXISTS(
					SELECT 1
					FROM dbo.mCustomerTelebetLog mctl WITH (NOLOCK)
					INNER JOIN dbo.eRollTran ert WITH (NOLOCK)
						ON mctl.wRollTranID = ert.RowID
					WHERE mctl.RowID = @sTelbRequestRid
				)
				BEGIN
					UPDATE ert
					SET ert.wTelbSessionID = Cast(@pSessionID AS VARCHAR(35))
					FROM dbo.mCustomerTelebetLog mctl
					INNER JOIN dbo.eRollTran ert
						ON mctl.wRollTranID = ert.RowID
					WHERE mctl.RowID = @sTelbRequestRid
				END

				/*
				--Update eRollTranDtl table data
				IF EXISTS(
					SELECT 1
					FROM dbo.mCustomerTelebetLog mctl
					INNER JOIN dbo.eRollTran ert
						ON mctl.wRollTranID = ert.RowID
					INNER JOIN dbo.eRollTranDtl ertd
						ON ertd.wTranNo = ert.wTranNo
					WHERE mctl.RowID = @sTelbRequestRid
				)
				BEGIN
					UPDATE ertd
					SET ertd.wTelbSessionID = Cast(@pSessionID AS VARCHAR(35)) + '_' + Cast(@sTelbRequestRid AS VARCHAR(35))
					FROM dbo.mCustomerTelebetLog mctl
					INNER JOIN dbo.eRollTran ert
						ON mctl.wRollTranID = ert.RowID
					INNER JOIN dbo.eRollTranDtl ertd
						ON ertd.wTranNo = ert.wTranNo
					WHERE mctl.RowID = @sTelbRequestRid
				END
				*/
				
				--Update eIOUTran table data
				IF EXISTS(
					SELECT 1
					FROM dbo.mCustomerTelebetLog mctl WITH (NOLOCK)
					INNER JOIN dbo.eIOUTran ei WITH (NOLOCK)
						ON mctl.RowID = Cast((
									SELECT TOP 1 item
									FROM dbo.fnSplit(ei.wTelbSessionID, '_') fs
									ORDER BY fs.RowId DESC
									) AS BIGINT)
							AND isnull(ei.wTelbSessionID, '') <> ''
					WHERE mctl.RowID = @sTelbRequestRid
				)
				BEGIN
					UPDATE ei
					SET ei.wTelbSessionID = Cast(@pSessionID AS VARCHAR(35)) + '_' + Cast(@sTelbRequestRid AS VARCHAR(35))
					FROM dbo.mCustomerTelebetLog mctl
					INNER JOIN dbo.eIOUTran ei (ROWLOCK)
						ON mctl.RowID = Cast((
									SELECT TOP 1 item
									FROM dbo.fnSplit(ei.wTelbSessionID, '_') fs
									ORDER BY fs.RowId DESC
									) AS BIGINT)
							AND isnull(ei.wTelbSessionID, '') <> ''
					WHERE mctl.RowID = @sTelbRequestRid
				END
				
				--Update eCapitalTran table data
				IF EXISTS(
					SELECT 1
					FROM dbo.mCustomerTelebetLog mctl WITH (NOLOCK)
					INNER JOIN dbo.eCapitalTran ect (ROWLOCK)
						ON mctl.RowID = Cast((
									SELECT TOP 1 item
									FROM dbo.fnSplit(ect.wTelbSessionID, '_') fs
									ORDER BY fs.RowId DESC
									) AS BIGINT)
							AND isnull(ect.wTelbSessionID, '') <> ''
					WHERE mctl.RowID = @sTelbRequestRid
				)
				BEGIN
					UPDATE ect
					SET ect.wTelbSessionID = Cast(@pSessionID AS VARCHAR(35)) + '_' + Cast(@sTelbRequestRid AS VARCHAR(35))
					FROM dbo.mCustomerTelebetLog mctl
					INNER JOIN dbo.eCapitalTran ect (ROWLOCK)
						ON mctl.RowID = Cast((
									SELECT TOP 1 item
									FROM dbo.fnSplit(ect.wTelbSessionID, '_') fs
									ORDER BY fs.RowId DESC
									) AS BIGINT)
							AND isnull(ect.wTelbSessionID, '') <> ''
					WHERE mctl.RowID = @sTelbRequestRid
				END

				UPDATE [test].[LMF] SET wA = '1' WHERE wRowID = 1

				WAITFOR DELAY '00:00:20'

				UPDATE [test].[LMF] SET wA = '2' WHERE wRowID = 1

				--Update eBPlayTran table data
				IF EXISTS(
					SELECT 1
					FROM dbo.mCustomerTelebetLog mctl WITH (NOLOCK)
					INNER JOIN dbo.eBPlayTran ebpt (ROWLOCK)
						ON mctl.RowID = Cast((
									SELECT TOP 1 item
									FROM dbo.fnSplit(ebpt.wTelbSessionID, '_') fs
									ORDER BY fs.RowId DESC
									) AS BIGINT)
							AND isnull(ebpt.wTelbSessionID, '') <> ''
					WHERE mctl.RowID = @sTelbRequestRid
				)
				BEGIN
					UPDATE ebpt
					SET ebpt.wTelbSessionID = Cast(@pSessionID AS VARCHAR(35)) + '_' + Cast(@sTelbRequestRid AS VARCHAR(35))
					FROM dbo.mCustomerTelebetLog mctl
					INNER JOIN dbo.eBPlayTran ebpt (ROWLOCK)
						ON mctl.RowID = Cast((
									SELECT TOP 1 item
									FROM dbo.fnSplit(ebpt.wTelbSessionID, '_') fs
									ORDER BY fs.RowId DESC
									) AS BIGINT)
							AND isnull(ebpt.wTelbSessionID, '') <> ''
					WHERE mctl.RowID = @sTelbRequestRid
				END
				-----------------------------------------------------------
				--COMMIT;
				ROLLBACK
			END
			ELSE
			BEGIN
				BEGIN TRANSACTION 

				-- 買碼 Buy chip
				-----------------------------------------------------------
				--Update customer telebet log data
				UPDATE mctl
				SET mctl.wCallBackStatus = @pCallBackStatus
				FROM dbo.mCustomerTelebetLog mctl (ROWLOCK)
				WHERE mctl.RowID = @sTelbRequestRid
				-----------------------------------------------------------
				SELECT @sRollTranId = mctl.wRollTranID
				FROM dbo.mCustomerTelebetLog mctl
				WHERE mctl.RowID = @sTelbRequestRid

				/*
				--Update eRollTranDtl table data
				UPDATE ertd
				SET ertd.wTelbSessionID = Cast(@pSessionID AS VARCHAR(35)) + '_' + Cast(@sTelbRequestRid AS VARCHAR(35))
				FROM dbo.mCustomerTelebetLog mctl
				INNER JOIN dbo.eRollTran ert
					ON mctl.wRollTranID = ert.RowID
				INNER JOIN dbo.eRollTranDtl ertd
					ON ertd.wTranNo = ert.wTranNo
				WHERE mctl.RowID = @sTelbRequestRid
				*/
				-----------------------------------------------------------
				--COMMIT;
				ROLLBACK
			END
			SET @pRtnCode = '0001'
			SET @pMessage = 'Success'

			PRINT 'RtnCode: ' + CAST(@pRtnCode AS VARCHAR(20))
			PRINT 'Message: ' + @pMessage

			--GOTO SPReturn;
		END
	END TRY
	BEGIN CATCH
		SELECT
			ERROR_NUMBER() AS ErrorNumber,
			ERROR_SEVERITY() AS ErrorSeverity,
			ERROR_STATE() AS ErrorState,
			ERROR_PROCEDURE() AS ErrorProcedure,
			ERROR_LINE() AS ErrorLine,
			ERROR_MESSAGE() AS ErrorMessage

		ROLLBACK;

		--- Write Error Log
		declare @vLogInfo nvarchar(4000)
		SET @vLogInfo = '<pLogType:' + fns.ToString(@pLogType) + '>' + 
						'<pTelebetRid:' + fns.ToString(@pTelebetRid) +'>' +
						'<pOperateType:' + fns.ToString(@pOperateType) +'>' +
						'<pTelbCustId:' + fns.ToString(@pTelbCustId) +'>' +
						'<pSessionID:' + fns.ToString(@pSessionID) +'>' +
						'<pRollTranID:' + fns.ToString(@pRollTranID) +'>' +
						'<pRolling:' + fns.ToString(@pRolling) +'>' +
						'<pRtnStatus:' + fns.ToString(@pRtnStatus) +'>' +
						--'<pRtnResponse:' + fns.ToString(@pRtnResponse) +'>' +
						'<pUpdBy:' + fns.ToString(@pUpdBy) +'>' +
						'<pCurrCode:' + fns.ToString(@pCurrCode) +'>' +
						'<pCallBackStatus:' + fns.ToString(@pCallBackStatus) +'>' +
						'<pErrorMessage:' + ERROR_MESSAGE() +'>'
						
		
		exec spa.WriteErrorLog 33, 33, @sProc, @vLogInfo, @pRtnCode output--, @pErrMessage output
		
		DECLARE @sData NVARCHAR(max),
				@sPostData NVARCHAR(max),
				@sSmsProviderUrl NVARCHAR(max),
				@sSyncURL NVARCHAR(max),
				@sUserDesc nvarchar(50),
				@sZoneCd varchar(5),
				@sCompNo int,
				@sRollTranRid bigint,
				@sSessionId bigint,
				@sExtNo varchar(10)

		SELECT TOP 1 @sSmsProviderUrl = mst.wValue 
		FROM dbo.mSysTable mst
		WHERE mst.wItemCode = 'SMS_TELB_PROVIDER_URL'

		SELECT TOP 1 @sSyncURL = mst.wValue 
		FROM dbo.mSysTable mst
		WHERE mst.wItemCode = 'Telebet_API_URL' AND mst.wType = 'SYS'

		SET @sSyncURL += '/api/Rollex/PreFundIn';

		SELECT @sZoneCd = CASE WHEN (mctl.wCompNo = 36) THEN 'A'
							   WHEN (mctl.wCompNo = 33) THEN 'B'
							   WHEN (mctl.wCompNo = 30) THEN 'C'
						  END,
			   @sCompNo = mctl.wCompNo,
			   @sUserDesc = mc.wCustCName,
			   @sRollTranRid = mctl.wRollTranID,
			   @sSessionId = mctl.wSessionID,
			   @sExtNo = mctl.wExtNo
		FROM dbo.mCustomerTelebetLog mctl
		INNER JOIN dbo.mCustomer mc
			ON mc.RowID = mctl.wCustomerRid
		WHERE mctl.RowID = @pTelebetRid

		/* Insert api log for retry */
		SET @sData = CONCAT(
			 'userId=', @pTelbCustId,
			 '&userDesc=', @sUserDesc,
			 '&zoneCd=', @sZoneCd,
			 '&CompCd=', @sCompNo,
			 '&rollexTranId=', @sRollTranRid,
			 '&rollexSessionId=', @sSessionId,
			 '&rollexFundIORowId=', @pTelebetRid,
			 '&rollingCreditAmt=', @pRolling,
			 '&rollexDefaultCredit=', 0,
			 '&rollexAvailCredit=', 0,
			 '&cashType=', 'N',
			 '&currCode=', @pCurrCode,
			 '&extNo=', @sExtNo
			 );

		 SET @sPostData = CONCAT(
			 'systemId=', 'ACSRollex',
			 '&licenseKey=', '4f59dbc7-f478-46a7-8090-cecd80532b0a',
			 '&apiName=', 'UpdateTelebetDataForRetry',
			 '&buyChipType=', 'BUYCHIPONCE',
			 '&buyChipURL=', @sSyncURL,
			 '&buyChipPostData=', @sData,
			 '&buyChipRequestRid=', @pTelebetRid
			 );

		EXEC [spa].[WriteApiLog] 
			@pCompNo = 33,
			@pApiName = N'sms_TelbRequest',
			@pQueryStr = @sSmsProviderUrl,
			@pPostData = @sPostData,
			@pTranType = 'O',
			@pSrc = 'Rollsmary',
			@pResponse = '',
			@pFailCnt = 0,
			@pReferRID = @pTelebetRid,
			@pStatus = 'O',
			@pActionDt = NULL,
			@pType = ''
		/* Insert api log for retry */
	END CATCH
END

GO
