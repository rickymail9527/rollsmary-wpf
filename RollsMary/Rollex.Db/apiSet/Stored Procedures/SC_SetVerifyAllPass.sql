CREATE PROCEDURE [apiSet].[SC_SetVerifyAllPass] (
	@pLicense_Key VARCHAR(100),
	@pType varchar(10),
	@pProcessType varchar(50),	
	@pRequestID	bigint,
	@pOneTimePassword varchar(30),
	@pIVRPassword varchar(64),
	@pMachineName VARCHAR(64),
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	/*
		版面：RollsMary.WebAPI.TG > SetVerifyAllPass
	*/
	SET NOCOUNT ON;

	----dbml	
	
	DECLARE @RtnResult TABLE (
		wRequestID	bigint not null,
		wStatus		varchar(10) not null,
		wStatusMsg	varchar(100) not null,
		wQuery_Src	nvarchar(max) 		
	);
	
	--SELECT *
	--FROM @RtnResult;
	--RETURN;
	

	DECLARE 
		@sMainCompNo INT = 99,
		@sBeginTranCount INT = 0,
		@sDocHandle INT,
		@sDocHandle_QryStr INT,
		@sXMLStr XML,
		@sUpdBy BIGINT,
		@sAuthBy BIGINT,
		@sTG_AgentCodeIn VARCHAR(14),
		@sStatus varchar(10), @sStatusMsg varchar(100),
		@sIsValidOneTimePass varchar(1)='N',
		@sIsValidIVRPass varchar(1)='',
		@sQuery_Src nvarchar(max)='',
		@sIsOverRetryPass varchar(1)='N'

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	--EXEC sp_xml_preparedocument @sDocHandle OUTPUT,
	--	@pXML

	--SELECT wRowNum = ROW_NUMBER() OVER (
	--		ORDER BY wRequestID
	--		),
	--	*
	--INTO #sDataSet_SC_SetVerifyAllPass
	--FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
	--		wRequestID	bigint,
	--		wOneTimePassword varchar(30),
	--		wIVRPassword varchar(64)
	--);

	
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
			ELSE 'Not Support Type' END 


			--Checking------------------------------------------------------------------------------------------------
			IF ISNULL((SELECT COUNT(*) FROM dbo.mSysTable mst WHERE mst.wItemCode = @sLicenseKey AND mst.wValue = @pLicense_Key),0) = 0
			BEGIN
				--SELECT @pLicense_Key
				SELECT COUNT(*) FROM dbo.mSysTable mst WHERE mst.wItemCode = @sLicenseKey AND mst.wValue = @pLicense_Key
				SET @pErrCode = '101';
				SET @pErrMsg = N'License Key Not Found';
				RAISERROR (@pErrMsg, 16, 1);     
			END

			--IF (SELECT COUNT(*) FROM #sDataSet_SC_SetVerifyAllPass sdstset) > 1
			--BEGIN
			--	SET @pErrCode = '102';
			--	SET @pErrMsg = N'記錄不能多於一條';
			--	RAISERROR (@pErrMsg, 16, 1);     
			--END
			--ELSE
			IF isnull(@pOneTimePassword,'')=''
			BEGIN
				SET @pErrCode = '110';
				SET @pErrMsg = N'Missing One Time Password';
				RAISERROR (@pErrMsg, 16, 1);     
			END
			/* No need to verify (OP#7394 Point 2)
			ELSE IF isnull(@pIVRPassword,'')=''
			BEGIN
				SET @pErrCode = '111';
				SET @pErrMsg = N'Missing IVR Password';
				RAISERROR (@pErrMsg, 16, 1);     
			END
			*/
			
			
			
			-- Checking Data			
			declare @sRequestID bigint
			declare @sFailCnt int
		--	declare @sOrgOnePassword varchar(30)			
			declare @sXML xml
			declare @sCurDateTime datetime2(7)
			declare @sIVRPass varchar(64)
			declare @sMaxRetry int			
			declare @sTimeOut int
			
			
			set	@sRequestID= @pRequestID 	
			
			if (not exists (Select RowID from dbo.eApiAuthTranDtl where wRefRowID =@sRequestID) )
			begin
				SET @pErrCode = '112';
				SET @pErrMsg = N'RequestID Not Found';
				RAISERROR (@pErrMsg, 16, 1);   
			end			
			else if (exists (Select RowID from dbo.eApiAuthTranDtl where wRefRowID =@sRequestID and wProcessID='RESPONSE_SUCCESS') )
			begin
				SET @pErrCode = '113';
				SET @pErrMsg = N'Already Checked and Valid before'  --已成功核對完成'
				RAISERROR (@pErrMsg, 16, 1);   
			end	
			else if (not exists (Select RowID from dbo.eApiAuthTran where RowID =@sRequestID and wType=@pType))
			begin
				SET @pErrCode = '128';
				SET @pErrMsg = N'RequestID Not For ' + @pType + ' System API';
				RAISERROR (@pErrMsg, 16, 1);     
			end
				
			-- Load Config
			SELECT @sTimeOut=cast(wValue as int) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'TG_API_ONETIMEPASS_TIMEOUT'
			set @sTimeOut=isnull(@sTimeOut,0)
			
			Select @sMaxRetry=cast(wValue as int) from dbo.mSysTable mst where mst.wItemCode='TG_API_ONETIMEPASS_MAX_RETRY'
			set @sMaxRetry=isnull(@sMaxRetry,0)

			if (Select DATEDIFF(second, wStartDateTime, dbo.fnUTC8Now())
					from 
						dbo.eApiAuthTranDtl 
					where 
						wRefRowID =@sRequestID and wProcessID ='SetOneTimePassord')>@sTimeOut
			begin
				SET @pErrCode = '114';
				SET @pErrMsg = N'Verify Time-Out'		--核對過時
				RAISERROR (@pErrMsg, 16, 1);
			end

			Select @sFailCnt=count(*) from dbo.eApiAuthTranDtl where wRefRowID =@sRequestID and wProcessID ='RESPONSE_FAIL'
			set @sFailCnt=isnull(@sFailCnt,0)

			if @sFailCnt>=@sMaxRetry
			begin
				SET @sIsOverRetryPass='Y'
				SET @pErrCode = '115';
				SET @pErrMsg = N'已超過核對錯誤次數';
				RAISERROR (@pErrMsg, 16, 1);
			end

			-- 連續輸入密碼 超過指定X 次, 會暫時停止交易/密碼核實
			-- Load config
			declare @sMaxPwdContinueFail int
			declare @sPwdContinueFailInTime int 
			declare @sAgentCodeIn varchar(14)
			declare @sIsHoldTran varchar(1)			
			SELECT  @sMaxPwdContinueFail = cast(wValue as int) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SC_API_MAX_PWD_CONTINUE_FAIL'			--超過指定X 次
			SELECT  @sPwdContinueFailInTime = cast(wValue as int) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SC_API_PWD_CONTINUE_FAIL_IN_TIME'	--超過指定時間 y 分鐘 
			
			select @sAgentCodeIn=wAgentCodeIn from dbo.eApiAuthTran where RowID=@pRequestID
						
			set @sCurDateTime= dbo.fnUTC8Now()
			if (exists (
					select Top (@sMaxPwdContinueFail)
						wProcessID
					from 
						dbo.eApiAuthTranDtl d with (nolock)
					inner join 
						dbo.eApiAuthTran h with (nolock) on h.RowID=d.wRefRowID
					where 
						h.wStatus='O'
						and h.wAgentCodeIn=@sAgentCodeIn					
						and d.wProcessID in ('ACCOUNT_LOCK')  
						and DATEDIFF(SECOND,  d.wStartDateTime, @sCurDateTime) < @sPwdContinueFailInTime * 60
					order by 
						wStartDateTime desc
					))
			begin
				set @sIsHoldTran='Y'							
			end
			/*
			else
			begin			
				;with cteFailTran as (
					select Top (@sMaxPwdContinueFail)
						wProcessID
					from 
						dbo.eApiAuthTranDtl d with (nolock)
					inner join 
						dbo.eApiAuthTran h with (nolock) on h.RowID=d.wRefRowID
					where 
						h.wStatus='O'
						and h.wAgentCodeIn=@sAgentCodeIn					
						and d.wProcessID in ('PASSWORD_FAIL', 'PASSWORD_SUCCESS')  
						and DATEDIFF(SECOND,  d.wStartDateTime, @sCurDateTime ) < @sPwdContinueFailInTime * 60
					order by 
						wStartDateTime desc
				 )
				Select @sIsHoldTran =(case when isnull((Select count(*) from cteFailTran where wProcessID='PASSWORD_FAIL'),0)>=@sMaxPwdContinueFail then 
												'Y'
											else
												'N' end)
			end
			*/

			if @sIsHoldTran='Y'
			begin				
				SET @pErrCode = '200';
				SET @pErrMsg = N'Account Suspended Due to over password verification failed times within time period';
				RAISERROR (@pErrMsg, 16, 1);
			end								 
			----------------------------------------------------------------------------------------------------------------------------------------------------------------


			-- Get Org. One Time Password
			-----------------------------------------------------------------------------------------------
			--Select @sOrgOnePassword =wOneTimePassword 
			--from 
			--	dbo.eApiAuthTran 
			--where 
			--	RowID =@sRequestID and wType =@pType

		


			SET @sCurDateTime=dbo.fnUTC8Now()							
			SET @sXMLStr = (
				SELECT
					RowID = 0
					,wRefRowID =@sRequestID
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


			--------------------------------------------------
			if not exists (Select * 
							from 
								dbo.eApiAuthTran q 
							where 
								q.RowID =@pRequestID and q.wOneTimePassword=@pOneTimePassword							
						)
			begin	

				SET @sCurDateTime=dbo.fnUTC8Now()							
				SET @sXMLStr = (
					SELECT
						RowID = 0
						,wRefRowID =@sRequestID
						,wProcessID='RESPONSE_FAIL'
						,wStartDateTime = @sCurDateTime										
						,wQueryStr=''															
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
		
				-- Update Header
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
						,wStatus						
						,wFailCnt=@sFailCnt+1
						,wSysFailCnt
						,wResetOTPCnt
					from 
						dbo.eApiAuthTran h with (nolock)
					where 
						h.RowID =@sRequestID				
				FOR
					XML RAW('Record'),
						ROOT('DataSet')
				);
		
				INSERT INTO #Api_ReturnRowID
				EXEC [spa].[SetApiAuthTran] @sXMLStr, 'U', @sMainCompNo, '', @pErrCode OUTPUT, @pErrMsg OUTPUT;
			
				IF (@pErrCode != 0)
				BEGIN
					RAISERROR (@pErrMsg, 16, 1);     
				END
				
				Select @sFailCnt=count(*) from dbo.eApiAuthTranDtl where wRefRowID =@sRequestID and wProcessID ='RESPONSE_FAIL'
				set @sFailCnt=isnull(@sFailCnt,0)

				if @sFailCnt>=@sMaxRetry
				begin
					Set @sIsOverRetryPass ='Y'			
				end				
					
			end
			else
			begin						
				set @sIsValidOneTimePass='Y'		
			end


			-- Checking IVR
			Select @sIVRPass =@pIVRPassword

			/*
			if (exists (Select au.RowID
						from 
							dbo.mAgent ag with (nolock) 
						inner join 
							dbo.eApiAuthTran au on au.wAgentCodeIn_Auth=ag.wAgentCodeIn
						where 
							au.RowID =@sRequestID
							and ag.wIVRPwd =@sIVRPass 
							)
				)
			begin
				set @sIsValidIVRPass='Y'
			end
			else
				set @sIsValidIVRPass='N'

			*/
			-- Assume Y  ===> No need to verify (OP#7394 Point 2)
			set @sIsValidIVRPass='Y'


			if (@sIsValidIVRPass='Y'  and @sIsValidOneTimePass='Y')
			begin			
				
				SET @sCurDateTime=dbo.fnUTC8Now()							
				SET @sXMLStr = (
					SELECT
						RowID = 0
						,wRefRowID =@sRequestID
						,wProcessID='PASSWORD_SUCCESS'
						,wStartDateTime = @sCurDateTime										
						,wQueryStr=cast((SELECT wRequestID=@pRequestID,
												wOneTimePassword=@pOneTimePassword,
												wIVRPassword=@pIVRPassword										
											FOR	XML RAW('Record'), ROOT('DataSet')) as nvarchar(max)
										)						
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

				set @sStatus='OK'
				set @sStatusMsg='All Passwords Success'
				Select Top 1 
						@sQuery_Src = wQueryStr 
					from 
						dbo.eApiAuthTranDtl with (nolock) 
					where 
						wRefRowID=@sRequestID and wProcessID='REQUEST'
			end
			else
			begin
				-- keep log for 
				SET @sCurDateTime=dbo.fnUTC8Now()							
				SET @sXMLStr = (
					SELECT
						RowID = 0
						,wRefRowID =@sRequestID
						,wProcessID='PASSWORD_FAIL'
						,wStartDateTime = @sCurDateTime										
						,wQueryStr=cast((SELECT wRequestID=@pRequestID,
												wOneTimePassword=@pOneTimePassword,
												wIVRPassword=@pIVRPassword										
											FOR	XML RAW('Record'), ROOT('DataSet')) as nvarchar(max)
										)						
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

				SET @sCurDateTime=dbo.fnUTC8Now()
				;with cteFailTran as (
					select Top (@sMaxPwdContinueFail)
						wProcessID
					from 
						dbo.eApiAuthTranDtl d with (nolock)
					inner join 
						dbo.eApiAuthTran h with (nolock) on h.RowID=d.wRefRowID
					where 
						h.wStatus='O'
						and h.wAgentCodeIn=@sAgentCodeIn					
						and d.wProcessID in ('PASSWORD_FAIL', 'PASSWORD_SUCCESS')  
						and DATEDIFF(SECOND,  d.wStartDateTime, @sCurDateTime ) < @sPwdContinueFailInTime * 60
					order by 
						wStartDateTime desc
				 )
				Select @sIsHoldTran =(case when isnull((Select count(*) from cteFailTran where wProcessID='PASSWORD_FAIL'),0)>=@sMaxPwdContinueFail then 
												'Y'
											else
												'N' end)

				IF @sIsHoldTran='Y'
				BEGIN
					SET @sXMLStr = (
						SELECT
							RowID = 0
							,wRefRowID =@sRequestID
							,wProcessID='ACCOUNT_LOCK'
							,wStartDateTime = @sCurDateTime										
							,wQueryStr=''					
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
				END



				set @sStatus='FAIL'
				if ( @sIsValidIVRPass='N'  and @sIsValidOneTimePass='N' and @sIsOverRetryPass='N')
				begin
					SET @pErrCode = '121';
					SET @pErrMsg = N'IVR and One Time Password Fail';
				end
				else if ( @sIsValidIVRPass='N'  and @sIsValidOneTimePass='N' and @sIsOverRetryPass='Y')
				begin
					SET @pErrCode = '122';
					SET @pErrMsg = N'IVR, One Time Password Fail and Over Retry Limit';
				end
				else if @sIsValidIVRPass='N'
				begin
					SET @pErrCode = '123';
					SET @pErrMsg = N'IVR Password Fail';					
				end
				else if (@sIsOverRetryPass='Y')
				begin
					SET @pErrCode = '124';
					SET @pErrMsg = N'One Time Password Fail and Over Retry Limit';
				end
				else 
				begin
					SET @pErrCode = '125';
					SET @pErrMsg = N'One Time Password Fail';
				end
				set @sStatusMsg =@pErrMsg
			end


			--Return

			SELECT	
					@sRequestID as wRequestID,					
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

	--EXEC sp_xml_removedocument @sDocHandle

	IF object_id('tempdb..#sDataSet_TG_SetRequestID') IS NOT NULL
		DROP TABLE #sDataSet_TG_SetRequestID

	IF object_id('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate		

	IF object_id('tempdb..#Api_ReturnRowID') IS NOT NULL
		DROP TABLE #Api_ReturnRowID

	IF object_id('tempdb..#sDataSet_SC_SetVerifyAllPass') IS NOT NULL
		DROP TABLE #sDataSet_SC_SetVerifyAllPass

	IF object_id('tempdb..#sDataSet_QryStr') IS NOT NULL
		DROP TABLE #sDataSet_QryStr

END