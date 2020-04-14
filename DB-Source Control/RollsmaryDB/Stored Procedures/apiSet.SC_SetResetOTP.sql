SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [apiSet].[SC_SetResetOTP] (
	/*
		exec [apiSet].[SC_SetResetOTP] '', '', 123213, '', 0, ''
	*/
	@pLicense_Key VARCHAR(100),
	@pType varchar(10),
	@pRequestID bigint,
	@pMachineName VARCHAR(64),
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	/*
		版面：RollsMary.WebAPI.SC > SC_SetResetOTP
	*/
	SET NOCOUNT ON;
	
	DECLARE @RtnResult TABLE 
	(		
		wRequestID bigint not null,
		wAgentCodeIn varchar(14),
		wDial_Code varchar(10),
		wTel varchar(200),
		wOneTimePassword varchar(30)
	);
	------dbml
	
	--SELECT * FROM @RtnResult;
	--RETURN;
	

	DECLARE 
		@sMainCompNo INT = 99,
		@sBeginTranCount INT = 0,	
		@sXMLStr XML,
		@sUpdBy BIGINT,
		@sAuthBy BIGINT,
		@sTG_AgentCodeIn VARCHAR(14)

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';


	Create TABLE #Api_ReturnRowID (
	    RowID		BIGINT
	)
	
	declare  @sCurBalLst as TABLE
	(   	
		wAgentCodeIn varchar(14),
		wCurrCode	varchar(3),
		wAmount		numeric(18,4) default(0)
    );

	
	BEGIN TRY

			DECLARE @sLicenseKey VARCHAR(50)

			SET @sLicenseKey = 
			CASE WHEN @pType = 'TG' THEN 'TG_API_LICENSE_KEY'
			WHEN @pType = 'SUN' THEN 'SUN_API_LICENSE_KEY'
			WHEN @pType = 'SUNTRIP' THEN 'SUNTRIP_API_LICENSE_KEY'
			ELSE 'Not Support Type' END 



			--Checking------------------------------------------------------------------------------------------------

			-- 連續輸入密碼 超過指定X 次, 會暫時停止交易/密碼核實
			-- Load config
			declare @sMaxPwdContinueFail int
			declare @sPwdContinueFailInTime int 
			declare @sAgentCodeIn varchar(14)
			declare @sIsHoldTran varchar(1)
			SELECT  @sMaxPwdContinueFail = cast(wValue as int) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SC_API_MAX_PWD_CONTINUE_FAIL'			--超過指定X 次
			SELECT  @sPwdContinueFailInTime = cast(wValue as int) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SC_API_PWD_CONTINUE_FAIL_IN_TIME'	--超過指定時間 y 分鐘 
			
			select @sAgentCodeIn=wAgentCodeIn from dbo.eApiAuthTran with (nolock) where RowID=@pRequestID
						
			declare @sGetCurDateTime datetime2(7)= dbo.fnUTC8Now()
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
						and DATEDIFF(SECOND,  d.wStartDateTime, @sGetCurDateTime) < @sPwdContinueFailInTime * 60
					order by 
						wStartDateTime desc
					))
			begin
				set @sIsHoldTran='Y'							
			end

			if @sIsHoldTran='Y'
			begin				
				SET @pErrCode = '10018001';
				SET @pErrMsg = N'Account Suspended Due to over password verification failed times within time period';
				RAISERROR (@pErrMsg, 16, 1);
			end								 
			----------------------------------------------------------------------------------------------------------------------------------------------------------------

			-- Checking Others Case

			IF (SELECT COUNT(*) FROM dbo.mSysTable mst WHERE mst.wItemCode = @sLicenseKey AND mst.wValue = @pLicense_Key) = 0
			BEGIN
				SET @pErrCode = '10018002';
				SET @pErrMsg = N'License Key Not Found';
				RAISERROR (@pErrMsg, 16, 1);     
			END
			ELSE IF Not EXISTS (SELECT * FROM dbo.eApiAuthTran apiauth with (nolock) WHERE apiauth.RowID = @pRequestID and wType=@pType)
			BEGIN				
				SET @pErrCode = '10018003';
				SET @pErrMsg = N'RequestID Not Found';
				RAISERROR (@pErrMsg, 16, 1);     
			END
			ELSE IF EXISTS (SELECT * FROM dbo.eApiAuthTran apiauth with (nolock) WHERE apiauth.RowID = @pRequestID and wStatus='C' and wType=@pType)
			BEGIN				
				SET @pErrCode = '10018004';
				SET @pErrMsg = N'RequestID Closed';
				RAISERROR (@pErrMsg, 16, 1);     
			END
			
			-- Check Request Time-Out Limit
			-------------------------------------------------------
			--declare @sTimeInterval int
			--declare @sTimeOut int
			--declare @sSkipCheck as varchar(1)
			
			--Select 
			--	@sTimeOut=cast(wValue as int) 
			--from 
			--	dbo.mSysTable with (nolock) 
			--where 
			--	wItemCode='TG_API_ONETIMEPASS_TIMEOUT'
				
			--SELECT 
			--	@sTimeInterval = DATEDIFF(SECOND,  wCurDateTime, SYSDATETIME())
			--FROM 
			--	dbo.eApiAuthTran apiauth with (nolock) 
			--WHERE 
			--	apiauth.RowID = @pRequestID and wStatus='O'

			--if @sTimeInterval>@sTimeOut 
			--begin				
			--	SET @pErrCode = '10018005';
			--	SET @pErrMsg = N'Verify Time-Out';
			--	RAISERROR (@pErrMsg, 16, 1);
			--end
			--------------------------------------------------
			declare @sMaxRetry int
			declare @sCurRetry int
			select @sMaxRetry =cast(wValue as int) from dbo.mSysTable with (nolock) where wItemCode='SC_API_ONETIMEPASS_RESET_MAX_RETRY'
			Select Top 1 @sCurRetry= isnull(wResetOTPCnt,0) from dbo.eApiAuthTran with (nolock) where RowID =@pRequestID
			if @sMaxRetry <=@sCurRetry
			begin
				SET @pErrCode = '10018006';
				SET @pErrMsg = N'Over Reset times - One Time Password';
				RAISERROR (@pErrMsg, 16, 1);
			end
			-----------------------------------
			-- Get Request ID's Info
			declare @sDial_Code varchar(10), @sTel varchar(200)
			declare @sDocHandle	INT
			declare @sQueryStr nvarchar(max)
			declare @sKeyField varchar(100)			
			
			select Top 1 @sQueryStr=wQueryStr from dbo.eApiAuthTranDtl with (nolock) 
				where wRefRowID =@pRequestID and wProcessID ='REQUEST'
			
			-- Dial Code
			set @sKeyField ='"dial_code":"'			
			if CHARINDEX(@sKeyField, @sQueryStr)>0
			begin		
				set @sDial_Code= SUBSTRING(@sQueryStr
											,CHARINDEX(@sKeyField, @sQueryStr) + LEN(@sKeyField)
											,CHARINDEX('"', @sQueryStr, CHARINDEX(@sKeyField, @sQueryStr) 
												+ LEN(@sKeyField)) - CHARINDEX(@sKeyField, @sQueryStr) - LEN(@sKeyField) 
										  )
			end

			-- Telephone
			set @sKeyField ='"tel":"'
			if CHARINDEX(@sKeyField, @sQueryStr)>0
			begin			
				set @sTel= SUBSTRING(@sQueryStr
											,CHARINDEX(@sKeyField, @sQueryStr) + LEN(@sKeyField)
											,CHARINDEX('"', @sQueryStr, CHARINDEX(@sKeyField, @sQueryStr) 
												+ LEN(@sKeyField)) - CHARINDEX(@sKeyField, @sQueryStr) - LEN(@sKeyField) 
										  )
			end
		

			-- Generate New One Time Password
			declare @sPwd varchar(30)
			
			--Random Number (100000 to 999999)
			----------------------------------------------------------------------------------------
			DECLARE @Random INT;			
			DECLARE @sMinNo INT
			DECLARE @sMaxNo INT;			
			SET @sMinNo = 100000 ---- The lowest random number
			SET @sMaxNo = 999999 ---- The highest random number	

