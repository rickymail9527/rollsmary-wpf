SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****109- eBFTran ****/
	 CREATE PROCEDURE [spa].[SetBFTran]
	(
		/*
			版面:月結-->積分累數管理,月結-->積分調整管理
			Remark:這個sp是在SetProcessBFTran和SetProcessBFTranTransfer調用到的,積分調整eBFTran加上了字段wIsTransfer('Y','N')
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
	        @sThisTableName			VARCHAR(50) = 'eBFTran', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		--edmx 
		--SELECT @sRowID AS RowID
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eBFTran
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wPeriodCodeIn varchar(14),wDate date,
	                    wShift char(1),wCurDateTime datetime2(7),wTranNo varchar(14),wAgentCodeIn varchar(14),wFrAgentCodeIn varchar(14),
	                    wCurrCode char(3),wInAmt numeric(18, 4),wOutAmt numeric(18, 4),wExpirePeriod varchar(8),wActionType varchar(5),
	                    wItemGrp varchar(15),wRemark nvarchar(150),wTotSetAmt numeric(18, 4),wLastSettleDate date,wStatus char(1),
	                    wUpdBy bigint,wUpdDt datetime2(7),wSettleTranNo varchar(14),wPeriodCodeIn_Process varchar(14),wBFRID bigint,
	                    wSettleInstantTranNo varchar(14),wFxRate numeric(12, 6),wInAmtHKD numeric(18, 4),wOutAmtHKD numeric(18, 4),wTotSetAmtHKD numeric(18, 4),
	                    wExpGroup varchar(10),wGuid varchar(30),wPointType varchar(20),wMonthlyInterestRID bigint,wIsTransfer char(1)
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
				
				-- MAIN Logic here, example here is inserting dataset to eBFTran
				INSERT INTO 
					[dbo].[eBFTran](RowID,wCompNo,wCageCodeIn,wPeriodCodeIn,wDate,
	                    wShift,wCurDateTime,wTranNo,wAgentCodeIn,wFrAgentCodeIn,
	                    wCurrCode,wInAmt,wOutAmt,wExpirePeriod,wActionType,
	                    wItemGrp,wRemark,wTotSetAmt,wLastSettleDate,wStatus,
	                    wUpdBy,wUpdDt,wSettleTranNo,wPeriodCodeIn_Process,wBFRID,
	                    wSettleInstantTranNo,wFxRate,wInAmtHKD,wOutAmtHKD,wTotSetAmtHKD,
	                    wExpGroup,wGuid,wPointType,wMonthlyInterestRID,wIsTransfer)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eBFTran','','N','N','N','') to get below string
					RowID,wCompNo,wCageCodeIn,wPeriodCodeIn,wDate,
	                    wShift,wCurDateTime,CONVERT(VARCHAR(14),RowID),wAgentCodeIn,wFrAgentCodeIn,
	                    wCurrCode,wInAmt,wOutAmt,wExpirePeriod,wActionType,
	                    wItemGrp,wRemark,wTotSetAmt,wLastSettleDate,wStatus,
	                    wUpdBy,wUpdDt,wSettleTranNo,wPeriodCodeIn_Process,wBFRID,
	                    wSettleInstantTranNo,wFxRate,wInAmtHKD,wOutAmtHKD,wTotSetAmtHKD,
	                    wExpGroup,wGuid,ISNULL(wPointType, 'NORMAL'),wMonthlyInterestRID,wIsTransfer
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eBFTran','','N','N','Y','tmp') to get below string
						wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wPeriodCodeIn = tmp.wPeriodCodeIn,wDate = tmp.wDate,wShift = tmp.wShift,
	                    wCurDateTime = tmp.wCurDateTime,wTranNo = tmp.wTranNo,wAgentCodeIn = tmp.wAgentCodeIn,wFrAgentCodeIn = tmp.wFrAgentCodeIn,wCurrCode = tmp.wCurrCode,
	                    wInAmt = tmp.wInAmt,wOutAmt = tmp.wOutAmt,wExpirePeriod = tmp.wExpirePeriod,wActionType = tmp.wActionType,wItemGrp = tmp.wItemGrp,
	                    wRemark = tmp.wRemark,wTotSetAmt = tmp.wTotSetAmt,wLastSettleDate = tmp.wLastSettleDate,wStatus = tmp.wStatus,wUpdBy = tmp.wUpdBy,
	                    wUpdDt = tmp.wUpdDt,wSettleTranNo = tmp.wSettleTranNo,wPeriodCodeIn_Process = tmp.wPeriodCodeIn_Process,wBFRID = tmp.wBFRID,wSettleInstantTranNo = tmp.wSettleInstantTranNo,
	                    wFxRate = tmp.wFxRate,wInAmtHKD = tmp.wInAmtHKD,wOutAmtHKD = tmp.wOutAmtHKD,wTotSetAmtHKD = tmp.wTotSetAmtHKD,wExpGroup = tmp.wExpGroup,wGuid = tmp.wGuid,
						wPointType = tmp.wPointType, wMonthlyInterestRID = tmp.wMonthlyInterestRID, wIsTransfer = tmp.wIsTransfer
	            FROM
	            	[dbo].[eBFTran] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eBFTran] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            --SET @pErrCode = 1;
				--RAISERROR ('Deleted operation is not allowed', 16, 1);

				--这里還需要刪除eBFTranSettle的操作，月結-->積分累數管理，消費-->欠前消費管理都會用到

				DECLARE @sBFTran TABLE (
	    	        RowID		BIGINT,
					wOutAmt     NUMERIC(18,4)
	            )

				DECLARE @sBFTranSettle TABLE (
	    	        RowID		BIGINT,
					wBFRID      BIGINT,
					wAmount     NUMERIC(18,4),
					wAmountHKD  NUMERIC(18,4)
	            )

				DECLARE @sBFTranRtn TABLE (
	    	        wBFRID		BIGINT,
					wSettleDate      DATE
	            )

				INSERT INTO @sBFTran(RowID,wOutAmt)
				SELECT RowID,wOutAmt FROM eBFTran 
				WHERE RowID IN (SELECT RowID FROM #sDataSet) AND wOutAmt > 0 AND RowID<>0

				DELETE [dbo].[eBFTran] WHERE RowID IN (SELECT RowID FROM #sDataSet);
				
				INSERT INTO @sBFTranSettle(RowID,wBFRID,wAmount,wAmountHKD)
				SELECT RowID,wBFRID,wAmount,wAmountHKD 
				FROM eBFTranSettle
				WHERE wSettleRID IN (SELECT RowID FROM @sBFTran)

				INSERT INTO @sBFTranRtn(wBFRID,wSettleDate)
				SELECT sd.wBFRID,MAX(s.wDate)
				FROM [dbo].[eBFTranSettle] sd
				LEFT JOIN [dbo].[eBFTran] s ON s.RowID = sd.wSettleRID
				WHERE sd.wSettleRID NOT IN (SELECT RowID FROM @sBFTran) 
			    GROUP BY sd.wBFRID

				UPDATE
				    bf
				SET wTotSetAmt = wTotSetAmt -bts.wAmount, wTotSetAmtHKD = wTotSetAmtHKD - bts.wAmountHKD,
				    wLastSettleDate = btn.wSettleDate,wStatus = (CASE WHEN bf.wInAmt = wTotSetAmt -bts.wAmount THEN 'C' ELSE 'O' END)
				FROM 
				    [dbo].[eBFTran] bf
				INNER JOIN 
				    @sBFTranSettle bts ON bf.RowID = bts.wBFRID
				LEFT JOIN @sBFTranRtn btn ON bf.RowID = btn.wBFRID

				DELETE [dbo].[eBFTranSettle] WHERE RowID IN (SELECT RowID FROM @sBFTranSettle);
	        END

			DECLARE @dAgentCodeIn AS varchar(14),
				@vXML XML,
				@dYearMth AS varchar(6),
				@dCompNo int;

			IF @pActionType IN('I','U','D') BEGIN
				SELECT @sRecCount = COUNT(*) FROM #sDataSet
				SET @sRuningIndex=1;
				DECLARE @dSyncUrl	AS nvarchar(3000);

				WHILE @sRuningIndex <= @sRecCount BEGIN
					SET @dSyncUrl = NULL;
					SELECT @dAgentCodeIn = wAgentCodeIn, 
						   @dYearMth = dbo.fnGetPeriodCodeInYearMth(wPeriodCodeIn_Process, 'N','N'), 
						   @dCompNo = wCompNo FROM #sDataSet WHERE wRowNum=@sRuningIndex;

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
