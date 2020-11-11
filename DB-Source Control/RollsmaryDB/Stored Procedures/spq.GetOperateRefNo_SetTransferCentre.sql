SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOperateRefNo_SetTransferCentre]
(

	/*
		版面:綜合理財,綜合借貸,月結出佣,B數結算,RollBack,月息派發
	*/


	@pXML			XML,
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
		,wStoreType				VARCHAR(10)	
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
  		,wRemark				NVARCHAR(1500)
		,wSysRemark				NVARCHAR(1500)      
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

											--INSERT INTO @RunCheckPoint VALUES (17) -- 解凍卡出M 記錄
											--INSERT INTO @RunCheckPoint VALUES (0) -- Xml 原資料 + 填回後資料
											--INSERT INTO @RunCheckPoint VALUES (15) -- 解凍M 記錄
											--INSERT INTO @RunCheckPoint VALUES (11) -- 需要解凍 記錄
											--INSERT INTO @RunCheckPoint VALUES (10) -- 指定公司 提款 記錄
											--INSERT INTO @RunCheckPoint VALUES (1) -- 公司為零 記錄
											--INSERT INTO @RunCheckPoint VALUES (2) -- 計算公司零後 交易數據
											--INSERT INTO @RunCheckPoint VALUES (3) -- 公司不等於現場 記錄
											--INSERT INTO @RunCheckPoint VALUES (4) -- 計算公司不等於現場後 交易數據
											--INSERT INTO @RunCheckPoint VALUES (5) -- 起始交易數據
											--INSERT INTO @RunCheckPoint VALUES (9) -- 本館提款總數
											--INSERT INTO @RunCheckPoint VALUES (12) -- 需要修正數據源	
											--INSERT INTO @RunCheckPoint VALUES (13) -- 修正後數據源	
											--INSERT INTO @RunCheckPoint VALUES (6) -- 需要內部交易數據
											--INSERT INTO @RunCheckPoint VALUES (14) -- 調整完1蚊雞後,需要內部交易數據
											--INSERT INTO @RunCheckPoint VALUES (7) -- 計算內部交易後 交易數據	
											
											--INSERT INTO @RunCheckPoint VALUES (8) -- 海外營運回M 後自動轉帳到 海外卡|營運卡
											--INSERT INTO @RunCheckPoint VALUES (16) -- 暫存未取 自動轉帳到 海外卡|營運卡

											--INSERT INTO @RunCheckPoint VALUES (1000) -- 最後detail

											/***************************************************************************/

											/*
											
												-- FxRate | FxRateToHKD
												From Record -- Amount * FxRate = To CurrCode Amount | Amount * FxRateToHKD = HKD Amount
												To Record -- FxRate should be 1 

												** FxRate 如果係FROM RECORD 作用為轉換成TO RECORD 貨幣

												*** TranID = 200 系統解凍
												*** TranID = 300 營運海外 M 存回
												*** TranID = 400 暫存未取
												*** TranID = 500 系統解凍存卡

											*/

											/****************************************************************************
												SetTransferCentre Flow

												--讀取XML DATA
												結構為
												#sTransferModel		Header
												#sTransferModelDtl	Detail 以FROM | TO | UPDATE 作為行動
												#sChipTranDtl		對應Detail之附加資料
												#sIOUTranDtl		對應Detail之附加資料

												--計算新增存卡數

												--Validation BPlay,Operate,Foreign									--2015-10-28

												--填回IOU 數據

												--如果回M 有凍結 自動解凍存卡											--2016-06-24

												--Chip I 存單提取CASH 時如不是整單需要加入 新存單					
												同時UDPATE 原本數據金額為總數

												--CAPITAL 提取CASH 時如不是整單需要加入 新存單							'H','M'
												同時UDPATE 原本數據金額為總數
																								
												--CASH 回M 要先存卡 後 提卡回M										--2015-10-23 JAY 指示拎走

												--data checking
												
												--如果回海外 OR 營運單,需要自動轉帳到 海外卡 / 營運卡

												--提凍M 要按mAgentBal 搵對應COMPNO									--2016-02-03

												--回M 如該M 被凍, 要加入 提凍M卡 > 存股東								--2015-10-23
																		
												--調整指定公司提款 先取STORE 後取WIN									--2015-10-22																		
																																			
												--Chip B 如wCompno = 0 自動查找最大存卡公司													
													@sSearchOverSea = 'Y' 跨區
													查找次序 同區 STORE > 同區 WIN > 跨區 WIN							--2015-10-20

												--Chip B 如指定 CompNo 要先提 SOTRE 後提WIN							--2015-10-20
																								

												--檢查COMPNO 不等於MAIN COMPNO, 加入對應記錄作之後內部交易
												
												--data checking
												
												--加入內部交易數據
												
												--進行交易
											

											==新加入=====================================================================
											2015-10-21
											--Not enough Credit Check
											1.總提款 轉換成HKD 不能大於 (總存款 - 總凍結)(轉HKD) + 可負數(HKD)
											2.非可負數卡,各場提卡後不能有負數
											
											2015-10-23
											-- 拎走 CASH > IOU 自動先存卡 後 提卡回M

											2015-10-23
											--回M 如該M 被凍, 要加入 提凍M卡 > 存股東
											--次序為先凍先解

											2015-10-28
											--Validation BPlay,Operate,Foreign 
												
											2015-11-17
											--Validation 提存單額必須先回綁定M單

											2015-11-18
											--Skip Recal AgentIOU 因為CALL 幾次會好慢, 所以SKIP完最後Transfer Centre CALL

											2015-12-14
											--ph01 join ph02

											2016-02-03
											--凍M 提取需要按mAgentBal 查找結存提取...

											--------------------------------------------------------------------------------------------
											2016-03-16
											--海外廳內部卡交易修改

											澳洲	匯率	用途
											墨1			月RATE(澳兌港匯率7, 或8 )	澳門和澳洲飛數  , 回澳幣M, 回澳幣息
											墨2			日RATE(澳兌港, 港兌澳)		澳門和澳洲飛數  , 日常兌換
											墨3			日RATE(人兌港)				澳門和澳洲飛數  , 回人民幣M, 回人民幣息
											RATE		日RATE(澳兌人, 人兌澳)		澳洲當地貨幣互相兌換
		
											韓國	匯率	用途
											韓國11		月RATE(韓兌港匯率100 )		澳門和韓國飛數  , 回韓幣M, 回韓幣息
											韓國10		日RATE(韓兌港, 港兌韓)		澳門和韓國飛數  ,日常兌換
											RATE		日RATE(韓兌人, 人兌韓)		韓國當地貨幣互相兌換
		
											菲律賓	匯率	用途
											馬濠1		日RATE						澳門和馬尼拉COD飛數
											馬晨1		日RATE						澳門和馬尼拉晨麗飛數
											卡11			日RATE						澳門和卡卡灣飛數
											--------------------------------------------------------------------------------------------

											2016-04-14
											--暫存未取 自動轉帳到 海外卡|營運卡

											2016-06-24
											--回M 如果有HOLD 卡, 自動解凍

											****************************************************************************/
	
	DECLARE		
		@pMainCompNo			INT	= 0,
		@pMainShiftDate			DATE,
		@pMainShift				CHAR(1),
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
		@sCustomerRID			BIGINT,
		@sCustomer				NVARCHAR(50),
		@sSearchOverSea			CHAR(1) = 'N',		-- CompNo 0 Search Oversea
		@sCanVoid				CHAR(1) = 'N',
		@sRemark				NVARCHAR(500) = '',
		@sSMSRemark				NVARCHAR(1500) = '',
		@sCheckGuid				CHAR(1) = 'N',		-- Pass by Client If Y check duplicate GUID
		@sRateBase				CHAR(1) = 'D',		-- Date Rate | Month Rate 決定過數卡
		@sType					VARCHAR(10) = ''	-- C_TO_W | W_TO_C Type in eTransferCentre
				

    SET @sBeginTranCount = @@trancount;

    SELECT @pErrCode = 0, @pErrMsg = '';

	----------- OverSea Transfer Maping Table ------------
	DECLARE @sOSTransferMap TABLE (wAgentCode NVARCHAR(50), wLocationGrp VARCHAR(15), wCompNo varchar(50),wRateBase varchar(10),wAgentCodeIn VARCHAR(14),wExchangeCurrCode VARCHAR(30))

	INSERT INTO @sOSTransferMap
	SELECT N'卡11' AS wAgentCode,'philip02' AS wLocationGrp,'30' AS wCompNo, 'D,M' AS wRateBase,'',''
	UNION SELECT N'馬晨1' AS wAgentCode,'philip02' AS wLocationGrp,'33,34,38' AS wCompNo, 'D,M' AS wRateBase,'',''
	UNION SELECT N'馬濠1' AS wAgentCode,'philip02' AS wLocationGrp,'36,37' AS wCompNo, 'D,M' AS wRateBase,'',''
	UNION SELECT N'韓國11' AS wAgentCode,'kor01' AS wLocationGrp,'' AS wCompNo, 'M' AS wRateBase,'',''
	UNION SELECT N'韓國10' AS wAgentCode,'kor01' AS wLocationGrp,'' AS wCompNo, 'D' AS wRateBase,'',''
	UNION SELECT N'墨1' AS wAgentCode,'aust01' AS wLocationGrp,'' AS wCompNo, 'M' AS wRateBase,'',''

	UNION SELECT N'墨2' AS wAgentCode,'aust01' AS wLocationGrp,'' AS wCompNo, 'D' AS wRateBase,'','HKD,HKD'
	UNION SELECT N'墨2' AS wAgentCode,'aust01' AS wLocationGrp,'' AS wCompNo, 'D' AS wRateBase,'','HKD,AUD'	
	UNION SELECT N'墨2' AS wAgentCode,'aust01' AS wLocationGrp,'' AS wCompNo, 'D' AS wRateBase,'','AUD,HKD'

	UNION SELECT N'墨3' AS wAgentCode,'aust01' AS wLocationGrp,'' AS wCompNo, 'D' AS wRateBase,'','CNY,CNY'
	UNION SELECT N'墨3' AS wAgentCode,'aust01' AS wLocationGrp,'' AS wCompNo, 'D' AS wRateBase,'','CNY,HKD'
	UNION SELECT N'墨3' AS wAgentCode,'aust01' AS wLocationGrp,'' AS wCompNo, 'D' AS wRateBase,'','HKD,CNY'

	UNION SELECT N'墨3' AS wAgentCode,'aust01' AS wLocationGrp,'' AS wCompNo, 'D' AS wRateBase,'','CNY,AUD'
	UNION SELECT N'墨3' AS wAgentCode,'aust01' AS wLocationGrp,'' AS wCompNo, 'D' AS wRateBase,'','AUD,CNY'

	UPDATE osm SET osm.wAgentCodeIn = ag.wAgentCodeIn FROM @sOSTransferMap osm INNER JOIN dbo.mAgent ag ON osm.wAgentCode = ag.wAgentCode AND ag.wType = 'STORE'
	
	----------------------------------------------------------------------------------------------------------
    
    EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
    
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
		,wSearchOverSea CHAR(1)
		,wRemark		NVARCHAR(500)
		,wSMSRemark		NVARCHAR(1500)
		,wCheckGuid	    CHAR(1)
		,wRateBase		VARCHAR(1)		-- D | M
		,wType			VARCHAR(10)		-- C_TO_W | W_TO_C
    );

	SELECT	@pMainCompNo = wMainCompNo, 
			@pCompNo = wCompNo, 
			@sUpdBy = wUpdBy, 
			@sAuthBy = wAuthBy, 
			@sSearchOverSea = ISNULL(wSearchOverSea,'N'),
			@sRemark = wRemark,
			@sSMSRemark = wSMSRemark,
			@sCheckGuid = ISNULL(wCheckGuid,'N'),
			@sRateBase = ISNULL(wRateBase,'D'),
			@sType = ISNULL(wType,'')
		FROM #sTransferModel;

	-- For Update eTransferCentre
	SELECT @pMainShiftDate = cs.wDate, @pMainShift = cs.wShift
		FROM dbo.eCompShift cs 
		WHERE cs.wCompNo=@pMainCompNo and cs.wComplete=0 

	SET @sUserLineGrp = (SELECT wLineGrp FROM dbo.mUsr WHERE RowID = (SELECT TOP 1 wUpdBy FROM #sTransferModel) );

	--如果其他SP CALL 會有GUID EG..Bplay, Mth End
	--2016-0229 因為CLIENT 都會PASS GUID 所以修改
	SET @sCanVoid = @sCheckGuid --CASE WHEN ISNULL(@pGUID,'') = '' THEN 'Y' ELSE 'N' END
    

  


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
		,wRemark				NVARCHAR(1500)
		,wSysRemark				NVARCHAR(1500)
		,wLocationGrp			VARCHAR(15) 
		,wChipStoreType			VARCHAR(10)		--Special with split Store | Win
    );
	
	-- Del Not Run TestData
	DELETE FROM #sTransferModelDtl where RunData = 'N';
	
	-- Update wFxRateToHKD if Null	
	UPDATE #sTransferModelDtl SET wFxRateToHKD = wFxRate WHERE ISNULL(wFxRateToHKD,0) = 0

	-- Update wFxRateToHKD if Null	
	UPDATE #sTransferModelDtl SET wPenalty = 0 WHERE ISNULL(wPenalty,0) = 0
		 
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
		wStoreType				VARCHAR(10),
		wIOURefNo				VARCHAR(20),
		wTtlAmt					NUMERIC(18,4),			-- For Cal 部份還單
		wRefNoOrg				VARCHAR(20),			-- For Cal 部份還單
		wCashChip_ToNew			NUMERIC(18,4)	-- For Cal 部份還單
    )

	
	UPDATE tdd SET tdd.wChipStoreType = dtl.wStoreType FROM  #sTransferModelDtl tdd INNER JOIN #sChipTranDtl dtl ON tdd.DtlID = dtl.DtlID WHERE tdd.wTransferType = 'CHIP' AND tdd.wType = 'B' 

	-- Update wChipStoreType
	UPDATE #sTransferModelDtl SET wChipStoreType = 'STORE_C' WHERE wTransferType = 'CHIP' AND wType = 'B' AND wTransferTranType = 'FROM' AND wChipStoreType = ''
	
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
		wReturnType				VARCHAR(10),
		wTranType				VARCHAR(5),
		wAgentCodeInRoll		VARCHAR(14),
		wCreditDay				INT,
		wPenaltyRate			NUMERIC(18,4),
		wBadDebt				VARCHAR(1),
		wBPlayRefNo				VARCHAR(20),
		wConditionType			VARCHAR(10),
		wOrgDate				DATETIME,
		wSettleCurrCode			VARCHAR(3),
		wCheckOutDateTime		DATETIME,
		wFxRateHKD				NUMERIC(12, 6),
		wAmountForeign			NUMERIC(18, 4),
		wOperateRefNo			VARCHAR(20),
		wForeignTourNo			VARCHAR(20),
		wForeignRefNo			VARCHAR(20),
		wSite					NVARCHAR(15),
		wBetLocation			NVARCHAR(50),
		wTelbSessionID			VARCHAR(50),
		wTelebetRid				BIGINT,
		wTelebetSessionID		BIGINT,
		wRollSource				VARCHAR(15),
		wIOUContractNo			NVARCHAR(50),
		wCashIOUContractNo		NVARCHAR(50),
		wRateType				CHAR(1),
		wHoldStoreRate			NUMERIC(12,6),
		wMaxIOUHoldAmt			NUMERIC(18,4),
		wCreditAgentCodeIn		VARCHAR(14)
    )

	SELECT * INTO #sCapitalTranDtl
    FROM OPENXML (@sDocHandle, 'DataSet/CapitalTranDtl', 1)
	WITH (

		-- Tran Header
		DtlID					INT,
		wOperateRefNo			VARCHAR(20),
		wForeignRefNo			VARCHAR(20),
		wBPlayRefNo				VARCHAR(20),
		wForeignTourNo			VARCHAR(20),

		wOrgDate				DATETIME,		
		wInsertDate				DATETIME,
		wDayIssueInterest		SMALLINT,

		wRate					NUMERIC(12,6),

		wIOURefNo				VARCHAR(15),
		wIOURid					BIGINT,
		wIOUType				VARCHAR(10),	
		wMType					VARCHAR(10),

		wTtlAmt					NUMERIC(18,4),		
		wRefNoOrg				VARCHAR(20),			-- For Cal 部份還單
		wAmount_ToNew			NUMERIC(18,4),
		wTelbSessionID			VARCHAR(50),
		wTelebetRid				BIGINT,
		wTelebetSessionID		BIGINT
    )

	--Keep Agent Bal Log-------------------------------------------------------------------------------------------
	DECLARE         	
	@sAgentBal_Log NVARCHAR(MAX)
			  
	SET @sAgentBal_Log = (SELECT
	ab.wAgentCodeIn
	,ab.wCompNo
	,mc.wCName
	,ab.wCurrCode
	,ab.wStoreCashChip
	,ab.wHoldChipAmt
	,ab.wChip_Store  
	,ab.wChip_Win                              
	FROM #sTransferModelDtl tdd 
	INNER JOIN dbo.mAgentBal ab
	on ab.wAgentCodeIn = tdd.wAgentCodeIn
	INNER JOIN dbo.mCompany mc
	ON ab.wCompNo = mc.wCompNo
	ORDER BY ab.wAgentCodeIn,ab.wCurrCode,ab.wCompNo
	FOR XML RAW('AgentBal')
	)

	---------------------------------------------------------------------------------------------

	--CheckPoint 0
	IF (SELECT COUNT(1) FROM @RunCheckPoint WHERE  CheckPointNum = 0) > 0 BEGIN
		SELECT N'Xml 原資料' AS RecordMark, * FROM #sTransferModel;
		SELECT N'Xml 原資料' AS RecordMark, * FROM #sTransferModelDtl;
		SELECT N'Xml Chip Dtl 原資料' AS RecordMark, * FROM #sChipTranDtl;
		SELECT N'Xml IOU Dtl 原資料' AS RecordMark, * FROM #sIOUTranDtl;
		SELECT N'Xml Capital Dtl 原資料' AS RecordMark, * FROM #sCapitalTranDtl;
	END
  
	--調整誤差--提款為小數-------------------------------------------------------------------------------
	UPDATE #sTransferModelDtl SET wAmount = ROUND(wAmount,0) 
	WHERE wTransferTranType = 'FROM' AND wTransferType = 'CHIP' AND wType ='B' AND wCompNo = 0

	--計算新增存卡數----------------------------------------------------------------------------
	SELECT tddTo.wAgentCodeIn,tddTo.wCompNo,tddTo.wCurrCode,tddTo.wAmount 
	INTO #sTransferChipAmount
	FROM #sTransferModelDtl tddFm
	INNER JOIN (SELECT TranID,wAgentCodeIn,wCompNo,wCurrCode,wAmount AS wAmount FROM #sTransferModelDtl WHERE wTransferTranType = 'TO' AND wTransferType = 'CHIP' AND wType ='B' ) tddTo
	ON tddFm.wTransferTranType = 'FROM'
	AND tddFm.wTransferType IN ('CASH','CAPITAL')
	AND tddFm.TranID = tddTo.TranID
	AND tddFm.wAgentCodeIn = tddTo.wAgentCodeIn
	GROUP BY tddTo.wAgentCodeIn,tddTo.wCompNo,tddTo.wCurrCode,tddTo.wAmount

	--計算轉帳後數,用作調整誤差--存款為小數--------------------------------------------------------------------------
	;WITH cteResultTransferAmount AS (
	SELECT tddTo.TranID,tddTo.wCurrCode, ROUND(tddTo.wAmount,0) AS wAmount
	FROM #sTransferModelDtl tddFm
	INNER JOIN (SELECT TranID,wAgentCodeIn,wCompNo,wCurrCode,wAmount AS wAmount FROM #sTransferModelDtl WHERE wTransferTranType = 'TO' AND ((wTransferType = 'CHIP' AND wType ='B') OR wTransferType = 'CASH') ) tddTo
	ON tddFm.wTransferTranType = 'FROM'
	AND tddFm.wTransferType = 'CHIP'
	AND tddFm.wType = 'B'
	AND tddFm.TranID = tddTo.TranID
	GROUP BY tddTo.TranID,tddTo.wCurrCode,tddTo.wAmount)

	SELECT IDENTITY(INT) AS TmpID, cteResultTransferAmount.TranID, cteResultTransferAmount.wCurrCode, SUM(cteResultTransferAmount.wAmount) AS wAmount
	INTO #sResultTransferAmount
	FROM cteResultTransferAmount
	GROUP BY cteResultTransferAmount.TranID, cteResultTransferAmount.wCurrCode

	----------------------------------------------------------------------------------------------------------------
	--Validation BPlay,Operate,Foreign----------------------------------------------------------
	IF ((SELECT COUNT(1) FROM #sCapitalTranDtl Dtl
		INNER JOIN #sTransferModelDtl tdd
		ON tdd.DtlID = Dtl.DtlID
		AND tdd.wTransferTranType = 'TO'
		WHERE isnull(Dtl.wOperateRefNo, '') != ''
			OR isnull(Dtl.wForeignRefNo, '') != ''
			OR isnull(Dtl.wBPlayRefNo, '') != ''	
		)  > 0)
	BEGIN
		DECLARE
		@sOperateRefNo VARCHAR(20),
		@sForeignRefNo VARCHAR(20),
		@sBPlayRefNo VARCHAR(20)

		SELECT @sOperateRefNo = wOperateRefNo
			   ,@sForeignRefNo = wForeignRefNo
		  	   ,@sBPlayRefNo = wBPlayRefNo 
		FROM #sCapitalTranDtl
		WHERE isnull(wOperateRefNo, '') != ''
			OR isnull(wForeignRefNo, '') != ''
			OR isnull(wBPlayRefNo, '') != ''

		-- Validation Operate-------------------------------------
		IF ISNULL(@sOperateRefNo, '') != '' BEGIN
		  	DECLARE @sOpNewDbFlow  VARCHAR(1);
			/*
			  --取得營運是否用New Db Flow，用於Check RollsMary用到的Operate table是否用New Db
			   --Y 在Data Info從RollsMary_Operate db取得來Check
			   --N 直接Check Operate相關的table
			*/
			SET @sOpNewDbFlow =  dbo.fnGetIsOpNewDbFlow();

			IF ISNULL(@sOpNewDbFlow,'') <>  'Y'
			BEGIN
				WITH cteAllOperateTran AS (
				    SELECT eot.RowID, eot.wRefNo FROM dbo.eOperateTran AS eot
				    -- UNION ALL
				    -- SELECT vot.RowID, vot.wRefNo FROM arch.vwOperateTran AS vot
				),
				cteAllOperateTranDtl AS (
				    SELECT eotd.wOperateTranRID, eotd.wStatusOperate, eotd.wStatusPlace FROM dbo.eOperateTranDtl AS eotd
				    -- UNION ALL
				    -- SELECT votd.wOperateTranRID, votd.wStatusOperate, votd.wStatusPlace FROM arch.vwOperateTranDtl AS votd
			     )
				SELECT @pErrCode = CASE WHEN COUNT(*) = 0 THEN 1201 ELSE 0 END
					  ,@pErrMsg = CASE WHEN COUNT(*) = 0 THEN N'Invalid Operate Ref#. 營運編號不存在/已取消/已離場/已結算' ELSE '' END
				FROM 
					cteAllOperateTran ot 
					INNER JOIN cteAllOperateTranDtl otd
					ON ot.RowID = otd.wOperateTranRID				
				WHERE ot.wRefNo = @sOperateRefNo     
					AND (otd.wStatusOperate <= 5 OR (otd.wStatusOperate = '6' AND otd.wStatusPlace = '1'))
			END

		END
  
		-- Validation Foreign-------------------------------------      
		IF ISNULL(@sForeignRefNo, '') != '' AND @pErrCode = 0 BEGIN
    		DECLARE @sCntInvalidForeignRefNo INT = 1;

			WITH cteAllForeignTran AS (
				SELECT eft.RowID, eft.wRefNo FROM dbo.eForeignTran AS eft
				UNION ALL
				SELECT vft.RowID, vft.wRefNo FROM arch.vwForeignTran AS vft
			),
			cteAllForeignTranDtl AS (
				SELECT eftd.wForeignTranRID, eftd.wStatusForeign, eftd.wStatusPlace FROM dbo.eForeignTranDtl AS eftd
				UNION ALL
				SELECT vftd.wForeignTranRID, vftd.wStatusForeign, vftd.wStatusPlace FROM arch.vwForeignTranDtl AS vftd
			)
			SELECT
        		@sCntInvalidForeignRefNo = COUNT(*)
			FROM
				cteAllForeignTran ft 
				INNER JOIN cteAllForeignTranDtl ftd 
				ON ft.RowID = ftd.wForeignTranRID				
			WHERE ft.wRefNo = @sForeignRefNo    
				AND (ftd.wStatusForeign <= 5 OR (ftd.wStatusForeign = '6' AND ftd.wStatusPlace = '1'))

			IF @sCntInvalidForeignRefNo = 0 BEGIN
				SET @pErrCode = 1202				
				SET @pErrMsg = N'Invalid Foreign Ref#. 海外編號不存在/已取消/已離場/已結算'
			END
	
			IF (@pErrCode = 0)
			BEGIN
				WITH cteAllForeignTran AS (
				    SELECT eft.RowID, eft.wRefNo FROM dbo.eForeignTran AS eft
				    UNION ALL
				    SELECT vft.RowID, vft.wRefNo FROM arch.vwForeignTran AS vft
			     ),
				cteAllForeignTranDtl AS (
				    SELECT eftd.wForeignTranRID FROM dbo.eForeignTranDtl AS eftd
				    UNION ALL
				    SELECT vftd.wForeignTranRID FROM arch.vwForeignTranDtl AS vftd
			     )
				SELECT
        			@sCntInvalidForeignRefNo = COUNT(*)
				FROM
					cteAllForeignTran ft 
					INNER JOIN cteAllForeignTranDtl ftd 
					ON ft.RowID = ftd.wForeignTranRID
					INNER JOIN #sCapitalTranDtl ctd
					ON ft.wRefNo = ctd.wForeignRefNo 
					INNER JOIN #sTransferModelDtl tdd
					ON tdd.DtlID = ctd.DtlID
				WHERE			
					ft.wRefNo = @sForeignRefNo 
					AND ftd.wAgentCodeIn = tdd.wAgentCodeIn

				IF @sCntInvalidForeignRefNo = 0 BEGIN
					SET @pErrCode = 1203
					SET @pErrMsg = N'Invalid Foreign Ref#. 該海外單不屬於此戶口'
				END
			END

		END  	    
  
        -- Validation BPlay-------------------------------------      
		IF ISNULL(@sBPlayRefNo, '') != '' AND @pErrCode = 0 BEGIN
    		DECLARE @sCntInvalidBPlayRefNo INT = 1;
			 WITH cteAllBPlayTran AS
			 (
				SELECT ebpt.RowID, ebpt.wRefNo FROM dbo.eBPlayTran AS ebpt
				UNION ALL
				SELECT vbpt.RowID, vbpt.wRefNo FROM arch.vwBPlayTran AS vbpt
			 ),
				 cteAllBplayTranDtl AS
			 (
				SELECT ebptd.wBPlayTranRID, ebptd.wStatusBPlay, ebptd.wStatusPlace FROM dbo.eBPlayTranDtl AS ebptd
				UNION ALL
				SELECT vbptd.wBPlayTranRID, vbptd.wStatusBPlay, vbptd.wStatusPlace FROM arch.vwBPlayTranDtl AS vbptd
			 )
			 SELECT @sCntInvalidBPlayRefNo = COUNT(*)
			 FROM cteAllBPlayTran bt
			 INNER JOIN cteAllBplayTranDtl btd ON bt.RowID = btd.wBPlayTranRID
			 WHERE bt.wRefNo = @sBPlayRefNo
				  AND (   btd.wStatusBPlay <= 5
						OR (	 btd.wStatusBPlay = '6'
							  AND btd.wStatusPlace = '1'
					  )
					 );

			IF @sCntInvalidBPlayRefNo = 0 BEGIN
				SET @pErrCode = 1204				
				SET @pErrMsg = N'Invalid BPlay Ref#. B數編號不存在/已取消/已離場/已結算'
			END
					
			IF (@pErrCode = 0)
			BEGIN
				WITH cteAllBPlayTran AS (
				    SELECT ebpt.RowID, ebpt.wRefNo FROM dbo.eBPlayTran AS ebpt
				    UNION ALL 
				    SELECT vbpt.RowID, vbpt.wRefNo FROM arch.vwBPlayTran AS vbpt
			     ),
				cteAllBplayTranDtl AS
				(
				    SELECT ebptd.wBPlayTranRID, ebptd.wAgentCodeIn FROM dbo.eBPlayTranDtl AS ebptd
				    UNION ALL
				    SELECT vbptd.wBPlayTranRID, vbptd.wAgentCodeIn FROM arch.vwBPlayTranDtl AS vbptd
			     )
				SELECT
        			@sCntInvalidBPlayRefNo = COUNT(*)
				FROM
					cteAllBPlayTran bt 
					INNER JOIN cteAllBplayTranDtl btd 
					ON bt.RowID = btd.wBPlayTranRID
					INNER JOIN #sCapitalTranDtl ctd
					ON bt.wRefNo = ctd.wBPlayRefNo 
					INNER JOIN #sTransferModelDtl tdd
					ON tdd.DtlID = ctd.DtlID				
				WHERE bt.wRefNo = @sBPlayRefNo 
					AND btd.wAgentCodeIn = tdd.wAgentCodeIn

				IF @sCntInvalidBPlayRefNo = 0 BEGIN
					SET @pErrCode = 1205
					SET @pErrMsg = N'Invalid BPlay Ref#. 該B數單不屬於此戶口'
				END
			END          
		
		END

	END

	

    EXEC sys.sp_xml_removedocument @sDocHandle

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
	IF OBJECT_ID('tempdb..#sTransferChipAmount') IS NOT NULL
		DROP TABLE #sTransferChipAmount
	IF OBJECT_ID('tempdb..#sResultTransferAmount') IS NOT NULL
		DROP TABLE #sResultTransferAmount
	IF OBJECT_ID('tempdb..#sIOUResultTransferAmount') IS NOT NULL
		DROP TABLE #sIOUResultTransferAmount		

	IF OBJECT_ID('tempdb..#ReleaseF_Table') IS NOT NULL
		DROP TABLE #ReleaseF_Table
	IF OBJECT_ID('tempdb..#ReleaseF_Bal_Table') IS NOT NULL
		DROP TABLE #ReleaseF_Bal_Table

	IF OBJECT_ID('tempdb..#ReleaseFreezeTable') IS NOT NULL
		DROP TABLE #ReleaseFreezeTable		
	IF OBJECT_ID('tempdb..#ReleaseFreezeSubTable') IS NOT NULL
		DROP TABLE #ReleaseFreezeSubTable	
	IF OBJECT_ID('tempdb..#ReleaseFreezeUpdateTable') IS NOT NULL
		DROP TABLE #ReleaseFreezeUpdateTable			

	IF object_id('tempdb..#AdjustStoreTypeTable') IS NOT NULL
		DROP TABLE #AdjustStoreTypeTable
	IF object_id('tempdb..#AutoFindCompNoTable') IS NOT NULL
		DROP TABLE #AutoFindCompNoTable	
	IF object_id('tempdb..#sAgentBal') IS NOT NULL
		DROP TABLE #sAgentBal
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

	IF object_id('tempdb..#sSPIOUIntPreview') IS NOT NULL
		DROP TABLE #sSPIOUIntPreview

	IF object_id('tempdb..#sSpecialStoreWinAmountLst') IS NOT NULL
		DROP TABLE #sSpecialStoreWinAmountLst
	IF object_id('tempdb..#sSpecialStoreWinLst') IS NOT NULL
		DROP TABLE #sSpecialStoreWinLst


END

GO
