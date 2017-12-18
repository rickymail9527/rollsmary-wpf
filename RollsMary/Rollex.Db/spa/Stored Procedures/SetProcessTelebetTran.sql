CREATE PROCEDURE [spa].[SetProcessTelebetTran]
/*
	版面: 客人轉碼確認, API
*/
(
    @pXML					XML,
    @pActionType			CHAR(1), -- I(Insert)/E(Exit)
	@pUpdBy					BIGINT,
    @pMainCompNo			INT,
    @pNonceToken			VARCHAR(64), 
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT,
	@pTelebetTranRid		BIGINT OUTPUT

	/*	
		--New Customer and buy chip
		exec [spa].[SetProcessTelebetTran] 
			@pXML = '<DataSet>
		  <Record wCompNo="10" wCageCodeIn="1000000001" wType="BUYCHIP" wCurrCode="HKD" wAgentCodeIn="1000049270" wCustomerRid="26000000010033" wTelbTranVer="2" wAmount="100000" wWinLossAmt="0" wRollTranRid="0" wUpdBy="1000000000"/>
		</DataSet>', -- xml
			@pActionType = 'I', -- char(1)
			@pUpdBy = '1000000000',
			@pMainCompNo = 10, -- int
			@pNonceToken = null, -- varchar(64)
			@pErrCode = 0, -- int
			@pErrMsg = N'', -- nvarchar(200)
			@pTelebetTranRid = 0 -- bigint
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'eTelebetTran', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
        @sRowID					BIGINT = 0,
        @sDocHandle				INT

	DECLARE 
		@sNow					DATETIME2(7) = dbo.fnUTC8Now(),  
		@sAgentCodeIn			VARCHAR(14),
		@sDate					DATE,
		@sShift					CHAR(1),
		@sCustomerRID			BIGINT,      
		@sTelebetTranRid		BIGINT,      
		@sLastRequestRid		BIGINT,    
		@sXMLStr				NVARCHAR(MAX),	-- For Update Record
		@sCustCurrCode			VARCHAR(3)

	DECLARE 
		@sIsNewCustomer			BIT = 0,
        @sHasTelebetTran		BIT = 0,
		@sHasBuyChipRequest		BIT = 0
        
    DECLARE @sReturnRowID TABLE (
    	wCustomerRid			BIGINT,
		wTelebetTranRid			BIGINT
    )
	
	DECLARE @vLogInfo NVARCHAR(1000)
	SET @vLogInfo = CONCAT('pXML=', CAST(@pXML AS NVARCHAR(1000)));
	--dbml 
	--SELECT wCustomerRid ,
	--    wCustExternalRollRid
	--FROM @sReturnRowID
	--RETURN;
        
    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
    
    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
    
    -- 
    SELECT
    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
        *
    INTO
    	#sDataSetProcess
    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT,
		wCompNo INT,
		wCageCodeIn varchar(14),
		wAgentCodeIn varchar(14),
		wCustomerID NVARCHAR(50),
		wCustomerRid bigint,
		wType VARCHAR(20),
		wAmount NUMERIC(18, 4),
		wCurrCode varchar(3),
		wWinLossAmt NUMERIC(18, 4),
		wSysStage CHAR(1),
		wSysStatus CHAR(1),
		wTelbTranVer int,
		wTelebetTranRid BIGINT,
		wRollTranRid BIGINT,
		wSessionID bigint,
		wUpdBy BIGINT

    )

	--------------------------------------------------------
	-- Normal local use varable
	--SELECT @sAgentCodeIn = mst.wValue 
	--FROM dbo.mSysTable mst
	--WHERE mst.wItemCode = 'CUST_EXTERNAL_ROLLING_AGENT'

	SELECT @sDate = ecs.wDate,
		@sShift = ecs.wShift 
	FROM dbo.eCompShift ecs
	INNER JOIN #sDataSetProcess sdsp
		ON sdsp.wCompNo = ecs.wCompNo AND sdsp.wCageCodeIn = ecs.wCageCodeIn
	WHERE ecs.wComplete = 0
	
	--------------------------------------------------------
	/* 
		Checking
		1. Check CompNo is not exist.
		2. Check CageCodeIn is not exist.
		3. Check customer is not exist.
		4. Check customer buychip request record count.
		5. Check current customer rolling request table.
		6. Check playexit action cannot repeat.
	*/
	--------------------------------------------------------
	-- 1. Check CompNo is not exist.
	IF (SELECT COUNT(1) 
		FROM #sDataSetProcess sdsp
		INNER JOIN dbo.mCompany mc 
			ON mc.wCompNo = sdsp.wCompNo) = 0
	BEGIN
		SET @pErrCode = 1002
		SET @pErrMsg = 'ERR_COMP_NOT_EXIST'
		RETURN;
	END

	-- 2. Check CageCodeIn is not exist.
	IF (SELECT COUNT(1) 
		FROM #sDataSetProcess sdsp
		INNER JOIN dbo.mCage mc 
			ON mc.wCompNo = sdsp.wCompNo AND mc.wCageCodeIn = sdsp.wCageCodeIn) = 0
	BEGIN
		SET @pErrCode = 1002
		SET @pErrMsg = 'ERR_CAGE_NOT_EXIST'
		RETURN;
	END

	-- 3. Check customer does not exist
	IF (SELECT COUNT(1) 
		FROM #sDataSetProcess sdsp
		INNER JOIN dbo.mCustomer mc
			ON mc.RowID = sdsp.wCustomerRid) = 0
	BEGIN

		SELECT TOP 1 @sCustomerRID = mc.RowID, @sCustCurrCode = mc.wTelbCurrCode
		FROM #sDataSetProcess sdsp
		INNER JOIN dbo.mCustomer mc
			ON mc.wTelbCustomerID = sdsp.wCustomerID

	END
	ELSE
	BEGIN

		SELECT TOP 1 @sCustomerRID = sdsp.wCustomerRid, @sCustCurrCode = mc.wTelbCurrCode
		FROM #sDataSetProcess sdsp
		INNER JOIN dbo.mCustomer mc ON sdsp.wCustomerRid = mc.RowID
	END

	-- 4. Check customer buychip request record count.
	IF (
			(
				SELECT COUNT(1)
				FROM dbo.eTelebetTran ecer
				INNER JOIN dbo.eTelebetTranDtl ecerd
					ON ecerd.wTelebetTranRid = ecer.RowID
				WHERE ecer.wCustomerRid = @sCustomerRID
					AND ecerd.wSysStatus = 'I'
					AND ecerd.wType IN ('BUYCHIP')
				) > 0
			AND @pActionType = 'I'
			)
	BEGIN
		SET @sHasBuyChipRequest = 1
		SET @pErrCode = 1003
		SET @pErrMsg = 'ERR_ALREADY_BUY_CHIP'

		RETURN;
	END


	-- 5. Check current customer rolling request table
	IF (SELECT COUNT(1) 
		FROM dbo.eTelebetTran ecer
		WHERE ecer.wStatus = 'O'
			AND ecer.wCustomerRid = @sCustomerRID
		) > 0
	BEGIN 
		SET @sHasTelebetTran = 1

		SELECT @sTelebetTranRid = ecer.RowID
		FROM dbo.eTelebetTran ecer
		WHERE ecer.wStatus = 'O'
			AND ecer.wCustomerRid = @sCustomerRID
	END

	-- 6. Check playexit action cannot repeat.
	IF (SELECT COUNT(1) 
		FROM #sDataSetProcess sdsp
		INNER JOIN dbo.eTelebetTran ecer
			ON ecer.wCompNo = sdsp.wCompNo AND ecer.wCageCodeIn = sdsp.wCageCodeIn
		INNER JOIN dbo.eTelebetTranDtl ecerd
			ON ecerd.wTelebetTranRid = ecer.RowID
		WHERE ecerd.wTelebetTranRid = @sTelebetTranRid
			AND ecerd.wType IN ('PLAYEXIT')
		) > 0
	BEGIN 
		SET @pErrCode = 0
		SET @pErrMsg = ''

		RETURN;
	END

	-- 7. Check currency code
	IF (SELECT TOP 1 wCurrCode FROM #sDataSetProcess) <> @sCustCurrCode BEGIN
		SET @pErrCode = 1007
		SET @pErrMsg = 'ERR_INCORRECT_CURRCODE'

		RETURN;
	END


	--------------------------------------------------------
	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
		
		--------------------------------------------------------

		IF @pActionType = 'I'
		BEGIN
			--Add New Customer buy chip record (header and details)
			IF (@sHasTelebetTran = 0 AND @sHasBuyChipRequest = 0)
			BEGIN 
				--New Buychip request
				SELECT @sXMLStr = (
						SELECT 0 AS RowID,
							s.wCompNo,
							s.wCageCodeIn,
							@sDate AS wDate,
							@sShift AS wShift,
							@sNow AS wCurDateTime,
							s.wAgentCodeIn AS wAgentCodeIn,
							@sCustomerRID AS wCustomerRid,
							s.wTelbTranVer,
							0 AS wSessionID,
							s.wRollTranRid AS wRollTranRid,
							s.wCurrCode AS wCurrCode,
							0 AS wTotRollingAmt,
							0 AS wTotWinLoss, 
							'O' AS wStatus,
							'1' AS wSysStage,
							@pUpdBy AS wUpdBy,
							@sNow AS wUpdDt
						FROM #sDataSetProcess s
						FOR XML RAW('Record'),
							ROOT('DataSet')
						)
				EXEC [spa].[SetTelebetTran] @sXMLStr, 'I', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sTelebetTranRid OUTPUT

				SELECT @sXMLStr = (
						SELECT 0 AS RowID,
							@sTelebetTranRid AS wTelebetTranRid,
							@sNow AS wCurDateTime,
							'BUYCHIP' AS wType,
							s.wAmount AS wAmount,
							'' AS wHoldRefNo,
							'' AS wBPlayRefNo,							
							'O' AS wSysStatus,
							'O' AS wResponseStatus,
							@pUpdBy AS wUpdBy,
							@sNow AS wUpdDt
						FROM #sDataSetProcess s
						FOR XML RAW('Record'),
							ROOT('DataSet')
						)
				EXEC [spa].[SetTelebetTranDtl] @sXMLStr, 'I', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sLastRequestRid OUTPUT
			END
			ELSE IF (@sHasTelebetTran = 1 AND @sHasBuyChipRequest = 0)
			BEGIN 
				--Add capital buychip request
				SELECT @sXMLStr = (
						SELECT @sTelebetTranRid AS RowID,
							'1' AS wSysStage,
							@pUpdBy AS wUpdBy,
							@sNow AS wUpdDt
						FROM #sDataSetProcess s
						FOR XML RAW('Record'),
							ROOT('DataSet')
						)
				EXEC [spa].[SetTelebetTran] @sXMLStr, 'U', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sTelebetTranRid OUTPUT

				SELECT @sXMLStr = (
						SELECT 0 AS RowID,
							@sTelebetTranRid AS wTelebetTranRid,
							@sNow AS wCurDateTime,
							'BUYCHIP' AS wType,
							s.wAmount AS wAmount,
							'' AS wHoldRefNo,
							'' AS wBPlayRefNo,					
							'O' AS wSysStatus,
							'O' AS wResponseStatus,
							@pUpdBy AS wUpdBy,
							@sNow AS wUpdDt
						FROM #sDataSetProcess s
						FOR XML RAW('Record'),
							ROOT('DataSet')
						)
				EXEC [spa].[SetTelebetTranDtl] @sXMLStr, 'I', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sLastRequestRid OUTPUT
			END
            
		END
        ELSE IF @pActionType = 'E'
		BEGIN 
			--Add capital buychip request
			SELECT @sXMLStr = (
					SELECT s.wTelebetTranRid  AS RowID,
						s.wWinLossAmt AS wTotWinLoss,
						'4' AS wSysStage,
						'C' AS wStatus,
						@pUpdBy AS wUpdBy,
						@sNow AS wUpdDt
					FROM #sDataSetProcess s
					Left join eTelebetTran ttb ON ttb.wCompNo = s.wCompNo AND ttb.wCageCodeIn = s.wCageCodeIn AND ttb.wCustomerRid = @sCustomerRID
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)
			EXEC [spa].[SetTelebetTran] @sXMLStr, 'U', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sTelebetTranRid OUTPUT

			SELECT @sXMLStr = (
					SELECT 0 AS RowID,
						@sTelebetTranRid AS wTelebetTranRid,
						@sNow AS wCurDateTime,
						'PLAYEXIT' AS wType,
						s.wWinLossAmt AS wAmount,
						'' AS wHoldRefNo,
						'' AS wBPlayRefNo,
						'C' AS wSysStatus,
						'C' AS wResponseStatus,
						@pUpdBy AS wUpdBy,
						@sNow AS wUpdDt
					FROM #sDataSetProcess s
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)
			EXEC [spa].[SetTelebetTranDtl] @sXMLStr, 'I', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sLastRequestRid OUTPUT

		END
        
		--------------------------------------------------------
		-- Set output value
		SET @pTelebetTranRid = @sTelebetTranRid

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
    		COMMIT
		END
		
		--------------------------------------------------------
		-- Write API log
		EXEC [spa].[WriteApiLog]
				@pCompNo = 0,
				@pApiName = N'SetProcessTelebetTran',
				@pQueryStr = 'Insert',
				@pPostData = @vLogInfo,
				@pTranType = 'O',
				@pSrc = 'Rollex',
				@pResponse = @pErrMsg,
				@pFailCnt = 0,
				@pReferRID = @sLastRequestRid,
				@pStatus = 'C',
				@pActionDt = NULL,
				@pType = ''
		--------------------------------------------------------
		-- Return data
		SELECT @pTelebetTranRid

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