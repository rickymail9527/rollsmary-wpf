SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [apiSet].[TG_SetRequestID] (
	/*
		exec [apiSet].[TG_SetRequestID]  '','','',0,0
	*/
	@pLicense_Key VARCHAR(100),
	@pXML XML,
	@pMachineName VARCHAR(64),
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	/*
		版面：RollsMary.WebAPI.TG > SetRequestID
	*/
	SET NOCOUNT ON;

	----dbml
	/*
	DECLARE @RtnResult TABLE (
		wRequestID bigint not null,
		wOneTimePasswordword varchar(30)
	);

	SELECT *
	FROM @RtnResult;
	RETURN;
	*/

	DECLARE 
		@sMainCompNo INT = 10,
		@sBeginTranCount INT = 0,
		@sDocHandle INT,
		@sXMLStr XML,
		@sUpdBy BIGINT,
		@sAuthBy BIGINT,
		@sTG_AgentCodeIn VARCHAR(14)

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT,
		@pXML

	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY wGUID
			),
		*
	INTO #sDataSet_TG_SetRequestID
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			wAgentCodeIn VARCHAR(14),
			wAmount INT,
			wCurrCode CHAR(3),
			wCompNo INT,
			wDesc NVARCHAR(200),
			wGUID VARCHAR(30)
			);

	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3)
		,wCName NVARCHAR(30)
		,wEName VARCHAR(30)
		,wFxRate DECIMAL(18,6)
		,wFxRateDivide DECIMAL(18,6)
		,wFxRate_Mth DECIMAL(18,6)
		,wFxRateDivide_Mth DECIMAL(18,6)
		,wToCurrCode VARCHAR(3)
		,wCurrCodeAvailable CHAR(1)
	)

	Create TABLE #Api_ReturnRowID (
	    RowID		BIGINT
	)
	
	declare  @sCurBalLst as TABLE
	(   	
		wAgentCodeIn varchar(14),
		wCurrCode	varchar(3),
		wAmount		numeric(18,4) default(0)
    );

	INSERT INTO #tmpCurrRate        
	SELECT * FROM [dbo].[fnGetCurrList_All]('', 'HKD', '', '')
	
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

			IF (SELECT COUNT(*) FROM #sDataSet_TG_SetRequestID sdstset) > 1
			BEGIN
				SET @pErrCode = '102';
				SET @pErrMsg = N'記錄不能多於一條';
				RAISERROR (@pErrMsg, 16, 1);     
			END

			-- Checking Bal	with Current Transaction 
			declare @sCurTranAmountHKD numeric(18, 4), @sCurBalHKD numeric(18, 4)
			declare @sAgentCodeIn varchar(14)		
			declare @sReferGuid varchar(30)

			Select @sAgentCodeIn=wAgentCodeIn from #sDataSet_TG_SetRequestID

			IF (not exists (SELECT RowID FROM mAgent with (nolock) where wAgentCodeIn=@sAgentCodeIn and wStatus='A' ))
			BEGIN
				SET @pErrCode = '3';
				SET @pErrMsg = N'Agent Not Found';
				RAISERROR (@pErrMsg, 16, 1);     
			END

			SELECT 
				 @sCurTranAmountHKD = SUM(ds.wAmount * dr.wFxRate)
			FROM 
				#sDataSet_TG_SetRequestID ds 
			INNER JOIN 
				#tmpCurrRate dr ON ds.wCurrCode = dr.wCurrCode
			

			insert into @sCurBalLst (wAgentCodeIn, wCurrCode, wAmount)
				exec apiGet.TG_GetAgentBal @sAgentCodeIn

			select @sCurBalHKD=wAmount from @sCurBalLst where wCurrCode='HKD'
			
			if (@sCurTranAmountHKD>@sCurBalHKD)
			begin
				SET @pErrCode = '103';
				SET @pErrMsg = CONCAT(N'現時餘額:HKD' , FORMAT(@sCurBalHKD, '#,##0'),  N', 不足以扣減 交易:HKD' ,FORMAT(@sCurTranAmountHKD,'#,##0'))
				RAISERROR (@pErrMsg, 16, 1); 
			end

			IF (SELECT COUNT(*) 
				FROM 
					#sDataSet_TG_SetRequestID ds
				inner join 
					dbo.eApiAuthTran auth on auth.wGuid=ds.wGuid
				where
					auth.wType='API_TG' 
			   ) > 1
			BEGIN
				SET @pErrCode = '104';
				Select Top 1 @sReferGuid= wGuid from #sDataSet_TG_SetRequestID 
				SET @pErrMsg = CONCAT(N'對方GUID已存在:', isnull(@sReferGuid,'') );
				RAISERROR (@pErrMsg, 16, 1);     
			END

			-- Create Header
			--------------------------------------------------------------------------------------------------
			
			SET @sXMLStr = (
				SELECT
					RowID = 0
					,wType='TG_API'
					,wAgentCodeIn=ds.wAgentCodeIn
					,wCurDateTime = dbo.fnUTC8Now()				
					,wReferGuid = ds.wGUID
					,wGuid=''
					,wStatus='O'
					,wFailCnt=0
					,wUpdDt=dbo.fnUTC8Now() 				
				FROM
				#sDataSet_TG_SetRequestID AS ds
			FOR
				XML RAW('Record'),
					ROOT('DataSet')
			);

			INSERT INTO #Api_ReturnRowID
			EXEC [spa].[SetApiAuthTran] @sXMLStr, 'I', '', @pErrCode OUTPUT, @pErrMsg OUTPUT;
			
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
					,wProcessID='SetRequestID'
					,wStartDateTime = @sCurDateTime				
					,wDoneDateTime = @sCurDateTime
					,wQueryStr=cast(@pXML as nvarchar(max))
					,wPostData= ''						
					,wResponse=''
					,wStatus='C'
					,wSeqNo=0
					,wUpdDt=@sCurDateTime			
				FROM
					dbo.eApiAuthTran h
				where 
					RowID =@sRtnRowID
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
		
			-- Create One Time Password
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
			set @sCurDateTime=dbo.fnUTC8Now()
							
			SET @sXMLStr = (
				SELECT
					RowID = 0
					,wRefRowID =@sRtnRowID
					,wProcessID='SetOneTimePassword'
					,wStartDateTime = @sCurDateTime				
					,wDoneDateTime = @sCurDateTime
					,wQueryStr=cast((SELECT wRequestID = cast(@sRtnRowID as varchar),
											wOneTimePassword = cast( @sPwd as varchar)
										FOR	XML RAW('Record'), ROOT('DataSet')) as nvarchar(max)
									)
					,wPostData= ''						
					,wResponse=''
					,wStatus='O'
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
			
			--Return
			SELECT @sRtnRowID				  as wRequestID,
				   cast(@sPwd as varchar(30)) as wOneTimePasswordword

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
		
END

GO
