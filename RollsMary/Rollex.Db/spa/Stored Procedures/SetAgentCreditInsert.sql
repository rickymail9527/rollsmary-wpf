CREATE PROCEDURE [spa].[SetAgentCreditInsert]
/*

from Wcf.View.cs->InsertVwAgentCredit
*/
	@pXML		    XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
		SET NOCOUNT ON;
		DECLARE @pAgentCodeIn VARCHAR(14);

		DECLARE
			@sCreditTranXml			XML,
			@sAgentXml				XML,
	        @sThisTableName			VARCHAR(50) = 'eCreditTran', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
			@sRtnRowID				BIGINT = 0

		DECLARE @sIouContractNo			NVARCHAR(50) = '' ,
				@sIouContractNoChanged	BIT = 0,
				@sCreditUpDown			DECIMAL = 0,
				@sIsDirectCreditAcc		CHAR(1) = 'N',
				@sOrgCreditExpiryDate	DATE,
				@sDirectCreditExpiryDay	INT = 0,
				@sIsEnableCashContractNo NVARCHAR(10) = '';

	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    );

		DECLARE @sReturnAgent TABLE (
	    	wAgentCodeIn		VARCHAR(14),
			wIouContractNo		NVARCHAR(50)
	    );

		

	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = 'OK';

	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	    --  eCreditTran
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSetProcess
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wCurDateTime datetime2(7),wAgentCodeIn varchar(14),
	                    wType varchar(10),wCreditDay int,wCreditAmt numeric(18, 4),wCashLoanAmt numeric(18, 4),wCapitalAmt numeric(18, 4),
	                    wCreditCapitalAmt numeric(18, 4),wMthInterestAmt numeric(18, 4),wStoreCashChip numeric(38, 10),wMasterCasinoCreditAmt numeric(18, 4),wPercent numeric(18, 4),
	                    wGuarantorCodeIn varchar(14),wCreateDate date,wRemark nvarchar(500),wStatus char(1),wUpdBy bigint,
	                    wUpdDt datetime2(7),wURemark varchar(20),wCreditAmtYellow numeric(18, 4),wCreditAmtForeign numeric(18, 4),wAgentCode nvarchar(20),
	                    wCName nvarchar(30),wEName nvarchar(40),wAllLevelAgentCodeIn varchar(200),wLineGrp nvarchar(10),wViewGrp varchar(50),
	                    wIsDirectCreditAcc char(1),wUserCName nvarchar(30),wAgentCode_Display nvarchar(30),wCreditForeign_Type varchar(2),wCreditYellow_Type varchar(2),
	                    wCreditAmtDiff numeric(18, 4),wCapitalAmtDiff numeric(18, 4),wMthInterestAmtDiff numeric(18, 4),wCreditCapitalAmtDiff numeric(18, 4),wMasterCasinoCreditAmtDiff numeric(18, 4),
	                    wCashLoanAmtDiff numeric(18, 4),wCreditAmtYellowDiff numeric(18, 4),wCreditAmtForeignDiff numeric(18, 4),wURemarkDiff varchar(20),wCreditYellow_TypeDiff varchar(2),
	                    wCreditForeign_TypeDiff varchar(2),wIOUContractNo nvarchar(50),wAuthBy bigint,wLocationGrp varchar(15),wCurrCode varchar(3),
	                    wExpiryDateTime datetime2(7),wForeignCapitalAmt numeric(18, 4),wForeignCapitalAmtDiff numeric(18, 4),wFxRate numeric(12, 6),wShareDate DATE,wCreditExpiryDate DATE,
						wExtGrpCreditAmt numeric(18, 4),wExtGrpCreditAmtDiff NUMERIC(18, 4)
	    );

		--SELECT TOP 1
		--		@pAgentCodeIn = wAgentCodeIn
		--  FROM #sDataSetProcess;

		SELECT TOP 1  @sIsEnableCashContractNo = wValue 
			FROM [dbo].[mSysTable] 
			WHERE wItemCode = 'IS_ENABLE_IOUCONTRACTNO';

	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...

	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
			DECLARE @cRowNum bigint,@cCapitalAmt numeric(18, 4),@cAgentCodeIn varchar(14),@cCurrCode varchar(3), @lastCapitalAmt decimal  = -1, @pHasCapital bit,
			@dRowId bigint,@dCapitalAmt numeric(18, 4),@rtnRowId bigint,
			@isQLine bit,@isTerminable bit;



	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
			DECLARE cur1 CURSOR LOCAL FOR
			SELECT wRowNum,wAgentCodeIn,wCurrCode,wCapitalAmt
			FROM #sDataSetProcess
			OPEN cur1
			FETCH NEXT FROM cur1 INTO @cRowNum,@cAgentCodeIn,@cCurrCode,@cCapitalAmt
			WHILE @@FETCH_STATUS = 0
			BEGIN
				SET @sIouContractNoChanged = 0;
				IF @sIsEnableCashContractNo = 'Y' 
				BEGIN
					SELECT @sCreditUpDown = ISNULL(wCreditAmtDiff,0) + ISNULL(wMthInterestAmtDiff,0) + ISNULL(wCreditCapitalAmtDiff,0) + ISNULL(wCapitalAmtDiff,0) + 
											ISNULL(wMasterCasinoCreditAmtDiff,0)+ ISNULL(wCreditAmtYellowDiff,0) + ISNULL(wCreditAmtForeignDiff,0) + ISNULL(wCashLoanAmtDiff,0)
						FROM #sDataSetProcess
						WHERE wRowNum = @cRowNum;

					-- Get Org ExpiryDate
					--SELECT TOP 1 @sOrgCreditExpiryDate = ect.wCreditExpiryDate FROM dbo.eCreditTran ect
					--WHERE 
					--	ect.wAgentCodeIn = @cAgentCodeIn
					--	AND ect.wStatus = 'O'
					--ORDER BY ect.wUpdDt DESC

					SELECT @sDirectCreditExpiryDay = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'DIRECTCREDITEXPIRYDAY'

					--IF @sCreditUpDown > 0 BEGIN
					-- OP#1084 現時 wIsDirectCreditAcc = 'Y' 既戶口就是直接授信戶口, 所以直接對就可以了
					SELECT @sIsDirectCreditAcc = wIsDirectCreditAcc FROM dbo.mAgent WHERE wAgentCodeIn = @cAgentCodeIn

					IF @sIsDirectCreditAcc = 'Y' AND @sCreditUpDown <> 0 BEGIN
						EXEC [spa].[SetIOUContractNo] @cAgentCodeIn,'IOU', @sIouContractNo output;
						SET @sIouContractNoChanged = 1;

						UPDATE #sDataSetProcess 
						SET wIOUContractNo = @sIouContractNo,
							wCreditExpiryDate = DATEADD(DAY, @sDirectCreditExpiryDay, wCurDateTime)
						WHERE wRowNum = @cRowNum;
					END
				END

				---------------BEGIN InsertECreditTran(_data)----------------------
				DELETE FROM @sReturnRowID
				SELECT @sCreditTranXml = (SELECT  * 
					FROM  #sDataSetProcess WHERE wRowNum = @cRowNum
					FOR XML RAW('Record'), ROOT('DataSet') );
				
				EXEC [spa].[SetCreditTran] @sCreditTranXml, 'I', @pMainCompNo,@pNonceToken,'N',@rtnRowId OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT;
				---------------END InsertECreditTran(_data)-------------------

				IF @sIouContractNoChanged = 1
				BEGIN
					INSERT INTO @sReturnAgent VALUES(@cAgentCodeIn,@sIouContractNo);
				END

				-- update Credit Expiry Date
				DECLARE @sCreditExpiryDate DATE;

				SELECT @sCreditExpiryDate = wCreditExpiryDate FROM dbo.eCreditTran WHERE RowID = @rtnRowId

				UPDATE dbo.eCreditTran 
				SET wCreditExpiryDate = @sCreditExpiryDate 
				WHERE 
					wAgentCodeIn = @cAgentCodeIn 
					AND RowID != @rtnRowId
					AND wStatus = 'O'

				----Update mAgent if IOU Contract No Change
				--IF @sIouContractNoChanged = 1 BEGIN
				--SELECT TOP 1 *
				--INTO
	   -- 			#sAgentDataSet
				--FROM [dbo].[mAgent] WHERE wAgentCodeIn = @cAgentCodeIn;

				--UPDATE #sAgentDataSet SET wIOUContractNo = @sIouContractNo;

				--SELECT @sAgentXml = (SELECT  * 
				--			FROM  #sAgentDataSet
				--			FOR XML RAW('Record'), ROOT('DataSet') );

				--EXEC [spa].[mAgentUpdate]
				--	'',
				--	@pErrCode OUTPUT,
				--	@pErrMsg OUTPUT,
				--	@pMainCompNo,
				--	'U',
				--	@sAgentXml
				--END

				FETCH NEXT FROM cur1 INTO @cRowNum,@cAgentCodeIn,@cCurrCode,@cCapitalAmt
			END
			CLOSE cur1
			DEALLOCATE cur1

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

		--for dbmx
		-- Return RowID affected  
		SELECT
	        wAgentCodeIn,wIouContractNo
	    FROM
	        @sReturnAgent
	END

GO