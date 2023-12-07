SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [apiSet].[SC_SetRequestID] (
	/*
		exec [apiSet].[SC_SetRequestID]  '','','','','','','', 0, ''
	*/
	@pLicense_Key VARCHAR(100),
	@pType varchar(10),
	@pProcessType varchar(50),
	@pAgentCodeIn varchar(14),
	@pAgentCodeIn_Auth varchar(14),
	@pReferGuid varchar(50),
	@pXML nvarchar(max),
	@pMachineName VARCHAR(64),
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	/*
		版面：RollsMary.WebAPI.SC > SetRequestID
	*/
	SET NOCOUNT ON;

	----dbml
	
	--DECLARE @RtnResult TABLE (
	--	wRequestID bigint not null,
	--	wOneTimePassword varchar(30)
	--);

	--SELECT *
	--FROM @RtnResult;
	--RETURN;
	

	DECLARE 
		@sMainCompNo INT = 99,
		@sBeginTranCount INT = 0,
		@sXMLStr XML,
		@sUpdBy BIGINT,
		@sAuthBy BIGINT,
		@sIS_DISABLE_RM_OTP VARCHAR(1) = 'N'

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';
		


	Create TABLE #Api_ReturnRowID (
	    RowID		BIGINT
	)
	
		
	BEGIN TRY
		
		-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END

			DECLARE @sLicenseKey VARCHAR(50)

			SET @sLicenseKey = 
			CASE WHEN @pType = 'TG' THEN 'TG_API_LICENSE_KEY'
			WHEN @pType = 'SUN' THEN 'SUN_API_LICENSE_KEY'
			WHEN @pType = 'IPAD3BO' THEN 'IPAD3BO_API_LICENSE_KEY'
			WHEN @pType = 'SUNTRIP' THEN 'SUNTRIP_API_LICENSE_KEY'
			WHEN @pType = 'PITPAD' THEN 'PITPAD_API_LICENSE_KEY'
			WHEN @pType IN ('BTM','SUNPOS') THEN 'BTM_API_LICENSE_KEY'
			ELSE 'Not Support Type' END 


			--Checking------------------------------------------------------------------------------------------------
			IF (SELECT COUNT(*) FROM dbo.mSysTable mst WHERE mst.wItemCode = @sLicenseKey AND mst.wValue = @pLicense_Key) = 0
			BEGIN
				SELECT @pLicense_Key
				SELECT COUNT(*) FROM dbo.mSysTable mst WHERE mst.wItemCode = @sLicenseKey AND mst.wValue = @pLicense_Key
				SET @pErrCode = '10017001';
				SET @pErrMsg = N'License Key Not Found';
				RAISERROR (@pErrMsg, 16, 1);     
			END

			declare @sAgentCodeIn varchar(14)		

			Select @sAgentCodeIn=@pAgentCodeIn

			IF (not exists (SELECT RowID FROM mAgent with (nolock) where wAgentCodeIn=@sAgentCodeIn and wType='AGENT' AND (wStatus = 'A' OR (wStatus IN ('I','A') AND @pProcessType = 'IVR_PARTIAL'))))
			BEGIN
				SET @pErrCode = '10017002';
				SET @pErrMsg = N'Agent Not Found';
				RAISERROR (@pErrMsg, 16, 1);     
			END
			ELSE IF (not exists (SELECT RowID FROM mAgent with (nolock) where wAgentCodeIn=@pAgentCodeIn_Auth and wStatus='A' and wType='AUTH') AND ISNULL(@pAgentCodeIn_Auth,'') != '' )  
			BEGIN
				SET @pErrCode = '10017003';
				SET @pErrMsg = N'Authorized Agent Not Found';
				RAISERROR (@pErrMsg, 16, 1);     
			END
			ELSE IF ((not exists (SELECT ag.RowID 
									FROM 
										dbo.mAgent ag with (nolock) 
									inner join 
										dbo.mAgent auth with (nolock) on auth.wUpLvlAgentCodeIn=ag.wAgentCodeIn
									where 
										ag.wAgentCodeIn=@pAgentCodeIn 
										and ag.wType='AGENT' and ag.wStatus IN ('A','I')
										and auth.wAgentCodeIn=@pAgentCodeIn_Auth 
										and auth.wType='AUTH' and auth.wStatus='A')
								and @pProcessType!='SETIVR')
								AND ISNULL(@pAgentCodeIn_Auth,'') != ''
					) 
			BEGIN
				SET @pErrCode = '10017004';
				SET @pErrMsg = N'No relation between Agent and Authorizer';
				RAISERROR (@pErrMsg, 16, 1);     
			END					
			ELSE IF (exists (SELECT RowID FROM dbo.eApiAuthTran auth where auth.wType=@pType AND auth.wProcessType = @pProcessType and auth.wReferGuid=@pReferGuid 
				AND NOT (auth.wType  IN ('SUN') AND auth.wProcessType IN ('IVR_PARTIAL','IVR_RESET','IVR_CHANGE'))
			))
			BEGIN
				SET @pErrCode = '10017005';
				SET @pErrMsg = CONCAT(N'對方GUID已存在:', isnull(@pReferGuid,'') );
				RAISERROR (@pErrMsg, 16, 1);     
			END

			-- 連續輸入密碼 超過指定X 次, 會暫時停止交易/密碼核實
			-- Load config
			declare @sFailLockTime int

			SELECT  @sFailLockTime = cast(wValue as int) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SC_API_PWD_CONTINUE_FAIL_LOCK_TIME'	--超過指定時間 y 分鐘 

			declare @sGetCurDateTime datetime2(7)= dbo.fnUTC8Now()

			IF @pErrCode = 0 AND (SELECT COUNT(1) FROM dbo.eApiAuthTranDtl eaatd
				INNER JOIN dbo.eApiAuthTran eaat
				ON eaatd.wRefRowID = eaat.RowID
				AND eaat.wStatus != 'C'
				WHERE 
				 eaatd.wStartDateTime >= DATEADD(MINUTE,@sFailLockTime * -1,@sGetCurDateTime)
				AND eaatd.wProcessID = 'ACCOUNT_LOCK'
				AND (eaat.wAgentCodeIn = @pAgentCodeIn AND eaat.wAgentCodeIn_Auth = isnull(@pAgentCodeIn_Auth,''))
				AND @pType != 'IPAD3BO') > 0
			BEGIN				
				SET @pErrCode = '10017006';
				SET @pErrMsg = N'Account Suspended Due to over password verification failed times within time period';
				RAISERROR (@pErrMsg, 16, 1);
			END	
	

			SELECT @sIS_DISABLE_RM_OTP = ISNULL(wValue,'N') FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_DISABLE_RM_OTP'
						
			-- Generate One Time Password
			declare @sPwd varchar(30)
			
			--Random Number (100000 to 999999)
			----------------------------------------------------------------------------------------
			DECLARE @Random INT;			
			DECLARE @sMinNo INT
			DECLARE @sMaxNo INT;			
			SET @sMinNo = 100000 ---- The lowest random number
			SET @sMaxNo = 999999 ---- The highest random number
			SELECT @Random = ROUND(((@sMaxNo - @sMinNo -1) * RAND() + @sMinNo), 0)
			--------------------------------------------------------------------------

			set @sPwd = cast(@Random as varchar)

			IF	@pType IN ('IPAD3BO','PITPAD') OR @pProcessType IN ('SYNC_EXPENSE_V2','SYNC_EXPENSE_V2','SETEXPTRANSFER_V2','SETCREDIT', 
																	'SET_AG_OVERDUE_MARKER_SET', 'SET_AG_CONDITION_SET', 'SET_AG_COMMSET', 'SET_AG_COMMSET_LOCATION', 'SET_AG_COMMSET_COMP', 'SET_AG_COMMSET_CURRCODE', 
																	'SET_AG_BPLAYRATIO', 'SET_AG_BPLAYRATIO_COMP', 'SET_AG_SELF_CONDITIONSET', 'SET_AG_DOWN_CONDITIONSET', 'SET_AG_HOLD_CHIP_TRAN', 'SET_AG_CANCEL_HOLD_CHIP_TRAN','SET_AG_CREDIT_SET','SET_AG_ENABLE_APPS_SETTING',
																	'QR_EXPENSE')
			BEGIN
				SET @sPwd = ''
			END 

			-- Create Header
			--------------------------------------------------------------------------------------------------
			SET @sXMLStr = (
				SELECT
					RowID = 0
					,wType=@pType
					,wProcessType=@pProcessType
					,wAgentCodeIn=@pAgentCodeIn
					,wAgentCodeIn_Auth=isnull(@pAgentCodeIn_Auth,'')
					,wCurDateTime = dbo.fnUTC8Now()				
					,wReferGuid = @pReferGUID
					,wGuid=''
					,wOneTimePassword=@sPwd
					,wStatus='O'
					,wFailCnt=0
					,wIVRFailCnt=0
					,wSysFailCnt=0
					--如果APPS第一次為不發送SMS, 需要設為-1 SCSERVICE 如果為-1 會要求發送SMS
					,wResetOTPCnt=CASE WHEN @sIS_DISABLE_RM_OTP = 'Y'AND @pType = 'SUN' AND @pProcessType IN (
					'IVR_CHANGE'
					,'IVR_PARTIAL'
					,'IVR_PARTIAL_CHANGE'
					,'IVR_RESET'
					) THEN -1 ELSE 0 END 
			FOR
				XML RAW('Record'),
					ROOT('DataSet')
			);


			INSERT INTO #Api_ReturnRowID
			EXEC [spa].[SetApiAuthTran] @sXMLStr, 'I', @sMainCompNo,  '', @pErrCode OUTPUT, @pErrMsg OUTPUT;
			
			IF (@pErrCode != 0)
			BEGIN
				RAISERROR (@pErrMsg, 16, 1);     
			END		
			
			-----------------------------------------------------------------------------------------------------

			-- Create First Tran Detail
			---------------------------------------------------------------------------------------------------------------------
			declare @sRtnRowID bigint
			declare @sCurDateTime datetime2(7)
			Select Top 1 @sRtnRowID=RowID from #Api_ReturnRowID
			set @sCurDateTime=dbo.fnUTC8Now()
			if isnull(@sRtnRowID, 0)=0 
			BEGIN
				SET @pErrMsg = N'Fail to generate the Request ID'
				RAISERROR (@pErrMsg, 16, 1);     
			END	
				
			SET @sXMLStr = (
				SELECT
					RowID = 0
					,wRefRowID =@sRtnRowID
					,wProcessID='REQUEST'
					,wStartDateTime = @sCurDateTime								
					,wQueryStr=@pXML
					,wStatus='C'									
				FROM
					dbo.eApiAuthTran h
				where 
					RowID =@sRtnRowID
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
		
			--Return
			SELECT @sRtnRowID				  as wRequestID,
				   cast(@sPwd as varchar(30)) as wOneTimePassword

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END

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
			
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END

		DECLARE @sLogErrMsg NVARCHAR(200) = CONCAT(@pErrMsg, ' ' ,ISNULL(@sAgentCodeIn,''), ' ' , ISNULL(@pAgentCodeIn_Auth, ''))

		-- Write Log
		EXEC spa.WriteErrorLog @sMainCompNo,
			@sMainCompNo,
			@sProcedureName,
			@sLogErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH



	IF object_id('tempdb..#Api_ReturnRowID') IS NOT NULL
		DROP TABLE #Api_ReturnRowID
		
END











GO
