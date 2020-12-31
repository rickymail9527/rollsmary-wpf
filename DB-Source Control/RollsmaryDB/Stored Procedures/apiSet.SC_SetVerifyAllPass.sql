SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SC_SetVerifyAllPass] (
	@pLicense_Key VARCHAR(100),
	@pType varchar(10),
	@pRequestID	bigint,
	@pOneTimePassword varchar(30),
	@pIVRPassword varchar(64),
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	/*
		版面：RollsMary.WebAPI.SC > SetVerifyAllPass
	*/
	SET NOCOUNT ON;

	----dbml	
	
	DECLARE @RtnResult TABLE (
		wRequestID	bigint not null,
		wStatus		varchar(10) not null,
		wStatusMsg	varchar(100) not null,
		wQuery_Src	nvarchar(max) 		
	);
	
	--SELECT * FROM @RtnResult; RETURN;
	
	--ProcessID List----------------------

	--REQUEST					--原Request
	--REQUEST_CHECKING			--要求檢查
	--RESPONSE_CHECKING_PASS	--檢查成功
	--RESPONSE_SUCCESS			--REQUEST 完成
	--RESPONSE_FAIL				--檢查失敗
	--RESPONSE_ERROR			--檢查錯誤 - 不當失敗..
	--RESET_OTP					--重設ONETIME PASSWORD
	--ACCOUNT_LOCK				--Agent 一定時間內連續失敗次數多於設定
	--------------------------------------

	DECLARE 
		@sMainCompNo INT = 99,
		@sBeginTranCount INT = 0,
		@sXMLStr XML,
		@sCurDateTime DATETIME2(7) = dbo.fnUTC8Now(),
		@sAgentCodeIn VARCHAR(14),
		@sAgentCodeIn_Auth VARCHAR(14),
		@sOneTimePW VARCHAR(10),
		@sStatus NVARCHAR(10), 
		@sStatusMsg NVARCHAR(100),
		@sQuery_Src NVARCHAR(max)=''

	DECLARE @sProcessID VARCHAR(50) = 'RESPONSE_CHECKING_PASS',
		@sExecErrCode INT = 0,
		@sExecErrMsg NVARCHAR(500) = ''

	---------------------------------------------------------------------------------------------------------------------------------

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0, @pErrMsg = '';

		
	Create TABLE #Api_ReturnRowID (
	    RowID		BIGINT
	)
	
	
	BEGIN TRY
		
		-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END
			
			BEGIN -- Load Config -----------------------------------------

				DECLARE 
					@sCheckIVR CHAR(1) = 'Y',
					@sFailOrError VARCHAR(2) = 'E', -- E = Error | IF = IVR Fail | OF = OTP Fail
					
					@sLicenseKey VARCHAR(50),
					@sONETimePass_TimeOutKey VARCHAR(50),
					@sONETimePass_RetryKey VARCHAR(50),
					@sIVR_RetryKey VARCHAR(50),
					@sFailCnt_TimesKey VARCHAR(50),
					@sFailCnt_InTimeKey VARCHAR(50),
					@sFailCnt_LockTimeKey VARCHAR(50),

					@sOTPMAXRETRY_LIMIT INT = 0,
					@IVRsMAXRETRY_LIMIT INT = 0,

					--@sMAXRETRY_LIMIT INT = 0,
					@sTIMEOUT_LIMIT INT = 0,
					@sMAXFailCnt INT = 5,
					@sFailInTime INT = 30, --MIN
					@sFailLockTime INT = 30, --MIN

					@sOTPFailCnt_ByRequest INT = 0,
					@sIVRFailCnt_ByRequest INT = 0,
					@sSysFailCnt_ByRequest INT = 0,
					@sFailCnt_ByAgent INT = 0

				--SET @sCheckIVR = CASE WHEN @pType = 'TG' THEN 'N' ELSE 'Y' END				

				SELECT @sCheckIVR = CASE WHEN @pType IN ('TG', 'SUNTRIP') THEN 'N' WHEN eaa.wProcessType = 'IVR_RESET' THEN 'N' ELSE 'Y' END FROM dbo.eApiAuthTran eaa WHERE RowID =@pRequestID 

				SET @sLicenseKey = 
				CASE WHEN @pType = 'TG' THEN 'TG_API_LICENSE_KEY'
				WHEN @pType = 'SUN' THEN 'SUN_API_LICENSE_KEY'
				WHEN @pType = 'IPAD3BO' THEN 'IPAD3BO_API_LICENSE_KEY'
				WHEN @pType = 'SUNTRIP' THEN 'SUNTRIP_API_LICENSE_KEY'
				WHEN @pType = 'PITPAD' THEN 'PITPAD_API_LICENSE_KEY'
				WHEN @pType IN ('BTM','SUNPOS') THEN 'BTM_API_LICENSE_KEY'
				ELSE 'Not Support Type' END 

				SET @sONETimePass_TimeOutKey = 
				CASE WHEN @pType = 'TG' THEN 'TG_API_ONETIMEPASS_TIMEOUT'
				WHEN @pType IN ('SUN','IPAD3BO','SUNTRIP','PITPAD','BTM','SUNPOS') THEN 'SUN_API_ONETIMEPASS_TIMEOUT'
				ELSE 'Not Support Type' END

				SET @sONETimePass_RetryKey = 
				CASE WHEN @pType = 'TG' THEN 'TG_API_ONETIMEPASS_MAX_RETRY'
				WHEN @pType IN ('SUN','IPAD3BO','SUNTRIP','PITPAD','BTM','SUNPOS') THEN 'SUN_API_ONETIMEPASS_MAX_RETRY'
				ELSE 'Not Support Type' END

				SET @sIVR_RetryKey = 
				CASE WHEN @pType = 'TG' THEN 'TG_API_ONETIMEPASS_MAX_RETRY'
				WHEN @pType IN ('SUN','IPAD3BO','SUNTRIP','PITPAD','BTM','SUNPOS') THEN 'SUN_API_IVR_MAX_RETRY'
				ELSE 'Not Support Type' END

				SET @sFailCnt_TimesKey = 'SC_API_MAX_PWD_CONTINUE_FAIL'
				SET @sFailCnt_InTimeKey = 'SC_API_PWD_CONTINUE_FAIL_IN_TIME'
				SET @sFailCnt_LockTimeKey = 'SC_API_PWD_CONTINUE_FAIL_LOCK_TIME'

				SELECT @sTIMEOUT_LIMIT=cast(wValue as int) FROM dbo.mSysTable mst WHERE mst.wItemCode = @sONETimePass_TimeOutKey
				set @sTIMEOUT_LIMIT=isnull(@sTIMEOUT_LIMIT,0)
			
				Select @sOTPMAXRETRY_LIMIT=cast(wValue as int) from dbo.mSysTable mst where mst.wItemCode= @sONETimePass_RetryKey
				Select @IVRsMAXRETRY_LIMIT=cast(wValue as int) from dbo.mSysTable mst where mst.wItemCode= @sIVR_RetryKey

				--SET @sMAXRETRY_LIMIT= CASE WHEN ISNULL(@sOTPMAXRETRY_LIMIT,0) > ISNULL(@IVRsMAXRETRY_LIMIT,0) THEN ISNULL(@sOTPMAXRETRY_LIMIT,0) ELSE ISNULL(@IVRsMAXRETRY_LIMIT,0) END 
			
				SELECT  @sMAXFailCnt = cast(wValue as int) FROM dbo.mSysTable mst WHERE mst.wItemCode = @sFailCnt_TimesKey			--超過指定X 次
				SELECT  @sFailInTime = cast(wValue as int) FROM dbo.mSysTable mst WHERE mst.wItemCode = @sFailCnt_InTimeKey			--檢查時間 y 分鐘 
				SELECT  @sFailLockTime = cast(wValue as int) FROM dbo.mSysTable mst WHERE mst.wItemCode = @sFailCnt_LockTimeKey		--鎖定時間 y 分鐘 

			END
			---------------------------------------------------------------------------------

			SELECT * INTO #sApiAuthTranDtl FROM dbo.eApiAuthTranDtl eaatd WITH (NOLOCK) WHERE wRefRowID = @pRequestID

			--SELECT @sFailCnt_ByRequest = COUNT(1) FROM #sApiAuthTranDtl WHERE wProcessID ='RESPONSE_FAIL'

			SELECT @sIVRFailCnt_ByRequest = wIVRFailCnt , @sOTPFailCnt_ByRequest = wFailCnt
			FROM dbo.eApiAuthTran eaat WHERE  eaat.RowID = @pRequestID

			SELECT @sSysFailCnt_ByRequest = COUNT(1) FROM #sApiAuthTranDtl WHERE wProcessID ='RESPONSE_ERROR'

			--Checking 1------------------------------------------------------------------------------------------------
			IF ISNULL((SELECT COUNT(*) FROM dbo.mSysTable mst WHERE mst.wItemCode = @sLicenseKey AND mst.wValue = @pLicense_Key),0) = 0
			BEGIN
				SET @pErrCode = '10016001';
				--SET @pErrMsg = N'License Key Not Found';
				SET @pErrMsg = N'授權碼失效';
				RAISERROR (@pErrMsg, 16, 1);  
			END

			IF (not exists (Select RowID from dbo.eApiAuthTran where RowID =@pRequestID and wType=@pType))
			BEGIN
				SET @pErrCode = '10016002';
				--SET @pErrMsg = N'RequestID Not For ' + @pType + ' System API';
				SET @pErrMsg = N'類型與序號不符';
				RAISERROR (@pErrMsg, 16, 1);  
			END

			IF (SELECT COUNT(1) FROM #sApiAuthTranDtl) = 0 
			BEGIN
				SET @pErrCode = '10016003';
				--SET @pErrMsg = N'RequestID Not Found';
				SET @pErrMsg = N'找不到序號';
				RAISERROR (@pErrMsg, 16, 1);  
			END		

			IF ((Select wStatus from dbo.eApiAuthTran where RowID =@pRequestID) = 'F')
			BEGIN
				SET @pErrCode = '10016004';
				--SET @pErrMsg = N'RequestID Fail';
				SET @pErrMsg = N'序號失效';
				RAISERROR (@pErrMsg, 16, 1);  
			END

			-- Create REQUEST_CHECKING Log----------------------------------------------------------------------------------------------------
				
			SET @sXMLStr = ''
			SET @sXMLStr = (
				SELECT
					RowID = 0
					,wRefRowID =@pRequestID
					,wProcessID='REQUEST_CHECKING'
					,wStartDateTime = @sCurDateTime				
					,wDoneDateTime = @sCurDateTime
					,wQueryStr=cast((SELECT wRequestID=@pRequestID,
											wOneTimePassword=@pOneTimePassword,
											wIVRPassword=@pIVRPassword										
										FOR	XML RAW('Record'), ROOT('DataSet')) as nvarchar(max)
									)
					,wStatus='O'											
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

			SELECT @sAgentCodeIn = wAgentCodeIn, 
			@sAgentCodeIn_Auth = CASE WHEN ISNULL(eaat.wAgentCodeIn_Auth,'') = '' THEN eaat.wAgentCodeIn ELSE eaat.wAgentCodeIn_Auth END , 
			@sOneTimePW = eaat.wOneTimePassword 
			FROM dbo.eApiAuthTran eaat WHERE eaat.RowID = @pRequestID

			--Checking 2------------------------------------------------------------------------------------------------
							
			IF @pErrCode = 0 AND (exists (Select RowID from #sApiAuthTranDtl where wProcessID='RESPONSE_SUCCESS') )
			BEGIN
				SET @pErrCode = '10016005';
				--SET @pErrMsg = N'Already Checked and Valid before'  --已成功核對完成'
				SET @pErrMsg = N'序號已成功'
			END		

			IF @pErrCode = 0 AND (Select DATEDIFF(second, wStartDateTime, @sCurDateTime) FROM #sApiAuthTranDtl WHERE wProcessID ='REQUEST')> @sTIMEOUT_LIMIT
			BEGIN
				SELECT @sTIMEOUT_LIMIT
				Select DATEDIFF(second, wStartDateTime, @sCurDateTime) FROM #sApiAuthTranDtl WHERE wProcessID ='REQUEST' 
				SET @pErrCode = '10016006';
				--SET @pErrMsg = N'Request Time-Out'		--核對過時
				SET @pErrMsg = N'序號過期'		--核對過時				
			END			
			
			IF @pErrCode = 0 AND  @sOTPFailCnt_ByRequest >= @sOTPMAXRETRY_LIMIT
			BEGIN
				SET @pErrCode = '10016007';
				--SET @pErrMsg = N'OTP Over checking limit, limit as ' + CONVERT(VARCHAR(5),@sOTPMAXRETRY_LIMIT) + N' times';
				SET @pErrMsg = N'一次性密碼驗證失敗已超出上限, 上限為 ' + CONVERT(VARCHAR(5),@sOTPMAXRETRY_LIMIT) + N' 次';
			END

			IF @pErrCode = 0 AND @sIVRFailCnt_ByRequest >= @IVRsMAXRETRY_LIMIT 
			BEGIN
				SET @pErrCode = '10016013';
				--SET @pErrMsg = N'IVR Over checking limit, limit as ' + CONVERT(VARCHAR(5),@IVRsMAXRETRY_LIMIT) + N' times';
				SET @pErrMsg = N'IVR密碼驗證失敗已超出上限, 上限為 ' + CONVERT(VARCHAR(5),@IVRsMAXRETRY_LIMIT) + N' 次';
			END

			--Account Lock------------------------------

			IF @pErrCode = 0 AND (SELECT COUNT(1) FROM dbo.eApiAuthTranDtl eaatd WITH (NOLOCK)
				INNER JOIN dbo.eApiAuthTran eaat WITH (NOLOCK)
				ON eaatd.wRefRowID = eaat.RowID
				WHERE 
				 eaatd.wStartDateTime >= DATEADD(MINUTE,@sFailLockTime * -1,@sCurDateTime)
				AND eaatd.wProcessID = 'ACCOUNT_LOCK'
				AND ((eaat.wAgentCodeIn = @sAgentCodeIn_Auth AND eaat.wAgentCodeIn_Auth = '') OR eaat.wAgentCodeIn_Auth = @sAgentCodeIn_Auth)
				AND @pType NOT IN ('IPAD3BO','PITPAD')) > 0
			BEGIN				
				SET @pErrCode = '10016012';
				--SET @pErrMsg = N'Account Suspended Due to over password verification failed times within time period';
				SET @pErrMsg = N'戶口因失敗次數過多,已鎖定';
			END	

			--IVR Account Lock------------------------------
			DECLARE @sFreeAgentLock DATETIME2
			SELECT TOP 1 @sFreeAgentLock = eaatd.wStartDateTime FROM dbo.eApiAuthTranDtl eaatd WITH (NOLOCK)
				INNER JOIN dbo.eApiAuthTran eaat WITH (NOLOCK)
				ON eaatd.wRefRowID = eaat.RowID
				AND (eaat.wAgentCodeIn = @sAgentCodeIn_Auth OR eaat.wAgentCodeIn_Auth = @sAgentCodeIn_Auth)
				AND eaatd.wProcessID = 'FREE_ACCOUNT_LOCK'
			ORDER BY eaatd.wStartDateTime desc

			SET @sFreeAgentLock = ISNULL(@sFreeAgentLock,'1900-01-01')

			IF @pErrCode = 0 AND (SELECT COUNT(1) FROM dbo.eApiAuthTranDtl eaatd WITH (NOLOCK)
				INNER JOIN dbo.eApiAuthTran eaat WITH (NOLOCK)
				ON eaatd.wRefRowID = eaat.RowID
				WHERE 
				((eaatd.wStartDateTime >= DATEADD(HOUR,-1,@sCurDateTime) AND eaatd.wProcessID = 'ACCOUNT_LOCK_3')
				OR (eaatd.wStartDateTime >= DATEADD(HOUR,-2,@sCurDateTime) AND eaatd.wProcessID = 'ACCOUNT_LOCK_6')
				OR (eaatd.wStartDateTime >= DATEADD(HOUR,-3,@sCurDateTime) AND eaatd.wProcessID = 'ACCOUNT_LOCK_9')
				OR (eaatd.wStartDateTime >= DATEADD(HOUR,-4,@sCurDateTime) AND eaatd.wProcessID = 'ACCOUNT_LOCK_12')
				OR (eaatd.wProcessID = 'ACCOUNT_LOCK_15')
				)
				AND eaatd.wStartDateTime >= @sFreeAgentLock
				AND ((eaat.wAgentCodeIn = @sAgentCodeIn_Auth AND eaat.wAgentCodeIn_Auth = '') OR eaat.wAgentCodeIn_Auth = @sAgentCodeIn_Auth)
				AND @pType NOT IN ('IPAD3BO','PITPAD')
				) > 0
			BEGIN				
				SET @pErrCode = '10016004';
				--SET @pErrMsg = N'Account Suspended Due to over password verification failed times within time period';
				SET @pErrMsg = N'戶口因失敗次數過多,已鎖定';
			END	
		
			--Password -----------------------------

			IF @pErrCode = 0 AND isnull(@pOneTimePassword,'')='' AND @sOneTimePW != ''
			BEGIN
				SET @sFailOrError = 'OF'
				SET @pErrCode = '10016008';
				--SET @pErrMsg = N'Missing One Time Password';
				SET @pErrMsg = N'請輸入一次性密碼';
			END
			
			IF @pErrCode = 0 AND isnull(@pIVRPassword,'')='' AND @sCheckIVR = 'Y'
			BEGIN
				SET @sFailOrError = 'IF'
				SET @pErrCode = '10016009';
				--SET @pErrMsg = N'Missing IVR Password';
				SET @pErrMsg = N'請輸入IVR密碼';
			END		

			IF @pErrCode = 0 AND @sOneTimePW != @pOneTimePassword 
			BEGIN
				SET @sFailOrError = 'OF'
				SET @pErrCode = '10016010';
				--SET @pErrMsg = N'One Time Password Fail';
				SET @pErrMsg = N'一次性密碼驗證失敗';
			END
			
			IF @pErrCode = 0 AND (SELECT COUNT(1) FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @sAgentCodeIn_Auth AND ma.wIVRPwd = @pIVRPassword) = 0 AND @sCheckIVR = 'Y'
			BEGIN
				SET @sFailOrError = 'IF'
				SET @pErrCode = '10016011';
				--SET @pErrMsg = N'IVR Password Fail';
				SET @pErrMsg = N'IVR密碼驗證失敗';
			END	

			
			--OTP FAIL------------------------------
			IF (@pErrCode != '10016012')
			BEGIN
				;WITH cteFailCnt_Source AS (
					SELECT TOP (@sMAXFailCnt)  eaatd.wProcessID
					FROM dbo.eApiAuthTranDtl eaatd
					INNER JOIN dbo.eApiAuthTran eaat
					ON eaatd.wRefRowID = eaat.RowID
					WHERE 
					eaatd.wStartDateTime >= DATEADD(MINUTE,@sFailInTime * -1,@sCurDateTime)	
					AND eaat.wType NOT IN ('IPAD3BO','PITPAD')			
					AND eaatd.wProcessID IN ('RESPONSE_FAIL', 'RESPONSE_CHECKING_PASS')
					AND ((eaat.wAgentCodeIn = @sAgentCodeIn_Auth AND eaat.wAgentCodeIn_Auth = '') OR eaat.wAgentCodeIn_Auth = @sAgentCodeIn_Auth)
					ORDER BY eaatd.wStartDateTime desc
				),cteFailCnt AS (
					SELECT wProcessID,COUNT(*) AS wCnt
					FROM cteFailCnt_Source
					GROUP BY wProcessID
				)

				SELECT @sFailCnt_ByAgent = wCnt FROM cteFailCnt WHERE wProcessID = 'RESPONSE_FAIL'
				IF @sFailCnt_ByAgent >= @sMAXFailCnt AND @pType NOT IN ('IPAD3BO','PITPAD')
				BEGIN
					SET @sProcessID = 'ACCOUNT_LOCK'
					SET @pErrCode = '10016012';
					--SET @pErrMsg = N'Account Suspended Due to over password verification failed times within time period';
					SET @pErrMsg = N'戶口因失敗次數過多,已鎖定';
				END
			END

			--IVR FAIL-----------------------------------------------------------------------------------------------
			IF (@pErrCode != '10016012')
			BEGIN
				DECLARE @sLastSuccess DATETIME2, @sFailCnt_ByAgent_IVR INT = 0

				--SELECT TOP 1 @sLastSuccess = eaatd.wStartDateTime
				--	FROM dbo.eApiAuthTranDtl eaatd
				--	INNER JOIN dbo.eApiAuthTran eaat
				--	ON eaatd.wRefRowID = eaat.RowID
				--	WHERE 
				--	eaat.wType NOT IN ('IPAD3BO','PITPAD')			
				--	AND (eaatd.wProcessID = 'RESPONSE_CHECKING_PASS' OR eaatd.wProcessID LIKE 'ACCOUNT_LOCK_%')
				--	AND ((eaat.wAgentCodeIn = @sAgentCodeIn_Auth AND eaat.wAgentCodeIn_Auth = '') OR eaat.wAgentCodeIn_Auth = @sAgentCodeIn_Auth)
				--	ORDER BY eaatd.wStartDateTime desc
						
				SELECT eaatd.wStartDateTime 
				INTO #sApiAuthTranDtl_LastSuccess
				FROM dbo.eApiAuthTranDtl eaatd
				INNER JOIN dbo.eApiAuthTran eaat
				ON eaatd.wRefRowID = eaat.RowID
				WHERE 
				eaat.wType NOT IN ('IPAD3BO','PITPAD')			
				AND (eaatd.wProcessID = 'RESPONSE_CHECKING_PASS' OR eaatd.wProcessID LIKE 'ACCOUNT_LOCK_%')
				AND ((eaat.wAgentCodeIn = @sAgentCodeIn_Auth AND eaat.wAgentCodeIn_Auth = '') OR eaat.wAgentCodeIn_Auth = @sAgentCodeIn_Auth)

				SELECT TOP 1 @sLastSuccess = eaatd.wStartDateTime
				FROM #sApiAuthTranDtl_LastSuccess eaatd	
				ORDER BY eaatd.wStartDateTime DESC

				SET @sLastSuccess = ISNULL(@sLastSuccess,'2010-01-01');

				;WITH cteFailCnt_Source AS (
					SELECT TOP (@sMAXFailCnt) eaatd.wProcessID
					FROM dbo.eApiAuthTranDtl eaatd
					INNER JOIN dbo.eApiAuthTran eaat
					ON eaatd.wRefRowID = eaat.RowID
					WHERE 
					eaatd.wStartDateTime > @sLastSuccess	
					AND eaat.wType NOT IN ('IPAD3BO','PITPAD')			
					AND eaatd.wProcessID ='RESPONSE_FAIL_IVR'
					AND ((eaat.wAgentCodeIn = @sAgentCodeIn_Auth AND eaat.wAgentCodeIn_Auth = '') OR eaat.wAgentCodeIn_Auth = @sAgentCodeIn_Auth)
					ORDER BY eaatd.wStartDateTime desc
				),cteFailCnt AS (
					SELECT wProcessID,COUNT(*) AS wCnt
					FROM cteFailCnt_Source
					GROUP BY wProcessID
				)

				SELECT @sFailCnt_ByAgent_IVR = ISNULL(wCnt,0) FROM cteFailCnt WHERE wProcessID = 'RESPONSE_FAIL_IVR'
				IF (@sFailCnt_ByAgent_IVR IN (3,6,9,12,15) ) AND @pType NOT IN ('IPAD3BO','PITPAD')
				BEGIN
					SET @sProcessID = 'ACCOUNT_LOCK_' + CONVERT(VARCHAR(2),@sFailCnt_ByAgent_IVR)
					SET @pErrCode = '10016004';
					--SET @pErrMsg = N'Account Suspended Due to over password verification failed times within time period';
					SET @pErrMsg = N'戶口因失敗次數過多,已鎖定';
				END
			END
			--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
	
			IF	@pErrCode != 0
			BEGIN
				SET @sStatus='FAIL'
				SET @sStatusMsg= @pErrMsg
				SET @sProcessID = CASE WHEN @sProcessID like 'ACCOUNT_LOCK%' THEN @sProcessID ELSE CASE WHEN @sFailOrError = 'OF' THEN 'RESPONSE_FAIL' WHEN @sFailOrError = 'IF' THEN 'RESPONSE_FAIL_IVR' ELSE 'RESPONSE_ERROR' END END 
				SET @sQuery_Src = @pErrMsg
			END
			
			IF @sProcessID = 'RESPONSE_CHECKING_PASS' AND @pErrCode = 0
			BEGIN
				SET @sStatus='OK'
				SET @sStatusMsg='All Passwords Success'
				Select Top 1 @sQuery_Src = wQueryStr FROM #sApiAuthTranDtl WHERE wRefRowID=@pRequestID and wProcessID='REQUEST'

			END
			----------------------------------------------------------------------------------------------------
			--Insert eApiAuthTranDtl
			SET @sXMLStr = ''
			SET @sXMLStr = (
				SELECT
					RowID = 0
					,wRefRowID = @pRequestID
					,wProcessID= @sProcessID
					,wStartDateTime = DATEADD(MICROSECOND,1,@sCurDateTime)
					,wQueryStr= @sQuery_Src									
				FOR
					XML RAW('Record'),
						ROOT('DataSet')
			);

			INSERT INTO #Api_ReturnRowID
			EXEC [spa].[SetApiAuthTranDtl] @sXMLStr, 'I', @sMainCompNo, '', @sExecErrCode OUTPUT, @sExecErrMsg OUTPUT;

			IF (@sExecErrCode != 0)
			BEGIN
				RAISERROR (@sExecErrMsg, 16, 1);     
			END

			-- Update Header
			SET @sXMLStr = ''
			SET @sXMLStr = (
				SELECT
					RowID 
					,wType
					,wProcessType
					,wAgentCodeIn
					,wAgentCodeIn_Auth
					,wCurDateTime
					,wReferGuid
					,wGuid
					,wOneTimePassword
					,wStatus = CASE WHEN  @sProcessID LIKE 'ACCOUNT_LOCK%' THEN 'F'
						WHEN @pErrCode != 0 AND @sFailOrError = 'OF' AND @sOTPFailCnt_ByRequest + 1 >= @sOTPMAXRETRY_LIMIT THEN 'F'
						WHEN @pErrCode != 0 AND @sFailOrError = 'IF' AND @sIVRFailCnt_ByRequest + 1 >= @IVRsMAXRETRY_LIMIT THEN 'F' 
						WHEN @pErrCode != 0 AND @sFailOrError = 'E' THEN 'F' 
					ELSE wStatus END 				
					,wFailCnt = CASE WHEN @pErrCode != 0 AND @sFailOrError = 'OF' THEN @sOTPFailCnt_ByRequest + 1 ELSE h.wFailCnt END 
					,wIVRFailCnt = CASE WHEN @pErrCode != 0 AND @sFailOrError = 'IF' THEN @sIVRFailCnt_ByRequest + 1 ELSE h.wIVRFailCnt END 
					,wSysFailCnt = CASE WHEN @pErrCode != 0 AND @sFailOrError = 'E' THEN @sSysFailCnt_ByRequest + 1 ELSE h.wSysFailCnt END  
					,wResetOTPCnt
				from 
					dbo.eApiAuthTran h with (nolock)
				where 
					h.RowID =@pRequestID				
			FOR
				XML RAW('Record'),
					ROOT('DataSet')
			);
		
			INSERT INTO #Api_ReturnRowID
			EXEC [spa].[SetApiAuthTran] @sXMLStr, 'U', @sMainCompNo, '', @sExecErrCode OUTPUT, @sExecErrMsg OUTPUT;
			
			IF (@sExecErrCode != 0)
			BEGIN
				RAISERROR (@sExecErrMsg, 16, 1);     
			END
			----------------------------------------------------------------------------------------------------

			--Set ErrCode to 9999 when status not 'O'
			SELECT @pErrCode = CASE WHEN @pErrCode != 0 AND @sFailOrError = 'IF' AND @sIVRFailCnt_ByRequest + 1 >= @IVRsMAXRETRY_LIMIT THEN '99999'
			WHEN @pErrCode != 0 THEN @pErrCode
			ELSE  '9999' END  
			FROM dbo.eApiAuthTran eaat WHERE eaat.RowID = @pRequestID AND eaat.wStatus != 'O'

			--Return

			SELECT	
					@pRequestID as wRequestID,					
					@sStatus as wStatus,
					@sStatusMsg as wStatusMsg,
					@sQuery_Src as wQuery_Src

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
		
		SELECT * FROM @RtnResult 

		-- Write Log
		EXEC spa.WriteErrorLog @sMainCompNo,
			@sMainCompNo,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH
	

	IF object_id('tempdb..#sApiAuthTranDtl') IS NOT NULL
		DROP TABLE #sApiAuthTranDtl

	IF object_id('tempdb..#Api_ReturnRowID') IS NOT NULL
		DROP TABLE #Api_ReturnRowID

	IF object_id('tempdb..#Api_ReturnRowID') IS NOT NULL
		DROP TABLE #sApiAuthTranDtl_LastSuccess
		
END





GO
