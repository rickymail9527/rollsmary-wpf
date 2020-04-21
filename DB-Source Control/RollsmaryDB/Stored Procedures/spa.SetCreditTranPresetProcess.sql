SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetCreditTranPresetProcess] (
    @pDate	   DATE		  = NULL,
    @pIsUpdate	   CHAR(1)	  = 'Y', -- Y/N
    @pAgentCodeIn VARCHAR(14)	  = '',
    @pCurrCode	   VARCHAR(3)	  = '',
    @pErrCode	   INT		  = 0 OUTPUT,
    @pErrMsg	   NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE
	   @sUpdateXml			  XML,
	   @sDelXml			  XML,
	   @sBeginTranCount		  INT    = 0,
	   @sRecCount			  INT    = 0,
	   @pRtnRowID			  BIGINT = 0,
	   @sDirectCreditExpiryDay INT    = 0;

    SET @sBeginTranCount = @@trancount;

    DECLARE @tmpCreditTran TABLE (
	   RowID					BIGINT,
	   wCompNo				INT,
	   wCageCodeIn				VARCHAR(14),
	   wCurDateTime			DATETIME2(7),
	   wAgentCodeIn			VARCHAR(14),
	   wType					VARCHAR(10),
	   wCreditDay				INT,
	   wCreditAmt				NUMERIC(18, 4),
	   wCapitalAmt				NUMERIC(18, 4),
	   wMthInterestAmt			NUMERIC(18, 4),
	   wPercent				NUMERIC(18, 4),
	   wGuarantorCodeIn			VARCHAR(14),
	   wCreateDate				DATE,
	   wRemark				NVARCHAR(500),
	   wUpdBy					BIGINT,
	   wUpdDt					DATETIME2(7),
	   wCreditCapitalAmt		NUMERIC(18, 4),
	   wStatus				CHAR(1),
	   wURemark				VARCHAR(20),
	   wMasterCasinoCreditAmt	NUMERIC(18, 4),
	   wCashLoanAmt			NUMERIC(18, 4),
	   wCreditAmtYellow			NUMERIC(18, 4),
	   wCreditAmtForeign		NUMERIC(18, 4),
	   wCreditYellow_Type		VARCHAR(2),
	   wCreditForeign_Type		VARCHAR(2),
	   wCreditAmtDiff			NUMERIC(18, 4),
	   wCapitalAmtDiff			NUMERIC(18, 4),
	   wMthInterestAmtDiff		NUMERIC(18, 4),
	   wCreditCapitalAmtDiff		NUMERIC(18, 4),
	   wMasterCasinoCreditAmtDiff NUMERIC(18, 4),
	   wCashLoanAmtDiff			NUMERIC(18, 4),
	   wCreditAmtYellowDiff		NUMERIC(18, 4),
	   wCreditAmtForeignDiff		NUMERIC(18, 4),
	   wURemarkDiff			VARCHAR(20),
	   wCreditYellow_TypeDiff	VARCHAR(2),
	   wCreditForeign_TypeDiff	VARCHAR(2),
	   wIOUContractNo			VARCHAR(50),
	   wAuthBy				BIGINT,
	   wLocationGrp			VARCHAR(15),
	   wCurrCode				VARCHAR(3),
	   wExpiryDateTime			DATETIME2(7),
	   wForeignCapitalAmt		NUMERIC(18, 4),
	   wForeignCapitalAmtDiff	NUMERIC(18, 4),
	   wFxRate				NUMERIC(12, 6),
	   wShareDate				DATE,
	   wCreditExpiryDate		DATE,
	   wPresetRID				BIGINT,
	   wPresetEndRID			BIGINT,
	   wCreditPresetAmt			NUMERIC(18,4),
	   wPokerCreditAmt NUMERIC(18,4),
	   wPokerCreditAmtDiff NUMERIC(18,4)
    );


    IF @pDate IS NULL
    BEGIN
	   SET @pDate = GETDATE();
    END;

    DECLARE
	   @sIouContractNo	   NVARCHAR(50) = '',
	   @sIsDirectCreditAcc CHAR(1)	 = 'N';

    DECLARE @sCreditPresetUpdateList TABLE (
	   RowID				BIGINT,
	   wAgentCodeIn		VARCHAR(14),
	   wCompNo			INT,
	   wCurrCode			VARCHAR(3),
	   wCreditCapitalAmt	NUMERIC(18, 4),
	   wStatus			CHAR(1),
	   wURemark			VARCHAR(20),
	   wRemark			NVARCHAR(1000),
	   wCreditCapitalAmt_Org NUMERIC(18, 4),
	   wURemark_Org		VARCHAR(20)
    );

    DECLARE @sCreditPresetDelList TABLE (
	   RowID				BIGINT,
	   wAgentCodeIn		VARCHAR(14),
	   wCompNo			INT,
	   wCurrCode			VARCHAR(3),
	   wCreditCapitalAmt	NUMERIC(18, 4),
	   wStatus			CHAR(1),
	   wURemark			VARCHAR(20),
	   wRemark			NVARCHAR(1000),
	   wCreditCapitalAmt_Org NUMERIC(18, 4),
	   wURemark_Org		VARCHAR(20)
    );

    -- Start Credit Preset
    INSERT INTO @sCreditPresetUpdateList (	RowID,
									wAgentCodeIn,
									wCompNo,
									wCurrCode,
									wCreditCapitalAmt,
									wStatus,
									wURemark,
									wRemark,
									wCreditCapitalAmt_Org,
									wURemark_Org
								 )
    SELECT
	   ectt.RowID,
	   ectt.wAgentCodeIn,
	   ectt.wCompNo,
	   ectt.wCurrCode,
	   ectt.wCreditCapitalAmt,
	   'A',
	   ectt.wURemark,
	   ectt.wRemark,
	   0,
	   ''
    FROM dbo.eCreditTranPreset ectt
    WHERE ectt.wCreditStartDate = @pDate
		AND ectt.wStatus = 'P'
		AND (   ectt.wAgentCodeIn = @pAgentCodeIn
			   OR @pAgentCodeIn = ''
		    )
		AND (   ectt.wCurrCode = @pCurrCode
			   OR @pCurrCode = ''
		    );


    -- End Credit Preset
    INSERT INTO @sCreditPresetDelList (	  RowID,
								  wAgentCodeIn,
								  wCompNo,
								  wCurrCode,
								  wCreditCapitalAmt,
								  wStatus,
								  wURemark,
								  wRemark,
								  wCreditCapitalAmt_Org,
								  wURemark_Org
							   )
    SELECT
	   ectt.RowID,
	   ectt.wAgentCodeIn,
	   ectt.wCompNo,
	   ectt.wCurrCode,
	   ectt.wCreditCapitalAmt * -1,
	   'D',
	   ectt.wURemark,
	   ectt.wRemark,
	   ectt.wCreditCapitalAmt_Org,
	   ectt.wURemark_Org
    FROM dbo.eCreditTranPreset ectt
    WHERE ectt.wCreditEndDate = DATEADD(DAY, -1, @pDate)
		AND ectt.wStatus = 'A'
		AND (   ectt.wAgentCodeIn = @pAgentCodeIn
			   OR @pAgentCodeIn = ''
		    )
		AND (   ectt.wCurrCode = @pCurrCode
			   OR @pCurrCode = ''
		    );


    IF @pIsUpdate <> 'Y'
    BEGIN
	   SELECT * FROM @sCreditPresetUpdateList
	   UNION
	   SELECT * FROM @sCreditPresetDelList;
	   RETURN;
    END;


    BEGIN TRY
	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   -- Credit Preset End
	   SET @sDelXml = (	  SELECT
						 ect.RowID,
						 ect.wCompNo,
						 ect.wCageCodeIn,
						 GETDATE() AS wCurDateTime,
						 ect.wAgentCodeIn,
						 ect.wType,
						 ect.wCreditDay,
						 ect.wCreditAmt,
						 ect.wCapitalAmt,
						 ect.wMthInterestAmt,
						 ect.wPercent,
						 ect.wGuarantorCodeIn,
						 ect.wCreateDate,
						 ect.wRemark,
						 1000000000 AS wUpdBy,
						 GETDATE() AS wUpdDt,
						 (ect.wCreditCapitalAmt + sctul.wCreditCapitalAmt) AS wCreditCapitalAmt,
						 ect.wStatus,
						 sctul.wURemark_Org AS wURemark,
						 ect.wMasterCasinoCreditAmt,
						 ect.wCashLoanAmt,
						 ect.wCreditAmtYellow,
						 ect.wCreditAmtForeign,
						 ect.wCreditYellow_Type,
						 ect.wCreditForeign_Type,
						 0 AS wCreditAmtDiff,
						 0 AS wCapitalAmtDiff,
						 0 AS wMthInterestAmtDiff,
						 sctul.wCreditCapitalAmt AS wCreditCapitalAmtDiff,
						 0 AS wMasterCasinoCreditAmtDiff,
						 0 AS wCashLoanAmtDiff,
						 0 AS wCreditAmtYellowDiff,
						 0 AS wCreditAmtForeignDiff,
						 NULL AS wURemarkDiff,
						 NULL AS wCreditYellow_TypeDiff,
						 NULL AS wCreditForeign_TypeDiff,
						 ect.wIOUContractNo,
						 1000000000 AS wAuthBy,
						 ect.wLocationGrp,
						 ect.wCurrCode,
						 ect.wExpiryDateTime,
						 ect.wForeignCapitalAmt,
						 ect.wForeignCapitalAmtDiff,
						 ect.wFxRate,
						 ect.wShareDate,
						 ect.wCreditExpiryDate,
						 NULL AS wPresetRID,
						 sctul.RowID AS wPresetEndRID,
						 0 AS wCreditPresetAmt,
						 ect.wPokerCreditAmt,
						 0 AS wPokerCreditAmtDiff
					  FROM dbo.eCreditTran ect
					  INNER JOIN @sCreditPresetDelList sctul ON sctul.wAgentCodeIn = ect.wAgentCodeIn
													    AND sctul.wCurrCode = ect.wCurrCode
					  WHERE ect.wStatus = 'O'
					  FOR XML RAW('Record'), ROOT('DataSet')
				   );

	   EXEC [spa].[SetCreditTran] @sDelXml, 'I', 10, '', 'N', @pRtnRowID, @pErrCode OUT, @pErrMsg OUT;
	   IF (@pErrCode != 0)
	   BEGIN
		  RAISERROR(@pErrMsg, 11, 1);
	   END;

	   UPDATE ectt
	   SET ectt.wStatus = 'D'
	   FROM dbo.eCreditTranPreset ectt
	   INNER JOIN @sCreditPresetDelList sctul ON sctul.RowID = ectt.RowID;


	   -- Start update Tmp Credit
	   UPDATE ectt
	   SET
		  ectt.wStatus = 'A',
		  ectt.wCreditCapitalAmt_Org = ect.wCreditCapitalAmt,
		  ectt.wURemark_Org = ect.wURemark
	   FROM dbo.eCreditTranPreset ectt
	   INNER JOIN @sCreditPresetUpdateList sctul ON sctul.RowID = ectt.RowID
	   INNER JOIN dbo.eCreditTran ect ON sctul.wAgentCodeIn = ect.wAgentCodeIn
								  AND sctul.wCurrCode = ect.wCurrCode
	   WHERE ect.wStatus = 'O';

	   -- 如果佢無CreditTran, 直接加1條
	   SELECT @sDirectCreditExpiryDay = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'DIRECTCREDITEXPIRYDAY';
	   SELECT @sIsDirectCreditAcc = wIsDirectCreditAcc FROM dbo.mAgent WHERE wAgentCodeIn = @pAgentCodeIn;

	   INSERT INTO @tmpCreditTran (   RowID,
							    wCompNo,
							    wCageCodeIn,
							    wCurDateTime,
							    wAgentCodeIn,
							    wType,
							    wCreditDay,
							    wCreditAmt,
							    wCapitalAmt,
							    wMthInterestAmt,
							    wPercent,
							    wGuarantorCodeIn,
							    wCreateDate,
							    wRemark,
							    wUpdBy,
							    wUpdDt,
							    wCreditCapitalAmt,
							    wStatus,
							    wURemark,
							    wMasterCasinoCreditAmt,
							    wCashLoanAmt,
							    wCreditAmtYellow,
							    wCreditAmtForeign,
							    wCreditYellow_Type,
							    wCreditForeign_Type,
							    wCreditAmtDiff,
							    wCapitalAmtDiff,
							    wMthInterestAmtDiff,
							    wCreditCapitalAmtDiff,
							    wMasterCasinoCreditAmtDiff,
							    wCashLoanAmtDiff,
							    wCreditAmtYellowDiff,
							    wCreditAmtForeignDiff,
							    wURemarkDiff,
							    wCreditYellow_TypeDiff,
							    wCreditForeign_TypeDiff,
							    wIOUContractNo,
							    wAuthBy,
							    wLocationGrp,
							    wCurrCode,
							    wExpiryDateTime,
							    wForeignCapitalAmt,
							    wForeignCapitalAmtDiff,
							    wFxRate,
							    wShareDate,
							    wCreditExpiryDate,
							    wPresetRID,
							    wPresetEndRID,
								wCreditPresetAmt,
								wPokerCreditAmt,
								wPokerCreditAmtDiff
							)
	   SELECT
		  0 AS RowID,
		  sctul.wCompNo,
		  ma.wCageCodeIn,
		  GETDATE() AS wCurDateTime,
		  ma.wAgentCodeIn,
		  'LONGTERM' AS wType,
		  15 AS wCreditDay,
		  0 AS wCreditAmt,
		  0 AS wCapitalAmt,
		  0 AS wMthInterestAmt,
		  0 AS wPercent,
		  ma.wUpLvlAgentCodeIn AS wGuarantorCodeIn,
		  GETDATE() AS wCreateDate,
		  NULL AS wRemark,
		  1000000000 AS wUpdBy,
		  GETDATE() AS wUpdDt,
		  sctul.wCreditCapitalAmt AS wCreditCapitalAmt,
		  'O' AS wStatus,
		  sctul.wURemark AS wURemark,
		  0 AS wMasterCasinoCreditAmt,
		  0 AS wCashLoanAmt,
		  NULL AS wCreditAmtYellow,
		  NULL AS wCreditAmtForeign,
		  1 AS wCreditYellow_Type,
		  1 AS wCreditForeign_Type,
		  0 AS wCreditAmtDiff,
		  0 AS wCapitalAmtDiff,
		  0 AS wMthInterestAmtDiff,
		  sctul.wCreditCapitalAmt AS wCreditCapitalAmtDiff,
		  0 AS wMasterCasinoCreditAmtDiff,
		  0 AS wCashLoanAmtDiff,
		  0 AS wCreditAmtYellowDiff,
		  0 AS wCreditAmtForeignDiff,
		  NULL AS wURemarkDiff,
		  NULL AS wCreditYellow_TypeDiff,
		  NULL AS wCreditForeign_TypeDiff,
		  '' AS wIOUContractNo,
		  1000000000 AS wAuthBy,
		  mc.wLocationGrp,
		  sctul.wCurrCode,
		  NULL AS wExpiryDateTime,
		  0 AS wForeignCapitalAmt,
		  0 AS wForeignCapitalAmtDiff,
		  NULL AS wFxRate,
		  NULL wShareDate,
		  CASE WHEN ma.wIsDirectCreditAcc = 'Y' THEN DATEADD(DAY, @sDirectCreditExpiryDay, GETDATE())ELSE NULL END AS wCreditExpiryDate,
		  sctul.RowID AS wPresetRID,
		  NULL AS wPresetEndRID,
		  sctul.wCreditCapitalAmt AS wCreditPresetAmt,
		  0 AS wPokerCreditAmt,
		  0 AS wPokerCreditAmtDiff
	   FROM @sCreditPresetUpdateList sctul
	   INNER JOIN dbo.mAgent ma ON sctul.wAgentCodeIn = ma.wAgentCodeIn
	   INNER JOIN dbo.mCompany mc ON mc.wCompNo = sctul.wCompNo
	   LEFT JOIN dbo.eCreditTran ect ON ect.wAgentCodeIn = sctul.wAgentCodeIn
								 AND ect.wCurrCode = sctul.wCurrCode
	   WHERE ect.wAgentCodeIn IS NULL;


	   INSERT INTO @tmpCreditTran (   RowID,
							    wCompNo,
							    wCageCodeIn,
							    wCurDateTime,
							    wAgentCodeIn,
							    wType,
							    wCreditDay,
							    wCreditAmt,
							    wCapitalAmt,
							    wMthInterestAmt,
							    wPercent,
							    wGuarantorCodeIn,
							    wCreateDate,
							    wRemark,
							    wUpdBy,
							    wUpdDt,
							    wCreditCapitalAmt,
							    wStatus,
							    wURemark,
							    wMasterCasinoCreditAmt,
							    wCashLoanAmt,
							    wCreditAmtYellow,
							    wCreditAmtForeign,
							    wCreditYellow_Type,
							    wCreditForeign_Type,
							    wCreditAmtDiff,
							    wCapitalAmtDiff,
							    wMthInterestAmtDiff,
							    wCreditCapitalAmtDiff,
							    wMasterCasinoCreditAmtDiff,
							    wCashLoanAmtDiff,
							    wCreditAmtYellowDiff,
							    wCreditAmtForeignDiff,
							    wURemarkDiff,
							    wCreditYellow_TypeDiff,
							    wCreditForeign_TypeDiff,
							    wIOUContractNo,
							    wAuthBy,
							    wLocationGrp,
							    wCurrCode,
							    wExpiryDateTime,
							    wForeignCapitalAmt,
							    wForeignCapitalAmtDiff,
							    wFxRate,
							    wShareDate,
							    wCreditExpiryDate,
							    wPresetRID,
							    wPresetEndRID,
								wCreditPresetAmt,
								wPokerCreditAmt,
								wPokerCreditAmtDiff
							)
	   SELECT
		  ect.RowID,
		  ect.wCompNo,
		  ect.wCageCodeIn,
		  GETDATE() AS wCurDateTime,
		  ect.wAgentCodeIn,
		  ect.wType,
		  ect.wCreditDay,
		  ect.wCreditAmt,
		  ect.wCapitalAmt,
		  ect.wMthInterestAmt,
		  ect.wPercent,
		  ect.wGuarantorCodeIn,
		  ect.wCreateDate,
		  ect.wRemark,
		  1000000000 AS wUpdBy,
		  GETDATE() AS wUpdDt,
		  (ect.wCreditCapitalAmt + sctul.wCreditCapitalAmt) AS wCreditCapitalAmt,
		  ect.wStatus,
		  sctul.wURemark,
		  ect.wMasterCasinoCreditAmt,
		  ect.wCashLoanAmt,
		  ect.wCreditAmtYellow,
		  ect.wCreditAmtForeign,
		  ect.wCreditYellow_Type,
		  ect.wCreditForeign_Type,
		  0 AS wCreditAmtDiff,
		  0 AS wCapitalAmtDiff,
		  0 AS wMthInterestAmtDiff,
		  sctul.wCreditCapitalAmt AS wCreditCapitalAmtDiff,
		  0 AS wMasterCasinoCreditAmtDiff,
		  0 AS wCashLoanAmtDiff,
		  0 AS wCreditAmtYellowDiff,
		  0 AS wCreditAmtForeignDiff,
		  NULL AS wURemarkDiff,
		  NULL AS wCreditYellow_TypeDiff,
		  NULL AS wCreditForeign_TypeDiff,
		  ect.wIOUContractNo,
		  1000000000 AS wAuthBy,
		  ect.wLocationGrp,
		  ect.wCurrCode,
		  ect.wExpiryDateTime,
		  ect.wForeignCapitalAmt,
		  ect.wForeignCapitalAmtDiff,
		  ect.wFxRate,
		  ect.wShareDate,
		  ect.wCreditExpiryDate,
		  sctul.RowID AS wPresetRID,
		  NULL AS wPresetEndRID,
		  sctul.wCreditCapitalAmt AS wCreditPresetAmt,
		  ect.wPokerCreditAmt,
		  0 AS wPokerCreditAmtDiff
	   FROM dbo.eCreditTran ect
	   INNER JOIN @sCreditPresetUpdateList sctul ON sctul.wAgentCodeIn = ect.wAgentCodeIn
										   AND sctul.wCurrCode = ect.wCurrCode
	   INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = ect.wAgentCodeIn
	   WHERE ect.wStatus = 'O';

	   SET @sUpdateXml = (SELECT * FROM @tmpCreditTran FOR XML RAW('Record'), ROOT('DataSet'));

	   EXEC [spa].[SetCreditTran] @sUpdateXml, 'I', 10, '', 'N', @pRtnRowID, @pErrCode OUT, @pErrMsg OUT;
	   IF (@pErrCode != 0)
	   BEGIN
		  RAISERROR(@pErrMsg, 11, 1);
	   END;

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
	   EXEC spa.WriteErrorLog 10, 10, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
    END CATCH;

END;

GO
