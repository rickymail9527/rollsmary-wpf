SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****45- mCompanyLineGrp ****/
	 CREATE PROCEDURE [spa].[SetCompanyLineGrp]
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
	        @sThisTableName			VARCHAR(50) = 'mCompanyLineGrp', -- For RowID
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
	    
	    --  mCompanyLineGrp
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID int,wCompNo int,wLineGrp nvarchar(10),wEffectYearMth varchar(6),wExpireYearMth varchar(6),
	                    wSettleExcludeLineGrp nvarchar(10),wSettleSetCopyTo varchar(40),wInstantComm numeric(18, 4),wHaveCounter smallint,wCounterExcludeLineGrp nvarchar(10),
	                    wSwitchSiteTo varchar(40),wLineGrpCompCName nvarchar(40),wPlaceExcludeLineGrp nvarchar(10),wLineGrpCompEName nvarchar(50),
						wIsTelbSite char(1), wIsExternalLineGrp CHAR(1)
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
				
				-- MAIN Logic here, example here is inserting dataset to mCompanyLineGrp
				INSERT INTO 
					[dbo].[mCompanyLineGrp](RowID,wCompNo,wLineGrp,wEffectYearMth,wExpireYearMth,
	                    wSettleExcludeLineGrp,wSettleSetCopyTo,wInstantComm,wHaveCounter,wCounterExcludeLineGrp,
	                    wSwitchSiteTo,wLineGrpCompCName,wPlaceExcludeLineGrp,wLineGrpCompEName,wIsTelbSite, wIsExternalLineGrp)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('mCompanyLineGrp','','N','N','N','') to get below string
					RowID,wCompNo,wLineGrp,wEffectYearMth,wExpireYearMth,
	                    wSettleExcludeLineGrp,wSettleSetCopyTo,wInstantComm,wHaveCounter,wCounterExcludeLineGrp,
	                    wSwitchSiteTo,wLineGrpCompCName,wPlaceExcludeLineGrp,wLineGrpCompEName,wIsTelbSite, wIsExternalLineGrp
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('mCompanyLineGrp','','N','N','Y','tmp') to get below string
	wCompNo = tmp.wCompNo,wLineGrp = tmp.wLineGrp,wEffectYearMth = tmp.wEffectYearMth,wExpireYearMth = tmp.wExpireYearMth,wSettleExcludeLineGrp = tmp.wSettleExcludeLineGrp,
	                    wSettleSetCopyTo = tmp.wSettleSetCopyTo,wInstantComm = tmp.wInstantComm,wHaveCounter = tmp.wHaveCounter,wCounterExcludeLineGrp = tmp.wCounterExcludeLineGrp,wSwitchSiteTo = tmp.wSwitchSiteTo,
	                    wLineGrpCompCName = tmp.wLineGrpCompCName,wPlaceExcludeLineGrp = tmp.wPlaceExcludeLineGrp,wLineGrpCompEName = tmp.wLineGrpCompEName,wIsTelbSite=tmp.wIsTelbSite,
						wIsExternalLineGrp = tmp.wIsExternalLineGrp
	            FROM
	            	[dbo].[mCompanyLineGrp] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[mCompanyLineGrp] WHERE RowID IN (SELECT RowID FROM #sDataSet);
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
