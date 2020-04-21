SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/**** eEasyBetGameHist ****/
CREATE PROCEDURE [spa].[SetEasyBetGameHist] (
	@pXML XML,
	@pNonceToken VARCHAR(64),
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT

	/*
	EXEC spa.SetEasyBetGameHist 
		@pXML = N'<DataSet>
  <Record wZoneCD="C" wSessionID="804093" wTranType="BH" wTranDateTime="2018-01-16 14:52:11.823000" wBetAmt="600" wBetResult="L" wWinlossAmt="-600" wTranAmt="0" wBalBfAmt="25" wBalAmt="25" wNRefTranAmt="-600" wNRefBalBfAmt="45800" wNRefBalAmt="45200" wStatus="N" wUpdBy="10000000011644" wImportRid="62237509" wSeqNo="34097946" />
  <Record wZoneCD="C" wSessionID="804093" wTranType="BH" wTranDateTime="2018-01-16 14:52:11.823000" wBetAmt="600" wBetResult="L" wWinlossAmt="-600" wTranAmt="0" wBalBfAmt="25" wBalAmt="25" wNRefTranAmt="-600" wNRefBalBfAmt="45200" wNRefBalAmt="44600" wStatus="N" wUpdBy="10000000011644" wImportRid="62237510" wSeqNo="34097947" />
  <Record wZoneCD="C" wSessionID="804093" wTranType="BH" wTranDateTime="2018-01-16 14:52:24.117000" wBetAmt="2600" wBetResult="W" wWinlossAmt="2600" wTranAmt="2600" wBalBfAmt="25" wBalAmt="2625" wNRefTranAmt="0" wNRefBalBfAmt="44600" wNRefBalAmt="44600" wStatus="N" wUpdBy="10000000011644" wImportRid="62237511" wSeqNo="34097948" />
  <Record wZoneCD="C" wSessionID="804093" wTranType="GTN" wTranDateTime="2018-01-16 14:54:51.643000" wBetAmt="0" wWinlossAmt="0" wTranAmt="-2600" wBalBfAmt="2625" wBalAmt="25" wNRefTranAmt="2600" wNRefBalBfAmt="44600" wNRefBalAmt="47200" wStatus="N" wUpdBy="10000000011644" wImportRid="62237512" wSeqNo="34097949" />
</DataSet>', -- xml
	    @pNonceToken = '', -- varchar(64)
	    @pErrCode = 0, -- int
	    @pErrMsg = N'' -- nvarchar(200)
	*/
	)
