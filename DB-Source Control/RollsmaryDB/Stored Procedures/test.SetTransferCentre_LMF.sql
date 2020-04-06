SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[SetTransferCentre_LMF]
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

											--INSERT INTO @RunCheckPoint VALUES (0) -- Xml 原資料 + 填回後資料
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

											--INSERT INTO @RunCheckPoint VALUES (1000) -- 最後detail

											/***************************************************************************/

											/*
											
												-- FxRate | FxRateToHKD
												From Record -- Amount * FxRate = To CurrCode Amount | Amount * FxRateToHKD = HKD Amount
												To Record -- FxRate should be 1 

												** FxRate 如果係FROM RECORD 作用為轉換成TO RECORD 貨幣

												*** TranID = 200 系統解凍
												*** TranID = 300 營運海外 M 存回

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

												--Chip I 存單提取CASH 時如不是整單需要加入 新存單					
												同時UDPATE 原本數據金額為總數

												--CAPITAL 提取CASH 時如不是整單需要加入 新存單							'H','M'
												同時UDPATE 原本數據金額為總數
																								
												--CASH 回M 要先存卡 後 提卡回M										--2015-10-23 JAY 指示拎走

												--data checking
												
												--填回IOU 數據
												
												--如果回海外 OR 營運單,需要自動轉帳到 海外卡 / 營運卡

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
		@sSMSRemark				NVARCHAR(1500) = ''
				

    SET @sBeginTranCount = @@trancount;

    SELECT @pErrCode = 0, @pErrMsg = '';

	----------- OverSea Transfer Maping Table ------------
	DECLARE @sOSTransferMap TABLE (wAgentCode NVARCHAR(50), wLocationGrp VARCHAR(15), wCompNo varchar(50),wRateBase varchar(10),wAgentCodeIn VARCHAR(14))

	INSERT INTO @sOSTransferMap
	SELECT N'卡11' AS wAgentCode,'philip02' AS wLocationGrp,'30' AS wCompNo, 'D,M' AS wRateBase,''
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
		,wSearchOverSea CHAR(1)
		,wRemark		NVARCHAR(500)
		,wSMSRemark		NVARCHAR(1500)
    );

	SELECT	@pMainCompNo = wMainCompNo, 
			@pCompNo = wCompNo, 
			@sUpdBy = wUpdBy, 
			@sAuthBy = wAuthBy, 
			@sSearchOverSea = ISNULL(wSearchOverSea,'N'),
			@sRemark = wRemark,
			@sSMSRemark = wSMSRemark
		FROM #sTransferModel;

	-- For Update eTransferCentre
	SELECT @pMainShiftDate = cs.wDate, @pMainShift = cs.wShift
		FROM eCompShift cs 
		WHERE cs.wCompNo=@pMainCompNo and cs.wComplete=0 

	SET @sUserLineGrp = (SELECT wLineGrp FROM mUsr WHERE RowID = (SELECT TOP 1 wUpdBy FROM #sTransferModel) );

	--如果其他SP CALL 會有GUID EG..Bplay, Mth End
	SET @sCanVoid = CASE WHEN ISNULL(@pGUID,'') = '' THEN 'Y' ELSE 'N' END
    
	--SET	@pGUID = CASE WHEN ISNULL(@pGUID,'') = '' THEN FORMAT(@sCurDateTime,'yyyyMMddHHmmssfff') ELSE @pGUID END
	SET	@pGUID = CASE WHEN ISNULL(@pGUID,'') = '' THEN dbo.fnGetGuid(@pMainCompNo,'STC') ELSE @pGUID END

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
		wStoreType VARCHAR(10),
		wIOURefNo VARCHAR(20),
		wTtlAmt NUMERIC(18,4),			-- For Cal 部份還單
		wRefNoOrg VARCHAR(20),			-- For Cal 部份還單
		wCashChip_ToNew NUMERIC(18,4)	-- For Cal 部份還單
    )

	
	UPDATE tdd SET wChipStoreType = dtl.wStoreType FROM  #sTransferModelDtl tdd INNER JOIN #sChipTranDtl dtl ON tdd.DtlID = dtl.DtlID WHERE wTransferType = 'CHIP' AND wType = 'B' 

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
		wTelbSessionID VARCHAR(50),
		wIOUSource		VARCHAR(8),
		wIOUContractNo NVARCHAR(50),
		wCashIOUContractNo NVARCHAR(50)
    )

	SELECT * INTO #sCapitalTranDtl
    FROM OPENXML (@sDocHandle, 'DataSet/CapitalTranDtl', 1)
	WITH (

		-- Tran Header
		DtlID INT,
		wOperateRefNo VARCHAR(20),
		wForeignRefNo VARCHAR(20),
		wBPlayRefNo VARCHAR(20),
		wForeignTourNo VARCHAR(20),

		wOrgDate	DATETIME,		
		wInsertDate	DATETIME,
		wDayIssueInterest smallint,

		wRate NUMERIC(12,6),

		wIOURefNo VARCHAR(15),
		wIOURid bigint,
		wIOUType VARCHAR(10),	
		wMType VARCHAR(10),

		wTtlAmt NUMERIC(18,4),		
		wRefNoOrg VARCHAR(20),			-- For Cal 部份還單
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
  
	--調整誤差--提款為小數-------------------------------------------------------------------------------
	UPDATE #sTransferModelDtl SET wAmount = ROUND(wAmount,0) 
	WHERE wTransferTranType = 'FROM' AND wTransferType = 'CHIP' AND wType ='B' AND wCompNo = 0

	--計算新增存卡數----------------------------------------------------------------------------
	SELECT tddTo.wAgentCodeIn,tddTo.wCompNo,tddTo.wCurrCode,tddTo.wAmount 
	INTO #sTransferChipAmount
	FROM #sTransferModelDtl tddFm
	INNER JOIN (SELECT TranID,wAgentCodeIn,wCompNo,wCurrCode,wAmount AS wAmount FROM #sTransferModelDtl WHERE wTransferTranType = 'TO' AND wTransferType = 'CHIP' AND wType ='B' ) tddTo
	ON tddFm.wTransferTranType = 'FROM'
	AND wTransferType IN ('CASH','CAPITAL')
	AND tddFm.TranID = tddTo.TranID
	AND tddFm.wAgentCodeIn = tddTo.wAgentCodeIn
	GROUP BY tddTo.wAgentCodeIn,tddTo.wCompNo,tddTo.wCurrCode,tddTo.wAmount

	--計算轉帳後數,用作調整誤差--存款為小數--------------------------------------------------------------------------
	;WITH cteResultTransferAmount AS (
	SELECT tddTo.TranID,tddTo.wCurrCode, ROUND(tddTo.wAmount,0) AS wAmount
	FROM #sTransferModelDtl tddFm
	INNER JOIN (SELECT TranID,wAgentCodeIn,wCompNo,wCurrCode,wAmount AS wAmount FROM #sTransferModelDtl WHERE wTransferTranType = 'TO' AND ((wTransferType = 'CHIP' AND wType ='B') OR wTransferType = 'CASH') ) tddTo
	ON tddFm.wTransferTranType = 'FROM'
	AND wTransferType = 'CHIP'
	AND wType = 'B'
	AND tddFm.TranID = tddTo.TranID
	AND tddFm.wAgentCodeIn = tddTo.wAgentCodeIn
	GROUP BY tddTo.TranID,tddTo.wCurrCode,tddTo.wAmount)

	SELECT IDENTITY(INT) AS TmpID, TranID, wCurrCode, SUM(wAmount) AS wAmount
	INTO #sResultTransferAmount
	FROM cteResultTransferAmount
	GROUP BY TranID, wCurrCode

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

			SELECT @pErrCode = CASE WHEN COUNT(*) = 0 THEN 1201 ELSE 0 END
				  ,@pErrMsg = CASE WHEN COUNT(*) = 0 THEN N'Invalid Operate Ref#. 營運編號不存在/已取消/已離場/已結算' ELSE '' END
			FROM 
				dbo.eOperateTran ot 
				INNER JOIN dbo.eOperateTranDtl otd
				ON ot.RowID = otd.wOperateTranRID				
			WHERE ot.wRefNo = @sOperateRefNo     
				AND (otd.wStatusOperate <= 5 OR (otd.wStatusOperate = '6' AND otd.wStatusPlace = '1'))

		END
  
		-- Validation Foreign-------------------------------------      
		IF ISNULL(@sForeignRefNo, '') != '' AND @pErrCode = 0 BEGIN
    		DECLARE @sCntInvalidForeignRefNo INT = 1

			SELECT
        		@sCntInvalidForeignRefNo = COUNT(*)
			FROM
				dbo.eForeignTran ft 
				INNER JOIN dbo.eForeignTranDtl ftd 
				ON ft.RowID = ftd.wForeignTranRID				
			WHERE ft.wRefNo = @sForeignRefNo    
				AND (ftd.wStatusForeign <= 5 OR (ftd.wStatusForeign = '6' AND ftd.wStatusPlace = '1'))

			IF @sCntInvalidForeignRefNo = 0 BEGIN
				SET @pErrCode = 1202				
				SET @pErrMsg = N'Invalid Foreign Ref#. 海外編號不存在/已取消/已離場/已結算'
			END
	
			IF (@pErrCode = 0)
			BEGIN
				SELECT
        			@sCntInvalidForeignRefNo = COUNT(*)
				FROM
					dbo.eForeignTran ft 
					INNER JOIN dbo.eForeignTranDtl ftd 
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
    		DECLARE @sCntInvalidBPlayRefNo INT = 1

			SELECT
        		@sCntInvalidBPlayRefNo = COUNT(*)
			FROM
				dbo.eBPlayTran bt 
				INNER JOIN dbo.eBPlayTranDtl btd 
				ON bt.RowID = btd.wBPlayTranRID				
			WHERE bt.wRefNo = @sBPlayRefNo    
				AND (btd.wStatusBPlay <= 5 OR (btd.wStatusBPlay = '6' AND btd.wStatusPlace = '1'))

			IF @sCntInvalidBPlayRefNo = 0 BEGIN
				SET @pErrCode = 1204				
				SET @pErrMsg = N'Invalid BPlay Ref#. B數編號不存在/已取消/已離場/已結算'
			END
					
			IF (@pErrCode = 0)
			BEGIN
				SELECT
        			@sCntInvalidBPlayRefNo = COUNT(*)
				FROM
					dbo.eBPlayTran bt 
					INNER JOIN dbo.eBPlayTranDtl btd 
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

	--Validation 提存單額必須先回綁定M單---------------------------------------------------------------
	IF ((SELECT COUNT(1) FROM #sTransferModelDtl tddFm 
						INNER JOIN #sTransferModelDtl tddTo
						ON tddFm.TranID = tddTo.TranID
						AND tddFm.wTransferTranType != tddTo.wTransferTranType
						WHERE tddFm.wTransferTranType = 'FROM' 
							AND tddFm.wTransferType = 'CHIP' 
							AND tddFm.wType = 'I' 
							AND tddTo.wTransferType IN ('IOU','SPIOU')
							) > 0)
	BEGIN
  
		DECLARE @sChipIOutAmt NUMERIC(18,6)		--提單金額
		, @sChipIFullAmt NUMERIC(18,6)			--提單總金額
		, @sChipIRtnIOURefNo VARCHAR(20)		--綁定單號
		, @sIOUOustandingAmt NUMERIC(18,6)		--IOU Oustanding
		, @sIOURtnAmt NUMERIC(18,6)				--IOU Rtn Amount


		SELECT @sChipIOutAmt = wAmount
		,@sChipIRtnIOURefNo = ct.wIOURefNo
		,@sChipIFullAmt = ct.wCashChip
		FROM #sTransferModelDtl tdd
		INNER JOIN dbo.eChipTran ct
		ON tdd.wRefNo = ct.wRefNo
		AND ct.wStatus = 'O'
		WHERE tdd.wTransferTranType = 'FROM' 
		AND tdd.wTransferType = 'CHIP'
		AND tdd.wType = 'I' 

		IF ISNULL(@sChipIRtnIOURefNo,'') != ''
		BEGIN  
			SELECT @sIOUOustandingAmt = wOutstanding FROM dbo.mAgentIOU WHERE wRefNo = @sChipIRtnIOURefNo

			SELECT @sIOURtnAmt = wAmount FROM #sTransferModelDtl WHERE wRefNo = @sChipIRtnIOURefNo
		END      
		
		--如果 還部份 而 提單額 不等於 還款額...RETURN
		IF @sIOUOustandingAmt != @sIOURtnAmt AND @sChipIOutAmt != @sIOURtnAmt BEGIN
			SET @pErrCode = 1301
			SET @pErrMsg = N'提單需要先回指定IOU' + ' ' +  @sChipIRtnIOURefNo
		END
	  
	END                             


	-------------------------------------------------------------------------------------------------
  
	------------------------------------- Fill Back Data ---------------------------------------------
	------------------------------ 因為還單只有RefNo 所以需要找回資料 ----------------------------------
	--IOU (還單)
	UPDATE tdd SET tdd.wAgentCodeIn = eIou.wAgentCodeIn, tdd.wCompNo = eIou.wCompNo
		FROM #sTransferModelDtl tdd 
				INNER JOIN eIOUTran eIou ON tdd.wRefNo = eIou.wRefNo
		WHERE tdd.wTransferType = 'IOU' 	
			--AND eIou.wStatus='O'
			AND eIou.wTranType IN ('CIO','IO','SO')
			AND	tdd.wTransferTranType = 'TO';

	--IOU Dtl (還單)
	UPDATE IOUDtl SET IOUDtl.wTranType = eIou.wTranType 
		,IOUDtl.wIOUSource = eIou.wIOUSource
		FROM #sIOUTranDtl IOUDtl
				INNER JOIN #sTransferModelDtl tdd ON IOUDtl.DtlID = tdd.DtlId
				INNER JOIN eIOUTran eIou ON tdd.wRefNo = eIou.wRefNo
		WHERE tdd.wTransferType = 'IOU' 
			--AND eIou.wStatus='O'
			AND eIou.wTranType IN ('CIO','IO','SO')
			AND	tdd.wTransferTranType = 'TO';

	--SPIOU (還單)
	UPDATE tdd SET tdd.wAgentCodeIn = eIou.wAgentCodeIn, tdd.wCompNo = eIou.wCompNo
		FROM #sTransferModelDtl tdd 
				INNER JOIN eSpecialIOUTran eIou ON tdd.wRefNo = eIou.wRefNo
		WHERE tdd.wTransferType = 'SPIOU'
			--AND eIou.wStatus='O'
			AND eIou.wTranType IN ('CIO','IO','SO','CWO','TSO')
			AND	tdd.wTransferTranType = 'TO';

	--SPIOU Dtl (還單)
	UPDATE IOUDtl SET IOUDtl.wTranType = eIou.wTranType
		,IOUDtl.wIOUSource = eIou.wIOUSource
		FROM #sIOUTranDtl IOUDtl
				INNER JOIN #sTransferModelDtl tdd ON IOUDtl.DtlID = tdd.DtlId
				INNER JOIN eSpecialIOUTran eIou ON tdd.wRefNo = eIou.wRefNo
		WHERE tdd.wTransferType = 'SPIOU' 
			--AND eIou.wStatus='O'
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

	--Capital------------------------------------------------------------------------------------------------------------------------- 		
	UPDATE CapDtl SET 
		CapDtl.wOperateRefNo = eCap.wOperateRefNo
		,CapDtl.wForeignRefNo = eCap.wForeignRefNo
		,CapDtl.wBPlayRefNo = eCap.wBPlayRefNo
		,CapDtl.wOrgDate = eCap.wOrgDate
		,CapDtl.wDayIssueInterest = eCap.wDayIssueInterest
		,CapDtl.wRate = eCap.wRate
		,CapDtl.wIOURid = eCap.wIOURid
		,CapDtl.wIOUType = eCap.wIOUType
		,CapDtl.wIOURefNo = eCap.wIOURefNo
		,CapDtl.wMType = eCap.wMType
		,CapDtl.wTelbSessionID = eCap.wTelbSessionID
		FROM #sCapitalTranDtl CapDtl
				INNER JOIN #sTransferModelDtl tdd ON CapDtl.DtlID = tdd.DtlId
				INNER JOIN dbo.eCapitalTran eCap ON ISNULL(tdd.wRefNo,'') = ISNULL(eCap.wRefNo,'') AND ISNULL(CapDtl.wIOURefNo,'') = ISNULL(eCap.wIOURefNo,'')		
		WHERE tdd.wTransferType = 'CAPITAL' 
			AND eCap.wStatus='O'
			AND tdd.wType IN ('M','F','H')
			AND	tdd.wTransferTranType = 'FROM';

	------------------------------------- Fill Back Data ---------------------------------------------
	---------Chip I To Cash ---------如果提部份,需要加入新存單------------------------------------
	---------如果提全部,需要加入零元記錄,目的為內部轉帳
	IF ((SELECT COUNT(1) FROM #sTransferModelDtl tdd 
							  INNER JOIN #sChipTranDtl ChipDtl ON tdd.DtlID = ChipDtl.DtlID
						 WHERE tdd.wTransferTranType = 'FROM' 
							   AND tdd.wTransferType = 'CHIP' 
							   AND tdd.wType = 'I' 
							   --AND tdd.wAmount != ChipDtl.wTtlAmt
							   ) > 0)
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
				  --AND tdd.wAmount != ChipDtl.wTtlAmt;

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
				,wChipStoreType = 'STORE_C'		
				,wPairNum = 0	
			FROM #sTransferModelDtl tdd 
				 INNER JOIN #sChipTranDtl ChipDtl ON tdd.DtlID = ChipDtl.DtlID
			WHERE tdd.wTransferTranType = 'FROM'
				  AND tdd.wTransferType = 'CHIP'
				  AND tdd.wType = 'I'
				  --AND tdd.wAmount != ChipDtl.wTtlAmt;

		UPDATE ChipDtl SET 
				wCashChip_ToNew = ChipDtl.wTtlAmt - tdd.wAmount 
				,wRefNoOrg = tdd.wRefNo			
			FROM #sTransferModelDtl tdd 
				 INNER JOIN #sChipTranDtl ChipDtl ON tdd.DtlID = ChipDtl.DtlID
			WHERE tdd.wTransferTranType = 'FROM'
				AND	tdd.wTransferType = 'CHIP'
				AND tdd.wType = 'I'
				--AND tdd.wAmount != ChipDtl.wTtlAmt;

		UPDATE tdd SET wAmount = ChipDtl.wTtlAmt
			FROM #sTransferModelDtl tdd 
				INNER JOIN #sChipTranDtl ChipDtl ON tdd.DtlID = ChipDtl.DtlID
			WHERE tdd.wTransferTranType = 'FROM'
				AND	tdd.wTransferType = 'CHIP'
				AND tdd.wType = 'I'
				--AND tdd.wAmount != ChipDtl.wTtlAmt;
	END

	---------Capital To Cash ---------如果提部份,需要加入新存單------------------------------------
	/*
	H : 凍結存款		單
	F : 凍M存款		卡
	M : 月息單		單
	S : 股本存款		卡

	C : 海外股本存款
	Y : 食貨存款
	O : 營運存款
	*/

	IF ((SELECT COUNT(1) FROM #sTransferModelDtl tdd 
							  INNER JOIN #sCapitalTranDtl CapDtl ON tdd.DtlID = CapDtl.DtlID
						  WHERE tdd.wTransferTranType = 'FROM'
								AND	tdd.wTransferType = 'CAPITAL'
								AND tdd.wType IN ('H','M')--,'F','S','C','Y','O','C'
								AND tdd.wAmount != CapDtl.wTtlAmt) > 0)
	BEGIN
		INSERT INTO #sCapitalTranDtl
			SELECT (SELECT COUNT(1) FROM #sTransferModelDtl) + tdd.DtlID AS DtlID
				,CapDtl.wOperateRefNo
				,CapDtl.wForeignRefNo
				,CapDtl.wBPlayRefNo					
				,CapDtl.wForeignTourNo	

				,CapDtl.wOrgDate
				,CapDtl.wInsertDate
				,CapDtl.wDayIssueInterest	
							
				,CapDtl.wRate

				,CapDtl.wIOURefNo
				,CapDtl.wIOURid	
				,CapDtl.wIOUType
				,CapDtl.wMType	

				,CapDtl.wTtlAmt
				,tdd.wRefNo AS wRefNoOrg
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
				,wChipStoreType = ''	
				,wPairNum = 0	
			FROM #sTransferModelDtl tdd 
				 INNER JOIN #sCapitalTranDtl CapDtl	ON tdd.DtlID = CapDtl.DtlID
			WHERE tdd.wTransferTranType = 'FROM'
				AND	tdd.wTransferType = 'CAPITAL'
				AND tdd.wType IN ('H','M')  --,'F','S','C','Y','O'
				AND tdd.wAmount != CapDtl.wTtlAmt;
	
		UPDATE CapDtl SET 
				wAmount_ToNew = CapDtl.wTtlAmt - tdd.wAmount 
				,wRefNoOrg = tdd.wRefNo		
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

	--2015-10-23 拎走 by JAY
	---------Cash To Marker ---------現金回M 需要 先存卡 後 提卡回M--------------2015-09-23----------------------
	IF ((SELECT COUNT(1) FROM #sTransferModelDtl tdd WHERE tdd.wTransferTranType = 'FROM' AND tdd.wTransferType = 'CASH') > 0 AND
		(SELECT COUNT(1) FROM #sTransferModelDtl tdd WHERE tdd.wTransferTranType = 'TO' AND tdd.wTransferType IN ('IOU','SPIOU')) > 0 AND
		'Func OFF' = '')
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
			,wChipStoreType = 'STORE_C'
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
	--Part 1
	--101. Check From To Update
	--102. Update Only one in one Tran
	--103. Update should have RowID
	--104. DtlID is unique
	--105. Check CompNo 0 Only one record 
	--106. Check wTransferType in list
	--107. Check Void Status

	--Part 2
	--108. Check wAgentCodeIn
	--109. Check LocationGrp More than one in One Tran in 'TO' Record
	--110. Check wCurrCode more than one in one Tran in 'TO' Record
	--111. Check wCurrCode missing
	--112. Check FxRate missing
	--113. Check 0 Amount Return
	--114. Check Cash Out must be same CompNo

	---------------------------
	
	--1. Check From To 
	--2. Update Only one in one Tran
	IF @pErrCode = 0 AND ISNULL(@sUpdBy,'') = '' AND @pTryRun = 'N' BEGIN
		SET @pErrCode = 9999
		SET @pErrMsg	= N'沒有經手人,請從新輸入'  
	END  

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
	
	--7. Check Void Status
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 107 ELSE 0 END
			  --,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN 'IOU Is Void' ELSE '' END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN N'借貸單已被取消' ELSE '' END
		FROM #sTransferModelDtl tdd 
			 INNER JOIN eIOUTran eIou ON tdd.RowID = eIou.RowID
		WHERE tdd.wTransferType = 'IOU' AND tdd.wTransferTranType IN ('UPDATE','VOID','TO') AND eIou.wIsVoid = 'Y';
	END

	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 107 ELSE 0 END
			  --,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN 'IOU Is Void' ELSE '' END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN N'借貸單已被取消' ELSE '' END            
		FROM #sTransferModelDtl tdd 
			 INNER JOIN eSpecialIOUTran eIou ON tdd.RowID = eIou.RowID
		WHERE tdd.wTransferType = 'SPIOU' AND tdd.wTransferTranType IN ('UPDATE','VOID','TO') AND eIou.wIsVoid = 'Y';
	END
  
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 107 ELSE 0 END
			  --,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN 'Capital Is Void' ELSE '' END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN N'該單已被取消' ELSE '' END
		FROM #sTransferModelDtl tdd 
			 INNER JOIN dbo.eCapitalTran eCapital ON tdd.RowID = eCapital.RowID
		WHERE tdd.wTransferType = 'CAPITAL' AND tdd.wType IN ('H','M') AND tdd.wTransferTranType IN ('UPDATE','VOID','FROM') AND eCapital.wIsVoid = 'Y';
	END  

	----------------------------------------------------------------------------------------------------------------------------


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

	IF (@pErrCode = 0 AND (SELECT COUNT(*) FROM #sTransferModelDtl WHERE wTransferType = 'SPIOU' AND wType IN ('Y','F') AND wTransferTranType = 'TO' AND wAmount > 0) > 0) BEGIN
		
		DECLARE @sRtnCompNo INT = 0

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
			,TranID = 300				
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
			,wCompNo = eSPIOU.wCompNo 			
			,wAmount = tdd.wAmount 
			,Penalty = '0' 
			,wCurrCode = tdd.wCurrCode			
			,wFxRate = tdd.wFxRate	
			,wFxRateToHKD = tdd.wFxRateToHKD		
			,wRefNo = ''				
			,wRemark = tdd.wRemark		
			,wSysRemark = tdd.wSysRemark		
			,wLocationGrp = ''
			,wChipStoreType = 'STORE_C'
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
			,TranID = 300				
			,DtlID = (SELECT COUNT(*) FROM #sTransferModelDtl) + tdd.DtlID  				
			,wTranSeq = (SELECT COUNT(*) FROM #sTransferModelDtl WHERE TranID = tdd.TranID) + tdd.DtlID 
			,wTransferTranType = 'FROM' 
			,wTransferType = 'CASH'
			,RowID = tdd.RowID				
			,wAgentCodeIn = tdd.wAgentCodeIn		
			,wType = '' 				
			,wCompNo = tdd.wCompNo 			
			,wAmount = tdd.wAmount 
			,Penalty = '0' 
			,wCurrCode = tdd.wCurrCode			
			,wFxRate = tdd.wFxRate
			,wFxRateToHKD = tdd.wFxRateToHKD			
			,wRefNo = ''				
			,wRemark = tdd.wRemark		
			,wSysRemark = tdd.wSysRemark	
			,wLocationGrp = ''	
			,wChipStoreType = 'STORE_C'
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

	--2015-10-23--回M 如該M 被凍, 要加入 提凍M卡 > 存股東 -------------------------------------------------------------------------------------------------
	--如果解凍回M 則跳過
	IF (@pErrCode = 0 
	AND (SELECT COUNT(*) FROM #sTransferModelDtl WHERE wTransferType IN ('IOU','SPIOU') AND wTransferTranType = 'TO') > 0
	AND (SELECT COUNT(*) FROM #sTransferModelDtl WHERE wTransferType = 'CAPITAL' AND wTransferTranType = 'FROM' AND wType = 'F') = 0) BEGIN

		WITH cteFreezeIOU AS (
		SELECT wRefNo
		FROM #sTransferModelDtl tdd
		INNER JOIN dbo.eCapitalTranFreezeDtl ctf
			ON tdd.wRefNo = ctf.wIOURefNo
				AND ISNULL(wEndDate, '') = ''
		WHERE wTransferType IN ('IOU', 'SPIOU')
			AND wTransferTranType = 'TO'
		GROUP BY wRefNo)

		SELECT IDENTITY(INT) AS TmpID, tdd.wRowNum,tdd.TranID,tdd.DtlID,tdd.wRefNo,tdd.wAmount,tdd.wCurrCode,0 AS wSettleAmount,wFxRateToHKD
		INTO #ReleaseFreezeTable		
		FROM cteFreezeIOU ctef INNER JOIN 
		#sTransferModelDtl tdd ON ctef.wRefNo = tdd.wRefNo
		WHERE wTransferType IN ('IOU', 'SPIOU')
			AND wTransferTranType = 'TO'

		--CheckPoint 10 
		IF (SELECT COUNT(*) FROM @RunCheckPoint WHERE  CheckPointNum = 11) > 0 BEGIN
			SELECT N'需要解凍 記錄' AS RecordMark, * FROM #ReleaseFreezeTable;
		END

		DECLARE @sFreezeLoopStart INT = 1;
		DECLARE @sReleaseFreezeLoopCount INT = (SELECT COUNT(*) FROM #ReleaseFreezeTable);

		IF @sReleaseFreezeLoopCount > 0 BEGIN			
			SET @sLoopStart = 1;

			--Declare Remark Table by Agent
			DECLARE  @sReleaseFreezeRemark AS TABLE
			(
				wAgentCodeIn VARCHAR(14),
				wRemark	NVARCHAR(1500)
			)

			WHILE (@sLoopStart <= @sReleaseFreezeLoopCount)
			BEGIN	

				IF OBJECT_ID('tempdb..#ReleaseFreezeSubTable') IS NOT NULL
				DROP TABLE #ReleaseFreezeSubTable
				IF OBJECT_ID('tempdb..#ReleaseFreezeUpdateTable') IS NOT NULL
				DROP TABLE #ReleaseFreezeUpdateTable

				SELECT IDENTITY(INT) AS TmpID,ctf.wAgentCodeIn,ctf.wCurrCode,ctf.wFreezeAmt - ctf.wSettleAmt AS wFreezeAmt, 0 AS wSettleAmount 
				,wRefNo,wFxRateToHKD
				INTO #ReleaseFreezeSubTable
				FROM #ReleaseFreezeTable rft 
				INNER JOIN dbo.eCapitalTranFreezeDtl ctf
					ON rft.wRefNo = ctf.wIOURefNo
					AND ISNULL(wEndDate, '') = ''
				WHERE rft.TmpID = @sLoopStart
				ORDER BY ctf.wOrgDate

				DECLARE @sReleaseAmount NUMERIC(18,4);
				SELECT @sReleaseAmount = wAmount FROM #ReleaseFreezeTable WHERE TmpID = @sLoopStart

				SET @sFreezeLoopStart = 1;
				DECLARE @sTmpSettleAmt NUMERIC(18,4) = 0

				-- Loop for update Settle Amount
				WHILE (@sFreezeLoopStart <= (SELECT COUNT(*) FROM #ReleaseFreezeSubTable))
				BEGIN

					UPDATE rfst SET 
					wSettleAmount = CASE WHEN wFreezeAmt >= @sReleaseAmount THEN @sReleaseAmount ELSE wFreezeAmt END
					,@sTmpSettleAmt = CASE WHEN wFreezeAmt >= @sReleaseAmount THEN @sReleaseAmount ELSE wFreezeAmt END                 
					FROM #ReleaseFreezeSubTable rfst
					WHERE TmpID = @sFreezeLoopStart

					SET @sReleaseAmount = @sReleaseAmount - @sTmpSettleAmt

					SET @sFreezeLoopStart = @sFreezeLoopStart + 1
				END

				SELECT IDENTITY(INT) AS TmpID,wAgentCodeIn,wCurrCode,SUM(wSettleAmount) AS wSettleAmount 
				,wRefNo,wFxRateToHKD
				INTO #ReleaseFreezeUpdateTable 
				FROM #ReleaseFreezeSubTable WHERE wSettleAmount > 0 GROUP BY wAgentCodeIn,wCurrCode,wRefNo,wFxRateToHKD

				-- 實際要解凍AGENT 及金額----------------------------------------------------------
				-- 需要係magentbal 搵對應COMPNO
				DECLARE @sFreezeLoopUpdateStart INT = 1;				

				WHILE (@sFreezeLoopUpdateStart <= (SELECT COUNT(*) FROM #ReleaseFreezeUpdateTable))
				BEGIN                
					DECLARE	@sTmpExcludeComp_Freeze TABLE (wCompNo INT)
					DECLARE @sReleaseCompNo INT = 0;

					DELETE FROM @sTmpExcludeComp_Freeze

					SET @sAgentLineGrp = (SELECT ISNULL(wLineGrp,'') FROM mAgent WHERE wAgentCodeIn = (SELECT TOP 1 wAgentCodeIn FROM #ReleaseFreezeUpdateTable WHERE TmpID = @sFreezeLoopUpdateStart ));
					
					INSERT INTO @sTmpExcludeComp_Freeze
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
					
					INSERT INTO @sTmpExcludeComp_Freeze
						SELECT wCompNo FROM dbo.mAgentBal ab
						INNER JOIN #ReleaseFreezeUpdateTable rfut 
						ON ab.wAgentCodeIn = rfut.wAgentCodeIn
						AND ab.wCurrCode = rfut.wCurrCode
						WHERE ab.wFreezeAmt <= 0 
						AND ab.wCompNo NOT IN (SELECT * FROM @sTmpExcludeComp_Freeze)
						AND rfut.TmpID = @sFreezeLoopUpdateStart

					-- Set SettleAmt
					SELECT @sTmpSettleAmt = wSettleAmount FROM #ReleaseFreezeUpdateTable WHERE TmpID = @sFreezeLoopUpdateStart

					WHILE (@sTmpSettleAmt > 0)
					BEGIN
                    
						SELECT TOP 1 @sReleaseCompNo = wCompNo 
						, @sReleaseAmount = ISNULL(CASE WHEN wFreezeAmt >= @sTmpSettleAmt THEN @sTmpSettleAmt ELSE wFreezeAmt END,0) 			
						FROM dbo.mAgentBal ab
						INNER JOIN #ReleaseFreezeUpdateTable rfut 
						ON ab.wAgentCodeIn = rfut.wAgentCodeIn
						AND ab.wCurrCode = rfut.wCurrCode
						WHERE ab.wCompNo NOT IN (SELECT * FROM @sTmpExcludeComp_Freeze)
						AND rfut.TmpID = @sFreezeLoopUpdateStart
						ORDER BY ab.wFreezeAmt desc											

						IF (@sReleaseCompNo > 0)
						BEGIN 

							IF((SELECT COUNT(*) FROM #ReleaseFreezeUpdateTable rfut    
							INNER JOIN @sReleaseFreezeRemark rfm
							ON rfut.wAgentCodeIn = rfm.wAgentCodeIn                   
							WHERE rfut.TmpID = @sFreezeLoopUpdateStart) = 0)
							BEGIN
								INSERT INTO @sReleaseFreezeRemark
								SELECT rfut.wAgentCodeIn,
								CONCAT(N'系統解凍 - 借貸單 ' ,rfut.wRefNo , N' 金額 ', FORMAT(@sReleaseAmount / 10000,'#,##0.######'), N' 萬 ', mc.wCName)
								FROM #ReleaseFreezeUpdateTable rfut
								INNER JOIN dbo.mCurrency mc
								ON rfut.wCurrCode = mc.wCurrCode
								WHERE rfut.TmpID = @sFreezeLoopUpdateStart							                         
								                          
							END  
							ELSE
							BEGIN
								UPDATE rfm SET 
								wRemark = CONCAT(wRemark,CHAR(10),N'系統解凍 - 借貸單 ' ,rfut.wRefNo , N' 金額 ', FORMAT(@sReleaseAmount / 10000,'#,##0.######'), N' 萬 ', mc.wCName)
								FROM #ReleaseFreezeUpdateTable rfut    
								INNER JOIN @sReleaseFreezeRemark rfm
								ON rfut.wAgentCodeIn = rfm.wAgentCodeIn 
								INNER JOIN dbo.mCurrency mc
								ON rfut.wCurrCode = mc.wCurrCode                  
								WHERE rfut.TmpID = @sFreezeLoopUpdateStart 
							END               

							INSERT INTO #sCapitalTranDtl
							SELECT (SELECT COUNT(1) FROM #sTransferModelDtl) + 100 AS DtlID
								,wOperateRefNo = ''
								,wForeignRefNo = ''
								,wBPlayRefNo = ''					
								,wForeignTourNo	= ''

								,wOrgDate = ''
								,wInsertDate = ''
								,wDayIssueInterest = ''	
							
								,wRate = 0

								,wIOURefNo = rfut.wRefNo
								,wIOURid = iou.wRefRID
								,wIOUType = 'IOU'
								,wMType = 'IOU'	

								,wTtlAmt = 0
								,wRefNoOrg = ''
								,wAmount_ToNew = 0
								,wTelbSessionID = ''
								FROM #ReleaseFreezeUpdateTable rfut 
								LEFT JOIN dbo.mAgentIOU iou ON rfut.wRefNo = iou.wRefNo
								WHERE rfut.TmpID = @sFreezeLoopUpdateStart;

	
							INSERT INTO #sTransferModelDtl
								SELECT wRowNum = 30000 + @sReleaseCompNo
									,RunData = 'Y'
									,TranID = 200 + @sLoopStart * 10 + @sFreezeLoopUpdateStart 
									,DtlID = (SELECT COUNT(1) FROM #sTransferModelDtl) + 100		
									,wTranSeq = 100
									,wTransferTranType = 'FROM'	
									,wTransferType = 'CAPITAL'	
									,RowID = 0			
									,wAgentCodeIn = rfut.wAgentCodeIn		
									,wType = 'F'				
									,wCompNo = @sReleaseCompNo			
									,wAmount = @sReleaseAmount
									,wPenalty = 0
									,wCurrCode = rfut.wCurrCode			
									,wFxRate = 1	
									,wFxRateToHKD = rfut.wFxRateToHKD		
									,wRefNo = ''				
									,wRemark = CONCAT(N'系統解凍 - 借貸單 ' ,rfut.wRefNo , N' 金額 ', FORMAT(@sReleaseAmount / 10000,'#,##0.######'), N' 萬 ', mc.wCName)		
									,wSysRemark = CONCAT(N'系統解凍 - 借貸單 ' ,rfut.wRefNo , N' 金額 ', FORMAT(@sReleaseAmount / 10000,'#,##0.######'), N' 萬 ', mc.wCName)
									,wLocationGrp = CASE WHEN @sReleaseCompNo = 30 THEN 'philip02' ELSE (SELECT wLocationGrp FROM dbo.mCompany WHERE wCompNo = @sReleaseCompNo) END 
									,wChipStoreType = 'STORE_C'
									,wPairNum = 30000 + @sReleaseCompNo 
								FROM #ReleaseFreezeUpdateTable rfut
								INNER JOIN dbo.mCurrency mc
								ON rfut.wCurrCode = mc.wCurrCode
								WHERE rfut.TmpID = @sFreezeLoopUpdateStart;
								

							INSERT INTO #sChipTranDtl
							SELECT (SELECT COUNT(*) FROM #sTransferModelDtl) + 100 AS DtlID
								,'STORE_C' AS wStoreType
								,NULL AS wIOURefNo
								,'0' AS wTtlAmt
								,NULL AS wTtlAmt
								,0 AS wCashChip_ToNew	

							INSERT INTO #sTransferModelDtl
								SELECT wRowNum = 30000 + @sReleaseCompNo
									,RunData = 'Y'
									,TranID = 200 + @sLoopStart * 10 + @sFreezeLoopUpdateStart 
									,DtlID = (SELECT COUNT(1) FROM #sTransferModelDtl) + 100		
									,wTranSeq = 101
									,wTransferTranType = 'TO'	
									,wTransferType = 'CHIP'	
									,RowID = 0			
									,wAgentCodeIn = rfut.wAgentCodeIn		
									,wType = 'B'				
									,wCompNo = @sReleaseCompNo			
									,wAmount = @sReleaseAmount
									,wPenalty = 0
									,wCurrCode = rfut.wCurrCode			
									,wFxRate = 1	
									,wFxRateToHKD = rfut.wFxRateToHKD		
									,wRefNo = ''				
									,wRemark = CONCAT(N'系統解凍 - 借貸單 ' ,rfut.wRefNo , N' 金額 ', FORMAT(@sReleaseAmount / 10000,'#,##0.######'), N' 萬 ', mc.wCName)		
									,wSysRemark = CONCAT(N'系統解凍 - 借貸單 ' ,rfut.wRefNo , N' 金額 ', FORMAT(@sReleaseAmount / 10000,'#,##0.######'), N' 萬 ', mc.wCName)
									,wLocationGrp = CASE WHEN @sReleaseCompNo = 30 THEN 'philip02' ELSE (SELECT wLocationGrp FROM dbo.mCompany WHERE wCompNo = @sReleaseCompNo) END
									,wChipStoreType = 'STORE_C'
									,wPairNum = 30000 + @sReleaseCompNo 
								FROM #ReleaseFreezeUpdateTable rfut
								INNER JOIN dbo.mCurrency mc
								ON rfut.wCurrCode = mc.wCurrCode
								WHERE rfut.TmpID = @sFreezeLoopUpdateStart;

		
							--Recal Seq			
							UPDATE tdd SET tdd.wTranSeq = t2.SortOrder 
								FROM #sTransferModelDtl tdd
									 INNER JOIN
										(SELECT ROW_NUMBER() OVER (PARTITION BY tdd.TRANID ORDER BY tdd.TRANID,tdd.DtlID,tdd.wTranSeq) AS SortOrder, 
											tdd.* 
										 FROM  #sTransferModelDtl tdd 
										 WHERE TranID = 200 + @sLoopStart * 10 + @sFreezeLoopUpdateStart										  
										) t2 ON tdd.wRowNum = t2.wRowNum;

							INSERT INTO @sTmpExcludeComp_Freeze VALUES (@sReleaseCompNo);
							SET @sTmpSettleAmt = @sTmpSettleAmt - @sReleaseAmount;

						END
						ELSE
						BEGIN                        
							--END LOOP
							--Not enough Credit
							SET @sTmpSettleAmt = 0;
							SET @pErrCode = 1101;
							--SET @pErrMsg = 'Not enough Credit To Release';
							SET @pErrMsg = N'餘額不足以解凍';
						END                   
						
					END


					SET @sFreezeLoopUpdateStart = @sFreezeLoopUpdateStart + 1;

				END
				
				SET @sLoopStart = @sLoopStart + 1 ;
								
			END
  

			-- Reset Release Freeze Remark          
			UPDATE tdd SET
			wRemark = rfm.wRemark
			,wSysRemark = rfm.wRemark			          
			FROM #sTransferModelDtl tdd
			INNER JOIN @sReleaseFreezeRemark rfm
			ON tdd.wAgentCodeIn = rfm.wAgentCodeIn 
			WHERE TranID > 200 AND wTransferTranType = 'TO' AND wTransferType = 'CHIP' AND wType = 'B'

		END          

	END
	
	--2015-09-24----------------------------------Update Location Grp----------------------------------------------
	
	UPDATE tdd SET wLocationGrp = CASE WHEN tdd.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END FROM #sTransferModelDtl tdd INNER JOIN dbo.mCompany mc ON tdd.wCompNo = mc.wCompNo WHERE tdd.wCompNo > 0								
	
	------------------------------------Update wChipStoreType to Win in not same locaitongrp----First Time---------------------------------------------
	
	UPDATE tdd1 SET wChipStoreType = 'WIN'
	FROM #sTransferModelDtl tdd1 
	INNER JOIN 
	(SELECT TranID,wLocationGrp,wCurrCode FROM #sTransferModelDtl WHERE wTransferTranType = 'TO' GROUP BY TranID,wLocationGrp,wCurrCode) tdd2 ON tdd1.TranID = tdd2.TranID			
	WHERE wCompNo != 0 AND wTransferTranType = 'FROM' AND wTransferType = 'CHIP' AND (tdd1.wLocationGrp != tdd2.wLocationGrp OR tdd1.wCurrCode != tdd2.wCurrCode)


	--Checking Part 2--------------------------------------------------------------------------------------------------------------------------------------------------------------

	--8. Check wAgentCodeIn
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 108 ELSE 0 END
			  --,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN 'Incorrect Data - Missing wAgentCodeIn' ELSE '' END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN N'資料錯誤 - 沒有戶口號碼' ELSE '' END
		FROM #sTransferModelDtl
		WHERE ISNULL(wAgentCodeIn,'') = '';
	END
	
	--9. Check LocationGrp more than one in one Tran in 'TO' Record
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 1 THEN 109 ELSE 0 END
			  --,@pErrMsg = CASE WHEN COUNT(*) > 1 THEN 'Incorrect Data - More than one LocationGrp In one Tran in TO Record' ELSE '' END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN N'資料錯誤 - 收款 地區 多於一個' ELSE '' END
		FROM (SELECT DISTINCT wLocationGrp FROM #sTransferModelDtl
		WHERE wTransferTranType = 'TO') ttd

	END
  
  	--10. Check wCurrCode more than one in one Tran in 'TO' Record
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 1 THEN 110 ELSE 0 END
			  --,@pErrMsg = CASE WHEN COUNT(*) > 1 THEN 'Incorrect Data - More than one CurrCode In one Tran in TO Record' ELSE '' END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN N'資料錯誤 - 收款 金額 多於一個' ELSE '' END
		FROM (SELECT DISTINCT wCurrCode FROM #sTransferModelDtl
		WHERE wTransferTranType = 'TO') ttd
	END  

	--11. Check wCurrCode missing
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 111 ELSE 0 END
			  --,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN 'Incorrect Data - CurrCode Missing' ELSE '' END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN N'資料錯誤 - 沒有貨幣' ELSE '' END
		FROM #sTransferModelDtl WHERE wCurrCode IS NULL
	END  

	--12. Check wFxRate missing
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 112 ELSE 0 END
			  --,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN 'Incorrect Data - Rate Missing' ELSE '' END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN N'資料錯誤 - 沒有貨幣兌換率' ELSE '' END
		FROM #sTransferModelDtl WHERE ISNULL(wFxRate,0) = 0 OR ISNULL(wFxRateToHKD,0) = 0
	END  

	--13. Check wAmount missing
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 113 ELSE 0 END
			  --,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN 'Incorrect Data - Amount must more than 0' ELSE '' END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN N'資料錯誤 - 金額必須大於0' ELSE '' END
		FROM #sTransferModelDtl WHERE wTransferType != 'CHIP' AND wType != 'I' AND ISNULL(wAmount + wPenalty,0) < 1 
	END  

	--14. Check Cash out must be same CompNo
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 114 ELSE 0 END
			  --,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN 'Incorrect Data - Cant cash out in other CompNo' ELSE '' END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN N'資料錯誤 - 不能於所在場館外作現金提款' ELSE '' END
		FROM #sTransferModelDtl WHERE wTransferType = 'CASH' AND wTransferTranType = 'TO' AND wCompNo != @pCompNo
	END  

	

	--調整指定公司提款 先取STORE 後取WIN (存卡ONLY)------------------------------------------------------------------
	--指定公司STORE 錢不足
	IF @pErrCode = 0 BEGIN
  
		SELECT IDENTITY(INT) AS TmpID,tdd1.wRowNum,tdd1.TranID,tdd1.DtlID,tdd1.wAgentCodeIn,tdd1.wCompNo,tdd1.wCurrCode,tdd1.wAmount,tdd1.wChipStoreType,tdd2.wLocationGrp,FLOOR(ab.wChip_Store) AS wChip_Store
		INTO #AdjustStoreTypeTable 
			FROM #sTransferModelDtl tdd1 
			INNER JOIN 
			(SELECT TranID,wLocationGrp FROM #sTransferModelDtl WHERE wTransferTranType = 'TO' GROUP BY TranID,wLocationGrp) tdd2 ON tdd1.TranID = tdd2.TranID
			LEFT JOIN dbo.mAgentBal ab 
			ON tdd1.wAgentCodeIn = ab.wAgentCodeIn
			AND tdd1.wCompNo = ab.wCompNo
			AND tdd1.wCurrCode = ab.wCurrCode
			WHERE tdd1.wCompNo != 0 AND wTransferTranType = 'FROM' AND wTransferType = 'CHIP' AND wType = 'B' 
			AND FLOOR(ISNULL(ab.wStoreCashChip,0)) 
			+ ISNULL((SELECT SUM(wAmount) FROM #sTransferChipAmount WHERE wCompNo = tdd1.wCompNo AND wCurrCode = tdd1.wCurrCode AND wAgentCodeIn = tdd1.wAgentCodeIn),0) 
			>= tdd1.wAmount 
			AND ISNULL(ab.wChip_Store,0) 
			+ ISNULL((SELECT SUM(wAmount) FROM #sTransferChipAmount WHERE wCompNo = tdd1.wCompNo AND wCurrCode = tdd1.wCurrCode AND wAgentCodeIn = tdd1.wAgentCodeIn),0) 
			< tdd1.wAmount


		--CheckPoint 10 
		IF (SELECT COUNT(*) FROM @RunCheckPoint WHERE  CheckPointNum = 10) > 0 BEGIN
			SELECT N'指定公司 提款 記錄' AS RecordMark, * FROM #AdjustStoreTypeTable;
		END
  
		DECLARE @sAdjustStoreTypeLoopCount INT = (SELECT COUNT(*) FROM #AdjustStoreTypeTable);
		
		IF @sAdjustStoreTypeLoopCount > 0 BEGIN			
			SET @sLoopStart = 1;

			WHILE (@sLoopStart <= @sAdjustStoreTypeLoopCount)
			BEGIN	
        
				--如果完全冇STORE C 直接改 STORETYPE
				IF	((SELECT wChip_Store FROM #AdjustStoreTypeTable WHERE TmpID = @sLoopStart) > 0 )
				BEGIN
					INSERT INTO #sTransferModelDtl
					SELECT wRowNum = 100000 + tdd.wCompNo
						,RunData = 'Y'
						,TranID = tdd.TranID				
						--,DtlID = (SELECT COUNT(1) FROM #sTransferModelDtl) + tdd.DtlID  		
						,DtlID = tdd.DtlID 		
						,wTranSeq = tdd.wTranSeq + 1
						,wTransferTranType = tdd.wTransferTranType	
						,wTransferType = tdd.wTransferType	
						,RowID = tdd.RowID				
						,wAgentCodeIn = tdd.wAgentCodeIn		
						,wType = tdd.wType				
						,wCompNo = tdd.wCompNo			
						,wAmount = tdd.wAmount - at.wChip_Store
						,wPenalty = 0
						,wCurrCode = tdd.wCurrCode			
						,wFxRate = tdd.wFxRate	
						,wFxRateToHKD = tdd.wFxRateToHKD		
						,wRefNo = tdd.wRefNo				
						,wRemark = tdd.wRemark		
						,wSysRemark = tdd.wSysRemark	
						,wLocationGrp = tdd.wLocationGrp
						,wChipStoreType = 'WIN'
						,wPairNum = tdd.wPairNum
					FROM #sTransferModelDtl tdd
							INNER JOIN  #AdjustStoreTypeTable at ON at.TmpID = @sLoopStart AND tdd.wRowNum = at.wRowNum AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID AND wPairNum = 0;
  
  					UPDATE tdd SET wAmount = at.wChip_Store		
					FROM #sTransferModelDtl tdd
							INNER JOIN  #AdjustStoreTypeTable at ON at.TmpID = @sLoopStart AND tdd.wRowNum = at.wRowNum AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID AND wPairNum = 0;
                            
				END
				ELSE
				BEGIN 				
					UPDATE tdd SET wChipStoreType = 'WIN'	
					FROM #sTransferModelDtl tdd
							INNER JOIN  #AdjustStoreTypeTable at ON at.TmpID = @sLoopStart AND tdd.wRowNum = at.wRowNum AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID AND wPairNum = 0;				             
				END              



				--Recal Seq			
				UPDATE tdd SET tdd.wTranSeq = t2.SortOrder 
					FROM #sTransferModelDtl tdd
						 INNER JOIN
							(SELECT ROW_NUMBER() OVER (PARTITION BY tdd.TRANID ORDER BY tdd.TRANID,tdd.DtlID,tdd.wTranSeq) AS SortOrder, 
								tdd.* 
							 FROM  #sTransferModelDtl tdd
							      INNER JOIN  #AdjustStoreTypeTable at ON at.TmpID = @sLoopStart AND tdd.TranID = at.TranID
							) t2 ON tdd.wRowNum = t2.wRowNum;

				SET @sLoopStart = @sLoopStart + 1;  
			END
            
		END   
		
		--CheckPoint 10 
		IF (SELECT COUNT(*) FROM @RunCheckPoint WHERE  CheckPointNum = 10) > 0 BEGIN
			SELECT N'處理完 指定公司 提款 記錄' AS RecordMark, * FROM #sTransferModelDtl;
		END               
    
	END    

	------------------------- Fill CompNo with From Record when compno is 0------------------------------
	----------------------- 提卡轉帳等可以入COMPNO 0 會自動查找由邊間COMPNO 提款 ---------------------------
	--***********************				只可能係CHIP					   ******************************
	--***********************			先轉到LOCAL 再轉走				   ******************************
	--暫時只會搵相同LoactionGrp, 介面只會顯示同現場一樣LocationGrp 既借貸單
	--2015-10-20 修改, 不同LocationGrp 可以轉WIN錢
	--不同Location 不用轉到LOCAL 再轉走
	-----------------------------------------------------------------------------------------------------

	--Create Auto Find Table
	--Find Seq
	--1. Transfer TO CompNo
	--2. Store > Win
	--3. Largest store 
	IF @pErrCode = 0 BEGIN
  
		--檢查COMPNO 為零 ** 每條TRAN 理論上最多得一條
		--如果TransferType = 'IOU' 開放STORE_C
		SELECT IDENTITY(INT) AS TmpID,tdd1.wRowNum,tdd1.TranID,tdd1.DtlID,tdd1.wAgentCodeIn,tdd1.wCurrCode,tdd1.wAmount
		,tdd2.wLocationGrp AS wToLocationGrp,tdd2.wTransferType AS wToTransferType, tdd2.wCurrCode AS wToCurrCode
		,tdd1.wFxRateToHKD
		INTO #AutoFindCompNoTable 
			FROM #sTransferModelDtl tdd1 
			INNER JOIN 
			(SELECT TranID,wCurrCode,wLocationGrp,wTransferType FROM #sTransferModelDtl WHERE wTransferTranType = 'TO' GROUP BY TranID,wCurrCode,wLocationGrp,wTransferType) tdd2 ON tdd1.TranID = tdd2.TranID
			WHERE wCompNo = 0 AND wTransferTranType = 'FROM' AND tdd1.wTransferType = 'CHIP';
		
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
				DECLARE 
				@sTmpwCompNo INT = @pCompNo,				
				--收款地區
				@sTmpLoctionGrp_To VARCHAR(15) ,
				--提款貨幣
				@sTmpCurrCode VARCHAR(15)  ,
				--收款貨幣
				@sTmpCurrCode_To VARCHAR(15)  ,
				--轉帳類
				@sTmpTransferType VARCHAR(10) ,
				--提款類
				@sTmpFirstChipStoreType VARCHAR(10),

				--各公司結餘	
				@sTmpCompAmt NUMERIC(18,4) = 0,				
				--還要提取結餘
				@sTTLTmpCompAmt NUMERIC(18,4) = 0,
				--現場外線櫃枱
				@sCounterExcludeLineGrp NVARCHAR(80) = '' 

			
				SELECT @sTmpLoctionGrp_To = wToLocationGrp
				, @sTmpCurrCode = wCurrCode 
				, @sTmpCurrCode_To = wToCurrCode
				, @sTmpTransferType = wToTransferType
				, @sTTLTmpCompAmt = wAmount
				FROM #AutoFindCompNoTable at WHERE at.TmpID = @sLoopStart
								
				SELECT @sCounterExcludeLineGrp = wCounterExcludeLineGrp
				FROM mCompanyLineGrp WHERE wCompNo = @sTmpwCompNo
				AND wExpireYearMth = '' 
				AND wLineGrp = ''
				AND wHaveCounter = 1
				
				-- 一定先轉比 現場
				UPDATE tdd SET tdd.wCompNo = @sTmpwCompNo,tdd.wTranSeq = 1000
					,tdd.wChipStoreType = CASE WHEN (CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END = @sTmpLoctionGrp_To AND tdd.wCurrCode = @sTmpCurrCode_To) 
					OR @sTmpTransferType = 'IOU' OR @sTmpTransferType = 'SPIOU' THEN 'STORE_C' ELSE 'WIN' END 

					,@sTmpFirstChipStoreType = CASE WHEN (CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END = @sTmpLoctionGrp_To AND tdd.wCurrCode = @sTmpCurrCode_To)  
					OR @sTmpTransferType = 'IOU' OR @sTmpTransferType = 'SPIOU' THEN 'STORE_C' ELSE 'WIN' END
  
					,@sTmpCompAmt = CASE WHEN (CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END = @sTmpLoctionGrp_To AND tdd.wCurrCode = @sTmpCurrCode_To) 
					OR @sTmpTransferType = 'IOU' OR @sTmpTransferType = 'SPIOU' THEN FLOOR(ISNULL(ab.wChip_Store,0)) ELSE FLOOR(ISNULL(ab.wChip_Win,0)) END
                    
					FROM #sTransferModelDtl tdd
						 INNER JOIN #AutoFindCompNoTable at ON at.TmpID = @sLoopStart AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID
						 INNER JOIN dbo.mCompany mc ON mc.wCompNo = @sTmpwCompNo
						 LEFT JOIN mAgentBal ab ON
							ab.wCompNo = @sTmpwCompNo 
							AND ab.wAgentCodeIn = at.wAgentCodeIn 
							AND ab.wCurrCode = at.wCurrCode 
						 INNER JOIN mAgent ag ON 
							ag.wAgentCodeIn = at.wAgentCodeIn             
					WHERE mc.wCurrCodeAvailable LIKE '%'+@sTmpCurrCode+'%' 
					AND CASE WHEN (CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END = @sTmpLoctionGrp_To AND tdd.wCurrCode = @sTmpCurrCode_To) 
						OR @sTmpTransferType = 'IOU' OR @sTmpTransferType = 'SPIOU' THEN FLOOR(ISNULL(ab.wChip_Store,0)) ELSE FLOOR(ISNULL(ab.wChip_Win,0)) END  > 0
					AND (
						(@sUserLineGrp = '' AND (ISNULL(ag.wLineGrp,'') = '' OR (ISNULL(ag.wLineGrp,'') != '' AND @sCounterExcludeLineGrp NOT LIKE '%' + ISNULL(ag.wLineGrp,'') + '%')))
						OR 
						(@sUserLineGrp != '' AND @sUserLineGrp = ISNULL(ag.wLineGrp,''))
					)


				-- 如果 現場 唔夠錢先搵
				--IF(ISNULL((SELECT CASE WHEN (CASE WHEN (mc.wLocationGrp = @sTmpLoctionGrp_To AND at.wCurrCode = @sTmpCurrCode_To) 
				--OR @sTmpTransferType = 'IOU' OR @sTmpTransferType = 'SPIOU' 
				--THEN ISNULL(ab.wChip_Store,0) 
				--+ ISNULL((SELECT SUM(wAmount) FROM #sTransferModelDtl WHERE wCompNo = @sTmpwCompNo AND wTransferTranType = 'TO' AND wTransferType = 'CHIP' AND wType = 'B' AND wChipStoreType = 'STORE_C'),0)
				--ELSE ISNULL(ab.wChip_Win,0) 
				--+ ISNULL((SELECT SUM(wAmount) FROM #sTransferModelDtl WHERE wCompNo = @sTmpwCompNo AND wTransferTranType = 'TO' AND wTransferType = 'CHIP' AND wType = 'B' AND wChipStoreType = 'WIN'),0)
				--END) >= at.wAmount THEN 'Y' ELSE 'N' END 

				--		FROM mAgentBal ab
				--			 INNER JOIN dbo.mCompany mc ON mc.wCompNo = @sTmpwCompNo
				--			 INNER JOIN #AutoFindCompNoTable at ON at.TmpID = @sLoopStart 
				--												   AND ab.wCompNo = @sTmpwCompNo 
				--												   AND ab.wAgentCodeIn = at.wAgentCodeIn 
				--												   AND ab.wCurrCode = at.wCurrCode),'N') = 'N')
				IF (@sTmpCompAmt < @sTTLTmpCompAmt)
				BEGIN

					DECLARE 									
					@sTmpSeq INT = 1,							--Seq														
										
					@sTmpLoctionGrp VARCHAR(15)					--提款地區

					DECLARE
					@sTmpExcludeComp_Store TABLE (wCompNo INT)		--排除公司名單 Store
					DECLARE                  
					@sTmpExcludeComp_Win TABLE (wCompNo INT)		--排除公司名單 WIN

										
					--SELECT 
					--@sTmpCompAmt = ISNULL(ab.wChip_Store,0)
					--FROM mAgentBal ab
					--		INNER JOIN  #AutoFindCompNoTable at ON at.TmpID = @sLoopStart 
					--											AND ab.wCompNo = @sTmpwCompNo 
					--											AND ab.wAgentCodeIn = at.wAgentCodeIn 
					--											AND ab.wCurrCode = at.wCurrCode;

					--Update Amount
					UPDATE tdd SET tdd.wAmount = @sTmpCompAmt
					FROM #sTransferModelDtl tdd
						 INNER JOIN #AutoFindCompNoTable at ON at.TmpID = @sLoopStart AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID

					
					IF(@sTmpCompAmt > 0)
					BEGIN
						UPDATE #AutoFindCompNoTable SET wAmount = wAmount - @sTmpCompAmt WHERE TmpID = @sLoopStart;
					END
  
  					-----------------------------------------------------------------------------------------             

					SET @sAgentLineGrp = (SELECT ISNULL(wLineGrp,'') FROM mAgent WHERE wAgentCodeIn = (SELECT TOP 1 wAgentCodeIn FROM #AutoFindCompNoTable WHERE TmpID = @sLoopStart ));                  
					
					---- 現場唔洗再CHECK
					IF (ISNULL(@sTmpFirstChipStoreType,'STORE_C') = 'STORE_C')
					BEGIN
						INSERT INTO @sTmpExcludeComp_Store VALUES (@sTmpwCompNo);
					END 
					ELSE 
					BEGIN
						INSERT INTO @sTmpExcludeComp_Win VALUES (@sTmpwCompNo);                  
					END     
					
					-- 沒有權限唔洗CHECK
					INSERT INTO @sTmpExcludeComp_Store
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

					-- 沒有權限唔洗CHECK
					INSERT INTO @sTmpExcludeComp_Win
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
											
					
					/*
					--唔同LocationGrp 唔洗Check 
					2015-10-20 
					--*****@sSearchOverSea 控制同區 OR 跨區
					--改為可以不同LocationGrp 可以轉WIN 錢
					--Curr not Available		唔洗CHECK
					--不同LocationGrp冇WIN錢		唔洗CHECK
					
					*/

					INSERT INTO @sTmpExcludeComp_Store
						SELECT wCompNo FROM dbo.mCompany WHERE (CASE WHEN wCompNo = 30 THEN 'philip02' ELSE wLocationGrp END != @sTmpLoctionGrp_To OR @sTmpCurrCode != @sTmpCurrCode_To) AND (@sTmpTransferType != 'IOU' OR @sTmpTransferType = 'SPIOU')

					INSERT INTO @sTmpExcludeComp_Win
						SELECT wCompNo FROM dbo.mCompany WHERE CASE WHEN wCompNo = 30 THEN 'philip02' ELSE wLocationGrp END != @sTmpLoctionGrp_To AND @sSearchOverSea = 'N'

					INSERT INTO @sTmpExcludeComp_Store
						SELECT wCompNo FROM dbo.mCompany WHERE wCurrCodeAvailable NOT LIKE '%'+@sTmpCurrCode+'%'

					INSERT INTO @sTmpExcludeComp_Win
						SELECT wCompNo FROM dbo.mCompany WHERE wCurrCodeAvailable NOT LIKE '%'+@sTmpCurrCode+'%'
						
					INSERT INTO @sTmpExcludeComp_Win
						SELECT ab.wCompNo FROM mAgentBal ab
							INNER JOIN  #AutoFindCompNoTable at 
								ON at.TmpID = @sLoopStart 
								AND ab.wAgentCodeIn = at.wAgentCodeIn 
								AND ab.wCurrCode = at.wCurrCode 
								AND ab.wCompNo NOT IN (SELECT * FROM @sTmpExcludeComp_Win)
							INNER JOIN dbo.mCompany mc 
								ON ab.wCompNo = mc.wCompNo
							WHERE CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END != @sTmpLoctionGrp_To
							AND FLOOR(ISNULL(ab.wChip_Win,0)) <= 0
							 
					----------------------------------------------------------------------------------------

					-- Loop Check
					-- @sTTLTmpCompAmt 不足額
					SELECT @sTTLTmpCompAmt = wAmount FROM #AutoFindCompNoTable WHERE TmpID = @sLoopStart;

					WHILE (@sTTLTmpCompAmt > 0)
					BEGIN
  
						DECLARE @sTmpChipStoreType VARCHAR(10) = ''
						
						SET @sTmpwCompNo  = 0
						SET @sTmpCompAmt = 0 
						SET @sTmpLoctionGrp = ''


						-- Comp Seq, same Location has first Priority           
						;WITH cteCompSeq AS (
							SELECT ROW_NUMBER() OVER (ORDER BY ab.wChip_Store DESC) AS wCompSeq, mc.wCompNo, 'STORE_C' AS wChipStoreType
							FROM mAgentBal ab
								 INNER JOIN  #AutoFindCompNoTable at ON at.TmpID = @sLoopStart 
																		AND ab.wAgentCodeIn = at.wAgentCodeIn 
																		AND ab.wCurrCode = at.wCurrCode 
																		
								 INNER JOIN dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
							WHERE CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END = @sTmpLoctionGrp_To
							AND FLOOR(ab.wChip_Store) > 0 
							AND ab.wCompNo NOT IN (SELECT * FROM @sTmpExcludeComp_Store)	

							UNION ALL  

							SELECT 1000 + ROW_NUMBER() OVER (ORDER BY ab.wChip_Store DESC) AS wCompSeq, mc.wCompNo, 'STORE_C' AS wChipStoreType
							FROM mAgentBal ab
								 INNER JOIN  #AutoFindCompNoTable at ON at.TmpID = @sLoopStart 
																		AND ab.wAgentCodeIn = at.wAgentCodeIn 
																		AND ab.wCurrCode = at.wCurrCode 
																		
								 INNER JOIN dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
							WHERE CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END != @sTmpLoctionGrp_To
							AND FLOOR(ab.wChip_Store) > 0 
							AND ab.wCompNo NOT IN (SELECT * FROM @sTmpExcludeComp_Store)

							UNION ALL 

							SELECT 2000 + ROW_NUMBER() OVER (ORDER BY ab.wChip_Win DESC) AS wCompSeq, mc.wCompNo, 'WIN' AS wChipStoreType
							FROM mAgentBal ab
								 INNER JOIN  #AutoFindCompNoTable at ON at.TmpID = @sLoopStart 
																		AND ab.wAgentCodeIn = at.wAgentCodeIn 
																		AND ab.wCurrCode = at.wCurrCode 
																		
								 INNER JOIN dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
							WHERE CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END = @sTmpLoctionGrp_To 
							AND FLOOR(ab.wChip_Win) > 0
							AND ab.wCompNo NOT IN (SELECT * FROM @sTmpExcludeComp_Win) 

							UNION ALL  
  
							SELECT 3000 + ROW_NUMBER() OVER (ORDER BY ab.wChip_Win DESC) AS wCompSeq, mc.wCompNo , 'WIN' AS wChipStoreType
							FROM mAgentBal ab
								 INNER JOIN  #AutoFindCompNoTable at ON at.TmpID = @sLoopStart 
																		AND ab.wAgentCodeIn = at.wAgentCodeIn 
																		AND ab.wCurrCode = at.wCurrCode 
																		
								 INNER JOIN dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
							WHERE CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END != @sTmpLoctionGrp_To	
							AND FLOOR(ab.wChip_Win) > 0 
							AND ab.wCompNo NOT IN (SELECT * FROM @sTmpExcludeComp_Win)                          

						), cteStore_data AS (
							SELECT Top 1 wCompNo = ab.wCompNo, 
								wAmount = FLOOR(ISNULL(ab.wChip_Store,0)),
								wlocationGrp = CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END,
								wChipStoreType = cs.wChipStoreType
								FROM mAgentBal ab
									 INNER JOIN  #AutoFindCompNoTable at ON at.TmpID = @sLoopStart 
																			AND ab.wAgentCodeIn = at.wAgentCodeIn 
																			AND ab.wCurrCode = at.wCurrCode 
																			
									 INNER JOIN dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
									 INNER JOIN cteCompSeq cs ON ab.wCompNo = cs.wCompNo
								WHERE cs.wChipStoreType = 'STORE_C' 
								AND ab.wCompNo NOT IN (SELECT * FROM @sTmpExcludeComp_Store)
								ORDER BY cs.wCompSeq 
						), cteWin_data AS (
							SELECT Top 1 wCompNo = ab.wCompNo, 
								wAmount = FLOOR(ISNULL(ab.wChip_Win,0)),
								wlocationGrp = CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END,
								wChipStoreType = cs.wChipStoreType
								FROM mAgentBal ab
									 INNER JOIN  #AutoFindCompNoTable at ON at.TmpID = @sLoopStart 
																			AND ab.wAgentCodeIn = at.wAgentCodeIn 
																			AND ab.wCurrCode = at.wCurrCode 
																			
									 INNER JOIN dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
									 INNER JOIN cteCompSeq cs ON ab.wCompNo = cs.wCompNo 
								WHERE cs.wChipStoreType = 'WIN' 
								AND ab.wCompNo NOT IN (SELECT * FROM @sTmpExcludeComp_Win)
								ORDER BY cs.wCompSeq 
						), ctw_data AS (
							SELECT * FROM cteStore_data
							UNION ALL
                            SELECT * FROM cteWin_data
						)
                								
											        
						--Check Comp enough credit---------------------------
						SELECT Top 1 @sTmpwCompNo = wCompNo, 
							@sTmpCompAmt = wAmount,
							@sTmpLoctionGrp = wlocationGrp,
							@sTmpChipStoreType = wChipStoreType
							FROM ctw_data								
																     																		
						IF (@sTmpCompAmt > 0)
						BEGIN
  
							-- 如果現場冇需要貨幣 
							IF ((SELECT tdd.wCompNo FROM #sTransferModelDtl tdd
								 INNER JOIN #AutoFindCompNoTable at ON at.TmpID = @sLoopStart AND tdd.wRowNum = at.wRowNum AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID AND wPairNum = 0) = 0)
							BEGIN 							
								
								UPDATE tdd SET 
								tdd.wCompNo = @sTmpwCompNo
								, tdd.wTranSeq = 1000
								, tdd.wAmount = CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END
								, tdd.wLocationGrp = @sTmpLoctionGrp
								, tdd.wChipStoreType = @sTmpChipStoreType
								FROM #sTransferModelDtl tdd
									 INNER JOIN #AutoFindCompNoTable at ON at.TmpID = @sLoopStart AND tdd.wRowNum = at.wRowNum AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID

							END 
							ELSE
							BEGIN                           

								INSERT INTO #sTransferModelDtl
									SELECT wRowNum = 10000 + CASE WHEN @sTmpChipStoreType = 'WIN' THEN 100000 ELSE 0 END + @sTmpwCompNo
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
										,wLocationGrp = @sTmpLoctionGrp
										,wChipStoreType = @sTmpChipStoreType			
																	
										--如果自己場 PairNum = 0
										--如果不同貨幣 PairNum = 0
										,wPairNum = CASE WHEN 
										(@sTmpChipStoreType = 'WIN' AND @sTmpwCompNo = @pCompNo) 	
										OR (at.wCurrCode != wToCurrCode)
										THEN 0                                         
										--WIN 以10萬開始 STORE 以1萬開始 目的為分開JOIN
										ELSE 10000 + CASE WHEN @sTmpChipStoreType = 'WIN' THEN 100000 ELSE 0 END  + @sTmpwCompNo END

									FROM #sTransferModelDtl tdd
										 INNER JOIN  #AutoFindCompNoTable at ON at.TmpID = @sLoopStart AND tdd.wRowNum = at.wRowNum AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID AND wPairNum = 0;
							
							END
  
							-- Update ExcludeComp List
							IF (@sTmpChipStoreType = 'STORE_C')
							BEGIN
								INSERT INTO @sTmpExcludeComp_Store VALUES (@sTmpwCompNo);
							END
							ELSE
							BEGIN								                       
								INSERT INTO @sTmpExcludeComp_Win VALUES (@sTmpwCompNo);     
							END                          

							--Update TTL Amt
							SET @sTTLTmpCompAmt = CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN 0 ELSE @sTTLTmpCompAmt - @sTmpCompAmt END;

							SET @sTmpSeq = @sTmpSeq + 2;
						END
						ELSE
						BEGIN						

							--Check In Comp no enough credit then check Negative Amt-------------------------------------------
							DECLARE @sTmpStoreNegativeAmt NUMERIC = 0;
							
							-- Convert to HKD and compare
							SELECT @sTmpStoreNegativeAmt = ISNULL(ABS(wStoreNegativeAmt),0) / at.wFxRateToHKD 
								FROM mAgent ag
									 INNER JOIN  #AutoFindCompNoTable at ON at.TmpID = @sLoopStart AND ag.wAgentCodeIn = at.wAgentCodeIn AND ag.wStoreNegative = 'Y'
									 --LEFt JOIN mAgentBal ab ON ag.wAgentCodeIn = ab.wAgentCodeIn
								GROUP BY ag.wStoreNegativeAmt,at.wFxRateToHKD;

							--Check NegativeAmt
							IF(@sTmpStoreNegativeAmt < @sTTLTmpCompAmt)
							BEGIN
								--END LOOP
								--Not enough Credit

								SET @pErrCode = 301;
								--SET @pErrMsg = 'Not enough Credit To Transfer';
								SET @pErrMsg = N'結存不足';

								-- Temp Keep Log
								--------------------------------------------------------------------------------------------------------------------------
								DECLARE         	
								@sLog1RtnCodeLog INT,
								@sLog1ErrMessageLog NVARCHAR(4000),
								@sLog1TmpErrMsg NVARCHAR(max),
								@sLog1Agent VARCHAR(14),
								@sLog1TableBal NVARCHAR(MAX),
								@sLog1Table NVARCHAR(MAX)

			  
								SET @sLog1TableBal = (SELECT
								ab.wAgentCodeIn
								,mc.wCName
								,ab.wCurrCode
								,ab.wStoreCashChip
								,ab.wHoldChipAmt
								,ab.wChip_Store  
								,ab.wChip_Win                              
								FROM #AutoFindCompNoTable at 
								INNER JOIN dbo.mAgentBal ab
								on at.TmpID = @sLoopStart
								AND ab.wAgentCodeIn = at.wAgentCodeIn
								INNER JOIN mCompany mc
								ON ab.wCompNo = mc.wCompNo
								FOR XML RAW('AgentBal')
								)

								SET @sLog1Table = (			
									SELECT * FROM #sTransferModelDtl tmd
										FOR XML RAW('sTransferModelDtl')
								)

								SET @sLog1TmpErrMsg = CONCAT(cast(@pXML as nvarchar(max)),CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
								,'Agent : ',@sLog1Agent,CHAR(10),CHAR(11)
								,'Amount : ',@sTTLTmpCompAmt,CHAR(10),CHAR(11)
								,'AmountNegative : ',@sTmpStoreNegativeAmt,CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
								,@sLog1TableBal,CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
								,@sLog1Table);		
       
								-- Write Log
  								EXEC spa.WriteErrorLog @pMainCompNo, @pCompNo, 'SetTransferCentre_Check_Bal', @sLog1TmpErrMsg, @sLog1RtnCodeLog OUTPUT, @sLog1ErrMessageLog OUTPUT        

								--------------------------------------------------------------------------------------------------------------------------

							END
							ELSE
							BEGIN  
								-- 如果可負數 只加入其中一條 STORE > WIN
								-- 3種情況 
								-- 現場有存C WIN 錢 = 2
								-- 現場得其中一種 = 1													
								-- 現場乜都冇 = 0 需要加回一條

								IF (SELECT COUNT(*) FROM #sTransferModelDtl tdd
									 INNER JOIN #AutoFindCompNoTable at ON at.TmpID = @sLoopStart AND tdd.wRowNum = at.wRowNum AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID
								WHERE tdd.wCompNo = 0 OR tdd.wCompNo = @pCompNo) = 2
								BEGIN                                 
									UPDATE tdd SET 
									tdd.wCompNo = @pCompNo
									,tdd.wAmount = tdd.wAmount + @sTTLTmpCompAmt
									FROM #sTransferModelDtl tdd
										 INNER JOIN #AutoFindCompNoTable at ON at.TmpID = @sLoopStart AND tdd.wRowNum = at.wRowNum AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID
									WHERE tdd.wCompNo = 0 OR tdd.wCompNo = @pCompNo AND wChipStoreType = 'STORE_C'
								END
								ELSE IF(SELECT COUNT(*) FROM #sTransferModelDtl tdd
									 INNER JOIN #AutoFindCompNoTable at ON at.TmpID = @sLoopStart AND tdd.wRowNum = at.wRowNum AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID
								WHERE tdd.wCompNo = 0 OR tdd.wCompNo = @pCompNo) = 1 	
								BEGIN 
									UPDATE tdd SET 
									tdd.wCompNo = @pCompNo
									,tdd.wAmount = tdd.wAmount + @sTTLTmpCompAmt 
									FROM #sTransferModelDtl tdd
											INNER JOIN #AutoFindCompNoTable at ON at.TmpID = @sLoopStart AND tdd.wRowNum = at.wRowNum AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID
									WHERE tdd.wCompNo = 0 OR tdd.wCompNo = @pCompNo 
								END 
								ELSE
  							    BEGIN
									INSERT INTO #sTransferModelDtl
									SELECT wRowNum = 10000 + @pCompNo
										,RunData = 'Y'
										,TranID = tdd.TranID
										,DtlID = tdd.DtlID 		
										,wTranSeq = @sTmpSeq
										,wTransferTranType = tdd.wTransferTranType	
										,wTransferType = tdd.wTransferType	
										,RowID = tdd.RowID				
										,wAgentCodeIn = tdd.wAgentCodeIn		
										,wType = tdd.wType				
										,wCompNo = @pCompNo			
										,wAmount = @sTTLTmpCompAmt 
										,wPenalty = 0
										,wCurrCode = tdd.wCurrCode			
										,wFxRate = tdd.wFxRate	
										,wFxRateToHKD = tdd.wFxRateToHKD		
										,wRefNo = tdd.wRefNo				
										,wRemark = tdd.wRemark		
										,wSysRemark = tdd.wSysRemark	
										,wLocationGrp = (SELECT CASE WHEN wCompNo = 30 THEN 'philip02' ELSE wLocationGrp END FROM mCompany WHERE wCompNo = @pCompNo)
										,wChipStoreType = 'STORE_C'			
										,wPairNum = 0

									FROM #sTransferModelDtl tdd
										 INNER JOIN  #AutoFindCompNoTable at ON at.TmpID = @sLoopStart AND tdd.wRowNum = at.wRowNum AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID AND wPairNum = 0;
								END
								                   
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
			--如非提現場..要增加一條現場提款記錄

			--檢查COMPNO 不等於現場
			--會先加入內部交易數據,wPairNum 會相等 10000 + COMPNO
			
			--之後再加入或修改現場COMPNO 記錄作為提取記錄(如沒有則只會作內部記錄)

			--提單會跳過 - 因為內部轉帳會跳過存入,所以不用多加提取..

			--提卡不同貨幣 - 因為內部轉帳會跳過存入,所以不用多加提取..

		*/
		SELECT IDENTITY(INT) AS TmpID,tddFm.TranID,wCompNo,wPairNum,tddFm.DtlID,tddFm.wAgentCodeIn
		,tddFm.wCurrCode,tddFm.wLocationGrp,tddFm.wAmount,tddFm.wFxRate, tddFm.wFxRateToHKD
		,tddTo.wCurrCode AS wToCurrCode, tddTo.wLocationGrp AS wToLocationGrp, tddTo.wAmount AS wToAmount,tddTo.wFxRate AS wToFxRate,tddTo.wFxRateToHKD AS wToFxRateToHKD
		,wChipStoreType
		
		INTO #NoEqualCompNoTable 
			FROM #sTransferModelDtl tddFm 
			INNER JOIN 
				(SELECT TranID,wLocationGrp,wCurrCode,wFxRate,wFxRateToHKD, SUM(wAmount) AS wAmount FROM #sTransferModelDtl WHERE wTransferTranType = 'TO' GROUP BY TranID,wLocationGrp,wCurrCode,wFxRate,wFxRateToHKD) tddTo
			ON tddFm.TranID = tddTo.TranID  
			WHERE wCompNo != @pCompNo 
			AND tddFm.wTransferTranType = 'FROM' 
			AND tddFm.wTransferType in ('CHIP','CAPITAL') 
			AND tddFm.wType NOT IN  ('I','M','F','S','C')
			AND NOT(tddFm.wTransferType = 'CHIP' AND　tddFm.wType = 'B' AND tddFm.wCurrCode != tddTo.wCurrCode)

		--CheckPoint 3
		IF (SELECT COUNT(*) FROM @RunCheckPoint WHERE  CheckPointNum = 3) > 0 BEGIN
			SELECT N'公司不等於現場 記錄' as RecordMark, * FROM #NoEqualCompNoTable;
		END
  
		IF (SELECT COUNT(*) FROM #NoEqualCompNoTable) > 0 BEGIN
			SET @sLoopStart = 1;
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #NoEqualCompNoTable))
			BEGIN   
					
				-- 增加一條現場 TO Record, 作用為之後計算內部轉帳
				-- Win PairNum 100000 + compno
				-- Store PairNum 10000 + compno
				UPDATE tdd SET tdd.wPairNum = 10000 + CASE WHEN tdd.wChipStoreType = 'WIN' THEN 100000 ELSE 0 END + tdd.wCompNo
					FROM  #sTransferModelDtl tdd
						  INNER JOIN  #NoEqualCompNoTable at ON at.TmpID = @sLoopStart AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID AND tdd.wCompNo = at.wCompNo AND tdd.wChipStoreType = at.wChipStoreType;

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
						,wAmount = at.wAmount * CASE WHEN at.wCurrCode != at.wToCurrCode THEN at.wFxRate ELSE 1 END 
						,wPenalty = 0
						,wCurrCode = at.wToCurrCode			
						,wFxRate = at.wToFxRate		
						,wFxRateToHKD = at.wToFxRateToHKD	
						,wRefNo = tdd.wRefNo				
						,wRemark = tdd.wRemark	
						,wSysRemark = tdd.wSysRemark		
						,wLocationGrp = wToLocationGrp
						,wChipStoreType = tdd.wChipStoreType
						,wPairNum = 10000 + CASE WHEN tdd.wChipStoreType = 'WIN' THEN 100000 ELSE 0 END + tdd.wCompNo
					FROM #sTransferModelDtl tdd
						 INNER JOIN  #NoEqualCompNoTable at ON at.TmpID = @sLoopStart AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID AND tdd.wCompNo = at.wCompNo AND tdd.wChipStoreType = at.wChipStoreType;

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

			--CheckPoint 3.5
			IF (SELECT COUNT(*) FROM @RunCheckPoint WHERE  CheckPointNum = 3) > 0 BEGIN
				SELECT N'增加完To記錄' as RecordMark, * FROM #sTransferModelDtl;
			END		

			------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
			
			SET @sLoopStart = 1;

			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM(SELECT TranID FROM #sTransferModelDtl GROUP BY TranID) AS tbl))
			BEGIN

				--增加 或 加大 現場提款額 記錄, 模擬 現場 提錢
				--如果 貨幣不同, 因為其他場館用RATE 卡轉換時已直接提取, 所以應變為減少

				DECLARE @sCurrCheck CHAR(1) = (SELECT TOP 1 CASE WHEN tdd.wCurrCode = tdd2.wCurrCode THEN 'Y' ELSE 'N' END
						FROM #sTransferModelDtl tdd
							INNER JOIN #sTransferModelDtl tdd2 
							ON tdd.TranID = tdd2.TranID  
							AND tdd.wTransferTranType != tdd2.wTransferTranType      
							AND tdd.wPairNum = tdd2.wPairNum 
							AND tdd.wCompNo = tdd2.wCompNo           
						WHERE tdd.TranID = @sLoopStart
							AND tdd.wTransferTranType = 'FROM' 
							AND tdd.wTransferType in ('CHIP','CAPITAL')
							AND tdd.wPairNum = 0
							AND tdd.wCompNo = @pCompNo)

				IF (ISNULL(@sCurrCheck,'Y') = 'Y')
				BEGIN
  
					IF (SELECT COUNT(1) 
							FROM #sTransferModelDtl tdd
							WHERE tdd.TranID = @sLoopStart
								AND tdd.wTransferTranType = 'FROM' 
								AND tdd.wTransferType in ('CHIP','CAPITAL')
								AND tdd.wPairNum = 0
								AND tdd.wCompNo = @pCompNo) = 0
					BEGIN
                                     
						-- 要同增加 存C 贏錢
						;WITH cteGrpChip AS (
							SELECT TranID
								,wCurrCode
								,wToCurrCode
								,wFxRate
								,wToFxRate
								,wToFxRateToHKD
								,wChipStoreType
								,wToLocationGrp
							FROM #NoEqualCompNoTable
							WHERE TranID = @sLoopStart
							GROUP BY TranID
								,wCurrCode
								,wToCurrCode
								,wFxRate
								,wToFxRate
								,wToFxRateToHKD
								,wChipStoreType
								,wToLocationGrp
						)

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
									WHERE tdd.TranID = at.TranID
									AND tdd.wTransferTranType = 'FROM' 
									AND tdd.wTransferType in ('CHIP','CAPITAL')
									AND tdd.wChipStoreType = at.wChipStoreType) * CASE WHEN at.wCurrCode != at.wToCurrCode THEN at.wFxRate ELSE 1 END 									
								,wPenalty = 0
								,wCurrCode = at.wToCurrCode			
								,wFxRate = at.wToFxRate
								,wFxRateToHKD = at.wToFxRateToHKD			
								,wRefNo = tdd.wRefNo				
								,wRemark = tdd.wRemark	
								,wSysRemark = tdd.wSysRemark		
								,wLocationGrp = at.wToLocationGrp	
								,wChipStoreType = at.wChipStoreType	
								,wPairNum = 0
							FROM #sTransferModelDtl tdd
								INNER JOIN  cteGrpChip at ON tdd.TranID = at.TranID AND wTranSeq = 1;

					END
					ELSE
					BEGIN  				
												
  						-- 如果本身有提現場, 需要增加另一隻STORE TYPE
						;WITH cteGrpChip AS (
							SELECT TranID
								,wCurrCode
								,wToCurrCode
								,wFxRate
								,wToFxRate
								,wToFxRateToHKD
								,wChipStoreType
								,wToLocationGrp
							FROM #NoEqualCompNoTable
							WHERE TranID = @sLoopStart
							GROUP BY TranID
								,wCurrCode
								,wToCurrCode
								,wFxRate
								,wToFxRate
								,wToFxRateToHKD
								,wChipStoreType
								,wToLocationGrp
						), cteMissStoreChip AS (
							SELECT gc.* FROM cteGrpChip gc
							INNER JOIN #sTransferModelDtl tdd
							on tdd.TranID = gc.TranID
							AND tdd.wCompNo = @pCompNo
							AND tdd.wTransferTranType = 'FROM' 
							AND tdd.wTransferType = 'CHIP'
							AND tdd.wType = 'B'
							AND tdd.wChipStoreType != gc.wChipStoreType	
							--如果有兩條已經齊左兩種TYPE
							AND ((SELECT COUNT(*) FROM #sTransferModelDtl tdd2 WHERE tdd2.wCompNo = @pCompNo AND tdd2.wTransferType = 'CHIP' AND tdd2.wType = 'B' AND tdd2.wTransferTranType = 'FROM' AND tdd2.TranID = tdd.TranID) != 2)					
						)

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
								,wAmount = 0 									
								,wPenalty = 0
								,wCurrCode = at.wToCurrCode			
								,wFxRate = at.wToFxRate
								,wFxRateToHKD = at.wToFxRateToHKD			
								,wRefNo = tdd.wRefNo				
								,wRemark = tdd.wRemark	
								,wSysRemark = tdd.wSysRemark		
								,wLocationGrp = at.wToLocationGrp	
								,wChipStoreType = at.wChipStoreType	
								,wPairNum = 0
							FROM #sTransferModelDtl tdd
								INNER JOIN  cteMissStoreChip at ON tdd.TranID = at.TranID AND wTranSeq = 1
							WHERE (SELECT COUNT(1) FROM cteMissStoreChip) = 1 

						------------------------------------------------------------------------------------------------------------------------------------------------------------------------

						UPDATE tdd Set tdd.wAmount = (SELECT SUM(Subtdd.wAmount) 
														FROM #sTransferModelDtl Subtdd
															INNER JOIN  #NoEqualCompNoTable at ON at.TmpID = @sLoopStart 
																								  AND Subtdd.TranID = at.TranID	
																								  AND Subtdd.wTransferTranType = 'FROM' 
																								  AND Subtdd.wTransferType in ('CHIP','CAPITAL')
														WHERE Subtdd.wChipStoreType = tdd.wChipStoreType)
							,tdd.DtlID = (SELECT TOP 1 DtlID FROM #sTransferModelDtl WHERE wPairNum != 0 AND wTransferTranType = 'FROM' AND TranID = @sLoopStart ORDER BY DtlID desc )
							,tdd.wTranSeq = 1000
						FROM  #sTransferModelDtl tdd
						WHERE tdd.TranID = @sLoopStart
							AND tdd.wCompNo = @pCompNo
							AND tdd.wTransferTranType = 'FROM' 
							AND tdd.wTransferType in ('CHIP','CAPITAL');

					END
				END
				ELSE
				BEGIN											
                
						UPDATE tdd Set tdd.wAmount = tdd.wAmount - ISNULL((SELECT SUM(Subtdd.wAmount) 
														FROM #sTransferModelDtl Subtdd
															INNER JOIN  #NoEqualCompNoTable at ON at.TmpID = @sLoopStart 
																								  AND Subtdd.TranID = at.TranID	
																								  AND Subtdd.wTransferTranType = 'TO' 
																								  AND Subtdd.wPairNum != 0),0)
							,tdd.wTranSeq = 1000
						FROM  #sTransferModelDtl tdd
						WHERE tdd.TranID = @sLoopStart
							AND tdd.wCompNo = @pCompNo
							AND tdd.wTransferTranType = 'TO' 
							AND tdd.wPairNum = 0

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
	----TranID 300 營運海外回M 入數, 要用回M COMPNO
	UPDATE tdd SET tdd.wCompNo = @pCompNo
		FROM #sTransferModelDtl tdd 
		WHERE tdd.wTransferTranType = 'FROM' 
			AND tdd.wTransferType = 'CASH'
			AND TranID != 300;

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
	--5. Check asign compno by not enough credit
	---------------------------
	
	--1. Check Amount Balance 
	--2015-10-20 
	--相同貨幣AMOUNT HKD 相等
	--不同貨幣AMOUNT HKD 相差少於2%
	IF @pErrCode = 0 BEGIN

		DECLARE @sCheckBal INT = 0;

		SELECT @sCheckBal = COUNT(1) 
			FROM (SELECT Fmdata.TranID, Fmdata.wAmount, SUM(ToData.wAmount * ToData.wFxRate + ToData.wPenalty * ToData.wFxRate) AS wToAmount 
					FROM (SELECT TranID, wCurrCode, SUM(wAmount * wFxRate + wPenalty * wFxRate) AS wAmount 
							FROM #sTransferModelDtl 
							WHERE wTransferTranType = 'FROM'
							GROUP BY TranID, wCurrCode ) AS Fmdata 
						INNER JOIN #sTransferModelDtl AS ToData ON Fmdata.TranID = ToData.TranID AND ToData.wTransferTranType = 'TO' AND Fmdata.wCurrCode = ToData.wCurrCode
					GROUP by Fmdata.TranID,Fmdata.wAmount) AS BalData
		WHERE BalData.wAmount != BalData.wToAmount;

		IF	(@sCheckBal = 0)
		BEGIN
			SELECT @sCheckBal = COUNT(1) 
				FROM (SELECT Fmdata.TranID, Fmdata.wAmount, SUM(ToData.wAmount * ToData.wFxRate + ToData.wPenalty * ToData.wFxRate) AS wToAmount 
						FROM (SELECT TranID, SUM(wAmount * wFxRate + wPenalty * wFxRate) AS wAmount 
								FROM #sTransferModelDtl 
								WHERE wTransferTranType = 'FROM'
								GROUP BY TranID) AS Fmdata 
							INNER JOIN #sTransferModelDtl AS ToData ON Fmdata.TranID = ToData.TranID AND ToData.wTransferTranType = 'TO'
						GROUP by Fmdata.TranID,Fmdata.wAmount) AS BalData
			WHERE BalData.wAmount > BalData.wToAmount * 1.02 OR BalData.wAmount < BalData.wToAmount * 0.98;
		END 

		--IF (@sCheckBal > 0)
		--BEGIN
		--	SET @pErrCode = 401;
		--	SET @pErrMsg = 'Incorrect Balance';
		--END
	END
	-----------------------------------------------------------
	--2. Check Enough Credit
	-- 存款 - 凍結 - 取款 不能 < 0 
	-- ** 以全球計算..即提取港幣時,其他貨幣凍結都需要考慮

	-- Review 2015-10-06
	/*
		提取款 及 總存款
		各貨幣以 日RATE 化HKD 作對比
		可負數為HKD
	*/
	-- Review 2015-10-20
	/*
		各場提取後, 非可負數戶口 各場館不能負數
	*/

	IF @pErrCode = 0 BEGIN
		DECLARE @sCheckCredit INT = 0;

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
			,SUM(FLOOR(ISNULL(ab.wStoreCashChip,0)) - ISNULL(ab.wHoldChipAmt,0))
			--加入即時存入作計算, 因月息股本等會先作存卡
			+ ISNULL((SELECT SUM(wAmount) FROM #sTransferChipAmount WHERE wCurrCode = ab.wCurrCode AND wAgentCodeIn = ab.wAgentCodeIn),0)			 	
			AS wBalAmount
			FROM dbo.mAgentBal ab
			RIGHT JOIN (
				SELECT wAgentCodeIn
				FROM #sTransferModelDtl
				WHERE wTransferTranType = 'FROM'
					AND wTransferType IN ('CHIP')
					AND wType = 'B'
					AND wPairNum = 0
				GROUP BY wAgentCodeIn
			) Dtl ON ab.wAgentCodeIn = Dtl.wAgentCodeIn	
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


		SELECT @sCheckCredit = COUNT(1)
		FROM (
			SELECT ts.wAgentCodeIn
				,ISNULL(cteabs.wBalAmountHKD,0) 
				- ts.wAmountHKD 
				- CASE WHEN ag.wStoreNegative = 'Y' THEN ISNULL(ag.wStoreNegativeAmt, 0) ELSE 0 END AS wTotSetAmt_Cash 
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
			--SET @pErrMsg = 'Not enough Credit';
			SET @pErrMsg = N'全球結存不足';


			-- Temp Keep Log
			--------------------------------------------------------------------------------------------------------------------------
			DECLARE         	
            @sLogRtnCodeLog INT,
            @sLogErrMessageLog NVARCHAR(4000),
			@sTmpErrMsg NVARCHAR(max),
			@sLogAgent VARCHAR(14),
			@sLogAmountBal NUMERIC(18,4),
			@sLogAmount NUMERIC(18,4),
			@sLogAmountNegative NUMERIC(18,4),
			@sLogTable NVARCHAR(MAX)

			  

			;WITH cteDayRate AS (
				SELECT wCurr AS wCurrCode
					,wToCurr AS wToCurrCode
					,wFxRate
				FROM dbo.fnGetCurrListByDate('', 'HKD', dbo.fnUTC8Now())
			),cteAgentBalSum AS (
				SELECT ab.wAgentCodeIn
				,ab.wCurrCode
				,SUM(ISNULL(ab.wStoreCashChip,0) - ISNULL(ab.wHoldChipAmt,0))
				--加入即時存入作計算, 因月息股本等會先作存卡
				+ ISNULL((SELECT SUM(wAmount) FROM #sTransferChipAmount WHERE wCurrCode = ab.wCurrCode AND wAgentCodeIn = ab.wAgentCodeIn),0)			 	
				AS wBalAmount
				FROM dbo.mAgentBal ab
				RIGHT JOIN (
					SELECT wAgentCodeIn
					FROM #sTransferModelDtl
					WHERE wTransferTranType = 'FROM'
						AND wTransferType IN ('CHIP')
						AND wType = 'B'
						AND wPairNum = 0
					GROUP BY wAgentCodeIn
				) Dtl ON ab.wAgentCodeIn = Dtl.wAgentCodeIn	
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

			SELECT @sLogAgent = ts.wAgentCodeIn
				,@sLogAmountBal = ISNULL(cteabs.wBalAmountHKD,0) 
				,@sLogAmount = ts.wAmountHKD 
				,@sLogAmountNegative = CASE WHEN ag.wStoreNegative = 'Y' THEN ISNULL(ag.wStoreNegativeAmt, 0) ELSE 0 END 
			FROM cteTransferSum_HKD ts
			LEFT JOIN cteAgentBalSum_HKD cteabs
				ON ts.wAgentCodeIn = cteabs.wAgentCodeIn
			INNER JOIN mAgent ag
				ON ag.wAgentCodeIn = ts.wAgentCodeIn

			SET @sLogTable = (			
				SELECT * FROM #sTransferModelDtl tmd
					FOR XML RAW('sTransferModelDtl')
			)

			SET @sTmpErrMsg = CONCAT(cast(@pXML as nvarchar(max)),CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
			,'Agent : ',@sLogAgent,CHAR(10),CHAR(11)
			,'Bal : ',@sLogAmountBal,CHAR(10),CHAR(11)
			,'Amount : ',@sLogAmount,CHAR(10),CHAR(11)
			,'AmountNegative : ',@sLogAmountNegative,CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
			,@sLogTable);		
       
			-- Write Log
  			EXEC spa.WriteErrorLog @pMainCompNo, @pCompNo, 'SetTransferCentre_Check', @sTmpErrMsg, @sLogRtnCodeLog OUTPUT, @sLogErrMessageLog OUTPUT
        

			--------------------------------------------------------------------------------------------------------------------------

		END
  
		--各場提取後, 非可負數戶口 各場館不能負數--------------------------------------------------------------
		IF (@sCheckCredit = 0)
		BEGIN
			WITH cteTransferSum AS (
			SELECT wAgentCodeIn		
				,wCompNo		
				,wCurrCode
				,SUM(wAmount)
				--加入即時存入作計算, 因月息股本等會先作存卡
				- ISNULL((SELECT SUM(wAmount) FROM #sTransferChipAmount WHERE wCompNo = tmd.wCompNo AND wCurrCode = tmd.wCurrCode AND wAgentCodeIn = tmd.wAgentCodeIn),0)
				AS wAmount
			FROM #sTransferModelDtl tmd
			WHERE wTransferTranType = 'FROM'
				AND wTransferType IN ('CHIP')
				AND wType = 'B'
			GROUP BY wAgentCodeIn,wCurrCode,wCompNo			
			)

			SELECT @sCheckCredit = COUNT(1) 
			FROM cteTransferSum ts 
			INNER JOIN dbo.mAgent ag
			ON ts.wAgentCodeIn = ag.wAgentCodeIn
			LEFT JOIN dbo.mAgentBal ab 
			ON ts.wAgentCodeIn = ab.wAgentCodeIn
			AND ts.wCompNo = ab.wCompNo
			AND ts.wCurrCode = ab.wCurrCode
			WHERE ISNULL(ab.wStoreCashChip,0) - ts.wAmount < 0 
			AND ag.wStoreNegative = 'N'
			
			
			--需要處理TRAN 入面轉帳金額..

			--IF (@sCheckCredit > 0)
			--BEGIN
			--	SET @pErrCode = 4021;
			--	--SET @pErrMsg = 'Not enough Credit in company';
			--	SET @pErrMsg = N'指定場館結存不足';
			--END
		END             

		
		-- 提取貨幣 結存不能少於凍結數				
		IF (@sCheckCredit = 0)
		BEGIN
			WITH cteTransferSum AS (
			SELECT wAgentCodeIn		
				,wCurrCode
				,SUM(wAmount)
				--加入即時存入作計算, 因月息股本等會先作存卡
				- ISNULL((SELECT SUM(wAmount) FROM #sTransferChipAmount WHERE wCurrCode = tmd.wCurrCode AND wAgentCodeIn = tmd.wAgentCodeIn),0)
				AS wAmount
			FROM #sTransferModelDtl tmd
			WHERE wTransferTranType = 'FROM'
				AND wTransferType IN ('CHIP')
				AND wType = 'B'
			GROUP BY wAgentCodeIn,wCurrCode		
			), cteBalSum AS (
				SELECT ts.wCurrCode, ts.wAmount, ag.wStoreNegative, SUM(FLOOR(ISNULL(ab.wStoreCashChip,0))) AS wStoreCashChip, SUM(ISNULL(ab.wHoldChipAmt,0)) AS wHoldChipAmt
				FROM cteTransferSum ts 
				INNER JOIN dbo.mAgent ag
				ON ts.wAgentCodeIn = ag.wAgentCodeIn
				LEFT JOIN dbo.mAgentBal ab 
				ON ts.wAgentCodeIn = ab.wAgentCodeIn
				AND ts.wCurrCode = ab.wCurrCode
				GROUP BY ts.wCurrCode, ts.wAmount, ag.wStoreNegative
			)

			SELECT @sCheckCredit = COUNT(1) 
			FROM cteBalSum
			WHERE wAmount > wStoreCashChip - wHoldChipAmt
			AND wStoreNegative = 'N'
			
			IF (@sCheckCredit > 0)
			BEGIN
				SET @pErrCode = 4022;
				SET @pErrMsg = N'提取貨幣大於全球凍結數';
			END

		END 

	END
	-----------------------------------------------------------
	--3. Check CompNo Has Right

	IF @pErrCode = 0 AND (SELECT COUNT(1) FROM #sTransferModelDtl WHERE wTransferTranType = 'CHIP' ) > 0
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
			AND HasRight.wHasRight = 'N') > 0
		BEGIN
			SET @pErrCode = 403;
			--SET @pErrMsg = 'Not enough Right';
			SET @pErrMsg = N'沒有權限提取該場館結存';
		END		
	END
	-----------------------------------------------------------
	--4. Check IOU Return more than settle.
	IF @pErrCode = 0 AND (SELECT COUNT(*) FROM #sTransferModelDtl WHERE wTransferTranType = 'IOU' AND wTransferTranType = 'TO') > 0
	BEGIN
		IF((SELECT SUM(CASE WHEN tdd.wAmount + IOU.wTotSetAmt > IOU.wAmount THEN 1 ELSE 0 END)
				FROM #sTransferModelDtl tdd
					INNER JOIN eIOUTran IOU ON tdd.wRefNo = IOU.wRefNo AND IOU.wStatus='O' AND IOU.wTranType IN ('CIO','IO','SO')
				WHERE wTransferTranType = 'IOU' 
					 AND tdd.wTransferTranType = 'TO') > 0)
		BEGIN
			SET @pErrCode = 404;
			--SET @pErrMsg = 'IOU Over Return';
			SET @pErrMsg = N'還款金額過大';
		END

		IF((SELECT SUM(CASE WHEN tdd.wAmount + IOU.wTotSetAmt > IOU.wAmount THEN 1 ELSE 0 END)
				FROM #sTransferModelDtl tdd
					 INNER JOIN eSpecialIOUTran IOU ON tdd.wRefNo = IOU.wRefNo AND IOU.wStatus='O' AND IOU.wTranType IN ('CIO','IO','SO','CWO','TSO')
				WHERE wTransferTranType = 'IOU' 
					AND	tdd.wTransferTranType = 'TO') > 0)
		BEGIN
			SET @pErrCode = 404;
			--SET @pErrMsg = 'IOU Over Return';
			SET @pErrMsg = N'還款金額過大';
		END
	END
	-----------------------------------------------------------

	--需要加入內部數作計算....

	--5. Check asign compno by not enough credit
	--IF @pErrCode = 0 BEGIN
	--	SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 405 ELSE 0 END
	--			--,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN 'Not Enough Win Chip' ELSE '' END		           
	--			,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN N'贏錢 結存不足' ELSE '' END		           
	--	FROM #sTransferModelDtl tdd
	--	LEFT JOIN dbo.mAgentBal ab ON tdd.wAgentCodeIn = ab.wAgentCodeIn
	--	AND tdd.wCompNo = ab.wCompNo
	--	AND tdd.wCurrCode = ab.wCurrCode
	--	WHERE wChipStoreType = 'WIN' AND wTransferType = 'CHIP' AND wType = 'B' AND wTransferTranType = 'FROM' AND ISNULL(ab.wChip_Win,0) < tdd.wAmount 
	--END 



	--2015-09-24
	------------------------------------Update Location Grp----------------------------------------------

	UPDATE tdd SET wLocationGrp = CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END FROM #sTransferModelDtl tdd INNER JOIN dbo.mCompany mc ON tdd.wCompNo = mc.wCompNo WHERE tdd.wCompNo > 0	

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
			,wRemark				NVARCHAR(1500)
			,wSysRemark				NVARCHAR(1500)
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
			,wChipStoreType			VARCHAR(10)
			,wCustomerRid			BIGINT
			,wCustomerCName			NVARCHAR(100)			
		)

		INSERT INTO @TranTable (Update_Seq,TranID,DtlID,wTranSeq,wTranSubSeq,wTransferTranType,wTransferType,wType,wRefNo,RowID,wTranAgentCodeIn
			,wIntAgentCodeIn,wRelateAgentCodeIn,wCompNo,wLocationGrp,wCurrCode,wCurDateTime,wRemark,wSysRemark,wIsInternalTran,wAmount,wPenalty,wPairNum,wAction,wFxRate,wFxRateToHKD,wChipStoreType,wCustomerRid,wCustomerCName)
			SELECT 0,TranID,DtlID,wTranSeq,'0',wTransferTranType,wTransferType,wType,wRefNo,RowID,wAgentCodeIn
				,null,null,wCompNo,wLocationGrp,wCurrCode,@sCurDateTime,wRemark,wSysRemark,'N',wAmount,wPenalty,wPairNum,'Y',wFxRate,wFxRateToHKD,wChipStoreType,'-1',''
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
						AND ((Dtl.wTransferType in ('CASH','CAPITAL','IOU','SPIOU') AND tt.wCompNo = @pCompNo)
						OR (tt.wTransferType = 'CHIP' AND Dtl.wTransferType = 'CAPITAL') --解凍
						);

		------------------------------------------------------------------------------

		--CheckPoint 5
		IF (SELECT COUNT(1) FROM @RunCheckPoint WHERE  CheckPointNum = 5) > 0 BEGIN
			SELECT N'起始交易數據' AS RecordMark, * 
				FROM @TranTable tt
					LEFT JOIN #sChipTranDtl ChipDtl	ON tt.DtlID = ChipDtl.DtlID
				ORDER BY tt.TranID,tt.DtlID,tt.wTranSeq;
		END  


		SELECT tt.TranID,tt.wCompNo,wChipStoreType,tt.wAmount 
		INTO #sSpecialStoreWinAmountLst
		FROM @TranTable tt 
		WHERE tt.wPairNum = 0 
		AND tt.wCompNo = @pCompNo
		AND tt.wTransferType = 'CHIP'
		AND tt.wTransferTranType = 'FROM'

		--CheckPoint 9
		IF (SELECT COUNT(1) FROM @RunCheckPoint WHERE  CheckPointNum = 9) > 0 BEGIN
			SELECT N'本館提款總數' AS RecordMark, * 
				FROM #sSpecialStoreWinAmountLst
		END  

		SELECT 
			IDENTITY(INT) AS TmpID
			,tt.TranID
			,id_num
			,Dtl.wTranSeq
			,tt.wCompNo			AS wFmCompNo
			,Dtl.wCompNo		AS wToCompNo					
			,tt.wLocationGrp	AS wFmLocationGrp
			,Dtl.wLocationGrp	AS wToLocationGrp			
			,tt.wCurrCode		AS wFmCurrCode
			,Dtl.wCurrCode		AS wToCurrCode	
			,tt.wFxRate			AS wFmFxRate
			,Dtl.wFxRate		AS wToFxRate	
			,tt.wFxRateToHKD	AS wFmFxRateToHKD
			,Dtl.wFxRateToHKD	AS wToFxRateToHKD	
			,tt.wTransferType	AS wFmTransferType
			,Dtl.wTransferType	AS wToTransferType
			,tt.wChipStoreType	AS wChipStoreType

			,CASE 
			WHEN tt.wCurrCode != Dtl.wCurrCode THEN (tt.wAmount  + tt.wPenalty) * ((Dtl.wAmount + Dtl.wPenalty) / Dtl.wTllToAmount)
			WHEN Dtl.wTransferType IN ('IOU','SPIOU') THEN Dtl.wAmount + Dtl.wPenalty 
			ELSE tt.wAmount  + tt.wPenalty END 			
			- ISNULL(CASE WHEN tt.wTransferType IN ('CHIP','CAPITAL') AND tt.wType IN ('I','M','S','F','C') AND 
				Dtl.wTransferType IN ('CHIP','CAPITAL') AND Dtl.wType IN ('I','M','S','F','C') 
				THEN (SELECT SUM(wAmount + wPenalty) FROM @TranTable WHERE TranID = tt.TranID AND wTransferType IN ('IOU','SPIOU') AND wTransferTranType = 'TO') ELSE 0 END,0) 			
			AS wAmount	
			
			,(CASE 
			WHEN tt.wCurrCode != Dtl.wCurrCode THEN (tt.wAmount  + tt.wPenalty)  * ((Dtl.wAmount + Dtl.wPenalty) / Dtl.wTllToAmount)
			WHEN Dtl.wTransferType IN ('IOU','SPIOU') THEN Dtl.wAmount + Dtl.wPenalty
			ELSE tt.wAmount + tt.wPenalty END 
			- ISNULL(CASE WHEN tt.wTransferType IN ('CHIP','CAPITAL') AND tt.wType IN ('I','M','S','F','C') AND 
				Dtl.wTransferType IN ('CHIP','CAPITAL') AND Dtl.wType IN ('I','M','S','F','C') 
				THEN (SELECT SUM(wAmount + wPenalty) FROM @TranTable WHERE TranID = tt.TranID AND wTransferType IN ('IOU','SPIOU') AND wTransferTranType = 'TO') ELSE 0 END,0) )
			* CASE WHEN tt.wCurrCode != Dtl.wCurrCode THEN tt.wFxRate ELSE 1 END 
			AS wToAmount	
			,'N' AS wIsCheck
			,Dtl.wRefno		
		INTO #sSpecialStoreWinLst 
		FROM @TranTable tt
			 INNER JOIN (SELECT tdd.*
							,ChipDtl.wIOURefNo , ChipDtl.wRefNoOrg AS wChipwRefNoOrg , CapDtl.wRefNoOrg AS wCapRefNoOrg
							,(SELECT SUM(wAmount) FROM #sTransferModelDtl WHERE TranID = tdd.TranID AND wTransferTranType = tdd.wTransferTranType AND wPairNum = tdd.wPairNum) AS wTllToAmount
							FROM #sTransferModelDtl tdd 
								 LEFT JOIN #sChipTranDtl ChipDtl ON tdd.DtlID = ChipDtl.DtlID
								 LEFT JOIN #sCapitalTranDtl CapDtl ON tdd.DtlID = CapDtl.DtlID
							WHERE tdd.wTransferTranType = 'TO'						
						) AS Dtl ON tt.TranID = Dtl.TranID 
									AND tt.wTransferTranType != Dtl.wTransferTranType
									AND (tt.wCompNo != Dtl.wCompNo OR tt.wCurrCode != Dtl.wCurrCode)
									AND tt.wTransferTranType = 'FROM'
									AND tt.wPairNum = Dtl.wPairNum
			LEFT JOIN #sChipTranDtl ChipDtl	ON tt.DtlID = ChipDtl.DtlID 
			LEFT JOIN #sCapitalTranDtl CapDtl ON tt.DtlID = CapDtl.DtlID							
		WHERE
			-- Chip I TO CASH -- 如果係存單類,因有部份提單,或提多單. 要FILTER 走
			-- IOU 如果部份提單後會FILTER 走左,所以要加返
			((tt.wTransferType IN ('CHIP','CAPITAL') AND tt.wType IN ('I','M','S','F','C')
			AND ISNULL(ChipDtl.wRefNoOrg,'') = ISNULL(dtl.wChipwRefNoOrg,'')
			AND ISNULL(CapDtl.wRefNoOrg,'') = ISNULL(dtl.wCapRefNoOrg,''))
			OR Dtl.wTransferType IN ('IOU','SPIOU')
			)
			-- OTHER
			OR (tt.wTransferType NOT IN ('CHIP','CAPITAL') OR tt.wType NOT IN ('I','M','S','F','C'))
			-- 凍結存款不用做任何內部交易
			AND NOT (tt.wTransferType = 'CAPITAL' AND tt.wType = 'H')
			AND tt.wCompNo = @pCompNo
			AND (SELECT COUNT(*) FROM #sSpecialStoreWinAmountLst) > 1
 
	  --CheckPoint 12
	  IF (SELECT COUNT(1) FROM @RunCheckPoint WHERE  CheckPointNum = 12) > 0 BEGIN
	  	SELECT N'需要修正數據源' AS RecordMark, * 
	  		FROM #sSpecialStoreWinLst
	  END  

	  --Speaical handle Amount from STORE and WIN
	  --如果同時提存C 贏錢 再還會JOIN 錯AMOUNT, 需要修正
	  --做法為計算最後提款數再JOIN 回原數據
	  IF ((SELECT COUNT(*) FROM #sSpecialStoreWinAmountLst) > 1)
	  BEGIN
  
		--因為不同貨幣用比例計算,所以需要先修正..
		IF ((SELECT TOP 1 CASE WHEN wFmCurrCode != wToCurrCode THEN 'Y' END FROM #sSpecialStoreWinLst) = 'Y')
		BEGIN
  
			WITH cteSumDiffCurrCodeAmt AS(
				SELECT wToCompNo, SUM(wAmount) AS wAmount, SUM(wToAmount) AS wToAmount
				FROM #sSpecialStoreWinLst
				GROUP BY wToCompNo
			)

			UPDATE sswl SET 
			wAmount = sdcca.wAmount,
			wToAmount = sdcca.wToAmount
			FROM #sSpecialStoreWinLst sswl
			INNER JOIN cteSumDiffCurrCodeAmt sdcca
			ON sswl.wToCompNo = sdcca.wToCompNo

			--CheckPoint 12
			IF (SELECT COUNT(1) FROM @RunCheckPoint WHERE  CheckPointNum = 12) > 0 BEGIN
	  		SELECT N'不同貨幣,需要修正數據源' AS RecordMark, * 
	  			FROM #sSpecialStoreWinLst
			END        
			      
		END      
      
		DECLARE @sSpecialAmountLoopCount INT = (SELECT COUNT(*) FROM #sSpecialStoreWinLst);

		IF @sSpecialAmountLoopCount > 0 BEGIN
			SET @sLoopStart = 1

			WHILE (@sLoopStart <= @sSpecialAmountLoopCount)
			BEGIN
				DECLARE 
				@sFixAmount NUMERIC(18,6),
				@sFixAmountHKD NUMERIC(18,6),
				@sSpecialAmount NUMERIC(18,6),
				@sChipStoreType VARCHAR(10)							

				SELECT @sSpecialAmount = sswal.wAmount
				,@sChipStoreType = sswl.wChipStoreType
				FROM #sSpecialStoreWinLst sswl 
				INNER JOIN            
				#sSpecialStoreWinAmountLst sswal
				ON sswl.wFmCompNo = sswal.wCompNo
				AND sswl.TmpID = @sLoopStart
				AND sswl.wChipStoreType = sswal.wChipStoreType

				-- 修正記錄
				UPDATE sswl SET 
				wAmount = CASE WHEN wAmount >= @sSpecialAmount THEN @sSpecialAmount ELSE wAmount END
				,wToAmount = CASE WHEN wAmount >= @sSpecialAmount THEN @sSpecialAmount ELSE wAmount END * CASE WHEN sswl.wFmCurrCode != sswl.wToCurrCode THEN sswl.wFmFxRate ELSE 1 END  
				,wIsCheck = 'Y'         
				,@sFixAmount = CASE WHEN wAmount >= @sSpecialAmount THEN @sSpecialAmount ELSE wAmount END
				,@sFixAmountHKD = CASE WHEN wAmount >= @sSpecialAmount THEN @sSpecialAmount ELSE wAmount END * CASE WHEN sswl.wFmCurrCode != sswl.wToCurrCode THEN sswl.wFmFxRate ELSE 1 END                 
				FROM #sSpecialStoreWinLst sswl
				WHERE sswl.TmpID = @sLoopStart

				-- 修正次記錄
				UPDATE sswl SET 
				wAmount = sswl.wAmount - @sFixAmount
				,wToAmount = sswl.wToAmount - @sFixAmountHKD
				FROM #sSpecialStoreWinLst sswl
				INNER JOIN 
				#sSpecialStoreWinLst sswl_Org
				ON sswl.wFmCompNo = sswl_Org.wFmCompNo
				AND sswl.wToCompNo = sswl_Org.wToCompNo
				AND sswl.wTranSeq = sswl_Org.wTranSeq
				AND sswl.wChipStoreType != sswl_Org.wChipStoreType
				WHERE sswl_Org.TmpID = @sLoopStart 
				AND sswl.wIsCheck = 'N'

				-- 扣掉POOL 中金額
				UPDATE sswal SET
				wAmount = @sSpecialAmount - sswl.wAmount
				FROM #sSpecialStoreWinLst sswl 
				INNER JOIN            
				#sSpecialStoreWinAmountLst sswal
				ON sswl.wFmCompNo = sswal.wCompNo
				AND sswl.TmpID = @sLoopStart
				AND sswl.wChipStoreType = sswal.wChipStoreType
					
				SET @sLoopStart = @sLoopStart + 1			         
			END          
		END
	  END    

	  --CheckPoint 13
	  IF (SELECT COUNT(1) FROM @RunCheckPoint WHERE  CheckPointNum = 13) > 0 BEGIN
	  	SELECT N'修正後數據源' AS RecordMark, * 
	  		FROM #sSpecialStoreWinLst
	  END  
	  
	  -- 如果 存單要對應IOU Refno
	  --Create Internal Transaction
	  --GROUP BY For 如果提單提部份, 要GROUP 埋做
	  ;WITH cteInternalSource AS (
		SELECT
			tt.TranID 
			,id_num
			,tt.wCompNo			AS wFmCompNo
			,Dtl.wCompNo		AS wToCompNo					
			,tt.wLocationGrp	AS wFmLocationGrp
			,Dtl.wLocationGrp	AS wToLocationGrp			
			,tt.wCurrCode		AS wFmCurrCode
			,Dtl.wCurrCode		AS wToCurrCode	
			,tt.wFxRate			AS wFmFxRate
			,Dtl.wFxRate		AS wToFxRate	
			,tt.wFxRateToHKD	AS wFmFxRateToHKD
			,Dtl.wFxRateToHKD	AS wToFxRateToHKD	
			,tt.wTransferType	AS wFmTransferType
			,Dtl.wTransferType	AS wToTransferType
			,tt.wChipStoreType	AS wChipStoreType

			-- 如果IOU 還多張,不同場, 要用ToAmount. 因為只會提一筆大數
			-- 如果提部份,同時還款,提款金額要修正為提單額減回M數.....
			-- 如果提卡回M 不同貨幣...而又相同場館..RATE 卡會錯...-- 所以不同貨幣用返wAmount 因為唔洗存返現場
			-- 如果提卡 不同貨幣轉多個戶口或回多張單...要按比例....
			,CASE 
			WHEN tt.wCurrCode != Dtl.wCurrCode THEN (tt.wAmount  + tt.wPenalty) * ((Dtl.wAmount + Dtl.wPenalty) / Dtl.wTllToAmount)
			WHEN Dtl.wTransferType IN ('IOU','SPIOU') THEN Dtl.wAmount + Dtl.wPenalty 
			ELSE tt.wAmount  + tt.wPenalty END 			
			- ISNULL(CASE WHEN tt.wTransferType IN ('CHIP','CAPITAL') AND tt.wType IN ('I','M','S','F','C') AND 
				Dtl.wTransferType IN ('CHIP','CAPITAL') AND Dtl.wType IN ('I','M','S','F','C') 
				THEN (SELECT SUM(wAmount + wPenalty) FROM @TranTable WHERE TranID = tt.TranID AND wTransferType IN ('IOU','SPIOU') AND wTransferTranType = 'TO') ELSE 0 END,0) 			
			AS wAmount	
			
			,(CASE 
			WHEN tt.wCurrCode != Dtl.wCurrCode THEN (tt.wAmount  + tt.wPenalty)  * ((Dtl.wAmount + Dtl.wPenalty) / Dtl.wTllToAmount)
			WHEN Dtl.wTransferType IN ('IOU','SPIOU') THEN Dtl.wAmount + Dtl.wPenalty
			ELSE tt.wAmount + tt.wPenalty END 
			- ISNULL(CASE WHEN tt.wTransferType IN ('CHIP','CAPITAL') AND tt.wType IN ('I','M','S','F','C') AND 
				Dtl.wTransferType IN ('CHIP','CAPITAL') AND Dtl.wType IN ('I','M','S','F','C') 
				THEN (SELECT SUM(wAmount + wPenalty) FROM @TranTable WHERE TranID = tt.TranID AND wTransferType IN ('IOU','SPIOU') AND wTransferTranType = 'TO') ELSE 0 END,0) )
			* CASE WHEN tt.wCurrCode != Dtl.wCurrCode THEN tt.wFxRate ELSE 1 END 
			AS wToAmount			

		FROM @TranTable tt
			 INNER JOIN (SELECT tdd.*
							,ChipDtl.wIOURefNo , ChipDtl.wRefNoOrg AS wChipwRefNoOrg , CapDtl.wRefNoOrg AS wCapRefNoOrg
							,(SELECT SUM(wAmount) FROM #sTransferModelDtl WHERE TranID = tdd.TranID AND wTransferTranType = tdd.wTransferTranType AND wPairNum = tdd.wPairNum) AS wTllToAmount
							FROM #sTransferModelDtl tdd 
								 LEFT JOIN #sChipTranDtl ChipDtl ON tdd.DtlID = ChipDtl.DtlID
								 LEFT JOIN #sCapitalTranDtl CapDtl ON tdd.DtlID = CapDtl.DtlID
							WHERE tdd.wTransferTranType = 'TO'						
						) AS Dtl ON tt.TranID = Dtl.TranID 
									AND tt.wTransferTranType != Dtl.wTransferTranType
									AND (tt.wCompNo != Dtl.wCompNo OR tt.wCurrCode != Dtl.wCurrCode)
									AND tt.wTransferTranType = 'FROM'
									AND tt.wPairNum = Dtl.wPairNum
			LEFT JOIN #sChipTranDtl ChipDtl	ON tt.DtlID = ChipDtl.DtlID 
			LEFT JOIN #sCapitalTranDtl CapDtl ON tt.DtlID = CapDtl.DtlID							
		WHERE
			-- Chip I TO CASH -- 如果係存單類,因有部份提單,或提多單. 要FILTER 走
			-- IOU 如果部份提單後會FILTER 走左,所以要加返
			((tt.wTransferType IN ('CHIP','CAPITAL') AND tt.wType IN ('I','M','S','F','C')
			AND ISNULL(ChipDtl.wRefNoOrg,'') = ISNULL(dtl.wChipwRefNoOrg,'')
			AND ISNULL(CapDtl.wRefNoOrg,'') = ISNULL(dtl.wCapRefNoOrg,''))
			OR Dtl.wTransferType IN ('IOU','SPIOU')
			)
			-- OTHER
			OR (tt.wTransferType NOT IN ('CHIP','CAPITAL') OR tt.wType NOT IN ('I','M','S','F','C'))
			-- 凍結存款不用做任何內部交易
			AND NOT (tt.wTransferType = 'CAPITAL' AND tt.wType = 'H')
      ), cteInternalSubSource AS (
		-- 如果重新JOIN 完修正RECORD , 數字會係最後數,所以GROUP 埋佢
		SELECT 
		cis.TranID
		,cis.id_num
		,cis.wFmCompNo
		,cis.wToCompNo		
		,cis.wFmLocationGrp
		,cis.wToLocationGrp	
		,cis.wFmCurrCode
		,cis.wToCurrCode	
		,cis.wFmFxRate
		,cis.wToFxRate	
		,cis.wFmFxRateToHKD
		,cis.wToFxRateToHKD	
		,cis.wFmTransferType
		,cis.wToTransferType
		,cis.wChipStoreType
		,ISNULL(sswl.wAmount,cis.wAmount) AS wAmount
		,ISNULL(sswl.wToAmount,cis.wToAmount) AS wToAmount
		,wRefno
		FROM cteInternalSource cis
		LEFT JOIN 
		#sSpecialStoreWinLst sswl
		ON cis.id_num = sswl.id_num
		AND	cis.wFmCompNo = sswl.wFmCompNo
		AND cis.wToCompNo = sswl.wToCompNo
		AND cis.wChipStoreType = sswl.wChipStoreType
		WHERE ISNULL(sswl.wAmount,cis.wAmount) > 0
	  ), cteInternal AS (
		SELECT * FROM cteInternalSubSource
		GROUP BY 
		TranID
		,id_num
		,wFmCompNo
		,wToCompNo		
		,wFmLocationGrp
		,wToLocationGrp	
		,wFmCurrCode
		,wToCurrCode	
		,wFmFxRate
		,wToFxRate	
		,wFmFxRateToHKD
		,wToFxRateToHKD	
		,wFmTransferType
		,wToTransferType
		,wChipStoreType
		,wAmount
		,wToAmount
		,wRefno
	  )

	  --有機會同一個館多過一條飛數, 需要GROUP 埋
	  SELECT IDENTITY(INT) AS TmpID
	  ,TranID
	  ,id_num
	  ,wFmCompNo
	  ,wToCompNo	
	  ,wFmLocationGrp
	  ,wToLocationGrp
	  ,wFmCurrCode
	  ,wToCurrCode	
	  ,wFmFxRate
	  ,wToFxRate	
	  ,wFmFxRateToHKD
	  ,wToFxRateToHKD
	  ,wFmTransferType
	  ,wToTransferType
	  ,wChipStoreType

	  --,wAmount
	  --,wToAmount
	  ,ROUND(SUM(wAmount),0) AS wAmount
	  ,ROUND(SUM(wToAmount),0) AS wToAmount
	  INTO #InternalTranTable 
	  FROM cteInternal 
	  WHERE wAmount > 0
	  GROUP BY 
	  TranID
	  ,id_num
	  ,wFmCompNo
	  ,wToCompNo	
	  ,wFmLocationGrp
	  ,wToLocationGrp
	  ,wFmCurrCode
	  ,wToCurrCode	
	  ,wFmFxRate
	  ,wToFxRate	
	  ,wFmFxRateToHKD
	  ,wToFxRateToHKD
	  ,wFmTransferType
	  ,wToTransferType
	  ,wChipStoreType

	  -------------------------------------------------------------------------------------------------------------------------------
	  	--CheckPoint 6
		IF (SELECT COUNT(*) FROM @RunCheckPoint WHERE  CheckPointNum = 6) > 0 BEGIN
			SELECT N'需要內部交易數據' AS RecordMark, * FROM #InternalTranTable;
		END
	  
	  -------------------------------------------------------------------------------------------------------------------------------

		--1蚊雞調整, 只有不同貨幣先需要調整
		IF ((SELECT COUNT(*) FROM #InternalTranTable WHERE wFmCurrCode != wToCurrCode) > 0)
		BEGIN
  
			SET @sLoopStart = 1

			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sResultTransferAmount))
			BEGIN
				DECLARE @sResultAmount NUMERIC(18,4),@sTTLAmount NUMERIC(18,4), @sAdjTranID INT
  
				SELECT @sResultAmount = wAmount,
				@sAdjTranID = TranID
				FROM #sResultTransferAmount
				WHERE TmpID = @sLoopStart

				SELECT @sTTLAmount = SUM(wToAmount)
				FROM #InternalTranTable
				WHERE TranID = @sAdjTranID

				-- In case got another problem......
				IF	(ABS(@sResultAmount-@sTTLAmount) < 200)
				BEGIN
				
					;WITH cteUpdateData AS (
					SELECT TOP 1 *
					FROM #InternalTranTable
					WHERE TranID = @sAdjTranID
					ORDER BY wToAmount desc)
                    
					UPDATE cteUpdateData SET 
					wToAmount = wToAmount + (@sResultAmount - @sTTLAmount)
				END               

				SET @sLoopStart = @sLoopStart + 1
			END          	

		END    
	  -------------------------------------------------------------------------------------------------------------------------------
	  	--CheckPoint 14
		IF (SELECT COUNT(*) FROM @RunCheckPoint WHERE  CheckPointNum = 14) > 0 BEGIN
			SELECT N'調整完1蚊雞後,需要內部交易數據' AS RecordMark, * FROM #InternalTranTable;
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
				, @sToAmount NUMERIC(18,4), @sToCurrCode VARCHAR(5), @sToFxRate NUMERIC(12,6), @sToFxRateToHKD NUMERIC(12,6)
				, @sStoreLocal CHAR(1) -- 如果不同貨幣,則直接提取,而不需要存入當地

				SELECT @sTranCase = CASE 
				WHEN wFmLocationGrp = wToLocationGrp AND wFmCurrCode = wToCurrCode THEN 1
				WHEN wFmLocationGrp = wToLocationGrp AND wFmCurrCode != wToCurrCode THEN 2
				WHEN wFmLocationGrp != wToLocationGrp AND wFmCurrCode != wToCurrCode THEN 3 
				WHEN wFmLocationGrp != wToLocationGrp AND wFmCurrCode = wToCurrCode THEN 3 END
				,@sid_num = id_num, @sToCompNo = wToCompNo, @sToLocationGrp = wToLocationGrp
				,@sFmAmount = wAmount
				,@sToAmount = wToAmount ,@sToCurrCode = wToCurrCode, @sToFxRate = wToFxRate, @sToFxRateToHKD = wToFxRateToHKD
				,@sStoreLocal = CASE WHEN wFmCurrCode = wToCurrCode THEN 'Y' ELSE 'N' END 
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
					UPDATE tt set wIntAgentCodeIn = (SELECT TOP 1 wAgentCodeIn FROM mAgent WHERE wType = 'STOREC' AND wCompNo = @sToCompNo AND wStatus = 'A')
						, wIsInternalTran = CASE WHEN wPairNum = 0 THEN 'N' ELSE 'Y' END
						, wAmount = FLOOR(wAmount)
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
						,wTransferType = 'CHIP'
						,wRelateTranType = ''
						,wType = 'B'
						,wRefNo
						,RowID = 0
						,wTranAgentCodeIn = (SELECT TOP 1 wAgentCodeIn FROM mAgent WHERE wType = 'STOREC' AND wCompNo = @sToCompNo AND wStatus = 'A')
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
						,wChipStoreType = ISNULL(tt.wChipStoreType,'STORE_C')
						,wCustomerRid = (SELECT TOP 1 RowID FROM dbo.mCustomer Cust
							INNER JOIN 
							(SELECT TOP 1 wAgentCodeIn,wCName FROM mAgent WHERE wType = 'STOREC' AND wCompNo = @sToCompNo AND wStatus = 'A') ag
							ON Cust.wAgentCodeIn = ag.wAgentCodeIn
							AND Cust.wCustCName = ag.wCName)
						,wCustomerCName = (SELECT TOP 1 wCName FROM mAgent WHERE wType = 'STOREC' AND wCompNo = tt.wCompNo AND wStatus = 'A')  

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
						,wTransferType = 'CHIP'
						,wRelateTranType = ''
						,wType = 'B'
						,wRefNo
						,RowID = 0 
						,wTranAgentCodeIn = (SELECT TOP 1 wAgentCodeIn FROM mAgent WHERE wType = 'STOREC' AND wCompNo = tt.wCompNo AND wStatus = 'A')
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
						,wChipStoreType = ISNULL(tt.wChipStoreType,'STORE_C')
						,wCustomerRid = (SELECT TOP 1 RowID FROM dbo.mCustomer Cust
							INNER JOIN 
							(SELECT TOP 1 wAgentCodeIn,wCName FROM mAgent WHERE wType = 'STOREC' AND wCompNo = tt.wCompNo AND wStatus = 'A') ag
							ON Cust.wAgentCodeIn = ag.wAgentCodeIn
							AND Cust.wCustCName = ag.wCName	)
						,wCustomerCName = (SELECT TOP 1 wCName FROM mAgent WHERE wType = 'STOREC' AND wCompNo = tt.wCompNo AND wStatus = 'A')  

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
						,wRelateAgentCodeIn = (SELECT TOP 1 wAgentCodeIn FROM mAgent WHERE wType = 'STOREC' AND wCompNo = tt.wCompNo AND wStatus = 'A')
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
						,wChipStoreType = ISNULL(tt.wChipStoreType,'STORE_C')  
						,wCustomerRid = (SELECT TOP 1 RowID FROM dbo.mCustomer Cust
							INNER JOIN 
							(SELECT TOP 1 wAgentCodeIn,wCName FROM mAgent WHERE wType = 'STOREC' AND wCompNo = tt.wCompNo AND wStatus = 'A') ag
							ON Cust.wAgentCodeIn = ag.wAgentCodeIn
							AND Cust.wCustCName = ag.wCName)
						,wCustomerCName = (SELECT TOP 1 wCName FROM mAgent WHERE wType = 'STOREC' AND wCompNo = tt.wCompNo AND wStatus = 'A')                   

					FROM @TranTable tt 
					WHERE id_num = @sid_num
						AND tt.wPairNum != 0
						AND ((tt.wTransferType = 'CHIP' AND tt.wType != 'I')
						OR (tt.wTransferType = 'CAPITAL' AND tt.wType NOT IN ('M','S','F','C')));


				END
  
                IF	@sTranCase = 2 
				BEGIN
					--1. AA1 CompNo 10 Out 5萬 CNY
					UPDATE tt set wIntAgentCodeIn = (SELECT wAgentCodeIn FROM mAgent WHERE wType = 'STORE' AND wAgentCode = 'RATE')
						, wIsInternalTran = CASE WHEN wPairNum = 0 OR @sStoreLocal = 'N' THEN 'N' ELSE 'Y' END
						, wAmount = FLOOR(wAmount)                      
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
						,wTransferType = 'CHIP'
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
						,wChipStoreType = ISNULL(tt.wChipStoreType,'STORE_C')	
						,wCustomerRid = (SELECT TOP 1 RowID FROM dbo.mCustomer Cust
							INNER JOIN 
							(SELECT TOP 1 wAgentCodeIn,wCName FROM mAgent  WHERE wType = 'STORE' AND wAgentCode = 'RATE') ag
							ON Cust.wAgentCodeIn = ag.wAgentCodeIn
							AND Cust.wCustCName = ag.wCName)
						,wCustomerCName = 'RATE'	
									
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
						,wTransferType = 'CHIP'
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
						,wChipStoreType = ISNULL(tt.wChipStoreType,'STORE_C')
						,wCustomerRid = (SELECT TOP 1 RowID FROM dbo.mCustomer Cust
							INNER JOIN 
							(SELECT TOP 1 wAgentCodeIn,wCName FROM mAgent  WHERE wType = 'STORE' AND wAgentCode = 'RATE') ag
							ON Cust.wAgentCodeIn = ag.wAgentCodeIn
							AND Cust.wCustCName = ag.wCName)	
						,wCustomerCName = 'RATE'
						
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
						,wFxRate = @sToFxRate
						,wFxRateToHKD = @sToFxRateToHKD
						,wPeriodCodeIn = NULL
						,wShiftDate = NULL
						,wShift = NULL
						,wChipStoreType = ISNULL(tt.wChipStoreType,'STORE_C')
						,wCustomerRid = (SELECT TOP 1 RowID FROM dbo.mCustomer Cust
							INNER JOIN 
							(SELECT TOP 1 wAgentCodeIn,wCName FROM mAgent  WHERE wType = 'STORE' AND wAgentCode = 'RATE') ag
							ON Cust.wAgentCodeIn = ag.wAgentCodeIn
							AND Cust.wCustCName = ag.wCName)
						,wCustomerCName = 'RATE'	
								
					FROM @TranTable tt 
					WHERE id_num = @sid_num
						AND tt.wPairNum != 0
						AND @sStoreLocal = 'Y'
						AND ((tt.wTransferType = 'CHIP' AND tt.wType != 'I')
						OR (tt.wTransferType = 'CAPITAL' AND tt.wType NOT IN ('M','S','F','C')));
					            
				END       
				
				IF	@sTranCase = 3 
				BEGIN
  
					DECLARE @sTranAgentCodeIn VARCHAR(14),
					@sTranAgentCode NVARCHAR(100),
					@sTranCustomerRID BIGINT
					
					SELECT @sTranAgentCodeIn = wAgentCodeIn
					,@sTranAgentCode = wAgentCode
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
						,@sTranAgentCode = wAgentCode
						FROM @sOSTransferMap osm 
						INNER JOIN #InternalTranTable itt ON
						itt.TmpID = @sLoopStart
						AND osm.wLocationGrp = itt.wFmLocationGrp
						AND (ISNULL(osm.wCompNo,'') = '' OR PATINDEX(CONCAT('%', itt.wFmCompNo , '%'), ISNULL(osm.wCompNo,'')) > 0) 
						AND PATINDEX('%D%', osm.wRateBase) > 0	
					END				
					
					SELECT @sTranCustomerRID = RowID FROM mCustomer WHERE wAgentCodeIn = @sTranAgentCodeIn AND wCustCName = @sTranAgentCode 			
					                
					--1. AA1 CompNo 10 Out 5萬 CNY
					UPDATE tt set wIntAgentCodeIn = @sTranAgentCodeIn
						, wIsInternalTran = CASE WHEN wPairNum = 0 OR @sStoreLocal = 'N' THEN 'N' ELSE 'Y' END
						, wAmount = FLOOR(wAmount)                     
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
						,wTransferType = 'CHIP'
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
						,wChipStoreType = ISNULL(tt.wChipStoreType,'STORE_C')			
						,wCustomerRid = @sTranCustomerRID
						,wCustomerCName = @sTranAgentCode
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
						,wTransferType = 'CHIP'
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
						,wChipStoreType = ISNULL(tt.wChipStoreType,'STORE_C')
						,wCustomerRid = @sTranCustomerRID
						,wCustomerCName = @sTranAgentCode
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
						,wFxRate = @sToFxRate
						,wFxRateToHKD = @sToFxRateToHKD
						,wPeriodCodeIn = NULL
						,wShiftDate = NULL
						,wShift = NULL
						,wChipStoreType = ISNULL(tt.wChipStoreType,'STORE_C')  
						,wCustomerRid = @sTranCustomerRID  
						,wCustomerCName = @sTranAgentCode                 
					FROM @TranTable tt 
					WHERE id_num = @sid_num
						AND tt.wPairNum != 0
						AND @sStoreLocal = 'Y'
						AND ((tt.wTransferType = 'CHIP' AND tt.wType != 'I')
						OR (tt.wTransferType = 'CAPITAL' AND tt.wType NOT IN ('M','S','F','C')));    
				END        

				SET @sLoopStart = @sLoopStart + 1;
			END
  
            
		END


		----------------------------------UPDATE ACTION-------------------------------------------
		---------------------------------Y = 做 | N = 唔做----------------------------------------

		/*
			-- CHIP I 原數據						要做 (因為會開新存單) (如果金額為零唔做,因為眼的為做內部數)

			--(CHIP 轉 CHIP)自己轉比自己			唔做
			-- CASH 如果 PairNum = 0				唔做 -1 等於內部交易			
		*/

		UPDATE tt SET
			wAction = CASE WHEN wTransferType = 'CHIP' AND tt.wType = 'I' AND wPairNum = 0 AND wAmount + ISNULL(wPenalty,0) > 0 THEN 'Y'
					  WHEN tt.wTranAgentCodeIn = ISNULL(tt.wIntAgentCodeIn,tt.wRelateAgentCodeIn) AND (wTransferType = 'CHIP' AND ISNULL(wRelateTranType,'') = '') THEN 'N' 
					  WHEN wTransferType = 'CASH' AND wPairNum = '0'  THEN 'N'	
					  WHEN wAmount + ISNULL(wPenalty,0) = 0 THEN 'N'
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
			SELECT * ,ROW_NUMBER() OVER (ORDER BY TranID, DtlID, wTranSeq, wTranSubSeq) AS RN
			FROM @TranTable tt 
		)
		
		UPDATE cteUpdateSeq SET Update_Seq = RN

		
		----------------------------Declare Update Table ---------------------------
		SELECT * INTO #sChipUpdate FROM dbo.eChipTran WHERE 1 = 0
        
		SELECT * INTO #sCapitalUpdate FROM dbo.eCapitalTran WHERE 1 = 0  
		UNION
		SELECT * FROM dbo.eCapitalTran WHERE 1 = 0      

		SELECT * INTO #sIOUUpdate FROM dbo.eIOUTran WHERE 1 = 0
		SELECT * INTO #sSPIOUUpdate FROM dbo.eSpecialIOUTran WHERE 1 = 0

		SELECT * INTO #sCustomerUpdate FROM dbo.mCustomer WHERE 1 = 0
				
		--------------------------------------------Run Transaction---------------------------------

		IF (@pTryRun = 'N' AND @pErrCode = 0)
		BEGIN

			IF @sBeginTranCount = 0 BEGIN
        		BEGIN TRAN
			END
  
				/****************************************************************************/    
				     
				-- Skip RecalAgentIOU
				declare @sContext_info varbinary(128)
				set @sContext_info = cast('skipRecalAgentIOU' as varbinary(128))
				set Context_info @sContext_info
                
				/****************************************************************************/
            
				-- Check and Add Customer
				IF (SELECT COUNT(1) FROM #sTransferModel WHERE ISNULL(wAgentCodeIn,'') = '' AND ISNULL(wDepositor,'') = '') > 0 
					AND (SELECT COUNT(1) FROM #sTransferModel WHERE ISNULL(wCustomerRid,-1) = -1 ) > 0
				BEGIN
					SET @pErrCode = 501
					RAISERROR ('NO Customer in Record', 16, 1);
				END
				ELSE
				BEGIN  

					DECLARE @sCustAgentCodeIn VARCHAR(14),
					@sCustCustomerRID BIGINT,
					@sCustIDNo VARCHAR(30)
					
					SELECT @sCustAgentCodeIn = wAgentCodeIn, @sCustomer = wDepositor, @sCustCustomerRID = wCustomerRid ,@sCustIDNo = wIDNo
					FROM #sTransferModel 

					UPDATE @TranTable SET wCustomerRid = @sCustCustomerRID
					WHERE wTranAgentCodeIn = @sCustAgentCodeIn
					
					SET @sLoopStart = 1
					WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @TranTable))
					BEGIN
                    
						SET @sXMLStr = ''
						IF ((SELECT CASE WHEN wCustomerRid > 1 THEN 'N' ELSE wAction END FROM @TranTable WHERE Update_Seq = @sLoopStart) = 'Y')
						BEGIN             
						
							SELECT @sXMLStr = (
							SELECT
							0 as RowID
							,wCompNo
							,(SELECT TOP 1 wCageCodeIn FROM mCage WHERE wCompNo = wCompNo) AS wCageCodeIn
							,wTranAgentCodeIn AS wAgentCodeIn
							,CASE WHEN ISNULL(wCustomerCName,'') = '' THEN @sCustomer ELSE wCustomerCName END AS wCustCName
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
							,wTransferType AS wType
							,@sUpdBy AS wUpdBy
							,@sUpdDt AS wUpdDt
							,CASE WHEN ISNULL(wCustomerCName,'') = '' THEN @sCustIDNo ELSE '' END AS wIDNo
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
							FROM @TranTable WHERE Update_Seq = @sLoopStart
							FOR XML RAW('Record'), ROOT('DataSet'))

							IF (ISNULL(@sXMLStr,'') != '' AND ISNULL(@sCustomer,'') != '')
							BEGIN
								EXEC [spa].[SetCustomer] @sXMLStr,'I',@pMainCompNo,@pNonceToken,'N',@sCustomerRID OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT
							END 

							IF @pErrCode > 0 BEGIN
							RAISERROR ('UPDATE CUSTOMER TRAN ERROR', 16, 1);
							END														
								
						END
						ELSE
						BEGIN

							-- Update Customer IDNo      
							SELECT @sCustomerRID = wCustomerRid FROM @TranTable WHERE Update_Seq = @sLoopStart;

							DELETE FROM #sCustomerUpdate

							INSERT INTO #sCustomerUpdate 
							SELECT TOP 1 * 									
								FROM [dbo].[mCustomer]  WHERE RowID = @sCustomerRID;

							IF ((SELECT TOP 1 ISNULL(data.wIDNo,'')
								FROM #sCustomerUpdate AS data 
								WHERE data.RowID = @sCustomerRID
								AND @sCustCustomerRID = @sCustomerRID) != ISNULL(@sCustIDNo,''))
							BEGIN

								UPDATE data SET data.wIDNo = @sCustIDNo
									FROM #sCustomerUpdate AS data 
									WHERE data.RowID = @sCustomerRID
									AND @sCustCustomerRID = @sCustomerRID;
									
								SELECT @sXMLStr = (SELECT * 
									FROM #sCustomerUpdate
									FOR XML RAW('Record'), ROOT('DataSet'));
				
								IF (ISNULL(@sXMLStr,'') != '' AND ISNULL(@sCustIDNo,'') != '')
								BEGIN
									EXEC [spa].[SetCustomer] @sXMLStr,'U',@pMainCompNo,@pNonceToken,'N',@sCustomerRID OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT;
								END
                            
								IF @pErrCode > 0 BEGIN
									RAISERROR ('UPDATE CUSTOMER TRAN ERROR', 16, 1);
								END
							END                          
  
  						END       
						              
						UPDATE @TranTable SET wCustomerRid = @sCustomerRID 
						,wCustomerCName = @sCustomer
						WHERE Update_Seq = @sLoopStart  
  
						SET  @sLoopStart = @sLoopStart + 1                        
					END
                            
				END
  
				--Update wCustomerCName-----------------------------------------------
				UPDATE @TranTable SET 
				wCustomerCName = (SELECT wCustCName FROM dbo.mCustomer WHERE RowID = wCustomerRid)
				WHERE ISNULL(wCustomerCName,'') = ''  
				-------------------------------------------------              
				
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
								SET data.wCashChip = tt.wAmount
									,data.wRemark = tt.wRemark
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
										,tt.wAmount									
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
								SELECT @sLoopStart AS RowID
									,tt.wCompNo AS wCompNo
									,(SELECT wCageCodeIn FROM mCage WHERE wCompNo = tt.wCompNo) AS wCageCodeIn
									,tt.wShiftDate AS wDate
									,dateadd(millisecond,@sLoopStart,tt.wCurDateTime) AS wCurDateTime
									,tt.wShift AS wShift
									,tt.wCurDateTime AS wOrgDate
									,'1' AS wCounter
									,CASE WHEN tt.wTransferTranType = 'FROM' THEN 'CR' ELSE 'CS' END AS wTranType
									,tt.wTranAgentCodeIn AS wAgentCodeIn
									,tt.wCustomerCName AS wDepositor
									,CASE WHEN tt.wTransferTranType = 'FROM' AND tt.wType = 'I' THEN tt.wRefNo ELSE '' END AS wRefNo
									,tt.wCurrCode AS wChipCode
									,ROUND(tt.wAmount,0,1) AS wCashChip
									,0 AS wNNChip
									,ISNULL(Dtl.wCashChip_ToNew,0) AS wCashChip_ToNew
									,0 AS wNNChip_ToNew
									,CASE WHEN tt.wType = 'B' THEN tt.wChipStoreType ELSE Dtl.wStoreType  END AS wStoreType
									,tt.wType AS wType
									,tt.wRemark AS wRemark
									,CASE WHEN tt.wType = 'I' AND tt.wTransferTranType = 'FROM' THEN 'C' ELSE 'O' END AS wStatus
									,NULL AS wLastSettleDate
									,0 AS wTotSetAmt_Cash
									,0 AS wTotSetAmt_NN
									,tt.wPeriodCodeIn AS wPeriodCodeIn 
									,1 AS wPrtPage
									,1 AS wPrtRow
									,CASE WHEN tt.wType = 'B' THEN '' ELSE Dtl.wRefNoOrg  END AS wLinkRefNo
									,@pGUID AS wGuid
									,@sUpdBy AS wUpdBy
									,@sUpdDt AS wUpdDt
									,0 AS wGrpTotAmt_Cash
									--,CASE WHEN ag.wType = 'STORE' THEN 'N' ELSE wIsInternalTran END AS wIsInternal
									,wIsInternalTran AS wIsInternal
									,'N' AS wIsInterest
									,'N' AS wInterestYearMth
									,@sAuthBy AS wAuthBy
									,Dtl.wIOURefNo AS wIOURefNo
									--,wGuidType
									,tt.wCustomerRid AS wCustomerRid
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
									,data.wAmount = tt.wAmount
									,data.wAmountHKD = tt.wAmount * tt.wFxRateToHKD
									,data.wCurrCode = tt.wCurrCode
									,data.wFxRate = tt.wFxRateToHKD
									,data.wCreditDay = tt.wCreditDay
									,data.wPenaltyRate = tt.wPenaltyRate
									,data.wTranType = tt.wTranType
								FROM #sIOUUpdate AS data
								INNER JOIN (
									SELECT tt.RowID
										,tt.wAmount
										,tt.wCurrCode
										,tt.wFxRateToHKD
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
								EXEC test.SetIOUTran_LMF @sXMLStr,'U',@pMainCompNo,@pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output
							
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
								EXEC test.SetIOUTran_LMF @sXMLStr,'D',@pMainCompNo,@pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output
							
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
									,tt.wCustomerCName AS wBorrower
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
									,tt.wCustomerRid AS wCustomerRid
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
									,Dtl.wIOUContractNo AS wIOUContractNo
									--,wIOUContractNoAgentCodeIn
									,Dtl.wCashIOUContractNo AS wCashIOUContractNo
									--,wSettleInstantTranNo
									,dateadd(millisecond,@sLoopStart,tt.wCurDateTime) AS wCheckOutDateTime
									,Dtl.wBPlayRefNo AS wBPlayRefNo
									--,wFBPlayRefNo
									,Dtl.wTelbSessionID AS wTelbSessionID
									,tt.wSysRemark AS wSysRemark
									,@pGUID AS wGuid
									,Dtl.wIOUSource

								FROM @TranTable tt
								LEFT JOIN #sIOUTranDtl  Dtl
								ON tt.DtlID = Dtl.DtlID
								WHERE Update_Seq = @sLoopStart								
								FOR XML RAW('Record'), ROOT('DataSet') )
								
								--------------------EXEC INSERT IOU TRAN--------------------------
								EXEC test.SetIOUTran_LMF @sXMLStr,'I',@pMainCompNo,@pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output
							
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
									,data.wAmount = tt.wAmount
									,data.wAmountHKD = tt.wAmount * tt.wFxRateToHKD
									,data.wCurrCode = tt.wCurrCode
									,data.wFxRate = tt.wFxRateToHKD
									,data.wCreditDay = tt.wCreditDay
									,data.wPenaltyRate = tt.wPenaltyRate
								FROM #sSPIOUUpdate AS data
								INNER JOIN (
									SELECT tt.RowID
										,tt.wAmount
										,tt.wCurrCode
										,tt.wFxRateToHKD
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
										,tt.wCustomerRid AS wCustomerRid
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
										,Dtl.wIOUSource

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
									,ISNULL(Dtl.wOrgDate,ISNULL(Dtl.wInsertDate,tt.wCurDateTime)) AS wOrgDate
									,CASE WHEN tt.wTransferTranType = 'FROM' THEN 'CR' ELSE 'CS' END AS wTranType
									,tt.wTranAgentCodeIn AS wAgentCodeIn
									,tt.wCustomerCName AS wDepositor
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
									,wRefNoOrg AS wLinkRefNo
									,@pGUID AS wGuid
									,@sUpdBy AS wUpdBy
									,@sUpdDt AS wUpdDt
									,CASE WHEN ag.wType = 'STORE' THEN 'N' ELSE wIsInternalTran END AS wIsInternal
									,'N' AS wIsInterest
									,'N' AS wInterestYearMth
									,@sAuthBy AS wAuthBy
									,tt.wCustomerRid AS wCustomerRid
									,Dtl.wRate AS wRate
									--,wIsIncludeCredit
									,NULL AS wVoidRid
									,'N' AS wIsVoid
									,Dtl.wIOURid AS wIOURid
									,Dtl.wIOUType AS wIOUType
									,Dtl.wIOURefNo AS wIOURefNo
									,NULL AS wFreezeType
									,Dtl.wOperateRefNo AS wOperateRefNo
									,Dtl.wForeignRefNo AS wForeignRefNo
									,Dtl.wForeignTourNo AS wForeignTourNo
									,tt.wCurrCode AS wCurrCode
									,tt.wFxRateToHKD AS wFxRate
									,tt.wAmount * tt.wFxRateToHKD AS wAmountHKD
									,ISNULL(Dtl.wAmount_ToNew,0) * tt.wFxRate AS wAmount_ToNewHKD
									,0 AS wTotSetAmtHKD
									, 0 AS wGrpTotAmtHKD
									--,wToken
									,Dtl.wMType AS wMType
									,Dtl.wBPlayRefNo AS wBPlayRefNo
									,'' AS wFBPlayRefNo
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

				/****************************************************************************/ 
				-- Run Recal IOU
				DECLARE @sRecalAgentLst VARCHAR(MAX) = 
				 SUBSTRING((SELECT ',' + wTranAgentCodeIn FROM @TranTable WHERE wTransferType IN ('IOU','SPIOU') FOR XML PATH('')),2,1000) 

				IF ISNULL(@sRecalAgentLst,'') != ''
				BEGIN				             
					EXEC util.RecalAgentIOU @sRecalAgentLst
				END
				/****************************************************************************/ 


				------------------------ Insert eTransferCentre -----------------------------

				INSERT INTO eTransferCentre
				(wGuid
				,wCompNo	
				,wShiftDate
				,wShift			
				,wUsrLineGrp
				,wUpdBy
				,wAuthBy
				,wUpdDt
				,wCanVoid
				,wRemark
				,wSMSRemark)
				SELECT 
				@pGUID
				,@pMainCompNo
				,@pMainShiftDate
				,@pMainShift
				,@sUserLineGrp
				,@sUpdBy
				,@sAuthBy
				,@sUpdDt
				,@sCanVoid
				,@sRemark
				,@sSMSRemark
				WHERE 
				(SELECT COUNT(*) FROM eTransferCentre WHERE wGuid = @pGUID) = 0 				


			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN			
        		COMMIT
			END
		END

		-------------------------------- Run Result ---------------------------------

		---Special Handle 還罰息需要顯示記錄, 實際會係SETIOUTRAN 到做
		SELECT TranID,DtlID,wTranSeq,wTranSubSeq,wTranAgentCodeIn,wRefNo,wAmount,wPenalty,wCurrCode,wLocationGrp,wFxRate,wFxRateToHKD
		INTO #sSPIOUIntPreview      
		FROM @TranTable
		WHERE wTransferTranType = 'TO' AND wTransferType = 'SPIOU' AND wPenalty > 0

		DECLARE @sSPIOUIntPreviewCount INT = 0

		SELECT @sSPIOUIntPreviewCount = COUNT(*) FROM #sSPIOUIntPreview

		IF @sSPIOUIntPreviewCount > 0
		BEGIN
			
			INSERT INTO @TranTable
			SELECT Update_Seq = 0
				,TranID = spp.TranID
				,DtlID = spp.DtlID
				,wTranSeq = spp.wTranSeq
				,wTranSubSeq = spp.wTranSubSeq
				,wTransferTranType = 'TO'
				,wTransferType = 'CHIP'
				,wRelateTranType = ''
				,wType = 'B'
				,wRefNo = ''
				,RowID = 0
				,wTranAgentCodeIn = 

				-- 海外 - 華1
				CASE WHEN spiou.wType = 'F' THEN '1000028328'
				WHEN spiou.wType = 'Y' THEN 
					-- 營運卡
					CASE WHEN spiou.wCheckOutDatetime IS NULL OR spiou.wCheckOutDatetime >= '20140301' THEN '2000000001' 
					-- 太股3388
					WHEN spiou.wCheckOutDatetime BETWEEN '20131201' AND '20140228' THEN '9500020232'
					-- 華1
					ELSE '1000028328' END 
				ELSE (SELECT wValue From mSysTable Where wItemCode = 'IOUPENALTY_CHIPB') END

				,wIntAgentCodeIn = NULL
				,wRelateAgentCodeIn = wTranAgentCodeIn
				,wCompNo
				,wLocationGrp = spp.wLocationGrp
				,wCurrCode = spp.wCurrCode
				,wCurDateTime
				,wRemark = ''
				,wSysRemark = ''
				,wIsInternalTran = 'N'
				,wAmount = 0
				,wPenalty = spp.wPenalty
				,wPairNum = -1
				,wAction = 'Y'
				,wFxRate = spp.wFxRate
				,wFxRateToHKD = spp.wFxRateToHKD					
				,wPeriodCodeIn = NULL
				,wShiftDate = NULL
				,wShift = NULL
				,wChipStoreType = 'STORE_C'
			FROM #sSPIOUIntPreview spp
			INNER JOIN dbo.eSpecialIOUTran spiou
			ON spp.wRefNo = spiou.wRefNo        
			AND spiou.wTranType IN ('CIO','IO','SO','CWO','TSO')   
		END      		
		
		-----------------------------------------------------------------------------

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
		,wStoreType =CASE WHEN tt.wTransferType = 'CHIP' AND tt.wType = 'B' THEN tt.wChipStoreType ELSE ISNULL(ChipDtl.wStoreType,IOUDtl.wReturnType) END 
		,tt.wRefNo
		,tt.RowID
		,wTranAgentCodeIn
		,ag1.wAgentCode AS wTranAgentCode
		,ag1.wAgentCode_Display AS wTranAgentCode_Display
		,ISNULL(tt.wIntAgentCodeIn,tt.wRelateAgentCodeIn) AS wRelateAgentCodeIn
		,ag2.wAgentCode AS wRelateAgentCode
		,tt.wCompNo
		,mc.wCName AS wCompCName
		,CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END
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
		,tt.wCustomerRid AS wCustomerRID
		,tt.wCustomerCName AS wCustomer

		
		FROM @TranTable tt 
		INNER JOIN mCompany mc on tt.wCompNo = mc.wCompNo
		LEFT JOIN mAgent ag1 on tt.wTranAgentCodeIn = ag1.wAgentCodeIn
		LEFT JOIN mAgent ag2 on ISNULL(tt.wIntAgentCodeIn,tt.wRelateAgentCodeIn) = ag2.wAgentCodeIn
		LEFT JOIN #sChipTranDtl ChipDtl on tt.DtlID = ChipDtl.DtlID
		LEFT JOIN #sIOUTranDtl IOUDtl on tt.DtlID = IOUDtl.DtlID
		LEFT JOIN #sCapitalTranDtl sctd ON tt.DtlID = sctd.DtlID

		IF (@pRtnTable = 'Y' OR @pTryRun = 'Y')
		BEGIN
			SELECT * FROM @Result
			WHERE wAction = 'Y'
			ORDER BY  TranID, DtlID, wTranSeq, wTranSubSeq 
		END
  
  		--CheckPoint 1000
		IF (SELECT COUNT(1) FROM @RunCheckPoint WHERE  CheckPointNum = 1000) > 0 BEGIN
			SELECT N'Xml Chip Dtl' AS RecordMark, * FROM #sChipTranDtl;
			SELECT N'Xml IOU Dtl' AS RecordMark, * FROM #sIOUTranDtl;
			SELECT N'Xml Capital Dtl' AS RecordMark, * FROM #sCapitalTranDtl;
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
	IF OBJECT_ID('tempdb..#sTransferChipAmount') IS NOT NULL
		DROP TABLE #sTransferChipAmount
	IF OBJECT_ID('tempdb..#sResultTransferAmount') IS NOT NULL
		DROP TABLE #sResultTransferAmount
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
