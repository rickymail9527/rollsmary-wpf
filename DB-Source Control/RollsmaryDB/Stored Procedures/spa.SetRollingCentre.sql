SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	 CREATE PROCEDURE [spa].[SetRollingCentre]
	(
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT,
		@pRowID			BIGINT OUTPUT		
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eRollingCentre', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
			@sRefNo					varchar(30),
			@sPlayType				VARCHAR(15),
			@sRefNoType				VARCHAR(30)
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		--SELECT RowID from @sReturnRowID
		--RETURN 
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetRollingCentre
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,
		    wBatchGuid varchar(30),
			wSystage int,
			wStatus char(1),
		    wAgentCodeIn varchar(14),
		    wChipCode varchar(10),
			wCurrCode varchar(3),
			wRateType char(1),
			wIsSkipNation char(1),
			wSettleCurrCode varchar(3),
			wRefNo varchar(30), ---Add on 26-6-2018 by Derrick
			wPlayType varchar(15),
			wCompNo INT,
			wUpdBy BIGINT,
			wUpdDt DATETIME2(7),
			wFxRate NUMERIC(12,6),
			wRemark NVARCHAR(200),
			wCustomerRid BIGINT,
			wDepositor nvarchar(50),
			wIDNo varchar(50),
			wIsOneToOneProgram CHAR(1),
			wIsHiddenPlay CHAR(1)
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
				UPDATE #sDataSet_SetRollingCentre SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetRollingCentre;
				SET @sRuningIndex = 1 ;
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT		
					
					SELECT @sPlayType = wPlayType FROM #sDataSet_SetRollingCentre WHERE wRowNum = @sRuningIndex
								
					UPDATE #sDataSet_SetRollingCentre SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
					IF (SELECT wRefNo FROM #sDataSet_SetRollingCentre) = '' BEGIN
                    
					set @sRefNoType = CASE WHEN @sPlayType = 'P' THEN 'P_TRAN' ELSE 'A_TRAN' END 					
					EXEC dbo.spaGetAutoGenRefNo 0, '', @sRefNoType, @sRefNo OUTPUT
					
					UPDATE #sDataSet_SetRollingCentre SET wRefNo = @sRefNo WHERE wRowNum = @sRuningIndex
					END


					SET @sRuningIndex = @sRuningIndex + 1;
				END 
				-- MAIN Logic here, example here is inserting dataset to mCurrency
				INSERT INTO 
					[dbo].[eRollingCentre](
						RowID,
						wBatchGuid,
						wSystage,
						wStatus,
						wAgentCodeIn,
						wChipCode,
						wCurrCode,
						wRateType,
						wIsSkipNation,
						wSettleCurrCode,
						wRefNo, 
						wPlayType,
						wCompNo,
						wUpdBy,
						wUpdDt,
						wFxRate,
						wRemark,
						wCustomerRid,
						wDepositor,
						wIDNo,
						wIsOneToOneProgram,
						wIsHiddenPlay
						)
				SELECT
	            		RowID,
						wBatchGuid,
						wSystage,
						wStatus,
						wAgentCodeIn,
						wChipCode,
						wCurrCode,
						wRateType,
						wIsSkipNation,
						wSettleCurrCode,
						wRefNo, 
						wPlayType,
						wCompNo,
						wUpdBy,
						wUpdDt,
						wFxRate,
						wRemark,
						ISNULL(wCustomerRid,0),
						ISNULL(wDepositor,''),
						ISNULL(wIDNo,'') ,
						ISNULL(wIsOneToOneProgram,'N'),
						ISNULL(wIsHiddenPlay,'N')
				FROM
					#sDataSet_SetRollingCentre rc
	        END
	        ELSE IF @pActionType = 'U' BEGIN
				UPDATE 
					rc
	            SET
						wBatchGuid = tmp.wBatchGuid,
						wSystage = tmp.wSystage,
						wStatus = tmp.wStatus,
						wAgentCodeIn = tmp.wAgentCodeIn,
						wChipCode = tmp.wChipCode,
						wCurrCode = tmp.wCurrCode,
						wRateType = tmp.wRateType,
						wIsSkipNation = tmp.wIsSkipNation,
						wSettleCurrCode = tmp.wSettleCurrCode,
						wCompNo = tmp.wCompNo,
						wUpdBy = tmp.wUpdBy,
						wUpdDt = tmp.wUpdDt,
						wFxRate = tmp.wFxRate,
						wRemark = ISNULL(tmp.wRemark,rc.wRemark),
						rc.wPlayType = tmp.wPlayType,
						rc.wCustomerRid=ISNULL(tmp.wCustomerRid,0),
						rc.wDepositor=ISNULL(tmp.wDepositor,''), 
						rc.wIDNo=ISNULL(tmp.wIDNo,''),
						rc.wIsOneToOneProgram = ISNULL(tmp.wIsOneToOneProgram,'N'),
						rc.wIsHiddenPlay = ISNULL(tmp.wIsHiddenPlay,'N')

	            FROM
	            	[dbo].[eRollingCentre] rc
	            INNER JOIN
	            	#sDataSet_SetRollingCentre tmp ON rc.RowID = tmp.RowID
	        END
	   --     ELSE IF @pActionType = 'D' BEGIN

				--UPDATE 
				--	rc
				-- SET
	   --         	    wStatus = 'D'
				-- FROM
	   --         	    [dbo].[eRollingCentre] rc
				-- INNER JOIN
	   --         	    #sDataSet_SetRollingCentre tmp ON rc.RowID = tmp.RowID;
	   --     END
	
			-- Return RowID affected
			--SELECT
	  --      	RowID = RowID
	  --      FROM
	  --      	#sDataSet_setDepartment

			SELECT @pRowID = RowID FROM #sDataSet_SetRollingCentre
	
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
	
	    EXEC sp_xml_removedocument @sDocHandle;

		IF OBJECT_ID('tempdb..#sDataSet_SetRollingCentre') IS NOT NULL 
			DROP TABLE #sDataSet_SetRollingCentre
	END








GO
