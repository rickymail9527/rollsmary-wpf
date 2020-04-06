SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****159- eRollTranDtl ****/
CREATE PROCEDURE [spa].[SetRollTranDtl]
(
	/*版面:轉碼管理,賬房轉碼*/
	@pXML		    XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pRtnTable		CHAR(1),		-- Y | N
	@pRtnRowID		BIGINT = 0 OUTPUT,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'eRollTranDtl', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT,
        
		@dXmlRowId BIGINT,
		@dAgentLineGrp AS nvarchar(10),
		@dAgentCodeIn AS varchar(14),
        @dYearMth AS varchar(6),
        @dCompNo AS INT,
		@dGuid AS VARCHAR(30),
		@vXML					XML;
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)
	        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  eRollTranDtl
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
    	wShowType = CAST('' AS VARCHAR(5)),
	    *
	INTO
	    #sDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wTranNo VARCHAR(14), wSeqNo INT, 
        wDate DATE, wShift CHAR(1), wPeriodCodeIn VARCHAR(14), wRollDateTime DATETIME2, wCashType VARCHAR(5), 
        wRolling NUMERIC(18, 4), wDailyBal NUMERIC(22, 6), wMthBal NUMERIC(22, 6), wRemark NVARCHAR(100), wSetType VARCHAR(5), 
        wUpdBy BIGINT, wUpdDt DATETIME2, wPrtPage INT, wPrtRow INT, wRollTranBal NUMERIC(22, 6), 
        wIOURefNo VARCHAR(50), wSettleInstantTranNo VARCHAR(20), wYear VARCHAR(4), wMonth VARCHAR(2), wAgentCodeIn VARCHAR(14), 
        wCageDailyBal NUMERIC(22, 6), wCageMthBal NUMERIC(22, 6), wCurrCode VARCHAR(3), wFxRate NUMERIC(12, 6), wIsMthInterestRoll CHAR(1), 
        wIsLocalCapital CHAR(1), wAuthBy BIGINT, wFxRateChip NUMERIC(12, 6), wRollingHKD NUMERIC(22, 6), wTelbSessionID VARCHAR(35), wRollSource VARCHAR(15), 
		wGuid VARCHAR(30), wSettleCurrCode VARCHAR(3), wSettleInstantRefNo VARCHAR(20), wPlaceUpdBy BIGINT, wSection INT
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
				
			-- MAIN Logic here, example here is inserting dataset to eRollTranDtl
			INSERT INTO 
				[dbo].[eRollTranDtl] WITH (ROWLOCK)(RowID,wCompNo,wCageCodeIn,wTranNo,wSeqNo,
	                wDate,wShift,wPeriodCodeIn,wRollDateTime,wCashType,
	                wRolling,wDailyBal,wMthBal,wRemark,wSetType,
	                wUpdBy,wUpdDt,wPrtPage,wPrtRow,wRollTranBal,
	                wIOURefNo,wSettleInstantTranNo,wYear,wMonth,wAgentCodeIn,
	                wCageDailyBal,wCageMthBal,wCurrCode,wFxRate,wIsMthInterestRoll,
	                wIsLocalCapital, wTelbSessionID, wFxRateChip, wRollingHKD, wRollSource, 
					wGuid, wSettleCurrCode, wSettleInstantRefNo, wPlaceUpdBy, wSection)
			SELECT
	            -- Can use dbo.fnGetAllFieldNameInTable('eRollTranDtl','','N','N','N','') to get below string
				RowID,wCompNo,wCageCodeIn,wTranNo,wSeqNo,
	                wDate,wShift,wPeriodCodeIn,wRollDateTime,wCashType,
	                wRolling,wDailyBal,wMthBal,wRemark,wSetType,
	                wUpdBy,wUpdDt,wPrtPage,wPrtRow,wRollTranBal,
	                wIOURefNo,wSettleInstantTranNo,wYear,wMonth,wAgentCodeIn,
	                wCageDailyBal,wCageMthBal,wCurrCode,wFxRate,wIsMthInterestRoll,
	                wIsLocalCapital, wTelbSessionID, wFxRateChip, wRollingHKD, ISNULL(wRollSource, ''), 
					ISNULL(wGuid,''), ISNULL(wSettleCurrCode,wCurrCode), ISNULL(wSettleInstantRefNo, ''), 
					ISNULL(wPlaceUpdBy, 0), ISNULL(wSection,1)
			FROM
				#sDataSet

			-- insert into eRollTranDtlIOU------------------------------------------
			IF (SELECT COUNT(1) FROM #sDataSet WHERE wSetType = 'KEY' AND ISNULL(wIOURefNo, '') <> '') > 0
			BEGIN
				SELECT 
				   ROW_NUMBER() OVER(ORDER BY RowID) AS wRowNum,
				   CAST(0 AS BIGINT) AS RowID,
				   wTranNo,
				   RowID AS wReferRID,
				   wIOURefNo
				INTO #sRollTranDtlIOU
				FROM #sDataSet 
				WHERE wSetType = 'KEY' AND ISNULL(wIOURefNo, '') <> ''

				SELECT @sRecCount = COUNT(*), @sRuningIndex = 1 FROM #sRollTranDtlIOU
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, 'eRollTranDtlIOU', @sRowID OUTPUT
					
					UPDATE #sRollTranDtlIOU SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
					SET @sRuningIndex = @sRuningIndex + 1;
				END  

				INSERT INTO dbo.eRollTranDtlIOU
				(
				    RowID,
				    wTranNo,
				    wReferRID,
				    wIOURefNo
				)
				SELECT RowID,
                       wTranNo,
                       wReferRID,
                       wIOURefNo 
				FROM #sRollTranDtlIOU
			END
			------------------------------------------------------------------------------------

	    END
	    ELSE IF @pActionType = 'U' BEGIN
	        -- Comment field(s) not allow to update
	        -- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE 
				ct
	        SET 
				wCompNo = tmp.wCompNo, wCageCodeIn = tmp.wCageCodeIn, wTranNo = tmp.wTranNo, 
                wSeqNo = tmp.wSeqNo, wDate = tmp.wDate, wShift = tmp.wShift, 
                wPeriodCodeIn = tmp.wPeriodCodeIn, wRollDateTime = tmp.wRollDateTime, wCashType = tmp.wCashType, 
                wRolling = tmp.wRolling, wDailyBal = tmp.wDailyBal, wMthBal = tmp.wMthBal, 
                wRemark = tmp.wRemark, wSetType = tmp.wSetType, wUpdBy = tmp.wUpdBy, 
                wUpdDt = tmp.wUpdDt, wPrtPage = tmp.wPrtPage, wPrtRow = tmp.wPrtRow, 
                wRollTranBal = tmp.wRollTranBal, wIOURefNo = tmp.wIOURefNo, 
                wSettleInstantTranNo = tmp.wSettleInstantTranNo, wYear = tmp.wYear, wMonth = tmp.wMonth, 
                wAgentCodeIn = tmp.wAgentCodeIn, wCageDailyBal = tmp.wCageDailyBal, 
                wCageMthBal = tmp.wCageMthBal, wCurrCode = tmp.wCurrCode, wFxRate = tmp.wFxRate, 
                wIsMthInterestRoll = tmp.wIsMthInterestRoll, wIsLocalCapital = tmp.wIsLocalCapital, 
                wAuthBy = tmp.wAuthBy, wFxRateChip = tmp.wFxRateChip, wRollingHKD = tmp.wRollingHKD, 
                wTelbSessionID = tmp.wTelbSessionID, wRollSource = ISNULL(tmp.wRollSource, '') , 
				wGuid = ISNULL(tmp.wGuid,'') , wSettleCurrCode = ISNULL(tmp.wSettleCurrCode, ct.wSettleCurrCode),
				wSettleInstantRefNo = ISNULL(tmp.wSettleInstantRefNo, ct.wSettleInstantRefNo), 
				ct.wPlaceUpdBy = IIF(ISNULL(tmp.wPlaceUpdBy, 0) = 0, ct.wPlaceUpdBy, tmp.wPlaceUpdBy), ct.wSection = ISNULL(tmp.wSection,ct.wSection)
        	FROM
	            [dbo].[eRollTranDtl] ct WITH (ROWLOCK)
	        INNER JOIN
	            #sDataSet tmp ON ct.RowID = tmp.RowID
	    END
	    ELSE IF @pActionType = 'D' BEGIN
	        --DELETE [dbo].[eRollTranDtl] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	        SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
	    END

		--OP#1563
		IF @pActionType IN('I', 'U') BEGIN
			UPDATE ertd
			SET 
				ertd.wIsLocalCapital = ds.wIsLocalCapital
		    FROM
				dbo.eRollTranDtl ertd WITH (ROWLOCK)
		    INNER JOIN
				#sDataSet ds ON ds.wTranNo = ertd.wTranNo
			Where ertd.wIsLocalCapital <> ds.wIsLocalCapital
		END

		IF @pActionType IN('I','U','D') BEGIN
			SELECT @sRecCount = COUNT(*) FROM #sDataSet
			SET @sRuningIndex=1;

	        WHILE @sRuningIndex <= @sRecCount BEGIN
				SELECT @dAgentCodeIn = wAgentCodeIn, 
					   @dYearMth = wYear+wMonth, 
					   @dCompNo = wCompNo,
					   @dGuid = wGuid FROM #sDataSet WHERE wRowNum=@sRuningIndex;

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
				IF (RIGHT(ISNULL(@dGuid,''), 3) <> 'TRM')
				BEGIN
					SELECT @vXML=
						(SELECT 
								@dAgentCodeIn		as pAgentCodeIn,
								@dYearMth			as pYearMth,
								@dCompNo			as pCompNo,
								@pMainCompNo		AS pMainCompNo									
						FOR XML RAW('Record'), ROOT('DataSet'))

					EXEC [spa].[SetQueProcs] 'SETTLEGENUPDATE', @vXML,@pErrCode OUTPUT, @pErrMsg OUTPUT
				END 

				SET @sRuningIndex = @sRuningIndex + 1;
			END
			IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);
		END
        
        IF @pActionType IN ('I','U','D') BEGIN
        	UPDATE ds
				SET wShowType = rt.wShowType
            FROM
            	#sDataSet ds
            INNER JOIN
            	eRollTran rt ON ds.wTranNo = rt.wTranNo
                
			SELECT @sRecCount = COUNT(*) FROM #sDataSet
			SET @sRuningIndex=1;
			DECLARE @dSyncUrl	AS nvarchar(3000);
			WHILE @sRuningIndex <= @sRecCount BEGIN
				SELECT @dSyncUrl = NULL, @dAgentCodeIn = '', @dAgentLineGrp = '';
				SELECT @dAgentCodeIn = wAgentCodeIn, @dXmlRowId=RowID FROM #sDataSet WHERE wRowNum=@sRuningIndex;
				SELECT TOP 1 @dAgentLineGrp = wLineGrp FROM dbo.mAgent WHERE wAgentCodeIn = @dAgentCodeIn;
	        	SET @dAgentLineGrp = ISNULL(@dAgentLineGrp, '')

				SELECT TOP 1 @dSyncUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_URL_' + @dAgentLineGrp;
				IF @dSyncUrl IS NOT NULL BEGIN
					SELECT @vXML=
						(SELECT @pMainCompNo		AS pCompMainNo,
								'eRollTranDtl'		AS pTableName,
								@dXmlRowId			AS pRowId,
								@pActionType		AS pActionType,
								@dAgentLineGrp		AS pAgentLineGrp,
								'DEFAULT'			AS pSyncType,
								0					AS pIsPostNow
						FOR XML RAW('Record'), ROOT('DataSet'))
					EXEC [spa].[SetQueProcs] 'SYOTHGRP', @vXML, @pErrCode OUTPUT, @pErrMsg OUTPUT
				END
				SET @sRuningIndex = @sRuningIndex + 1;
			END
			IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);
		END
	
		--output RowID
		SELECT TOP 1 @pRtnRowID = RowID FROM #sDataSet;
	
	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END

			
		-- Return RowID affected
        IF @pRtnTable = 'Y' BEGIN
			SELECT
		        RowID = RowID
	    	FROM
	        	#sDataSet
        END
			
    	DROP TABLE #sDataSet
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
