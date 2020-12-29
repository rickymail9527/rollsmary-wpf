SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[SCM_OpTeleBetMonitoringSMS] (
	/*

	*/
	@pActionType VARCHAR(20), -- BUYCHIP / TRANSTABLE / PLAY_EXIT
	@pSessionID BIGINT,
	@pTableNo VARCHAR(20),
	@pTelebetRequestRid BIGINT = 0,
	@pSeatID INT = 0
	)
AS
BEGIN
	SET NOCOUNT ON
	--/*
	DECLARE @sErrCode INT
	DECLARE @sErrMsg NVARCHAR(2000)
	DECLARE 
		@sXMLStr NVARCHAR(MAX) = '',
		@sTelbCustomerID VARCHAR(30) = '',
		@sRefNoOperate VARCHAR(30) = '',
		@sIsAddCapital VARCHAR(1) = 'N',
		@sIsCont VARCHAR(1) = 'N'

	DECLARE @sPostData NVARCHAR(MAX) = N'',
		@sNow DATETIME2 = dbo.fnUTC8Now()

	BEGIN TRY
		SELECT @sTelbCustomerID = mctl.wCustomerID
		FROM dbo.mCustomerTelebetLog mctl
		WHERE mctl.wSessionID = @pSessionID
			AND mctl.wType = 'CUSTLOG'

		IF (
			SELECT COUNT(1) 
			FROM dbo.mCustomerTelebetLog mctl WITH (NOLOCK)
			WHERE mctl.wSessionID = @pSessionID
				AND mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE')
				AND mctl.wRequestStatus = 'S'
		) > 1
		BEGIN
			SET @sIsAddCapital = 'Y'
		END
			
		SELECT @sRefNoOperate = ert.wRefNoOperate 
		FROM dbo.eRollTran ert
		WHERE ert.wTelbSessionID = @pSessionID

		---------------------------------------------------------------------
		SET @sPostData = N'pTableNo=' + @pTableNo + N'&pTelebetRequestRid=' + CAST(@pTelebetRequestRid AS NVARCHAR(30)) + N'pSeatID=' + CAST(@pSeatID AS NVARCHAR(30)) + N'&sTelbCustomerID=' + @sTelbCustomerID + N'&sRefNoOperate=' + ISNULL(@sRefNoOperate, N'')

		-- Take log
		EXEC spa.WriteApiLog 
			@pCompNo = 10, -- int
		    @pApiName = 'SCM_OpTeleBetMonitoringSMS', -- varchar(50)
		    @pQueryStr = @pActionType, -- nvarchar(max)
		    @pPostData = @sPostData, -- nvarchar(max)
		    @pTranType = '', -- varchar(1)
		    @pSrc = '', -- varchar(10)
		    @pResponse = N'', -- nvarchar(max)
		    @pFailCnt = 0, -- int
		    @pReferRID = @pSessionID, -- bigint
		    @pStatus = 'C', -- varchar(1)
		    @pActionDt = @sNow, -- datetime2
		    @pType = '', -- varchar(10)
		    @pRtnCode = 0, -- int
		    @pErrMsg = N'' -- nvarchar(2000)
		
		---------------------------------------------------------------------
		IF (ISNULL(@sRefNoOperate, '') <> '')
		BEGIN 
			-----------------------------------------------------------------
			-- Check is operate continuous game
			IF (
				SELECT COUNT(1) 
				FROM dbo.eRollTran ert WITH (NOLOCK)
				WHERE ert.wRefNoOperate = @sRefNoOperate
			) > 1
			BEGIN
				SET @sIsCont = 'Y'
			END

			-----------------------------------------------------------------
			IF (@pActionType = 'BUYCHIP')
			BEGIN
				SET @sXMLStr = '';

				SELECT @sXMLStr = (
						SELECT 
							CASE 
								WHEN (@sIsAddCapital = 'Y') 
									THEN 'ADDCAPITAL' 
								ELSE 
									(CASE WHEN (@sIsCont = 'Y') THEN 'OPENCONT' ELSE 'OPEN' END)
							END AS wOpStatus,
							@sRefNoOperate AS wOpRefNo,
							@sTelbCustomerID AS wTelbCustomerID,
							@pTableNo AS wTableName,
							@pSeatID AS wSeatID
						FOR XML RAW('Record'),
							ROOT('DataSet')
					)

				EXEC spa.GenOpTeleBetMonitoringSMS 
					@pXML = @sXMLStr, -- xml
					@pErrCode = @sErrCode OUTPUT, -- int
					@pErrMsg = @sErrMsg OUTPUT -- nvarchar(200)
			END
			ELSE IF (@pActionType = 'TRANSTABLE')
			BEGIN
				SET @sXMLStr = '';

				SELECT @sXMLStr = (
						SELECT 
							'TRANSTABLE' AS wOpStatus,
							@sRefNoOperate AS wOpRefNo,
							@sTelbCustomerID AS wTelbCustomerID,
							@pTableNo AS wTableName,
							@pSeatID AS wSeatID
						FOR XML RAW('Record'),
							ROOT('DataSet')
					)

				EXEC spa.GenOpTeleBetMonitoringSMS 
					@pXML = @sXMLStr, -- xml
					@pErrCode = @sErrCode OUTPUT, -- int
					@pErrMsg = @sErrMsg OUTPUT -- nvarchar(200)
			END
			ELSE IF (@pActionType = 'PLAY_EXIT')
			BEGIN
				SET @sXMLStr = '';

				SELECT @sXMLStr = (
						SELECT 
							CASE WHEN (@sIsCont = 'Y') THEN 'CLOSECONT' ELSE 'CLOSE' END AS wOpStatus,
							@sRefNoOperate AS wOpRefNo,
							@sTelbCustomerID AS wTelbCustomerID,
							@pTableNo AS wTableName,
							@pSeatID AS wSeatID
						FOR XML RAW('Record'),
							ROOT('DataSet')
					)

				EXEC spa.GenOpTeleBetMonitoringSMS 
					@pXML = @sXMLStr, -- xml
					@pErrCode = @sErrCode OUTPUT, -- int
					@pErrMsg = @sErrMsg OUTPUT -- nvarchar(200)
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
	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF ISNULL(@sErrMsg, 0) = 0 BEGIN
	        SET @sErrMsg = 999;
	    END
	    SET @sErrMsg = CONCAT(@sErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	    -- Write Log
	  	EXEC spa.WriteErrorLog 95, 95, @sProcedureName, @sErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH

	IF OBJECT_ID('tempdb..#sDataSetTebeBet') IS NOT NULL
	DROP TABLE #sDataSetTebeBet
	--*/
END
GO