ReGen:			
			SELECT @Random = ROUND(((@sMaxNo - @sMinNo -1) * RAND() + @sMinNo), 0)
			--------------------------------------------------------------------------

			set @sPwd = cast(@Random as varchar)
			
			-- Checking Repeated Password
			if exists (Select * from dbo.eApiAuthTran with (nolock) where RowID=@pRequestID and wOneTimePassword=@sPwd) 
			begin			
				goto ReGen
			end


			-- Try to make the transaction scope as small as possible to reduce locking
			IF @sBeginTranCount = 0
			BEGIN
				BEGIN TRAN
			END
						
			-----------------------------------------------------------------------------------------------------

			-- Reset OTP - Tran Detail
			---------------------------------------------------------------------------------------------------------------------
			declare @sRtnRowID bigint			
			Select Top 1 @sRtnRowID=RowID from #Api_ReturnRowID							
			SET @sXMLStr = (
				SELECT
					RowID = 0
					,wRefRowID =@pRequestID
					,wProcessID='RESET_OTP'
					,wStartDateTime = dbo.fnUTC8Now()								
					,wQueryStr=cast((Select wOneTimePassword=@sPwd FOR XML RAW('Record'), ROOT('DataSet')) as varchar(max))
				FROM
					dbo.eApiAuthTran h
				where 
					RowID =@pRequestID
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
		

			-- Update Header's OneTimePassword and wResetOTPCnt
			--------------------------------------------------------------------------------------------------
			SET @sXMLStr = (
				SELECT
					RowID 
					,wType
					,wProcessType
					,wAgentCodeIn
					,wAgentCodeIn_Auth
					,wCurDateTime = dbo.fnUTC8Now()
					,wReferGuid
					,wGuid
					,wOneTimePassword=@sPwd
					,wStatus='O'
					,wFailCnt
					,wIVRFailCnt
					,wSysFailCnt
					,wResetOTPCnt=isnull(wResetOTPCnt, 0) + 1
				From 
					dbo.eApiAuthTran with (nolock)
				where 
					RowID=@pRequestID									
			FOR
				XML RAW('Record'),
					ROOT('DataSet')
			);

		
			INSERT INTO #Api_ReturnRowID
				EXEC [spa].[SetApiAuthTran] @sXMLStr, 'U', @sMainCompNo,  '', @pErrCode OUTPUT, @pErrMsg OUTPUT;
			
			--Update Requset Datetime
			UPDATE eaatd SET eaatd.wStartDateTime = dbo.fnUTC8Now()
			FROM dbo.eApiAuthTranDtl eaatd WHERE eaatd.wRefRowID = @pRequestID AND eaatd.wProcessID = 'REQUEST'

			IF (@pErrCode != 0)
			BEGIN
				RAISERROR (@pErrMsg, 16, 1);     
			END		
		
		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END

		--Return
		SELECT 
			wRequestID=@pRequestID,
			wAgentCodeIn,				
			wDial_Code=@sDial_Code,
			wTel=@sTel,
			wOneTimePassword=cast(@sPwd as varchar(30))
		from 
			dbo.eApiAuthTran with (nolock)
		where
			RowID=@pRequestID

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
		Select * from @RtnResult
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
