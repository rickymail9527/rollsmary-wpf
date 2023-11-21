SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****77- mInterestRate ****/
	 CREATE PROCEDURE [spa].[SetInterestRate]
	(
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT,
		@pReturnRID		BIGINT OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
			@sThisTableName			VARCHAR(50) = 'mInterestRate', -- For RowID
    		@sBeginTranCount		INT = 0,
			@sRecCount				INT = 0,
			@sRuningIndex			INT = 1,
			@sRowID					BIGINT = 0,
			@sDocHandle				INT

		SET @sBeginTranCount = @@trancount;
		SELECT @pErrCode = 0, @pErrMsg = '';
    
		EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
    
		-- Example: eChipTran
		SELECT
    		wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
			*
		INTO
    		#sDataSet
		FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			[RowId]         BIGINT,
			[wYear]         VARCHAR (4) ,
			[wMonth]        VARCHAR (2),
			[wInterestRate] NUMERIC (18, 4),
			[wUpdBy]        BIGINT,
			[wUpdDt]        DATETIME2 (7),
			[wCanModify]    CHAR (1),
			[wLastCalcDt]   DATETIME2 (7),
			[wCurrCode]     VARCHAR (3),
			[wLocation]     VARCHAR (15),
			[wUserLineGrp]  VARCHAR (10),
			[wLocationGrp]  VARCHAR (15)
	    )

		--pre-check begin
		SELECT
	        RowId
		FROM
			#sDataSet
		WHERE
			wInterestRate < 0

		IF(@@ROWCOUNT > 0 AND (@pActionType = 'I' OR @pActionType = 'U'))
		BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg = 'global_msgErrCannotBeNegativeOrZero';
			RETURN;
		END

		SELECT
	        ct.RowId
		FROM
	        [dbo].[mInterestRate] ct 
	    INNER JOIN
	        #sDataSet tmp ON tmp.wYear = ct.wYear AND tmp.wMonth = ct.wMonth AND tmp.wCurrCode = ct.wCurrCode AND tmp.wUserLineGrp = ct.wUserLineGrp AND tmp.wLocationGrp = ct.wLocationGrp

		IF(@@ROWCOUNT > 0 AND @pActionType = 'I')
		BEGIN
		SET @pErrCode = 1;
			SET @pErrMsg = 'global_msgErrDuplicateRecordInterestRate';
			RETURN;
		END
		--pre-check end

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
					
					UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
				
				-- MAIN Logic here, example here is inserting dataset to mCompany
				INSERT INTO 
					[dbo].[mInterestRate](wYear,wMonth,wInterestRate,wUpdBy,wUpdDt,wCanModify,wLastCalcDt,wCurrCode,wLocation,wUserLineGrp,wLocationGrp)
				SELECT
	            	wYear,wMonth,wInterestRate,wUpdBy,wUpdDt,wCanModify,wLastCalcDt,wCurrCode,wLocation,wUserLineGrp,wLocationGrp
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('mCompany','','N','N','Y','tmp') to get below string
					wYear=tmp.wYear,wMonth=tmp.wMonth,wInterestRate=tmp.wInterestRate,wUpdBy=tmp.wUpdBy,wUpdDt=tmp.wUpdDt,
					wCanModify=tmp.wCanModify,wLastCalcDt=tmp.wLastCalcDt,wCurrCode=tmp.wCurrCode,wLocation=tmp.wLocation,wUserLineGrp=tmp.wUserLineGrp,wLocationGrp=tmp.wLocationGrp
	            FROM
	            	[dbo].[mInterestRate] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	DELETE [dbo].[mInterestRate] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            --SET @pErrCode = 1;
				--RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END
	
			-- Return RowID affected
			SELECT TOP 1 @pReturnRID = RowID
				FROM #sDataSet;

			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSet
	
	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
	        END
			SET @pErrMsg = 'OK';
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
