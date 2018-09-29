SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****95- eTableTran ****/
	 CREATE PROCEDURE [spa].[SetTableTran]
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
	        @sThisTableName			VARCHAR(50) = 'eTableTran', -- For RowID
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
	    
	    --  eTableTran
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wTableCodeIn varchar(14),wCurDateTime datetime2(7),wAgentCodeIn varchar(14),
	                    wCustName nvarchar(100),wBookDateTime datetime2(7),wBookDateTimeTo datetime2(7),wInDateTime datetime2(7),wOutDateTime datetime2(7),
	                    wCapital numeric(18, 4),wRemark nvarchar(200),wStatus char(1),wUpdBy bigint,wUpdDt datetime2(7),
	                    wCurrCode varchar(3),wFxRate numeric(12, 6)
	    )
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
			--2015/5/4	  
			UPDATE #sDataSet SET wInDateTime = ISNULL(wBookDateTime, DATEADD(HOUR,8,GETUTCDATE()))
	        
	        IF @pActionType = 'I' BEGIN
				-- Set RowID by Sequence
				UPDATE #sDataSet SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END
				--2015/5/4	        
				IF (SELECT COUNT(*) FROM vwCurrencyRate WHERE wCurrCode = (SELECT TOP 1 wCurrCode FROM #sDataSet) AND wToCurrCode = 'HKD') > 0
				BEGIN
					UPDATE #sDataSet SET wFxRate = (SELECT TOP 1 wFxRate FROM vwCurrencyRate WHERE wCurrCode = (SELECT TOP 1 wCurrCode FROM #sDataSet) AND wToCurrCode = 'HKD');
				END
				ELSE
				BEGIN
					UPDATE #sDataSet SET wFxRate = 1;
				END

				-- MAIN Logic here, example here is inserting dataset to eTableTran
				INSERT INTO 
					[dbo].[eTableTran](RowID,wCompNo,wTableCodeIn,wCurDateTime,wAgentCodeIn,
	                    wCustName,wBookDateTime,wBookDateTimeTo,wInDateTime,wOutDateTime,
	                    wCapital,wRemark,wStatus,wUpdBy,wUpdDt,
	                    wCurrCode,wFxRate)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eTableTran','','N','N','N','') to get below string
					RowID,wCompNo,wTableCodeIn,wCurDateTime,wAgentCodeIn,
	                    wCustName,wBookDateTime,wBookDateTimeTo,wInDateTime,wOutDateTime,
	                    wCapital,wRemark,wStatus,wUpdBy,wUpdDt,
	                    wCurrCode,wFxRate
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eTableTran','','N','N','Y','tmp') to get below string
	wCompNo = tmp.wCompNo,wTableCodeIn = tmp.wTableCodeIn,wCurDateTime = tmp.wCurDateTime,wAgentCodeIn = tmp.wAgentCodeIn,wCustName = tmp.wCustName,
	                    wBookDateTime = tmp.wBookDateTime,wBookDateTimeTo = tmp.wBookDateTimeTo,wInDateTime = tmp.wInDateTime,wOutDateTime = tmp.wOutDateTime,wCapital = tmp.wCapital,
	                    wRemark = tmp.wRemark,wStatus = tmp.wStatus,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,wCurrCode = tmp.wCurrCode,
	                    wFxRate = tmp.wFxRate
	            FROM
	            	[dbo].[eTableTran] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	DELETE [dbo].[eTableTran] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            --SET @pErrCode = 1;
				--RAISERROR ('Deleted operation is not allowed', 16, 1);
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
