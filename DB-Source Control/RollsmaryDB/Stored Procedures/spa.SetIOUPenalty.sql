SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****130- eIOUPenalty ****/
	 CREATE PROCEDURE [spa].[SetIOUPenalty]
	(	/*
			版面：罰息調整管理Dtl
			Remark:[spa].[SetPenaltyCentre]調用到
		*/
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) = '' OUTPUT,
		@pRtnXML		XML = '' OUTPUT      
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eIOUPenalty', -- For RowID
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
	    
	    --  eIOUPenalty
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet_SetIOUPenalty
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, TmpID BIGINT,wCompNo int,wCageCodeIn varchar(14),wDate date,wShift char(1),
	                    wCurDateTime datetime2(7),wPeriodCodeIn varchar(14),wTranNo varchar(14),wAgentCodeIn varchar(14),wInAmt numeric(18, 4),
	                    wOutAmt numeric(18, 4),wSettleTranNo varchar(14),wTotSettleAmt numeric(18, 4),wItemType varchar(15),wRemark nvarchar(500),
	                    wUpdBy bigint,wUpdDt datetime2(7),wRefNo varchar(15),wIOURid bigint,wCreateDate date,
	                    wAmount numeric(18, 4),wCreditDays int,wPenaltyStartDate date,wBFRemain numeric(18, 4),wRtnAmt numeric(18, 4),
	                    wRtnDate date,wPenaltyDays int,wPenaltyRate numeric(18, 4),wCurPenalty numeric(18, 4),wRemainAmt numeric(18, 4),
	                    wDisable_Permanent smallint,wDisable_Current smallint,wDisable_Penalty smallint,wStatus char(1),wActionType varchar(10),wLastSettleDate date,
	                    wPenaltyRID bigint,wSystem varchar(1),wYearMth varchar(6),wLastGenDate date,wSettleInstantTranNo varchar(20),
	                    wMType varchar(5),wSettleType varchar(10),wCurrCode varchar(3),wFxRate numeric(12, 6),wInAmtHKD numeric(18, 4),
	                    wOutAmtHKD numeric(18, 4),wTotSettleAmtHKD numeric(18, 4),wAmountHKD numeric(18, 4),wBFRemainHKD numeric(18, 4),wRtnAmtHKD numeric(18, 4),
	                    wCurPenaltyHKD numeric(18, 4),wRemainAmtHKD numeric(18, 4), wGuid VARCHAR(30)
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
				UPDATE #sDataSet_SetIOUPenalty SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetIOUPenalty
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet_SetIOUPenalty SET RowID = @sRowID, wTranNo = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
				
				-- MAIN Logic here, example here is inserting dataset to eIOUPenalty
				INSERT INTO 
					[dbo].[eIOUPenalty](RowID,wCompNo,wCageCodeIn,wDate,wShift,
	                    wCurDateTime,wPeriodCodeIn,wTranNo,wAgentCodeIn,wInAmt,
	                    wOutAmt,wSettleTranNo,wTotSettleAmt,wItemType,wRemark,
	                    wUpdBy,wUpdDt,wRefNo,wIOURid,wCreateDate,
	                    wAmount,wCreditDays,wPenaltyStartDate,wBFRemain,wRtnAmt,
	                    wRtnDate,wPenaltyDays,wPenaltyRate,wCurPenalty,wRemainAmt,
	                    wDisable_Permanent,wDisable_Current,wDisable_Penalty,wStatus,wActionType,wLastSettleDate,
	                    wPenaltyRID,wSystem,wYearMth,wLastGenDate,wSettleInstantTranNo,
	                    wMType,wSettleType,wCurrCode,wFxRate,wInAmtHKD,
	                    wOutAmtHKD,wTotSettleAmtHKD,wAmountHKD,wBFRemainHKD,wRtnAmtHKD,
	                    wCurPenaltyHKD,wRemainAmtHKD,wGuid)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eIOUPenalty','','N','N','N','') to get below string
						RowID,wCompNo,wCageCodeIn,wDate,wShift,
	                    wCurDateTime,wPeriodCodeIn,wTranNo,wAgentCodeIn,wInAmt,
	                    wOutAmt,wSettleTranNo,wTotSettleAmt,wItemType,wRemark,
	                    wUpdBy,wUpdDt,wRefNo,wIOURid,wCreateDate,
	                    wAmount,wCreditDays,wPenaltyStartDate,wBFRemain,wRtnAmt,
	                    wRtnDate,wPenaltyDays,wPenaltyRate,wCurPenalty,wRemainAmt,
	                    wDisable_Permanent,wDisable_Current,wDisable_Penalty,wStatus,wActionType,wLastSettleDate,
	                    wPenaltyRID,wSystem,wYearMth,wLastGenDate,wSettleInstantTranNo,
	                    wMType,wSettleType,wCurrCode,wFxRate,wInAmtHKD,
	                    wOutAmtHKD,wTotSettleAmtHKD,wAmountHKD,wBFRemainHKD,wRtnAmtHKD,
	                    wCurPenaltyHKD,wRemainAmtHKD,wGuid
				FROM
					#sDataSet_SetIOUPenalty
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eIOUPenalty','','N','N','Y','tmp') to get below string
						wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wDate = tmp.wDate,wShift = tmp.wShift,wCurDateTime = tmp.wCurDateTime,
	                    wPeriodCodeIn = tmp.wPeriodCodeIn,wTranNo = tmp.wTranNo,wAgentCodeIn = tmp.wAgentCodeIn,wInAmt = tmp.wInAmt,wOutAmt = tmp.wOutAmt,
	                    wSettleTranNo = tmp.wSettleTranNo,wTotSettleAmt = tmp.wTotSettleAmt,wItemType = tmp.wItemType,wRemark = tmp.wRemark,wUpdBy = tmp.wUpdBy,
	                    wUpdDt = tmp.wUpdDt,wRefNo = tmp.wRefNo,wIOURid = tmp.wIOURid,wCreateDate = tmp.wCreateDate,wAmount = tmp.wAmount,
	                    wCreditDays = tmp.wCreditDays,wPenaltyStartDate = tmp.wPenaltyStartDate,wBFRemain = tmp.wBFRemain,wRtnAmt = tmp.wRtnAmt,wRtnDate = tmp.wRtnDate,
	                    wPenaltyDays = tmp.wPenaltyDays,wPenaltyRate = tmp.wPenaltyRate,wCurPenalty = tmp.wCurPenalty,wRemainAmt = tmp.wRemainAmt,wDisable_Permanent = tmp.wDisable_Permanent,
	                    wDisable_Current = tmp.wDisable_Current,wDisable_Penalty = tmp.wDisable_Penalty, wStatus = tmp.wStatus,wActionType = tmp.wActionType,wLastSettleDate = tmp.wLastSettleDate,wPenaltyRID = tmp.wPenaltyRID,
	                    wSystem = tmp.wSystem,wYearMth = tmp.wYearMth,wLastGenDate = tmp.wLastGenDate,wSettleInstantTranNo = tmp.wSettleInstantTranNo,wMType = tmp.wMType,
	                    wSettleType = tmp.wSettleType,wCurrCode = tmp.wCurrCode,wFxRate = tmp.wFxRate,wInAmtHKD = tmp.wInAmtHKD,wOutAmtHKD = tmp.wOutAmtHKD,
	                    wTotSettleAmtHKD = tmp.wTotSettleAmtHKD,wAmountHKD = tmp.wAmountHKD,wBFRemainHKD = tmp.wBFRemainHKD,wRtnAmtHKD = tmp.wRtnAmtHKD,wCurPenaltyHKD = tmp.wCurPenaltyHKD,
	                    wRemainAmtHKD = tmp.wRemainAmtHKD, wGuid = tmp.wGuid
	            FROM
	            	[dbo].[eIOUPenalty] ct 
	            INNER JOIN
	            	#sDataSet_SetIOUPenalty tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	DELETE [dbo].[eIOUPenalty] WHERE RowID IN (SELECT RowID FROM #sDataSet_SetIOUPenalty);
	   --     	Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	   --         SET @pErrCode = 1;
				--RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END


			DECLARE @dAgentCodeIn AS varchar(14),
				@vXML XML,
				@dYearMth AS varchar(6),
				@dCompNo int;

			IF @pActionType IN('I','U','D') BEGIN
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetIOUPenalty
				SET @sRuningIndex=1;
				DECLARE @dSyncUrl	AS nvarchar(3000);

				WHILE @sRuningIndex <= @sRecCount BEGIN
					SET @dSyncUrl = NULL;
					SELECT @dAgentCodeIn = wAgentCodeIn, 
						   @dYearMth = wYearMth, 
						   @dCompNo = wCompNo FROM #sDataSet_SetIOUPenalty WHERE wRowNum=@sRuningIndex;

					--EXEC spa.SetSettleTranGenUpdate
					--(
						/*
						@pAgentCodeIn	varchar(14),
						@pYearMth		varchar(6),
						@pCompNo		int,
						@pMainCompNo    int,
						@pErrCode		int = 0 OUTPUT,
						@pErrMsg		nvarchar(200) OUTPUT
						*/
					--)
					SELECT @vXML=
						(SELECT 
								@dAgentCodeIn		as pAgentCodeIn,
								@dYearMth			as pYearMth,
								@dCompNo			as pCompNo,
								@pMainCompNo		AS pMainCompNo									
						FOR XML RAW('Record'), ROOT('DataSet'))

					EXEC [spa].[SetQueProcs] 'SETTLEGENUPDATE', @vXML,@pErrCode OUTPUT, @pErrMsg OUTPUT

					SET @sRuningIndex = @sRuningIndex + 1;
				END
				IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);
			END	
	
			-- Return RowID affected
			--SELECT
	  --      	RowID = RowID
	  --      FROM
	  --      	#sDataSet_SetIOUPenalty
				
			SET @pRtnXML = ''
			SET @pRtnXML = (
			SELECT 
			ds.RowID
			,ds.TmpID
			FROM #sDataSet_SetIOUPenalty ds
			FOR XML RAW('Record'), ROOT('DataSet') )
	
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
