SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****149- eOperateTran ****/
	 CREATE PROCEDURE [spa].[SetOperateTran]
	(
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
	        @sThisTableName			VARCHAR(50) = 'eOperateTran', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eOperateTran
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wCurDateTime datetime2(7),wDate date,
	                    wShift char(1),wPeriodCodeIn varchar(14),wRefNo varchar(20),wSPIOURefNo varchar(15),wIntroducer varchar(14),
	                    wAgentCodeIn varchar(14),wCustomerRID bigint,wCompCommRate numeric(18, 4),wStatus char(1),wStatusSMS char(1),
	                    wMutiplyPercentage numeric(18, 4),wCapitalHKD numeric(18, 4),wRollingHKD numeric(18, 4),wWinLossHKD numeric(18, 4),wUpdBy bigint,
	                    wUpdDt datetime2(7),wStartDate date,wEndDate date,wLastSeqNo int,wCustCName nvarchar(50),
	                    wIsMainIntroduce char(1),wIsAllowSubmitRatio char(1),wLastSubmitRatioDt datetime2(7),wOccupiedPercentage numeric(18, 4),wNotifiedComp nvarchar(2000),
	                    wRefNoOutside varchar(20),wMultiplyOutside numeric(18, 4),wCompGroup varchar(50),wIsBPlayCutOff char(1)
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
					
					UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
				
				-- MAIN Logic here, example here is inserting dataset to eOperateTran
				INSERT INTO 
					[dbo].[eOperateTran](RowID,wCompNo,wCageCodeIn,wCurDateTime,wDate,
	                    wShift,wPeriodCodeIn,wRefNo,wSPIOURefNo,wIntroducer,
	                    wAgentCodeIn,wCustomerRID,wCompCommRate,wStatus,wStatusSMS,
	                    wMutiplyPercentage,wCapitalHKD,wRollingHKD,wWinLossHKD,wUpdBy,
	                    wUpdDt,wStartDate,wEndDate,wLastSeqNo,wCustCName,
	                    wIsMainIntroduce,wIsAllowSubmitRatio,wLastSubmitRatioDt,wOccupiedPercentage,wNotifiedComp,
	                    wRefNoOutside,wMultiplyOutside,wCompGroup,wIsBPlayCutOff)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eOperateTran','','N','N','N','') to get below string
					RowID,wCompNo,wCageCodeIn,wCurDateTime,wDate,
	                    wShift,wPeriodCodeIn,wRefNo,wSPIOURefNo,wIntroducer,
	                    wAgentCodeIn,wCustomerRID,wCompCommRate,wStatus,wStatusSMS,
	                    wMutiplyPercentage,wCapitalHKD,wRollingHKD,wWinLossHKD,wUpdBy,
	                    wUpdDt,wStartDate,wEndDate,wLastSeqNo,wCustCName,
	                    wIsMainIntroduce,wIsAllowSubmitRatio,wLastSubmitRatioDt,wOccupiedPercentage,wNotifiedComp,
	                    wRefNoOutside,wMultiplyOutside,wCompGroup,wIsBPlayCutOff
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eOperateTran','','N','N','Y','tmp') to get below string
	wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wCurDateTime = tmp.wCurDateTime,wDate = tmp.wDate,wShift = tmp.wShift,
	                    wPeriodCodeIn = tmp.wPeriodCodeIn,wRefNo = tmp.wRefNo,wSPIOURefNo = tmp.wSPIOURefNo,wIntroducer = tmp.wIntroducer,wAgentCodeIn = tmp.wAgentCodeIn,
	                    wCustomerRID = tmp.wCustomerRID,wCompCommRate = tmp.wCompCommRate,wStatus = tmp.wStatus,wStatusSMS = tmp.wStatusSMS,wMutiplyPercentage = tmp.wMutiplyPercentage,
	                    wCapitalHKD = tmp.wCapitalHKD,wRollingHKD = tmp.wRollingHKD,wWinLossHKD = tmp.wWinLossHKD,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,
	                    wStartDate = tmp.wStartDate,wEndDate = tmp.wEndDate,wLastSeqNo = tmp.wLastSeqNo,wCustCName = tmp.wCustCName,wIsMainIntroduce = tmp.wIsMainIntroduce,
	                    wIsAllowSubmitRatio = tmp.wIsAllowSubmitRatio,wLastSubmitRatioDt = tmp.wLastSubmitRatioDt,wOccupiedPercentage = tmp.wOccupiedPercentage,wNotifiedComp = tmp.wNotifiedComp,wRefNoOutside = tmp.wRefNoOutside,
	                    wMultiplyOutside = tmp.wMultiplyOutside,wCompGroup = tmp.wCompGroup,wIsBPlayCutOff = tmp.wIsBPlayCutOff
	            FROM
	            	[dbo].[eOperateTran] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eOperateTran] WHERE RowID IN (SELECT RowID FROM #sDataSet);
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
