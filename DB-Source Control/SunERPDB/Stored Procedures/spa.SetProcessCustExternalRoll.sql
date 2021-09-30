SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetProcessCustExternalRoll]
/*
	版面: 客人轉碼確認, API
*/
(
    @pXML					XML,
    @pActionType			CHAR(1), -- I(Insert)/U(Update)/R(Reject)/E(Exit)
    @pMainCompNo			INT,
    @pNonceToken			VARCHAR(64), 
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT,
	@pCustomerRid			BIGINT OUTPUT,
	@pCustExternalRollRid	BIGINT OUTPUT

	/*	
		--New Customer and buy chip
		exec [spa].[SetProcessCustExternalRoll] 
			@pXML = '<DataSet>
		  <Record wCompNo="10" wCompType="BOOKCOINS" wType="BUYCHIP" wCustomerRid="0" wCapitalAmt="0" wWinLossAmt="0" wCustCName="陳小明" wCustomerID="BC0000001" wAmount="50000" wSysStage="1" wSysStatus="I" wCustExternalRollDtlRid="0" wRollTranRid="0" wUpdBy="1000000000" wCustExternalRollRid="0" />
		</DataSet>', -- xml
			@pActionType = 'I', -- char(1)
			@pMainCompNo = 10, -- int
			@pNonceToken = null, -- varchar(64)
			@pErrCode = 0, -- int
			@pErrMsg = N'', -- nvarchar(200)
			@pCustomerRid = 0, -- bigint
			@pCustExternalRollRid = 0 -- bigint
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'eCustExternalRoll', -- For RowID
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
		@sCustExternalRollRid	BIGINT,      
		@sLastRequestRid		BIGINT,    
		@sXMLStr				NVARCHAR(MAX)	-- For Update Record

	DECLARE 
		@sIsNewCustomer			BIT = 0,
        @sHasCustExternalRoll	BIT = 0,
		@sHasBuyChipRequest		BIT = 0
        
    DECLARE @sReturnRowID TABLE (
    	wCustomerRid			BIGINT,
		wCustExternalRollRid	BIGINT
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
		wCompType VARCHAR(20),
		wCustCName NVARCHAR(60),
		wCustomerID NVARCHAR(50),
		wType VARCHAR(20),
		wAmount NUMERIC(18, 4),
		wWinLossAmt NUMERIC(18, 4),
		wSysStage CHAR(1),
		wSysStatus CHAR(1),
		wCustExternalRollRid BIGINT,
		wCustExternalRollDtlRid BIGINT,
		wRollTranRid BIGINT,
		wUpdBy BIGINT

    )

	--------------------------------------------------------
	-- Normal local use varable
	SELECT @sAgentCodeIn = mst.wValue 
	FROM rollsmary.dbo.mSysTable mst
	WHERE mst.wItemCode = 'CUST_EXTERNAL_ROLLING_AGENT'

	SELECT @sDate = ecs.wDate,
		@sShift = ecs.wShift 
	FROM rollsmary.dbo.eCompShift ecs
	INNER JOIN #sDataSetProcess sdsp
		ON sdsp.wCompNo = ecs.wCompNo
	WHERE ecs.wComplete = 0
	
	--------------------------------------------------------
	/* 
		Checking
		1. Check CompNo is not exist.
		2. Check customer is not exist.
		3. Check customer buychip request record count.
		4. Check current customer rolling request table.
		5. Check playexit action cannot repeat.
	*/
	--------------------------------------------------------
	-- 1. Check CompNo is not exist.
	IF (SELECT COUNT(1) 
		FROM #sDataSetProcess sdsp
		INNER JOIN rollsmary.dbo.mCompany mc 
			ON mc.wCompNo = sdsp.wCompNo) = 0
	BEGIN
		SET @pErrCode = 1002
		SET @pErrMsg = 'ERR_COMP_NOT_EXIST'
		RETURN;
	END

	-- 2. Check customer does not exist
	IF (SELECT COUNT(1) 
		FROM #sDataSetProcess sdsp
		INNER JOIN rollsmary.dbo.mCustExternal mce
			ON mce.wCustomerID = sdsp.wCustomerID) = 0
	BEGIN
		SET @sIsNewCustomer = 1
		SET @sCustomerRID = 0
	END
	ELSE
	BEGIN
		SET @sIsNewCustomer = 0

		SELECT TOP 1 @sCustomerRID = mce.wCustomerRid 
		FROM #sDataSetProcess sdsp
		INNER JOIN rollsmary.dbo.mCustExternal mce
			ON mce.wCustomerID = sdsp.wCustomerID
	END

	-- 3. Check customer buychip request record count.
	IF (
			(
				SELECT COUNT(1)
				FROM rollsmary.dbo.eCustExternalRoll ecer
				INNER JOIN rollsmary.dbo.eCustExternalRollDtl ecerd
					ON ecerd.wCustExternalRollRid = ecer.RowID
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


	-- 4. Check current customer rolling request table
	IF (SELECT COUNT(1) 
		FROM rollsmary.dbo.eCustExternalRoll ecer
		WHERE ecer.wStatus = 'O'
			AND ecer.wCustomerRid = @sCustomerRID
		) > 0
	BEGIN 
		SET @sHasCustExternalRoll = 1

		SELECT @sCustExternalRollRid = ecer.RowID
		FROM rollsmary.dbo.eCustExternalRoll ecer
		WHERE ecer.wStatus = 'O'
			AND ecer.wCustomerRid = @sCustomerRID
	END

	-- 5. Check playexit action cannot repeat.
	IF (SELECT COUNT(1) 
		FROM #sDataSetProcess sdsp
		INNER JOIN rollsmary.dbo.eCustExternalRoll ecer
			ON ecer.wCompNo = sdsp.wCompNo
		INNER JOIN rollsmary.dbo.eCustExternalRollDtl ecerd
			ON ecerd.wCustExternalRollRid = ecer.RowID
		WHERE ecerd.wCustExternalRollRid = @sCustExternalRollRid
			AND ecerd.wType IN ('PLAYEXIT')
		) > 0
	BEGIN 
		SET @pErrCode = 0
		SET @pErrMsg = ''

		RETURN;
	END

	--------------------------------------------------------
	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
		
		--------------------------------------------------------
		--Add New customer and mCustExternal
		IF (@pActionType = 'I' AND @sIsNewCustomer = 1)
		BEGIN
			--Insert 'mCustomer'
			SELECT @sXMLStr = (
					SELECT 0 AS RowID,
						s.wCompNo,
						(
							SELECT TOP 1 wCageCodeIn
							FROM rollsmary.dbo.mCage m
							WHERE m.wCompNo = s.wCompNo
							) AS wCageCodeIn,
						@sAgentCodeIn AS wAgentCodeIn,
						s.wCustCName + '(' + s.wCustomerID + ')' AS wCustCName,
						'A' AS wStatus,
						'CustExtRoll' AS wType,
						s.wUpdBy AS wUpdBy,
						@sNow AS wUpdDt,
						NULL AS wGroup,
						'N' AS wIsTelbet
					FROM #sDataSetProcess s
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)
			EXEC rollsmary.[spa].[SetCustomer] @sXMLStr, 'I', @pMainCompNo, @pNonceToken, 'N', @sCustomerRID OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT
			IF @pErrCode > 0
			BEGIN
				RAISERROR ( 'UPDATE CUSTOMER TRAN ERROR', 16, 1 );
				SET @pErrCode = 1001
				SET @pErrMsg = 'UPDATE CUSTOMER TRAN ERROR'
			END

			--Insert 'mCustExternal'
			SELECT @sXMLStr = (
					SELECT @sCustomerRID AS wCustomerRid,
						s.wCompType,
						s.wCustomerID,
						s.wUpdBy
					FROM #sDataSetProcess s
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)
			EXEC rollsmary.[spa].[SetCustExternal] @sXMLStr, 'I', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sCustomerRID OUTPUT
			IF @pErrCode > 0
			BEGIN
				RAISERROR ( 'UPDATE CUSTOMER EXTERNAL ERROR', 16, 1 );
				SET @pErrCode = 1001
				SET @pErrMsg = 'UPDATE CUSTOMER EXTERNAL ERROR'
			END
		END
		--------------------------------------------------------

		IF @pActionType = 'I'
		BEGIN
			--Add New Customer buy chip record (header and details)
			IF (@sHasCustExternalRoll = 0 AND @sHasBuyChipRequest = 0)
			BEGIN 
				--New Buychip request
				SELECT @sXMLStr = (
						SELECT 0 AS RowID,
							s.wCompNo,
							@sDate AS wDate,
							@sShift AS wShift,
							@sNow AS wCurDateTime,
							@sAgentCodeIn AS wAgentCodeIn,
							@sCustomerRID AS wCustomerRid,
							s.wRollTranRid AS wRollTranRid,
							'CNY' AS wCurrCode,
							0 AS wTotRollingAmt,
							0 AS wTotWinLoss, 
							'O' AS wStatus,
							s.wSysStage AS wSysStage,
							s.wUpdBy
						FROM #sDataSetProcess s
						FOR XML RAW('Record'),
							ROOT('DataSet')
						)
				EXEC rollsmary.[spa].[SetCustExternalRoll] @sXMLStr, 'I', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sCustExternalRollRid OUTPUT

				SELECT @sXMLStr = (
						SELECT 0 AS RowID,
							@sCustExternalRollRid AS wCustExternalRollRid,
							@sNow AS wCurDateTime,
							'BUYCHIP' AS wType,
							s.wAmount AS wAmount,
							'' AS wHoldRefNo,
							s.wSysStatus AS wSysStatus,
							'O' AS wResponseStatus,
							s.wUpdBy
						FROM #sDataSetProcess s
						FOR XML RAW('Record'),
							ROOT('DataSet')
						)
				EXEC rollsmary.[spa].[SetCustExternalRollDtl] @sXMLStr, 'I', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sLastRequestRid OUTPUT
			END
			ELSE IF (@sHasCustExternalRoll = 1 AND @sHasBuyChipRequest = 0)
			BEGIN 
				--Add capital buychip request
				SELECT @sXMLStr = (
						SELECT @sCustExternalRollRid AS RowID,
							s.wSysStage AS wSysStage,
							s.wUpdBy
						FROM #sDataSetProcess s
						FOR XML RAW('Record'),
							ROOT('DataSet')
						)
				EXEC rollsmary.[spa].[SetCustExternalRoll] @sXMLStr, 'U', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sCustExternalRollRid OUTPUT

				SELECT @sXMLStr = (
						SELECT 0 AS RowID,
							@sCustExternalRollRid AS wCustExternalRollRid,
							@sNow AS wCurDateTime,
							'BUYCHIP' AS wType,
							s.wAmount AS wAmount,
							'' AS wHoldRefNo,
							s.wSysStatus AS wSysStatus,
							'O' AS wResponseStatus,
							s.wUpdBy
						FROM #sDataSetProcess s
						FOR XML RAW('Record'),
							ROOT('DataSet')
						)
				EXEC rollsmary.[spa].[SetCustExternalRollDtl] @sXMLStr, 'I', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sLastRequestRid OUTPUT
			END
            
		END
		ELSE IF @pActionType = 'U'
		BEGIN
			-- Update request system status.
			UPDATE ecerd
			SET ecerd.wSysStatus = sdsp.wSysStatus, 
				ecerd.wUpdDt = dbo.fnUTC8Now()
			FROM #sDataSetProcess sdsp
			INNER JOIN rollsmary.dbo.eCustExternalRollDtl ecerd
				ON ecerd.RowID = sdsp.wCustExternalRollDtlRid

			UPDATE ecer
			SET ecer.wSysStage = sdsp.wSysStage,
				ecer.wRollTranRid = sdsp.wRollTranRid,
				ecer.wTotRollingAmt = CASE WHEN (sdsp.wSysStatus = 'S') THEN ecer.wTotRollingAmt + ecerd.wAmount ELSE ecer.wTotRollingAmt END, 
				ecer.wUpdDt = dbo.fnUTC8Now()
			FROM #sDataSetProcess sdsp
			INNER JOIN rollsmary.dbo.eCustExternalRollDtl ecerd
				ON ecerd.RowID = sdsp.wCustExternalRollDtlRid
			INNER JOIN rollsmary.dbo.eCustExternalRoll ecer
				ON ecer.RowID = ecerd.wCustExternalRollRid

		END
		ELSE IF @pActionType = 'R'
		BEGIN
			-- Update request status to reject.
			UPDATE ecerd
			SET wSysStatus = sdsp.wSysStatus, 
				ecerd.wUpdDt = dbo.fnUTC8Now()
			FROM #sDataSetProcess sdsp
			INNER JOIN rollsmary.dbo.eCustExternalRollDtl ecerd
				ON ecerd.RowID = sdsp.wCustExternalRollDtlRid

			UPDATE ecer
			SET ecer.wSysStage = sdsp.wSysStage, 
				ecer.wUpdDt = dbo.fnUTC8Now()
			FROM #sDataSetProcess sdsp
			INNER JOIN rollsmary.dbo.eCustExternalRollDtl ecerd
				ON ecerd.RowID = sdsp.wCustExternalRollDtlRid
			INNER JOIN rollsmary.dbo.eCustExternalRoll ecer
				ON ecer.RowID = ecerd.wCustExternalRollRid

			IF (
				SELECT COUNT(1) FROM rollsmary.dbo.eCustExternalRoll ecer
				INNER JOIN rollsmary.dbo.eCustExternalRollDtl ecerd
					ON ecerd.wCustExternalRollRid = ecer.RowID
				WHERE ecer.RowID = @sCustExternalRollRid
					AND ecerd.wSysStatus = 'S'
				) = 0
			BEGIN 
				UPDATE ecer
				SET ecer.wStatus = 'C'
				FROM rollsmary.dbo.eCustExternalRoll ecer
				WHERE ecer.RowID = @sCustExternalRollRid
			END
            
		END
        ELSE IF @pActionType = 'E'
		BEGIN 
			--Add capital buychip request
			SELECT @sXMLStr = (
					SELECT s.wCustExternalRollRid AS RowID,
						s.wWinLossAmt AS wTotWinLoss,
						s.wSysStage AS wSysStage,
						s.wUpdBy
					FROM #sDataSetProcess s
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)
			EXEC rollsmary.[spa].[SetCustExternalRoll] @sXMLStr, 'U', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sCustExternalRollRid OUTPUT

			SELECT @sXMLStr = (
					SELECT 0 AS RowID,
						@sCustExternalRollRid AS wCustExternalRollRid,
						@sNow AS wCurDateTime,
						'PLAYEXIT' AS wType,
						s.wWinLossAmt AS wAmount,
						'' AS wHoldRefNo,
						s.wSysStatus AS wSysStatus,
						'O' AS wResponseStatus,
						s.wUpdBy
					FROM #sDataSetProcess s
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)
			EXEC rollsmary.[spa].[SetCustExternalRollDtl] @sXMLStr, 'I', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sLastRequestRid OUTPUT

		END
        
		--------------------------------------------------------
		-- Set output value
		SET @pCustomerRID = @sCustomerRID
		SET @pCustExternalRollRid = @sCustExternalRollRid

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
    		COMMIT
		END
		
		--------------------------------------------------------
		-- Write API log
		EXEC rollsmary.[spa].[WriteApiLog]
				@pCompNo = 0,
				@pApiName = N'SetProcessCustExternalRoll',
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
		SELECT @pCustomerRid, @pCustExternalRollRid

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
  		EXEC rollsmary.spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
    END CATCH

	EXEC sp_xml_removedocument @sDocHandle

END
GO
