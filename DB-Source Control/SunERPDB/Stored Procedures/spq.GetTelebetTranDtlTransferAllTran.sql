SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelebetTranDtlTransferAllTran](
	/*
		版面:電投記錄管理右手邊 詳情button popup

		EXEC [spq].[GetTelebetTranDtlTransferAllTran] 34000000010050
	*/
	@pTelebetTranDtlRID BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sActionType VARCHAR(20),
			@sTelbTranVer INT,
			@sUUID VARCHAR(30),
			@sTempUUID VARCHAR(30),
			@sAdmissionID BIGINT,
			@sIsTelebetWalletTranExchange VARCHAR(1) = 'N',
			@sRecCount INT = 0,
	        @sRuningIndex INT = 1

	DECLARE @sRtnTable TABLE(
		CrtTimestamp DATETIME2(7), --時間
		CageCName NVARCHAR(30), --公司
		TransferType VARCHAR(7), --交易項目
		TranType VARCHAR(50), --交易類型 / 服務類型
		AgentCodeIn VARCHAR(14), --戶口
		AgentCode_Display NVARCHAR(30), --戶口號碼
		AgentCName NVARCHAR(50), --戶口名稱
		CustName NVARCHAR(30), --客人名稱
		CurrCode VARCHAR(3), --貨幣
		Amount NUMERIC(18, 6), --金額 / 點數
		Penalty NUMERIC(18, 6), --歸還罰息
		SubType VARCHAR(10), --交易類型
		RefNo  VARCHAR(50), --單號 
		RecType VARCHAR(50), --用於判斷交易類型
		Remark NVARCHAR(1500), --備註
		SysRemark NVARCHAR(1500), --內部備註
		IsInternal VARCHAR(1), --是否內部操作

		ActionType VARCHAR(20), --動作
		CapitalType VARCHAR(10), --本金種類
		Ratio NUMERIC(18, 4), --佔成比例
		UpdByCName NVARCHAR(30), --經手人

		AdmissionID BIGINT, --入場編號
		PairAgentCodeIn VARCHAR(14), --點數轉出/轉入戶口
		PairAgentCode_Display NVARCHAR(30), --點數轉出/轉入戶口名稱
		PairAgentCName NVARCHAR(50) --點數轉出/轉入戶口名稱
	)

	DECLARE @sTransferAllTranUUID TABLE(
		wRowNum INT IDENTITY(1,1),
		UUID VARCHAR(30)
	)

	--為了從RollsMary直接Get Transfer Data
	DECLARE @sTransferAllTranResult AS TABLE (
		[wTransferType] VARCHAR(7),
		[RowID] BIGINT,
		[wCurDateTime] DATETIME2(7),
		[wCompNo] INT,
		[wCompCName] NVARCHAR(30),
		[wCageCodeIn] VARCHAR(14),
		[wCageCName] NVARCHAR(30),
		[wCounter] VARCHAR(2),
		[wAgentCodeIn] VARCHAR(14),
		[wAgentCode_Display] NVARCHAR(30),
		[wAgentCName] NVARCHAR(50),
		[wCustName] NVARCHAR(30),
		[wTranType] VARCHAR(50),
		[wAmount] NUMERIC(18, 6),
		[wPenalty] NUMERIC(18, 6),
		[wCurrCode] VARCHAR(3),
		[wSubType] VARCHAR(10),
		[wRefNo] VARCHAR(50),
		[wType] VARCHAR(50),
		[wRemark] NVARCHAR(1500),
		[wSysRemark] NVARCHAR(1500),
		[wIsInternal] VARCHAR(1),
		[wIsVoid] CHAR(1),
		[wCanVoid] CHAR(1),
		[wUpdByCName] NVARCHAR(30),
		[wAuthByCName] NVARCHAR(30),
		[wUpdDt] DATETIME2(7),
		[wRollBackUpdByCName] NVARCHAR(30),
		[wRollBackAuthByCName] NVARCHAR(30),
		[wRollBackUpdDt] DATETIME2(7),
		[wRollBackRemark] NVARCHAR(500),
		[wMainCompNo] INT,
		[wMainCompNoCName] NVARCHAR(30),
		[wShiftDate] DATE,
		[wShift] CHAR(1)
	)

	SELECT @sActionType = ttd.ActionType, @sTelbTranVer = ttd.TelbTranVer, @sUUID = ttd.UUID, @sAdmissionID = ttd.AdmissionID
	FROM dbo.TelebetTranDtl ttd
	WHERE ttd.RowID = @pTelebetTranDtlRID

	IF EXISTS(SELECT 1 
			  FROM dbo.TelebetTranDtl ttd 
			  WHERE ttd.TelbTranVer = 1 AND 
				    ttd.AdmissionID = @sAdmissionID AND 
					ttd.ActionType = 'TRANSFER_FUND_IN') OR @sTelbTranVer = 2
	BEGIN
	   SET @sIsTelebetWalletTranExchange = 'Y'
	END

	IF @sActionType IN('FUND_IN','FUND_OUT_SUCCESS','FUND_IN_REQUEST') OR (@sActionType IN ('EXCHANGE','ROLLBACK_EXCHANGE') AND @sIsTelebetWalletTranExchange = 'Y') 	--顯示好E投錢包管理V3的記錄
	BEGIN
		INSERT @sRtnTable
		(
		    CrtTimestamp,
		    CageCName,
		    TransferType,
		    TranType,
		    AgentCodeIn,
		    AgentCode_Display,
		    AgentCName,
		    CustName,
		    CurrCode,
		    Amount,
		    Penalty,
		    SubType,
		    RefNo,
			RecType,
		    Remark,
		    SysRemark,
			IsInternal,
		    ActionType,
		    CapitalType,
		    Ratio,
		    UpdByCName,
		    AdmissionID,
		    PairAgentCodeIn,
		    PairAgentCode_Display,
		    PairAgentCName
		)
		SELECT twt.CrtTimestamp, --時間
			   mcg.wCName, --公司
			   '',
			   twt.TranType, --服務類型,
			   twt.AgentCodeIn, --戶口
			   ma.wAgentCode_Display, --戶口號碼
			   ma.wCName, --戶口姓名
			   N'',
			   twt.CurrCode,--貨幣
			   twt.Amount, --點數
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   'N',
			   twt.ActionType, --動作
			   twt.CapitalType, --本金種類 
			   twt.Ratio, --佔成比例
			   mu.wCName AS wUpdByCName, --經手人
			   NULL,
			   NULL,
			   NULL,
			   NULL
		FROM dbo.TelebetWalletTran twt
		INNER JOIN RollsMary.dbo.mCage AS mcg ON mcg.wCageCodeIn = twt.CageCodeIn
		LEFT JOIN RollsMary.dbo.mAgent AS ma ON twt.AgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN RollsMary.dbo.mUsr AS mu ON twt.UpdBy = mu.RowID 
		WHERE twt.UUID = @sUUID
	END
	--ELSE IF @sActionType = 'FUND_IN_REQUEST'  --直接顯示綜合理財相關Tran的記錄
	--BEGIN
	--	IF @sTelbTranVer = 1
	--	BEGIN
	--		INSERT INTO @sTransferAllTranUUID
	--		(
	--		    UUID
	--		)
	--		SELECT ttdfir.UUID
	--		FROM dbo.TelebetTranDtlFundInRef ttdfir
	--		WHERE ttdfir.TelebetTranDtlRID = @pTelebetTranDtlRID AND
	--			  ttdfir.ActionType IN ('CHIPB','MARKER')
	--		GROUP BY ttdfir.UUID
	--	END
	--	ELSE IF @sTelbTranVer = 2
	--	BEGIN
	--		INSERT INTO @sTransferAllTranUUID
	--		(
	--		    UUID
	--		)
	--		SELECT twt.UUIDChipB
	--		FROM dbo.TelebetTranDtlFundInRef ttdfir
	--		INNER JOIN  dbo.TelebetWalletTran twt ON twt.UUID = ttdfir.UUID
	--		WHERE ttdfir.TelebetTranDtlRID = @pTelebetTranDtlRID AND
	--			  ttdfir.ActionType = 'WALLET' AND
	--			  twt.UUIDChipB IS NOT NULL AND
	--			  twt.UUIDChipB <> ''
	--		GROUP BY twt.UUIDChipB

	--		INSERT INTO @sTransferAllTranUUID
	--		(
	--		    UUID
	--		)
	--		SELECT twt.UUIDMarker
	--		FROM dbo.TelebetTranDtlFundInRef ttdfir
	--		INNER JOIN  dbo.TelebetWalletTran twt ON twt.UUID = ttdfir.UUID
	--		WHERE ttdfir.TelebetTranDtlRID = @pTelebetTranDtlRID AND
	--			  ttdfir.ActionType = 'WALLET' AND
	--			  twt.UUIDMarker IS NOT NULL AND
	--			  twt.UUIDMarker <> ''
	--		GROUP BY twt.UUIDMarker
	--	END
	--END
	ELSE IF(@sActionType = 'TRANSFER_FUND_IN' OR @sActionType = 'TRANSFER_FUND_OUT')
	BEGIN
		INSERT @sRtnTable
		(
		    CrtTimestamp,
		    CageCName,
		    TransferType,
		    TranType,
		    AgentCodeIn,
		    AgentCode_Display,
		    AgentCName,
		    CustName,
		    CurrCode,
		    Amount,
		    Penalty,
		    SubType,
		    RefNo,
			RecType,
		    Remark,
		    SysRemark,
			IsInternal,
		    ActionType,
		    CapitalType,
		    Ratio,
		    UpdByCName,
		    AdmissionID,
		    PairAgentCodeIn,
		    PairAgentCode_Display,
		    PairAgentCName
		)
		SELECT ttd.CrtTimestamp, --時間
			   mcg.wCName, --公司
			   '',
			   NULL,
			   tt.AgentCodeIn, --戶口
			   ma.wAgentCode_Display, --戶口號碼
			   ma.wCName, --戶口姓名
			   N'',
			   tt.CurrCode,--貨幣
			   ttd.Amount, --點數
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   'N',
			   NULL,
			   NULL,
			   tt.Ratio, --佔成比例
			   mu.wCName AS wUpdByCName, --經手人
			   ttpair.AdmissionID, --(點數轉出/轉入)入場編號,
			   ttpair.AgentCodeIn, --點數轉出/轉入戶口
			   mapair.wAgentCode_Display, --點數轉出/轉入戶口號碼
			   mapair.wCName
		FROM dbo.TelebetTranDtl ttd WITH(NOLOCK)
		INNER JOIN dbo.TelebetTran tt WITH(NOLOCK) ON tt.AdmissionID = ttd.AdmissionID
		INNER JOIN dbo.TelebetTranDtl ttdpair ON ttdpair.RefRID = ttd.RefRID AND ttdpair.RowID <> ttd.RowID AND ttdpair.ActionType IN ('TRANSFER_FUND_IN','TRANSFER_FUND_OUT') --一pair同時出現的
		INNER JOIN dbo.TelebetTran ttpair WITH(NOLOCK) ON ttpair.AdmissionID = ttdpair.AdmissionID
		INNER JOIN RollsMary.dbo.mCage AS mcg ON mcg.wCageCodeIn = ttd.CageCodeIn
		LEFT JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = tt.AgentCodeIn
		LEFT JOIN RollsMary.dbo.mAgent AS mapair ON mapair.wAgentCodeIn = ttpair.AgentCodeIn
		LEFT JOIN RollsMary.dbo.mUsr AS mu ON mu.RowID = ttd.UpdBy
		WHERE ttd.RowID =  @pTelebetTranDtlRID
	END
	ELSE IF @sActionType IN ('EXCHANGE','ROLLBACK_EXCHANGE') AND @sIsTelebetWalletTranExchange != 'Y' --直接顯示綜合理財相關Tran的記錄
	BEGIN
		INSERT INTO @sTransferAllTranUUID
		(
			UUID
		)
		SELECT @sUUID
	END
	

	IF EXISTS(SELECT 1 FROM @sTransferAllTranUUID)
	BEGIN
		--正常只有一个或者两个的UUID，所以就直接loop
		SELECT @sRecCount = COUNT(*) FROM @sTransferAllTranUUID
		WHILE @sRuningIndex <= @sRecCount BEGIN

			SET @sTempUUID = ''

			SELECT @sTempUUID = UUID
			FROM @sTransferAllTranUUID
			WHERE wRowNum = @sRuningIndex

			IF(ISNULL(@sTempUUID,'') <> '')
			BEGIN
				INSERT INTO @sTransferAllTranResult
				(
					wTransferType,
					RowID,
					wCurDateTime,
					wCompNo,
					wCompCName,
					wCageCodeIn,
					wCageCName,
					wCounter,
					wAgentCodeIn,
					wAgentCode_Display,
					wAgentCName,
					wCustName,
					wTranType,
					wAmount,
					wPenalty,
					wCurrCode,
					wSubType,
					wRefNo,
					wType,
					wRemark,
					wSysRemark,
					wIsInternal,
					wIsVoid,
					wCanVoid,
					wUpdByCName,
					wAuthByCName,
					wUpdDt,
					wRollBackUpdByCName,
					wRollBackAuthByCName,
					wRollBackUpdDt,
					wRollBackRemark,
					wMainCompNo,
					wMainCompNoCName,
					wShiftDate,
					wShift
				)
				EXEC RollsMary.spq.GetTransferAllTran @pGuid = @sTempUUID 
			END

	        SET @sRuningIndex = @sRuningIndex + 1;
		END   
		
		INSERT INTO @sRtnTable
		(
		    CrtTimestamp,
		    CageCName,
		    TransferType,
		    TranType,
		    AgentCodeIn,
		    AgentCode_Display,
		    AgentCName,
		    CustName,
		    CurrCode,
		    Amount,
		    Penalty,
		    SubType,
		    RefNo,
			RecType,
		    Remark,
		    SysRemark,
			IsInternal,
		    ActionType,
		    CapitalType,
		    Ratio,
		    UpdByCName,
		    AdmissionID,
		    PairAgentCodeIn,
		    PairAgentCode_Display,
		    PairAgentCName
		)
		SELECT wCurDateTime,
			   wCageCName,
			   wTransferType,
			   wTranType,
			   wAgentCodeIn,
			   wAgentCode_Display,
			   wAgentCName,
			   wCustName,
			   wCurrCode,
			   wAmount,
			   wPenalty,
			   wSubType,
			   wRefNo,
			   wType,
			   wRemark,
			   wSysRemark,
			   wIsInternal,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL
		FROM @sTransferAllTranResult  		        
	END

	SELECT *
	FROM @sRtnTable
END
GO
