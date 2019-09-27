SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spaSetTransferCentre]
(
	@pXML			XML,
	@pTryRun		CHAR(1),
    @pNonceToken	VARCHAR(64), 
	@pRtnTable		CHAR(1) = 'Y',
	@pGUID			VARCHAR(30) OUTPUT,
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
	
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @Result AS TABLE(

	    TranID					INT
		,DtlID					INT
		,wTranSeq				INT
		,wTranSubSeq			INT
		,wTransferTranType		VARCHAR(6)
		,wTranType				VARCHAR(6)
		,wTransferType			VARCHAR(20)
		,wType					VARCHAR(10)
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
		,wCurrCode				VARCHAR(3)
		,wCurDateTime			DATETIME2
		,wRemark				NVARCHAR(500)
		,wSysRemark				NVARCHAR(500)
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

	)
	--SELECT * FROM  @Result	RETURN


											/***************************************************************************/
											/*****************************For SP Checking*******************************/

											DECLARE @RunCheckPoint TABLE (CheckPointNum INT)

											--INSERT INTO @RunCheckPoint VALUES (0) -- Xml 原資料 + 填回後資料
											--INSERT INTO @RunCheckPoint VALUES (1) -- 公司為零 記錄
											--INSERT INTO @RunCheckPoint VALUES (2) -- 計算公司零後 交易數據
											--INSERT INTO @RunCheckPoint VALUES (3) -- 公司不等於現場 記錄
											--INSERT INTO @RunCheckPoint VALUES (4) -- 計算公司不等於現場後 交易數據
											--INSERT INTO @RunCheckPoint VALUES (5) -- 起始交易數據
											--INSERT INTO @RunCheckPoint VALUES (6) -- 需要內部交易數據
											--INSERT INTO @RunCheckPoint VALUES (7) -- 計算內部交易後 交易數據	
											
											--INSERT INTO @RunCheckPoint VALUES (8) -- 海外營運回M 後自動轉帳到 海外卡|營運卡

											/***************************************************************************/

											/*
											
												-- FxRate | FxRateToHKD
												From Record -- Amount * FxRate = To CurrCode Amount | Amount * FxRateToHKD = HKD Amount
												To Record -- FxRate should be 1 

												** FxRate 如果係FROM RECORD 作用為轉換成TO RECORD 貨幣

											*/

											/****************************************************************************
												SetTransferCentre Flow

												--讀取XML DATA
												結構為
												#sTransferModel		Header
												#sTransferModelDtl	Detail 以FROM | TO | UPDATE 作為行動
												#sChipTranDtl		對應Detail之附加資料
												#sIOUTranDtl		對應Detail之附加資料

												--Chip I 存單提取CASH 時如不是整單需要加入 新存單
												同時UDPATE 原本數據金額為總數

												--CAPITAL 提取CASH 時如不是整單需要加入 新存單
												同時UDPATE 原本數據金額為總數

												--2015-09-23
												CASH 回M 要先存卡 後 提卡回M

												--data checking
												
												--填回IOU 數據
												
												--如果回海外 OR 營運單,需要自動轉帳到 海外卡 / 營運卡

												--2015-09-24
												Update Location Grp
												
												--Chip B 如wCompno = 0 自動查找最大存卡公司
												
												--檢查COMPNO 不等於MAIN COMPNO, 加入對應記錄作之後內部交易
												
												--data checking
												
												--加入內部交易數據
												
												--進行交易
											
											
											****************************************************************************/
	
	DECLARE		
		@pMainCompNo			INT	= 0,
		@pCompNo				INT	= 0,
		@sCurDateTime			DATETIME2(7) = dbo.fnUTC8Now(),
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
		@sUpdBy					BIGINT,
		@sAuthBy				BIGINT,
    	@sBeginTranCount		INT = 0,
        @sDocHandle				INT,
		@sLoopStart				INT = 1,		--For loop
    	@sUserLineGrp			NVARCHAR(10),
		@sAgentLineGrp			NVARCHAR(10),
		@sRowID					BIGINT = 0,		
		@sXMLStr				NVARCHAR(MAX),	-- For Update Record
		@sAgentCodeIn			VARCHAR (14),
		@sCustomerRID			BIGINT,
		@sCustomer				NVARCHAR(50)
		
	SET	@pGUID = CASE WHEN ISNULL(@pGUID,'') = '' THEN FORMAT(@sCurDateTime,'yyyyMMddHHmmssfff') ELSE @pGUID END

    SET @sBeginTranCount = @@trancount;

    SELECT @pErrCode = 0, @pErrMsg = '';

	----------- OverSea Transfer Maping Table ------------
	DECLARE @sOSTransferMap TABLE (wAgentCode NVARCHAR(50), wLocationGrp VARCHAR(15), wCompNo varchar(50),wRateBase varchar(10),wAgentCodeIn VARCHAR(14))

	INSERT INTO @sOSTransferMap
	SELECT N'卡11' AS wAgentCode,'philip01' AS wLocationGrp,'' AS wCompNo, 'D,M' AS wRateBase,''
	UNION SELECT N'馬晨1' AS wAgentCode,'philip02' AS wLocationGrp,'33,34,38' AS wCompNo, 'D,M' AS wRateBase,''
	UNION SELECT N'馬濠1' AS wAgentCode,'philip02' AS wLocationGrp,'36,37' AS wCompNo, 'D,M' AS wRateBase,''
	UNION SELECT N'韓國11' AS wAgentCode,'kor01' AS wLocationGrp,'' AS wCompNo, 'M' AS wRateBase,''
	UNION SELECT N'韓國12' AS wAgentCode,'kor01' AS wLocationGrp,'' AS wCompNo, 'D' AS wRateBase,''
	UNION SELECT N'墨1' AS wAgentCode,'aust01' AS wLocationGrp,'' AS wCompNo, 'M' AS wRateBase,''
	UNION SELECT N'墨2' AS wAgentCode,'aust01' AS wLocationGrp,'' AS wCompNo, 'D' AS wRateBase,''

	UPDATE osm SET wAgentCodeIn = ag.wAgentCodeIn FROM @sOSTransferMap osm INNER JOIN mAgent ag ON osm.wAgentCode = ag.wAgentCode AND ag.wType = 'STORE'

	----------------------------------------------------------------------------------------------------------
    
    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
    
	------------------------------------------- Get Data from XML--------------------------------------------------

    SELECT * INTO
    	#sTransferModel
    FROM OPENXML (@sDocHandle, 'DataSet/TransferModel', 1)
	WITH (
		wMainCompNo		INT
		,wCompNo		INT
		,wUpdBy			BIGINT
		,wAuthBy		BIGINT
		,wDepositor		NVARCHAR(50)
		,wCustomerRid	BIGINT
		,wIDNo			VARCHAR(30)
		,wFuncCd		VARCHAR(100)
		,wAgentCodeIn	VARCHAR (14)
    );

	SELECT @pMainCompNo = wMainCompNo, @pCompNo = wCompNo, @sUpdBy = wUpdBy, @sAuthBy = wAuthBy
		FROM #sTransferModel;

	SET @sUserLineGrp = (SELECT wLineGrp FROM mUsr WHERE RowID = (SELECT TOP 1 wUpdBy FROM #sTransferModel) AND wStatus = 'ACTIVE');

	SELECT wRowNum = ROW_NUMBER() OVER(ORDER BY wTranSeq), * , 0 AS wPairNum INTO
    	#sTransferModelDtl
    FROM OPENXML (@sDocHandle, 'DataSet/TransferModelDtl', 1)
	WITH (

		-- Tran Header
		RunData CHAR(1),TranID INT, DtlID INT, wTranSeq INT,
		/*******************
		wTransferTranType
		FROM | TO | UPDATE | VOID
		********************/
		wTransferTranType VARCHAR(6), 
		/*******************
		wTransferType
		CASH | CHIP | IOU | SPIOU | CAPITAL 
		********************/
		wTransferType VARCHAR(20),
		
		-- Tran Data
		RowID					BIGINT
		,wAgentCodeIn			VARCHAR(14)
		,wType					VARCHAR(10)
		,wCompNo				INT
		,wAmount				NUMERIC(18, 4)
		,wPenalty				NUMERIC(18, 4)
		,wCurrCode				VARCHAR(3)
		,wFxRate				NUMERIC(12, 6)
		,wFxRateToHKD			NUMERIC(12, 6)
		,wRefNo					VARCHAR(20)
		,wRemark				NVARCHAR(1000)
		,wSysRemark				NVARCHAR(1000)
		,wLocationGrp			VARCHAR(15) 
    );
	
	-- Del Not Run TestData
	DELETE FROM #sTransferModelDtl where RunData = 'N';

	-- Update wFxRateToHKD if Null
	UPDATE #sTransferModelDtl SET wFxRateToHKD = wFxRate WHERE ISNULL(wFxRateToHKD,0) = 0
	

	------------------------- Get DTL Data from XML------------------------------
	---------------------------- 由XML 導入資料 ----------------------------------

	SELECT * INTO #sChipTranDtl
    FROM OPENXML (@sDocHandle, 'DataSet/ChipTranDtl', 1)
	WITH (

		-- Tran Header
		DtlID INT,
		/*
		CHIP B (存卡)
		STORE_C		= 存C
		WIN			= 贏錢

		CHIP I (存單)
		STORE_M		= 存M
		STORE_C		= 存C
		*/
		wStoreType VARCHAR(10),
		wIOURefNo VARCHAR(20),
		wTtlAmt NUMERIC(18,4),			-- For Cal 部份還單
		wRefNoOrg VARCHAR(20),			-- For Cal 部份還單
		wCashChip_ToNew NUMERIC(18,4)	-- For Cal 部份還單
    )

	SELECT * INTO #sIOUTranDtl
    FROM OPENXML (@sDocHandle, 'DataSet/IOUTranDtl', 1)
	WITH (

		-- Tran Header
		DtlID INT,
		/*
		R	=	存M還M
		M	=	M還M
		C	=	現碼還M
		W	=	嬴錢回舊M
		S	=	佣金回M
		*/
		wReturnType VARCHAR(10),
		wTranType VARCHAR(5),
		wAgentCodeInRoll VARCHAR(14),
		wCreditDay  INT,
		wPenaltyRate  NUMERIC(18,4),
		wBadDebt	VARCHAR(1),
		wBPlayRefNo	VARCHAR(20),
		wConditionType VARCHAR(10),
		wOrgDate	DATETIME,
		wSettleCurrCode  VARCHAR(3),
		wCheckOutDateTime	DATETIME,
		wFxRateHKD		NUMERIC(18,4),
		wAmountForeign  NUMERIC(18, 4),
		wOperateRefNo	VARCHAR(20),
		wForeignTourNo	VARCHAR(20),
		wForeignRefNo	VARCHAR(20),
		wSite			NVARCHAR(15),
		wBetLocation	NVARCHAR(50),
		wTelbSessionID VARCHAR(50)
    )

	SELECT * INTO #sCapitalTranDtl
    FROM OPENXML (@sDocHandle, 'DataSet/CapitalTranDtl', 1)
	WITH (

		-- Tran Header
		DtlID INT,
		wOperateRefNo VARCHAR(20),
		wOrgDate	DATETIME,
		wBPlayRefNo VARCHAR(20),
		wDayIssueInterest smallint,
		wRate numeric(7,4),
		wIOURefNo VARCHAR(15),
		wIsVoid CHAR(1),
		wIOURid bigint,
		wIOUType VARCHAR(10),
		wForeignTourNo VARCHAR(20),
		wFBPlayRefNo VARCHAR(20),
		wForeignRefNo VARCHAR(20),
		wAmountHKD numeric(18,6),
		wTtlAmt NUMERIC(18,4),
		wMType VARCHAR(10),
		wAmount_ToNew NUMERIC(18,4),
		wTelbSessionID VARCHAR(50)
    )


	--CheckPoint 0
	IF (SELECT COUNT(1) FROM @RunCheckPoint WHERE  CheckPointNum = 0) > 0 BEGIN
		SELECT N'Xml 原資料' AS RecordMark, * FROM #sTransferModel;
		SELECT N'Xml 原資料' AS RecordMark, * FROM #sTransferModelDtl;
		SELECT N'Xml Chip Dtl 原資料' AS RecordMark, * FROM #sChipTranDtl;
		SELECT N'Xml IOU Dtl 原資料' AS RecordMark, * FROM #sIOUTranDtl;
		SELECT N'Xml Capital Dtl 原資料' AS RecordMark, * FROM #sCapitalTranDtl;
	END

	------------------------------------- Fill Back Data ---------------------------------------------
	---------Chip I To Cash ---------如果提部份,需要加入新存單------------------------------------
	IF ((SELECT COUNT(1) FROM #sTransferModelDtl tdd 
							  INNER JOIN #sChipTranDtl ChipDtl ON tdd.DtlID = ChipDtl.DtlID
						 WHERE tdd.wTransferTranType = 'FROM' 
							   AND tdd.wTransferType = 'CHIP' 
							   AND tdd.wType = 'I' 
							   AND tdd.wAmount != ChipDtl.wTtlAmt) > 0)
	BEGIN
		INSERT INTO #sChipTranDtl
			SELECT (SELECT COUNT(1) FROM #sTransferModelDtl) + tdd.DtlID AS DtlID
				,ChipDtl.wStoreType
				,ChipDtl.wIOURefNo
				,ChipDtl.wTtlAmt
				,tdd.wRefNo
				,0 AS wCashChip_ToNew
			FROM #sTransferModelDtl tdd 
				 INNER JOIN #sChipTranDtl ChipDtl ON tdd.DtlID = ChipDtl.DtlID
			WHERE tdd.wTransferTranType = 'FROM'
				  AND tdd.wTransferType = 'CHIP'
				  AND tdd.wType = 'I'
				  AND tdd.wAmount != ChipDtl.wTtlAmt;

		INSERT INTO #sTransferModelDtl
			SELECT wRowNum = (SELECT COUNT(1) FROM #sTransferModelDtl WHERE TranID = tdd.TranID) + tdd.DtlID
				,RunData = 'Y'
				,TranID = tdd.TranID				
				,DtlID = (SELECT COUNT(*) FROM #sTransferModelDtl) + tdd.DtlID				
				,wTranSeq = (SELECT COUNT(*) FROM #sTransferModelDtl WHERE TranID = tdd.TranID) + tdd.DtlID
				,wTransferTranType = 'TO'
				,wTransferType = tdd.wTransferType	
				,RowID = tdd.RowID				
				,wAgentCodeIn = tdd.wAgentCodeIn		
				,wType = tdd.wType				
				,wCompNo = @pCompNo 
				,wAmount = ChipDtl.wTtlAmt - tdd.wAmount
				,Penalty = '0'
				,wCurrCode = tdd.wCurrCode			
				,wFxRate = tdd.wFxRate
				,wFxRateToHKD = tdd.wFxRateToHKD			
				,wRefNo = ''
				,wRemark = tdd.wRemark
				,wSysRemark = tdd.wSysRemark	
				,wLocationGrp = ''		
				,wPairNum = 0	
			FROM #sTransferModelDtl tdd 
				 INNER JOIN #sChipTranDtl ChipDtl ON tdd.DtlID = ChipDtl.DtlID
			WHERE tdd.wTransferTranType = 'FROM'
				  AND tdd.wTransferType = 'CHIP'
				  AND tdd.wType = 'I'
				  AND tdd.wAmount != ChipDtl.wTtlAmt;

		UPDATE ChipDtl SET wCashChip_ToNew = ChipDtl.wTtlAmt - tdd.wAmount 
			FROM #sTransferModelDtl tdd 
				 INNER JOIN #sChipTranDtl ChipDtl ON tdd.DtlID = ChipDtl.DtlID
			WHERE tdd.wTransferTranType = 'FROM'
				AND	tdd.wTransferType = 'CHIP'
				AND tdd.wType = 'I'
				AND tdd.wAmount != ChipDtl.wTtlAmt;

		UPDATE tdd SET wAmount = ChipDtl.wTtlAmt
			FROM #sTransferModelDtl tdd 
				INNER JOIN #sChipTranDtl ChipDtl ON tdd.DtlID = ChipDtl.DtlID
			WHERE tdd.wTransferTranType = 'FROM'
				AND	tdd.wTransferType = 'CHIP'
				AND tdd.wType = 'I'
				AND tdd.wAmount != ChipDtl.wTtlAmt;
	END

	---------Capital To Cash ---------如果提部份,需要加入新存單------------------------------------
	/*
	H : 凍結存款
	F : 凍M存款
	M : 月息單
	S : 股本存款
	C : 海外股本存款
	Y : 食貨存款
	O : 營運存款
	*/

	IF ((SELECT COUNT(1) FROM #sTransferModelDtl tdd 
							  INNER JOIN #sCapitalTranDtl CapDtl ON tdd.DtlID = CapDtl.DtlID
						  WHERE tdd.wTransferTranType = 'FROM'
								AND	tdd.wTransferType = 'CAPITAL'
								AND tdd.wType IN ('H','M')--,'F','S','C','Y','O'
								AND tdd.wAmount != CapDtl.wTtlAmt) > 0)
	BEGIN
		INSERT INTO #sCapitalTranDtl
			SELECT (SELECT COUNT(1) FROM #sTransferModelDtl) + tdd.DtlID AS DtlID
				,CapDtl.wOperateRefNo
				,NULL
				 ,'1'
				,CapDtl.wBPlayRefNo	
				,CapDtl.wDayIssueInterest
				,CapDtl.wRate	
				,CapDtl.wIOURefNo			
				,CapDtl.wIsVoid				
				,CapDtl.wIOURid				
				,CapDtl.wIOUType
				,CapDtl.wForeignTourNo		
				,CapDtl.wFBPlayRefNo
				,CapDtl.wForeignRefNo					
				,CapDtl.wAmountHKD			
				,CapDtl.wTtlAmt
				,CapDtl.wMType	
				,tdd.wRefNo
				,0 AS wAmount_ToNew
				,CapDtl.wTelbSessionID
			FROM #sTransferModelDtl tdd 
				 INNER JOIN #sCapitalTranDtl CapDtl ON tdd.DtlID = CapDtl.DtlID
			WHERE tdd.wTransferTranType = 'FROM'
				AND	tdd.wTransferType = 'CAPITAL'
				AND tdd.wType IN ('H','M')--,'F','S','C','Y','O'
				AND tdd.wAmount != CapDtl.wTtlAmt;


		INSERT INTO #sTransferModelDtl
			SELECT wRowNum = (SELECT COUNT(1) FROM #sTransferModelDtl WHERE TranID = tdd.TranID) + tdd.DtlID
				,RunData = 'Y'
				,TranID = tdd.TranID				
				,DtlID = (SELECT COUNT(*) FROM #sTransferModelDtl) + tdd.DtlID 				
				,wTranSeq = (SELECT COUNT(*) FROM #sTransferModelDtl WHERE TranID = tdd.TranID) + tdd.DtlID 
				,wTransferTranType = 'TO'
				,wTransferType = tdd.wTransferType	
				,RowID = tdd.RowID				
				,wAgentCodeIn = tdd.wAgentCodeIn		
				,wType = tdd.wType				
				,wCompNo = @pCompNo 			
				,wAmount = CapDtl.wTtlAmt - tdd.wAmount
				,wPenalty = '0' 
				,wCurrCode = tdd.wCurrCode			
				,wFxRate = tdd.wFxRate	
				,wFxRateToHKD = tdd.wFxRateToHKD		
				,wRefNo = '' 				
				,wRemark = tdd.wRemark	
				,wSysRemark = tdd.wSysRemark		
				,wLocationGrp = ''	
				,wPairNum = 0	
			FROM #sTransferModelDtl tdd 
				 INNER JOIN #sCapitalTranDtl CapDtl	ON tdd.DtlID = CapDtl.DtlID
			WHERE tdd.wTransferTranType = 'FROM'
				AND	tdd.wTransferType = 'CAPITAL'
				AND tdd.wType IN ('H','M')  --,'F','S','C','Y','O'
				AND tdd.wAmount != CapDtl.wTtlAmt;
	
		UPDATE CapDtl SET wAmount_ToNew = CapDtl.wTtlAmt - tdd.wAmount 
			FROM #sTransferModelDtl tdd 
				 INNER JOIN #sCapitalTranDtl CapDtl	ON tdd.DtlID = CapDtl.DtlID
			WHERE tdd.wTransferTranType = 'FROM'
				AND	tdd.wTransferType = 'CAPITAL'
				AND tdd.wType IN ('H','M') --,'F','S','C','Y','O'
				AND tdd.wAmount != CapDtl.wTtlAmt;

		UPDATE tdd SET wAmount = CapDtl.wTtlAmt
			FROM #sTransferModelDtl tdd 
				INNER JOIN #sCapitalTranDtl CapDtl ON tdd.DtlID = CapDtl.DtlID
			WHERE tdd.wTransferTranType = 'FROM'
				AND	tdd.wTransferType = 'CAPITAL'
				AND tdd.wType IN ('H','M') --,'F','S','C','Y','O'
				AND tdd.wAmount != CapDtl.wTtlAmt;
	END

	---------Cash To Marker ---------現金回M 需要 先存卡 後 提卡回M--------------2015-09-23----------------------
	IF ((SELECT COUNT(1) FROM #sTransferModelDtl tdd WHERE tdd.wTransferTranType = 'FROM' AND tdd.wTransferType = 'CASH') > 0 AND
		(SELECT COUNT(1) FROM #sTransferModelDtl tdd WHERE tdd.wTransferTranType = 'TO' AND tdd.wTransferType IN ('IOU','SPIOU')) > 0 )
	BEGIN
		
		-- Update Cash to Chip and make other Tran
		UPDATE #sTransferModelDtl SET wRowNum = wRowNum + 2, TranID = TranID + 1
		
		UPDATE #sTransferModelDtl SET
		wTransferType = 'CHIP' 
		,wType = 'B' 
		,wCompNo = @pMainCompNo    
		WHERE wTransferType = 'CASH'
				
		UPDATE #sChipTranDtl SET
		wStoreType = 'STORE_C'   
		
		-- Insert To Chip 存卡
		INSERT INTO #sChipTranDtl
			SELECT (SELECT COUNT(1) FROM #sTransferModelDtl) + tdd.DtlID AS DtlID
				,ChipDtl.wStoreType
				,ChipDtl.wIOURefNo
				,ChipDtl.wTtlAmt
				,tdd.wRefNo
				,0 AS wCashChip_ToNew
			FROM #sTransferModelDtl tdd 
				 INNER JOIN #sChipTranDtl ChipDtl ON tdd.DtlID = ChipDtl.DtlID
			WHERE tdd.wTransferTranType = 'FROM'
				  AND tdd.wTransferType = 'CHIP'

		INSERT INTO #sTransferModelDtl
		SELECT wRowNum = 1
			,RunData = 'Y'
			,TranID = 1
			,DtlID = (
				SELECT COUNT(1)
				FROM #sTransferModelDtl
				) + tdd.DtlID
			,tdd.wTranSeq
			,wTransferTranType = 'TO'
			,tdd.wTransferType
			,tdd.RowID
			,tdd.wAgentCodeIn
			,tdd.wType
			,tdd.wCompNo
			,tdd.wAmount
			,tdd.wPenalty
			,tdd.wCurrCode
			,tdd.wFxRate
			,tdd.wFxRateToHKD
			,tdd.wRefNo
			,tdd.wRemark
			,wSysRemark = CONCAT(N'現金回M - ',ag.wAgentCode_Display , N' 存入現金 金額 :', FORMAT(tdd.wAmount / 10000,'#,##0.######'), N' 萬 ', mc.wCName)
			,wLocationGrp = ''
			,tdd.wPairNum
		FROM #sTransferModelDtl tdd
		INNER JOIN mAgent ag ON tdd.wAgentCodeIn = ag.wAgentCodeIn
		INNER JOIN dbo.mCurrency mc ON tdd.wCurrCode = mc.wCurrCode
		WHERE 
			tdd.wTransferTranType = 'FROM'
			AND tdd.wTransferType = 'CHIP'
			
	END

	------------------------------------------- Do XML Checking ----------------------------------------------------
	--XML Check List
	--101. Check From To Update
	--102. Update Only one in one Tran
	--103. Update should have RowID
	--104. DtlID is unique
	--105. Check CompNo 0 Only one record 
	--106. Check wTransferType in list
	--107. Check Void Status
	--108. Check wAgentCodeIn
	--109. Check LocationGrp More than one in One Tran in 'TO' Record
	--110. Check wCurrCode more than one in one Tran in 'TO' Record
	--111. Check wCurrCode missing
	--112. Check FxRate missing
	---------------------------
	
	--1. Check From To 
	--2. Update Only one in one Tran
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 101 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN 'Incorrect XML' ELSE '' END
		FROM 
		(SELECT TranID
			,SUM(wFromCount) AS wFromCount
			,SUM(wToCount) AS wToCount
			,SUM(wUpdateCount) AS wUpdateCount
			,SUM(wVoidCount) AS wVoidCount
		FROM (
			SELECT TranID
				,CASE WHEN wTransferTranType = 'FROM' THEN COUNT(*) ELSE 0 END AS wFromCount
				,CASE WHEN wTransferTranType = 'TO' THEN COUNT(*) ELSE 0 END AS wToCount
				,CASE WHEN wTransferTranType = 'UPDATE' THEN COUNT(*) ELSE 0 END AS wUpdateCount
				,CASE WHEN wTransferTranType = 'VOID' THEN COUNT(*) ELSE 0 END AS wVoidCount
			FROM #sTransferModelDtl
			GROUP BY TranID
				,wTransferTranType
			) CheckTB
		GROUP BY TranID) CheckTB
		WHERE wUpdateCount > 1 
			OR wVoidCount > 1
			OR (wUpdateCount = 1 AND (wFromCount > 0 OR wToCount > 0))
			OR (wVoidCount = 1 AND (wFromCount > 0 OR wToCount > 0))
			OR (wVoidCount > 0 AND wUpdateCount > 0)
			OR (wFromCount = 0 AND wToCount = 0 AND wUpdateCount = 0 AND wVoidCount = 0);
	END

	--3. Update should have refno,RowID
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 103 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN 'Incorrect Update XML - Update should have refno,RowID' ELSE '' END
		FROM #sTransferModelDtl
		WHERE wTransferTranType in ('UPDATE','VOID')
			AND ISNULL(RowID, 0) = 0;
	END

	--4. DtlID is unique
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 1 THEN 104 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 1 THEN 'Incorrect DtlID - DtlID must be unique' ELSE '' END
		FROM #sTransferModelDtl
		GROUP BY DtlID;
	END

	--5. Check CompNo 0 Only one record  
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 1 THEN 105 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 1 THEN 'CompNo 0 more then 1' ELSE '' END
		FROM #sTransferModelDtl
		WHERE wCompNo = 0 
		AND wTransferType = 'FROM'
		GROUP BY TranID, wCompNo, wTransferType;
	END
	
	--6. Check wTransferType in list
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 106 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN 'Incorrect wTransferType - wTransferType Must Be CASH, CHIP, IOU, SPIOU, CAPITAL' ELSE '' END
		FROM #sTransferModelDtl
		WHERE wTransferType NOT IN ('CASH','CHIP','IOU','SPIOU','CAPITAL');
	END
	
	------------------------------------- Fill Back Data ---------------------------------------------
	------------------------------ 因為還單只有RefNo 所以需要找回資料 ----------------------------------
	--IOU (還單)
	UPDATE tdd SET tdd.wAgentCodeIn = eIou.wAgentCodeIn, tdd.wCompNo = eIou.wCompNo
		FROM #sTransferModelDtl tdd 
			 INNER JOIN eIOUTran eIou ON tdd.wRefNo = eIou.wRefNo
		WHERE tdd.wTransferType = 'IOU' 	
			AND eIou.wStatus='O'
			AND eIou.wTranType IN ('CIO','IO','SO','PO')
			AND	tdd.wTransferTranType = 'TO';

	--IOU Dtl (還單)
	UPDATE IOUDtl SET IOUDtl.wTranType = eIou.wTranType 
		FROM #sIOUTranDtl IOUDtl
			 INNER JOIN #sTransferModelDtl tdd ON IOUDtl.DtlID = tdd.DtlId
			 INNER JOIN eIOUTran eIou ON tdd.wRefNo = eIou.wRefNo
		WHERE tdd.wTransferType = 'IOU' 
			AND eIou.wStatus='O'
			AND eIou.wTranType IN ('CIO','IO','SO','PO')
			AND	tdd.wTransferTranType = 'TO';

	--SPIOU (還單)
	UPDATE tdd SET tdd.wAgentCodeIn = eIou.wAgentCodeIn, tdd.wCompNo = eIou.wCompNo
		FROM #sTransferModelDtl tdd 
			 INNER JOIN eSpecialIOUTran eIou ON tdd.wRefNo = eIou.wRefNo
		WHERE tdd.wTransferType = 'SPIOU'
			AND eIou.wStatus='O'
			AND eIou.wTranType IN ('CIO','IO','SO','CWO','TSO')
			AND	tdd.wTransferTranType = 'TO';

	--SPIOU Dtl (還單)
	UPDATE IOUDtl SET IOUDtl.wTranType = eIou.wTranType
		FROM #sIOUTranDtl IOUDtl
			 INNER JOIN #sTransferModelDtl tdd ON IOUDtl.DtlID = tdd.DtlId
			 INNER JOIN eSpecialIOUTran eIou ON tdd.wRefNo = eIou.wRefNo
		WHERE tdd.wTransferType = 'SPIOU' 
			AND eIou.wStatus='O'
			AND eIou.wTranType IN ('CIO','IO','SO','CWO','TSO')
			AND	tdd.wTransferTranType = 'TO';

	--IOU (還單) (VOID | UPDATE)
	UPDATE tdd SET tdd.wAgentCodeIn = eIou.wAgentCodeIn,tdd.wCompNo = eIou.wCompNo, tdd.wRefNo = eIou.wRefNo
		FROM #sTransferModelDtl tdd 
			 INNER JOIN eIOUTran eIou ON tdd.RowID = eIou.RowID
		WHERE tdd.wTransferType = 'IOU' 	
			AND	tdd.wTransferTranType IN ('UPDATE','VOID');

	--SPIOU (還單) (VOID | UPDATE)
	UPDATE tdd SET tdd.wAgentCodeIn = eIou.wAgentCodeIn,tdd.wCompNo = eIou.wCompNo,tdd.wRefNo = eIou.wRefNo
		FROM #sTransferModelDtl tdd 
			 INNER JOIN eSpecialIOUTran eIou ON tdd.RowID = eIou.RowID
		WHERE tdd.wTransferType = 'SPIOU'
			AND	tdd.wTransferTranType IN ('UPDATE','VOID');

	---------------------------------------------------------------------------------------------------------------------------

	--7. Check Void Status
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 107 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN 'IOU Is Void' ELSE '' END
		FROM #sTransferModelDtl tdd 
			 INNER JOIN eIOUTran eIou ON tdd.RowID = eIou.RowID
		WHERE tdd.wTransferType = 'IOU' AND tdd.wTransferTranType IN ('UPDATE','VOID','TO') AND eIou.wIsVoid = 'Y';
	END

	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 107 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN 'IOU Is Void' ELSE '' END
		FROM #sTransferModelDtl tdd 
			 INNER JOIN eSpecialIOUTran eIou ON tdd.RowID = eIou.RowID
		WHERE tdd.wTransferType = 'SPIOU' AND tdd.wTransferTranType IN ('UPDATE','VOID','TO') AND eIou.wIsVoid = 'Y';
	END
  
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 107 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN 'Capital Is Void' ELSE '' END
		FROM #sTransferModelDtl tdd 
			 INNER JOIN dbo.eCapitalTran eCapital ON tdd.RowID = eCapital.RowID
		WHERE tdd.wTransferType = 'CAPITAL' AND tdd.wType IN ('H','M') AND tdd.wTransferTranType IN ('UPDATE','VOID','FROM') AND eCapital.wIsVoid = 'Y';
	END  


	--CheckPoint 0
	IF (SELECT COUNT(*) FROM @RunCheckPoint WHERE  CheckPointNum = 0) > 0 BEGIN
		SELECT N'填回後資料' AS RecordMark, * FROM #sTransferModelDtl;
		SELECT N'IOU Dtl 填回後資料' AS RecordMark, * FROM #sIOUTranDtl;
	END

	-----------------------------------------------------------------------------------------------------
	-- 用提卡/轉帳還海外M本金、營運M本金，需自動轉入海1及太股3388/營運卡
	/*
	select * from mSysTable where wItemCode = 'IOU_Y_CHIPB01'	 -- 營運本金卡CodeIn, 營運卡 (CheckoutDate=null or >= 20140301)
	select * from mSysTable where wItemCode = 'IOU_Y_CHIPB02'	 -- 營運本金卡CodeIn, 太股3388 (CheckoutDate between 20131201 And 20140228)
	select * from mSysTable where wItemCode = 'IOU_Y_CHIPB03'	 -- 營運本金卡CodeIn, 華1 (CheckoutDate< 20131201)
	select * from mSysTable where wItemCode = 'IOU_F_CHIPB'		 -- 海外本金卡CodeIn, 海1
	*/

	IF (SELECT COUNT(*) FROM #sTransferModelDtl WHERE wTransferType = 'SPIOU' AND wType IN ('Y','F') AND wTransferTranType = 'TO') > 0 BEGIN
		
		INSERT INTO #sChipTranDtl
			SELECT (SELECT COUNT(1) FROM #sTransferModelDtl) + tdd.DtlID AS DtlID
				,(SELECT wStoreType FROM #sChipTranDtl GROUP BY wStoreType) AS wStoreType
				,NULL AS wIOURefNo
				,'0' AS wTtlAmt
				,NULL AS wTtlAmt
				,0 AS wCashChip_ToNew		
			FROM #sTransferModelDtl tdd 
			WHERE tdd.wTransferTranType = 'TO'
				AND	tdd.wTransferType = 'SPIOU'
				AND tdd.wType IN ('Y','F');
		

		INSERT INTO #sTransferModelDtl
		SELECT wRowNum = (SELECT COUNT(1) FROM #sTransferModelDtl WHERE TranID = tdd.TranID) + tdd.DtlID
			,RunData = 'Y'
			,TranID = tdd.TranID				
			,DtlID = (SELECT COUNT(*) FROM #sTransferModelDtl) + tdd.DtlID 				
			,wTranSeq = (SELECT COUNT(*) FROM #sTransferModelDtl WHERE TranID = tdd.TranID) + tdd.DtlID
			,wTransferTranType = 'TO' 
			,wTransferType = 'CHIP'
			,RowID = tdd.RowID				
		
			,wAgentCodeIn =
			CASE WHEN tdd.wType = 'F' THEN (SELECT wValue FROM mSysTable WHERE wItemCode = 'IOU_F_CHIPB')
				  WHEN tdd.wType = 'Y' AND ISNULL(eSPIOU.wCheckOutDateTime,GETDATE()) >= '2014-03-01' THEN (SELECT wValue FROM mSysTable WHERE wItemCode = 'IOU_Y_CHIPB01')
				  WHEN tdd.wType = 'Y' AND ISNULL(eSPIOU.wCheckOutDateTime,GETDATE()) >= '2013-12-01' AND ISNULL(eSPIOU.wCheckOutDateTime,GETDATE()) <= '2014-02-28' THEN (SELECT wValue FROM mSysTable WHERE wItemCode = 'IOU_Y_CHIPB02')
				  ELSE (SELECT wValue FROM mSysTable WHERE wItemCode = 'IOU_Y_CHIPB03')
			 END 		 
	
			,wType = 'B' 				
			,wCompNo = @pCompNo 			
			,wAmount = tdd.wAmount 
			,Penalty = '0' 
			,wCurrCode = tdd.wCurrCode			
			,wFxRate = tdd.wFxRate	
			,wFxRateToHKD = tdd.wFxRateToHKD		
			,wRefNo = ''				
			,wRemark = tdd.wRemark		
			,wSysRemark = tdd.wSysRemark		
			,wLocationGrp = ''
			,wPairNum = 0  	
		FROM #sTransferModelDtl tdd 
			LEFT JOIN eSpecialIOUTran eSPIOU ON tdd.wRefNo = eSPIOU.wRefNo AND eSPIOU.wStatus='O' AND eSPIOU.wTranType IN ('CIO','IO','SO','CWO','TSO')
		WHERE tdd.wTransferTranType = 'TO'
			AND	tdd.wTransferType = 'SPIOU'
			AND tdd.wType IN ('Y','F');

		-- for balance
		INSERT INTO #sTransferModelDtl
		SELECT wRowNum = (SELECT COUNT(1) FROM #sTransferModelDtl WHERE TranID = tdd.TranID) + tdd.DtlID
			,RunData = 'Y'
			,TranID = tdd.TranID				
			,DtlID = (SELECT COUNT(*) FROM #sTransferModelDtl) + tdd.DtlID  				
			,wTranSeq = (SELECT COUNT(*) FROM #sTransferModelDtl WHERE TranID = tdd.TranID) + tdd.DtlID 
			,wTransferTranType = 'FROM' 
			,wTransferType = 'CASH'
			,RowID = tdd.RowID				
			,wAgentCodeIn = tdd.wAgentCodeIn		
			,wType = '' 				
			,wCompNo = @pCompNo 			
			,wAmount = tdd.wAmount 
			,Penalty = '0' 
			,wCurrCode = tdd.wCurrCode			
			,wFxRate = tdd.wFxRate
			,wFxRateToHKD = tdd.wFxRateToHKD			
			,wRefNo = ''				
			,wRemark = tdd.wRemark		
			,wSysRemark = tdd.wSysRemark	
			,wLocationGrp = ''	
			,wPairNum = 0  		
		FROM #sTransferModelDtl tdd 
		WHERE tdd.wTransferTranType = 'TO'
			AND	tdd.wTransferType = 'SPIOU'
			AND tdd.wType IN ('Y','F');		
	END

	--CheckPoint 8
	IF (SELECT COUNT(*) FROM @RunCheckPoint WHERE  CheckPointNum = 8) > 0 BEGIN
		SELECT N'海外營運回M 補回自動轉入' AS RecordMark, * FROM #sTransferModelDtl;
		SELECT N'海外營運回M 補回自動轉入' AS RecordMark, * FROM #sChipTranDtl;
	END

	-----------------------------------------------------------------------------------------------------
	--8. Check wAgentCodeIn
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 108 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN 'Incorrect Data - Missing wAgentCodeIn' ELSE '' END
		FROM #sTransferModelDtl
		WHERE ISNULL(wAgentCodeIn,'') = '';
	END


	--2015-09-24
	------------------------------------Update Location Grp----------------------------------------------

	UPDATE tdd SET wLocationGrp = mc.wLocationGrp FROM #sTransferModelDtl tdd INNER JOIN dbo.mCompany mc ON tdd.wCompNo = mc.wCompNo WHERE tdd.wCompNo > 0								

	--9. Check LocationGrp more than one in one Tran in 'TO' Record
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 1 THEN 109 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 1 THEN 'Incorrect Data - More than one LocationGrp In one Tran in TO Record' ELSE '' END
		FROM (SELECT DISTINCT wLocationGrp FROM #sTransferModelDtl
		WHERE wTransferTranType = 'TO') ttd

	END
  
  	--10. Check wCurrCode more than one in one Tran in 'TO' Record
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 1 THEN 110 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 1 THEN 'Incorrect Data - More than one CurrCode In one Tran in TO Record' ELSE '' END
		FROM (SELECT DISTINCT wCurrCode FROM #sTransferModelDtl
		WHERE wTransferTranType = 'TO') ttd
	END  

	--11. Check wCurrCode missing
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 111 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN 'Incorrect Data - CurrCode Missing' ELSE '' END
		FROM #sTransferModelDtl WHERE wCurrCode IS NULL
	END  

	--11. Check wFxRate missing
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 111 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN 'Incorrect Data - Rate Missing' ELSE '' END
		FROM #sTransferModelDtl WHERE ISNULL(wFxRate,0) = 0 OR ISNULL(wFxRateToHKD,0) = 0
	END  

	------------------------- Fill CompNo with From Record when compno is 0------------------------------
	----------------------- 提卡轉帳等可以入COMPNO 0 會自動查找由邊間COMPNO 提款 ---------------------------
	--***********************				只可能係CHIP					   ******************************
	--***********************			先轉到LOCAL 再轉走				   ******************************
	--暫時只會搵相同LoactionGrp, 介面只會顯示同現場一樣LocationGrp 既借貸單
	-----------------------------------------------------------------------------------------------------
	--Create Auto Find Table
	--Find Seq
	--1. Transfer TO CompNo
	--2. Largest store 
	IF @pErrCode = 0 BEGIN

		--檢查COMPNO 為零 ** 每條TRAN 理論上最多得一條
		SELECT IDENTITY(INT) AS TmpID,tdd1.TranID,tdd1.DtlID,tdd1.wAgentCodeIn,tdd1.wCurrCode,tdd1.wAmount,tdd2.wLocationGrp
		INTO #AutoFindCompNoTable 
			FROM #sTransferModelDtl tdd1 
			INNER JOIN 
			(SELECT TranID,wLocationGrp FROM #sTransferModelDtl WHERE wTransferTranType = 'TO' GROUP BY TranID,wLocationGrp) tdd2 ON tdd1.TranID = tdd2.TranID
			WHERE wCompNo = 0 AND wTransferTranType = 'FROM' AND wTransferType = 'CHIP';
		
		--CheckPoint 1 
		IF (SELECT COUNT(*) FROM @RunCheckPoint WHERE  CheckPointNum = 1) > 0 BEGIN
			SELECT N'公司為零 記錄' AS RecordMark, * FROM #AutoFindCompNoTable;
		END

		DECLARE @sAutoFindCompNoLoopCount INT = (SELECT COUNT(*) FROM #AutoFindCompNoTable);

		IF @sAutoFindCompNoLoopCount > 0 BEGIN			
			SET @sLoopStart = 1;

			WHILE (@sLoopStart <= @sAutoFindCompNoLoopCount)
			BEGIN				
				--先搵MainCompNo
				DECLARE @sTmpwCompNo INT = @pCompNo;
			
				-- 一定先轉比 現場
				UPDATE tdd SET tdd.wCompNo = @sTmpwCompNo,tdd.wTranSeq = 1000
					FROM #sTransferModelDtl tdd
						 INNER JOIN #AutoFindCompNoTable at ON at.TmpID = @sLoopStart AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID;

				-- 如果 現場 唔夠錢先搵
				IF((SELECT CASE WHEN ISNULL(ab.wStoreCashChip,0) >= at.wAmount THEN 'Y' ELSE 'N' END 
						FROM mAgentBal ab
							 RIGHT JOIN #AutoFindCompNoTable at ON at.TmpID = @sLoopStart 
																   AND ab.wCompNo = @sTmpwCompNo 
																   AND ab.wAgentCodeIn = at.wAgentCodeIn 
																   AND ab.wCurrCode = at.wCurrCode) = 'N')
				BEGIN
					DECLARE 
					@sTmpCompAmt NUMERIC(18,4) = 0,				--各公司結餘
					@sTTLTmpCompAmt NUMERIC(18,4) = 0 ,			--還要提取結餘
					@sTmpSeq INT = 1,							--Seq	
									
					--提取地區
					@sTmpLoctionGrp VARCHAR(15)	= (SELECT wLocationGrp FROM #AutoFindCompNoTable at WHERE at.TmpID = @sLoopStart)				

					DECLARE
					@sTmpExcludeComp TABLE (wCompNo INT)		--排除公司名單

					SELECT 
					@sTmpCompAmt = ISNULL(ab.wStoreCashChip,0)
					FROM mAgentBal ab
							INNER JOIN  #AutoFindCompNoTable at ON at.TmpID = @sLoopStart 
																AND ab.wCompNo = @sTmpwCompNo 
																AND ab.wAgentCodeIn = at.wAgentCodeIn 
																AND ab.wCurrCode = at.wCurrCode;
					
					IF(@sTmpCompAmt > 0)
					BEGIN
						UPDATE #AutoFindCompNoTable SET wAmount = wAmount - @sTmpCompAmt WHERE TmpID = @sLoopStart;
					END

					-- 現場唔洗再CHECK
					INSERT INTO @sTmpExcludeComp VALUES (@sTmpwCompNo);

					SET @sAgentLineGrp = (SELECT wLineGrp FROM mAgent WHERE wAgentCodeIn = (SELECT TOP 1 wAgentCodeIn FROM #AutoFindCompNoTable WHERE TmpID = @sLoopStart ));

					-- 沒有權限唔洗CHECK
					INSERT INTO @sTmpExcludeComp
						SELECT wCompNo FROM
							(SELECT	wCompNo, clg.wLineGrp, clg.wCounterExcludeLineGrp,
								wHasRight = CASE 
    											-- CASE 1  太陽城情況, 
        										--	1, 因部份內容存卡wLineGrp = '', 但內容存卡太陽城有full access
        										--	2, Agent的線頭於該場有櫃檯, 無權限
        										-- CASE 2  外線情況
        										--  1, Agent Line Grp一定要用User一樣,
												--	2, 讓場地要有外櫃counter
        										WHEN @sUserLineGrp = '' AND (@sAgentLineGrp != '' AND ',' + clg.wCounterExcludeLineGrp + ',' LIKE '%,' + @sAgentLineGrp + ',%') THEN 'N' 
												WHEN @sUserLineGrp != '' AND @sUserLineGrp = @sAgentLineGrp AND ',' + clg.wCounterExcludeLineGrp + ',' NOT LIKE '%,' + @sUserLineGrp + ',%' THEN 'N'
												ELSE 'Y' 
            								END
							FROM mCompanyLineGrp clg
							WHERE clg.wHaveCounter = 1
						 		AND	clg.wExpireYearMth = ''
								AND	wLineGrp = '') AS HasRight
						WHERE wHasRight = 'N';
											
					-- 唔同LocationGrp 唔洗Check
					INSERT INTO @sTmpExcludeComp
						SELECT wCompNo FROM dbo.mCompany WHERE wLocationGrp != @sTmpLoctionGrp
					

					-- Loop Check
					-- @sTTLTmpCompAmt 不足額
					SELECT @sTTLTmpCompAmt = wAmount FROM #AutoFindCompNoTable WHERE TmpID = @sLoopStart;

					WHILE (@sTTLTmpCompAmt > 0)
					BEGIN
						-- Check Comp enough credit---------------------------
						SELECT Top 1 @sTmpwCompNo = wCompNo, @sTmpCompAmt = ISNULL(ab.wStoreCashChip,0) 
							FROM mAgentBal ab
								 INNER JOIN  #AutoFindCompNoTable at ON at.TmpID = @sLoopStart 
																		AND ab.wAgentCodeIn = at.wAgentCodeIn 
																		AND ab.wCurrCode = at.wCurrCode 
																		AND ab.wCompNo NOT IN (SELECT * FROM @sTmpExcludeComp)
							ORDER BY ISNULL(ab.wStoreCashChip,0) DESC;
																		
						IF (@sTmpCompAmt > 0)
						BEGIN
							INSERT INTO #sTransferModelDtl
								SELECT wRowNum = 10000 + @sTmpwCompNo
									,RunData = 'Y'
									,TranID = tdd.TranID				
									,DtlID = tdd.DtlID				
									,wTranSeq = @sTmpSeq
									,wTransferTranType = tdd.wTransferTranType	
									,wTransferType = tdd.wTransferType	
									,RowID = tdd.RowID				
									,wAgentCodeIn = tdd.wAgentCodeIn		
									,wType = tdd.wType				
									,wCompNo = @sTmpwCompNo			
									,wAmount = CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END
									,wPenalty = 0
									,wCurrCode = tdd.wCurrCode			
									,wFxRate = tdd.wFxRate	
									,wFxRateToHKD = tdd.wFxRateToHKD		
									,wRefNo = tdd.wRefNo				
									,wRemark = tdd.wRemark		
									,wSysRemark = tdd.wSysRemark	
									,wLocationGrp = ''
									,wPairNum = 10000 + @sTmpwCompNo
								FROM #sTransferModelDtl tdd
									 INNER JOIN  #AutoFindCompNoTable at ON at.TmpID = @sLoopStart AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID;

							INSERT INTO #sTransferModelDtl
								SELECT wRowNum = 20000 + @sTmpwCompNo 
									,RunData = 'Y'
									,TranID = tdd.TranID				
									,DtlID = tdd.DtlID				
									,wTranSeq = @sTmpSeq + 1
									,wTransferTranType = 'TO'	
									,wTransferType = tdd.wTransferType	
									,RowID = tdd.RowID				
									,wAgentCodeIn = tdd.wAgentCodeIn		
									,wType = tdd.wType				
									,wCompNo = @pCompNo			
									,wAmount = CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END
									,wPenalty = 0
									,wCurrCode = tdd.wCurrCode			
									,wFxRate = tdd.wFxRate		
									,wFxRateToHKD = tdd.wFxRateToHKD	
									,wRefNo = tdd.wRefNo				
									,wRemark = tdd.wRemark		
									,wSysRemark = tdd.wSysRemark	
									,wLocationGrp = ''
									,wPairNum = 10000 + @sTmpwCompNo
								FROM #sTransferModelDtl tdd
									 INNER JOIN  #AutoFindCompNoTable at ON at.TmpID = @sLoopStart AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID AND tdd.wCompNo = @pCompNo;

							-- Update ExcludeComp List
							INSERT INTO @sTmpExcludeComp VALUES (@sTmpwCompNo);
							--Update TTL Amt
							SET @sTTLTmpCompAmt = CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN 0 ELSE @sTTLTmpCompAmt - @sTmpCompAmt END;

							SET @sTmpSeq = @sTmpSeq + 2;
						END
						ELSE
						BEGIN
							--Check In Comp no enough credit then check Negative Amt-------------------------------------------
							DECLARE @sTmpStoreNegativeAmt NUMERIC = 0;
							
							-- Only HKD
							SELECT @sTmpStoreNegativeAmt = SUM(ISNULL(ab.wStoreCashChip,0)) - ISNULL(wStoreNegativeAmt,0)  
								FROM mAgent ag
									 INNER JOIN  #AutoFindCompNoTable at ON at.TmpID = @sLoopStart AND ag.wAgentCodeIn = at.wAgentCodeIn AND at.wCurrCode = 'HKD' AND ag.wStoreNegative = 'Y'
									 LEFt JOIN mAgentBal ab ON ag.wAgentCodeIn = ab.wAgentCodeIn AND ab.wCurrCode = 'HKD'
								GROUP BY ag.wStoreNegativeAmt;
								
							--Check NegativeAmt
							IF(@sTmpStoreNegativeAmt < @sTTLTmpCompAmt)
							BEGIN
								--END LOOP
								--Not enough Credit

								SET @pErrCode = 301;
								SET @pErrMsg = 'Not enough Credit To Transfer';
							END

							SET @sTTLTmpCompAmt = 0;
						END
					END
				END

				--Recal Seq			
				UPDATE tdd SET tdd.wTranSeq = t2.SortOrder 
					FROM #sTransferModelDtl tdd
						 INNER JOIN
							(SELECT ROW_NUMBER() OVER (PARTITION BY tdd.TRANID ORDER BY tdd.TRANID,tdd.DtlID,tdd.wTranSeq) AS SortOrder, 
								tdd.* 
							 FROM  #sTransferModelDtl tdd
							      INNER JOIN  #AutoFindCompNoTable at ON at.TmpID = @sLoopStart AND tdd.TranID = at.TranID
							) t2 ON tdd.wRowNum = t2.wRowNum;

				SET @sLoopStart = @sLoopStart + 1;
			END
		END
		
	END

	
	--CheckPoint 2
	IF (SELECT COUNT(*) FROM @RunCheckPoint WHERE  CheckPointNum = 2) > 0 BEGIN
		SELECT N'計算公司零後 交易數據' AS RecordMark, * FROM #sTransferModelDtl ORDER BY TRANID,DtlID,wTranSeq;
	END

	------------------------- Fill CompNo Not Equal to Main CompNo------------------------------
	IF @pErrCode = 0 BEGIN

		/*
			--檢查COMPNO 不等於現場
			--會先加入內部交易數據,wPairNum 會相等 10000 + COMPNO
			--之後再加入或修改現場COMPNO 記錄作為提取記錄(如沒有則只會作內部記錄)

		*/
		SELECT IDENTITY(INT) AS TmpID,tddFm.TranID,tddFm.DtlID,tddFm.wAgentCodeIn
		,tddFm.wCurrCode,tddFm.wLocationGrp,tddFm.wAmount,tddFm.wFxRate, tddFm.wFxRateToHKD
		,tddTo.wCurrCode AS wToCurrCode, tddTo.wLocationGrp AS wToLocationGrp,tddTo.wFxRate AS wToFxRate,tddTo.wFxRateToHKD AS wToFxRateToHKD
		
		INTO #NoEqualCompNoTable 
			FROM #sTransferModelDtl tddFm 
			INNER JOIN 
				(SELECT TranID,wLocationGrp,wCurrCode,wFxRate,wFxRateToHKD FROM #sTransferModelDtl WHERE wTransferTranType = 'TO' GROUP BY TranID,wLocationGrp,wCurrCode,wFxRate,wFxRateToHKD) tddTo
			ON tddFm.TranID = tddTo.TranID  
			WHERE wCompNo != @pCompNo 
			AND wTransferTranType = 'FROM' 
			AND wTransferType in ('CHIP','CAPITAL') 
			AND wPairNum = 0;

		--CheckPoint 3
		IF (SELECT COUNT(*) FROM @RunCheckPoint WHERE  CheckPointNum = 3) > 0 BEGIN
			SELECT N'公司不等於現場 記錄' as RecordMark, * FROM #NoEqualCompNoTable;
		END

		IF (SELECT COUNT(*) FROM #NoEqualCompNoTable) > 0 BEGIN
			SET @sLoopStart = 1;
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #NoEqualCompNoTable))
			BEGIN
					
				-- 增加一條現場 TO Record, 作用為之後計算內部轉帳
				UPDATE tdd SET tdd.wPairNum = 10000 + tdd.wCompNo
					FROM  #sTransferModelDtl tdd
						  INNER JOIN  #NoEqualCompNoTable at ON at.TmpID = @sLoopStart AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID;

				INSERT INTO #sTransferModelDtl
					SELECT wRowNum = 20000 + tdd.wCompNo
						,RunData = 'Y'
						,TranID = tdd.TranID				
						,DtlID = tdd.DtlID				
						,wTranSeq = 1 + tdd.wTranSeq
						,wTransferTranType = 'TO'	
						,wTransferType = tdd.wTransferType	
						,RowID = tdd.RowID				
						,wAgentCodeIn = tdd.wAgentCodeIn		
						,wType = tdd.wType				
						,wCompNo = @pCompNo			
						,wAmount = at.wAmount * at.wFxRate
						,wPenalty = 0
						,wCurrCode = at.wToCurrCode			
						,wFxRate = at.wToFxRate		
						,wFxRateToHKD = at.wToFxRateToHKD	
						,wRefNo = tdd.wRefNo				
						,wRemark = tdd.wRemark	
						,wSysRemark = tdd.wSysRemark		
						,wLocationGrp = wToLocationGrp
						,wPairNum = 10000 + tdd.wCompNo
					FROM #sTransferModelDtl tdd
						 INNER JOIN  #NoEqualCompNoTable at ON at.TmpID = @sLoopStart AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID;

				--Recal Seq			
				UPDATE tdd SET tdd.wTranSeq = t2.SortOrder 
					FROM #sTransferModelDtl tdd
						INNER JOIN (SELECT ROW_NUMBER() OVER (PARTITION BY tdd.TRANID ORDER BY tdd.TRANID,tdd.DtlID,tdd.wTranSeq) AS SortOrder, 
										tdd.* 
										FROM  #sTransferModelDtl tdd
											  INNER JOIN  #NoEqualCompNoTable at ON at.TmpID = @sLoopStart AND tdd.TranID = at.TranID 
									) t2 ON tdd.wRowNum = t2.wRowNum;

				SET @sLoopStart = @sLoopStart + 1;
			END

			SET @sLoopStart = 1;

			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM(SELECT TranID FROM #sTransferModelDtl GROUP BY TranID) AS tbl))
			BEGIN

				--增加 或 加大 現場提款額 記錄, 模擬 現場 提錢
				IF (SELECT COUNT(1) 
						FROM #sTransferModelDtl tdd
						WHERE tdd.TranID = @sLoopStart
							AND tdd.wTransferTranType = 'FROM' 
							AND tdd.wTransferType = 'CHIP'
							AND tdd.wPairNum = 0
							AND wCompNo = @pCompNo) = 0
				BEGIN
					INSERT INTO #sTransferModelDtl
						SELECT wRowNum = 1000 
							,RunData = 'Y'
							,TranID = tdd.TranID				
							,DtlID = (SELECT TOP 1 DtlID FROM #sTransferModelDtl WHERE wPairNum != 0 AND wTransferTranType = 'FROM' AND TranID = @sLoopStart ORDER BY DtlID desc )
							,wTranSeq = 1000 
							,wTransferTranType = 'FROM'	
							,wTransferType = tdd.wTransferType	
							,RowID = tdd.RowID				
							,wAgentCodeIn = tdd.wAgentCodeIn		
							,wType = tdd.wType				
							,wCompNo = @pCompNo			
							,wAmount = --at.wToAmount
							(SELECT SUM(tdd.wAmount) FROM #sTransferModelDtl tdd
								INNER JOIN  #NoEqualCompNoTable at 
								ON at.TmpID = @sLoopStart 
								AND tdd.TranID = at.TranID
								AND tdd.wTransferTranType = 'FROM' 
								AND tdd.wTransferType = 'CHIP') * at.wFxRate
							,wPenalty = 0
							,wCurrCode = at.wToCurrCode			
							,wFxRate = at.wToFxRate
							,wFxRateToHKD = at.wToFxRateToHKD			
							,wRefNo = tdd.wRefNo				
							,wRemark = tdd.wRemark	
							,wSysRemark = tdd.wSysRemark		
							,wLocationGrp = wToLocationGrp		
							,wPairNum = 0
						FROM #sTransferModelDtl tdd
							INNER JOIN  #NoEqualCompNoTable at ON at.TmpID = @sLoopStart AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID AND tdd.wTranSeq = 1;

				END
				ELSE
				BEGIN
					UPDATE tdd Set tdd.wAmount = (SELECT SUM(tdd.wAmount) 
													FROM #sTransferModelDtl tdd
														INNER JOIN  #NoEqualCompNoTable at ON at.TmpID = @sLoopStart 
																							  AND tdd.TranID = at.TranID	
																							  AND tdd.wTransferTranType = 'FROM' 
																							  AND tdd.wTransferType = 'CHIP')
						,tdd.DtlID = (SELECT TOP 1 DtlID FROM #sTransferModelDtl WHERE wPairNum != 0 AND wTransferTranType = 'FROM' AND TranID = @sLoopStart ORDER BY DtlID desc )
						,tdd.wTranSeq = 1000
					FROM  #sTransferModelDtl tdd
					WHERE tdd.TranID = @sLoopStart
						AND tdd.wCompNo = @pCompNo
						AND tdd.wTransferTranType = 'FROM' 
						AND tdd.wTransferType = 'CHIP';
				END

				--Recal Seq
			
				UPDATE tdd SET tdd.wTranSeq = t2.SortOrder 
					FROM #sTransferModelDtl tdd
						 INNER JOIN	(SELECT ROW_NUMBER() OVER (PARTITION BY tdd.TRANID ORDER BY tdd.TRANID,tdd.DtlID,tdd.wTranSeq) AS SortOrder, 
											tdd.* 
										FROM  #sTransferModelDtl tdd
										WHERE tdd.TranID = @sLoopStart 
									) t2 ON tdd.wRowNum = t2.wRowNum;

				SET @sLoopStart = @sLoopStart + 1;
			END
		END
	END	

	----Update Cash to Local
	UPDATE tdd SET tdd.wCompNo = @pCompNo
		FROM #sTransferModelDtl tdd 
		WHERE tdd.wTransferTranType = 'FROM' 
			AND tdd.wTransferType = 'CASH';

	--CheckPoint 4
	IF (SELECT COUNT(*) FROM @RunCheckPoint WHERE  CheckPointNum = 4) > 0 BEGIN
		SELECT N'計算公司不等於現場後 交易數據' AS RecordMark, * FROM #sTransferModelDtl ORDER BY TRANID,DtlID,wTranSeq;
	END

	------------------------------------------- Do Checking --------------------------------------------------------
	--Data Check List --
	--1. Check Amount Balance 
	--2. Check Enough Credit
	--3. Check Comp Has Right
	--4. Check IOU Return more than settle.
	---------------------------
	
	--1. Check Amount Balance 
	IF @pErrCode = 0 BEGIN

		DECLARE @sCheckBal INT = 0;
	
		SELECT @sCheckBal = COUNT(1) 
			FROM (SELECT Fmdata.TranID, Fmdata.wAmount, SUM(ToData.wAmount * ToData.wFxRate + ToData.wPenalty * ToData.wFxRate) AS wToAmount 
					FROM (SELECT TranID, SUM(wAmount * wFxRate + wPenalty * wFxRate) AS wAmount 
							FROM #sTransferModelDtl 
							WHERE wTransferTranType = 'FROM'
							GROUP BY TranID ) AS Fmdata 
						INNER JOIN #sTransferModelDtl AS ToData ON Fmdata.TranID = ToData.TranID AND ToData.wTransferTranType = 'TO'
					GROUP by Fmdata.TranID,Fmdata.wAmount) AS BalData
		WHERE BalData.wAmount != BalData.wToAmount;
		
		IF (@sCheckBal > 0)
		BEGIN
			SET @pErrCode = 401;
			SET @pErrMsg = 'Incorrect Balance';
		END
	END
	-----------------------------------------------------------
	--2. Check Enough Credit
	-- 存款 - 凍結 - 取款 不能 < 0

	-- Review 2015-10-06
	/*
		提取款 及 總存款
		各貨幣以 日RATE 化HKD 作對比
		可負數為HKD
	*/

	IF @pErrCode = 0 BEGIN
		DECLARE @sCheckCredit INT = 0;
		DECLARE @sCheckCreditInfo nvarchar(200) = '';

		--SELECT @sCheckCredit = COUNT(1)
		--	FROM (
		--		SELECT Dtl.wAgentCodeIn,Dtl.wCurrCode,SUM(ISNULL(ab.wStoreCashChip,0) - ISNULL(ab.wHoldChipAmt,0))
		--			- CASE WHEN ag.wStoreNegative = 'Y' AND Dtl.wCurrCode = 'HKD' THEN ISNULL(ag.wStoreNegativeAmt,0) ELSE 0 END - Dtl.wAmount AS wTotSetAmt_Cash 
		--		FROM mAgentBal ab
		--			RIGHT JOIN (
		--				SELECT wAgentCodeIn
		--					,wCurrCode
		--					,SUM(wAmount) AS wAmount
		--				FROM #sTransferModelDtl
		--				WHERE wTransferTranType = 'FROM'
		--					AND wTransferType IN ('CHIP')
		--					AND wType = 'B'
		--					AND wPairNum = 0 
		--				GROUP BY wAgentCodeIn,wCurrCode
		--				) Dtl ON ab.wAgentCodeIn = Dtl.wAgentCodeIn	AND ab.wCurrCode = Dtl.wCurrCode
		--			INNER JOIN mAgent ag ON ag.wAgentCodeIn = Dtl.wAgentCodeIn
		--		GROUP BY Dtl.wAgentCodeIn,Dtl.wCurrCode,ag.wStoreNegative,ag.wStoreNegativeAmt,Dtl.wAmount
		--		) AS checking
		--	WHERE wTotSetAmt_Cash < 0;


		WITH cteDayRate AS (
			SELECT wCurr AS wCurrCode
				,wToCurr AS wToCurrCode
				,wFxRate
			FROM dbo.fnGetCurrListByDate('', 'HKD', dbo.fnUTC8Now())
		),cteAgentBalSum AS (
			SELECT ab.wAgentCodeIn
			,ab.wCurrCode
			,SUM(ISNULL(ab.wStoreCashChip,0) - ISNULL(ab.wHoldChipAmt,0)) AS wBalAmount
			FROM dbo.mAgentBal ab
			RIGHT JOIN (
				SELECT wAgentCodeIn
					,wCurrCode
				FROM #sTransferModelDtl
				WHERE wTransferTranType = 'FROM'
					AND wTransferType IN ('CHIP')
					AND wType = 'B'
					AND wPairNum = 0
				GROUP BY wAgentCodeIn
					,wCurrCode
			) Dtl ON ab.wAgentCodeIn = Dtl.wAgentCodeIn	AND ab.wCurrCode = Dtl.wCurrCode
			GROUP BY ab.wAgentCodeIn,ab.wCurrCode
		), cteAgentBalSum_HKD AS (
			SELECT ab.wAgentCodeIn
			, SUM(ab.wBalAmount * dr.wFxRate) AS wBalAmountHKD
			FROM cteAgentBalSum ab 
			INNER JOIN cteDayRate dr
			ON ab.wCurrCode = dr.wCurrCode
			GROUP BY ab.wAgentCodeIn 
		), cteTransferSum_HKD AS (
			SELECT wAgentCodeIn				
				,SUM(wAmount * dr.wFxRate) AS wAmountHKD
			FROM #sTransferModelDtl tmd
			INNER JOIN cteDayRate dr
			ON tmd.wCurrCode = dr.wCurrCode
			WHERE wTransferTranType = 'FROM'
				AND wTransferType IN ('CHIP')
				AND wType = 'B'
				AND wPairNum = 0
			GROUP BY wAgentCodeIn				
		)
		
				
		SELECT @sCheckCredit = COUNT(*), @sCheckCreditInfo = MAX(wCheckCreditInfo)
		FROM (
			SELECT ts.wAgentCodeIn
				,ISNULL(cteabs.wBalAmountHKD,0) 
				- ts.wAmountHKD 
				- CASE WHEN ag.wStoreNegative = 'Y' THEN ISNULL(ag.wStoreNegativeAmt, 0) ELSE 0 END AS wTotSetAmt_Cash,
				('AgentCodeIn:' +ts.wAgentCodeIn +', BalAmt:'+convert(varchar(20), ISNULL(cteabs.wBalAmountHKD,0))+
					', TransferAmt'+convert(varchar(20),ts.wAmountHKD)+
					', StoreNegAmt:'+convert(varchar(20), (CASE WHEN ag.wStoreNegative = 'Y' THEN ISNULL(ag.wStoreNegativeAmt, 0) ELSE 0 END))) as wCheckCreditInfo
			FROM cteTransferSum_HKD ts
			LEFT JOIN cteAgentBalSum_HKD cteabs
				ON ts.wAgentCodeIn = cteabs.wAgentCodeIn
			INNER JOIN mAgent ag
				ON ag.wAgentCodeIn = ts.wAgentCodeIn
			) AS checking
		WHERE wTotSetAmt_Cash < 0

			
		IF (@sCheckCredit > 0)
		BEGIN			
			SET @pErrCode = 402;
			SET @pErrMsg = 'Not enough Credit, ' + isnull(@sCheckCreditInfo,'');
		END
	END
	-----------------------------------------------------------
	--3. Check CompNo Has Right

	IF @pErrCode = 0 AND (SELECT COUNT(1) FROM #sTransferModelDtl WHERE wTransferTranType = 'CHIP' AND wTransferTranType = 'FROM') > 0
	BEGIN
		IF (SELECT COUNT(1) 
			FROM #sTransferModelDtl tdd
			INNER JOIN 
			(SELECT
				wCompNo, clg.wLineGrp, clg.wCounterExcludeLineGrp,
				wHasRight = CASE 
    							-- CASE 1  太陽城情況, 
        						--	1, 因部份內容存卡wLineGrp = '', 但內容存卡太陽城有full access
        						--	2, Agent的線頭於該場有櫃檯, 無權限
        						-- CASE 2  外線情況
        						--  1, Agent Line Grp一定要用User一樣,
								--	2, 讓場地要有外櫃counter
        						WHEN @sUserLineGrp = '' AND (@sAgentLineGrp != '' AND ',' + clg.wCounterExcludeLineGrp + ',' LIKE '%,' + @sAgentLineGrp + ',%') THEN 'N' 
								WHEN @sUserLineGrp != '' AND @sUserLineGrp = @sAgentLineGrp AND ',' + clg.wCounterExcludeLineGrp + ',' NOT LIKE '%,' + @sUserLineGrp + ',%' THEN 'N'
								ELSE 'Y' 
            				END
			FROM mCompanyLineGrp clg
			WHERE clg.wHaveCounter = 1
				AND	clg.wExpireYearMth = ''
				AND	wLineGrp = '') HasRight ON tdd.wCompNo = HasRight.wCompNo
		WHERE tdd.wTransferTranType = 'CHIP' 
			AND tdd.wTransferTranType = 'FROM'
			AND HasRight.wHasRight = 'N') > 0
		BEGIN
			SET @pErrCode = 403;
			SET @pErrMsg = 'Not enough Right';
		END		
	END
	-----------------------------------------------------------
	--4. Check IOU Return more than settle.
	IF @pErrCode = 0 AND (SELECT COUNT(*) FROM #sTransferModelDtl WHERE wTransferTranType = 'IOU' AND wTransferTranType = 'TO') > 0
	BEGIN
		IF((SELECT SUM(CASE WHEN tdd.wAmount + IOU.wTotSetAmt > IOU.wAmount THEN 1 ELSE 0 END)
				FROM #sTransferModelDtl tdd
					INNER JOIN eIOUTran IOU ON tdd.wRefNo = IOU.wRefNo AND IOU.wStatus='O' AND IOU.wTranType IN ('CIO','IO','SO','PO')
				WHERE wTransferTranType = 'IOU' 
					 AND tdd.wTransferTranType = 'TO') > 0)
		BEGIN
			SET @pErrCode = 14;
			SET @pErrMsg = 'IOU Over Return';
		END

		IF((SELECT SUM(CASE WHEN tdd.wAmount + IOU.wTotSetAmt > IOU.wAmount THEN 1 ELSE 0 END)
				FROM #sTransferModelDtl tdd
					 INNER JOIN eSpecialIOUTran IOU ON tdd.wRefNo = IOU.wRefNo AND IOU.wStatus='O' AND IOU.wTranType IN ('CIO','IO','SO','CWO','TSO')
				WHERE wTransferTranType = 'IOU' 
					AND	tdd.wTransferTranType = 'TO') > 0)
		BEGIN
			SET @pErrCode = 404;
			SET @pErrMsg = 'IOU Over Return';
		END
	END
	
	--2015-09-24
	------------------------------------Update Location Grp----------------------------------------------

	UPDATE tdd SET wLocationGrp = mc.wLocationGrp FROM #sTransferModelDtl tdd INNER JOIN dbo.mCompany mc ON tdd.wCompNo = mc.wCompNo WHERE tdd.wCompNo > 0	

    ----------------------------------------------------------------------------------------------------------------
	IF @pErrCode = 0
    BEGIN TRY
		------------------------------------------- Create Internal Transaction ---------------------------------------------
		--Create Transaction Table
		DECLARE @TranTable AS TABLE (
			id_num					INT IDENTITY(1, 1)
			,Update_Seq				INT 

			,TranID					INT
			,DtlID					INT
			,wTranSeq				INT
			,wTranSubSeq			INT
			,wTransferTranType		VARCHAR(6)
			,wTransferType			VARCHAR(20)
			,wRelateTranType		VARCHAR(20)
			,wType					VARCHAR(10)
			,wRefNo					VARCHAR(20)
			,RowID					BIGINT
			,wTranAgentCodeIn		VARCHAR(14)--Action Account
			,wIntAgentCodeIn		VARCHAR(14)--Relat Internal Account
			,wRelateAgentCodeIn		VARCHAR(14)--To / From Account
			,wCompNo				INT
			,wLocationGrp			VARCHAR(15)          
			,wCurrCode				VARCHAR(3)
			,wCurDateTime			DATETIME2(7)
			,wRemark				NVARCHAR(500)
			,wSysRemark				NVARCHAR(500)
			,wIsInternalTran		CHAR(1)
			,wAmount				NUMERIC(18,4)
			,wPenalty				NUMERIC(18,4)
			,wPairNum				INT
			,wAction				CHAR(1)
			,wFxRate				NUMERIC(12,6)
			,wFxRateToHKD			NUMERIC(12,6)			
			,wPeriodCodeIn			VARCHAR(14) 
			,wShiftDate				DATE
			,wShift					CHAR(1)
			
		)

		INSERT INTO @TranTable (Update_Seq,TranID,DtlID,wTranSeq,wTranSubSeq,wTransferTranType,wTransferType,wType,wRefNo,RowID,wTranAgentCodeIn
			,wIntAgentCodeIn,wRelateAgentCodeIn,wCompNo,wLocationGrp,wCurrCode,wCurDateTime,wRemark,wSysRemark,wIsInternalTran,wAmount,wPenalty,wPairNum,wAction,wFxRate,wFxRateToHKD)
			SELECT 0,TranID,DtlID,wTranSeq,'0',wTransferTranType,wTransferType,wType,wRefNo,RowID,wAgentCodeIn
				,null,null,wCompNo,wLocationGrp,wCurrCode,@sCurDateTime,wRemark,wSysRemark,'N',wAmount,wPenalty,wPairNum,'Y',wFxRate,wFxRateToHKD
			FROM #sTransferModelDtl 
			ORDER BY TranID,DtlID,wTranSeq;
		
		------------------------------------------------------------------------------
		-- Fill RecAgentCodeIn
		UPDATE tt set wRelateAgentCodeIn = Dtl.wAgentCodeIn
			FROM  @TranTable tt
				  LEFT JOIN #sTransferModelDtl Dtl ON tt.TranID = Dtl.TranID AND tt.wTransferTranType != Dtl.wTransferTranType AND Dtl.wTransferType != 'CASH' AND tt.wPairNum = Dtl.wPairNum;


		--------------------- Fill wFinalTranType ------------------------------------
		-- 如果CASH OUT 會自己過比自己,之後檢查會跳過所以改為轉比CASH
		UPDATE tt set wRelateTranType = Dtl.wTransferType
			FROM  @TranTable tt
				 INNER JOIN #sTransferModelDtl Dtl ON tt.TranID = Dtl.TranID 
													  AND tt.wTransferTranType != Dtl.wTransferTranType 
													  AND Dtl.wTransferType in ('CASH','IOU','SPIOU') AND tt.wCompNo = @pCompNo;
		------------------------------------------------------------------------------

		--CheckPoint 5
		IF (SELECT COUNT(1) FROM @RunCheckPoint WHERE  CheckPointNum = 5) > 0 BEGIN
			SELECT N'起始交易數據' AS RecordMark, * 
				FROM @TranTable tt
					LEFT JOIN #sChipTranDtl ChipDtl	ON tt.DtlID = ChipDtl.DtlID
				ORDER BY tt.TranID,tt.DtlID,tt.wTranSeq;
		END  

		-- 如果 存單要對應IOU Refno
		--Create Internal Transaction
		SELECT IDENTITY(INT) AS TmpID
			,id_num
			,tt.wCompNo AS wFmCompNo
			,Dtl.wCompNo AS wToCompNo					
			,tt.wLocationGrp AS wFmLocationGrp
			,Dtl.wLocationGrp AS wToLocationGrp			
			,tt.wCurrCode AS wFmCurrCode
			,Dtl.wCurrCode AS wToCurrCode	
			,tt.wFxRate AS wFmFxRate
			,Dtl.wFxRate AS wToFxRate	
			,tt.wFxRateToHKD AS wFmFxRateToHKD
			,Dtl.wFxRateToHKD AS wToFxRateToHKD	
			,CASE WHEN tt.wCurrCode != Dtl.wCurrCode THEN Dtl.wAmount / tt.wFxRate WHEN tt.wAmount > Dtl.wAmount THEN Dtl.wAmount ELSE tt.wAmount END AS wAmount	
			,CASE WHEN tt.wCurrCode != Dtl.wCurrCode THEN Dtl.wAmount WHEN tt.wAmount > Dtl.wAmount THEN Dtl.wAmount * tt.wFxRate ELSE tt.wAmount * tt.wFxRate END  AS wToAmount	
		INTO #InternalTranTable 
		FROM @TranTable tt
			 INNER JOIN (SELECT tdd.*, ChipDtl.wIOURefNo , ChipDtl.wRefNoOrg
							FROM #sTransferModelDtl tdd 
								 LEFT JOIN #sChipTranDtl ChipDtl ON tdd.DtlID = ChipDtl.DtlID
						) AS Dtl ON tt.TranID = Dtl.TranID 
									AND tt.wTransferTranType != Dtl.wTransferTranType
									AND (tt.wCompNo != Dtl.wCompNo OR tt.wCurrCode != Dtl.wCurrCode)
									AND tt.wTransferTranType = 'FROM'
									AND tt.wPairNum = Dtl.wPairNum
			LEFT JOIN #sChipTranDtl ChipDtl	ON tt.DtlID = ChipDtl.DtlID
		-- Chip I TO IOU
		WHERE (tt.wTransferType = 'CHIP' AND tt.wType = 'I' AND ChipDtl.wIOURefNo = Dtl.wRefNo) 
			-- Chip I TO CASH
			OR (tt.wTransferType = 'CHIP' AND tt.wType = 'I' AND Dtl.wTransferType = 'CHIP' AND tt.wRefNo = Dtl.wRefNo )
			-- OTHER
			OR (tt.wTransferType != 'CHIP' OR tt.wType != 'I');

		-------------------------------------------------------------------------------------------------------------------------------

		--CheckPoint 6
		IF (SELECT COUNT(*) FROM @RunCheckPoint WHERE  CheckPointNum = 6) > 0 BEGIN
			SELECT N'需要內部交易數據' AS RecordMark, * FROM #InternalTranTable;
		END

		DECLARE @sInternalLoopCount INT = (SELECT COUNT(*) FROM #InternalTranTable);

		IF @sInternalLoopCount > 0 BEGIN
			SET @sLoopStart = 1

			/*		
			
				--2015-09-25 
				--不同Case 要用不同卡
				case 1 
					同LocationGrp 同 CurrCode			--普通內部卡
				case 2
					同LocationGrp 不同 CurrCode			--RATE
				case 3
					不同LocationGrp 不同 CurrCode		--Map table
			
			*/


			WHILE (@sLoopStart <= @sInternalLoopCount)
			BEGIN

				DECLARE @sTranCase CHAR(1), @sid_num INT, @sToCompNo INT, @sToLocationGrp VARCHAR(15)
				, @sFmAmount NUMERIC(18,4)
				, @sToAmount NUMERIC(18,4), @sToCurrCode VARCHAR(5), @sToFxRate NUMERIC(12,6), @sToFxRateToHKD NUMERIC(12,6);

				SELECT @sTranCase = CASE 
				WHEN wFmLocationGrp = wToLocationGrp AND wFmCurrCode = wToCurrCode THEN 1
				WHEN wFmLocationGrp = wToLocationGrp AND wFmCurrCode != wToCurrCode THEN 2
				WHEN wFmLocationGrp != wToLocationGrp AND wFmCurrCode != wToCurrCode THEN 3 
				WHEN wFmLocationGrp != wToLocationGrp AND wFmCurrCode = wToCurrCode THEN 3 END
				,@sid_num = id_num, @sToCompNo = wToCompNo, @sToLocationGrp = wToLocationGrp
				,@sFmAmount = wAmount
				,@sToAmount = wToAmount ,@sToCurrCode = wToCurrCode, @sToFxRate = wToFxRate, @sToFxRateToHKD = wToFxRateToHKD
				FROM #InternalTranTable WHERE TmpID = @sLoopStart;

				IF  @sTranCase = 1 
				BEGIN

					--Internal Tranaction
					--AA1 
					--星際 轉5萬到 銀河
					--1. AA1 CompNo 10 Out 5萬			-- (星)自己戶口 提
					--**2. 銀河卡 CompNo 10 IN 5萬		-- (星)銀河卡   存
					--**3. 星際卡 CompNo 21 Out 5萬		-- (銀)星際卡	提
					--**4. AA1 CompNo 21 IN 5萬			-- (銀)自己戶口  存(如回單可以SKIP)

					--** 為內部卡交易
					-----------------------------------------


					--1. AA1 CompNo 10 Out 5萬
					UPDATE tt set wIntAgentCodeIn = (SELECT wAgentCodeIn FROM mAgent WHERE wType = 'STOREC' AND wCompNo = @sToCompNo)
						, wIsInternalTran = CASE WHEN wPairNum = 0 THEN 'N' ELSE 'Y' END
					FROM @TranTable tt 
						WHERE id_num = (SELECT id_num FROM #InternalTranTable WHERE TmpID = @sLoopStart);

					--2. 銀河卡 CompNo 10 IN 5萬
					INSERT INTO @TranTable
					SELECT Update_Seq = 0
						,TranID
						,DtlID
						,wTranSeq
						,wTranSubSeq = 1 + 4 * (@sLoopStart - 1) 
						,wTransferTranType = 'TO'
						,wTransferType
						,wRelateTranType = ''
						,wType = 'B'
						,wRefNo
						,RowID = 0
						,wTranAgentCodeIn = (SELECT wAgentCodeIn FROM mAgent WHERE wType = 'STOREC' AND wCompNo = @sToCompNo)
						,wIntAgentCodeIn = NULL
						,wRelateAgentCodeIn = wTranAgentCodeIn
						,wCompNo
						,wLocationGrp = tt.wLocationGrp
						,wCurrCode
						,wCurDateTime
						,wRemark
						,wSysRemark
						,wIsInternalTran = 'Y'
						,wAmount = @sFmAmount
						,wPenalty = 0
						,wPairNum = -1
						,wAction = 'Y'
						,wFxRate = tt.wFxRate
						,wFxRateToHKD = tt.wFxRateToHKD					
						,wPeriodCodeIn = NULL
						,wShiftDate = NULL
						,wShift = NULL					
					FROM @TranTable tt 
					WHERE id_num = @sid_num;

					--3. 星際卡 CompNo 21 Out 5萬
					INSERT INTO @TranTable
					SELECT Update_Seq = 0
						,TranID
						,DtlID
						,wTranSeq
						,wTranSubSeq = 2 + 4 * (@sLoopStart - 1)
						,wTransferTranType = 'FROM'
						,wTransferType
						,wRelateTranType = ''
						,wType = 'B'
						,wRefNo
						,RowID = 0 
						,wTranAgentCodeIn = (SELECT wAgentCodeIn FROM mAgent WHERE wType = 'STOREC' AND wCompNo = tt.wCompNo)
						,wIntAgentCodeIn = NULL
						,wRelateAgentCodeIn = wTranAgentCodeIn
						,wCompNo = @sToCompNo 
						,wLocationGrp = @sToLocationGrp
						,wCurrCode = @sToCurrCode
						,wCurDateTime
						,wRemark
						,wSysRemark
						,wIsInternalTran = 'Y'
						,wAmount = @sToAmount
						,wPenalty = 0
						,wPairNum = -1
						,wAction = 'Y'
						,wFxRate = @sToFxRate
						,wFxRateToHKD = @sToFxRateToHKD
						,wPeriodCodeIn = NULL
						,wShiftDate = NULL
						,wShift = NULL		
					FROM @TranTable tt 
					WHERE id_num = @sid_num;
		
					--4. AA1 CompNo 21 IN 5萬
					INSERT INTO @TranTable
					SELECT Update_Seq = 0
						,TranID
						,DtlID
						,wTranSeq
						,wTranSubSeq = 3 + 4 * (@sLoopStart - 1)
						,wTransferTranType = 'TO'
						,wTransferType
						,wRelateTranType = ''
						,wType = 'B'
						,wRefNo
						,RowID = 0
						,wTranAgentCodeIn = wTranAgentCodeIn
						,wIntAgentCodeIn = NULL
						,wRelateAgentCodeIn = (SELECT wAgentCodeIn FROM mAgent WHERE wType = 'STOREC' AND wCompNo = tt.wCompNo)
						,wCompNo = @sToCompNo
						,wLocationGrp = @sToLocationGrp
						,wCurrCode = @sToCurrCode
						,wCurDateTime
						,wRemark
						,wSysRemark
						,wIsInternalTran = 'Y'
						,wAmount = @sToAmount
						,wPenalty = 0
						,wPairNum = -1
						,wAction = 'Y'
						,wFxRate = tt.wFxRate
						,wFxRateToHKD = tt.wFxRateToHKD
						,wPeriodCodeIn = NULL
						,wShiftDate = NULL
						,wShift = NULL
					FROM @TranTable tt 
					WHERE id_num = @sid_num
						AND tt.wPairNum != 0;

				END
  
                IF	@sTranCase = 2 
				BEGIN
					--1. AA1 CompNo 10 Out 5萬 CNY
					UPDATE tt set wIntAgentCodeIn = (SELECT wAgentCodeIn FROM mAgent WHERE wType = 'STORE' AND wAgentCode = 'RATE')
						, wIsInternalTran = CASE WHEN wPairNum = 0 THEN 'N' ELSE 'Y' END
					FROM @TranTable tt 
						WHERE id_num = (SELECT id_num FROM #InternalTranTable WHERE TmpID = @sLoopStart);

					--2. Rate CompNo 10 IN 5萬 CNY
					INSERT INTO @TranTable
					SELECT Update_Seq = 0
						,TranID
						,DtlID
						,wTranSeq
						,wTranSubSeq = 1 + 4 * (@sLoopStart - 1) 
						,wTransferTranType = 'TO'
						,wTransferType
						,wRelateTranType = ''
						,wType = 'B'
						,wRefNo
						,RowID = 0
						,wTranAgentCodeIn = (SELECT wAgentCodeIn FROM mAgent WHERE wType = 'STORE' AND wAgentCode = 'RATE')
						,wIntAgentCodeIn = NULL
						,wRelateAgentCodeIn = wTranAgentCodeIn
						,wCompNo
						,wLocationGrp = tt.wLocationGrp
						,wCurrCode
						,wCurDateTime
						,wRemark
						,wSysRemark
						,wIsInternalTran = 'Y'
						,wAmount = @sFmAmount
						,wPenalty = 0
						,wPairNum = -1
						,wAction = 'Y'
						,wFxRate = tt.wFxRate	
						,wFxRateToHKD = tt.wFxRateToHKD				
						,wPeriodCodeIn = NULL
						,wShiftDate = NULL
						,wShift = NULL					
					FROM @TranTable tt 
					WHERE id_num = @sid_num;

					--3. Rate CompNo 21 Out 5萬 HKD
					INSERT INTO @TranTable
					SELECT Update_Seq = 0
						,TranID
						,DtlID
						,wTranSeq
						,wTranSubSeq = 2 + 4 * (@sLoopStart - 1)
						,wTransferTranType = 'FROM'
						,wTransferType
						,wRelateTranType = ''
						,wType = 'B'
						,wRefNo
						,RowID = 0 
						,wTranAgentCodeIn = (SELECT wAgentCodeIn FROM mAgent WHERE wType = 'STORE' AND wAgentCode = 'RATE')
						,wIntAgentCodeIn = NULL
						,wRelateAgentCodeIn = wTranAgentCodeIn
						,wCompNo = @sToCompNo 
						,wLocationGrp = @sToLocationGrp
						,wCurrCode = @sToCurrCode
						,wCurDateTime
						,wRemark
						,wSysRemark
						,wIsInternalTran = 'Y'
						,wAmount = @sToAmount
						,wPenalty = 0
						,wPairNum = -1
						,wAction = 'Y'
						,wFxRate = @sToFxRate
						,wFxRateToHKD = @sToFxRateToHKD
						,wPeriodCodeIn = NULL
						,wShiftDate = NULL
						,wShift = NULL		
					FROM @TranTable tt 
					WHERE id_num = @sid_num;

					--4. AA1 CompNo 21 IN 5萬
					INSERT INTO @TranTable
					SELECT Update_Seq = 0
						,TranID
						,DtlID
						,wTranSeq
						,wTranSubSeq = 3 + 4 * (@sLoopStart - 1)
						,wTransferTranType = 'TO'
						,wTransferType
						,wRelateTranType = ''
						,wType = 'B'
						,wRefNo
						,RowID = 0
						,wTranAgentCodeIn = wTranAgentCodeIn
						,wIntAgentCodeIn = NULL
						,wRelateAgentCodeIn = (SELECT wAgentCodeIn FROM mAgent WHERE wType = 'STORE' AND wAgentCode = 'RATE')
						,wCompNo = @sToCompNo
						,wLocationGrp = @sToLocationGrp
						,wCurrCode = @sToCurrCode
						,wCurDateTime
						,wRemark
						,wSysRemark
						,wIsInternalTran = 'Y'
						,wAmount = @sToAmount
						,wPenalty = 0
						,wPairNum = -1
						,wAction = 'Y'
						,wFxRate = tt.wFxRate
						,wFxRateToHKD = tt.wFxRateToHKD
						,wPeriodCodeIn = NULL
						,wShiftDate = NULL
						,wShift = NULL
					FROM @TranTable tt 
					WHERE id_num = @sid_num
						AND tt.wPairNum != 0;
					            
				END       
				
				IF	@sTranCase = 3 
				BEGIN
  
					DECLARE @sTranAgentCodeIn VARCHAR(14)
					
					SELECT @sTranAgentCodeIn = wAgentCodeIn
					FROM @sOSTransferMap osm 
					INNER JOIN #InternalTranTable itt ON
					itt.TmpID = @sLoopStart
					AND osm.wLocationGrp = itt.wToLocationGrp
					AND (ISNULL(osm.wCompNo,'') = '' OR PATINDEX(CONCAT('%', itt.wToCompNo , '%'), ISNULL(osm.wCompNo,'')) > 0) 
					AND PATINDEX('%D%', osm.wRateBase) > 0	
					
					-- Case Fm OverSea to Mac01                  
					IF (ISNULL(@sTranAgentCodeIn,'') = '')
					BEGIN
						SELECT @sTranAgentCodeIn = wAgentCodeIn
						FROM @sOSTransferMap osm 
						INNER JOIN #InternalTranTable itt ON
						itt.TmpID = @sLoopStart
						AND osm.wLocationGrp = itt.wFmLocationGrp
						AND (ISNULL(osm.wCompNo,'') = '' OR PATINDEX(CONCAT('%', itt.wFmCompNo , '%'), ISNULL(osm.wCompNo,'')) > 0) 
						AND PATINDEX('%D%', osm.wRateBase) > 0	
					END									
					
                
					--1. AA1 CompNo 10 Out 5萬 CNY
					UPDATE tt set wIntAgentCodeIn = @sTranAgentCodeIn
						, wIsInternalTran = CASE WHEN wPairNum = 0 THEN 'N' ELSE 'Y' END
					FROM @TranTable tt 
						WHERE id_num = (SELECT id_num FROM #InternalTranTable WHERE TmpID = @sLoopStart);

					--2. Rate CompNo 10 IN 5萬 CNY
					INSERT INTO @TranTable
					SELECT Update_Seq = 0
						,TranID
						,DtlID
						,wTranSeq
						,wTranSubSeq = 1 + 4 * (@sLoopStart - 1) 
						,wTransferTranType = 'TO'
						,wTransferType
						,wRelateTranType = ''
						,wType = 'B'
						,wRefNo
						,RowID = 0
						,wTranAgentCodeIn = @sTranAgentCodeIn
						,wIntAgentCodeIn = NULL
						,wRelateAgentCodeIn = wTranAgentCodeIn
						,wCompNo
						,wLocationGrp = tt.wLocationGrp
						,wCurrCode
						,wCurDateTime
						,wRemark
						,wSysRemark
						,wIsInternalTran = 'Y'
						,wAmount = @sFmAmount
						,wPenalty = 0
						,wPairNum = -1
						,wAction = 'Y'
						,wFxRate = tt.wFxRate	
						,wFxRateToHKD = tt.wFxRateToHKD				
						,wPeriodCodeIn = NULL
						,wShiftDate = NULL
						,wShift = NULL					
					FROM @TranTable tt 
					WHERE id_num = @sid_num;

					--3. Rate CompNo 21 Out 5萬 HKD
					INSERT INTO @TranTable
					SELECT Update_Seq = 0
						,TranID
						,DtlID
						,wTranSeq
						,wTranSubSeq = 2 + 4 * (@sLoopStart - 1)
						,wTransferTranType = 'FROM'
						,wTransferType
						,wRelateTranType = ''
						,wType = 'B'
						,wRefNo
						,RowID = 0 
						,wTranAgentCodeIn = @sTranAgentCodeIn
						,wIntAgentCodeIn = NULL
						,wRelateAgentCodeIn = wTranAgentCodeIn
						,wCompNo = @sToCompNo 
						,wLocationGrp = @sToLocationGrp
						,wCurrCode = @sToCurrCode
						,wCurDateTime
						,wRemark
						,wSysRemark
						,wIsInternalTran = 'Y'
						,wAmount = @sToAmount
						,wPenalty = 0
						,wPairNum = -1
						,wAction = 'Y'
						,wFxRate = @sToFxRate
						,wFxRateToHKD = @sToFxRateToHKD
						,wPeriodCodeIn = NULL
						,wShiftDate = NULL
						,wShift = NULL		
					FROM @TranTable tt 
					WHERE id_num = @sid_num;         
					
					--4. AA1 CompNo 21 IN 5萬
					INSERT INTO @TranTable
					SELECT Update_Seq = 0
						,TranID
						,DtlID
						,wTranSeq
						,wTranSubSeq = 3 + 4 * (@sLoopStart - 1)
						,wTransferTranType = 'TO'
						,wTransferType
						,wRelateTranType = ''
						,wType = 'B'
						,wRefNo
						,RowID = 0
						,wTranAgentCodeIn = wTranAgentCodeIn
						,wIntAgentCodeIn = NULL
						,wRelateAgentCodeIn = @sTranAgentCodeIn
						,wCompNo = @sToCompNo
						,wLocationGrp = @sToLocationGrp
						,wCurrCode = @sToCurrCode
						,wCurDateTime
						,wRemark
						,wSysRemark
						,wIsInternalTran = 'Y'
						,wAmount = @sToAmount
						,wPenalty = 0
						,wPairNum = -1
						,wAction = 'Y'
						,wFxRate = tt.wFxRate
						,wFxRateToHKD = tt.wFxRateToHKD
						,wPeriodCodeIn = NULL
						,wShiftDate = NULL
						,wShift = NULL
					FROM @TranTable tt 
					WHERE id_num = @sid_num
						AND tt.wPairNum != 0;     
				END        

				SET @sLoopStart = @sLoopStart + 1;
			END
  
            
		END


		----------------------------------UPDATE ACTION-------------------------------------------
		---------------------------------Y = 做 | N = 唔做----------------------------------------

		/*
			--(CHIP 轉 CHIP)自己轉比自己唔做
			-- CASH 如果 PairNum = 0 唔做 -1 等於內部交易
			-- CHIP I 原數據要做 (因為會開新存單)
		*/

		UPDATE tt SET
			wAction = CASE WHEN wTransferType = 'CHIP' AND tt.wType = 'I' AND wPairNum = 0 THEN 'Y'
					  WHEN tt.wTranAgentCodeIn = ISNULL(tt.wIntAgentCodeIn,tt.wRelateAgentCodeIn) AND (wTransferType = 'CHIP' AND ISNULL(wRelateTranType,'') = '') THEN 'N' 
					  WHEN wTransferType = 'CASH' AND wPairNum = '0'  THEN 'N'	
					  ELSE 'Y' END
		FROM @TranTable tt;

		------------------------------------------------------------------------------------------

		--Update Shift Info to Record
		UPDATE tt SET tt.wPeriodCodeIn = sp.wPeriodCodeIn, tt.wShiftDate = cs.wDate, tt.wShift = cs.wShift
		FROM @TranTable tt
			 INNER JOIN mSettlePeriod sp ON sp.wCompNo = tt.wCompNo
			 INNER JOIN eCompShift cs ON cs.wCompNo=sp.wCompNo and cs.wComplete=0 And cs.wDate between sp.wStartDate And sp.wEndDate;

		-----------------------Update Internal Record wSysRemark----------------------------      
  
		UPDATE tt SET wSysRemark =
		    CONCAT( N'內部轉帳 - ' ,
			CASE WHEN tt.wTransferTranType = 'FROM' THEN CONCAT(agT.wAgentCode_Display , N' 轉帳至 ' , agR.wAgentCode_Display)
			ELSE CONCAT(agR.wAgentCode_Display , N' 轉帳至 ' , agT.wAgentCode_Display) END 
			, N' 金額 : ' 
			, FORMAT(tt.wAmount / 10000,'#,##0.######')
			, N' 萬 ' 
			, mc.wCName )
		FROM @TranTable tt
		INNER JOIN dbo.mAgent agT
			ON tt.wTranAgentCodeIn = agT.wAgentCodeIn
		INNER JOIN dbo.mAgent agR
			ON ISNULL(tt.wIntAgentCodeIn,tt.wRelateAgentCodeIn) = agR.wAgentCodeIn
		INNER JOIN dbo.mCurrency mc
			ON tt.wCurrCode = mc.wCurrCode
		WHERE tt.wIsInternalTran = 'Y'

		------------------------------------------------------------------------------------------

		--CheckPoint 7
		IF (SELECT COUNT(*) FROM @RunCheckPoint WHERE  CheckPointNum = 7) > 0 BEGIN
			SELECT N'計算內部交易後 交易數據' AS RecordMark, tt.*		
				FROM @TranTable tt 
				ORDER BY TranID,DtlID,wTranSeq;
		END

		SELECT @pErrCode = CASE WHEN COUNT(1) = 0 THEN 888 ELSE 0 END FROM @TranTable WHERE wAction = 'Y';
	
		----------------------------------------------------------------------------------------------------------------
		
		-- Final Update Insert Seq....

		;WITH cteUpdateSeq AS(
			SELECT * ,ROW_NUMBER() OVER (ORDER BY TranID,DtlID,wTranSeq) AS RN
			FROM @TranTable tt 
		)
		
		UPDATE cteUpdateSeq SET Update_Seq = RN

		
		----------------------------Declare Update Table ---------------------------
		SELECT * INTO #sChipUpdate FROM dbo.eChipTran WHERE 1 = 0
		SELECT * INTO #sCapitalUpdate FROM dbo.eCapitalTran WHERE 1 = 0
		SELECT * INTO #sIOUUpdate FROM dbo.eIOUTran WHERE 1 = 0
		SELECT * INTO #sSPIOUUpdate FROM dbo.eSpecialIOUTran WHERE 1 = 0
		
		
		--------------------------------------------Run Transaction---------------------------------


		IF (@pTryRun = 'N' AND @pErrCode = 0)
		BEGIN

			IF @sBeginTranCount = 0 BEGIN
        		BEGIN TRAN
			END
				-- Check and Add Customer
				IF (SELECT COUNT(1) FROM #sTransferModel WHERE ISNULL(wAgentCodeIn,'') = '' AND ISNULL(wDepositor,'') = '') > 0 
					AND (SELECT COUNT(1) FROM #sTransferModel WHERE ISNULL(wCustomerRid,-1) = -1 ) > 0
				BEGIN
					SET @pErrCode = 501
					RAISERROR ('NO Customer in Record', 16, 1);
				END
				ELSE
				BEGIN
					IF (SELECT COUNT(1) FROM #sTransferModel WHERE ISNULL(wCustomerRid,-1) = -1 ) > 0
					BEGIN
						
						SELECT @sXMLStr = (
						SELECT
						0 as RowID
						,wCompNo
						,(SELECT TOP 1 wCageCodeIn FROM mCage WHERE wCompNo = wCompNo) AS wCageCodeIn
						,wAgentCodeIn
						,wDepositor AS wCustCName
						--,wCustEName
						--,wNickName
						--,wFeatureRemark
						--,wLikeRemark
						--,wAddress
						--,wOccupation
						--,wPost
						--,wSex
						--,wBirthDate
						--,wBirthNationality
						--,wIDType
						--,wIDNationality
						,'A' AS wStatus
						,(SELECT TOP 1 wTransferType FROM #sTransferModelDtl WHERE wTransferType != 'CASH' order by TranID , DtlID , wTranSeq) AS wType
						,@sUpdBy AS wUpdBy
						,@sUpdDt AS wUpdDt
						,wIDNo
						--,wEliteCodeIn
						,NULL AS wGroup
						--,wImportRid
						,'N' AS wIsTelbet
						--,wTelbCustomerID
						--,wTelbPw
						--,wTelbSMS
						--,wTelbCreditType
						--,wTelbCredit
						--,wTelbExpireDate
						--,wTelbCurrCode
						--,wTelbWrittenLang
						FROM #sTransferModel
						FOR XML RAW('Record'), ROOT('DataSet'))

						EXEC [spa].[SetCustomer] @sXMLStr,'I',@pMainCompNo,@pNonceToken,'N',@sCustomerRID OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT

						IF @pErrCode > 0 BEGIN
						RAISERROR ('UPDATE CUSTOMER TRAN ERROR', 16, 1);
						END

						SELECT @sCustomer = wCustCName FROM mCustomer where RowID = @sCustomerRID

					END
					ELSE
					BEGIN
			
						SELECT @sCustomerRID = wCustomerRid, @sCustomer = wDepositor FROM #sTransferModel;
						--Update Customer
						SELECT TOP 1 * 
							INTO 
								#sCustomerUpdate
							FROM [dbo].[mCustomer]  WHERE RowID = @sCustomerRID;

						UPDATE data SET data.wIDNo = tmp.wIDNo
							FROM #sCustomerUpdate AS data 
							INNER JOIN #sTransferModel AS tmp ON data.RowID = tmp.wCustomerRid;

						SELECT @sXMLStr = (SELECT * 
							FROM #sCustomerUpdate
							FOR XML RAW('Record'), ROOT('DataSet'));
						EXEC [spa].[SetCustomer] @sXMLStr,'U',@pMainCompNo,@pNonceToken,'N',@sCustomerRID OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT;

						IF @pErrCode > 0 BEGIN
							RAISERROR ('UPDATE CUSTOMER TRAN ERROR', 16, 1);
						END
					END
				END

				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @TranTable))
				BEGIN										
					SET @sXMLStr = ''
					IF ((SELECT wAction FROM @TranTable WHERE Update_Seq = @sLoopStart) = 'Y')
					BEGIN

						--------------------------------------------------CHIP TRAN----------------------------------------------------
						IF ((SELECT wTransferType FROM @TranTable WHERE Update_Seq = @sLoopStart) = 'CHIP')
						BEGIN

							IF ((SELECT wTransferTranType FROM @TranTable WHERE Update_Seq = @sLoopStart) = 'UPDATE')
							BEGIN
  
								DELETE FROM #sChipUpdate

								INSERT INTO #sChipUpdate
								SELECT TOP 1 ect.*
								FROM eChipTran ect
								INNER JOIN 
								@TranTable tt
								ON ect.RowID = tt.RowID
								AND tt.Update_Seq = @sLoopStart									

								UPDATE data
								SET data.wRemark = tt.wRemark
									,data.wSysRemark = tt.wSysRemark
									,data.wUpdBy = @sUpdBy
									,data.wUpdDt = @sUpdDt
									,data.wAuthBy = @sAuthBy
									,data.wIOURefNo = tt.wIOURefNo
								FROM #sChipUpdate AS data
								INNER JOIN (
									SELECT tt.RowID
										,tt.wRemark
										,tt.wSysRemark
										,Dtl.*
									FROM @TranTable tt
									LEFT JOIN #sChipTranDtl Dtl
										ON tt.DtlID = Dtl.DtlID
									WHERE Update_Seq = @sLoopStart
									) tt
									ON data.RowID = tt.RowID;


  								SELECT @sXMLStr = (SELECT * 
								FROM #sChipUpdate
								FOR XML RAW('Record'), ROOT('DataSet'));

								--------------------EXEC UPDATE CHIP TRAN--------------------------
								EXEC spa.SetChipTran @sXMLStr,'U',@pMainCompNo,@pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output

								IF @pErrCode > 0 BEGIN
								RAISERROR ('UPDATE CHIP TRAN ERROR', 16, 1);
								END

								--------------------------------------------------------------------
							END
							ELSE IF ((SELECT wTransferTranType FROM @TranTable WHERE Update_Seq = @sLoopStart) = 'VOID')
	                        BEGIN
  
								DELETE FROM #sChipUpdate

								INSERT INTO #sChipUpdate
								SELECT TOP 1 ect.*
								FROM eChipTran ect
								INNER JOIN 
								@TranTable tt
								ON ect.RowID = tt.RowID
								AND tt.Update_Seq = @sLoopStart									

								UPDATE data
								SET data.wRemark = tt.wRemark
									,data.wSysRemark = tt.wSysRemark
									,data.wUpdBy = @sUpdBy
									,data.wUpdDt = @sUpdDt
									,data.wAuthBy = @sAuthBy
									,data.wPeriodCodeIn = tt.wPeriodCodeIn
									,data.wDate = tt.wShiftDate
									,data.wShift = tt.wShift
									,data.wCurDateTime = dateadd(millisecond,@sLoopStart,tt.wCurDateTime)  
									,data.wGuid = @pGUID                                 
								FROM #sChipUpdate AS data
								INNER JOIN (
									SELECT tt.RowID
										,tt.wRemark
										,tt.wSysRemark
										,tt.wPeriodCodeIn
										,tt.wShiftDate
										,tt.wShift
										,tt.wCurDateTime
										,Dtl.*
									FROM @TranTable tt
									LEFT JOIN #sChipTranDtl Dtl
										ON tt.DtlID = Dtl.DtlID
									WHERE Update_Seq = @sLoopStart
									) tt
									ON data.RowID = tt.RowID;


  								SELECT @sXMLStr = (SELECT * 
								FROM #sChipUpdate
								FOR XML RAW('Record'), ROOT('DataSet'));

								--------------------EXEC UPDATE CHIP TRAN--------------------------
								EXEC spa.SetChipTran @sXMLStr,'D',@pMainCompNo,@pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output

								IF @pErrCode > 0 BEGIN
								RAISERROR ('UPDATE CHIP TRAN ERROR', 16, 1);
								END

								--------------------------------------------------------------------
							END 
							ELSE
							BEGIN
								SET @sXMLStr = (
								SELECT 0 AS RowID
									,tt.wCompNo AS wCompNo
									,(SELECT wCageCodeIn FROM mCage WHERE wCompNo = tt.wCompNo) AS wCageCodeIn
									,tt.wShiftDate AS wDate
									,dateadd(millisecond,@sLoopStart,tt.wCurDateTime) AS wCurDateTime
									,tt.wShift AS wShift
									,tt.wCurDateTime AS wOrgDate
									,'1' AS wCounter
									,CASE WHEN tt.wTransferTranType = 'FROM' THEN 'CR' ELSE 'CS' END AS wTranType
									,tt.wTranAgentCodeIn AS wAgentCodeIn
									,@sCustomer AS wDepositor
									,CASE WHEN tt.wTransferTranType = 'FROM' AND tt.wType = 'I' THEN tt.wRefNo ELSE '' END AS wRefNo
									,tt.wCurrCode AS wChipCode
									,tt.wAmount AS wCashChip
									,0 AS wNNChip
									,ISNULL(Dtl.wCashChip_ToNew,0) AS wCashChip_ToNew
									,0 AS wNNChip_ToNew
									,Dtl.wStoreType AS wStoreType
									,tt.wType AS wType
									,tt.wRemark AS wRemark
									,CASE WHEN tt.wType = 'I' AND tt.wTransferTranType = 'FROM' THEN 'C' ELSE 'O' END AS wStatus
									,NULL AS wLastSettleDate
									,0 AS wTotSetAmt_Cash
									,0 AS wTotSetAmt_NN
									,tt.wPeriodCodeIn AS wPeriodCodeIn 
									,1 AS wPrtPage
									,1 AS wPrtRow
									--,wLinkRefNo
									,@pGUID AS wGuid
									,@sUpdBy AS wUpdBy
									,@sUpdDt AS wUpdDt
									,0 AS wGrpTotAmt_Cash
									,CASE WHEN ag.wType = 'STORE' THEN 'N' ELSE wIsInternalTran END AS wIsInternal
									,'N' AS wIsInterest
									,'N' AS wInterestYearMth
									,@sAuthBy AS wAuthBy
									,Dtl.wIOURefNo AS wIOURefNo
									--,wGuidType
									,@sCustomerRID AS wCustomerRid
									--,wSettleInstantTranNo
									,tt.wCurrCode AS wCurrCode
									,tt.wFxRateToHKD AS wFxRate
									--,wMonthlyRowID
									--,wToken
									,'N' AS wIsTransfer
									,tt.wSysRemark AS wSysRemark
																
								FROM @TranTable tt
								LEFT JOIN #sChipTranDtl Dtl
								ON tt.DtlID = Dtl.DtlID
								INNER JOIN mAgent ag
								ON tt.wTranAgentCodeIn = ag.wAgentCodeIn
								WHERE Update_Seq = @sLoopStart
								FOR XML RAW('Record'), ROOT('DataSet') )																			

								--------------------EXEC INSERT CHIP TRAN--------------------------
								EXEC spa.SetChipTran @sXMLStr,'I',@pMainCompNo,@pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output

								IF @pErrCode > 0 BEGIN
								RAISERROR ('UPDATE CHIP TRAN ERROR', 16, 1);
								END

								--Fill RowID
								UPDATE tt SET tt.RowID = @sRowID FROM @TranTable tt WHERE Update_Seq = @sLoopStart
								--------------------------------------------------------------------
							END
						END	
						---------------------------------------------------------------------------------------------------------------								

						--------------------------------------------------IOU TRAN----------------------------------------------------
						IF ((SELECT wTransferType FROM @TranTable WHERE Update_Seq = @sLoopStart) = 'IOU')
						BEGIN

							IF ((SELECT wTransferTranType FROM @TranTable WHERE Update_Seq = @sLoopStart) = 'UPDATE')
							BEGIN

								DELETE FROM #sIOUUpdate

								INSERT INTO #sIOUUpdate
								SELECT TOP 1 IOU.*
								FROM dbo.eIOUTran IOU
								INNER JOIN 
								@TranTable tt
								ON IOU.RowID = tt.RowID
								AND tt.Update_Seq = @sLoopStart									

								UPDATE data SET 
									data.wRemark = tt.wRemark
									,data.wSysRemark = tt.wSysRemark
									,data.wUpdBy = @sUpdBy
									,data.wUpdDt = @sUpdDt
									,data.wAuthBy = @sAuthBy
								FROM #sIOUUpdate AS data
								INNER JOIN (
									SELECT tt.RowID
										,tt.wRemark
										,tt.wSysRemark
										,Dtl.*
									FROM @TranTable tt
									LEFT JOIN #sIOUTranDtl Dtl
										ON tt.DtlID = Dtl.DtlID
									WHERE Update_Seq = @sLoopStart
									) tt
									ON data.RowID = tt.RowID


  								SELECT @sXMLStr = (SELECT * 
								FROM #sIOUUpdate
								FOR XML RAW('Record'), ROOT('DataSet'));
								

								--------------------EXEC UPDATE IOU TRAN--------------------------
								EXEC spa.SetIOUTran @sXMLStr,'U',@pMainCompNo,@pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output
							
								IF @pErrCode > 0 BEGIN
								RAISERROR ('UPDATE IOU ERROR', 16, 1);
								END
								--------------------------------------------------------------------
							END
							ELSE IF ((SELECT wTransferTranType FROM @TranTable WHERE Update_Seq = @sLoopStart) = 'VOID')
							BEGIN
								
								DELETE FROM #sIOUUpdate

								INSERT INTO #sIOUUpdate
								SELECT TOP 1 IOU.*
								FROM dbo.eIOUTran IOU
								INNER JOIN 
								@TranTable tt
								ON IOU.RowID = tt.RowID
								AND tt.Update_Seq = @sLoopStart									

								UPDATE data SET 
									data.wRemark = ISNULL(tt.wRemark,data.wRemark)
									,data.wSysRemark = tt.wSysRemark
									,data.wUpdBy = @sUpdBy
									,data.wUpdDt = @sUpdDt
									,data.wAuthBy = @sAuthBy
									,data.wPeriodCodeIn = tt.wPeriodCodeIn
									,data.wDate = tt.wShiftDate
									,data.wShift = tt.wShift
									,data.wIsVoid = 'Y'
									,data.wCurDateTime = dateadd(millisecond,@sLoopStart,tt.wCurDateTime) 
									,data.wGuid = @pGUID 
								FROM #sIOUUpdate AS data
								INNER JOIN (
									SELECT tt.RowID
										,tt.wRemark
										,tt.wSysRemark
										,tt.wPeriodCodeIn
										,tt.wShiftDate
										,tt.wShift   
										,tt.wCurDateTime                                   
										,Dtl.*
									FROM @TranTable tt
									LEFT JOIN #sIOUTranDtl Dtl
										ON tt.DtlID = Dtl.DtlID
									WHERE Update_Seq = @sLoopStart
									) tt
									ON data.RowID = tt.RowID


  								SELECT @sXMLStr = (SELECT * 
								FROM #sIOUUpdate
								FOR XML RAW('Record'), ROOT('DataSet'));
								
								
								--------------------EXEC UPDATE IOU TRAN--------------------------
								EXEC spa.SetIOUTran @sXMLStr,'D',@pMainCompNo,@pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output
							
								IF @pErrCode > 0 BEGIN
								RAISERROR ('UPDATE IOU ERROR', 16, 1);
								END
								--------------------------------------------------------------------
							END
							ELSE
							BEGIN
								SET @sXMLStr = (
								SELECT
									0 AS RowID
									,tt.wCompNo AS wCompNo
									,(SELECT wCageCodeIn FROM mCage WHERE wCompNo = tt.wCompNo) AS wCageCodeIn
									,tt.wShiftDate AS wDate
									,dateadd(millisecond,@sLoopStart,tt.wCurDateTime) AS wCurDateTime
									,tt.wShift AS wShift
									,1 AS wCounter
									,CASE WHEN wTransferTranType = 'FROM' THEN Dtl.wTranType ELSE REPLACE(Dtl.wTranType,'O','R') END AS wTranType
									,tt.wType AS wIOUType
									,tt.wTranAgentCodeIn AS wAgentCodeIn
									,Dtl.wAgentCodeInRoll AS wAgentCodeInRoll
									--,wAgentStaff
									,@sCustomer AS wBorrower
									,ISNULL(Dtl.wOrgDate,tt.wCurDateTime) AS wOrgDate
									,tt.wRefNo AS wRefNo
									,tt.wCurrCode AS wCurrCode
									,tt.wAmount AS wAmount
									,0 AS wAmount_ToNew
									,ISNULL(Dtl.wCreditDay,0) AS wCreditDay
									,ISNULL(Dtl.wPenaltyRate,0) AS wPenaltyRate
									,Dtl.wConditionType AS wConditionType
									,tt.wRemark AS wRemark
									,'' AS wGuarantorCodeIn
									--,wChqCodeIn
									,CASE WHEN wTransferTranType = 'FROM' THEN 'O' ELSE 'C' END AS wStatus
									,CASE WHEN wTransferTranType = 'FROM' THEN NULL ELSE Convert(varchar(10),tt.wCurDateTime,120) END AS wLastSettleDate
									,0 AS wTotSetAmt
									--,wReferRID
									--,wLinkRefNo
									,tt.wPeriodCodeIn AS wPeriodCodeIn
									,@sUpdBy AS wUpdBy
									,@sUpdDt AS wUpdDt
									,Dtl.wReturnType AS wReturnType
									,@sAuthBy AS wAuthBy
									--,wConditionType
									--,wIsMthInterestIOU
									--,wAgentCodeInFroze
									--,wFrozeDt
									,tt.wPenalty AS wPenaltyRtnAmount
									--,wPenaltyRtnRid
									,@sCustomerRID AS wCustomerRid
									--,wVoidRid
									,'N' AS wIsVoid
									--,wCageTotal
									--,wGroupTotal
									--,wGroupAllTotal
									--,wEliteCodeIn
									,CASE WHEN wTransferTranType = 'FROM' THEN NULL ELSE @pCompNo END AS wSettleCompNo
									--,wSPIOURefNo
									,ISNULL(Dtl.wBadDebt,'N') AS wBadDebt
									,tt.wFxRateToHKD AS wFxRate
									,tt.wAmount * tt.wFxRateToHKD AS wAmountHKD
									,0 AS wAmount_ToNewHKD
									,0 AS wTotSetAmtHKD
									,tt.wPenalty * tt.wFxRate AS wPenaltyRtnAmountHKD
									--,wToken
									--,wIOUContractNo
									--,wIOUContractNoAgentCodeIn
									--,wCashIOUContractNo
									--,wSettleInstantTranNo
									,dateadd(millisecond,@sLoopStart,tt.wCurDateTime) AS wCheckOutDateTime
									,Dtl.wBPlayRefNo AS wBPlayRefNo
									--,wFBPlayRefNo
									,Dtl.wTelbSessionID AS wTelbSessionID
									,tt.wSysRemark AS wSysRemark
									,@pGUID AS wGuid

								FROM @TranTable tt
								LEFT JOIN #sIOUTranDtl  Dtl
								ON tt.DtlID = Dtl.DtlID
								WHERE Update_Seq = @sLoopStart								
								FOR XML RAW('Record'), ROOT('DataSet') )
								
								--------------------EXEC INSERT IOU TRAN--------------------------
								EXEC spa.SetIOUTran @sXMLStr,'I',@pMainCompNo,@pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output
							
								IF @pErrCode > 0 BEGIN
								RAISERROR ('UPDATE IOU ERROR', 16, 1);
								END

								--Fill RowID
								UPDATE tt SET tt.RowID = @sRowID FROM @TranTable tt WHERE Update_Seq = @sLoopStart

								--------------------------------------------------------------------

							END
						END	
						---------------------------------------------------------------------------------------------------------------		
						
						--------------------------------------------------SP IOU TRAN----------------------------------------------------
						IF ((SELECT wTransferType FROM @TranTable WHERE Update_Seq = @sLoopStart) = 'SPIOU')
						BEGIN

							IF ((SELECT wTransferTranType FROM @TranTable WHERE Update_Seq = @sLoopStart) = 'UPDATE')
							BEGIN

								DELETE FROM #sSPIOUUpdate

								INSERT INTO #sSPIOUUpdate
								SELECT TOP 1 SPIOU.*
								FROM dbo.eSpecialIOUTran SPIOU
								INNER JOIN 
								@TranTable tt
								ON SPIOU.RowID = tt.RowID
								AND tt.Update_Seq = @sLoopStart									

								UPDATE data SET 
									data.wRemark = tt.wRemark
									,data.wSysRemark = tt.wSysRemark
									,data.wUpdBy = @sUpdBy
									,data.wUpdDt = @sUpdDt
									,data.wAuthBy = @sAuthBy
								FROM #sSPIOUUpdate AS data
								INNER JOIN (
									SELECT tt.RowID
										,tt.wRemark
										,tt.wSysRemark
										,Dtl.*
									FROM @TranTable tt
									LEFT JOIN #sIOUTranDtl Dtl
										ON tt.DtlID = Dtl.DtlID
									WHERE Update_Seq = @sLoopStart
									) tt
									ON data.RowID = tt.RowID
									
  								SELECT @sXMLStr = (SELECT * 
								FROM #sSPIOUUpdate
								FOR XML RAW('Record'), ROOT('DataSet'));


								--------------------EXEC UPDATE Special IOU TRAN--------------------------

								EXEC spa.SetSpecialIOUTran @sXMLStr,'U',@pMainCompNo,@pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output
							
								IF @pErrCode > 0 BEGIN
								RAISERROR ('UPDATE SPECIAL IOU ERROR', 16, 1);
								END

								--------------------------------------------------------------------

							END
							ELSE IF ((SELECT wTransferTranType FROM @TranTable WHERE Update_Seq = @sLoopStart) = 'VOID')
							BEGIN
								
								DELETE FROM #sSPIOUUpdate

								INSERT INTO #sSPIOUUpdate
								SELECT TOP 1 SPIOU.*
								FROM dbo.eSpecialIOUTran SPIOU
								INNER JOIN 
								@TranTable tt
								ON SPIOU.RowID = tt.RowID
								AND tt.Update_Seq = @sLoopStart									

								UPDATE data SET 
									data.wRemark = ISNULL(tt.wRemark,data.wRemark)
									,data.wSysRemark = tt.wSysRemark
									,data.wUpdBy = @sUpdBy
									,data.wUpdDt = @sUpdDt
									,data.wAuthBy = @sAuthBy
									,data.wPeriodCodeIn = tt.wPeriodCodeIn
									,data.wDate = tt.wShiftDate
									,data.wShift = tt.wShift
									,data.wIsVoid = 'Y'
									,data.wCurDateTime = dateadd(millisecond,@sLoopStart,tt.wCurDateTime)
									,data.wGuid = @pGUID  
								FROM #sSPIOUUpdate AS data
								INNER JOIN (
									SELECT tt.RowID
										,tt.wRemark
										,tt.wSysRemark
										,tt.wPeriodCodeIn
										,tt.wShiftDate
										,tt.wShift 
										,tt.wCurDateTime
										,Dtl.*
									FROM @TranTable tt
									LEFT JOIN #sIOUTranDtl Dtl
										ON tt.DtlID = Dtl.DtlID
									WHERE Update_Seq = @sLoopStart
									) tt
									ON data.RowID = tt.RowID
									
  								SELECT @sXMLStr = (SELECT * 
								FROM #sSPIOUUpdate
								FOR XML RAW('Record'), ROOT('DataSet'));
								
								--------------------EXEC UPDATE Special IOU TRAN--------------------------
								EXEC spa.SetSpecialIOUTran @sXMLStr,'D',@pMainCompNo,@pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output
								
								IF @pErrCode > 0 BEGIN
								RAISERROR ('UPDATE SPECIAL IOU ERROR', 16, 1);
								END

								--------------------------------------------------------------------

							END
							ELSE
							BEGIN

									SET @sXMLStr = (
									SELECT
										0 AS RowID
										,tt.wCompNo AS wCompNo
										,(SELECT wCageCodeIn FROM mCage WHERE wCompNo = tt.wCompNo) AS wCageCodeIn
										,tt.wShiftDate AS wDate
										--,wLoanDateTime
										,dateadd(millisecond,@sLoopStart,tt.wCurDateTime) AS wCurDateTime
										--,wInputDateTime
										,CAST(Dtl.wCheckOutDateTime AS DATE) AS wCheckOutDateTime
										,(CAST (tt.wCurDateTime AS DATE)) AS wLoanDateTime
										,tt.wCurDateTime AS wInputDateTime
										,tt.wShift AS wShift
										,1 AS wCounter
										,tt.wType AS wType
										,CASE WHEN wTransferTranType = 'FROM' THEN Dtl.wTranType ELSE REPLACE(Dtl.wTranType,'O','R') END AS wTranType   
										,'IOU' AS wIOUType
										,Dtl.wSite AS wSite
										,Dtl.wBetLocation AS wBetLocation
										,tt.wTranAgentCodeIn AS wAgentCodeIn
										,'' AS wAgentCodeInRoll
										--,wAgentCodeInFroze
										--,wAgentStaff
										,'' AS wGuarantorCodeIn
										,@sCustomerRID AS wCustomerRid
										,ISNULL(Dtl.wOrgDate,tt.wCurDateTime) AS wOrgDate
										,tt.wRefNo AS wRefNo
										,tt.wCurrCode AS wCurrCode
										,tt.wFxRateToHKD AS wFxRate
										,Dtl.wAmountForeign AS wAmountForeign
										,tt.wAmount AS wAmount
										,ISNULL(Dtl.wCreditDay,0) AS wCreditDay
										,ISNULL(Dtl.wPenaltyRate,0) AS wPenaltyRate
										,tt.wRemark AS wRemark
										--,wChqCodeIn
										,CASE WHEN wTransferTranType = 'FROM' THEN 'O' ELSE 'C' END AS wStatus
										,CASE WHEN wTransferTranType = 'FROM' THEN NULL ELSE Convert(varchar(10),tt.wCurDateTime,120) END AS wLastSettleDate
										,0 AS wTotSetAmt
										--,wReferRID
										--,wLinkRefNo
										,tt.wPeriodCodeIn AS wPeriodCodeIn
										,Dtl.wReturnType AS wReturnType
										,Dtl.wConditionType AS wConditionType
										--,wIsMthInterestIOU
										,tt.wPenalty AS wPenaltyRtnAmount
										--,wPenaltyRtnRid
										,@sUpdBy AS wUpdBy
										,@sUpdDt AS wUpdDt
										--,wFrozeDt
										,@sAuthBy AS wAuthBy
										--,wGroupTotal
										--,wGroupAllTotal
										,'N' AS wIsVoid
										--,wVoidRid
										,CASE WHEN wTransferTranType = 'FROM' THEN NULL ELSE @pCompNo END AS wSettleCompNo
										,ISNULL(Dtl.wBadDebt,'N') AS wBadDebt
										,Dtl.wOperateRefNo AS wOperateRefNo
										,Dtl.wForeignRefNo AS wForeignRefNo
										,Dtl.wForeignTourNo AS wForeignTourNo
										,Dtl.wSettleCurrCode AS  wSettleCurrCode
										,Dtl.wFxRateHKD AS wFxRateHKD
										,tt.wAmount * tt.wFxRateToHKD AS wAmountHKD
										,0 AS wTotSetAmtHKD
										--,wToken
										,tt.wSysRemark AS wSysRemark
										,@pGUID AS wGuid

									FROM @TranTable tt
									LEFT JOIN #sIOUTranDtl  Dtl
									ON tt.DtlID = Dtl.DtlID
									WHERE Update_Seq = @sLoopStart								
									FOR XML RAW('Record'), ROOT('DataSet') )

								--------------------EXEC INSERT IOU TRAN--------------------------
								EXEC spa.SetSpecialIOUTran @sXMLStr,'I',@pMainCompNo,@pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output
							
								IF @pErrCode > 0 BEGIN
								RAISERROR ('UPDATE SPECIAL IOU ERROR', 16, 1);
								END

								--Fill RowID
								UPDATE tt SET tt.RowID = @sRowID FROM @TranTable tt WHERE Update_Seq = @sLoopStart

								--------------------------------------------------------------------

							END
						END
						---------------------------------------------------------------------------------------------------------------	

						--------------------------------------------------CAPITAL TRAN----------------------------------------------------
						IF ((SELECT wTransferType FROM @TranTable WHERE Update_Seq = @sLoopStart) = 'CAPITAL')
						BEGIN

						IF ((SELECT wTransferTranType FROM @TranTable WHERE Update_Seq = @sLoopStart) = 'UPDATE')
							BEGIN
  
								DELETE FROM #sCapitalUpdate

								INSERT INTO #sCapitalUpdate
								SELECT TOP 1 Capital.*
								FROM dbo.eCapitalTran Capital
								INNER JOIN 
								@TranTable tt
								ON Capital.RowID = tt.RowID
								AND tt.Update_Seq = @sLoopStart									

								UPDATE data SET 
									data.wRemark = tt.wRemark
									,data.wSysRemark = tt.wSysRemark
									,data.wUpdBy = @sUpdBy
									,data.wUpdDt = @sUpdDt
									,data.wAuthBy = @sAuthBy
								FROM #sCapitalUpdate data
								INNER JOIN (
									SELECT tt.RowID
										,tt.wRemark
										,tt.wSysRemark
										,Dtl.*
									FROM @TranTable tt
									LEFT JOIN #sCapitalTranDtl Dtl
										ON tt.DtlID = Dtl.DtlID
									WHERE Update_Seq = @sLoopStart
									) tt
									ON data.RowID = tt.RowID

									
  								SELECT @sXMLStr = (SELECT * 
								FROM #sCapitalUpdate
								FOR XML RAW('Record'), ROOT('DataSet'));
                            
								
								--------------------EXEC UPDATE CAPITAL TRAN--------------------------

								EXEC spa.SetCapitalTran @sXMLStr,'U',@pMainCompNo,@pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output

								IF @pErrCode > 0 BEGIN
								RAISERROR ('UPDATE CAPITAL TRAN ERROR', 16, 1);
								END

								--------------------------------------------------------------------

							END
							ELSE IF ((SELECT wTransferTranType FROM @TranTable WHERE Update_Seq = @sLoopStart) = 'VOID')
							BEGIN
  
								DELETE FROM #sCapitalUpdate

								INSERT INTO #sCapitalUpdate
								SELECT TOP 1 Capital.*
								FROM dbo.eCapitalTran Capital
								INNER JOIN 
								@TranTable tt
								ON Capital.RowID = tt.RowID
								AND tt.Update_Seq = @sLoopStart									

								UPDATE data SET 
									data.wRemark = tt.wRemark
									,data.wSysRemark = tt.wSysRemark
									,data.wUpdBy = @sUpdBy
									,data.wUpdDt = @sUpdDt
									,data.wAuthBy = @sAuthBy
									,data.wPeriodCodeIn = tt.wPeriodCodeIn
									,data.wDate = tt.wShiftDate
									,data.wShift = tt.wShift
									,data.wIsVoid = 'Y'
									,data.wCurDateTime = dateadd(millisecond,@sLoopStart,tt.wCurDateTime)    
									,data.wGuid = @pGUID                                
								FROM #sCapitalUpdate data
								INNER JOIN (
									SELECT tt.RowID
										,tt.wRemark
										,tt.wSysRemark
										,tt.wPeriodCodeIn
										,tt.wShiftDate
										,tt.wShift
										,tt.wCurDateTime                                      
										,Dtl.*
									FROM @TranTable tt
									LEFT JOIN #sCapitalTranDtl Dtl
										ON tt.DtlID = Dtl.DtlID
									WHERE Update_Seq = @sLoopStart
									) tt
									ON data.RowID = tt.RowID

									
  								SELECT @sXMLStr = (SELECT * 
								FROM #sCapitalUpdate
								FOR XML RAW('Record'), ROOT('DataSet'));
                            
								
								--------------------EXEC UPDATE CAPITAL TRAN--------------------------

								EXEC spa.SetCapitalTran @sXMLStr,'D',@pMainCompNo,@pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output

								IF @pErrCode > 0 BEGIN
								RAISERROR ('UPDATE CAPITAL TRAN ERROR', 16, 1);
								END

								--------------------------------------------------------------------

							END
							ELSE
							BEGIN
											
								SET @sXMLStr = (
								SELECT 
									0 AS RowID
									,tt.wCompNo AS wCompNo
									,(SELECT wCageCodeIn FROM mCage WHERE wCompNo = tt.wCompNo) AS wCageCodeIn
									,tt.wShiftDate AS wDate
									,DATEADD(MILLISECOND,@sLoopStart,tt.wCurDateTime) AS wCurDateTime
									,tt.wShift AS wShift
									,tt.wCurDateTime AS wOrgDate
									,CASE WHEN tt.wTransferTranType = 'FROM' THEN 'CR' ELSE 'CS' END AS wTranType
									,tt.wTranAgentCodeIn AS wAgentCodeIn
									,@sCustomer AS wDepositor
									,tt.wRefNo AS wRefNo
									,tt.wCurrCode AS wChipCode
									,tt.wAmount AS wAmount
									,ISNULL(Dtl.wAmount_ToNew,0) AS wAmount_ToNew
									,Dtl.wDayIssueInterest AS wDayIssueInterest
									,tt.wType AS wType
									,tt.wSysRemark AS wSysRemark
									,tt.wRemark AS wRemark
									,CASE WHEN tt.wTransferTranType = 'FROM' THEN 'C' ELSE 'O' END AS wStatus
									,NULL AS wLastSettleDate
									,0 AS wTotSetAmt
									,0 AS wGrpTotAmt
									,tt.wPeriodCodeIn AS wPeriodCodeIn 
									,1 AS wPrtPage
									,1 AS wPrtRow
									--,wLinkRefNo
									,@pGUID AS wGuid
									,@sUpdBy AS wUpdBy
									,@sUpdDt AS wUpdDt
									,CASE WHEN ag.wType = 'STORE' THEN 'N' ELSE wIsInternalTran END AS wIsInternal
									,'N' AS wIsInterest
									,'N' AS wInterestYearMth
									,@sAuthBy AS wAuthBy
									,@sCustomerRID AS wCustomerRid
									,Dtl.wRate AS wRate
									--,wIsIncludeCredit
									,NULL AS wVoidRid
									,Dtl.wIsVoid AS wIsVoid
									,Dtl.wIOURid AS wIOURid
									,Dtl.wIOUType AS wIOUType
									,Dtl.wIOURefNo AS wIOURefNo
									,NULL AS wFreezeType
									,Dtl.wOperateRefNo AS wOperateRefNo
									,Dtl.wForeignRefNo AS wForeignRefNo
									,Dtl.wForeignTourNo AS wForeignTourNo
									,tt.wCurrCode AS wCurrCode
									,tt.wFxRateToHKD AS wFxRate
									,Dtl.wAmountHKD AS wAmountHKD
									,ISNULL(Dtl.wAmount_ToNew,0) * tt.wFxRate AS wAmount_ToNewHKD
									,0 AS wTotSetAmtHKD
									, 0 AS wGrpTotAmtHKD
									--,wToken
									,Dtl.wMType AS wMType
									,Dtl.wBPlayRefNo AS wBPlayRefNo
									,Dtl.wFBPlayRefNo AS wFBPlayRefNo
									,Dtl.wTelbSessionID AS wTelbSessionID						
																
								FROM @TranTable tt
								LEFT JOIN #sCapitalTranDtl Dtl
								ON tt.DtlID = Dtl.DtlID
								INNER JOIN mAgent ag
								ON tt.wTranAgentCodeIn = ag.wAgentCodeIn
								WHERE Update_Seq = @sLoopStart
								FOR XML RAW('Record'), ROOT('DataSet') )												
								
								--------------------EXEC INSERT CAPITAL TRAN--------------------------
								EXEC spa.SetCapitalTran @sXMLStr,'I',@pMainCompNo,@pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output

								IF @pErrCode > 0 BEGIN
								RAISERROR ('UPDATE CAPITAL TRAN ERROR', 16, 1);
								END

								--Fill RowID
								UPDATE tt SET tt.RowID = @sRowID FROM @TranTable tt WHERE Update_Seq = @sLoopStart

								--------------------------------------------------------------------
							END
						END	
						---------------------------------------------------------------------------------------------------------------						
												
					END

					SET @sLoopStart = @sLoopStart + 1

				END							

			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN			
        		COMMIT
			END
		END

		-------------------------------- Run Result ---------------------------------

		INSERT INTO @Result
		SELECT TranID
		,tt.DtlID
		,wTranSeq
		,wTranSubSeq
		,wTransferTranType
		--------------------for Display only------------------------------
		,CASE WHEN wTransferTranType = 'VOID' THEN 'VOID' 
			WHEN wTransferTranType = 'UPDATE' THEN 'UPDATE' ELSE								
			CASE WHEN wTransferType = 'CHIP' AND tt.wType = 'B' THEN 
			CASE WHEN wTransferTranType = 'FROM' THEN 'CR' ELSE 'CS' END
				WHEN wTransferType = 'CHIP' AND tt.wType = 'I' THEN 
			CASE WHEN wTransferTranType = 'FROM' THEN 'ICR' ELSE 'ICS' END
				WHEN wTransferType = 'CASH' THEN
			CASE WHEN wTransferTranType = 'FROM' THEN 'CASHR' ELSE 'CASHS' END
				WHEN wTransferType IN ('IOU','SPIOU')   THEN
			CASE WHEN wTransferTranType = 'FROM' THEN IOUDtl.wTranType ELSE REPLACE(IOUDtl.wTranType,'O','R') END
				WHEN wTransferType = 'CAPITAL' AND tt.wType = 'M' THEN 
			CASE WHEN wTransferTranType = 'FROM' THEN 'MCR' ELSE 'MCS' END
				WHEN wTransferType = 'CAPITAL' AND tt.wType = 'H' THEN 
			CASE WHEN wTransferTranType = 'FROM' THEN 'HCR' ELSE 'HCS' END
				WHEN wTransferType = 'CAPITAL' AND tt.wType = 'F' AND sctd.wMType = 'IOU' THEN 
			CASE WHEN wTransferTranType = 'FROM' THEN 'FCR' ELSE 'FCS' END
				WHEN wTransferType = 'CAPITAL' AND tt.wType = 'F' AND sctd.wMType = 'F' THEN 
			CASE WHEN wTransferTranType = 'FROM' THEN 'FFCR' ELSE 'FFCS' END
				WHEN wTransferType = 'CAPITAL' AND tt.wType = 'F' AND sctd.wMType = 'Y' THEN 
			CASE WHEN wTransferTranType = 'FROM' THEN 'FYCR' ELSE 'FYCS' END
				WHEN wTransferType = 'CAPITAL' AND tt.wType = 'S' THEN 
			CASE WHEN wTransferTranType = 'FROM' THEN 'SCR' ELSE 'SCS' END
				WHEN wTransferType = 'CAPITAL' AND tt.wType = 'C' THEN 
			CASE WHEN wTransferTranType = 'FROM' THEN 'CCR' ELSE 'CCS' END
				WHEN wTransferType = 'CAPITAL' AND tt.wType = 'Y' THEN 
			CASE WHEN wTransferTranType = 'FROM' THEN 'YCR' ELSE 'YCS' END
				WHEN wTransferType = 'CAPITAL' AND tt.wType = 'O' THEN 
			CASE WHEN wTransferTranType = 'FROM' THEN 'OCR' ELSE 'OCS' END
			ELSE '' END 
		END 
		,wTransferType
		,tt.wType
		,tt.wRefNo
		,tt.RowID
		,wTranAgentCodeIn
		,ag1.wAgentCode AS wTranAgentCode
		,ag1.wAgentCode_Display AS wTranAgentCode_Display
		,ISNULL(tt.wIntAgentCodeIn,tt.wRelateAgentCodeIn) AS wRelateAgentCodeIn
		,ag2.wAgentCode AS wRelateAgentCode
		,tt.wCompNo
		,mc.wCName AS wCompCName
		,mc.wLocationGrp
		,tt.wCurrCode
		,wCurDateTime
		,tt.wRemark 
		,tt.wSysRemark 
		,wIsInternalTran
		,wAmount
		,tt.wAmount * tt.wFxRateToHKD AS wAmountHKD
		,tt.wFxRate
		,tt.wFxRateToHKD
		,wPenalty
		,wPenalty * tt.wFxRate AS wPenaltyHKD
		,wAction
		,@sCustomerRID AS wCustomerRID
		,@sCustomer AS wCustomer
		
		FROM @TranTable tt 
		INNER JOIN mCompany mc on tt.wCompNo = mc.wCompNo
		LEFT JOIN mAgent ag1 on tt.wTranAgentCodeIn = ag1.wAgentCodeIn
		LEFT JOIN mAgent ag2 on ISNULL(tt.wIntAgentCodeIn,tt.wRelateAgentCodeIn) = ag2.wAgentCodeIn
		LEFT JOIN #sIOUTranDtl IOUDtl on tt.DtlID = IOUDtl.DtlID
		LEFT JOIN dbo.#sCapitalTranDtl sctd ON tt.DtlID = sctd.DtlID

		IF (@pRtnTable = 'Y' OR @pTryRun = 'Y')
		BEGIN
			SELECT * FROM @Result
			WHERE wAction = 'Y'
			ORDER BY  TranID,DtlID, wTranSeq, wTranSubSeq 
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
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage) + 'ABX';
		
        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
            ROLLBACK;
		END
        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
    END CATCH

    EXEC sp_xml_removedocument @sDocHandle

	IF object_id('tempdb..#sTransferModel') IS NOT NULL
		DROP TABLE #sTransferModel	
	IF object_id('tempdb..#sTransferModelDtl') IS NOT NULL
		DROP TABLE #sTransferModelDtl	
	IF object_id('tempdb..#sChipTranDtl') IS NOT NULL
		DROP TABLE #sChipTranDtl	
	IF object_id('tempdb..#sIOUTranDtl') IS NOT NULL
		DROP TABLE #sIOUTranDtl	
	IF OBJECT_ID('tempdb..#sCapitalTranDtl') IS NOT NULL
		DROP TABLE #sCapitalTranDtl	
	IF object_id('tempdb..#AutoFindCompNoTable') IS NOT NULL
		DROP TABLE #AutoFindCompNoTable	
	IF object_id('tempdb..#NoEqualCompNoTable') IS NOT NULL
		DROP TABLE #NoEqualCompNoTable	
	IF object_id('tempdb..#InternalTranTable') IS NOT NULL
		DROP TABLE #InternalTranTable	
	IF object_id('tempdb..#sCustomerUpdate') IS NOT NULL
		DROP TABLE #sCustomerUpdate	
	IF object_id('tempdb..#sCustomerChipTranDtl') IS NOT NULL
		DROP TABLE #sCustomerChipTranDtl	
	IF object_id('tempdb..#sChipUpdate') IS NOT NULL
		DROP TABLE #sChipUpdate	
	IF object_id('tempdb..#sCapitalUpdate') IS NOT NULL
		DROP TABLE #sCapitalUpdate	
	IF object_id('tempdb..#sIOUUpdate') IS NOT NULL
		DROP TABLE #sIOUUpdate	
	IF object_id('tempdb..#sSPIOUUpdate') IS NOT NULL
		DROP TABLE #sSPIOUUpdate


END
GO
