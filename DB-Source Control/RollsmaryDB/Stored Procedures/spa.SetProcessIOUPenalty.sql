SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/****1- vwIOUPenalty ****/
	 CREATE PROCEDURE [spa].[SetProcessIOUPenalty]
	(
	    @pXML		    XML,
		@pXMLDtl		XML,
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
	        @sThisTableName			VARCHAR(50) = 'eIOUPenalty', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT

	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		--a.RowID, a.wCompNo, a.wCageCodeIn, a.wDate, a.wShift, a.wCurDateTime, a.wPeriodCodeIn, a.wTranNo, a.wAgentCodeIn, a.wCurrCode,a.wFxRate,a.wInAmt,

		--			   a.wOutAmt, a.wSettleTranNo, a.wTotSettleAmt, a.wItemType, a.wRemark, a.wUpdBy, a.wUpdDt, a.wRefNo, a.wIOURid, a.wCreateDate, 
		--			   a.wAmount, a.wCreditDays, a.wPenaltyStartDate, a.wBFRemain, a.wRtnAmt, a.wRtnDate, a.wPenaltyDays, a.wPenaltyRate, a.wCurPenalty
		--			   , a.wRemainAmt, a.wDisable_Permanent, a.wDisable_Current, a.wStatus, a.wActionType, a.wLastSettleDate, a.wPenaltyRID, a.wSystem, 
		--			   a.wYearMth, a.wLastGenDate
		DECLARE @sReturnIOUPenalty TABLE
		(
			RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wDate DATETIME, wShift CHAR(1), wCurDateTime DATETIME, wPeriodCodeIn VARCHAR(14), wTranNo VARCHAR(14), 
				wAgentCodeIn varchar(14),wCurrCode VARCHAR(3),wFxRate NUMERIC(12,6), wInAmt NUMERIC(18,4), wInAmtHKD NUMERIC(18,4), wOutAmt NUMERIC(18,4), wOutAmtHKD NUMERIC(18,4), 
				wSettleTranNo NVARCHAR(15), wTotSettleAmt NUMERIC(18,4), wTotSettleAmtHKD NUMERIC(18,4), wItemType NVARCHAR(15), wRemark NVARCHAR(500), wUpdBy BIGINT, 
				wUpdDt DATETIME, wRefNo VARCHAR(15), wIOURid BIGINT, wCreateDate DATETIME, wAmount NUMERIC(18,4), wAmountHKD NUMERIC(18,4), wCreditDays INT, wPenaltyStartDate DATETIME, 
				wBFRemain NUMERIC(18,4), wBFRemainHKD NUMERIC(18,4), wRtnAmt NUMERIC(18,4), wRtnAmtHKD NUMERIC(18,4),
				wRtnDate DATETIME, wPenaltyDays INT, wPenaltyRate NUMERIC(18,4), wCurPenalty NUMERIC(18,4), wCurPenaltyHKD NUMERIC(18,4), wRemainAmt NUMERIC(18,4), wRemainAmtHKD NUMERIC(18,4), 
				wDisable_Permanent SMALLINT, wDisable_Current SMALLINT, wStatus NVARCHAR(10), 
				wActionType VARCHAR(10), wLastSettleDate DATETIME, wPenaltyRID BIGINT, wSystem VARCHAR(1), wYearMth VARCHAR(6), wLastGenDate DATETIME,wPenaltyRemark NVARCHAR(MAX)
				--, wMType VARCHAR(10), wSettleType VARCHAR(10),
				--wInAmtHKD NUMERIC(18,4), wOutAmtHKD NUMERIC(18,4))
		)

		--RowID, wPenaltyRID, wYearMth, wDate, wIOURid, wBFRemain, wRtnAmt, wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty, wRemainAmt, wStatus, wUpdBy, wUpdDt, wType,wRecordState, wMType
		DECLARE @sReturnIOUPenaltyDtl TABLE
		(
			RowID BIGINT, wPenaltyRID BIGINT, wYearMth VARCHAR(6), 
			wDate DATETIME, wIOURid BIGINT,--wCurrCode NVARCHAR(5),wFxRate NUMERIC(18,4),
			wBFRemain NUMERIC(18,4), --wBFRemainHKD NUMERIC(18,4), 
			wRtnAmt NUMERIC(18,4),wRtnDate DATETIME, wPenaltyDays INT, --wRtnAmtHKD NUMERIC(18,4),
			wPenaltyRate NUMERIC(18,4), wCurPenalty NUMERIC(18,4), --wCurPenaltyHKD NUMERIC(18,4), 
			wRemainAmt NUMERIC(18,4), --wRemainAmtHKD NUMERIC(18,4),
			wStatus VARCHAR(5), wUpdBy BIGINT, wUpdDt DATETIME, wType VARCHAR(5),wRecordState INT, wMType VARCHAR(10)
		)

	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';

	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	    --  eIOUPenalty
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSetProcess
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompLocation varchar(50),wCompLocationGrp varchar(15),wCompNo int,wCageCodeIn varchar(14),
	                    wDate date,wShift char(1),wCurDateTime datetime2(7),wPeriodCodeIn varchar(14),wTranNo varchar(14),
	                    wAgentCodeIn varchar(14),wIOURid bigint,wRefNo varchar(15),wCreateDate date,wAmount numeric(18, 4),
	                    wAmountHKD numeric(18, 4),wCreditDays int,wPenaltyStartDate date,wBFRemain numeric(18, 4),wBFRemainHKD numeric(18, 4),
	                    wCompCurrCode varchar(3),wCurrCode varchar(3),wFxRate numeric(12, 6),wRtnAmt numeric(18, 4),wRtnAmtHKD numeric(18, 4),
	                    wRtnDate date,wPenaltyDays int,wPenaltyRate numeric(18, 4),wCurPenalty numeric(18, 4),wCurPenaltyHKD numeric(18, 4),
	                    wRemainAmt numeric(18, 4),wRemainAmtHKD numeric(18, 4),wDisable_Permanent smallint,wDisable_Current smallint,wInAmt numeric(18, 4),
	                    wInAmtHKD numeric(18, 4),wOutAmt numeric(18, 4),wOutAmtHKD numeric(18, 4),wSettleTranNo varchar(14),wTotSettleAmt numeric(18, 4),
	                    wTotSettleAmtHKD numeric(18, 4),wItemType varchar(15),wRemark nvarchar(500),wUpdBy bigint,wUpdDt datetime2(7),
	                    wStatus char(1),wActionType varchar(10),wLastSettleDate date,wPenaltyRID bigint,wSystem varchar(1),
	                    wOutstandAmt numeric(19, 4),wOutstandAmtHKD numeric(19, 4),wCompCName nvarchar(30),wCompEName nvarchar(40),wCompSeq int,
	                    wUpdCName nvarchar(30),wUpdEName nvarchar(40),wAgentCode nvarchar(20),wAgentCName nvarchar(30),wAgentEName nvarchar(40),
	                    wLineGrp nvarchar(10),wViewGrp varchar(50),wAgentCode_Display nvarchar(30),wYearMth varchar(6),wUpdExpItem int,
	                    wDisable_CurrentSign varchar(1),wDisable_PermanentSign varchar(1),wPen_YearMth varchar(6),wPen_RefNo varchar(15),wPen_PenaltyDay int,
	                    wPen_PenaltyRate numeric(18, 4),wPen_CurPenalty numeric(18, 4),wPen_OutstandAmt numeric(19, 4),wPen_CurPenaltHKDy numeric(18, 4),wPen_OutstandAmtHKD numeric(19, 4),
	                    wMType varchar(5),wSettleType varchar(10)
	    )

		EXEC sp_xml_removedocument @sDocHandle

		EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXMLDtl

		SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSetProcessDtl
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wPenaltyRID bigint,wYearMth varchar(6),wDate date,wIOURid bigint,
	                    wCurrCode varchar(3),wFxRate numeric(12, 6),wBFRemain numeric(18, 4),wBFRemainHKD numeric(18, 4),wRtnAmt numeric(18, 4),
	                    wRtnAmtHKD numeric(18, 4),wRtnDate date,wPenaltyDays int,wPenaltyRate numeric(18, 4),wCurPenalty numeric(18, 4),
	                    wCurPenaltyHKD numeric(18, 4),wRemainAmt numeric(18, 4),wRemainAmtHKD numeric(18, 4),wStatus char(1),wUpdBy bigint,
	                    wUpdDt datetime2(7),wType varchar(5),wRefNo varchar(15),wSystem varchar(1),wMType varchar(10),wRecordState int
	    )

		EXEC sp_xml_removedocument @sDocHandle

	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    DECLARE @pProcessXML XML,@pProcessXMLDtl XML,@cDateNow datetime = DATEADD(HOUR, 8,GETUTCDATE()),@oPenaltyRid bigint;
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking

	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END

	        IF @pActionType = 'I' BEGIN
				SET @pProcessXML =
					(SELECT 
						RowID = 0,
						wTranNo = '',
						wCompNo = pRec.wCompNo,
						wCageCodeIn = pRec.wCageCodeIn,
						wDate = pRec.wDate,
						wShift = pRec.wShift,
						wCurDateTime = @cDateNow,
						wAgentCodeIn = pRec.wAgentCodeIn,
						wCurrCode = pRec.wCurrCode,
						wFxRate = pRec.wFxRate,
						wInAmt = pRec.wInAmt,
						wInAmtHKD = pRec.wInAmtHKD,
						wOutAmt = pRec.wOutAmt,
						wOutAmtHKD = pRec.wOutAmtHKD,
						wTotSettleAmt = 0,
						wTotSettleAmtHKD = 0,
						wPeriodCodeIn = ISNULL(msp.wPeriodCodeIn, CONVERT(VARCHAR,pRec.wCompNo) + '_' + pRec.wYearMth + '_00'),
						wSettleTranNo = '',
						wItemType = pRec.wItemType,
						wActionType = pRec.wActionType,
						wRemark = pRec.wRemark,
						wDisable_Current = pRec.wDisable_Current,
						wDisable_Permanent = pRec.wDisable_Permanent,
						wLastSettleDate = pRec.wLastSettleDate,
						wPenaltyRID = pRec.wPenaltyRID,
						wStatus = pRec.wStatus,
						wUpdBy = pRec.wUpdBy,
						wUpdDt = @cDateNow,
						wSystem = pRec.wSystem,
						--// IOU Info
						wIOURid = pRec.wIOURid,
						wRefNo = pRec.wRefNo,
						wCreateDate = pRec.wCreateDate,
						wAmount = pRec.wAmount,
						wAmountHKD = pRec.wAmountHKD,
						wCreditDays = pRec.wCreditDays,
						wPenaltyStartDate = pRec.wPenaltyStartDate,
						wBFRemain = pRec.wBFRemain,
						wBFRemainHKD = pRec.wBFRemainHKD,
						wRtnAmt = pRec.wRtnAmt,
						wRtnAmtHKD = pRec.wRtnAmtHKD,
						wRtnDate = pRec.wRtnDate,
						wPenaltyDays = pRec.wPenaltyDays,
						wPenaltyRate = pRec.wPenaltyRate,
						wCurPenalty = pRec.wCurPenalty,
						wCurPenaltyHKD = pRec.wCurPenaltyHKD,
						wRemainAmt = pRec.wRemainAmt,
						wRemainAmtHKD = pRec.wRemainAmtHKD,
						wYearMth = CASE WHEN pRec.wInAmt > 0 THEN pRec.wYearMth ELSE NULL END,
						--//wMType = "IOU",
						wMType = pRec.wMType,
						wSettleType = pRec.wSettleType
					FROM #sDataSetProcess pRec
					LEFT JOIN dbo.mSettlePeriod msp
						ON msp.wCompNo = pRec.wCompNo
						AND msp.wCageCodeIn = pRec.wCageCodeIn
						AND msp.wYear + msp.wMonth = pRec.wYearMth
					FOR XML RAW('Record'), ROOT('DataSet'))

					INSERT INTO @sReturnIOUPenalty
					EXEC [spa].[eIOUPenaltyProcess] @pMainCompNo,@pProcessXML,'A','N','','Y', NULL,@pErrCode output, @pErrMsg output,@oPenaltyRid output
	        END
	        ELSE IF @pActionType = 'U' BEGIN
				IF OBJECT_ID('tempdb..#tempIOUPenalty') IS NOT NULL
						DROP TABLE #tempIOUPenalty

	        	SELECT 
					ct.* 
				INTO
					#tempIOUPenalty
				FROM
	            	[dbo].[eIOUPenalty] ct 
	            INNER JOIN
	            	#sDataSetProcess tmp ON ct.RowID = tmp.RowID 

				UPDATE ct SET
					ct.RowID = pRec.RowID,
					ct.wTranNo = pRec.wTranNo,
					ct.wCompNo = pRec.wCompNo,
					ct.wCageCodeIn = pRec.wCageCodeIn,
					ct.wDate = pRec.wDate,
					ct.wShift = pRec.wShift,
					ct.wCurDateTime = ct.wCurDateTime,
					ct.wAgentCodeIn = pRec.wAgentCodeIn,
					ct.wCurrCode = pRec.wCurrCode,
					ct.wFxRate = pRec.wFxRate,
					ct.wInAmt = pRec.wInAmt,
					ct.wInAmtHKD = pRec.wInAmtHKD,
					ct.wOutAmt = pRec.wOutAmt,
					ct.wOutAmtHKD = pRec.wOutAmtHKD,
					ct.wTotSettleAmt = pRec.wTotSettleAmt,
					ct.wTotSettleAmtHKD = pRec.wTotSettleAmtHKD,
					ct.wLastSettleDate = pRec.wLastSettleDate,
					ct.wPeriodCodeIn = pRec.wPeriodCodeIn,
					ct.wSettleTranNo = pRec.wSettleTranNo,
					ct.wItemType = pRec.wItemType,
					ct.wRemark = pRec.wRemark,
					ct.wActionType = pRec.wActionType,
					ct.wDisable_Current = pRec.wDisable_Current,
					ct.wDisable_Permanent = pRec.wDisable_Permanent,
					ct.wCurPenalty = pRec.wCurPenalty,
					ct.wCurPenaltyHKD = pRec.wCurPenaltyHKD,
					ct.wUpdBy = pRec.wUpdBy,
					ct.wUpdDt = @cDateNow,
					ct.wSystem = pRec.wSystem,
					ct.wSettleType = pRec.wSettleType
				FROM
	            	#tempIOUPenalty ct 
	            INNER JOIN
	            	#sDataSetProcess pRec ON ct.RowID = pRec.RowID

				SELECT @pProcessXML = 
					(SELECT * 
						FROM #tempIOUPenalty
						FOR XML RAW('Record'), ROOT('DataSet')) 

				INSERT INTO @sReturnIOUPenalty
				EXEC [spa].[eIOUPenaltyProcess] @pMainCompNo,@pProcessXML,'U','N','','Y', NULL,@pErrCode output, @pErrMsg output,@oPenaltyRid output
	        END
	        ELSE IF @pActionType = 'D' BEGIN
				SELECT @pProcessXML = 
	        		(SELECT 
						ct.* 
					FROM
	            		[dbo].[eIOUPenalty] ct 
					INNER JOIN
	            		#sDataSetProcess tmp ON ct.RowID = tmp.RowID 
					FOR XML RAW('Record'), ROOT('DataSet')) 

				--INSERT INTO @sReturnIOUPenalty
				EXEC [spa].[eIOUPenaltyProcess] @pMainCompNo,@pProcessXML,'D','N','','N', NULL,@pErrCode output, @pErrMsg output,@oPenaltyRid output
	        END


			DECLARE @rRowID BIGINT, @rYearMth VARCHAR(6), @rIOURid BIGINT, @rCurrCode VARCHAR(3),@rFxRate NUMERIC(18,4),@rMType VARCHAR(5)
			SELECT 
				@rRowID = RowID,
				@rYearMth = wYearMth,
				@rIOURid = wIOURid,
				@rCurrCode = wCurrCode,
				@rFxRate = wFxRate
			FROM @sReturnIOUPenalty

			IF @pActionType IN ('I','U')--Insert/Update
			BEGIN
				SET @pProcessXMLDtl =
					(SELECT
						RowID = obj.RowID,
						wPenaltyRID = @rRowID,
						wYearMth = @rYearMth,
						wDate = obj.wDate,
						wIOURid = @rIOURid,
						wCurrCode = @rCurrCode,
						wFxRate = @rFxRate,
						wBFRemain = obj.wBFRemain,
						wBFRemainHKD = obj.wBFRemainHKD,
						wRtnAmt = obj.wRtnAmt,
						wRtnAmtHKD = obj.wRtnAmtHKD,
						wRtnDate = obj.wRtnDate,
						wPenaltyDays = obj.wPenaltyDays,
						wPenaltyRate = obj.wPenaltyRate,
						wCurPenalty = obj.wCurPenalty,
						wCurPenaltyHKD = obj.wCurPenaltyHKD,
						wRemainAmt = obj.wRemainAmt,
						wRemainAmtHKD = obj.wRemainAmtHKD,
						wStatus = obj.wStatus,
						wMType = obj.wMType,--set in client
						wUpdBy = obj.wUpdBy,--set in client
						wUpdDt = @cDateNow,
						wType = 'D',
						wRecordState = obj.wRecordState--set in client
				FROM #sDataSetProcessDtl obj
				FOR XML RAW('Record'), ROOT('DataSet')) 

				INSERT INTO @sReturnIOUPenaltyDtl
				EXEC [spa].[eIOUPenaltyDtlProcess] @pProcessXMLDtl,'I',@pErrCode output
			END
			ELSE --Delete
			BEGIN
				SELECT @pProcessXMLDtl = 
	        		(SELECT
						wPenaltyRID = tmp.RowID
					FROM 
						#sDataSetProcess tmp
					FOR XML RAW('Record'), ROOT('DataSet')) 

				INSERT INTO @sReturnIOUPenaltyDtl
				EXEC [spa].[eIOUPenaltyDtlProcess] @pProcessXMLDtl,'D',@pErrCode output
			END

			--IF @pErrMsg <> 'OK'
			--	RAISERROR(@pErrMsg, 16, 1)

			DECLARE @dAgentCodeIn AS varchar(14),
				@vXML XML,
				@dYearMth AS varchar(6),
				@dCompNo int;

			IF @pActionType IN('I','U','D') BEGIN
				SELECT @sRecCount = COUNT(*) FROM #sDataSetProcess
				SET @sRuningIndex=1;
				DECLARE @dSyncUrl	AS nvarchar(3000);

				WHILE @sRuningIndex <= @sRecCount BEGIN
					SET @dSyncUrl = NULL;
					SELECT @dAgentCodeIn = wAgentCodeIn, 
						   @dYearMth = wYearMth, 
						   @dCompNo = wCompNo FROM #sDataSetProcess WHERE wRowNum=@sRuningIndex;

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


			SELECT
	        	RowID
	        FROM
	        	@sReturnIOUPenalty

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
	END
GO
