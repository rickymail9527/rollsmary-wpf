
CREATE PROCEDURE [apiSet].[SUN_SetIVR] (
	@pLicense_Key VARCHAR(100),
	@pXML XML,
	@pRequestID bigint=0,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(1000) OUTPUT
	)
AS
BEGIN
	/*
		版面：RollsMary.WebAPI.SUN > SetIVR
	*/
	SET NOCOUNT ON;

	----dbml	
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)

	--SELECT *
	--FROM @sReturnRowID;
	--RETURN;

	Create TABLE #ReturnRowID (
	    RowID		BIGINT
	)

	DECLARE 
		@sMainCompNo INT = 10,
		@sBeginTranCount INT = 0,
		@sXMLStr XML,
		@sDocHandle INT

	DECLARE
		@sGuid VARCHAR(30) = dbo.fnGetGuid(@sMainCompNo, 'SUN')

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT,@pXML
		
	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY wAgentCodeIn
			),
		*
	INTO #sDataSet_SUN_SetIVR
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			wAgentCodeIn VARCHAR(14),
			wIVR_Old VARCHAR(64),
			wIVR_New VARCHAR(64),
			wIVR_Confirm VARCHAR(64)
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
			IF (SELECT COUNT(*) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SUN_API_LICENSE_KEY' AND mst.wValue = @pLicense_Key) = 0
			BEGIN
				SELECT @pLicense_Key
				SELECT COUNT(*) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SUN_API_LICENSE_KEY' AND mst.wValue = @pLicense_Key
				SET @pErrCode = '101';
				SET @pErrMsg = N'License Key Not Found';
				RAISERROR (@pErrMsg, 16, 1);     
			END

			IF (SELECT COUNT(*)
			FROM dbo.mAgent ma 
			INNER JOIN #sDataSet_SUN_SetIVR ds
			ON ma.wAgentCodeIn = ds.wAgentCodeIn
			AND ds.wIVR_Old = ma.wIVRPwd
			AND ds.wIVR_New = ds.wIVR_Confirm) = 0

			BEGIN				
				SET @pErrCode = '102';
				SET @pErrMsg = N'IVR not match';
				PRINT @pErrMsg
				RAISERROR (@pErrMsg, 16, 1);     
			END

			

			--------------------------------------------------------------------------------------------------
			--Keep log for run once time.

			SET @sXMLStr = (
				SELECT
				RowID = 0,
				wCurDateTime = dbo.fnUTC8Now(), 
				wApiName = 'SUN/V1/SetIVR', 
				wCheckKey = @pRequestID, 
				wGuid = @sGuid
			FOR
				XML RAW('Record'),
					ROOT('DataSet')
			);

			INSERT INTO #Api_ReturnRowID
			EXEC [spa].[SetApiReceiveTran] @sXMLStr, 'I', '', @pErrCode OUTPUT, @pErrMsg OUTPUT;
									
			IF (@pErrCode != 0)
			BEGIN
				RAISERROR (@pErrMsg, 16, 1);     
			END

			--------------------------------------------------------------------------------------------------
			
			SELECT ma.*
			INTO #tmpAgent 
			FROM dbo.mAgent ma 
			INNER JOIN #sDataSet_SUN_SetIVR ds
			ON ma.wAgentCodeIn = ds.wAgentCodeIn
			AND ds.wIVR_Old = ma.wIVRPwd

			UPDATE ma SET 
			ma.wIVRPwd = ds.wIVR_New
			FROM #tmpAgent ma
			INNER JOIN #sDataSet_SUN_SetIVR ds
			ON ma.wAgentCodeIn = ds.wAgentCodeIn
			AND ds.wIVR_Old = ma.wIVRPwd

			SET @sXMLStr = ''

			SET @sXMLStr = (
				SELECT * FROM #tmpAgent
			FOR
				XML RAW('Record'),
					ROOT('DataSet')
			);

			PRINT CAST(@sXMLStr AS NVARCHAR(MAX))

			INSERT INTO #ReturnRowID
			EXEC [spa].[SetAgent] @sXMLStr,'U',10,'', @pErrCode OUTPUT,@pErrMsg OUTPUT;
			
			declare @sCurDateTime datetime2(7)
			SET @sCurDateTime=dbo.fnUTC8Now()

			IF (@pErrCode != 0)
			BEGIN
				RAISERROR (@pErrMsg, 16, 1);     
			END
			
			---------------------------------------------------------------------------------------------------


			if isnull(@pRequestID,0)>0
			begin
				SET @sXMLStr = (
					SELECT
						RowID = 0
						,wRefRowID =@pRequestID
						,wProcessID='RESPONSE_SUCCESS'
						,wStartDateTime = @sCurDateTime									
						,wQueryStr=''						
					FOR
						XML RAW('Record'),
							ROOT('DataSet')
				);

				INSERT INTO #Api_ReturnRowID
				EXEC [spa].[SetApiAuthTranDtl] @sXMLStr, 'I', 99, '', @pErrCode OUTPUT, @pErrMsg OUTPUT;
			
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
						,wStatus='C'
						,wOneTimePassword						
						,wFailCnt
						,wSysFailCnt					
					from 
						dbo.eApiAuthTran h
					where 
						h.RowID =@pRequestID				
				FOR
					XML RAW('Record'),
						ROOT('DataSet')
				);
				
				INSERT INTO #Api_ReturnRowID
				EXEC [spa].[SetApiAuthTran] @sXMLStr, 'U', 99, '', @pErrCode OUTPUT, @pErrMsg OUTPUT;
			
				IF (@pErrCode != 0)
				BEGIN
					RAISERROR (@pErrMsg, 16, 1);     
				END
			end
			
			
			SELECT * FROM #ReturnRowID
		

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

		if isnull(@pRequestID,0)>0 
		begin		
			Declare @pErrCodeLog int,  @pErrMsgLog NVARCHAR(1000)			
			SET @sCurDateTime=dbo.fnUTC8Now()
			SET @sXMLStr = (
				SELECT
					RowID = 0
					,wRefRowID =@pRequestID
					,wProcessID='RESPONSE_FAIL'
					,wStartDateTime = @sCurDateTime									
					,wQueryStr='ErrCode' + cast( @pErrCode as nvarchar) + ': ' +cast(@pErrMsg as nvarchar)
				FOR
					XML RAW('Record'),
						ROOT('DataSet')
			);

			INSERT INTO #Api_ReturnRowID
			EXEC [spa].[SetApiAuthTranDtl] @sXMLStr, 'I', 99, '', @pErrCodeLog OUTPUT, @pErrMsgLog OUTPUT;
			
			IF (@pErrCodeLog != 0)
			BEGIN
				RAISERROR (@pErrMsgLog, 16, 1);     
			END	
		
		-- Update Header
			-- Update Header
			SET @sXMLStr = (
				SELECT
					RowID 
					,wType
					,wProcessType
					,wAgentCodeIn
					,wAgentCodeIn_Auth
					,wCurDateTime
					,wOneTimePassword
					,wReferGuid
					,wGuid
					,wStatus='F'						
					,wFailCnt
					,wSysFailCnt=wSysFailCnt+1
				from 
					dbo.eApiAuthTran h with (nolock)
				where 
					h.RowID =@pRequestID				
			FOR
				XML RAW('Record'),
					ROOT('DataSet')
			);
		
			INSERT INTO #Api_ReturnRowID
			EXEC [spa].[SetApiAuthTran] @sXMLStr, 'U', 99, '', @pErrCodeLog OUTPUT, @pErrMsgLog OUTPUT;
			
			IF (@pErrCodeLog != 0)
			BEGIN
				RAISERROR (@pErrMsgLog, 16, 1);     
			END
		end

	

		-- Write Log
		EXEC spa.WriteErrorLog @sMainCompNo,
			@sMainCompNo,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH

	EXEC sp_xml_removedocument @sDocHandle

	IF object_id('tempdb..#sDataSet_SUN_SetIVR') IS NOT NULL
		DROP TABLE #sDataSet_SUN_SetIVR

	IF object_id('tempdb..#ReturnRowID') IS NOT NULL
		DROP TABLE #ReturnRowID

	IF object_id('tempdb..#Api_ReturnRowID') IS NOT NULL
		DROP TABLE #Api_ReturnRowID
END