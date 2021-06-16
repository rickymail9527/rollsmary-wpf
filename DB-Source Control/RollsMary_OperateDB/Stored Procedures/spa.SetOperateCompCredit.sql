SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

	/****150- eOperateCompCredit ****/
	 CREATE PROCEDURE [spa].[SetOperateCompCredit]
	(
		/*
		版面:	營運公司保證金Dtl
		Remark:  用於SaveData		@SaveData   function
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
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eOperateCompCredit', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT;

		DECLARE @dCompRowID		AS BIGINT,
				@dLastRowID		AS BIGINT,
				@dLastCreditBal		AS DECIMAL,
				@dLastCreditBalHKD	AS DECIMAL,
				@dCurrCode		AS VARCHAR(3);
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eOperateCompCredit
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wOperateCompRID bigint,wPeriodCodeIn varchar(14),wDate date,wCurDateTime datetime2(7),
	                    wCredit numeric(18, 4),wCreditBal numeric(18, 4),wStatus char(1),wCurrCode varchar(3),wFxRate numeric(12, 6),
	                    wCreditHKD numeric(18, 4),wCreditBalHKD numeric(18, 4),wUpdBy bigint,wUpdDt datetime2(7),wRemark nvarchar(500),
	                    wOperateTranRID bigint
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
				-- Set RowID by Sequence
				UPDATE #sDataSet SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					SELECT @dCurrCode = wCurrCode, @dCompRowID = wOperateCompRID FROM #sDataSet WHERE wRowNum = @sRuningIndex;

					SELECT TOP 1 @dLastRowID = RowID, @dLastCreditBal = wCreditBal, @dLastCreditBalHKD = wCreditBalHKD FROM eOperateCompCredit WHERE wOperateCompRID = @dCompRowID AND wStatus = 'O' ORDER BY wCurDateTime DESC;
					IF @dLastRowID IS NULL BEGIN
						SET @dLastCreditBal = 0;
						SET @dLastCreditBalHKD = 0;
					END
					ELSE BEGIN
						UPDATE eOperateCompCredit SET wStatus = 'C' WHERE RowID = @dLastRowID;
					END
					SET @dLastCreditBal = ISNULL(@dLastCreditBal, 0);
					SET @dLastCreditBalHKD = ISNULL(@dLastCreditBalHKD, 0);

					--SET @dFxRate = ISNULL([dbo].[fnGetCurrRate](ISNULL(@dCurrCode, 'HKD'),'HKD',1),1);

					UPDATE #sDataSet SET RowID = @sRowID
							, wCreditBal = (@dLastCreditBal + wCredit)
							, wCreditBalHKD = (@dLastCreditBalHKD + wCredit * wFxRate)
							--, wFxRate = @dFxRate
							, wCreditHKD = wCredit * wFxRate
						 WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END
				
				-- MAIN Logic here, example here is inserting dataset to eOperateCompCredit
				INSERT INTO 
					[dbo].[eOperateCompCredit](RowID,wOperateCompRID, wPeriodCodeIn,wDate,wCurDateTime,
	                    wCredit,wCreditBal,wStatus,wCurrCode,wFxRate,
	                    wCreditHKD,wCreditBalHKD,wUpdBy,wUpdDt,wRemark,
	                    wOperateTranRID)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eOperateCompCredit','','N','N','N','') to get below string
					RowID, wOperateCompRID,wPeriodCodeIn,wDate,wCurDateTime,
	                    wCredit,wCreditBal,wStatus,wCurrCode,wFxRate,
	                    wCreditHKD,wCreditBalHKD,wUpdBy,wUpdDt,wRemark,
	                    wOperateTranRID
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eOperateCompCredit','','N','N','Y','tmp') to get below string
	wOperateCompRID = tmp.wOperateCompRID,wPeriodCodeIn = tmp.wPeriodCodeIn,wDate = tmp.wDate,wCurDateTime = tmp.wCurDateTime,wCredit = tmp.wCredit,
	                    wCreditBal = tmp.wCreditBal,wStatus = tmp.wStatus,wCurrCode = tmp.wCurrCode,wFxRate = tmp.wFxRate,wCreditHKD = tmp.wCreditHKD,
	                    wCreditBalHKD = tmp.wCreditBalHKD,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,wRemark = tmp.wRemark,wOperateTranRID = tmp.wOperateTranRID
	            FROM
	            	[dbo].[eOperateCompCredit] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eOperateCompCredit] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            SET @pErrCode = 1;
				RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END
	
			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSet
	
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
	END
GO
