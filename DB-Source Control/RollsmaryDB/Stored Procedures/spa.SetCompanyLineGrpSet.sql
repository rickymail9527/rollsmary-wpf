SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	 CREATE PROCEDURE [spa].[SetCompanyLineGrpSet]
	(
		/*
			----------------------------------------------------------
			-- RollsMary 外線設定

			Basic SP for Insert mCompanyLineGrpSet.

			--------------------------------------------------------
			Sample:

		*/
	    @pXML		    XML,
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
		@pActionType	CHAR(1),
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		SET XACT_ABORT OFF;
		SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		DECLARE
			@sRuningIndex			INT = 1,
	    	@sBeginTranCount		INT = 0,
			@sRecCount				INT,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		--SELECT RowID FROM @sReturnRowID

		--RETURN;
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	    SELECT
	        wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wType VARCHAR(25), wLineGrp NVARCHAR(10), wGroupID NVARCHAR(20), 
			wEffectYearMth VARCHAR(6), wExpireYearMth VARCHAR(6)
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
				-- MAIN Logic here, example here is inserting dataset to eSettleInstantLog
				INSERT INTO 
					[dbo].[mCompanyLineGrpSet](wCompNo, wCageCodeIn, wType, wLineGrp, wGroupID, wEffectYearMth, wExpireYearMth)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('mCompanyLineGrpSet','','N','N','N','') to get below string
					wCompNo, wCageCodeIn, wType, wLineGrp, wGroupID, wEffectYearMth, wExpireYearMth
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
				--Update is not allowed for SettleInstantLog log table
				UPDATE 
					mclgs
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('mCompanyLineGrpSet','','N','N','Y','tmp') to get below string
					wCompNo = tmp.wCompNo, wCageCodeIn = tmp.wCageCodeIn, wType = tmp.wType, wLineGrp = tmp.wLineGrp
					, wGroupID = tmp.wGroupID, wEffectYearMth = tmp.wEffectYearMth, wExpireYearMth = tmp.wExpireYearMth
	            FROM
	            	[dbo].[mCompanyLineGrpSet] mclgs 
	            INNER JOIN
	            	#sDataSet tmp ON mclgs.RowID = tmp.RowID
					
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            SET @pErrCode = 1;
				RAISERROR ('Deleted operation is not allowed', 16, 1);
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
