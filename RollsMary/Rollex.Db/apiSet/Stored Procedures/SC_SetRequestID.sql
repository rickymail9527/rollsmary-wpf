

CREATE PROCEDURE [apiSet].[SC_SetRequestID] (
	/*
		exec [apiSet].[SC_SetRequestID]  '','','','','','','', 0, ''
	*/
	@pLicense_Key VARCHAR(100),
	@pType varchar(10),
	@pProcessType varchar(50),
	@pAgentCodeIn varchar(14),
	@pAgentCodeIn_Auth varchar(14),
	@pReferGuid varchar(30),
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
	/*
	DECLARE @RtnResult TABLE (
		wRequestID bigint not null,
		wOneTimePassword varchar(30)
	);

	SELECT *
	FROM @RtnResult;
	RETURN;
	*/

	DECLARE 
		@sMainCompNo INT = 99,
		@sBeginTranCount INT = 0,
	--	@sDocHandle INT,
		@sXMLStr XML,
		@sUpdBy BIGINT,
		@sAuthBy BIGINT,
		@sTG_AgentCodeIn VARCHAR(14)

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	
	--EXEC sp_xml_preparedocument @sDocHandle OUTPUT,
	--	@pXML


	--SELECT wRowNum = ROW_NUMBER() OVER (
	--		ORDER BY wGUID
	--		),
	--	*
	--INTO #sDataSet_SC_SetRequestID
	--FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
	--		wAgentCodeIn VARCHAR(14),				
	--		--wAmount INT,
	--		--wCurrCode CHAR(3),
	--		--wCompNo INT,
	--		--wDesc NVARCHAR(200),
	--		wGUID VARCHAR(30)
	--		);
	

	--CREATE TABLE #tmpCurrRate
	--(
	--	wCurrCode VARCHAR(3)
	--	,wCName NVARCHAR(30)
	--	,wEName VARCHAR(30)
	--	,wFxRate DECIMAL(18,6)
	--	,wFxRateDivide DECIMAL(18,6)
	--	,wFxRate_Mth DECIMAL(18,6)
	--	,wFxRateDivide_Mth DECIMAL(18,6)
	--	,wToCurrCode VARCHAR(3)
	--	,wCurrCodeAvailable CHAR(1)
	--)

	Create TABLE #Api_ReturnRowID (
	    RowID		BIGINT
	)
	
	declare  @sCurBalLst as TABLE
	(   	
		wAgentCodeIn varchar(14),
		wCurrCode	varchar(3),
		wAmount		numeric(18,4) default(0)
    );

	--INSERT INTO #tmpCurrRate        
	--SELECT * FROM [dbo].[fnGetCurrList_All]('', 'HKD', '', '')
	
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
			IF (SELECT COUNT(*) FROM dbo.mSysTable mst WHERE mst.wItemCode = @sLicenseKey AND mst.wValue = @pLicense_Key) = 0
			BEGIN
				SELECT @pLicense_Key
				SELECT COUNT(*) FROM dbo.mSysTable mst WHERE mst.wItemCode = @sLicenseKey AND mst.wValue = @pLicense_Key
				SET @pErrCode = '101';
				SET @pErrMsg = N'License Key Not Found';
				RAISERROR (@pErrMsg, 16, 1);     
			END

			--IF (SELECT COUNT(*) FROM #sDataSet_SC_SetRequestID sdstset) > 1
			--BEGIN
			--	SET @pErrCode = '102';
			--	SET @pErrMsg = N'記錄不能多於一條';
			--	RAISERROR (@pErrMsg, 16, 1);     
			--END

			-- Checking Bal	with Current Transaction 
			declare @sCurTranAmountHKD numeric(18, 4), @sCurBalHKD numeric(18, 4)
			declare @sAgentCodeIn varchar(14)		
			declare @sReferGuid varchar(30)

			Select @sAgentCodeIn=@pAgentCodeIn

			IF (not exists (SELECT RowID FROM mAgent with (nolock) where wAgentCodeIn=@sAgentCodeIn and wStatus='A' and wType='AGENT'))
			BEGIN
				SET @pErrCode = '3';
				SET @pErrMsg = N'Agent Not Found';
				RAISERROR (@pErrMsg, 16, 1);     
			END
			ELSE IF ((not exists (SELECT RowID FROM mAgent with (nolock) where wAgentCodeIn=@pAgentCodeIn_Auth and wStatus='A' and wType='AUTH') OR ISNULL(@pAgentCodeIn_Auth,'')='' ) and @pType!='TG') -- TG 唔用 OP#7394 
			BEGIN
				SET @pErrCode = '12';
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
										and ag.wType='AGENT' and ag.wStatus='A'
										and auth.wAgentCodeIn=@pAgentCodeIn_Auth 
										and auth.wType='AUTH' and auth.wStatus='A')
								and @pProcessType!='SETIVR')  and @pType!='TG') -- TG 唔用 OP#7394
			BEGIN
				SET @pErrCode = '13';
				SET @pErrMsg = N'No relation between Agent and Authorizer';
				RAISERROR (@pErrMsg, 16, 1);     
			END					
			ELSE IF (exists (SELECT RowID FROM dbo.eApiAuthTran auth where auth.wType=@pType and auth.wReferGuid=@pReferGuid))
			BEGIN
				SET @pErrCode = '104';
				SET @pErrMsg = CONCAT(N'對方GUID已存在:', isnull(@pReferGuid,'') );
				RAISERROR (@pErrMsg, 16, 1);     
			END

			-- 連續輸入密碼 超過指定X 次, 會暫時停止交易/密碼核實
			-- Load config
			declare @sMaxPwdContinueFail int
			declare @sPwdContinueFailInTime int 
		
			declare @sIsHoldTran varchar(1)
			SELECT  @sMaxPwdContinueFail = cast(wValue as int) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SC_API_MAX_PWD_CONTINUE_FAIL'			--超過指定X 次
			SELECT  @sPwdContinueFailInTime = cast(wValue as int) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SC_API_PWD_CONTINUE_FAIL_IN_TIME'	--超過指定時間 y 分鐘 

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
				SET @pErrCode = '200';
				SET @pErrMsg = N'Account Suspended Due to over password verification failed times within time period';
				RAISERROR (@pErrMsg, 16, 1);
			end		

			
						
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
					,wSysFailCnt=0
					,wResetOTPCnt=0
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

		-- Write Log
		EXEC spa.WriteErrorLog @sMainCompNo,
			@sMainCompNo,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH

	--EXEC sp_xml_removedocument @sDocHandle


	IF object_id('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate		

	IF object_id('tempdb..#Api_ReturnRowID') IS NOT NULL
		DROP TABLE #Api_ReturnRowID
		
END