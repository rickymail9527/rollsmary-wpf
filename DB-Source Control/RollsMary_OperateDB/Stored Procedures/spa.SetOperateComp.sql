SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/****46- mOperateComp ****/
	 CREATE PROCEDURE [spa].[SetOperateComp]
	(
		/*
		版面:	營運公司管理Dtl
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
	        @sThisTableName			VARCHAR(50) = 'mOperateComp', -- For RowID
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
	    
	    --  mOperateComp
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompCName nvarchar(50),wStatus char(1),wCreateDateTime datetime2(7),wRemark nvarchar(1000),
	                    wTerminatedDateTime datetime2(7),wMain bit,wCompGrp varchar(15),wCompGrpMain bit,wUpdBy bigint,
	                    wUpdDt datetime2(7),wCommRate numeric(18, 4),wAppBidTakeRest char(1),wIsOutside char(1),wCredit numeric(18, 4),
	                    wCompGroup varchar(30),wIsCheckCredit char(1),wIsCheckCreditAddCapital char(1),wCreditHoldMultiple numeric(4, 2),wIsMainComp char(1),wIsOperateComp char(1) 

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
				/*因為[dbo].[mOperateComp]的RowID是自增長,因此不需要設置sDataSet的rowID
					UPDATE #sDataSet SET RowID = 0;
					SELECT @sRecCount = COUNT(*) FROM #sDataSet
					WHILE @sRuningIndex <= @sRecCount BEGIN
						EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
						UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
						SET @sRuningIndex = @sRuningIndex + 1;
					END    		        
				*/
				-- MAIN Logic here, example here is inserting dataset to mOperateComp
				INSERT INTO 
					[dbo].[mOperateComp](wCName,wStatus,wCreateDateTime,wRemark,
	                    wTerminatedDateTime,wMain,wCompGrp,wCompGrpMain,wUpdBy,
	                    wUpdDt,wCommRate,wAppBidTakeRest,wIsOutside,wCredit,
	                    wCompGroup,wIsCheckCredit,wIsCheckCreditAddCapital,wCreditHoldMultiple,wIsMainComp,wIsOperateComp)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('mOperateComp','','N','N','N','') to get below string
					wCompCName,wStatus,wCreateDateTime,wRemark,
	                    wTerminatedDateTime,wMain,wCompGrp,wCompGrpMain,wUpdBy,
	                    wUpdDt,wCommRate,wAppBidTakeRest,wIsOutside,wCredit,
	                    wCompGroup,wIsCheckCredit,wIsCheckCreditAddCapital,wCreditHoldMultiple,wIsMainComp,wIsOperateComp
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('mOperateComp','','N','N','Y','tmp') to get below string
	wCName = tmp.wCompCName,wStatus = tmp.wStatus,wCreateDateTime = tmp.wCreateDateTime,wRemark = tmp.wRemark,wTerminatedDateTime = tmp.wTerminatedDateTime,
	                    wMain = tmp.wMain,wCompGrp = tmp.wCompGrp,wCompGrpMain = tmp.wCompGrpMain,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,
	                    wCommRate = tmp.wCommRate,wAppBidTakeRest = tmp.wAppBidTakeRest,wIsOutside = tmp.wIsOutside,wCredit = tmp.wCredit,wCompGroup = tmp.wCompGroup,
	                    wIsCheckCredit = tmp.wIsCheckCredit,wIsCheckCreditAddCapital = tmp.wIsCheckCreditAddCapital,wCreditHoldMultiple = tmp.wCreditHoldMultiple,wIsMainComp = tmp.wIsMainComp,
						wIsOperateComp = tmp.wIsOperateComp
	            FROM
	            	[dbo].[mOperateComp] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[mOperateComp] WHERE RowID IN (SELECT RowID FROM #sDataSet);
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
