SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	 CREATE PROCEDURE [spa].[SetAgentAccountTypeTranV2]
	(
		/*
			----------------------------------------------------------
			-- RollsMary 代理, 玩家及股東級別
			
			級別升降記錄
			--------------------------------------------------------
			Sample:
			DECLARE @xml XML,@pErrCode INT, @pErrMsg nvarchar(200);
			SET @xml = CONVERT(XML,N'<DataSet><Record RowID="0" wDate="2018-01-16" wAgentCodeIn="1000010180" wAccountTypeFm="G04" wAccountTypeTo="G03" 
			wStatus="O" wUpdBy="1000000000" wUpdDt="2018-01-16 09:54:59.453" wKeyAmt="100000.11" wCapitalAmt="10000000000.12" wCheckInCount="13" wRollingAmt="10000000000.13" 
			wIsManual="Y" /></DataSet>')
			EXEC [spa].[SetAgentAccountTypeTranV2] @xml,'I',10,'',@pErrCode output,@pErrMsg output

			SELECT @pErrCode, @pErrMsg

		*/
	    @pXML		    XML,
		@pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		SET XACT_ABORT OFF;
		SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		DECLARE
			@sThisTableName			VARCHAR(50) = 'eAgentAccountTypeTranV2', -- For RowID
			@sRuningIndex			INT = 1,
	    	@sBeginTranCount		INT = 0,
			@sRecCount				INT,
			@sActionType			CHAR(1),
			@sRowID					BIGINT = 0,
	        @sDocHandle				INT,
			@sVaildDate				DATE = CAST(GETDATE() As date ),
			@sBatchNo				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		--SELECT RowID FROM @sReturnRowID
		--RETURN;
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
		EXEC dbo.spaNextSeq @pCompNo = @pMainCompNo, @pTableCode = N'eAgentAccountTypeTranV2', @pSeqNo = @sBatchNo OUTPUT;

	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	    SELECT
	        wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSetLst
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wDate DATE, wAgentCodeIn VARCHAR(14), wAccountTypeFm VARCHAR(10), wAccountTypeTo VARCHAR(10), wStatus CHAR(1), 
			wUpdBy BIGINT, wUpdDt DATETIME2, wKeyAmt NUMERIC(22, 4), wCheckInCount INT, wRollingAmt NUMERIC(22, 4), wCapitalAmt NUMERIC(22, 4), wIsManual CHAR(1)
	    )

	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        
			IF @pActionType = 'I' BEGIN
				SELECT @sRecCount = COUNT(*) FROM #sDataSetLst
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					UPDATE #sDataSetLst SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END

				INSERT INTO 
					[dbo].[eAgentAccountTypeTranV2](RowID, wBatchNo, wDate, wAgentCodeIn, wAccountTypeFm, wAccountTypeTo, wStatus, wUpdBy, wUpdDt, 
					wValidDate, wKeyAmt, wCheckInCount, wRollingAmt, wCapitalAmt, wIsManual)						
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eAgentAccountTypeTranV2','','N','N','N','') to get below string
					RowID, @sBatchNo, wDate, wAgentCodeIn, wAccountTypeFm, wAccountTypeTo, 
					CASE WHEN LEFT(wAccountTypeFm, 1) <> LEFT(wAccountTypeTo, 1) THEN
						'-'
					ELSE
						CASE WHEN RIGHT(wAccountTypeFm, 2) > RIGHT(wAccountTypeTo, 2) THEN
							'D'
						ELSE 
							CASE WHEN RIGHT(wAccountTypeFm, 2) < RIGHT(wAccountTypeTo, 2) THEN
								'U'
							ELSE
								'E'
							END
						END
					END AS wStatus, 
					wUpdBy, wUpdDt, 
					CASE WHEN ds.wAccountTypeTo in ('G01','G02','G03','G04') THEN DATEADD(DAY,180,@sVaildDate) ELSE
										EOMONTH(DATEADD(MONTH, 1, @sVaildDate)) 
					END AS wValidDate
					, wKeyAmt, wCheckInCount, wRollingAmt, wCapitalAmt, wIsManual
				FROM
					#sDataSetLst ds
			END
			ELSE IF @pActionType = 'U' BEGIN
				-- Update is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
				SET @pErrCode = 1;
				RAISERROR ('Update operation is not allowed', 16, 1);
			END
			ELSE IF @pActionType = 'D' BEGIN
				-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
				SET @pErrCode = 1;
				RAISERROR ('Delete operation is not allowed', 16, 1);
			END

			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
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
			
	        IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        	SET @pErrCode = 999;
	        END
	        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
				-- transaction created within this sp
	            ROLLBACK;
			END
	        
	        -- Write Log
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
	
	    EXEC sp_xml_removedocument @sDocHandle

		IF OBJECT_ID('tempdb..#sDataSetLst') IS NOT NULL
			DROP TABLE #sDataSetLst
	END
GO
