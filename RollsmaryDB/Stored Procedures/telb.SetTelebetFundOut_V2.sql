SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[SetTelebetFundOut_V2] (

	/*
		版面:電投記錄管理

		客人提取, 分卡做轉帳 / 回M
	*/

	@pMainCompNo			INT,
	@pMainCageCodeIn		VARCHAR(14),
	@pMainCounter			VARCHAR(2),
	@pNonceToken			VARCHAR(64), 
	@pSessionID				BIGINT,
	@pRefRid				BIGINT,
	@pUpdBy					BIGINT,
	@pRtnTable				CHAR(1), -- Y | N
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT
)
As
BEGIN
	SET NOCOUNT ON;
	/*
		有M必須所有錢先回M
	*/

	DECLARE @Result AS TABLE(

	    TranID					INT
		,DtlID					INT
		,wTranSeq				INT
		,wTranSubSeq			INT
		,wTransferTranType		VARCHAR(6)
		,wTranType				VARCHAR(6)
		,wTransferType			VARCHAR(20)
		,wType					VARCHAR(10)	
		,wStoreType				VARCHAR(10)	
		,wRefNo					VARCHAR(20)
		,RowID					BIGINT
		,wTranAgentCodeIn		VARCHAR(14)
		,wTranAgentCode			NVARCHAR(20)
		,wTranAgentCode_Display	NVARCHAR(30)
		,wRelateAgentCodeIn		VARCHAR(14) 
		,wRelateAgentCode		NVARCHAR(20)
		,wCompNo				INT
		,wCompCName				NVARCHAR(20)
		,wLocationGrp			VARCHAR(15)	
		,wCageCodeIn			VARCHAR(14)
		,wCageCName				NVARCHAR(30)
		,wCounter				VARCHAR(2)	
		,wCurrCode				VARCHAR(3)		
		,wCurDateTime			DATETIME2
  		,wRemark				NVARCHAR(1500)
		,wSysRemark				NVARCHAR(1500)      
		,wIsInternalTran		CHAR(1)
		,wAmount				NUMERIC(18,4)
		,wAmountHKD				NUMERIC(18,4)
		,wFxRate				NUMERIC(12,6)
		,wFxRateToHKD			NUMERIC(12,6)
		,wPenalty				NUMERIC(18,4)
		,wPenaltyHKD			NUMERIC(18,4)
		,wAction				CHAR(1)
		,wCustomerRID			BIGINT
		,wCustomer				NVARCHAR(50)
		,wPrtPage				INT					-- 1 = Print & SMS | 0 = No action

	)
	--SELECT * FROM  @Result	RETURN
	
	IF (SELECT COUNT(1)
		FROM dbo.eTelebetTran ett
		INNER JOIN dbo.eTelebetTranDtl ettd
			ON ettd.wTelebetTranRid = ett.RowID
		WHERE ett.wSessionID = @pSessionID
			AND ettd.wRefRid = @pRefRid
			AND ettd.wType = 'FUND_OUT_PROCESS'
		) > 0
	BEGIN
		SET @pErrCode = 7079
		SET @pErrMsg = N'記錄已交易'
		RETURN;
	END
	
	DECLARE @sTmpInsertTable TABLE (
		wCompNo int,
		wCageCodeIn varchar(14),
		wDate date,
		wShift char(1),
		wAgentCodeIn varchar(14),
		wType varchar(20),
		wCurrCode varchar(3),
		wAmount numeric(18, 4),
		wRemark nvarchar(1500)
	)

	 --OP#20113 好E投錢包SMS  -> 電投戶口錢包 寫入Queue
	 DECLARE @sRtnWalletTran AS TABLE (
		RowID  BIGINT
	 );


	DECLARE @sThisTableName VARCHAR(50) = 'eTelebetTran', -- For RowID
		@sBeginTranCount INT = 0,
		@sRunIndex INT = 1,
		@sRunCnt INT = 0,
		@sGUID VARCHAR(30) = dbo.fnGetGuid(@pMainCompNo,'TBO'),
		@sEasyBetStoreCardAgentCodeIn VARCHAR(14) = '',
		@sCustomerRID BIGINT,
		@sCustomerCName NVARCHAR(50),
		@sXMLStr NVARCHAR(MAX) = '',
		@sRatio NUMERIC(18,4) = 0,
		@sWithdrawal_CapitalAmt NUMERIC(18, 4),
		@sWithdrawal_WinAmt NUMERIC(18, 4),
		@sAgentCodeIn_A VARCHAR(14),
		@sAgentCodeIn_B VARCHAR(14),
		@sSessionIDRemark NVARCHAR(30) = N' [入場編號:' + CAST(@pSessionID AS NVARCHAR(10)) + ']'

	SET @sBeginTranCount = @@trancount;

    SELECT @pErrCode = 0, @pErrMsg = '';
	
	BEGIN TRY

		SELECT @sCustomerRID = tt.wCustomerRid,
			@sCustomerCName = mc.wCustCName,
			@sRatio = tt.wRatio
		FROM eTelebetTran tt
		INNER JOIN dbo.mCustomer mc
			ON tt.wCustomerRid = mc.RowID
		WHERE tt.wSessionID = @pSessionID
		
		SELECT 
			@sWithdrawal_CapitalAmt = SUM(ettd.wWithdrawal_Capital),
			@sWithdrawal_WinAmt = SUM(ettd.wWithdrawal_Win)
		FROM dbo.eTelebetTran ett
		INNER JOIN dbo.eTelebetTranDtl ettd
			ON ettd.wTelebetTranRid = ett.RowID
		WHERE ett.wSessionID = @pSessionID
			AND ettd.wType = 'FUND_OUT'
			AND ettd.wRefRid = @pRefRid

		-- Fund out Amount
		;WITH cteFundOutCapital AS (
			SELECT ettd.wCompNo,
				ettd.wCageCodeIn,
				ett.wAgentCodeIn,
				ett.wCurrCode,
				SUM(ettd.wWithdrawal_Capital) AS wFundOutCapitalAmt,
				SUM(ettd.wWithdrawal_Win) AS wFundOutWinAmt
			FROM dbo.eTelebetTran ett
			INNER JOIN dbo.eTelebetTranDtl ettd
				ON ettd.wTelebetTranRid = ett.RowID
			WHERE ett.wSessionID = @pSessionID
				AND ettd.wType = 'FUND_OUT'
				AND ettd.wRefRid = @pRefRid
			GROUP BY ettd.wCompNo,
				ettd.wCageCodeIn,
				ett.wAgentCodeIn,
				ett.wCurrCode
		), cteOverFlowPoint AS (
			SELECT ettd.wCompNo,
				ettd.wCageCodeIn,
				CASE WHEN (
				(SUM(ettd.wWithdrawal_Capital))
				+
				(SUM(ettd.wWithdrawal_Win))
				-
				CAST(FLOOR(SUM(ettd.wWithdrawal_Capital)) AS NUMERIC)
				-
				CAST(FLOOR(SUM(ettd.wWithdrawal_Win)) AS NUMERIC)
				) >= 1 THEN 1 ELSE 0 END AS wOverFlowPoint
			FROM dbo.eTelebetTran ett
			INNER JOIN dbo.eTelebetTranDtl ettd
				ON ettd.wTelebetTranRid = ett.RowID
			WHERE ett.wSessionID = @pSessionID
				AND ettd.wType = 'FUND_OUT'
				AND ettd.wRefRid = @pRefRid
			GROUP BY ettd.wCompNo,
				ettd.wCageCodeIn
		)
		SELECT ROW_NUMBER() OVER (ORDER BY cfoc.wCompNo) AS wRunID,
			cfoc.wCompNo,
			cfoc.wCageCodeIn,
			ecs.wDate,
			ecs.wShift,
			cfoc.wAgentCodeIn,
			cfoc.wCurrCode,
			FLOOR(cfoc.wFundOutCapitalAmt) AS wFundOutCapitalAmt, -- 提取本金
			FLOOR(cfoc.wFundOutWinAmt) + ISNULL(cofp.wOverFlowPoint, 0) AS wFundOutWinAmt -- 提取贏錢
		INTO #sTeleBetTranData
		FROM cteFundOutCapital cfoc
		INNER JOIN dbo.eCompShift ecs
			ON ecs.wCompNo = cfoc.wCompNo
			AND ecs.wCageCodeIn = cfoc.wCageCodeIn
			AND ecs.wComplete = 0
		INNER JOIN cteOverFlowPoint cofp
			ON cofp.wCompNo = cfoc.wCompNo
			AND cofp.wCageCodeIn = cfoc.wCageCodeIn

		IF	(SELECT COUNT(*) FROM #sTeleBetTranData md) > 0
		BEGIN
			SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTeleBetTranData 
				
			WHILE @sRunIndex <= @sRunCnt 
			BEGIN
				DECLARE 
					@sFundOutCapitalAmt DECIMAL(18,4) = 0, @sFundOutWinAmt DECIMAL(18,4) = 0, @sRuniouIndex INT = 1

				SELECT @sFundOutCapitalAmt = wFundOutCapitalAmt, @sFundOutWinAmt = wFundOutWinAmt FROM #sTeleBetTranData WHERE wRunID = @sRunIndex

				IF (@sFundOutCapitalAmt > 0)
				BEGIN
					--Insert Capital 
					INSERT INTO @sTmpInsertTable 
					( wCompNo , wCageCodeIn , wDate , wShift , wAgentCodeIn ,
					  wType , wCurrCode , wAmount , wRemark)
					SELECT 
						wCompNo, wCageCodeIn, wDate, wShift, wAgentCodeIn,
						'CAPITAL', wCurrCode, wFundOutCapitalAmt, @sSessionIDRemark 
					FROM #sTeleBetTranData WHERE wRunID = @sRunIndex
				END
				
				IF (@sFundOutWinAmt > 0)
				BEGIN
					--Insert WinC 
					INSERT INTO @sTmpInsertTable 
					( wCompNo , wCageCodeIn , wDate , wShift , wAgentCodeIn ,
					  wType , wCurrCode , wAmount , wRemark)
					SELECT 
						wCompNo, wCageCodeIn, wDate, wShift, wAgentCodeIn,
						'WIN', wCurrCode, wFundOutWinAmt, @sSessionIDRemark 
					FROM #sTeleBetTranData WHERE wRunID = @sRunIndex
				END

				SET @sRunIndex = @sRunIndex + 1;
			END
			
			SET @sXMLStr = '';
					
			SELECT @sXMLStr = (
						SELECT 0 AS RowID,
							s.wCompNo AS wCompNo,
							s.wCageCodeIn AS wCageCodeIn,
							s.wDate AS wDate,
							s.wShift AS wShift,
							dbo.fnUTC8Now() AS wCurDateTime,
							s.wAgentCodeIn AS wAgentCodeIn,
							'CS' AS wTranType,
							'FUND_OUT_SETTLE' AS wActionType,
							s.wType AS wType,
							'' AS wCapitalType,
							s.wCurrCode AS wCurrCode,
							@sRatio AS wRatio,
							s.wAmount AS wAmount,
							0 AS wAmount_C,
							0 AS wAmount_S,
							0 AS wAmount_I,
							0 AS wAmount_CI,
							0 AS wAmount_MI,
							s.wRemark AS wRemark,
							@sGUID AS wGuid,	
							'' AS wChipGuid,
							'' AS wIOUGuid,
							@pUpdBy AS wUpdBy,
							0 AS wAuthBy,
							'C' AS wStatus,
							'I' AS RecordState
						FROM @sTmpInsertTable s
						FOR XML RAW('Record'),
							ROOT('DataSet')
						);

		   INSERT INTO @sRtnWalletTran ( RowID )	
			EXEC [telb].[SetTelebetAgentWalletTran] 
				@pXML = @sXMLStr, -- xml
			    @pMainCompNo = 34, -- int
			    @pTestMode = 0, -- int
			    @pNonceToken = '', -- varchar(64)
			    @pRtnTable = 'Y', -- char(1)
			    @pErrCode = @pErrCode OUTPUT, -- int
			    @pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END

			--2018-07-09 OP#20113 好E投錢包SMS  -> 電投戶口錢包
			--寫入eQueProcs wProcsType = 'TELEBET_WALLET_CUST_FUND_OUT_SMS'
			SELECT  @sXMLStr = (
				  SELECT RowID 
					FROM @sRtnWalletTran
				FOR XML RAW('Record'), ROOT('DataSet'));

			EXEC [spa].[SetQueProcs] 'TELEBET_WALLET_CUST_FUND_OUT_SMS', @sXMLStr, 0, '';

			
			SELECT @sXMLStr = (
					SELECT @pSessionID AS wSessionID,@sGUID AS wGuid, @pRefRid AS wRefRid, ISNULL(@sWithdrawal_CapitalAmt, 0) AS wWithdrawal_Capital, ISNULL(@sWithdrawal_WinAmt, 0) AS wWithdrawal_Win
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)

			DECLARE  @pTelebetTranRid  bigint,
				@pTelebetTranDtlRid  BIGINT
                
			DECLARE  @sTeleBetReturnRowID TABLE (
				wCustomerRid BIGINT,
				wTelebetTranRid BIGINT
				)

			INSERT INTO @sTeleBetReturnRowID ( wCustomerRid, wTelebetTranRid )	
			EXEC [spa].[SetProcessTelebetTran] @pXML = @sXMLStr, -- xml
				@pXMLCheckOutData = NULL, -- xml
				@pActionType = 'P', -- char(1)
				@pUpdBy = @pUpdBy, -- bigint
				@pMainCompNo = @pMainCompNo, -- int
				@pNonceToken = '', -- varchar(64)
				@pErrCode = @pErrCode out, -- int
				@pErrMsg = @pErrMsg out, -- nvarchar(200)
				@pTelebetTranRid = @pTelebetTranRid out, -- bigint
				@pTelebetTranDtlRid = @pTelebetTranDtlRid out -- bigint

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END
		END

		IF @pErrCode > 0 BEGIN
			RAISERROR ('', 16, 1);
		END	

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN			
        	COMMIT
		END

		-- Return result		
		-- Return RowID affected
		IF @pRtnTable = 'Y'
        BEGIN
			SELECT r.wCompNo ,
                   r.wCageCodeIn ,
                   r.wDate ,
                   r.wShift ,
                   r.wAgentCodeIn ,
                   r.wType ,
                   r.wCurrCode ,
                   r.wAmount ,
                   r.wRemark
			FROM @sTmpInsertTable r
        END;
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
