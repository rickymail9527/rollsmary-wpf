SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessChipTranForInt] (
	/*
		Remark: OP#37985, 存卡和司警凍結存款單的時候需要記錄running bal，為了計算 存款回贈

		司警凍結存款單的時候，扣金額的先後順序為
		(1)同地區同貨幣(暫定同公司同賬房優先)
		(2)不同地區同貨幣 
		(3)戶口內最大面值地區貨幣由多到小排列(即是折算為同一種貨幣後對比)
		(4)如果全部扣完還不夠扣，剩下的金額直接以原始貨幣繼續扣為負數

		扣數Rule:
		1.全部轉成Bal的貨幣去扣數
		2.如果某一種貨幣的Bal夠扣，直接扣轉成Bal的金額
		3.如果某一種貨幣的Bal金額不夠扣，直接扣完Bal金額，這個時候需要用Bal的金額/wFxRate得到這次扣了扣數貨幣的金額(為了保證eChipTranForInt的wAmount = wRefAmt * wRefRate)

		例子如下
		“HKD轉成CNY” 和 “CNY轉成HKD”的日匯率是不同的，如下：
		wCurrCode    wToCurrCode	wFxRate     wFxRateDivide
		HKD 		  CNY		    0.938000	1.066098
		CNY			  HKD           1.060445	0.943000

		目前統一全部轉成Bal貨幣去扣數，例如：
		現在有存款
		wLocationGrp:mac01   		50萬HKD
		wLocationGrp:philip02 		40萬HKD

		如果現在凍結存款單的貨幣為CNY，匯率會全部用（CNY-->HKD: 1.060445萬）扣數詳情如下：

		case1：需要凍結存款單20萬CNY，
		1.mac01的50萬HKD夠扣，所以直接扣Bal的金額為：21.208900萬(20 * 1.060445)

		eChipTranForInt
		RowID   wTranType 	  wCurrCode    wAmount      wRefCurrCode	 wOrgRefAmt	 wRefAmt   wRefFxRate
		1		CR	           HKD		   212089.00      CNY			  200000	  200000   1.060445

		case2: 需要凍結存款單80萬CNY
		1.mac01的50萬HKD不夠扣，直接扣完50萬HKD，這個時候，這次需要扣掉對應CNY金額為 47.150017萬 (47.150017 = 50*（1/1.060445）,其中1.060445為 CNY換成HKD的匯率）,剩下未扣的CNY金額為：32.849983萬
		2.剩下未扣的CNY金額為：32.84998300, philip02的40萬HKD 夠扣，這次需要扣掉Bal的金額為：34.835600萬 (32.84998300 * 1.060445 = 34.835600,其中1.060445為 CNY換成HKD的匯率)

		eChipTranForInt
		RowID   wTranType 	  wCurrCode    wAmount      wRefCurrCode	 wOrgRefAmt	  wRefAmt     wRefFxRate
		1		CR	           HKD		   500000.00      CNY			  800000	  471500.17    1.060445
		2		CR	           HKD		   34.835600      CNY			  800000	  328499.83    1.060445


		注意：(1)司警凍結存款單扣數的時候，日期和更期會用被扣數公司的截更日期(即是wDate和wShfit會根據對應wCompNo和wCageCodeIn去eCompShift找)
			  (2)司警凍結存款單扣數只扣Bal金額>0的，但排序時wLocGrpAmt是總的(即是包括負數)
			  (3)提款的時候只會扣對應貨幣的金額，不夠扣的話，直接扣為負數，不會扣其他貨幣


		DECLARE @sXML XML,
				@sRowID BIGINT = 100000010036,
				@sErrCode INT = 0,
				@sErrMsg NVARCHAR(200)

		SET @sXML = (
			SELECT wAgentCodeIn,
				   wCompNo,
				   wCageCodeIn,
				   wCurDateTime,
				   wDate,
				   wShift,
				   wTranType,
				   'eChipTran' AS wRefTableName,
				   RowID AS wRefRID,
				   wCashChip AS wRefAmt,
				   wCurrCode AS wRefCurrCode
			FROM dbo.eChipTran
			WHERE RowID = @sRowID
			FOR XML RAW('Record'), ROOT('DataSet')
		);

		EXEC [spa].[SetProcessChipTranForInt] @sXML, 10, 0, @sErrCode OUTPUT, @sErrMsg OUTPUT

		SELECT @sErrCode AS pErrCode, @sErrMsg AS pErrMsg
	*/
	@pXML			XML,
	@pMainCompNo    INT,
	@pTestMode      INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sThisTableName							VARCHAR(50) = 'eChipTranForInt', -- For RowID
			@sBeginTranCount						INT = 0,
			@sTableRecCount							INT = 0,
			@sRecCount								INT = 0,
	        @sRuningIndex							INT = 1,
			@sDocHandle								INT,

			@sRowID									BIGINT = 0,
			@sGuid									VARCHAR(30) = '',

			@sAgentCodeIn							VARCHAR(14),
			@sCompNo								INT,
			@sCageCodeIn							VARCHAR(14),
			@sCurDateTime							DATETIME2(7),
			@sDate									DATE,
			@sShift									CHAR(1),
			@sRefTranType							VARCHAR(2),
			@sRefTableName							VARCHAR(20),
			@sRefRID								BIGINT,
			@sRefAmt								NUMERIC(18,6),
			@sRefCurrCode							VARCHAR(3),

			@sPriority								INT,
			@sSeqNo									INT = 1,

			@sStoreCashChip_RowID					BIGINT,
			@sStoreCashChip_CompNo					INT,
			@sStoreCashChip_CageCodeIn				VARCHAR(14),
			@sStoreCashChip_CurrCode				VARCHAR(3),
			@sStoreCashChip_LocationGrp				VARCHAR(15),
			@sStoreCashChip							NUMERIC(18,6),
			@sStoreCashChip_ToHoldChipCurrCode		NUMERIC(18,6),

			@sHoldChip_RowID						BIGINT,
			@sHoldChip_CompNo						INT,
			@sHoldChip_CageCodeIn					VARCHAR(14),
			@sHoldChip_CurrCode						VARCHAR(3),
			@sHoldChip_LocationGrp					VARCHAR(15),
			@sHoldChipAmt							NUMERIC(18,6),
			@sHoldChipAmtOutstanding				NUMERIC(18,6),
			@sHoldChipAmt_ToStoreCashChipCurrCode	NUMERIC(18,6),

			@sFxRateDivide_Mth						NUMERIC(12,6)

	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY wCurDateTime,wRefRID
			),
		*
	INTO #sSetProcessChipTranForInt_DataSet_ChipTranForInt
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) 
	WITH (
		wAgentCodeIn VARCHAR(14),
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wCurDateTime DATETIME2(7),
		wDate DATE,
		wShift CHAR(1),
		wRefTableName VARCHAR(20),
		wRefTranType VARCHAR(2),
		wRefRID BIGINT,
		wRefAmt NUMERIC(18,6),
		wRefCurrCode VARCHAR(3)
	)

	CREATE TABLE #sSetProcessChipTranForInt_Company(
		wCompNo INT,
		wLocationGrp VARCHAR(15)
	)
	CREATE INDEX index_key ON #sSetProcessChipTranForInt_Company(wCompNo)

	CREATE TABLE #sSetProcessChipTranForInt_TmpCurrRate 
	(
		wCurrCode VARCHAR(3),
		wToCurrCode VARCHAR(3),
		wFxRate_Mth NUMERIC(12,6),
		wFxRateDivide_Mth NUMERIC(12,6)
	)

	CREATE TABLE #sSetProcessChipTranForInt_CompShift
	(
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wDate DATE,
		wShift CHAR(1)
	)
	CREATE INDEX index_key ON #sSetProcessChipTranForInt_CompShift(wCompNo,wCageCodeIn)

	CREATE TABLE #sSetProcessChipTranForInt_ChipTranForInt
	(
		wRowNum BIGINT IDENTITY(1,1),
		RowID BIGINT,
		wAgentCodeIn VARCHAR(14),
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wCurDateTime DATETIME2(7),
		wDate DATE,
		wShift CHAR(1),
		wTranType VARCHAR(2),
		wCurrCode VARCHAR(3),
		wAmount NUMERIC(18,6),
		wLocGrpTotAmt NUMERIC(18,6),
		wRefTableName VARCHAR(20),
		wRefRID BIGINT,
		wRefTranType VARCHAR(2),
		wRefAmt NUMERIC(18,6),
		wRefCurrCode VARCHAR(3),
		wGuid VARCHAR(30)
	)

	--這個table存扣數後的ChipTranBalForInt
	CREATE TABLE #sSetProcessChipTranForInt_ChipTranBalForInt
	(
		wAgentCodeIn VARCHAR(14),
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wOrgTotAmt NUMERIC(18,6),
		wNewTotAmt NUMERIC(18,6),
		wRecordStatus VARCHAR(1),
		wLocationGrp VARCHAR(15),
		wLocGrpTotAmt NUMERIC(18,6)
	)
	CREATE INDEX index_key ON #sSetProcessChipTranForInt_ChipTranBalForInt(wAgentCodeIn,wCompNo,wCageCodeIn,wCurrCode)

	CREATE TABLE #sSetProcessChipTranForInt_HoldChip
	(
		wAgentCodeIn VARCHAR(14),
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wHoldChipAmt NUMERIC(18,6)
	)
	CREATE INDEX index_key ON #sSetProcessChipTranForInt_HoldChip(wAgentCodeIn,wCompNo,wCageCodeIn,wCurrCode)

	CREATE TABLE #sSetProcessChipTranForInt_ChipTranCalForInt
	(
		wRowNum BIGINT IDENTITY(1,1),
		RowID BIGINT,
		wAgentCodeIn VARCHAR(14),
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wStoreCashChip NUMERIC(18,6),
		wHoldChipAmt NUMERIC(18,6),
		wGuid VARCHAR(30),

		wLocationGrp VARCHAR(15),

		wStoreCashChipSettle NUMERIC(18,6), 
		wHoldChipAmtSettle NUMERIC(18,6),

		wStoreCashChipOutstanding NUMERIC(18,6),
		wHoldChipAmtOutstanding NUMERIC(18,6)
	)
	CREATE INDEX index_key ON #sSetProcessChipTranForInt_ChipTranCalForInt(RowID)

	CREATE TABLE #sSetProcessChipTranForInt_ChipTranCalDtlForInt
	(
		wRowNum BIGINT IDENTITY(1,1),
		RowID BIGINT,
		wAgentCodeIn VARCHAR(14),
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wStoreCashChip NUMERIC(18,6),
		wStoreCashChipSettle NUMERIC(18,6),
		wStoreCashChipOutstanding NUMERIC(18,6),
		wRefRID BIGINT,
		wHoldChipCurrCode VARCHAR(3),
		wHoldChipAmt NUMERIC(18,6),
		wFxRateDivide NUMERIC(12,6),
		wGuid VARCHAR(30),
		wPriority INT,
		wSeqNo INT,
	)
			
	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		--------------------------------------------------------------------------------------------------------------------------------

		INSERT INTO #sSetProcessChipTranForInt_Company
		(
		    wCompNo,
		    wLocationGrp
		)
		SELECT mc.wCompNo,
			   mc.wLocationGrp
		FROM RollsMary.dbo.mCompany mc
		GROUP BY mc.wCompNo, mc.wLocationGrp

		-----------------------------------------------------------------------------------------------------------

		INSERT INTO #sSetProcessChipTranForInt_TmpCurrRate
		(
		    wCurrCode,
		    wToCurrCode,
		    wFxRate_Mth,
			wFxRateDivide_Mth
		)
		SELECT wCurrCode, wToCurrCode, wFxRate_Mth, wFxRateDivide_Mth
		FROM dbo.fnGetCurrList_All('','','','') --用月匯率

		-----------------------------------------------------------------------------------------------------------

		INSERT INTO #sSetProcessChipTranForInt_CompShift
		(
		    wCompNo,
		    wCageCodeIn,
		    wDate,
		    wShift
		)
		SELECT ecs.wCompNo,
			   ecs.wCageCodeIn,
			   ecs.wDate,
			   ecs.wShift
		FROM dbo.eCompShift ecs
		WHERE ecs.wComplete = 0

		-----------------------------------------------------------------------------------------------------------

		SELECT @sRecCount = COUNT(*) FROM #sSetProcessChipTranForInt_DataSet_ChipTranForInt

		WHILE @sRuningIndex <= @sRecCount 
		BEGIN

			SELECT @sAgentCodeIn = fi.wAgentCodeIn,
				   @sCompNo = fi.wCompNo,
				   @sCageCodeIn = fi.wCageCodeIn,
				   @sCurDateTime = fi.wCurDateTime,
				   @sDate = fi.wDate,
				   @sShift = fi.wShift,
				   @sRefTableName = fi.wRefTableName,
				   @sRefTranType = fi.wRefTranType,
				   @sRefRID = fi.wRefRID,
				   @sRefAmt = fi.wRefAmt,
				   @sRefCurrCode = fi.wRefCurrCode
			FROM #sSetProcessChipTranForInt_DataSet_ChipTranForInt fi
			WHERE fi.wRowNum = @sRuningIndex

			SET @sGuid = CONCAT(IIF(@sRefTableName = 'eChipTran','CHIP','CAPITAL'),'_',@sRefRID,'_CTI'); --由於每月派利息等的時間是有出現一樣的，所以wGuid用時間去Gen不好，採用 wTableName_RowID_CTI 的形式

			-----------------------------------------------------------------------------------------------------------

			--當前戶口的總司警凍結存款單
			TRUNCATE TABLE #sSetProcessChipTranForInt_HoldChip

			INSERT INTO #sSetProcessChipTranForInt_HoldChip
			(
				wAgentCodeIn,
			    wCompNo,
			    wCageCodeIn,
			    wCurrCode,
			    wHoldChipAmt
			)
			SELECT ect.wAgentCodeIn, ect.wCompNo, ect.wCageCodeIn, ect.wCurrCode, SUM(IIF(ect.wTranType = 'CS',ect.wAmount,ect.wAmount * (-1)))
			FROM dbo.eCapitalTran ect
			WHERE ect.wAgentCodeIn = @sAgentCodeIn AND
				  ect.wType = 'H' AND
				  ect.wIsInterest = 'Y'
			GROUP BY ect.wAgentCodeIn, ect.wCompNo, ect.wCageCodeIn, ect.wCurrCode
			HAVING SUM(IIF(ect.wTranType = 'CS',ect.wAmount,ect.wAmount * (-1))) > 0

			-----------------------------------------------------------------------------------------------------------

			TRUNCATE TABLE #sSetProcessChipTranForInt_ChipTranCalForInt
			DBCC CHECKIDENT(#sSetProcessChipTranForInt_ChipTranCalForInt,RESEED,1) --重置RowNum從1開始

			--當前戶口的總存卡和凍結存款單
			;WITH cteAgentBal AS(
				SELECT mab.wAgentCodeIn, mab.wCompNo, mab.wCageCodeIn, mab.wCurrCode, SUM(mab.wStoreCashChip) AS wStoreCashChip
				FROM dbo.mAgentBal mab
				WHERE mab.wAgentCodeIn = @sAgentCodeIn
				GROUP BY mab.wAgentCodeIn, mab.wCompNo, mab.wCageCodeIn, mab.wCurrCode
				HAVING SUM(mab.wStoreCashChip) <> 0
			)
			INSERT INTO #sSetProcessChipTranForInt_ChipTranCalForInt
			(
			    RowID,
			    wAgentCodeIn,
			    wCompNo,
			    wCageCodeIn,
			    wCurrCode,
			    wStoreCashChip,
			    wHoldChipAmt,
			    wGuid,
				wLocationGrp,
			    wStoreCashChipSettle,
			    wHoldChipAmtSettle,
			    wStoreCashChipOutstanding,
			    wHoldChipAmtOutstanding
			)
			SELECT 0,
				   ISNULL(cab.wAgentCodeIn,hc.wAgentCodeIn),
				   ISNULL(cab.wCompNo,hc.wCompNo) AS wCompNo,
				   ISNULL(cab.wCageCodeIn,hc.wCageCodeIn) AS wCageCodeIn,
				   ISNULL(cab.wCurrCode,hc.wCurrCode) AS wCurrCode,
				   ISNULL(cab.wStoreCashChip,0) AS wStoreCashChip,
				   ISNULL(hc.wHoldChipAmt,0) AS wHoldChipAmt,
				   @sGuid,
				   ISNULL(mc.wLocationGrp,''),
				   0,
				   0,
				   ISNULL(cab.wStoreCashChip,0) AS wStoreCashChip,
				   ISNULL(hc.wHoldChipAmt,0) AS wHoldChipAmt
			FROM cteAgentBal cab
			FULL JOIN #sSetProcessChipTranForInt_HoldChip hc ON hc.wAgentCodeIn = cab.wAgentCodeIn AND hc.wCompNo = cab.wCompNo AND hc.wCageCodeIn = cab.wCageCodeIn AND hc.wCurrCode = cab.wCurrCode
			LEFT JOIN #sSetProcessChipTranForInt_Company mc ON mc.wCompNo = ISNULL(cab.wCompNo,hc.wCompNo)
			WHERE cab.wStoreCashChip <> 0 OR
				  hc.wHoldChipAmt <> 0
			ORDER BY wCompNo, wCageCodeIn, wCurrCode

			--先提前Gen好RowID先，方便下面的處理
			SET @sThisTableName = 'eChipTranCalForInt'

			SELECT @sTableRecCount = COUNT(1)
			FROM #sSetProcessChipTranForInt_ChipTranCalForInt

			EXEC spa.GetRowID_Mut @pCompNo = @sCompNo,                     -- int
								  @pTableName = @sThisTableName,                 -- varchar(50)
								  @pRecNum = @sTableRecCount,                     -- bigint
								  @pReturnRID = @sRowID OUTPUT -- bigint

			SET @sRowID = @sRowID - @sTableRecCount

			UPDATE ctcfi
			SET ctcfi.RowID = @sRowID + ctcfi.wRowNum
            FROM #sSetProcessChipTranForInt_ChipTranCalForInt ctcfi

			-----------------------------------------------------------------------------------------------------------
			--1.同地區同貨幣同公司同賬房
			--2.同地區同貨幣同公司
			--3.同地區同貨幣
			--4.不同地區同貨幣
			--5.不同地區不同貨幣
			TRUNCATE TABLE #sSetProcessChipTranForInt_ChipTranCalDtlForInt
			DBCC CHECKIDENT(#sSetProcessChipTranForInt_ChipTranCalDtlForInt,RESEED,1) --重置RowNum從1開始

			SET @sPriority = 1
			WHILE @sPriority < 6
			BEGIN
				--1.同地區同貨幣同公司同賬房
				--2.同地區同貨幣同公司
				--3.同地區同貨幣
				--4.不同地區同貨幣
				IF @sPriority <= 4 AND
				   EXISTS(SELECT 1
						  FROM #sSetProcessChipTranForInt_ChipTranCalForInt ctcfi
						  WHERE ctcfi.wHoldChipAmtOutstanding > 0) AND
				   EXISTS(SELECT 1
						  FROM #sSetProcessChipTranForInt_ChipTranCalForInt ctcfi
						  WHERE ctcfi.wStoreCashChipOutstanding > 0)
				BEGIN
					DECLARE cuSeq1 CURSOR FORWARD_ONLY FOR
					SELECT ctcfi.RowID, ctcfi.wCompNo, ctcfi.wCageCodeIn, ctcfi.wCurrCode, ctcfi.wLocationGrp, ctcfi.wHoldChipAmtOutstanding
					FROM #sSetProcessChipTranForInt_ChipTranCalForInt ctcfi
					LEFT JOIN #sSetProcessChipTranForInt_TmpCurrRate tcr ON tcr.wCurrCode = ctcfi.wCurrCode AND tcr.wToCurrCode = 'HKD' --統一折算為港幣之後由大到小排序，這樣可以減少生成的記錄
					WHERE ctcfi.wHoldChipAmtOutstanding > 0
					ORDER BY ctcfi.wHoldChipAmtOutstanding * (1/ISNULL(tcr.wFxRateDivide_Mth,1)) DESC --統一折算為港幣之後由大到小排序，這樣可以減少生成的記錄
					OPEN cuSeq1
					FETCH NEXT FROM cuSeq1 INTO @sHoldChip_RowID, @sHoldChip_CompNo, @sHoldChip_CageCodeIn, @sHoldChip_CurrCode, @sHoldChip_LocationGrp, @sHoldChipAmt
					WHILE (@@FETCH_STATUS = 0) BEGIN
					
						SET @sHoldChipAmtOutstanding = @sHoldChipAmt

						DECLARE cuSubSeq1 CURSOR FORWARD_ONLY FOR
						SELECT ctcfi.RowID, ctcfi.wCompNo, ctcfi.wCageCodeIn, ctcfi.wCurrCode, ctcfi.wLocationGrp, ctcfi.wStoreCashChipOutstanding
						FROM #sSetProcessChipTranForInt_ChipTranCalForInt ctcfi
						WHERE ((ctcfi.wLocationGrp = @sHoldChip_LocationGrp AND @sPriority <= 3) OR @sPriority > 3) AND
								ctcfi.wCurrCode = @sHoldChip_CurrCode AND
								((ctcfi.wCompNo = @sHoldChip_CompNo AND @sPriority <= 2) OR @sPriority > 2) AND
								((ctcfi.wCageCodeIn = @sHoldChip_CageCodeIn AND @sPriority <= 1) OR @sPriority > 1) AND
								ctcfi.wStoreCashChipOutstanding > 0
						ORDER BY ctcfi.wStoreCashChipOutstanding DESC
						OPEN cuSubSeq1
						FETCH NEXT FROM cuSubSeq1 INTO @sStoreCashChip_RowID, @sStoreCashChip_CompNo, @sStoreCashChip_CageCodeIn, @sStoreCashChip_CurrCode, @sStoreCashChip_LocationGrp, @sStoreCashChip
						WHILE (@@FETCH_STATUS = 0) BEGIN
							IF @sHoldChipAmtOutstanding > 0
							BEGIN
								IF @sStoreCashChip > @sHoldChipAmtOutstanding
								BEGIN
									UPDATE ctcfi
									SET ctcfi.wStoreCashChipSettle = ctcfi.wStoreCashChipSettle + @sHoldChipAmtOutstanding,
										ctcfi.wStoreCashChipOutstanding = ctcfi.wStoreCashChipOutstanding - @sHoldChipAmtOutstanding
									FROM #sSetProcessChipTranForInt_ChipTranCalForInt ctcfi
									WHERE ctcfi.RowID = @sStoreCashChip_RowID

									UPDATE ctcfi
									SET ctcfi.wHoldChipAmtSettle = ctcfi.wHoldChipAmtSettle + @sHoldChipAmtOutstanding,
										ctcfi.wHoldChipAmtOutstanding = ctcfi.wHoldChipAmtOutstanding - @sHoldChipAmtOutstanding
									FROM #sSetProcessChipTranForInt_ChipTranCalForInt ctcfi
									WHERE ctcfi.RowID = @sHoldChip_RowID 

									INSERT INTO #sSetProcessChipTranForInt_ChipTranCalDtlForInt
									(
										RowID,
										wAgentCodeIn,
										wCompNo,
										wCageCodeIn,
										wCurrCode,
										wStoreCashChip,
										wStoreCashChipSettle,
										wStoreCashChipOutstanding,
										wRefRID,
										wHoldChipCurrCode,
										wHoldChipAmt,
										wFxRateDivide,
										wGuid,
										wPriority,
										wSeqNo
									)
									VALUES
									(   0,    -- RowID - bigint
										@sAgentCodeIn,   -- wAgentCodeIn - varchar(14)
										@sStoreCashChip_CompNo,    -- wCompNo - int
										@sStoreCashChip_CageCodeIn,   -- wCageCodeIn - varchar(14)
										@sStoreCashChip_CurrCode,   -- wCurrCode - varchar(3)
										@sStoreCashChip, -- wStoreCashChip - numeric(18, 6)
										@sHoldChipAmtOutstanding, -- wStoreCashChipSettle - numeric(18, 6)
										@sStoreCashChip - @sHoldChipAmtOutstanding, -- wStoreCashChipOutstanding - numeric(18, 6)
										@sHoldChip_RowID,    -- wRefRID - bigint
										@sHoldChip_CurrCode,   -- wHoldChipCurrCode - varchar(3)
										@sHoldChipAmtOutstanding, -- wHoldChipAmt - numeric(18, 6)
										1, -- wFxRateDivide - numeric(12, 6)
										@sGuid,   -- wGuid - varchar(30)
										@sPriority, --wPriority  - int
										@sSeqNo     -- wSeqNo - int
										)

									SET @sHoldChipAmtOutstanding = 0
								END
								ELSE
								BEGIN
									UPDATE ctcfi
									SET ctcfi.wStoreCashChipSettle = ctcfi.wStoreCashChipSettle + @sStoreCashChip,
										ctcfi.wStoreCashChipOutstanding = ctcfi.wStoreCashChipOutstanding - @sStoreCashChip
									FROM #sSetProcessChipTranForInt_ChipTranCalForInt ctcfi
									WHERE ctcfi.RowID = @sStoreCashChip_RowID

									UPDATE ctcfi
									SET ctcfi.wHoldChipAmtSettle = ctcfi.wHoldChipAmtSettle + @sStoreCashChip,
										ctcfi.wHoldChipAmtOutstanding = ctcfi.wHoldChipAmtOutstanding - @sStoreCashChip
									FROM #sSetProcessChipTranForInt_ChipTranCalForInt ctcfi
									WHERE ctcfi.RowID = @sHoldChip_RowID 

									INSERT INTO #sSetProcessChipTranForInt_ChipTranCalDtlForInt
									(
										RowID,
										wAgentCodeIn,
										wCompNo,
										wCageCodeIn,
										wCurrCode,
										wStoreCashChip,
										wStoreCashChipSettle,
										wStoreCashChipOutstanding,
										wRefRID,
										wHoldChipCurrCode,
										wHoldChipAmt,
										wFxRateDivide,
										wGuid,
										wPriority,
										wSeqNo
									)
									VALUES
									(   0,    -- RowID - bigint
										@sAgentCodeIn,   -- wAgentCodeIn - varchar(14)
										@sStoreCashChip_CompNo,    -- wCompNo - int
										@sStoreCashChip_CageCodeIn,   -- wCageCodeIn - varchar(14)
										@sStoreCashChip_CurrCode,   -- wCurrCode - varchar(3)
										@sStoreCashChip, -- wStoreCashChip - numeric(18, 6)
										@sStoreCashChip, -- wStoreCashChipSettle - numeric(18, 6)
										0, -- wStoreCashChipOutstanding - numeric(18, 6)
										@sHoldChip_RowID,    -- wRefRID - bigint
										@sHoldChip_CurrCode,   -- wHoldChipCurrCode - varchar(3)
										@sStoreCashChip, -- wHoldChipAmt - numeric(18, 6)
										1, -- wFxRateDivide - numeric(12, 6)
										@sGuid,   -- wGuid - varchar(30)
										@sPriority, -- wPriority - int
										@sSeqNo     -- wSeqNo - int
										)

									SET @sHoldChipAmtOutstanding = @sHoldChipAmtOutstanding - @sStoreCashChip
								END
							END
							ELSE
							BEGIN
								BREAK;
							END
						
							FETCH NEXT FROM cuSubSeq1 INTO @sStoreCashChip_RowID, @sStoreCashChip_CompNo, @sStoreCashChip_CageCodeIn, @sStoreCashChip_CurrCode, @sStoreCashChip_LocationGrp, @sStoreCashChip
						END
						CLOSE cuSubSeq1
						DEALLOCATE cuSubSeq1

						IF @sHoldChipAmtOutstanding <> @sHoldChipAmt --表示沒有任何動作，不需要修改wSeqNo
						BEGIN
							SET @sSeqNo = @sSeqNo + 1; --一次凍結存款單扣到不能再扣就算一次SeqNo
						END

						FETCH NEXT FROM cuSeq1 INTO @sHoldChip_RowID, @sHoldChip_CompNo, @sHoldChip_CageCodeIn, @sHoldChip_CurrCode, @sHoldChip_LocationGrp, @sHoldChipAmt
					END
					CLOSE cuSeq1
					DEALLOCATE cuSeq1
				END

				--5.不同地區不同貨幣
				IF @sPriority = 5 AND
				   EXISTS(SELECT 1
						  FROM #sSetProcessChipTranForInt_ChipTranCalForInt ctcfi
						  WHERE ctcfi.wHoldChipAmtOutstanding > 0)
				BEGIN
					DECLARE cuSeq2 CURSOR FORWARD_ONLY FOR
					SELECT ctcfi.RowID, ctcfi.wCompNo, ctcfi.wCageCodeIn, ctcfi.wCurrCode, ctcfi.wLocationGrp, ctcfi.wHoldChipAmtOutstanding
					FROM #sSetProcessChipTranForInt_ChipTranCalForInt ctcfi
					LEFT JOIN #sSetProcessChipTranForInt_TmpCurrRate tcr ON tcr.wCurrCode = ctcfi.wCurrCode AND tcr.wToCurrCode = 'HKD' --統一折算為港幣之後由大到小排序，這樣可以減少生成的記錄
					WHERE ctcfi.wHoldChipAmtOutstanding > 0
					ORDER BY ctcfi.wHoldChipAmtOutstanding * (1/ISNULL(tcr.wFxRateDivide_Mth,1)) DESC --統一折算為港幣之後由大到小排序，這樣可以減少生成的記錄
					OPEN cuSeq2
					FETCH NEXT FROM cuSeq2 INTO @sHoldChip_RowID, @sHoldChip_CompNo, @sHoldChip_CageCodeIn, @sHoldChip_CurrCode, @sHoldChip_LocationGrp, @sHoldChipAmt
					WHILE (@@FETCH_STATUS = 0) BEGIN
					
						SET @sHoldChipAmtOutstanding = @sHoldChipAmt

						DECLARE cuSubSeq2 CURSOR FORWARD_ONLY FOR
						SELECT ctcfi.RowID, ctcfi.wCompNo, ctcfi.wCageCodeIn, ctcfi.wCurrCode, ctcfi.wLocationGrp, ctcfi.wStoreCashChipOutstanding, ctcfi.wStoreCashChipOutstanding * (1/tcr.wFxRateDivide_Mth), tcr.wFxRateDivide_Mth
						FROM #sSetProcessChipTranForInt_ChipTranCalForInt ctcfi
						INNER JOIN #sSetProcessChipTranForInt_TmpCurrRate tcr ON tcr.wCurrCode = ctcfi.wCurrCode AND tcr.wToCurrCode = @sHoldChip_CurrCode --匯率不存在的不參與計算先
						WHERE ctcfi.wStoreCashChipOutstanding > 0
						ORDER BY ctcfi.wStoreCashChipOutstanding * (1/tcr.wFxRateDivide_Mth) DESC
						OPEN cuSubSeq2
						FETCH NEXT FROM cuSubSeq2 INTO @sStoreCashChip_RowID, @sStoreCashChip_CompNo, @sStoreCashChip_CageCodeIn, @sStoreCashChip_CurrCode, @sStoreCashChip_LocationGrp, @sStoreCashChip, @sStoreCashChip_ToHoldChipCurrCode, @sFxRateDivide_Mth
						WHILE (@@FETCH_STATUS = 0) BEGIN
							IF @sHoldChipAmtOutstanding > 0
							BEGIN
								IF @sStoreCashChip_ToHoldChipCurrCode > @sHoldChipAmtOutstanding
								BEGIN
									SET @sHoldChipAmt_ToStoreCashChipCurrCode = @sHoldChipAmtOutstanding * @sFxRateDivide_Mth --用同一個匯率(匯率除)

									UPDATE ctcfi
									SET ctcfi.wStoreCashChipSettle = ctcfi.wStoreCashChipSettle + @sHoldChipAmt_ToStoreCashChipCurrCode,
										ctcfi.wStoreCashChipOutstanding = ctcfi.wStoreCashChipOutstanding - @sHoldChipAmt_ToStoreCashChipCurrCode
									FROM #sSetProcessChipTranForInt_ChipTranCalForInt ctcfi
									WHERE ctcfi.RowID = @sStoreCashChip_RowID

									UPDATE ctcfi
									SET ctcfi.wHoldChipAmtSettle = ctcfi.wHoldChipAmtSettle + @sHoldChipAmtOutstanding,
										ctcfi.wHoldChipAmtOutstanding = ctcfi.wHoldChipAmtOutstanding - @sHoldChipAmtOutstanding
									FROM #sSetProcessChipTranForInt_ChipTranCalForInt ctcfi
									WHERE ctcfi.RowID = @sHoldChip_RowID 

									INSERT INTO #sSetProcessChipTranForInt_ChipTranCalDtlForInt
									(
										RowID,
										wAgentCodeIn,
										wCompNo,
										wCageCodeIn,
										wCurrCode,
										wStoreCashChip,
										wStoreCashChipSettle,
										wStoreCashChipOutstanding,
										wRefRID,
										wHoldChipCurrCode,
										wHoldChipAmt,
										wFxRateDivide,
										wGuid,
										wPriority,
										wSeqNo
									)
									VALUES
									(   0,    -- RowID - bigint
										@sAgentCodeIn,   -- wAgentCodeIn - varchar(14)
										@sStoreCashChip_CompNo,    -- wCompNo - int
										@sStoreCashChip_CageCodeIn,   -- wCageCodeIn - varchar(14)
										@sStoreCashChip_CurrCode,   -- wCurrCode - varchar(3)
										@sStoreCashChip, -- wStoreCashChip - numeric(18, 6)
										@sHoldChipAmt_ToStoreCashChipCurrCode, -- wStoreCashChipSettle - numeric(18, 6)
										@sStoreCashChip - @sHoldChipAmt_ToStoreCashChipCurrCode, -- wStoreCashChipOutstanding - numeric(18, 6)
										@sHoldChip_RowID,    -- wRefRID - bigint
										@sHoldChip_CurrCode,   -- wHoldChipCurrCode - varchar(3)
										@sHoldChipAmtOutstanding, -- wHoldChipAmt - numeric(18, 6)
										@sFxRateDivide_Mth, -- wFxRateDivide - numeric(12, 6)
										@sGuid,   -- wGuid - varchar(30)
										@sPriority, --wPriority - int
										@sSeqNo     -- wSeqNo - int
										)

									SET @sHoldChipAmtOutstanding = 0
								END
								ELSE
								BEGIN
									UPDATE ctcfi
									SET ctcfi.wStoreCashChipSettle = ctcfi.wStoreCashChipSettle + @sStoreCashChip,
										ctcfi.wStoreCashChipOutstanding = ctcfi.wStoreCashChipOutstanding - @sStoreCashChip
									FROM #sSetProcessChipTranForInt_ChipTranCalForInt ctcfi
									WHERE ctcfi.RowID = @sStoreCashChip_RowID

									UPDATE ctcfi
									SET ctcfi.wHoldChipAmtSettle = ctcfi.wHoldChipAmtSettle + @sStoreCashChip_ToHoldChipCurrCode,
										ctcfi.wHoldChipAmtOutstanding = ctcfi.wHoldChipAmtOutstanding - @sStoreCashChip_ToHoldChipCurrCode
									FROM #sSetProcessChipTranForInt_ChipTranCalForInt ctcfi
									WHERE ctcfi.RowID = @sHoldChip_RowID 

									INSERT INTO #sSetProcessChipTranForInt_ChipTranCalDtlForInt
									(
										RowID,
										wAgentCodeIn,
										wCompNo,
										wCageCodeIn,
										wCurrCode,
										wStoreCashChip,
										wStoreCashChipSettle,
										wStoreCashChipOutstanding,
										wRefRID,
										wHoldChipCurrCode,
										wHoldChipAmt,
										wFxRateDivide,
										wGuid,
										wPriority,
										wSeqNo
									)
									VALUES
									(   0,    -- RowID - bigint
										@sAgentCodeIn,   -- wAgentCodeIn - varchar(14)
										@sStoreCashChip_CompNo,    -- wCompNo - int
										@sStoreCashChip_CageCodeIn,   -- wCageCodeIn - varchar(14)
										@sStoreCashChip_CurrCode,   -- wCurrCode - varchar(3)
										@sStoreCashChip, -- wStoreCashChip - numeric(18, 6)
										@sStoreCashChip, -- wStoreCashChipSettle - numeric(18, 6)
										0, -- wStoreCashChipOutstanding - numeric(18, 6)
										@sHoldChip_RowID,    -- wRefRID - bigint
										@sHoldChip_CurrCode,   -- wHoldChipCurrCode - varchar(3)
										@sStoreCashChip_ToHoldChipCurrCode, -- wHoldChipAmt - numeric(18, 6)
										@sFxRateDivide_Mth, -- wFxRateDivide - numeric(12, 6)
										@sGuid,   -- wGuid - varchar(30)
										@sPriority, --wPriority - int
										@sSeqNo     -- wSeqNo - int
										)

									SET @sHoldChipAmtOutstanding = @sHoldChipAmtOutstanding - @sStoreCashChip_ToHoldChipCurrCode
								END
							END
							ELSE
							BEGIN
								BREAK;
							END
						
							FETCH NEXT FROM cuSubSeq2 INTO @sStoreCashChip_RowID, @sStoreCashChip_CompNo, @sStoreCashChip_CageCodeIn, @sStoreCashChip_CurrCode, @sStoreCashChip_LocationGrp, @sStoreCashChip, @sStoreCashChip_ToHoldChipCurrCode, @sFxRateDivide_Mth
						END
						CLOSE cuSubSeq2
						DEALLOCATE cuSubSeq2

						--rule跑完之後還有凍結存款單未扣，直接扣StoreCashChip為負數
						IF @sHoldChipAmtOutstanding > 0
						BEGIN
							INSERT INTO #sSetProcessChipTranForInt_ChipTranCalDtlForInt
							(
								RowID,
								wAgentCodeIn,
								wCompNo,
								wCageCodeIn,
								wCurrCode,
								wStoreCashChip,
								wStoreCashChipSettle,
								wStoreCashChipOutstanding,
								wRefRID,
								wHoldChipCurrCode,
								wHoldChipAmt,
								wFxRateDivide,
								wGuid,
								wPriority,
								wSeqNo
							)
							SELECT 0,
									ctcfi.wAgentCodeIn,
									ctcfi.wCompNo,
									ctcfi.wCageCodeIn,
									ctcfi.wCurrCode,
									ctcfi.wStoreCashChipOutstanding,
									@sHoldChipAmtOutstanding,
									ctcfi.wStoreCashChipOutstanding - @sHoldChipAmtOutstanding,
									ctcfi.RowID,
									ctcfi.wCurrCode,
									@sHoldChipAmtOutstanding,
									1,
									ctcfi.wGuid,
									@sPriority,
									@sSeqNo
							FROM #sSetProcessChipTranForInt_ChipTranCalForInt ctcfi
							WHERE ctcfi.RowID = @sHoldChip_RowID

							UPDATE ctcfi
							SET ctcfi.wStoreCashChipSettle = ctcfi.wStoreCashChipSettle + @sHoldChipAmtOutstanding,
								ctcfi.wStoreCashChipOutstanding = ctcfi.wStoreCashChipOutstanding - @sHoldChipAmtOutstanding,
								ctcfi.wHoldChipAmtSettle = ctcfi.wHoldChipAmtSettle + @sHoldChipAmtOutstanding,
								ctcfi.wHoldChipAmtOutstanding = ctcfi.wHoldChipAmtOutstanding - @sHoldChipAmtOutstanding
							FROM #sSetProcessChipTranForInt_ChipTranCalForInt ctcfi
							WHERE ctcfi.RowID = @sHoldChip_RowID 

							SET @sHoldChipAmtOutstanding = 0
						END

						IF @sHoldChipAmtOutstanding <> @sHoldChipAmt --表示沒有任何動作，不需要修改wSeqNo
						BEGIN
							SET @sSeqNo = @sSeqNo + 1; --一次凍結存款單扣到不能再扣就算一次SeqNo
						END

						FETCH NEXT FROM cuSeq2 INTO @sHoldChip_RowID, @sHoldChip_CompNo, @sHoldChip_CageCodeIn, @sHoldChip_CurrCode, @sHoldChip_LocationGrp, @sHoldChipAmt
					END
					CLOSE cuSeq2
					DEALLOCATE cuSeq2
				END

				SET @sPriority = @sPriority + 1;
			END

			-----------------------------------------------------------------------------------------------------------
			TRUNCATE TABLE #sSetProcessChipTranForInt_ChipTranBalForInt

			;WITH cteChipTranBalForInt AS(
				SELECT ectbfi.wAgentCodeIn,
					   ectbfi.wCompNo,
					   ectbfi.wCageCodeIn,
					   ectbfi.wCurrCode,
					   ectbfi.wTotAmt
				FROM dbo.eChipTranBalForInt ectbfi
				WHERE ectbfi.wAgentCodeIn = @sAgentCodeIn
			)
			INSERT INTO #sSetProcessChipTranForInt_ChipTranBalForInt
			(
			    wAgentCodeIn,
			    wCompNo,
			    wCageCodeIn,
			    wCurrCode,
			    wOrgTotAmt,
			    wNewTotAmt,
			    wRecordStatus,
				wLocationGrp,
				wLocGrpTotAmt
			)
			SELECT ISNULL(ctcfi.wAgentCodeIn,cctbfi.wAgentCodeIn) AS wAgentCodeIn,
				   ISNULL(ctcfi.wCompNo,cctbfi.wCompNo) AS wCompNo,
				   ISNULL(ctcfi.wCageCodeIn,cctbfi.wCageCodeIn) AS wCageCodeIn,
				   ISNULL(ctcfi.wCurrCode,cctbfi.wCurrCode) AS wCurrCode,
				   ISNULL(cctbfi.wTotAmt,0) AS wOrgTotAmt,
				   ISNULL(ctcfi.wStoreCashChipOutstanding,0) AS wNewTotAmt,
				   IIF(cctbfi.wAgentCodeIn IS NULL,'I','U') AS wRecordStatus,
				   ISNULL(mc.wLocationGrp,'') AS wLocationGrp,
				   0 AS wLocGrpTotAmt
			FROM #sSetProcessChipTranForInt_ChipTranCalForInt ctcfi
			FULL JOIN cteChipTranBalForInt cctbfi ON cctbfi.wAgentCodeIn = ctcfi.wAgentCodeIn AND cctbfi.wCompNo = ctcfi.wCompNo AND cctbfi.wCageCodeIn = ctcfi.wCageCodeIn AND cctbfi.wCurrCode = ctcfi.wCurrCode
			LEFT JOIN #sSetProcessChipTranForInt_Company mc ON mc.wCompNo = ISNULL(ctcfi.wCompNo,cctbfi.wCompNo)
			ORDER BY wCompNo, wCageCodeIn, wCurrCode

			;WITH cteLocGrpTotAmt AS(
				SELECT ctbfi.wAgentCodeIn, ctbfi.wCurrCode, mc.wLocationGrp, SUM(ctbfi.wNewTotAmt) AS wLocGrpTotAmt
				FROM #sSetProcessChipTranForInt_ChipTranBalForInt ctbfi
				INNER JOIN #sSetProcessChipTranForInt_Company mc ON mc.wCompNo = ctbfi.wCompNo
				GROUP BY ctbfi.wAgentCodeIn, ctbfi.wCurrCode, mc.wLocationGrp
			)
			UPDATE ctbfi
			SET ctbfi.wLocGrpTotAmt = clgta.wLocGrpTotAmt
            FROM #sSetProcessChipTranForInt_ChipTranBalForInt ctbfi
			INNER JOIN cteLocGrpTotAmt clgta ON clgta.wAgentCodeIn = ctbfi.wAgentCodeIn AND clgta.wCurrCode = ctbfi.wCurrCode AND clgta.wLocationGrp = ctbfi.wLocationGrp

			-----------------------------------------------------------------------------------------------------------
			TRUNCATE TABLE #sSetProcessChipTranForInt_ChipTranForInt
			DBCC CHECKIDENT(#sSetProcessChipTranForInt_ChipTranForInt,RESEED,1) --重置RowNum從1開始

			INSERT INTO #sSetProcessChipTranForInt_ChipTranForInt
			(
			    RowID,
			    wAgentCodeIn,
			    wCompNo,
			    wCageCodeIn,
			    wCurDateTime,
			    wDate,
			    wShift,
			    wTranType,
			    wCurrCode,
			    wAmount,
			    wLocGrpTotAmt,
			    wRefTableName,
			    wRefRID,
			    wRefTranType,
			    wRefAmt,
			    wRefCurrCode,
			    wGuid
			)
			SELECT 0,
				   ctbfi.wAgentCodeIn,
				   ctbfi.wCompNo,
				   ctbfi.wCageCodeIn,
				   @sCurDateTime,
				   ISNULL(cs.wDate,@sDate),
				   ISNULL(cs.wShift,@sShift),
				   IIF(ctbfi.wNewTotAmt > ctbfi.wOrgTotAmt,'CS','CR'),
				   ctbfi.wCurrCode,
				   ABS(ctbfi.wNewTotAmt - ctbfi.wOrgTotAmt),
				   ctbfi.wLocGrpTotAmt,
				   @sRefTableName,
				   @sRefRID,
				   @sRefTranType,
				   @sRefAmt,
				   @sRefCurrCode,
				   @sGuid
			FROM #sSetProcessChipTranForInt_ChipTranBalForInt ctbfi
			LEFT JOIN #sSetProcessChipTranForInt_CompShift cs ON cs.wCompNo = ctbfi.wCompNo AND cs.wCageCodeIn = ctbfi.wCageCodeIn
			WHERE ctbfi.wOrgTotAmt <> ctbfi.wNewTotAmt --金額不變的不需要記錄
			ORDER BY ctbfi.wCompNo, ctbfi.wCageCodeIn, ctbfi.wCurrCode

			-----------------------------------------------------------------------------------------------------------
			--insert data into eChipTranCalForInt
			INSERT INTO dbo.eChipTranCalForInt
			(
			    RowID,
			    wAgentCodeIn,
			    wCompNo,
			    wCageCodeIn,
			    wCurrCode,
			    wStoreCashChip,
			    wHoldChipAmt,
			    wGuid
			)
			SELECT ctcfi.RowID,
				   ctcfi.wAgentCodeIn,
				   ctcfi.wCompNo,
				   ctcfi.wCageCodeIn,
				   ctcfi.wCurrCode,
				   ctcfi.wStoreCashChip,
				   ctcfi.wHoldChipAmt,
				   ctcfi.wGuid
			FROM #sSetProcessChipTranForInt_ChipTranCalForInt ctcfi

			-----------------------------------------------------------------------------------------------------------
			--insert data into eChipTranCalDtlForInt
			SET @sThisTableName = 'eChipTranCalDtlForInt'

			SELECT @sTableRecCount = COUNT(1)
			FROM #sSetProcessChipTranForInt_ChipTranCalDtlForInt

			EXEC spa.GetRowID_Mut @pCompNo = @sCompNo,                     -- int
								  @pTableName = @sThisTableName,                 -- varchar(50)
								  @pRecNum = @sTableRecCount,                     -- bigint
								  @pReturnRID = @sRowID OUTPUT -- bigint

			SET @sRowID = @sRowID - @sTableRecCount

			UPDATE ctcdfi
			SET ctcdfi.RowID = @sRowID + ctcdfi.wRowNum
            FROM #sSetProcessChipTranForInt_ChipTranCalDtlForInt ctcdfi

			INSERT INTO dbo.eChipTranCalDtlForInt
			(
			    RowID,
			    wAgentCodeIn,
			    wCompNo,
			    wCageCodeIn,
			    wCurrCode,
			    wStoreCashChip,
			    wStoreCashChipSettle,
			    wStoreCashChipOutstanding,
			    wRefRID,
			    wHoldChipCurrCode,
			    wHoldChipAmt,
			    wFxRateDivide,
			    wGuid,
				wPriority,
			    wSeqNo
			)
			SELECT ctcdfi.RowID,
				   ctcdfi.wAgentCodeIn,
				   ctcdfi.wCompNo,
				   ctcdfi.wCageCodeIn,
				   ctcdfi.wCurrCode,
				   ctcdfi.wStoreCashChip,
				   ctcdfi.wStoreCashChipSettle,
				   ctcdfi.wStoreCashChipOutstanding,
				   ctcdfi.wRefRID,
				   ctcdfi.wHoldChipCurrCode,
				   ctcdfi.wHoldChipAmt,
				   ctcdfi.wFxRateDivide,
				   ctcdfi.wGuid,
				   ctcdfi.wPriority,
				   ctcdfi.wSeqNo
			FROM #sSetProcessChipTranForInt_ChipTranCalDtlForInt ctcdfi

			-----------------------------------------------------------------------------------------------------------
			--insert or update data into eChipTranBalForInt
			INSERT INTO dbo.eChipTranBalForInt
			(
				wAgentCodeIn,
				wCompNo,
				wCageCodeIn,
				wCurrCode,
				wTotAmt
			)
			SELECT ctbfi.wAgentCodeIn,
				   ctbfi.wCompNo,
				   ctbfi.wCageCodeIn,
				   ctbfi.wCurrCode,
				   ctbfi.wNewTotAmt
			FROM #sSetProcessChipTranForInt_ChipTranBalForInt ctbfi
			WHERE ctbfi.wRecordStatus = 'I'

			UPDATE ectbfi
			SET ectbfi.wTotAmt = ctbfi.wNewTotAmt
            FROM dbo.eChipTranBalForInt ectbfi
			INNER JOIN #sSetProcessChipTranForInt_ChipTranBalForInt ctbfi ON ctbfi.wAgentCodeIn = ectbfi.wAgentCodeIn AND ctbfi.wCompNo = ectbfi.wCompNo AND ctbfi.wCageCodeIn = ectbfi.wCageCodeIn AND ctbfi.wCurrCode = ectbfi.wCurrCode
			WHERE ctbfi.wRecordStatus = 'U'

			-----------------------------------------------------------------------------------------------------------
			--insert data into eChipTranForInt
			SET @sThisTableName = 'eChipTranForInt'

			SELECT @sTableRecCount = COUNT(1)
			FROM #sSetProcessChipTranForInt_ChipTranForInt

			EXEC spa.GetRowID_Mut @pCompNo = @sCompNo,                     -- int
								  @pTableName = @sThisTableName,                 -- varchar(50)
								  @pRecNum = @sTableRecCount,                     -- bigint
								  @pReturnRID = @sRowID OUTPUT -- bigint

			SET @sRowID = @sRowID - @sTableRecCount

			UPDATE ctfi
			SET ctfi.RowID = @sRowID + ctfi.wRowNum
            FROM #sSetProcessChipTranForInt_ChipTranForInt ctfi

			INSERT INTO dbo.eChipTranForInt
			(
			    RowID,
			    wAgentCodeIn,
			    wCompNo,
			    wCageCodeIn,
			    wCurDateTime,
			    wDate,
			    wShift,
			    wTranType,
			    wCurrCode,
			    wAmount,
			    wLocGrpTotAmt,
			    wRefTableName,
			    wRefRID,
			    wRefTranType,
			    wRefAmt,
			    wRefCurrCode,
			    wGuid
			)
			SELECT ctfi.RowID,
				   ctfi.wAgentCodeIn,
				   ctfi.wCompNo,
				   ctfi.wCageCodeIn,
				   ctfi.wCurDateTime,
				   ctfi.wDate,
				   ctfi.wShift,
				   ctfi.wTranType,
				   ctfi.wCurrCode,
				   ctfi.wAmount,
				   ctfi.wLocGrpTotAmt,
				   ctfi.wRefTableName,
				   ctfi.wRefRID,
				   ctfi.wRefTranType,
				   ctfi.wRefAmt,
				   ctfi.wRefCurrCode,
				   ctfi.wGuid
			FROM #sSetProcessChipTranForInt_ChipTranForInt ctfi

			-----------------------------------------------------------------------------------------------------------

	        SET @sRuningIndex = @sRuningIndex + 1;
		END    

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        IF @pTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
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
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @sCatchErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH

	EXEC sp_xml_removedocument @sDocHandle

	IF OBJECT_ID('tempdb..#sSetProcessChipTranForInt_DataSet_ChipTranForInt') IS NOT NULL
		DROP TABLE #sSetProcessChipTranForInt_DataSet_ChipTranForInt
	
	IF OBJECT_ID('tempdb..#sSetProcessChipTranForInt_Company') IS NOT NULL
		DROP TABLE #sSetProcessChipTranForInt_Company

	IF OBJECT_ID('tempdb..#sSetProcessChipTranForInt_TmpCurrRate') IS NOT NULL
		DROP TABLE #sSetProcessChipTranForInt_TmpCurrRate

	IF OBJECT_ID('tempdb..#sSetProcessChipTranForInt_CompShift') IS NOT NULL
		DROP TABLE #sSetProcessChipTranForInt_CompShift

	IF OBJECT_ID('tempdb..#sSetProcessChipTranForInt_ChipTranForInt') IS NOT NULL
		DROP TABLE #sSetProcessChipTranForInt_ChipTranForInt

	IF OBJECT_ID('tempdb..#sSetProcessChipTranForInt_ChipTranBalForInt') IS NOT NULL
		DROP TABLE #sSetProcessChipTranForInt_ChipTranBalForInt

	IF OBJECT_ID('tempdb..#sSetProcessChipTranForInt_HoldChip') IS NOT NULL
		DROP TABLE #sSetProcessChipTranForInt_HoldChip

	IF OBJECT_ID('tempdb..#sSetProcessChipTranForInt_ChipTranCalForInt') IS NOT NULL
		DROP TABLE #sSetProcessChipTranForInt_ChipTranCalForInt
	
	IF OBJECT_ID('tempdb..#sSetProcessChipTranForInt_ChipTranCalDtlForInt') IS NOT NULL
		DROP TABLE #sSetProcessChipTranForInt_ChipTranCalDtlForInt
		
END




GO
