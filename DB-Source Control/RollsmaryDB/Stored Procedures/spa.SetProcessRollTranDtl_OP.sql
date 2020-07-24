SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessRollTranDtl_OP]
(
   --- For營運, 調用到  [spa].[eRollTranRecordInsertXML_OP]
	@pXML				XML,
	@pActionType		CHAR(1), -- I/U/D
	@pMainCompNo		INT,
	@pNonceToken		VARCHAR(64), 
	@pErrCode			INT = 0 OUTPUT,
	@pErrMsg			NVARCHAR(200) OUTPUT,
	@pNewTran			INT = 0 OUTPUT,
	@pRollTranDtlRID	BIGINT OUTPUT,
	@pRollTranRID	    BIGINT OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
		@sCompNo				INT,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT,
		@sRtnCodeLog			INT,
		@sLogInfo				nvarchar(4000)='',
	    @sErrMessageLog			NVARCHAR(4000);
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)
	--select * from     @sReturnRowID; return;    
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	 
	DECLARE @tbl TABLE(
		RowID                 bigint              NULL,
		wCompNo               int                 NULL,
		wCageCodeIn           varchar(14)         NULL,
		wTranNo               varchar(14)         NULL,
		wSeqNo                int                 NULL,
		wDate                 date                NULL,
		wShift                char(1)             NULL,
		wRollDateTime         datetime2           NULL,
		wCashType             varchar(5)          NULL,
		wRolling              decimal(22,4)       NULL,
		wDailyBal             decimal(22,4)       NULL,
		wMthBal               decimal(22,4)       NULL,
		wRemark               nvarchar(100)       NULL,
		wSetType              varchar(5)          NULL,
		wUpdBy                bigint              NULL,
		wUpdDt                datetime2           NULL,
		wPrtPage              int                 NULL,
		wPrtRow               int                 NULL,
		wYear                 varchar(4)          NULL,
		wMonth                varchar(2)          NULL,
		wIOURefNo             varchar(50)         NULL,
		wCardCode             nvarchar(5)         NULL,
		wTelbSessionID		  BIGINT			  NULL,
		wPeriodCodeIn         char(14)            NULL,
		wCurrCode             varchar(3)          NULL,
		wFxRate               decimal(12,6)       NULL,
		wSettleInstantTranNo  varchar(20)         NULL,
		wCounter              varchar(2)          NULL,
		wAgentStaffName       nvarchar(50)        NULL,
		wRollTranRolling      decimal(22,4)       NULL,
		wCustType			  CHAR(1)			  NULL,
		wAgentCodeIn          varchar(14)         NULL,
		wAgentCode            nvarchar(20)        NULL,
		wAgentCode_Old        nvarchar(20)        NULL,
		wAgentCode_Src        nvarchar(20)        NULL,
		wCName                nvarchar(30)        NULL,
		wAgentCode_Display    nvarchar(30)        NULL,
		wLineGrp              nvarchar(10)        NULL,
		wSort1                nvarchar(20)        NULL,
		wSort2                nvarchar(20)        NULL,
		wSort3                nvarchar(20)        NULL,
		wCageCName            nvarchar(30)        NULL,
		wCashAmt              decimal(18,4)       NULL,
		wCapitalAmt           decimal(18,4)       NULL,
		wIOUAmt               decimal(18,4)       NULL,
		wCIOUAmt              decimal(18,4)       NULL,
		wMIOAmt               DECIMAL(18,4)       NULL,
		wCashRatioAmt         decimal(18,4)       NULL,
		wCapitalRatioAmt      decimal(18,4)       NULL,
		wIOURatioAmt          decimal(18,4)       NULL,
		wCIOURatioAmt         decimal(18,4)       NULL,
		wMIORatioAmt          DECIMAL(18,4)       NULL,
		wCashRatio            decimal(18,4)       NULL,
		wCapitalRatio         decimal(18,4)       NULL,
		wIOURatio             decimal(18,4)       NULL,
		wCIOURatio            decimal(18,4)       NULL,
		wMIORatio             DECIMAL(18,4)       NULL,
		wUpdCName             nvarchar(30)        NULL,
		wCageDailyBal         decimal(22,4)       NULL,
		wCageMthBal           decimal(22,4)       NULL,
		wIsGrpFirst           char(1)             NULL,
		wIsCageFirst          char(1)             NULL,
		wInDateTime           datetime2           NULL,
		wOutDateTime          datetime2           NULL,
		wCustWinLoss          decimal(22,4)       NULL,
		wRefNoOperate         varchar(200)        NULL,
		wRefNoForeign         varchar(200)        NULL,
		wRefNoBPlay           varchar(200)        NULL,
		wIsMthInterestRoll    char(1)             NULL,
		wIsLocalCapital       char(1)             NULL,
		wChipCode             varchar(10)         NULL,
		wAuthBy               bigint              NULL,
		wRowNum				  bigint			  NULL,
		wYearMth			  varchar(6)          NULL,
		wPlayType			  varchar(10)		  NULL,
		wRollSource			  varchar(15)		  NULL,
		wOperateTranDtlXML			  nvarchar(max)		  NULL,
		wGuid				  VARCHAR(30)		  NULL,
		wSettleCurrCode		  VARCHAR(3)		  NULL		
		);
   
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	 
	--  mLevelSet
	INSERT INTO @tbl(wRowNum, RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wRollDateTime, wCashType, wRolling, wDailyBal, wMthBal, wRemark, wSetType, wUpdBy, wUpdDt
		,wPrtPage, wPrtRow, wYear, wMonth, wIOURefNo, wCardCode, wPeriodCodeIn, wCurrCode, wFxRate, wSettleInstantTranNo, wCounter, wAgentStaffName, wRollTranRolling, wAgentCodeIn
		,wAgentCode, wAgentCode_Old, wAgentCode_Src, wCName, wAgentCode_Display, wLineGrp, wSort1, wSort2, wSort3, wCageCName, wCashAmt, wCapitalAmt, wIOUAmt, wCIOUAmt, wMIOAmt, wCashRatioAmt
		,wCapitalRatioAmt, wIOURatioAmt, wCIOURatioAmt, wMIORatioAmt, wCashRatio, wCapitalRatio, wIOURatio, wCIOURatio, wMIORatio, wUpdCName, wCageDailyBal, wCageMthBal, wIsGrpFirst, wIsCageFirst, wInDateTime
		,wOutDateTime, wCustWinLoss, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wIsMthInterestRoll, wIsLocalCapital, wChipCode, wAuthBy, wPlayType, wRollSource, wOperateTranDtlXML,wGuid,wSettleCurrCode)
	SELECT ROW_NUMBER() OVER(ORDER BY RowID), 
	    RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wRollDateTime, wCashType, wRolling, wDailyBal, wMthBal, wRemark, wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wYear
		,wMonth, wIOURefNo, wCardCode, wPeriodCodeIn, wCurrCode, wFxRate, wSettleInstantTranNo, wCounter, wAgentStaffName, wRollTranRolling, wAgentCodeIn, wAgentCode, wAgentCode_Old
		,wAgentCode_Src, wCName, wAgentCode_Display, wLineGrp, wSort1, wSort2, wSort3, wCageCName, wCashAmt, wCapitalAmt, wIOUAmt, wCIOUAmt, wMIOAmt, wCashRatioAmt, wCapitalRatioAmt, wIOURatioAmt
		,wCIOURatioAmt, wMIORatioAmt, wCashRatio, wCapitalRatio, wIOURatio, wCIOURatio, wMIORatio, wUpdCName, wCageDailyBal, wCageMthBal, wIsGrpFirst, wIsCageFirst, wInDateTime, wOutDateTime, wCustWinLoss
		,wRefNoOperate, wRefNoForeign, wRefNoBPlay, wIsMthInterestRoll, wIsLocalCapital, wChipCode, wAuthBy, wPlayType, wRollSource,wOperateTranDtlXML,wGuid,wSettleCurrCode
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint, wCompNo int, wCageCodeIn varchar(14), wTranNo varchar(14), wSeqNo int, wDate date, wShift char(1), wRollDateTime datetime2, wCashType varchar(5)
		,wRolling decimal(22,4), wDailyBal decimal(22,4), wMthBal decimal(22,4), wRemark nvarchar(100), wSetType varchar(5), wUpdBy bigint, wUpdDt datetime2, wPrtPage int, wPrtRow int
		,wYear varchar(4), wMonth varchar(2), wIOURefNo varchar(50), wCardCode nvarchar(5), wPeriodCodeIn varchar(14), wCurrCode varchar(3), wFxRate decimal(12,6), wSettleInstantTranNo varchar(20)
		,wCounter varchar(2), wAgentStaffName nvarchar(50), wRollTranRolling decimal(22,4), wAgentCodeIn varchar(14), wAgentCode nvarchar(20), wAgentCode_Old nvarchar(20)
		,wAgentCode_Src nvarchar(20), wCName nvarchar(30), wAgentCode_Display nvarchar(30), wLineGrp nvarchar(10), wSort1 nvarchar(20), wSort2 nvarchar(20), wSort3 nvarchar(20)
		,wCageCName nvarchar(30), wCashAmt decimal(18,4), wCapitalAmt decimal(18,4), wIOUAmt decimal(18,4), wCIOUAmt decimal(18,4), wMIOAmt decimal(18,4), wCashRatioAmt decimal(18,4)
		,wCapitalRatioAmt decimal(18,4), wIOURatioAmt decimal(18,4), wCIOURatioAmt decimal(18,4), wMIORatioAmt decimal(18,4), wCashRatio decimal(18,4), wCapitalRatio decimal(18,4), wIOURatio decimal(18,4)
		,wCIOURatio decimal(18,4) ,wMIORatio decimal(18,4), wUpdCName nvarchar(30), wCageDailyBal decimal(22,4), wCageMthBal decimal(22,4), wIsGrpFirst char(1), wIsCageFirst char(1), wInDateTime datetime2
		,wOutDateTime datetime2, wCustWinLoss decimal(22,4), wRefNoOperate varchar(200), wRefNoForeign varchar(200), wRefNoBPlay varchar(200), wIsMthInterestRoll char(1)
		,wIsLocalCapital char(1), wChipCode varchar(10), wAuthBy bigint, wPlayType varchar(10), wRollSource VARCHAR(15),wOperateTranDtlXML nvarchar(max),wGuid VARCHAR(30),wSettleCurrCode VARCHAR(3)
	)
	
	SELECT TOP 1 @sCompNo = wCompNo FROM @tbl WHERE wCompNo IS NOT NULL;
	BEGIN TRY
		--Carey For Zero Rolling
		DECLARE @sContext_info varbinary(128)
		SET @sContext_info = cast('SetProcessRollTranDtl' as varbinary(128))
		SET Context_info @sContext_info

		DECLARE @sRollTranDtlXml    XML,
				@sOperateTranDtlXml XML,
				@vXML				XML;
		-- Try to make the transaction scope as small as possible to reduce locking	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
		-- Set RowID by Sequence
		DECLARE @dCompNo AS INT, @dCageCodeIn AS VARCHAR(14), @dTranNo AS varchar(14), @dDate AS date, @dShift AS char(1), @dPeriodCodeIn AS varchar(14), @dRollDateTime AS datetime2, @dAgentCodeIn AS varchar(14)
			,@dShift4RollTran AS varchar(14), @dAgentLineGrp AS nvarchar(10), @dXmlLineGrp AS nvarchar(10), @dXmlRowId AS bigint, @dXmlAgentCode AS nvarchar(20)
			,@dXmlCardCode AS nvarchar(5), @dXmlRolling AS decimal(22,4), @dXmlSetType AS varchar(5),@dSyncUrl	AS nvarchar(3000);
		SELECT @sRecCount = COUNT(*) FROM @tbl
		WHILE @sRuningIndex <= @sRecCount
		BEGIN
		    SET @dSyncUrl = NULL;
			SELECT @dCompNo = wCompNo, @dCageCodeIn = wCageCodeIn, @dTranNo = wTranNo FROM @tbl WHERE wRowNum = @sRuningIndex;
			IF @dTranNo = '0'
			BEGIN
				SELECT @dDate = cs.wDate, @dShift = cs.wShift, @dPeriodCodeIn = sp.wPeriodCodeIn
					FROM eCompShift AS cs
							INNER JOIN	mSettlePeriod sp ON cs.wCompNo = sp.wCompNo AND cs.wCageCodeIn = sp.wCageCodeIn AND cs.wDate BETWEEN sp.wStartDate AND sp.wEndDate
					WHERE cs.wCompNo = @dCompNo AND cs.wCageCodeIn = @dCageCodeIn AND cs.wComplete = 0
					ORDER BY cs.wDate DESC, cs.wShift DESC;

				IF @dPeriodCodeIn IS NOT NULL
					UPDATE @tbl SET wDate = ISNULL(@dDate, wDate), wShift = @dShift, wPeriodCodeIn = @dPeriodCodeIn WHERE wRowNum = @sRuningIndex;
			END
			SET @sRollTranDtlXml = '';
			SET @sOperateTranDtlXml = '';
			SELECT @sRollTranDtlXml = (SELECT * FROM @tbl WHERE wRowNum = @sRuningIndex FOR XML RAW('Record'), ROOT('DataSet'));
			SELECT @sOperateTranDtlXml = CONVERT(XML,wOperateTranDtlXML) FROM @tbl WHERE wRowNum = @sRuningIndex;
			INSERT INTO @tbl (RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wRollDateTime, wCashType, wRolling, wDailyBal, wMthBal, wCageDailyBal, wCageMthBal, wRemark
				,wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wCardCode, wTelbSessionID, wPeriodCodeIn, wYearMth, wCurrCode, wChipCode, wCounter, wRollTranRolling, wCustType, wAgentCodeIn
				,wAgentCode, wCName, wCageCName, wCashAmt, wCapitalAmt, wIOUAmt, wCIOUAmt, wMIOAmt, wCashRatioAmt, wCapitalRatioAmt, wIOURatioAmt, wCIOURatioAmt, wMIORatioAmt, wCashRatio, wCapitalRatio
				,wIOURatio , wCIOURatio, wMIORatio, wUpdCName, wRollSource,wGuid)		
			EXEC [spa].[eRollTranRecordInsertXML_OP]
			--( 
				@pSessionInfo		= '',
				@pRowCompNo			= @pMainCompNo,
				@pVwRollTranDtlXML	= @sRollTranDtlXml,
				@pOperateTranDtlXML = @sOperateTranDtlXml,
				@pRtnCode			= @pErrCode		OUTPUT,
				@pErrMessage		= @pErrMsg		OUTPUT,
				@pNewTran			= @pNewTran		OUTPUT,
				@pRollTranDtlRID	= @pRollTranDtlRID OUTPUT,
				@pRollTranRID       = @pRollTranRID OUTPUT;
			--)
			IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);
				
			SELECT @dXmlRowId = RowID, @dCompNo = wCompNo, @dCageCodeIn = wCageCodeIn, @dAgentCodeIn = wAgentCodeIn, @dRollDateTime = wRollDateTime, @dPeriodCodeIn = wPeriodCodeIn, @dXmlLineGrp = wLineGrp
					,@dXmlAgentCode = wAgentCode, @dXmlCardCode = wCardCode, @dXmlRolling = wRolling, @dXmlSetType = wSetType
				FROM @tbl WHERE wRowNum IS NULL;

			IF @dXmlRowId IS NOT NULL
			BEGIN
				IF ISNULL(@dTranNo, '0') <> '0'
				BEGIN
					EXEC util.spzRecalRollTranDailyAndMonthlyBal
					--(
						@pFRollDateTime = @dRollDateTime,
						@pCompNo		= @dCompNo,
						@pAgentCodeIn	= @dAgentCodeIn,
						@pRun			= 1
					--)

					SELECT TOP 1 @dShift4RollTran = wTranNo FROM dbo.eRollTranDtl WHERE wPeriodCodeIn = @dPeriodCodeIn;
					IF @dShift4RollTran IS NOT NULL
					BEGIN							
						DELETE eRollTranDtlRatio WHERE wReferRid IN (SELECT RowId FROM eROllTranDtl WHERE wTranNo = @dShift4RollTran AND wShift = '4');
						DELETE eRollTranDtl WHERE wTranNo = @dShift4RollTran AND wShift = '4';
						DELETE eROllTran WHERE wTranNo = @dShift4RollTran AND wSHift = '4';
					END

					SELECT TOP 1 @dAgentLineGrp = wLineGrp FROM dbo.mAgent WHERE wAgentCodeIn = @dAgentCodeIn;
					SET @dAgentLineGrp = ISNULL(@dAgentLineGrp, @dXmlLineGrp);
					--EXEC spa.SynRecToOthLineGrp
					--(
						/*
						@pCompMainNo	 = @pMainCompNo,
						@pTableName		 = 'vwRollTranDtl',
						@pRowId			 = @dXmlRowId,
						@pActionType	 = 'I', -- I/U/D
						@pAgentLineGrp	 = @dAgentLineGrp,
						@pSyncType		 = 'DEFAULT',  --'DEFAULT', 'PHOTOONLY', 'AGENTONLY'
						@pIsPostNow		 = 0,
						@pErrCode		 = @pErrCode OUTPUT,
						@pErrMsg		 = @pErrMsg OUTPUT
						*/
					--)
					SELECT TOP 1 @dSyncUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_URL_' + @dAgentLineGrp;
					IF @dSyncUrl IS NOT NULL
					BEGIN
						SELECT @vXML=
							(SELECT @pMainCompNo		AS pCompMainNo,
									'vwRollTranDtl'		AS pTableName,
									@dXmlRowId			AS pRowId,
									'I'					AS pActionType,
									@dAgentLineGrp		AS pAgentLineGrp,
									'DEFAULT'			AS pSyncType,
									0					AS pIsPostNow
							FOR XML RAW('Record'), ROOT('DataSet'))
						EXEC [spa].[SetQueProcs] 'SYOTHGRP', @vXML,@pErrCode OUTPUT, @pErrMsg OUTPUT
						IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);
						--// Send Message to CRM API 有潛質客人
					END
				END
			END
			ELSE
			BEGIN
				SET @sLogInfo = CONVERT(VARCHAR(23),@dRollDateTime, 121) + ',' + @dXmlAgentCode + ',' + @dXmlCardCode + ',' + @dAgentCodeIn + ',' + CAST(@dXmlRolling AS varchar(30))
					+ ',' + @dXmlSetType;
				EXEC spa.WriteErrorLog
				--(
					@pMainCompNo  = @pMainCompNo,
					@pCompNo	  = @sCompNo,
					@pLogCode     = 'INSERTVwRollTranDtl',  -- Name of stored procedure or predined event code
					@pLogInfo     = @sLogInfo, -- User define log message
					@pRtnCode     = @sRtnCodeLog OUTPUT,
					@pErrMsg	  = @sErrMessageLog OUTPUT
				--)
			END

			INSERT INTO @sReturnRowID (RowID) VALUES (@dXmlRowId);
			DELETE FROM @tbl WHERE wRowNum IS NULL;
	        SET @sRuningIndex = @sRuningIndex + 1;
		END
	    
	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END
		
		SELECT RowID = RowID FROM @sReturnRowID;
	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100);

		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	    
		IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
		IF @pErrCode = 999
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @sCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	EXEC sp_xml_removedocument @sDocHandle
END
GO
