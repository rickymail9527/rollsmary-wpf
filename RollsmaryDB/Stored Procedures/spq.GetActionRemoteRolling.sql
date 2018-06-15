SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetActionRemoteRolling]
(
	@pRowID			bigint,
	@pIsPending		bit, 
	@pAgentCodeIn	varchar(14), 
	@pActionUser	varchar(20), 
	@pCompNo		int, 
	@pIsAddCaptial  bit, 
	@pRollAmt		decimal(18,2), 
	@pMarkerAmt		decimal(18,2), 
	@pStoreMarkerAmt decimal(18,2), 
	@pChipAmt		decimal(18,2), 
	@pCashAmt		decimal(18,2), 
	@pCapitalAmt	decimal(18,2), 
	@pIOUAmt		decimal(18,2), 
	@pCIOUAmt		decimal(18,2), 
	@pIOURefNo		varchar(50), 
	@pIsIVR			bit, 
	@pIsCustomer	bit, 
	@pCardCode		nvarchar(5), 
	@pChipAgentCode	nvarchar(20), 
	@pTableCodeIn	varchar(14),
	@pAgentCode		nvarchar(20),
	@pUpdateUserRid	bigint,
	@pMsg			varchar(200) OUTPUT
)
AS
BEGIN TRY
	SET @pMsg = 'OK';
	IF @pIsAddCaptial = 1 BEGIN
		IF @pRollAmt <> 0 OR (@pMarkerAmt = 0 AND @pStoreMarkerAmt = 0 AND @pChipAmt = 0 AND @pCashAmt = 0) BEGIN
			SET @pMsg = 'errAddCapitalAmoutInvalid' -- 加彩金额不正确
		END
	END
	ELSE BEGIN
		IF @pRollAmt = 0 OR (@pMarkerAmt <> 0 OR @pStoreMarkerAmt <>0 OR @pChipAmt <> 0 OR @pCashAmt <> 0) BEGIN
			SET @pMsg = 'errRollAmoutInvalid' -- 转码金额不正确
		END
	END
	IF @pMsg <> 'OK' BEGIN
		GOTO THE_END;
	END
	-- DECLARE mAgent field -- _qAgent
	DECLARE @aRowID			bigint,
			@aLineGrp		nvarchar(10),
			@aCName			nvarchar(30);
	-- DECLARE ANOTHER AGENT FIELD -- _qAuth
	DECLARE @qRowID			bigint,
			@qAgentCodeIn		varchar(14),
			@qCName				nvarchar(30),
			@qUpLvlAgentCodeIn	varchar(14);
	-- DECLARE mCage FILED
	DECLARE @cRowID			bigint,
			@cCageCodeIn	varchar(50),
			@cCName			nvarchar(30);
	-- DECLARE mCompany field
	DECLARE @nRowID			bigint,
			@nCurrCode	    varchar(3);
	-- DECLARE vwTable FIELD
	DECLARE @tRowID			bigint,
			@tDisplayName	nvarchar(40);
	-- DECLARE eCompShift FIELD
	DECLARE @csRowID		bigint,
			@_inputDate		DATETIME,
			@_inputShift	CHAR(1);

	DECLARE @tResult TABLE(
		wAgentCodeIn	VARCHAR(14),
		wLineGrp		NVARCHAR(10),
		wCName			NVARCHAR(30),
		wCageCodeIn		VARCHAR(14),
		wCageCName		NVARCHAR(30),
		wCompNo			INT,
		wCardCode		NVARCHAR(5),
		wCashType		VARCHAR(5),
		wDate			DATETIME,
		wShift			CHAR(1),
		wPeriodCodeIn	VARCHAR(14),
		wCounter		VARCHAR(2),
		wCurrCode		VARCHAR(3),
		wRolling		DECIMAL(18,2),
		wCashAmt		DECIMAL(18,2),
		wCapitalAmt		DECIMAL(18,2),
		wIOUAmt			DECIMAL(18,2),
		wCIOUAmt		DECIMAL(18,2),
		wSetType		VARCHAR(5),
		wIOURefNo		VARCHAR(50),
		wRemark			NVARCHAR(100),
		wTranNo			VARCHAR(14),
		wPrtPage		INT,
		wPrtRow			INT,
		wSeqNo			INT,
		wDailyBal		DECIMAL(18,2),
		wMthBal			DECIMAL(18,2),
		wAgentStaffName	NVARCHAR(40),
		wRollDateTime	DATETIME,
		wRefNoOperate	VARCHAR(200),
		wRefNoForeign	VARCHAR(200),
		wRefNoBPlay		VARCHAR(200),
		wUpdBy			BIGINT,
		wUpdDt			DATETIME, 
		wAgentCode		NVARCHAR(20)
	);
	--SELECT * FROM @tResult tr RETURN
	DECLARE @sBeginTranCount BIGINT;
	DECLARE @_UCTNOW DATETIME2(7) = dbo.fnUTC8Now();
	SET @sBeginTranCount = @@trancount;

	IF @sBeginTranCount = 0 BEGIN
	    BEGIN TRAN
	END
		
	SELECT TOP 1 @aRowID = RowID, @aLineGrp = wLineGrp, @aCName = wCName FROM mAgent WHERE wStatus = 'A' AND wType = 'AGENT' AND wAgentCodeIn = @pAgentCodeIn;
	SELECT TOP 1 @qRowID = RowID, @qUpLvlAgentCodeIn = wUpLvlAgentCodeIn, @qAgentCodeIn = wAgentCodeIn, @qCName = wCName FROM mAgent WHERE wStatus = 'A' AND wType = 'AUTH'  AND wAgentCodeIn = @pAgentCodeIn;
	IF @aRowID IS NULL AND @qRowID IS NOT NULL
	BEGIN
		SELECT TOP 1 @aRowID = RowID, @aCName = wCName, @aLineGrp = wLineGrp FROM mAgent WHERE wAgentCodeIn = @qUpLvlAgentCodeIn;
	END

	SELECT @cRowID = RowID, @cCName = wCName, @cCageCodeIn = wCageCodeIn FROM mCage WHERE wStatus = 'A' AND wCompNo = @pCompNo;
	SELECT @nRowID = RowID, @nCurrCode = wCurrCode FROM mCompany WHERE wStatus = 'A' AND wCompNo = @pCompNo;
	SELECT @tRowID = RowID FROM vwTable WHERE wTableCodeIn = @pTableCodeIn;

	IF @aRowID IS NOT NULL AND @cRowID IS NOT NULL AND @nRowID IS NOT NULL AND @tRowID IS NOT NULL BEGIN
		SELECT @csRowID = RowID, @_inputDate = wDate, @_inputShift = wShift FROM eCompShift	WHERE wComplete = 0 AND wCompNo = @pCompNo;
		IF @csRowID IS NULL BEGIN
			GOTO THE_END;
		END
		DECLARE @_periodCodeIn AS VARCHAR(14);
		SET @_periodCodeIn = CAST(@pCompNo AS VARCHAR(11))  + '_' + CAST(YEAR(@_inputDate) AS VARCHAR(4)) + CAST(MONTH(@_inputDate) AS VARCHAR(2)) + '_001';
		DECLARE @_CurrCode AS VARCHAR(3);
		SET @_CurrCode = CASE WHEN CHARINDEX('R', @pCardCode) > 0 THEN 'CNY' ELSE @nCurrCode END;

		INSERT INTO @tResult
		VALUES(@pAgentCodeIn, @aLineGrp, @aCName, @cCageCodeIn, @cCName
			, @pCompNo, @pCardCode, 'N', @_inputDate, @_inputShift
			, @_periodCodeIn, '99', @_CurrCode, @pRollAmt * 10000, @pCashAmt * 10000
			, @pCapitalAmt * 10000, @pIOUAmt * 10000, @pCIOUAmt * 10000, CASE WHEN @pIsAddCaptial = 1 THEN 'KEY' ELSE 'NORM' END, @pIOURefNo
			, '', '0', 1, 1, 1
			, 0, 0, '', DATEADD(HOUR,8, GETUTCDATE()), ''
			, '', '', @pUpdateUserRid, DATEADD(HOUR,8, GETUTCDATE()), @pAgentCode)

		IF EXISTS (SELECT * FROM @tResult WHERE wSetType = 'KEY') BEGIN
			UPDATE @tResult SET wRolling =  ISNULL(wCashAmt,0) + ISNULL(wCapitalAmt, 0) + ISNULL(wIOUAmt, 0) + ISNULL(wCIOUAmt, 0);
		END

		IF (EXISTS (SELECT * FROM @tResult)) AND @aRowID IS NOT NULL AND @pIsPending = 1 BEGIN
			DECLARE @jsonStr NVARCHAR(MAX);
			SET @jsonStr = '{'
						 + '"wActionUser":' + @pActionUser
						 + '"wAgentCodeIn":' + @pAgentCodeIn
						 + '"wCapitalAmt":' + @pCapitalAmt
						 + '"wCardCode":' + @pCardCode
						 + '"wCashAmt":' + @pCashAmt
						 + '"wChipAgentCode":' + @pChipAgentCode
						 + '"wChipAmt":' + @pChipAmt
						 + '"wCIOUAmt":' + @pCIOUAmt
						 + '"wCompNo":' + @pCompNo
						 + '"wTableCodeIn":' + @pTableCodeIn
						 + '"wTableName":' + ''
						 + '"wIOUAmt":' + CAST(@pIOUAmt AS VARCHAR(20))
						 + '"wIOURefNo":' + @pIOURefNo
						 + '"wIsAddCaptial":' + CASE WHEN @pIsAddCaptial = 1 THEN 'true' ELSE 'false' END
						 + '"wMarkerAmt":' + CAST(@pMarkerAmt AS VARCHAR(20))
						 + '"wStoreMarkerAmt":' + CAST(@pStoreMarkerAmt AS VARCHAR(20))
						 + '"wRollAmt":' + CAST((CASE WHEN @pIsAddCaptial = 1 THEN (@pMarkerAmt + @pStoreMarkerAmt + @pCashAmt + @pChipAmt) ELSE @pRollAmt END) AS VARCHAR(20))
						 + '"wAuthPerson":' + ISNULL(@qAgentCodeIn, '')
						 + '"wAuthPersonName":' + ISNULL(@qCName, '')
						 + '"wIsIVR":' +  CASE WHEN @pIsIVR = 1 THEN 'true' ELSE 'false' END
						 + '"wIsCustomer":' + CASE WHEN @pIsCustomer = 1 THEN 'true' ELSE 'false' END
						 + '}';
			DECLARE @_newRowID bigint;
			
			--select @_newRowID = wSeqNo FROM mSeqNo WHERE wCompNo = @pCompNo AND wTableCode = 'eRemoteOperation'
			--IF @_newRowID IS NULL BEGIN
			--	INSERT INTO mSeqNo (wCompNo, wTableCode, wSeqNo, wPrefix)
			--	SELECT @pCompNo, 'eRemoteOperation', (@pCompNo * 100000000 + 10000), ''
			--END
			--UPDATE mSeqNo SET wSeqNo = wSeqNo + 1, @_newRowID = wSeqNo + 1 WHERE wCompNo= @pCompNo AND wTableCode = 'eRemoteOperation';
			EXEC dbo.spaGetRowID @pCompNo, 'eRemoteOperation', 1, @_newRowID OUTPUT;

			INSERT INTO eRemoteOperation(wAgentCodeIn, wCompNo, wData, wRefRID, wRequestID, wStatus, wType, wRequestUpdBy, wRequestDt)
			VALUES(@pAgentCodeIn, @pCompNo, @jsonStr, 0, @_newRowID, 'A'
			, ('ROLL' + CASE WHEN @pIsAddCaptial = 1 THEN '_C' ELSE '' END), ISNULL(@pUpdateUserRid, 0), @_UCTNOW);

			
		END

	END

	UPDATE eRemoteOperation SET wStatus = 'T' , wUpdBy = @pUpdateUserRid, wUpdDt = @_UCTNOW WHERE RowID = @pRowID;

	IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	    COMMIT
	END

	THE_END: 
	BEGIN
		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			ROLLBACK;
		END
	END
	
	SELECT * FROM @tResult;
END TRY
BEGIN CATCH
	-- Write Log
	EXEC spa.WriteErrorLog '', '', 'spq.GetActionRemoteRolling', 'error', '','';
	SET @pMsg = 'spq.GetActionRemoteRolling error'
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

	IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		-- transaction created within this sp
	    ROLLBACK;
	END
	-- Write Log
	EXEC spa.WriteErrorLog @pCompNo, @pCompNo, 'spq.GetActionRemoteRolling', 'error', @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
END CATCH
GO
