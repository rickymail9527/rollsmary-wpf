SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[TG_SetVerifyAllPass] (
	@pLicense_Key VARCHAR(100),
	@pXML XML,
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
	/*
	DECLARE @RtnResult TABLE (
		wRequestID	bigint not null,
		wStatus		varchar(10) not null,
		wStatusMsg	varchar(100) not null,
		wQuery_Src	nvarchar(max) 		
	);

	SELECT *
	FROM @RtnResult;
	RETURN;
	*/

	DECLARE 
		@sMainCompNo INT = 10,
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

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT,
		@pXML

	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY wRequestID
			),
		*
	INTO #sDataSet_TG_SetVerifyAllPass
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			wRequestID	bigint,
			wOneTimePassword varchar(30),
			wIVRPassword varchar(64)
	);

	
	Create TABLE #Api_ReturnRowID (
	    RowID		BIGINT
	)
	
	
	BEGIN TRY
		
		-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END

			--Checking------------------------------------------------------------------------------------------------
			IF (SELECT COUNT(*) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'TG_API_LICENSE_KEY' AND mst.wValue = @pLicense_Key) = 0
			BEGIN
				SELECT @pLicense_Key
				SELECT COUNT(*) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'TG_API_LICENSE_KEY' AND mst.wValue = @pLicense_Key
				SET @pErrCode = '101';
				SET @pErrMsg = N'License Key Not Found';
				RAISERROR (@pErrMsg, 16, 1);     
			END

			IF (SELECT COUNT(*) FROM #sDataSet_TG_SetVerifyAllPass sdstset) > 1
			BEGIN
				SET @pErrCode = '102';
				SET @pErrMsg = N'記錄不能多於一條';
				RAISERROR (@pErrMsg, 16, 1);     
			END
			ELSE IF (SELECT COUNT(*) FROM #sDataSet_TG_SetVerifyAllPass where isnull(wOneTimePassword,'')='') > 0
			BEGIN
				SET @pErrCode = '110';
				SET @pErrMsg = N'Missing One Time Password';
				RAISERROR (@pErrMsg, 16, 1);     
			END
			ELSE IF (SELECT COUNT(*) FROM #sDataSet_TG_SetVerifyAllPass where isnull(wIVRPassword,'')='') > 0
			BEGIN
				SET @pErrCode = '111';
				SET @pErrMsg = N'Missing IVR Password';
				RAISERROR (@pErrMsg, 16, 1);     
			END

			
			
			-- Checking Data			
			declare @sRequestID bigint
			declare @sFailCnt int
			declare @sOrgOnePassword varchar(30)			
			declare @sXML xml
			declare @sCurDateTime datetime2(7)
			declare @sIVRPass varchar(64)
			declare @sMaxRetry int			
			declare @sTimeOut int
			
			Select 
				@sRequestID= wRequestID 	
			from 
				#sDataSet_TG_SetVerifyAllPass

			if (not exists (Select RowID from dbo.eApiAuthTranDtl where wRefRowID =@sRequestID) )
			begin
				SET @pErrCode = '112';
				SET @pErrMsg = N'RequestID Not Found';
				RAISERROR (@pErrMsg, 16, 1);   
			end			
			else if (exists (Select RowID from dbo.eApiAuthTranDtl where wRefRowID =@sRequestID and wProcessID='PassChecked') )
			begin
				SET @pErrCode = '113';
				SET @pErrMsg = N'Already Checked and Valid before'  --早已被核對完成'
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

			Select @sFailCnt=count(*) from dbo.eApiAuthTranDtl where wRefRowID =@sRequestID and wProcessID ='FailPassword'
			set @sFailCnt=isnull(@sFailCnt,0)

			if @sFailCnt>=@sMaxRetry
			begin
				SET @sIsOverRetryPass='Y'
				SET @pErrCode = '115';
				SET @pErrMsg = N'已超過核對錯誤次數';
				RAISERROR (@pErrMsg, 16, 1);
			end

			-- Get Org. One Time Password
			---------------------------------------------------------------------------------------------
			Select @sXML =cast(wQueryStr as xml) from dbo.eApiAuthTranDtl where wRefRowID =@sRequestID and wProcessID ='SetOneTimePassword'

			EXEC sp_xml_preparedocument @sDocHandle_QryStr OUTPUT, @sXML

			SELECT * INTO #sDataSet_QryStr FROM OPENXML(@sDocHandle_QryStr, 'DataSet/Record', 1) WITH (wRequestID bigint, wOneTimePassword varchar(30)  );

			EXEC sp_xml_removedocument @sDocHandle_QryStr


			--------------------------------------------------
			if not exists (Select * 
							from 
								#sDataSet_QryStr q 
							inner join 
								#sDataSet_TG_SetVerifyAllPass p on q.wRequestID=p.wRequestID and p.wOneTimePassword=q.wOneTimePassword
						)
			begin	

				SET @sCurDateTime=dbo.fnUTC8Now()							
				SET @sXMLStr = (
					SELECT
						RowID = 0
						,wRefRowID =@sRequestID
						,wProcessID='FailPassword'
						,wStartDateTime = @sCurDateTime				
						,wDoneDateTime = @sCurDateTime
						,wQueryStr=cast((SELECT wRequestID,
												wOneTimePassword,
												wIVRPassword
											FROM 
												#sDataSet_TG_SetVerifyAllPass
											FOR	XML RAW('Record'), ROOT('DataSet')) as nvarchar(max)
										)
						,wPostData= ''						
						,wResponse=''
						,wStatus='O'
						,wSeqNo=@sFailCnt+1
						,wUpdDt=@sCurDateTime							
					FOR
						XML RAW('Record'),
							ROOT('DataSet')
				);

				INSERT INTO #Api_ReturnRowID
				EXEC [spa].[SetApiAuthTranDtl] @sXMLStr, 'I', '', @pErrCode OUTPUT, @pErrMsg OUTPUT;
			
				IF (@pErrCode != 0)
				BEGIN
					RAISERROR (@pErrMsg, 16, 1);     
				END		
		
				-- Update Header
				SET @sXMLStr = (
					SELECT
						RowID 
						,wType
						,wAgentCodeIn
						,wCurDateTime
						,wReferGuid
						,wGuid
						,wStatus						
						,wFailCnt=@sFailCnt+1
						,wUpdDt=@sCurDateTime
					from 
						dbo.eApiAuthTran h with (nolock)
					where 
						h.RowID =@sRequestID				
				FOR
					XML RAW('Record'),
						ROOT('DataSet')
				);
		
				INSERT INTO #Api_ReturnRowID
				EXEC [spa].[SetApiAuthTran] @sXMLStr, 'U', '', @pErrCode OUTPUT, @pErrMsg OUTPUT;
			
				IF (@pErrCode != 0)
				BEGIN
					RAISERROR (@pErrMsg, 16, 1);     
				END
				
				Select @sFailCnt=count(*) from dbo.eApiAuthTranDtl where wRefRowID =@sRequestID and wProcessID ='FailPassword'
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
			Select @sIVRPass =isnull(wIVRPassword,'') from #sDataSet_TG_SetVerifyAllPass

			if (exists (Select au.RowID
						from 
							dbo.mAgent ag with (nolock) 
						inner join 
							dbo.eApiAuthTran au on au.wAgentCodeIn=ag.wAgentCodeIn
						where 
							au.RowID =@sRequestID
							and ag.wIVRPwd =@sIVRPass 
							)
				)
			begin
				set @sIsValidIVRPass='Y'
				SET @sCurDateTime=dbo.fnUTC8Now()							
				SET @sXMLStr = (
					SELECT
						RowID = 0
						,wRefRowID =@sRequestID
						,wProcessID='PassChecked'
						,wStartDateTime = @sCurDateTime				
						,wDoneDateTime = @sCurDateTime
						,wQueryStr=cast((SELECT wRequestID,
												wOneTimePassword,
												wIVRPassword
											FROM 
												#sDataSet_TG_SetVerifyAllPass
											FOR	XML RAW('Record'), ROOT('DataSet')) as nvarchar(max)
										)
						,wPostData= ''						
						,wResponse=''
						,wStatus='C'
						,wSeqNo=0
						,wUpdDt=@sCurDateTime							
					FOR
						XML RAW('Record'),
							ROOT('DataSet')
				);

				INSERT INTO #Api_ReturnRowID
				EXEC [spa].[SetApiAuthTranDtl] @sXMLStr, 'I', '', @pErrCode OUTPUT, @pErrMsg OUTPUT;

				IF (@pErrCode != 0)
				BEGIN
					RAISERROR (@pErrMsg, 16, 1);     
				END	



			end
			else
				set @sIsValidIVRPass='N'


			if (@sIsValidIVRPass='Y'  and @sIsValidOneTimePass='Y')
			begin			
				set @sStatus='OK'
				set @sStatusMsg='All Passwords Success'
				Select Top 1 
						@sQuery_Src = wQueryStr 
					from 
						dbo.eApiAuthTranDtl with (nolock) 
					where 
						wRefRowID=@sRequestID and wProcessID='SetRequestID'
			end
			else
			begin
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

	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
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

	EXEC sp_xml_removedocument @sDocHandle

	IF object_id('tempdb..#sDataSet_TG_SetRequestID') IS NOT NULL
		DROP TABLE #sDataSet_TG_SetRequestID

	IF object_id('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate		

	IF object_id('tempdb..#Api_ReturnRowID') IS NOT NULL
		DROP TABLE #Api_ReturnRowID

	IF object_id('tempdb..#sDataSet_TG_SetVerifyAllPass') IS NOT NULL
		DROP TABLE #sDataSet_TG_SetVerifyAllPass

	IF object_id('tempdb..#sDataSet_QryStr') IS NOT NULL
		DROP TABLE #sDataSet_QryStr

END

GO
