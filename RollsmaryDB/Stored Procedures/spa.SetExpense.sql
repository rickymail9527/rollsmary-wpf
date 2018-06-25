SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****39- mExpense ****/
	 CREATE PROCEDURE [spa].[SetExpense]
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
	        @sThisTableName			VARCHAR(50) = 'mExpense', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,

		    @dXmlCompNo INT = 0,
		    @dXmlRowId BIGINT,
		    @dLineGrp AS nvarchar(10),
		    @sFirstRecCount INT = 0,
	        @sFirstRuningIndex	INT = 1,
			@vXML				XML
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  mExpense
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSetExpense
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wExpTypeCode varchar(30),wExpTargetCode varchar(30),
	                    wExpCode varchar(30),wExpSubCode1 varchar(30),wExpParentCode varchar(30),wCName nvarchar(30),wEName nvarchar(30),
	                    wPrice numeric(18, 4),wDeductType char(2),wStatus char(1),wTerminateDate date,wUpdBy bigint,
	                    wUpdDt datetime2(7),wSortNo int,wPrtGrp varchar(5),wLevel int,wType varchar(20),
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
	        
	        IF @pActionType = 'I' BEGIN
				-- Set RowID by Sequence
				UPDATE #sDataSetExpense SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSetExpense
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSetExpense SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
				
				-- MAIN Logic here, example here is inserting dataset to mExpense
				INSERT INTO 
					[dbo].[mExpense](RowID,wCompNo,wCageCodeIn,wExpTypeCode,wExpTargetCode,
	                    wExpCode,wExpSubCode1,wExpParentCode,wCName,wEName,
	                    wPrice,wDeductType,wStatus,wTerminateDate,wUpdBy,
	                    wUpdDt,wSortNo,wPrtGrp,wLevel,wType,
	                    wCurrCode,wFxRate)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('mExpense','','N','N','N','') to get below string
					RowID,wCompNo,wCageCodeIn,wExpTypeCode,wExpTargetCode,
	                    ISNULL(wExpCode, CONVERT(VARCHAR(30),RowID)),wExpSubCode1,wExpParentCode,wCName,wEName,
	                    wPrice,wDeductType,wStatus,wTerminateDate,wUpdBy,
	                    wUpdDt,wSortNo,wPrtGrp,wLevel,wType,
	                    wCurrCode,wFxRate
				FROM
					#sDataSetExpense
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('mExpense','','N','N','Y','tmp') to get below string
	wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wExpTypeCode = tmp.wExpTypeCode,wExpTargetCode = tmp.wExpTargetCode,wExpCode = tmp.wExpCode,
	                    wExpSubCode1 = tmp.wExpSubCode1,wExpParentCode = tmp.wExpParentCode,wCName = tmp.wCName,wEName = tmp.wEName,wPrice = tmp.wPrice,
	                    wDeductType = tmp.wDeductType,wStatus = tmp.wStatus,wTerminateDate = tmp.wTerminateDate,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,
	                    wSortNo = tmp.wSortNo,wPrtGrp = tmp.wPrtGrp,wLevel = tmp.wLevel,wType = tmp.wType,wCurrCode = tmp.wCurrCode,
	                    wFxRate = tmp.wFxRate
	            FROM
	            	[dbo].[mExpense] ct 
	            INNER JOIN
	            	#sDataSetExpense tmp ON ct.RowID = tmp.RowID
	        END

			
			IF @pActionType IN('I','U','D') BEGIN
				SELECT @sRecCount = COUNT(*) FROM #sDataSetExpense
				SET @sRuningIndex=1;
				WHILE @sRuningIndex <= @sRecCount BEGIN
				SELECT @dXmlCompNo = wCompNo,@dXmlRowId=RowID FROM #sDataSetExpense WHERE wRowNum=@sRuningIndex;

				IF OBJECT_ID('tempdb..#sLineGrp') IS NOT NULL
					DROP TABLE #sLineGrp

				SELECT
					wFirstRowNum=ROW_NUMBER() OVER(ORDER BY RowID), 
					wLineGrp
				INTO 
					#sLineGrp 
				FROM [dbo].[mCompanyLineGrp]
				WHERE wExpireYearMth='' AND wLineGrp!='' AND wCompNo=@dXmlCompNo; 
				SELECT @sFirstRecCount = COUNT(*) FROM #sLineGrp
				SET @sFirstRuningIndex=1;
				DECLARE @dSyncUrl	AS nvarchar(3000);
				WHILE @sFirstRuningIndex <= @sFirstRecCount BEGIN
					SET @dSyncUrl = NULL;
					SELECT @dLineGrp = wLineGrp FROM #sLineGrp WHERE wFirstRowNum=@sFirstRuningIndex;
					--EXEC spa.SynRecToOthLineGrp
					--(
					/*
						@pCompMainNo	 = @pMainCompNo,
						@pTableName		 = 'mExpense',
						@pRowId			 = @dXmlRowId,
						@pActionType	 = @pActionType, -- I/U/D
						@pAgentLineGrp	 = @dLineGrp,
						@pSyncType		 = 'DEFAULT',  --'DEFAULT', 'PHOTOONLY', 'AGENTONLY'
						@pIsPostNow		 = 0,
						@pErrCode		 = @pErrCode OUTPUT,
						@pErrMsg		 = @pErrMsg OUTPUT
					*/
					SELECT TOP 1 @dSyncUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_URL_' + @dLineGrp;
					IF @dSyncUrl IS NOT NULL
					BEGIN
						SELECT @vXML=
							(SELECT @pMainCompNo		AS pCompMainNo,
									'mExpense'			AS pTableName,
									@dXmlRowId			AS pRowId,
									@pActionType		AS pActionType,
									@dLineGrp			AS pAgentLineGrp,
									'DEFAULT'			AS pSyncType,
									0					AS pIsPostNow
						FOR XML RAW('Record'), ROOT('DataSet'))

						EXEC [spa].[SetQueProcs] 'SYOTHGRP', @vXML,@pErrCode OUTPUT, @pErrMsg OUTPUT
					--)
					END
				SET @sFirstRuningIndex = @sFirstRuningIndex + 1;
				END
					
				SET @sRuningIndex = @sRuningIndex + 1;
				END
				DROP TABLE #sLineGrp;

				IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);
			END

	        IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[mExpense] WHERE RowID IN (SELECT RowID FROM #sDataSetExpense);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            SET @pErrCode = 1;
				RAISERROR ('Deleted operation is not allowed', 16, 1);

	        END
	
			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSetExpense
	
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
