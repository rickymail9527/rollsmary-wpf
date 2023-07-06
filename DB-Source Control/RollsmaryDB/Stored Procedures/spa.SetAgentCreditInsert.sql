SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAgentCreditInsert]
    /*

from Wcf.View.cs->InsertVwAgentCredit
*/
    @pXML		  XML,
    @pActionType CHAR(1), -- I/U/D
    @pMainCompNo INT,
    @pNonceToken VARCHAR(64),
    @pErrCode	  INT		 = 0 OUTPUT,
    @pErrMsg	  NVARCHAR(200) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @pAgentCodeIn VARCHAR(14);

    DECLARE
	   @sCreditTranXml	XML,
	   @sAgentXml		XML,
	   @sThisTableName	VARCHAR(50) = 'eCreditTran', -- For RowID
	   @sBeginTranCount INT		  = 0,
	   @sRowID		BIGINT	  = 0,
	   @sCompNo					BIGINT,
	   @sCreditAppRid				BIGINT,
	   @sCreditAppDeptRemark	NVARCHAR(MAX),
	   @sUpdBy						BIGINT,
	   @sDocHandle		INT,
	   @sLoopStart					INT,
	   @sTotalCAUpdatedRecords		INT;

    DECLARE
	   @sIouContractNo		   NVARCHAR(50) = '',
	   @sIouContractNoChanged   BIT		 = 0,
	   @sCreditUpDown		   DECIMAL	 = 0,
	   @sIsDirectCreditAcc	   CHAR(1)	 = 'N',
	   @sOrgCreditExpiryDate	   DATE,
	   @sDirectCreditExpiryDay  INT		 = 0,
	   @sIsEnableCashContractNo NVARCHAR(10) = '';

    DECLARE @sReturnRowID TABLE (RowID BIGINT);

    DECLARE @sReturnAgent TABLE (
	   wAgentCodeIn   VARCHAR(14),
	   wIouContractNo NVARCHAR(50)
    );
	--SELECT * FROM @sReturnAgent;RETURN;

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = 'OK';

    EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    --  eCreditTran
    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY wCurDateTime),
	   *
    INTO #sDataSetProcess
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  RowID BIGINT,
			  wCompNo INT,
			  wCageCodeIn VARCHAR(14),
			  wCurDateTime DATETIME2(7),
			  wAgentCodeIn VARCHAR(14),
			  wType VARCHAR(10),
			  wCreditDay INT,
			  wCreditAmt NUMERIC(18, 4),
			  wCashLoanAmt NUMERIC(18, 4),
			  wCapitalAmt NUMERIC(18, 4),
			  wCreditCapitalAmt NUMERIC(18, 4),
			  wMthInterestAmt NUMERIC(18, 4),
			  wStoreCashChip NUMERIC(38, 10),
			  wMasterCasinoCreditAmt NUMERIC(18, 4),
			  wPercent NUMERIC(18, 4),
			  wGuarantorCodeIn VARCHAR(14),
			  wCreateDate DATE,
			  wRemark NVARCHAR(500),
			  wStatus CHAR(1),
			  wUpdBy BIGINT,
			  wUpdDt DATETIME2(7),
			  wURemark VARCHAR(20),
			  wCreditAmtYellow NUMERIC(18, 4),
			  wCreditAmtForeign NUMERIC(18, 4),
			  wAgentCode NVARCHAR(20),
			  wCName NVARCHAR(30),
			  wEName NVARCHAR(40),
			  wAllLevelAgentCodeIn VARCHAR(200),
			  wLineGrp NVARCHAR(10),
			  wViewGrp VARCHAR(50),
			  wIsDirectCreditAcc CHAR(1),
			  wUserCName NVARCHAR(30),
			  wAgentCode_Display NVARCHAR(30),
			  wCreditForeign_Type VARCHAR(2),
			  wCreditYellow_Type VARCHAR(2),
			  wCreditAmtDiff NUMERIC(18, 4),
			  wCapitalAmtDiff NUMERIC(18, 4),
			  wMthInterestAmtDiff NUMERIC(18, 4),
			  wCreditCapitalAmtDiff NUMERIC(18, 4),
			  wMasterCasinoCreditAmtDiff NUMERIC(18, 4),
			  wCashLoanAmtDiff NUMERIC(18, 4),
			  wCreditAmtYellowDiff NUMERIC(18, 4),
			  wCreditAmtForeignDiff NUMERIC(18, 4),
			  wURemarkDiff VARCHAR(20),
			  wCreditYellow_TypeDiff VARCHAR(2),
			  wCreditForeign_TypeDiff VARCHAR(2),
			  wIOUContractNo NVARCHAR(50),
			  wAuthBy BIGINT,
			  wLocationGrp VARCHAR(15),
			  wCurrCode VARCHAR(3),
			  wExpiryDateTime DATETIME2(7),
			  wForeignCapitalAmt NUMERIC(18, 4),
			  wForeignCapitalAmtDiff NUMERIC(18, 4),
			  wFxRate NUMERIC(12, 6),
			  wShareDate DATE,
			  wCreditExpiryDate DATE,
			  wExtGrpCreditAmt NUMERIC(18, 4),
			  wExtGrpCreditAmtDiff NUMERIC(18, 4),
			  wCentralCreditUpdBy BIGINT, 
			  wCentralCreditUpdDt datetime2(7),
			  wCreditPresetAmt	NUMERIC(18,4),
			  wPokerCreditAmt	NUMERIC(18, 4),
			  wPokerCreditAmtDiff	NUMERIC(18, 4),
			  wPokerPropsCreditAmt numeric(18, 4),
			  wPokerProsCreditAmtDiff numeric(18, 4),
			  wPokerPropsUnlimit CHAR(1),
			  wCreditAppRid BIGINT, -- For update CreditApplication
			  wCreditAppDeptRemark NVARCHAR(MAX)
		   );

    --SELECT TOP 1
    --		@pAgentCodeIn = wAgentCodeIn
    --  FROM #sDataSetProcess;

    SELECT TOP 1 @sIsEnableCashContractNo = wValue FROM dbo.mSysTable WHERE wItemCode = 'IS_ENABLE_IOUCONTRACTNO';

    -- better don't put everything within try, for example
    -- getting mSysTable value
    -- getting currency, period, mCompany ...

    BEGIN TRY
	   -- Try to make the transaction scope as small as possible to reduce locking
	   DECLARE
		  @cRowNum	   BIGINT,
		  @cCapitalAmt	   NUMERIC(18, 4),
		  @cAgentCodeIn   VARCHAR(14),
		  @cCurrCode	   VARCHAR(3),
		  @lastCapitalAmt DECIMAL	  = -1,
		  @pHasCapital	   BIT,
		  @dRowId		   BIGINT,
		  @dCapitalAmt	   NUMERIC(18, 4),
		  @rtnRowId	   BIGINT,
		  @isQLine	   BIT,
		  @isTerminable   BIT;



	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;
	   DECLARE cur1 CURSOR LOCAL FOR SELECT wRowNum, wAgentCodeIn, wCurrCode, wCapitalAmt FROM #sDataSetProcess;
	   OPEN cur1;
	   FETCH NEXT FROM cur1
	   INTO
		  @cRowNum,
		  @cAgentCodeIn,
		  @cCurrCode,
		  @cCapitalAmt;
	   WHILE @@FETCH_STATUS = 0
	   BEGIN
		  SET @sIouContractNoChanged = 0;
		  IF @sIsEnableCashContractNo = 'Y'
		  BEGIN
			 SELECT
				@sCreditUpDown
				= ISNULL(wCreditAmtDiff, 0) + ISNULL(wMthInterestAmtDiff, 0) + ISNULL(wCreditCapitalAmtDiff, 0) + ISNULL(wCapitalAmtDiff, 0) + ISNULL(wMasterCasinoCreditAmtDiff, 0)
				  + ISNULL(wCreditAmtYellowDiff, 0) + ISNULL(wCreditAmtForeignDiff, 0) + ISNULL(wCashLoanAmtDiff, 0)
			 FROM #sDataSetProcess
			 WHERE wRowNum = @cRowNum;

			 -- Get Org ExpiryDate
			 --SELECT TOP 1 @sOrgCreditExpiryDate = ect.wCreditExpiryDate FROM dbo.eCreditTran ect
			 --WHERE 
			 --	ect.wAgentCodeIn = @cAgentCodeIn
			 --	AND ect.wStatus = 'O'
			 --ORDER BY ect.wUpdDt DESC

			 SELECT @sDirectCreditExpiryDay = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'DIRECTCREDITEXPIRYDAY';

			 --IF @sCreditUpDown > 0 BEGIN
			 -- OP#1084 現時 wIsDirectCreditAcc = 'Y' 既戶口就是直接授信戶口, 所以直接對就可以了
			 SELECT @sIsDirectCreditAcc = wIsDirectCreditAcc FROM dbo.mAgent WHERE wAgentCodeIn = @cAgentCodeIn;

			 IF @sCreditUpDown <> 0
			 BEGIN
				IF @sIsDirectCreditAcc = 'Y'
				BEGIN
				    EXEC spa.SetIOUContractNo @cAgentCodeIn, 'IOU', @sIouContractNo OUTPUT;
				    SET @sIouContractNoChanged = 1;

				    UPDATE #sDataSetProcess
				    SET
					   wIOUContractNo = @sIouContractNo,
					   wCreditExpiryDate = DATEADD(DAY, @sDirectCreditExpiryDay, wCurDateTime)
				    WHERE wRowNum = @cRowNum;
				END;
				ELSE
				BEGIN
				    UPDATE #sDataSetProcess SET wIOUContractNo = '' WHERE wRowNum = @cRowNum AND ISNULL(wIOUContractNo, '') <> '';
				END;
			 END;
		  END;

		  ---------------BEGIN InsertECreditTran(_data)----------------------
		  DELETE FROM @sReturnRowID;
		  SELECT @sCreditTranXml = (SELECT * FROM #sDataSetProcess WHERE wRowNum = @cRowNum FOR XML RAW('Record'), ROOT('DataSet'));

		  EXEC spa.SetCreditTran
			 @sCreditTranXml,
			 'I',
			 @pMainCompNo,
			 @pNonceToken,
			 'N',
			 @rtnRowId OUTPUT,
			 @pErrCode OUTPUT,
			 @pErrMsg OUTPUT;
		  ---------------END InsertECreditTran(_data)-------------------

		  IF @sIouContractNoChanged = 1
		  BEGIN
			 INSERT INTO @sReturnAgent VALUES (@cAgentCodeIn, @sIouContractNo);
		  END;

		  -- update Credit Expiry Date (2018-06-14, 搬入SetCreditTran做)
		  --DECLARE @sCreditExpiryDate DATE;

		  --SELECT @sCreditExpiryDate = wCreditExpiryDate FROM dbo.eCreditTran WHERE RowID = @rtnRowId;

		  --UPDATE dbo.eCreditTran
		  --SET wCreditExpiryDate = @sCreditExpiryDate, wIOUContractNo = @sIouContractNo
		  --WHERE wAgentCodeIn = @cAgentCodeIn
			 --  AND RowID != @rtnRowId
			 --  AND wStatus = 'O';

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

		SELECT @sTotalCAUpdatedRecords = COUNT(1) FROM #sDataSetProcess
		SET @sLoopStart = 1
		WHILE (@sLoopStart <= @sTotalCAUpdatedRecords)
		BEGIN
			SELECT
				@sRowID = RowID,
				@sCompNo = wCompNo,
				@sCreditAppRid = wCreditAppRid,
				@sCreditAppDeptRemark = wCreditAppDeptRemark,
				@sUpdBy = CASE WHEN wUpdBy IS NULL OR wUpdBy <= 0 THEN wCentralCreditUpdBy ELSE wUpdBy END
			FROM
				#sDataSetProcess 
			WHERE 
				wCreditAppRid IS NOT NULL
			AND
				wCreditAppRid > 0
			AND 
				wRowNum = @sLoopStart

			IF @sCreditAppRid > 0
			BEGIN
				IF @sRowID <= 0 OR @sRowID IS NULL
					SET @sRowID = @rtnRowId
				DECLARE @sAgARowID BIGINT
				SELECT @sAgARowID = RowID FROM SUNERP.dbo.AgentApplication WHERE AppRID = @sCreditAppRid AND RecType = 'CREDIT_APP'
				DECLARE @sIndividualJson NVARCHAR(3000)
				SET @sIndividualJson = (SELECT 
						@sRowID AS CreditTranRID
					FROM SUNERP.dbo.CreditApplication ca WHERE ca.RowID = @sCreditAppRid
					FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES)
				EXEC [SUNERP].[apiSet].[SUN_SetAgentApplication] @pAgARowID = @sAgARowID,               -- bigint
				                                                 @pAgARecType = 'CREDIT_APP',            -- varchar(30)
				                                                 @pAgASubRecType = NULL,         -- varchar(30)
				                                                 @pAgAExecutedBy = @sUpdBy,          -- bigint
				                                                 @pAgAAgentCodeIn = NULL,        -- varchar(14)
				                                                 @pAgARecStatus = 'M',          -- char(1)
				                                                 @pAgAAppliedReason = NULL,     -- nvarchar(max)
				                                                 @pAgAExaminedReason = NULL,    -- nvarchar(max)
				                                                 @pAgADeptRemark = @sCreditAppDeptRemark,        -- nvarchar(max)
				                                                 @pActionType = 'U',            -- char(1)
				                                                 @pIsExamined = 0,          -- bit
				                                                 @pMainCompNo = @sCompNo,             -- int
				                                                 @pIndividualJson = @sIndividualJson,       -- nvarchar(max)
				                                                 @pDtlJson = NULL,              -- nvarchar(max)
																 @pNeedReturnResult = 0,		-- bit true = 1, false = 0
				                                                 @pTestMode = 0,               -- int
				                                                 @pErrCode = @pErrCode OUTPUT, -- int
				                                                 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				
					
			END
			SET @sCreditAppRid = 0
			SET @sLoopStart = @sLoopStart + 1
		END

		  FETCH NEXT FROM cur1
		  INTO
			 @cRowNum,
			 @cAgentCodeIn,
			 @cCurrCode,
			 @cCapitalAmt;
	   END;
	   CLOSE cur1;
	   DEALLOCATE cur1;

	   IF @sBeginTranCount = 0
		 AND @@trancount > 0
	   BEGIN
		  COMMIT;
	   END;

    END TRY
    BEGIN CATCH
	   DECLARE
		  @sErrorNum		  INT,
		  @sCatchErrorMessage NVARCHAR(4000),
		  @xstate			  INT,
		  @sProcedureName	  VARCHAR(100),
		  @sRtnCodeLog		  INT,
		  @sErrMessageLog	  NVARCHAR(4000);

	   SELECT
		  @sErrorNum = ERROR_NUMBER(),
		  @sCatchErrorMessage = ERROR_MESSAGE(),
		  @xstate = XACT_STATE(),
		  @sProcedureName = OBJECT_NAME(@@PROCID);

	   IF ISNULL(@pErrCode, 0) = 0
	   BEGIN
		  SET @pErrCode = 999;
	   END;
	   SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

	   IF @sBeginTranCount = 0
		 AND (   @xstate = 1
			    OR @xstate = -1
			)
	   BEGIN
		  -- transaction created within this sp
		  ROLLBACK;
	   END;

	   -- Write Log
	   EXEC spa.WriteErrorLog
		  @pMainCompNo,
		  @pMainCompNo,
		  @sProcedureName,
		  @pErrMsg,
		  @sRtnCodeLog OUTPUT,
		  @sErrMessageLog OUTPUT;
    END CATCH;

    EXEC sys.sp_xml_removedocument @sDocHandle;

    --for dbmx
    -- Return RowID affected  
    SELECT wAgentCodeIn, wIouContractNo FROM @sReturnAgent;
END;
GO