AS
BEGIN
	SET NOCOUNT ON;
	--DBML
	/*
	SELECT RowID FROM @sReturnRowID
	RETURN;
	*/

	DECLARE @sThisTableName VARCHAR(50) = 'eEasyBetGameHist', -- For RowID
		@sBeginTranCount INT = 0,
		@sRecCount INT = 0,
		@sRuningIndex INT = 1,
		@sRowID BIGINT = 0,
		@sDocHandle INT
	DECLARE @sReturnRowID TABLE (RowID BIGINT)

	DECLARE @sCount INT = 0
	DECLARE @sIsNewRec CHAR(1) = 'N'

	DECLARE 
		@sZoneCD VARCHAR(5),
		@sCompNo INT,
		@sCageCodeIn VARCHAR(14),
		@sSessionID BIGINT,
		@sTranType VARCHAR(20),
		@sTranDateTime DATETIME2(7),
		@sBetAmt NUMERIC(18, 4),
		@sBetResult VARCHAR(5),
		@sWinlossAmt NUMERIC(18, 4),
		@sTranAmt NUMERIC(18, 4),
		@sBalBfAmt NUMERIC(18, 4),
		@sBalAmt NUMERIC(18, 4),
		@sNRefTranAmt NUMERIC(18, 4),
		@sNRefBalBfAmt NUMERIC(18, 4),
		@sNRefBalAmt NUMERIC(18, 4),
		@sStatus VARCHAR(1),
		@sUpdBy BIGINT,
		@sImportRid BIGINT,
		@sSeqNo BIGINT,
		@sFundInRid BIGINT,
		@sFundOutRid BIGINT,
		@sPropsChipRollTranRid BIGINT,
		@sHasSeat CHAR(1),
		@sSeatNo INT

	DECLARE 
		@sOld_ZoneCD VARCHAR(5),
		@sOld_CompNo INT,
		@sOld_CageCodeIn VARCHAR(14),
		@sOld_SessionID BIGINT,
		@sOld_TranType VARCHAR(20),
		@sOld_TranDateTime DATETIME2(7),
		@sOld_BetAmt NUMERIC(18, 4),
		@sOld_BetResult VARCHAR(5),
		@sOld_WinlossAmt NUMERIC(18, 4),
		@sOld_TranAmt NUMERIC(18, 4),
		@sOld_BalBfAmt NUMERIC(18, 4),
		@sOld_BalAmt NUMERIC(18, 4),
		@sOld_NRefTranAmt NUMERIC(18, 4),
		@sOld_NRefBalBfAmt NUMERIC(18, 4),
		@sOld_NRefBalAmt NUMERIC(18, 4),
		@sOld_Status VARCHAR(1),
		@sOld_UpdBy BIGINT,
		@sOld_ImportRid BIGINT,
		@sOld_SeqNo BIGINT,
		@sOld_FundInRid BIGINT,
		@sOld_FundOutRid BIGINT,
		@sOld_PropsChipRollTranRid BIGINT,
		@sOld_HasSeat CHAR(1),
		@sOld_SeatNo INT

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	--  eCustExternalRollDtl
	SELECT *
	INTO #sDataSet_EasyBetGameHist
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			wZoneCD VARCHAR(5),
			wCompNo INT,
			wCageCodeIn VARCHAR(14),
			wSessionID BIGINT,
			wTranType VARCHAR(20),
			wTranDateTime DATETIME2(7),
			wBetAmt NUMERIC(18, 4),
			wBetResult VARCHAR(5),
			wWinlossAmt NUMERIC(18, 4),
			wTranAmt NUMERIC(18, 4),
			wBalBfAmt NUMERIC(18, 4),
			wBalAmt NUMERIC(18, 4),
			wNRefTranAmt NUMERIC(18, 4),
			wNRefBalBfAmt NUMERIC(18, 4),
			wNRefBalAmt NUMERIC(18, 4),
			wStatus VARCHAR(1),
			wUpdBy BIGINT,
			wUpdDt DATETIME2(7),
			wImportRid BIGINT,
			wSeqNo BIGINT,
			wFundInRid BIGINT,
			wFundOutRid BIGINT,
			wPropsChipRollTranRid BIGINT,
			wHasSeat CHAR(1),
			wSeatNo INT
	)
			
	UPDATE dst
	SET dst.wCompNo = mtcs.wCompNo,
		dst.wCageCodeIn = mtcs.wCageCodeIn
	FROM #sDataSet_EasyBetGameHist dst
	LEFT JOIN dbo.mTelebetCompSet mtcs 
		ON mtcs.wZoneCD = dst.wZoneCD

	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END

		DECLARE @merge_cursor CURSOR

		SELECT @sCount = count(*) FROM #sDataSet_EasyBetGameHist

		IF (@sCount > 0)
		BEGIN 
			SET @merge_cursor = CURSOR FAST_FORWARD
			FOR

			SELECT 
				mc.wZoneCD,
				mc.wCompNo,
				mc.wCageCodeIn,
				mc.wSessionID,
				mc.wTranType,
				mc.wTranDateTime,
				mc.wBetAmt,
				mc.wBetResult,
				mc.wWinlossAmt,
				mc.wTranAmt,
				mc.wBalBfAmt,
				mc.wBalAmt,
				mc.wNRefTranAmt,
				mc.wNRefBalBfAmt,
				mc.wNRefBalAmt,
				mc.wStatus,
				mc.wUpdBy,
				mc.wImportRid,
				mc.wSeqNo,
				mc.wFundInRid,
				mc.wFundOutRid,
				mc.wPropsChipRollTranRid,
				mc.wHasSeat,
				mc.wSeatNo
			FROM #sDataSet_EasyBetGameHist mc
			ORDER BY mc.wSessionID, mc.wSeqNo

			OPEN @merge_cursor
				
			FETCH NEXT FROM @merge_cursor INTO 
				@sZoneCD,
				@sCompNo,
				@sCageCodeIn,
				@sSessionID,
				@sTranType,
				@sTranDateTime,
				@sBetAmt,
				@sBetResult,
				@sWinlossAmt,
				@sTranAmt,
				@sBalBfAmt,
				@sBalAmt,
				@sNRefTranAmt,
				@sNRefBalBfAmt,
				@sNRefBalAmt,
				@sStatus,
				@sUpdBy,
				@sImportRid,
				@sSeqNo,
				@sFundInRid,
				@sFundOutRid,
				@sPropsChipRollTranRid,
				@sHasSeat,
				@sSeatNo
				
			WHILE @@FETCH_STATUS = 0
			BEGIN
				
				--------- Start Insert / Update eEasyBetGameHist ------------------------------
				IF (
					SELECT COUNT(1) 
					FROM telb.eEasyBetGameHist eebgh
					WHERE eebgh.wImportRid = @sImportRid
					) = 0
				BEGIN
					SET @sIsNewRec = 'Y'

					INSERT INTO telb.eEasyBetGameHist ( 
						wCompNo, 
						wCageCodeIn, 
						wSessionID, 
						wTranType, 
						wTranDateTime, 
						wBetAmt, 
						wBetResult, 
						wWinlossAmt, 
						wTranAmt,
						wBalBfAmt, 
						wBalAmt, 
						wNRefTranAmt, 
						wNRefBalBfAmt, 
						wNRefBalAmt, 
						wStatus, 
						wUpdBy, 
						wImportRid, 
						wSeqNo,
						wUpdDt, 
						wFundInRid, 
						wFundOutRid,
						wPropsChipRollTranRid,
						wHasSeat,
						wSeatNo )
					VALUES (
						@sCompNo,
						@sCageCodeIn,
						@sSessionID,
						@sTranType,
						@sTranDateTime,
						ISNULL(@sBetAmt, 0) ,
						ISNULL(@sBetResult, '') ,
						ISNULL(@sWinlossAmt, 0) ,
						ISNULL(@sTranAmt, 0) ,
						ISNULL(@sBalBfAmt, 0) ,
						ISNULL(@sBalAmt, 0) ,
						ISNULL(@sNRefTranAmt, 0) ,
						ISNULL(@sNRefBalBfAmt, 0) ,
						ISNULL(@sNRefBalAmt, 0) ,
						@sStatus,
						ISNULL(@sUpdBy, 0),
						@sImportRid,
						@sSeqNo,
						dbo.fnUTC8Now(),
						@sFundInRid,
						@sFundOutRid,
						@sPropsChipRollTranRid,
						@sHasSeat,
						@sSeatNo
						);
				END
				ELSE
				BEGIN
					SET @sIsNewRec = 'N'

					UPDATE eebgh
					SET 
					eebgh.wCompNo = @sCompNo ,
					eebgh.wCageCodeIn = @sCageCodeIn ,
					eebgh.wSessionID = @sSessionID ,
					eebgh.wTranType = @sTranType ,
					eebgh.wTranDateTime = @sTranDateTime ,
					eebgh.wBetAmt = ISNULL(@sBetAmt, 0) ,
					eebgh.wBetResult = ISNULL(@sBetResult, '') ,
					eebgh.wWinlossAmt = ISNULL(@sWinlossAmt, 0) ,
					eebgh.wTranAmt = ISNULL(@sTranAmt, 0) ,
					eebgh.wBalBfAmt = ISNULL(@sBalBfAmt, 0) ,
					eebgh.wBalAmt = ISNULL(@sBalAmt, 0) ,
					eebgh.wNRefTranAmt = ISNULL(@sNRefTranAmt, 0) ,
					eebgh.wNRefBalBfAmt = ISNULL(@sNRefBalBfAmt, 0) ,
					eebgh.wNRefBalAmt = ISNULL(@sNRefBalAmt, 0) ,
					eebgh.wStatus = @sStatus ,
					eebgh.wUpdBy = ISNULL(@sUpdBy, 0) ,
					eebgh.wImportRid = @sImportRid ,
					eebgh.wSeqNo = @sSeqNo,
					eebgh.wUpdDt = dbo.fnUTC8Now(),
					eebgh.wFundInRid = ISNULL(@sFundInRid, 0),
					eebgh.wFundOutRid = ISNULL(@sFundOutRid, 0),
					eebgh.wPropsChipRollTranRid = ISNULL(@sPropsChipRollTranRid, 0),
					eebgh.wHasSeat = ISNULL(@sHasSeat, 'N'),
					eebgh.wSeatNo = ISNULL(@sSeatNo, 0),

					@sOld_CompNo = eebgh.wCompNo,
					@sOld_CageCodeIn = eebgh.wCageCodeIn,
					@sOld_SessionID = eebgh.wSessionID,
					@sOld_TranType = eebgh.wTranType,
					@sOld_TranDateTime = eebgh.wTranDateTime,
					@sOld_BetAmt = eebgh.wBetAmt,
					@sOld_BetResult = eebgh.wBetResult,
					@sOld_WinlossAmt = eebgh.wWinlossAmt,
					@sOld_TranAmt = eebgh.wTranAmt,
					@sOld_BalBfAmt = eebgh.wBalBfAmt,
					@sOld_BalAmt = eebgh.wBalAmt,
					@sOld_NRefTranAmt = eebgh.wNRefTranAmt,
					@sOld_NRefBalBfAmt = eebgh.wNRefBalBfAmt,
					@sOld_NRefBalAmt = eebgh.wNRefBalAmt,
					@sOld_Status = eebgh.wStatus,
					@sOld_UpdBy = eebgh.wUpdBy,
					@sOld_ImportRid = eebgh.wImportRid,
					@sOld_SeqNo = eebgh.wSeqNo,
					@sOld_FundInRid = eebgh.wFundInRid,
					@sOld_FundOutRid = eebgh.wFundOutRid,
					@sOld_PropsChipRollTranRid = eebgh.wPropsChipRollTranRid,
					@sOld_HasSeat =	eebgh.wHasSeat,
					@sOld_SeatNo = eebgh.wSeatNo
					FROM telb.eEasyBetGameHist eebgh
					WHERE eebgh.wImportRid = @sImportRid
				END
				--------- End Insert / Update eEasyBetGameHist ------------------------------
				
				--------- Start Insert / Update eEasyBetGameBal ------------------------------
				IF (
					SELECT COUNT(1) 
					FROM telb.eEasyBetGameBal eebgb
					WHERE eebgb.wCompNo = @sCompNo
						AND eebgb.wSessionID = @sSessionID
					) = 0
				BEGIN
					INSERT INTO telb.eEasyBetGameBal
							( wCompNo ,
								wSessionID ,
								wCapital ,
								wWinLoss ,
								wCredit ,
								wNRefCapital ,
								wNRefWinLoss ,
								wNRefCredit ,
								wFundOutCapital ,
								wFundOutWinLoss
							)
					VALUES  ( @sCompNo , -- wCompNo - int
							  @sSessionID , -- wSessionID - bigint
							  CASE WHEN (@sTranType = 'GRR') THEN @sTranAmt ELSE 0 END, -- wCapital - numeric
							  CASE WHEN (@sTranType = 'BH') THEN @sTranAmt ELSE 0 END, -- wWinLoss - numeric
							  @sBalAmt , -- wCredit - numeric0
							  CASE WHEN (@sTranType = 'GRN') THEN @sNRefTranAmt ELSE 0 END, -- wNRefCapital - numeric
							  CASE WHEN (@sTranType = 'BH') THEN @sNRefTranAmt ELSE 0 END, -- wNRefWinLoss - numeric
							  @sNRefBalAmt , -- wNRefCredit - numeric
							  0 , -- wFundOutCapital - numeric
							  0  -- wFundOutWinLoss - numeric
							)
				END 
				ELSE
				BEGIN					
					IF (@sIsNewRec = 'Y')
					BEGIN
						UPDATE eebgb
						SET 
							eebgb.wCapital = eebgb.wCapital + CASE WHEN (@sTranType = 'GRR') THEN @sTranAmt ELSE 0 END,
							eebgb.wWinLoss = eebgb.wWinLoss + CASE WHEN (@sTranType = 'BH') THEN @sTranAmt ELSE 0 END,
							eebgb.wCredit = eebgb.wCredit + @sTranAmt,
							eebgb.wNRefCapital = eebgb.wNRefCapital + CASE WHEN (@sTranType = 'GRN') THEN @sNRefTranAmt ELSE 0 END,
							eebgb.wNRefWinLoss = eebgb.wNRefWinLoss + CASE WHEN (@sTranType = 'BH') THEN @sNRefTranAmt ELSE 0 END,
							eebgb.wNRefCredit = eebgb.wNRefCredit + @sNRefTranAmt
						FROM telb.eEasyBetGameBal eebgb
						WHERE eebgb.wCompNo = @sCompNo
							AND eebgb.wSessionID = @sSessionID
					END
					ELSE
					BEGIN
						UPDATE eebgb
						SET 
							eebgb.wCapital = eebgb.wCapital - CASE WHEN (@sTranType = 'GRR') THEN @sOld_TranAmt - @sTranAmt ELSE 0 END,
							eebgb.wWinLoss = eebgb.wWinLoss - CASE WHEN (@sTranType = 'BH') THEN @sOld_TranAmt - @sTranAmt ELSE 0 END,
							eebgb.wCredit = eebgb.wCredit - @sOld_TranAmt + @sTranAmt,
							eebgb.wNRefCapital = eebgb.wNRefCapital - CASE WHEN (@sTranType = 'GRN') THEN @sOld_NRefTranAmt - @sNRefTranAmt ELSE 0 END,
							eebgb.wNRefWinLoss = eebgb.wNRefWinLoss - CASE WHEN (@sTranType = 'BH') THEN @sOld_NRefTranAmt - @sNRefTranAmt ELSE 0 END,
							eebgb.wNRefCredit = eebgb.wNRefCredit - @sOld_NRefTranAmt + @sNRefTranAmt
						FROM telb.eEasyBetGameBal eebgb
						WHERE eebgb.wCompNo = @sCompNo
							AND eebgb.wSessionID = @sSessionID
					END
				END
				--------- End Insert / Update eEasyBetGameBal ------------------------------

				FETCH NEXT FROM @merge_cursor INTO 
					@sZoneCD,
					@sCompNo,
					@sCageCodeIn,
					@sSessionID,
					@sTranType,
					@sTranDateTime,
					@sBetAmt,
					@sBetResult,
					@sWinlossAmt,
					@sTranAmt,
					@sBalBfAmt,
					@sBalAmt,
					@sNRefTranAmt,
					@sNRefBalBfAmt,
					@sNRefBalAmt,
					@sStatus,
					@sUpdBy,
					@sImportRid,
					@sSeqNo,
					@sFundInRid,
					@sFundOutRid,
					@sPropsChipRollTranRid,
					@sHasSeat,
					@sSeatNo
			END
				
			CLOSE @merge_cursor 
			DEALLOCATE @merge_cursor 
		END 

		/*
		-- Upsert Sample
		MERGE telb.eEasyBetGameHist AS [Target]
		USING (
			SELECT wCompNo ,
                   wCageCodeIn ,
                   wSessionID ,
                   wTranType ,
                   wTranDateTime ,
                   wBetAmt ,
                   wBetResult ,
                   wWinlossAmt ,
                   wTranAmt ,
                   wBalBfAmt ,
                   wBalAmt ,
                   wNRefTranAmt ,
                   wNRefBalBfAmt ,
                   wNRefBalAmt ,
                   wStatus ,
                   wUpdBy ,
                   wImportRid ,
                   wSeqNo
			FROM #sDataSet_EasyBetGameHist
			) AS [Source]
			ON [Target].wImportRid = [Source].wImportRid
		WHEN MATCHED
			THEN
				UPDATE
				SET 
				[Target].wCompNo = [Source].wCompNo ,
				[Target].wCageCodeIn = [Source].wCageCodeIn ,
				[Target].wSessionID = [Source].wSessionID ,
				[Target].wTranType = [Source].wTranType ,
				[Target].wTranDateTime = [Source].wTranDateTime ,
				[Target].wBetAmt = ISNULL([Source].wBetAmt, 0) ,
				[Target].wBetResult = ISNULL([Source].wBetResult, '') ,
				[Target].wWinlossAmt = ISNULL([Source].wWinlossAmt, 0) ,
				[Target].wTranAmt = ISNULL([Source].wTranAmt, 0) ,
				[Target].wBalBfAmt = ISNULL([Source].wBalBfAmt, 0) ,
				[Target].wBalAmt = ISNULL([Source].wBalAmt, 0) ,
				[Target].wNRefTranAmt = ISNULL([Source].wNRefTranAmt, 0) ,
				[Target].wNRefBalBfAmt = ISNULL([Source].wNRefBalBfAmt, 0) ,
				[Target].wNRefBalAmt = ISNULL([Source].wNRefBalAmt, 0) ,
				[Target].wStatus = [Source].wStatus ,
				[Target].wUpdBy = ISNULL([Source].wUpdBy, 0) ,
				[Target].wImportRid = [Source].wImportRid ,
				[Target].wSeqNo = [Source].wSeqNo,
				[Target].wUpdDt = dbo.fnUTC8Now()
		WHEN NOT MATCHED
			THEN
				INSERT (
					wCompNo ,
                    wCageCodeIn ,
                    wSessionID ,
                    wTranType ,
                    wTranDateTime ,
                    wBetAmt ,
                    wBetResult ,
                    wWinlossAmt ,
                    wTranAmt ,
                    wBalBfAmt ,
                    wBalAmt ,
                    wNRefTranAmt ,
                    wNRefBalBfAmt ,
                    wNRefBalAmt ,
                    wStatus ,
                    wUpdBy ,
                    wImportRid ,
                    wSeqNo,
					wUpdDt
					)
				VALUES (
					wCompNo ,
                    wCageCodeIn ,
                    wSessionID ,
                    wTranType ,
                    wTranDateTime ,
                    ISNULL(wBetAmt, 0) ,
                    ISNULL(wBetResult, '') ,
                    ISNULL(wWinlossAmt, 0) ,
                    ISNULL(wTranAmt, 0) ,
                    ISNULL(wBalBfAmt, 0) ,
                    ISNULL(wBalAmt, 0) ,
                    ISNULL(wNRefTranAmt, 0) ,
                    ISNULL(wNRefBalBfAmt, 0) ,
                    ISNULL(wNRefBalAmt, 0) ,
                    wStatus ,
                    ISNULL(wUpdBy, 0) ,
                    wImportRid ,
                    wSeqNo,
					dbo.fnUTC8Now()
					);
		*/

		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			COMMIT
		END
	END TRY

	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID)

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END

		SET @pErrMsg = CONCAT (
				@pErrMsg,
				CHAR(10),
				'(',
				@sErrorNum,
				') ',
				@sCatchErrorMessage
				);

		IF @sBeginTranCount = 0
			AND (
				@xstate = 1
				OR @xstate = - 1
				)
		BEGIN
			-- transaction created within this sp
			ROLLBACK;
		END

		-- Write Log
		EXEC spa.WriteErrorLog 10,
			10,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH

	EXEC sp_xml_removedocument @sDocHandle
END
GO
