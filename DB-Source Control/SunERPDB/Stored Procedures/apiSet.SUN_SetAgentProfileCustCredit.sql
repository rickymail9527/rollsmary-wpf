SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SUN_SetAgentProfileCustCredit] (
	/*
		******test1 SCHEMA  2019-06-19即將刪除 舊的AgentProfile SP,  已經不用,刪除Code後就將這個sp 改爲 test1 SCHEMA ********
		DECLARE @sErrCode INT = 0,
				@sErrMsg NVARCHAR(200)

		EXEC SUNERP.[apiSet].[SUN_SetAgentProfileCustCredit] '2100032782', 'HK',80000000010020, 100000, '2018-12-30 12:00:00','N', 0, @sErrCode OUTPUT, @sErrMsg OUTPUT
		SELECT @sErrCode, @sErrMsg 

		Remark:個人化設定Api-->13.Set Agent Profile Cust Credit獨立客人批額setAgentProfileCustCredit
	*/
	@pAgentCodeIn VARCHAR(14) = '',
	@pLocationGrp VARCHAR(30) = '',
	@pCustomerRID BIGINT = 0,
	@pCustCreditAmount NUMERIC(18,4),
	@pExpiryDate DATETIME2(7),
	@pIsDelete CHAR(1) = '',  -- Y OR N
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY

		DECLARE @sBeginTranCount INT = 0,
				@sUpdDt	DATETIME2(7) = dbo.fnUTC8Now()

		SET @pErrCode = 0
		SET @pErrMsg = ''
		----------result set-----------
		--DECLARE @sResultSet TABLE (
		--  RowID  BIGINT
		--)     
		--SELECT * FROM @sResultSet; RETURN
		---------end result set--------

		IF NOT EXISTS(SELECT 1 FROM RollsMary.dbo.mAgent ma WITH(NOLOCK) WHERE ma.wAgentCodeIn = @pAgentCodeIn AND ma.wStatus = 'A')
		BEGIN
			SET @pErrCode = 1001
			SET @pErrMsg = 'ERR_AGENT_NOT_FOUND'
		END 

		IF ISNULL(@pIsDelete,'') <> 'Y'  
		BEGIN
			IF(ISNULL(@pAgentCodeIn,'') = '' OR ISNULL(@pLocationGrp,'') = '' OR ISNULL(@pCustomerRID,0) = 0 OR ISNULL(@pCustCreditAmount,0) <=0 OR @pExpiryDate IS NULL)
			BEGIN
				SET @pErrCode = 1000
				SET @pErrMsg = 'ERR_REQUIRED_ATTR_MISSING'
			END


			IF @pLocationGrp <> 'all'
			BEGIN
				IF NOT EXISTS(SELECT 1 FROM RollsMary.dbo.mLookUp l WITH(NOLOCK) WHERE l.wCode = @pLocationGrp AND l.wActive = 'Y' AND l.wType = 'PROFILE_LOC')
				BEGIN
					SET @pErrCode = 1001
					SET @pErrMsg = 'ERR_LOCATION_NOT_FOUND'
				END 
			END

			IF NOT EXISTS(SELECT 1 FROM dbo.Customer c WITH(NOLOCK) WHERE c.RowID = @pCustomerRID AND c.RecStatus = 'A')
			BEGIN
				SET @pErrCode = 1002
				SET @pErrMsg = 'ERR_CUSTOMERID_NOT_FOUND'
			END 

			IF NOT EXISTS (SELECT 1 FROM dbo.CustomerRelate cr WITH (NOLOCK) WHERE cr.AgentCodeIn = @pAgentCodeIn AND cr.CustomerRID = @pCustomerRID AND cr.RecStatus = 'A')
			BEGIN
				SET @pErrCode = 1003
				SET @pErrMsg = 'ERR_RELATE_AGENT_CUSTOMER'
			END
		END

		IF ISNULL(@pErrCode,0) = 0 AND ISNULL(@pErrMsg,'') = ''
		BEGIN
			IF @sBeginTranCount = 0 BEGIN
        		BEGIN TRAN
			END

			DECLARE @sXMLStr NVARCHAR(MAX) = '',
					@sRecCount INT = 0,
					@sOrgOutstandingAmount NUMERIC(18,4) = 0,
					@sOrgCustCreditAmount NUMERIC(18,4) = 0

			SELECT @sRecCount = COUNT(1) FROM dbo.AgentProfileCustCredit WITH(NOLOCK) WHERE AgentCodeIn = @pAgentCodeIn AND CustomerRID = @pCustomerRID AND RecStatus = 'A'

			IF @sRecCount > 1
			BEGIN
				--APPS不可以Save，因為已經存在多個地區的記錄，隻有RollsMary可以Set多個地區的
				SET @pErrCode = 1004
				SET @pErrMsg = 'ERR_EXIST_MULTI_LOCATIOIN_RECORD'
			END
			ELSE IF @sRecCount = 1
			BEGIN 
				SELECT 
					@sOrgOutstandingAmount = OutstandingAmount,
					@sOrgCustCreditAmount = CustCreditAmount
				FROM dbo.AgentProfileCustCredit apcc WITH(NOLOCK)
				WHERE AgentCodeIn = @pAgentCodeIn AND 
						CustomerRID = @pCustomerRID AND 
						RecStatus = 'A'

				--已經用了的大於設置的信貸額，暫時不給設置
				IF(ISNULL(@pIsDelete,'') <> 'Y') AND (@sOrgCustCreditAmount - @sOrgOutstandingAmount > @sOrgCustCreditAmount)
				BEGIN
					SET @pErrCode = 1005
					SET @pErrMsg = 'ERR_CREDITAMOUNT_NEED_MORETHEN_USED'
				END
				ELSE
				BEGIN
					SELECT @sXMLStr = (
							SELECT 
								apcc.RowID AS RowID,
								apcc.CrtTimestamp AS CrtTimestamp,
								@pLocationGrp AS LocationGrp,
								apcc.AgentCodeIn AS AgentCodeIn,
								apcc.CustomerRID AS CustomerRID,
								@pCustCreditAmount -(@sOrgCustCreditAmount- @sOrgOutstandingAmount) AS OutstandingAmount, --需要用新的信貸額 - 已經使用的
								@pCustCreditAmount AS CustCreditAmount,
								@pExpiryDate AS ExpiryDate,
								apcc.RecStatus AS RecStatus,
								100000001 AS UpdBy, --直接用Apps交易的經手人
								@sUpdDt AS UpdDT
							FROM dbo.AgentProfileCustCredit apcc WITH(NOLOCK)
							WHERE AgentCodeIn = @pAgentCodeIn AND 
								  CustomerRID = @pCustomerRID AND 
								  RecStatus = 'A'
							FOR XML RAW('Record'),
								ROOT('DataSet')
						)

					DECLARE @sActionType CHAR(1) = 'U';
					IF ISNULL(@pIsDelete,'') = 'Y' BEGIN 
					SET @sActionType = 'D' END

					EXEC spa.SetAgentProfileCustCredit @pXML = @sXMLStr,                 -- xml
												   @pActionType = @sActionType,            -- char(1)
												   @pMainCompNo = 0,             -- int
												   @pTestMode = 0,               -- int
												   @pNonceToken = '',            -- varchar(64)
												   @pReturnResultSet = 'N',       -- char(1)
												   @pErrCode = @pErrCode OUTPUT, -- int
												   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				END
			END
			ELSE
			BEGIN
				SELECT @sXMLStr = (
							SELECT 
								0 AS RowID,
								@sUpdDt AS CrtTimestamp,
								@pLocationGrp AS LocationGrp,
								@pAgentCodeIn AS AgentCodeIn,
								@pCustomerRID AS CustomerRID,
								@pCustCreditAmount AS OutstandingAmount, --新增的話OutstandingAmount直接用CustCreditAmount
								@pCustCreditAmount AS CustCreditAmount,
								@pExpiryDate AS ExpiryDate,
								'A' AS RecStatus,
								100000001 AS UpdBy, --直接用Apps交易的經手人
								@sUpdDt AS UpdDT
							FOR XML RAW('Record'),
								ROOT('DataSet')
						)

				EXEC spa.SetAgentProfileCustCredit @pXML = @sXMLStr,                 -- xml
												   @pActionType = 'I',            -- char(1)
												   @pMainCompNo = 0,             -- int
												   @pTestMode = 0,               -- int
												   @pNonceToken = '',            -- varchar(64)
												   @pReturnResultSet = 'N',       -- char(1)
												   @pErrCode = @pErrCode OUTPUT, -- int
												   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			
			END

			IF @sBeginTranCount = 0 AND @@trancount > 0 
			BEGIN
				IF @pTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
			END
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
        
			SET @sErrorNum = ERROR_NUMBER();
			SET @sCatchErrorMessage = ERROR_MESSAGE();
			SET @xstate = XACT_STATE();
			SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
		IF ISNULL(@pErrCode, 0) = 0 BEGIN
			SET @pErrCode = 999;
		END
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
	
		IF @sBeginTranCount = 0 BEGIN
				IF @xstate <> 0
				ROLLBACK;
			EXEC spa.WriteErrorLog 0, 0, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
			THROW
	END CATCH
	--*/
END
GO
