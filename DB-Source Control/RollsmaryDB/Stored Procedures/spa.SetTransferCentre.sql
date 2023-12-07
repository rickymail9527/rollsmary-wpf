SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetTransferCentre]
(

	/*
		版面:綜合理財,綜合借貸,月結出佣,B數結算,RollBack,月息派發,即出,場面V3帳房Request
	*/



	@pXML			XML,
	@pTryRun		CHAR(1),
    @pNonceToken	VARCHAR(64), 
	@pRtnTable		CHAR(1) = 'Y',
	@pGUID			VARCHAR(30) OUTPUT,
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(1000) OUTPUT
	
)
AS

--DECLARE 

--@pXML			XML =convert(xml,N'<DataSet><ChipTranDtl wStoreType="" wTtlAmt="0" DtlID="1"/><TransferModelDtl RunData="Y" TranID="1" DtlID="1" wTranSeq="1" RowID="0" wAgentCodeIn="6100027824" wTransferTranType="FROM" wTransferType="CHIP" wType="B" wCompNo="51" wCageCodeIn="5100000001" wCounter="1" wAmount="50000" wPenalty="0" wCurrCode="HKD" wFxRate="1" wFxRateToHKD="1.000000" wRefNo="" wRemark="" wSysRemark="[提取 (AAAAAE) 725組 666 蔡XX 金額(萬) 5 港幣]&#x0D;&#x0A;[貸款單號 M#A142585 金額(萬) 5 港幣，歸還罰息(萬) 0 港幣]"/><IOUTranDtl wReturnType="C" wCreditDay="0" wFxRateHKD="0" wAmountForeign="0" wRateType="D" wHoldStoreRate="0" wMaxIOUHoldAmt="0" wCreditAgentCodeIn="" wSourceCurrCode="" wSourceFxRate="0" wIOUDialRID="0" wHoldYearMth="" DtlID="2"/><TransferModelDtl RunData="Y" TranID="1" DtlID="2" wTranSeq="2" RowID="0" wAgentCodeIn="" wTransferTranType="TO" wTransferType="IOU" wType="IOU" wCompNo="0" wCageCodeIn="" wCounter="" wAmount="50000" wPenalty="0.0000" wCurrCode="HKD" wFxRate="1.000000" wFxRateToHKD="1.000000" wRefNo="A142585" wRemark="" wSysRemark="[提取 (AAAAAE) 725組 666 蔡XX 金額(萬) 5 港幣]&#x0D;&#x0A;[貸款單號 M#A142585 金額(萬) 5 港幣，歸還罰息(萬) 0 港幣]"/><TransferModel wMainCompNo="10" wMainCageCodeIn="1000000001" wMainCounter="1" wCompNo="10" wCageCodeIn="1000000001" wCounter="1" wUpdBy="1000000124" wDepositor="莊子民" wCustomerRid="95000000173470" wIDNo="111" wFuncCd="FINANCIAL_CENTRE" wAgentCodeIn="6100027824" wSearchOverSea="Y" wRemark="" wSMSRemark="[提取 (AAAAAE) 725組 666 蔡XX 金額(萬) 5 港幣]&#x0D;&#x0A;[貸款單號 M#A142585 金額(萬) 5 港幣，歸還罰息(萬) 0 港幣]" wCheckGuid="Y" wCanVoid="Y" wRateBase="D" wType="" pSendSMS="True" wWithStore="Y" wWinFirst="Y" wSelfTransfer="N" wDiffCurrRtnMRate="N" wHardCodeFlow1="N" wSkipSpecialIOU="N" wCRMSkipIVR="N" wCRMSkipAuth="N" wRequestRID="0" wRequestSkipIVR="N" wIsBlackListTran="True" wIsRecalStoreType="N" wIsFreeHandlingFee="N" wAppRID="0" wBypassInactive="N" wIsBuyDiscountChip="N" wIsHiddenPlay="N"/></DataSet>'),

--@pTryRun		CHAR(1) = 'Y',
--@pNonceToken	VARCHAR(64) = '', 
--@pRtnTable		CHAR(1) = 'Y',
--@pGUID			VARCHAR(30) = '20211118162540145_1000_STC',
--@pErrCode		INT = 0 ,
--@pErrMsg		NVARCHAR(1000) 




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
		,wCageCodeIn			VARCHAR(14)
		,wCageCName				NVARCHAR(30)
		,wCounter				VARCHAR(2)	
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
		,wPrtPage				INT					-- 1 = Print & SMS | 0 = No action

	)
--	SELECT * FROM  @Result	RETURN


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
											--INSERT INTO @RunCheckPoint VALUES (13) -- 修正後數據源	0818
											
											--INSERT INTO @RunCheckPoint VALUES (6) -- 需要內部交易數據
											--INSERT INTO @RunCheckPoint VALUES (14) -- 調整完1蚊雞後,需要內部交易數據											
											--INSERT INTO @RunCheckPoint VALUES (18) -- 調整完提款記錄
											--INSERT INTO @RunCheckPoint VALUES (7) -- 計算內部交易後 交易數據	
											--INSERT INTO @RunCheckPoint VALUES (20) -- 計算資金類轉換後 交易數據	
											

											--INSERT INTO @RunCheckPoint VALUES (8) -- 海外營運回M 後自動轉帳到 海外卡|營運卡
											--INSERT INTO @RunCheckPoint VALUES (16) -- 暫存未取 自動轉帳到 海外卡|營運卡
											--INSERT INTO @RunCheckPoint VALUES (19) -- InsertRollingBatch

											--INSERT INTO @RunCheckPoint VALUES (1000) -- 最後detail

											/***************************************************************************/

											/*
											
												-- FxRate | FxRateToHKD
												From Record -- Amount * FxRate = To CurrCode Amount | Amount * FxRateToHKD = HKD Amount
												To Record -- FxRate should be 1 

												** FxRate 如果係FROM RECORD 作用為轉換成TO RECORD 貨幣

												-------------------------------------------------------------------

												TranID

												*** TranID = 200 系統解凍
												*** TranID = 300 營運海外 M 存回
												*** TranID = 400 暫存未取
												*** TranID = 500 系統解凍存卡

												*** TranID = 51000 Special Checking

												-------------------------------------------------------------------

												RowNum 
						
												*** RowNum = 1100000 調整指定公司提款 
												*** RowNum = 1200000 調整指定公司提款 
												*** RowNum = 1300000 調整指定公司提款 
												*** RowNum = 1400000 調整指定公司提款 
												*** RowNum = 1500000 調整指定公司提款 
												*** RowNum = 1600000 調整指定公司提款 
																								
												*** RowNum = 100000 CompNo 0 

												*** RowNum = 20000 Fill CompNo Not Equal to Main CompNo

												*** RowNum = 200000 如果提其他館需要在本管加入一條對應類別提款

												*** RowNum = 30000 營運海外 M 存回 Fm
												*** RowNum = 31000 營運海外 M 存回 To

												*** RowNum = 40000 暫存未取 Fm
												*** RowNum = 41000 暫存未取 To

												*** RowNum = 50000 系統解凍存卡 (凍卡出M)

												*** RowNum = 60000 系統解凍 Fm
												*** RowNum = 61000 系統解凍 To

												*** RowNum = 70000 解凍 (凍M)


												-------------------------------------------------------------------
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
											(停用)馬濠1		日月RATE						澳門和馬尼拉COD飛數
											(停用)馬晨1		日月RATE						澳門和馬尼拉晨麗飛數

											馬尼拉		日月RATE						澳門和馬尼拉飛數
											卡11			日月RATE						澳門和卡卡灣飛數

											越南			日月RATE						澳門和越南飛數
											--------------------------------------------------------------------------------------------

											2016-04-14
											--暫存未取 自動轉帳到 海外卡|營運卡

											2016-06-24
											--回M 如果有HOLD 卡, 自動解凍

											2016-09-20
											--連本金, @sWithStore 為Y 則Store_C 當WIN 用

											2016-09-26
											--海外MARKER 沒有wCheckOutDateTime 則不做 海外卡

											2016-10-11
											--加入IOUSource (XML - IOUTranSourceDtl)

											2016-10-19
											--加入 @sWinFirst 為Y 則以WIN 為先

											2016-11-23
											--回 "凍卡出M" 計全球凍結數要先補回解凍部份

											2016-12-14
											--OP#6336
											--加入[期限可動用金額] & [單次可動用金額]
											--ON/OFF 
											--SELECT * FROM dbo.mSysTable mst WHERE mst.wItemCode = 'STOREOUT_LIMIT_CHECKING'

											2017-01-03
											--OP#2611
											--提取不同貨幣時要先存回戶口

											2017-02-02
											--OP#985 海外廳內部交易加入以公司匯率轉換之步驟
											--提其他貨幣回月RATE MARKER 單跨區轉換
											--提取貨幣先在本地用RATE 卡兌換成HKD,再跨區
											--HardCodeFlow1

											2017-02-16
											--Split Cage,Counter

											2017-04-07
											--加入存單MAPPING TABLE eChipTranMapping

											2017-04-19
											--Add Capital G

											2017-08-29
											--Add Skip Operate Tran

											2018-03-07
											--資金來源
											--wChip_S_Cash					STORE_C				現金				1
											--wChip_S_CashChip				STORE_CC			現金碼			2
											--wChip_S_Cheque				STORE_CH			本票				3
											--wChip_W_Remittance			WIN_R				匯款				4	*****2019-03-21改為不活用

											--wChip_W_Comm					WIN_C				佣金				1
											--wChip_W_Win					WIN					贏錢				2

											2021-01-11
											--資金來源-新錢
											--wChip_S_Cash_New				STORE_C_N			新現金			1
											--wChip_S_CashChip_New			STORE_CC_N			新現金碼			2
											--wChip_S_Cheque_New			STORE_CH_N			新本票			3
											--wChip_W_Remittance_New		WIN_R_N				新匯款			4	

											--wChip_W_Comm_New				WIN_C_N				新佣金			1
											--wChip_W_Win_New				WIN_N				新贏錢			2

											2021-06-15
											--wChip_Discount				CHIP_DIS			交易碼			1

											2018-05-05
											--Add RollingCentre
											--If have BatchGuid then insert to eRollingCentre

											2019-01-07
											--Add SUNERP PitTranRequest
											--有RequestRID就Set返PitTranRequest.SettleUUID, UUID = GUID

											****XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX****
											***************OP#26239 過數卡大改******************
											2019-03-21 
											--貨幣轉換統一用RATE 卡處理
											--RATE = 日匯
											--RATE2 = 月匯
											要先在同館用RATE 卡處理完,再用跨區過數卡飛數

											(1)澳門		: 用對方的跨境卡
											(2)菲律賓	: 馬尼拉
											(3)韓國		: 韓國10
											(4)越南		: 越南
											(5)柬埔寨	: 柬埔寨
											(6)澳洲		: 澳洲​

											****XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX****
											
											2019-06-10
											--[WIN2] / [CS1] / [馬5] 轉帳對方戶口改為匯款

											2020-03-03
											--OP#30771 轉帳後資金類改動 ---又改..
																						
											2020-12-11
											--OP#42111
											合資不活躍 - 所有功能暫停

											合資不達標, 舊錢可以做2件事
											1. 用舊錢回自己M, 回別人M都不可以
											2. 有申請Approve 的token 後, 可以用來出碼

											2021-01-11
											--加入資金來源-新錢

											2021-01-29
											-- 扣數順序
											連本金改為只係控制用唔用到海外不活用
											正常戶口
												開工
													本地 >舊>新		>不活用	>活用 
													海外 >舊>新		>活用	>不活用
												提存
													本地 >新>舊		>不活用	>活用 
													海外 >新>舊		>活用	>不活用
												回M,股本,月息
													本地 >舊>新		>不活用	>活用 
													海外 >舊>新		>活用	>不活用

											不達標 **無審批 *唔可以用舊錢*
												開工
													本地 >新			>不活用	>活用 
													海外 >新			>活用	>不活用
												提存
													本地 >新			>不活用	>活用 
													海外 >新			>活用	>不活用
												回M,股本,月息
													本地 >新			>不活用	>活用 
													海外 >新			>活用	>不活用

											不達標 **有審批
												開工
													本地 >舊>新		>不活用	>活用 
													海外 >舊>新		>活用	>不活用
												提存
													本地 >舊>新		>不活用	>活用 
													海外 >舊>新		>活用	>不活用

											**不活用次序
												1	現金		
												2	現金碼	
												3	本票		
												4	匯款	

											**活用次序
												1	佣金		
												2	贏錢		

											****XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX****
											2021-04-26
											--OP#43649 [Cage] 轉賬類型更改

											2021-06-01
											--OP#44145 [Cage] 同戶口貸幣轉換

											****XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX****
											2021-06-15
											--交易碼 CHIP_DIS

											買入價 99.5 : 100
											賣出價 100 : 99.3

											可以由..CASH, 新現金,新佣金, 新羸錢 以拆扣兌換成交易碼
											兌換需要經過數卡
											SELECT * FROM dbo.mSysTable mst  WHERE mst.wItemCode IN ('DISCOUNT_CHIP_AGENTCODEIN','DISCOUNT_CHIP_BUY_RATE','DISCOUNT_CHIP_SELL_RATE')


											交易碼只可以以同區錢兌換

											可以用交易碼情況
											1. 開工
											2. 回M
											3. 找消費

											**開工後交易必順先還原交易碼
											****XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX****


											****XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX****

											****************************************************************************/
											
	DECLARE
		@sAgentCodeIn				VARCHAR(14),
		@pStartTime					DATETIME2 = dbo.fnUTC8Now(),
		@pLockAgentCodeIn			VARCHAR(14), 
		@pEndTime					DATETIME2,
		@pMainCompNo				INT	= 0,
		@pMainCageCodeIn			VARCHAR(14),
		@pMainCounter				VARCHAR(2),
		@pMainShiftDate				DATE,
		@pMainShift					CHAR(1),
		@pCompNo					INT	= 0,
		@pCageCodeIn				VARCHAR(14),
		@pCounter					VARCHAR(2) = '1',
		@sCurDateTime				DATETIME2(7) = dbo.fnUTC8Now(),
		@sUpdDt						DATETIME2(7) = dbo.fnUTC8Now(),
		@sUpdBy						BIGINT,
		@sAuthBy					BIGINT,
    	@sBeginTranCount			INT = 0,
        @sDocHandle					INT,
		@sLoopStart					INT = 1,				--For loop
		@sSubLoopStart				INT = 1,				--For loop
    	@sUserLineGrp				NVARCHAR(10),
		@sAgentLineGrp				NVARCHAR(10),
		@sRowID						BIGINT = 0,		
		@sXMLStr					NVARCHAR(MAX),			-- For Update Record
		@sCustomerRID				BIGINT,
		@sCustomer					NVARCHAR(50),
		@sSearchOverSea				CHAR(1) = 'N',			-- CompNo 0 Search Oversea
		@sCanVoid					CHAR(1) = 'N',
		@sRemark					NVARCHAR(500) = '',
		@sSMSRemark					NVARCHAR(1500) = '',
		@sCheckGuid					CHAR(1) = 'N',			-- Pass by Client If Y check duplicate GUID
		@sRateBase					CHAR(1) = 'D',			-- Date Rate | Month Rate 決定過數卡
		@sType						VARCHAR(20) = '',		-- C_TO_W | W_TO_C Type in eTransferCentre
		@sFixStoreType				CHAR(1) = 'N',			-- Row 2422 固定StoreType
		@sWithStore					CHAR(1) = 'N',			-- Y = Store_C can Exchange | N = Only Win can Exchange
		@sWinFirst					CHAR(1) = 'N',			-- Y = use WIN first | N = use Store_C first
		@sSelfTransfer				CHAR(1) = 'N',			-- 自己轉自己 要處理過數卡
		@sDiffCurrRtnMRate			CHAR(1) = 'N',			-- 其他貨幣回月RATE單
		@sHardCodeFlow1				CHAR(1) = 'N',			-- OP#985
		@sSkipSpecialIOU			CHAR(1) = 'N',			-- N = 營運/海外MARKER 交易至營運卡/海1卡 , Y = 只做回M(取消用)
		@sRollingBatchGuid			VARCHAR(30) = '',		-- RollingCentre
		@sRollingCentreRefNo		VARCHAR(30) = '',		-- RollingCentre RefNo
		@sRollingCentrePlayType		VARCHAR(15) = '',		-- RollingCentre PlayType
		@sXMLStr_RollingCentreDtl	NVARCHAR(MAX),			-- RollingCentre XML
		@sRollingAgent				VARCHAR(14),			-- RollingCentre Agent
		@sProgramCentreRID			BIGINT,					-- ProgramCentre RID
		@sRequestRID				BIGINT,					-- PitTranRequest RID
		@sIsSkipSMS					VARCHAR(1) = 'N',		-- 還原交易內容唔出SMS		
		@sIsRecalStoreType			CHAR(1) = 'N',			-- 轉帳時..如果自己轉自己(跨貨幣) 類型不變, 如果不同戶...現金碼,本票不變, 其他變為現金
		@sIsFreeHandlingFee			CHAR(1) = 'N',			-- 存款時免手續費
		@sCF_NON_STANDARD			CHAR(1) = 'N',			-- 合資不達標
		@sCF_NON_STANDARD_org		CHAR(1) = 'N',			-- 合資不達標-戶口身份
		@sAppRID					BIGINT,					-- 審批TOKEN - 合資不達標需要審批
		@sBypassInactive			CHAR(1) = 'N',			-- ****不活躍(合資不達標)可以照做...凍結/解凍/消費/存錢
		@sNewFirst					CHAR(1) = 'Y',			-- 新錢先
		@sCanUseOld					CHAR(1) = 'Y',			-- 可以用舊錢
		@sCanUseNew					CHAR(1) = 'Y',			-- 可以用新錢
		@sONLock					CHAR(1) = 'Y',			-- 舊錢每月可提30萬/每日可提10萬 = Y = 唔可以用 N = 可以用
		@sFuncCd                    VARCHAR(100) = '',
		@sIsOneToOneProgram			CHAR(1) = 'N',			--一配一
		@sCFAmt_Daily_Org			DECIMAL(18,4),			--每日取舊存
		@sCFAmt_Monthly_Org			DECIMAL(18,4),			--每月取舊存
		@sCFAmt_Daily				DECIMAL(18,4),			--每日取舊存
		@sCFAmt_Monthly				DECIMAL(18,4),			--每月取舊存
		@sCFAmt_Daily_Limit			DECIMAL(18,4) = 100000,
		@sCFAmt_Monthly_Limit		DECIMAL(18,4) = 300000,
		@sCFAmt_Count_Limit			INT = 2,				--可連續多少天免批 2 = 第3日需要批
		@sCFAmt_ResetDate			DATETIME2,				--Reset Datetime.
		@sIsRtnMarker				VARCHAR(1) = 'N',		--回M FLOW 扣數次序唔同
		@sIsRtnMarker_OtherAgent	VARCHAR(1) = 'N',		--回M 其他戶口
		@sIsRtnMarker_Freeze		VARCHAR(1) = 'N',		--回M 凍結M
		@sCanUseDiscountChip		VARCHAR(1) = 'N',		--可以用交易碼	-開工,回M,找消費	
		@sIsBuyDiscountChip			VARCHAR(1) = 'N',		--買入交易碼時不能勾取交易碼
		@sMTBBatchGuid				VARCHAR(30) = '',		--eChipTranMTBFundInSource
		@sMTBRatio					DECIMAL(18,4) = 0,		--eChipTranMTBFundInSource Ratio
		@sXMLStr_FundInDtl			NVARCHAR(MAX),			--FundIn XML
		@sXMLStr_DiscountDtl		NVARCHAR(MAX),			--DiscountChip XML
		@sIsHiddenPlay				VARCHAR(1) = 'N',		--保密玩
		@sRollingUseOld				VARCHAR(1) = 'N',		--開工用舊錢
		@sStoreOldCapital_limit		DECIMAL(18,4) = 1000000,--開工 舊錢 本金 - 達標戶口100舊可以不用審批 OP#44962
		@sStoreOldCapital			DECIMAL(18,4) = 0,		--開工 舊錢 本金 - 達標戶口100舊可以不用審批 OP#44962
		@sStoreOldCapitalCurrCode	VARCHAR(3) = ''

    SET @sBeginTranCount = @@trancount;

    SELECT @pErrCode = 0, @pErrMsg = '';

	----------- OverSea Transfer Maping Table ------------
	DECLARE @sOSTransferMap TABLE (wAgentCode NVARCHAR(50), wLocationGrp VARCHAR(15), wCompNo varchar(50),wRateBase varchar(10),wAgentCodeIn VARCHAR(14),wExchangeCurrCode VARCHAR(30))

	INSERT INTO @sOSTransferMap
	SELECT N'馬尼拉' AS wAgentCode,'philip02' AS wLocationGrp,'' AS wCompNo, 'D,M' AS wRateBase,'',''
	UNION SELECT N'韓國10' AS wAgentCode,'kor01' AS wLocationGrp,'' AS wCompNo, 'D,M' AS wRateBase,'',''
	UNION SELECT N'越南' AS wAgentCode,'viet01' AS wLocationGrp,'' AS wCompNo, 'D,M' AS wRateBase,'',''
	UNION SELECT N'柬埔寨' AS wAgentCode,'camb01' AS wLocationGrp,'' AS wCompNo, 'D,M' AS wRateBase,'',''
	UNION SELECT N'澳洲' AS wAgentCode,'aust01' AS wLocationGrp,'' AS wCompNo, 'D,M' AS wRateBase,'',''
	
	UPDATE osm SET wAgentCodeIn = ag.wAgentCodeIn FROM @sOSTransferMap osm INNER JOIN mAgent ag ON osm.wAgentCode = ag.wAgentCode AND ag.wType = 'STORE'
	---------------------------------------------------------------------------------------------------------------

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
    
	------------------------------------------- Get Data from XML--------------------------------------------------

    SELECT * INTO
    	#sTransferModel
    FROM OPENXML (@sDocHandle, 'DataSet/TransferModel', 1)
	WITH (
		wMainCompNo				INT
		,wMainCageCodeIn		VARCHAR(14)
		,wMainCounter			VARCHAR(2)
		,wCompNo				INT
		,wCageCodeIn			VARCHAR(14)
		,wCounter				VARCHAR(2)
		,wUpdBy					BIGINT
		,wAuthBy				BIGINT
		,wDepositor				NVARCHAR(50)
		,wCustomerRid			BIGINT
		,wIDNo					VARCHAR(30)
		,wFuncCd				VARCHAR(100)
		,wAgentCodeIn			VARCHAR (14)
		,wSearchOverSea			CHAR(1)
		,wRemark				NVARCHAR(500)
		,wSMSRemark				NVARCHAR(1500)
		,wCheckGuid				CHAR(1)
		,wRateBase				VARCHAR(1)		-- D | M
		,wType					VARCHAR(20)		-- C_TO_W | W_TO_C
		,wCanVoid				CHAR(1)
		,wWithStore				CHAR(1)
		,wWinFirst				CHAR(1)
		,wFixStoreType			CHAR(1)
		,wSelfTransfer			CHAR(1)
		,wDiffCurrRtnMRate		CHAR(1)
		,wHardCodeFlow1			CHAR(1)
		,wSkipSpecialIOU		CHAR(1)
		,wRollingBatchGuid		VARCHAR(30)
		,wRollingCentreRefNo	VARCHAR(30)
		,wRollingCentrePlayType	VARCHAR(15)
		,wRollingAgentCodeIn	VARCHAR(14)
		,wProgramCentreRID		BIGINT
		,wRequestRID			BIGINT
		,wIsSkipSMS				VARCHAR(1)
		,wIsRecalStoreType		CHAR(1)
		,wIsFreeHandlingFee		CHAR(1)
		,wAppRID				BIGINT
		,wBypassInactive		CHAR(1)
		,wIsBuyDiscountChip		CHAR(1)
		,wIsHiddenPlay			CHAR(1)	
		,wMTBBatchGuid			VARCHAR(30)
		,wMTBRatio				DECIMAL(18,4)
    );

	SELECT	@sAgentCodeIn = wAgentCodeIn,
			@pMainCompNo = wMainCompNo, 
			@pMainCageCodeIn = wMainCageCodeIn,
			@pMainCounter = wMainCounter,
			@pCompNo = wCompNo, 
			@pCageCodeIn = wCageCodeIn,
			@pCounter = wCounter,
			@sUpdBy = wUpdBy, 
			@sAuthBy = wAuthBy, 
			@sSearchOverSea = ISNULL(wSearchOverSea,'N'),
			@sRemark = wRemark,
			@sSMSRemark = wSMSRemark,
			@sCheckGuid = ISNULL(wCheckGuid,'N'),
			@sRateBase = ISNULL(wRateBase,'D'),
			@sType = ISNULL(wType,''),
			@sCanVoid = ISNULL(wCanVoid,'N'),
			@sFixStoreType = ISNULL(wFixStoreType,'N'),
			@sWithStore = ISNULL(wWithStore,'N'),
			@sWinFirst = ISNULL(wWinFirst,'N'),
			@sSelfTransfer = ISNULL(wSelfTransfer,'N'),
			@sDiffCurrRtnMRate = ISNULL(wDiffCurrRtnMRate,'N'),
			@sHardCodeFlow1 = ISNULL(wHardCodeFlow1,'N'),
			@sSkipSpecialIOU = ISNULL(wSkipSpecialIOU,'N'),
			@sRollingBatchGuid = ISNULL(wRollingBatchGuid,''),
			@sRollingCentreRefNo = ISNULL(wRollingCentreRefNo,''),
			@sRollingCentrePlayType = ISNULL(wRollingCentrePlayType, 'A'),
			@sRollingAgent = ISNULL(wRollingAgentCodeIn,wAgentCodeIn),
			@sProgramCentreRID = ISNULL(wProgramCentreRID,0),
			@sRequestRID = ISNULL(wRequestRID, 0),
			@sIsSkipSMS = ISNULL(wIsSkipSMS,'N'),
			@sIsRecalStoreType = ISNULL(wIsRecalStoreType,'N'),
			@sIsFreeHandlingFee = ISNULL(wIsFreeHandlingFee,'N'),
			@sFuncCd = ISNULL(wFuncCd,''),
			@sAppRID = wAppRID,
			@sBypassInactive = ISNULL(wBypassInactive,'N'),
			@sIsBuyDiscountChip = ISNULL(wIsBuyDiscountChip,'N'),
			@sIsHiddenPlay = ISNULL(wIsHiddenPlay,'N'),
			@sMTBBatchGuid = ISNULL(wMTBBatchGuid,''),
			@sMTBRatio = ISNULL(wMTBRatio,0)
						
	FROM #sTransferModel;

	-- For Update eTransferCentre
	SELECT @pMainShiftDate = cs.wDate, @pMainShift = cs.wShift
		FROM eCompShift cs 
		WHERE cs.wCompNo = @pMainCompNo AND cs.wCageCodeIn = @pMainCageCodeIn AND cs.wComplete = 0 

	SET @sUserLineGrp = (SELECT wLineGrp FROM mUsr WHERE RowID = (SELECT TOP 1 wUpdBy FROM #sTransferModel) );
    
	--如果冇GUID 就要GEN, 有就要用返..同一GUID 為相同TRAN
	SET	@pGUID = CASE WHEN ISNULL(@pGUID,'') = '' THEN dbo.fnGetGuid(@pMainCompNo,'STC') ELSE @pGUID END
  
	--Check duplicate GUID
	IF @sCheckGuid = 'Y'
	BEGIN
		IF (SELECT COUNT(1) FROM dbo.eTransferCentre WITH (NOLOCK) WHERE wGuid = @pGUID) > 0  BEGIN
			SET @pErrCode = 10000001
			SET @pErrMsg = CONCAT(CHAR(10),N'唯一碼相同,記錄或已存在,請退出當前版面,及檢查相關數據是否已修改!' )
		END
	END  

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
		,wCageCodeIn			VARCHAR(14)
		,wCounter				VARCHAR(2)
		,wAmount				NUMERIC(18, 4)
		,wPenalty				NUMERIC(18, 4)
		,wCurrCode				VARCHAR(3)
		,wFxRate				NUMERIC(38,32)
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

	-----------------------------------------------------------------------------------------
	--Recal AgentBal Lock
	IF ISNULL((SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'RECAL_AGENTBAL_LOCK'),'N') = 'Y'
	BEGIN
		IF (SELECT COUNT(1) FROM #sTransferModelDtl WHERE wTransferType IN ('CHIP','CAPITAL') OR wPenalty > 0) > 0
		BEGIN
			SET @pErrCode = 10000037
			SET @pErrMsg = N'系統結算中, 請稍候2分鐘'
		END
	END 
	-----------------------------------------------------------------------------------------

	------------------------- Get DTL Data from XML------------------------------
	---------------------------- 由XML 導入資料 ----------------------------------

	SELECT * INTO #sRollingDtl
    FROM OPENXML (@sDocHandle, 'DataSet/RollingDtl', 1)
	WITH (

        wChipCode			VARCHAR(10),
        wCurrCode			VARCHAR(3),
        wRateType			CHAR(1), 
        wIsSkipNation		CHAR(1),
        wSettleCurrCode		VARCHAR(3),
		wMthRate			NUMERIC(12,6),
		wRemark				NVARCHAR(200)
    )

	SELECT * INTO #sChipTranDtl
    FROM OPENXML (@sDocHandle, 'DataSet/ChipTranDtl', 1)
	WITH (

		-- Tran Header
		DtlID INT,
		/*
		CHIP B (存卡)
		STORE_C		=	現金		
		STORE_CC	=	現金碼	
		STORE_CH	=	本票		
		WIN_R		=	匯款		
		WIN_C		=	佣金		
		WIN			=	贏錢		

		STORE_C_N		=	新現金		
		STORE_CC_N		=	新現金碼	
		STORE_CH_N		=	新本票		
		WIN_R_N			=	新匯款		
		WIN_C_N			=	新佣金		
		WIN_N			=	新贏錢		

		CHIP_DIS		=	交易碼

		CHIP I (存單)
		STORE_M		= 存M
		STORE_C		= 存C
		*/
		wStoreType				VARCHAR(10),
		wIOURefNo				VARCHAR(20),
		wTtlAmt					NUMERIC(18,4),			-- For Cal 部份還單
		wRefNoOrg				VARCHAR(20),			-- For Cal 部份還單
		wCashChip_ToNew			NUMERIC(18,4),			-- For Cal 部份還單
		wSettleInstantTranNo	VARCHAR(20),			-- 即出
		wMonthlyRowID			BIGINT,					-- 月息派發
		wIsInterest				CHAR(1),				-- 存款回贈
		wInterestYearMth		VARCHAR(6)				-- 存款回贈
    )

	SELECT * INTO #sChipTranMapping
    FROM OPENXML (@sDocHandle, 'DataSet/ChipTranMapping', 1)
	WITH (

		-- Tran Header
		DtlID					INT,
		RowID					BIGINT,
		wChipTranRid			BIGINT,
		wType					VARCHAR(10),			-- IOU | BPLAY
		wRefRid					BIGINT,					
		wRefNo					VARCHAR(20),			-- IOU REFNO | BPLAY REFNO
		RecordState			VARCHAR(1)					-- I | U | D
    )
		
	UPDATE tdd SET wChipStoreType = dtl.wStoreType FROM  #sTransferModelDtl tdd INNER JOIN #sChipTranDtl dtl ON tdd.DtlID = dtl.DtlID WHERE wTransferType = 'CHIP' AND wType = 'B' 

    ---------------------------------------------------------------------------------------------------------------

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
		wCreditAgentCodeIn		VARCHAR(14),
		wSourceCurrCode			VARCHAR(3),			--日rate = 原currcode	| 月rate = 對應貨幣
		wSourceFxRate			NUMERIC(12,6),		--日rate = 1				| 月rate = wSourceCurrCode FxRate
		wIOUDialRID				BIGINT,
		wHoldYearMth			VARCHAR(6)
    )

	SELECT * INTO #sCapitalTranDtl
    FROM OPENXML (@sDocHandle, 'DataSet/CapitalTranDtl', 1)
	WITH (

		-- Tran Header
		DtlID						INT,
		wOperateRefNo				VARCHAR(20),
		wForeignRefNo				VARCHAR(20),
		wBPlayRefNo					VARCHAR(20),
		wForeignTourNo				VARCHAR(20),

		wOrgDate					DATETIME,		
		wInsertDate					DATETIME,
		wDayIssueInterest			SMALLINT,

		wRate						NUMERIC(12,6),

		wIOURefNo					VARCHAR(15),
		wIOURid						BIGINT,
		wIOUType					VARCHAR(10),	
		wMType						VARCHAR(10),

		wTtlAmt						NUMERIC(18,4),		
		wRefNoOrg					VARCHAR(20),			-- For Cal 部份還單
		wAmount_ToNew				NUMERIC(18,4),
		wTelbSessionID				VARCHAR(50),
		wTelebetRid					BIGINT,
		wTelebetSessionID			BIGINT,

		wCustExternalRollDtlRowID	BIGINT,

		wMIType						VARCHAR(20),

		wIsInterest					CHAR(1),
		wEstUnHoldDate				DATE
    )

	SELECT * INTO #sIOUTranSourceDtl
    FROM OPENXML (@sDocHandle, 'DataSet/IOUTranSourceDtl', 1)
	WITH (

		-- Tran Header
		DtlID INT,
		wRefRID					BIGINT,
		wAmount					NUMERIC(18,4),			
		wIOUSource				VARCHAR(15),
		wIOUContractNo			NVARCHAR(50),
		wCashIOUContractNo		NVARCHAR(50),
		wMaxIOUHoldAmt			NUMERIC(18,4),
		wCreditAgentCodeIn		VARCHAR(14)
    )

	------------------------------------- Fill Back Data ---------------------------------------------
	------------------------------ 因為還單只有RefNo 所以需要找回資料 ----------------------------------
	--IOU (還單)
	UPDATE tdd SET tdd.wAgentCodeIn = eIou.wAgentCodeIn
		,tdd.wCompNo = eIou.wCompNo
		,tdd.wCageCodeIn = eIou.wCageCodeIn
		,tdd.wCounter = eIou.wCounter
		FROM #sTransferModelDtl tdd 
				INNER JOIN eIOUTran eIou ON tdd.wRefNo = eIou.wRefNo
		WHERE tdd.wTransferType = 'IOU' 	
			AND eIou.wTranType IN ('CIO','IO','SO','PO')
			AND	tdd.wTransferTranType = 'TO';

	--IOU Dtl (還單)
	UPDATE IOUDtl SET IOUDtl.wTranType = eIou.wTranType 
		,IOUDtl.wRollSource = eIou.wRollSource
		,IOUDtl.wRateType = eIou.wRateType
		,IOUDtl.wOrgDate = eIou.wOrgDate
		FROM #sIOUTranDtl IOUDtl
				INNER JOIN #sTransferModelDtl tdd ON IOUDtl.DtlID = tdd.DtlId
				INNER JOIN eIOUTran eIou ON tdd.wRefNo = eIou.wRefNo
		WHERE tdd.wTransferType = 'IOU' 
			AND eIou.wTranType IN ('CIO','IO','SO','PO')
			AND	tdd.wTransferTranType = 'TO';

	--SPIOU (還單)
	UPDATE tdd SET tdd.wAgentCodeIn = eIou.wAgentCodeIn
		,tdd.wCompNo = eIou.wCompNo
		,tdd.wCageCodeIn = eIou.wCageCodeIn
		,tdd.wCounter = eIou.wCounter
		FROM #sTransferModelDtl tdd 
				INNER JOIN eSpecialIOUTran eIou ON tdd.wRefNo = eIou.wRefNo
		WHERE tdd.wTransferType = 'SPIOU'
			AND eIou.wTranType IN ('CIO','IO','SO','CWO','TSO')
			AND	tdd.wTransferTranType = 'TO';

	--SPIOU Dtl (還單)
	UPDATE IOUDtl SET IOUDtl.wTranType = eIou.wTranType
		,IOUDtl.wRollSource = eIou.wRollSource
		,IOUDtl.wRateType = eIou.wRateType
		,IOUDtl.wOrgDate = eIou.wOrgDate
		FROM #sIOUTranDtl IOUDtl
				INNER JOIN #sTransferModelDtl tdd ON IOUDtl.DtlID = tdd.DtlId
				INNER JOIN eSpecialIOUTran eIou ON tdd.wRefNo = eIou.wRefNo
		WHERE tdd.wTransferType = 'SPIOU' 
			AND eIou.wTranType IN ('CIO','IO','SO','CWO','TSO')
			AND	tdd.wTransferTranType = 'TO';

	--SPIOU Dtl (提單)
	UPDATE IOUDtl SET IOUDtl.wTranType = eIou.wTranType
		,IOUDtl.wRollSource = eIou.wRollSource
		,IOUDtl.wRateType = eIou.wRateType
		FROM #sIOUTranDtl IOUDtl
				INNER JOIN #sTransferModelDtl tdd ON IOUDtl.DtlID = tdd.DtlId
				INNER JOIN eSpecialIOUTran eIou ON tdd.wRefNo = eIou.wRefNo
		WHERE tdd.wTransferType = 'IOUSTORE' 
			AND eIou.wTranType IN ('CIO','IO','SO','CWO','TSO')
			AND	tdd.wTransferTranType = 'FROM';

	--IOU (還單) (VOID | UPDATE)
	UPDATE tdd SET tdd.wAgentCodeIn = eIou.wAgentCodeIn
		,tdd.wCompNo = eIou.wCompNo
		,tdd.wCageCodeIn = eIou.wCageCodeIn
		,tdd.wCounter = eIou.wCounter
		,tdd.wRefNo = eIou.wRefNo
		FROM #sTransferModelDtl tdd 
				INNER JOIN eIOUTran eIou ON tdd.RowID = eIou.RowID
		WHERE tdd.wTransferType = 'IOU' 	
			AND	tdd.wTransferTranType IN ('UPDATE','VOID');

	--SPIOU (還單) (VOID | UPDATE)
	UPDATE tdd SET tdd.wAgentCodeIn = eIou.wAgentCodeIn
		,tdd.wCompNo = eIou.wCompNo
		,tdd.wCageCodeIn = eIou.wCageCodeIn
		,tdd.wCounter = eIou.wCounter
		,tdd.wRefNo = eIou.wRefNo
		FROM #sTransferModelDtl tdd 
				INNER JOIN eSpecialIOUTran eIou ON tdd.RowID = eIou.RowID
		WHERE tdd.wTransferType = 'SPIOU'
			AND	tdd.wTransferTranType IN ('UPDATE','VOID');

	---------------------------------------------------------------------------------------------------------------
	--FxRate to hkd
	SELECT * INTO #sTransferCentreCurrList
	FROM dbo.fnGetCurrListByDate('', '', dbo.fnUTC8Now())

	-------------------------------------------------------------------------------------------------

	--Update Location
	UPDATE tdd SET wLocationGrp = CASE WHEN tdd.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END FROM #sTransferModelDtl tdd INNER JOIN dbo.mCompany mc ON tdd.wCompNo = mc.wCompNo WHERE tdd.wCompNo > 0		

	--合資不達標
	SELECT @sCF_NON_STANDARD_org = ISNULL(mai.wValue,'N') FROM dbo.mAgentIdentity mai WHERE mai.wAgentCodeIn = @sAgentCodeIn AND mai.wType = 'CF_NON_STANDARD'
	
	--OP#44937 修改達標戶口使用舊錢Logic
	--所有人當哂不達標(特批除外)
	SET @sCF_NON_STANDARD = 'Y'

	--達標戶口開工...單場100萬內本金 可用舊錢
	IF @sCF_NON_STANDARD_org = 'N'	
	BEGIN
		IF RIGHT(@pGUID,3) IN ('RTC','BTC')
		BEGIN
			--已使用舊錢
			SELECT @sStoreOldCapital = ISNULL(SUM(ercd.wAmount),0)
			FROM dbo.eRollingCentreDtl ercd 
			WHERE ercd.wBatchGuid = @sRollingBatchGuid
			AND ercd.wType IN ('ECHIP_B')	
			AND wSourceType IN ('STORE_C','STORE_CC','STORE_CH','WIN_R','WIN_C','WIN') 
			AND ercd.wTranType = 'CR'
			GROUP BY ercd.wCurrCode
						
			--@sStoreOldCapital_limit 跟據貨幣調整
			SELECT @sStoreOldCapitalCurrCode = stmd.wCurrCode 
			FROM #sTransferModelDtl stmd 
			WHERE stmd.wTransferTranType = 'FROM'
			GROUP BY stmd.wCurrCode 
						
			IF @sStoreOldCapitalCurrCode != 'HKD'
			BEGIN
				SELECT @sStoreOldCapital_limit = @sStoreOldCapital_limit / wFxRate 
				, @sStoreOldCapital = @sStoreOldCapital / wFxRate
				FROM #sTransferCentreCurrList WHERE wCurr = @sStoreOldCapitalCurrCode AND wToCurr = 'HKD'
			END
						
			--如果未到上限改為可用舊存
			IF @sStoreOldCapital < @sStoreOldCapital_limit 
			BEGIN
				SET @sRollingUseOld = 'Y'
				SET @sCF_NON_STANDARD = @sCF_NON_STANDARD_org
			END
		END
	END

	--過數卡...公司戶口...SKIP
	SELECT @sCF_NON_STANDARD = 'N' FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @sAgentCodeIn AND ma.wType NOT IN ('AGENT')
	DECLARE @sMaxAgentCategoryYearMth varchar(6) 
	SELECT TOP 1 @sMaxAgentCategoryYearMth = wYearMth FROM mAgentCategory ORDER BY wYearMth desc
	SELECT @sCF_NON_STANDARD = 'N' FROM mAgentCategory mc WHERE mc.wValue = @sAgentCodeIn AND mc.wType = 'COMP_ACC' AND mc.wYearMth = @sMaxAgentCategoryYearMth
	SELECT @sCF_NON_STANDARD = 'N' FROM dbo.mAgent ma WHERE 
	ma.wAgentCodeIn = @sAgentCodeIn 
	AND ma.wAgentCode_old IN (
	N'AA1'
	,N'A1凍結咭'   
	,N'AA67'
	,N'BB1'
	,N'BB2'
	,N'BB6'
	,N'B2'
	,N'B3B'
	,N'B6B'
	,N'CC31'
	,N'CC32'
	,N'CC1'
	,N'GG68'
	,N'GG1B'
	,N'KK618'
	,N'KK222B'
	,N'MM8'
	,N'YY1'
	--OP#44962---------
	,N'ZVIP1'
	,N'ZVIP224'
	,N'ZZ29911'
	,N'ZZ29921'
	,N'ZZ29923'
	,N'ZZ29940'
	,N'ZZ29941'
	,N'ZZ29942'
	,N'ZZ4064'
	,N'ZZ4264'
	,N'ZZ4594'
	,N'ZZ4604'
	,N'ZZ4614'
	,N'ZZ4642'
	,N'ZZ4674'
	,N'ZZ4692'
	,N'ZZ49944'
	,N'ZZ61400'
	,N'ZZ704'
	,N'ZZ7637'
	,N'ZZ22224'
	,N'ZZ2447'
	,N'ZZ2946'
	,N'ZZ29911'
	,N'ZZ2992'
	,N'ZZ2994'
	,N'ZZ29940'
	,N'ZZ29941'
	,N'ZZ29942'
	,N'ZZ29992'
	,N'ZZ4064'
	,N'ZZ4264'
	,N'ZZ44222'
	,N'ZZ4614'
	,N'ZZ4614'
	,N'ZZ4642'
	,N'ZZ46460'
	,N'ZZ4674'
	,N'ZZ4944'
	,N'ZZ4946'
	,N'ZZ49994'
	,N'ZZ704'
	,N'ZZ704'
	,N'ZZ7637'
	,N'ZZ99994'
	,N'AA77440'
	,N'AA77441'
	,N'AA77442'
	,N'AA77443'
	,N'AA77444'
	,N'AA77445'
	,N'AA77446'
	,N'AA77447'
	,N'AA77448'
	,N'AA77449'
	,N'AA77450'
	,N'AA77451'
	,N'AA77452'
	,N'AA77453'
	,N'AA77454'
	,N'AA77455'
	,N'AA77456'
	,N'AA77457'
	,N'AA77770'
	,N'ZZ4874'
	,N'AA77660'
	,N'AA77661'
	,N'AA77662'
	,N'AA77663'
	,N'AA77664'
	,N'AA77665'
	,N'AA77666'
	,N'AA77667'
	,N'AA77668'
	,N'AA77669'
	,N'AA77670'
	,N'AA77671'
	,N'AA77672'
	,N'AA77673'
	,N'AA77674'
	,N'AA77675'
	,N'AA77676'
	,N'AA77677'
	,N'AA77678'
	,N'AA77679'
	,N'AA77680'
	,N'AA77681'
	,N'AA77682'
	,N'AA77683'
	,N'AA77684'
	,N'AA77685'
	,N'AA77686'	
	--OP#45522-------------------------
	,N'AA1E'
	,N'BB1營'
	,N'CC31C'
	,N'GG68B'
	,N'GG68C'
	,N'GG68D'
	,N'MM1B'
	,N'MM8'
	--柴卡-------------
	--,N'JJ88888'
	--,N'JJ88888B'
	--,N'JJ88888C'
	--,N'JJ88889'
	--,N'JJ88889B'
	--,N'JJ88889C'
	) AND ma.wType IN ('AGENT','STORE')

	--綜合回M----------------------------------------------------------------------
	IF ((SELECT COUNT(1) FROM #sTransferModelDtl dtl WHERE dtl.wTransferTranType = 'TO' AND dtl.wTransferType IN ('IOU','SPIOU')) > 0
	AND RIGHT(@pGUID,3) IN ('STC'))
	BEGIN
		SET @sIsRtnMarker = 'Y'

		--Check 回M AGENT 是否同線
		IF (SELECT COUNT(1) FROM #sTransferModelDtl dtl WHERE dtl.wAgentCodeIn = @sAgentCodeIn AND dtl.wTransferTranType = 'TO' AND dtl.wTransferType IN ('IOU','SPIOU')) = 0
		BEGIN
			IF (SELECT COUNT(1) FROM #sTransferModelDtl dtl 
			INNER JOIN dbo.mAgentLevel mal
			ON dtl.wAgentCodeIn = mal.wAgentCodeIn
			AND mal.wLvlAgentCodeIn = @sAgentCodeIn
			AND mal.wExpireYearMth = ''
			WHERE dtl.wTransferTranType = 'TO' AND dtl.wTransferType IN ('IOU','SPIOU')) = 0 	
			BEGIN
				SET @sIsRtnMarker_OtherAgent = 'Y'
			END
		END

		--Check 回M 是否凍結
		IF (SELECT COUNT(1)
		FROM #sTransferModelDtl tdd
		INNER JOIN dbo.eCapitalTranFreezeDtl ctf
			ON tdd.wRefNo = ctf.wIOURefNo
				AND ISNULL(wEndDate, '') = ''
		WHERE wTransferType IN ('IOU', 'SPIOU')
			AND wTransferTranType = 'TO'
		GROUP BY wRefNo) > 0
		BEGIN
			SET @sIsRtnMarker_Freeze = 'Y'
		END
		
	END

	------------------------------------------------------------------------
	--控制扣數順序
	--@sWinFirst  OFF 
	--只有 B數/收工 交易先開放 因為要勾WIN 錢 還原
	IF RIGHT(@pGUID,3) NOT IN ('BPE')
	BEGIN
		SET @sWinFirst = 'N'
	END 	
	
	--前後數	------------------------------------------------------------------------
	IF @sBypassInactive <> 'Y' AND
	@sCF_NON_STANDARD = 'Y'	AND 
	RIGHT(@pGUID,3) IN ('STC','RTC','BTC','EBC')
	BEGIN

		--------------------------------------------------------------------

		--如果不達標 又冇人批就唔可以用舊錢
		--回自己M 括免
		--回下線M 括免
		--凍M 括免
		IF ISNULL(@sAppRID,0) = 0 AND 
		(SELECT COUNT(1) FROM #sTransferModelDtl dtl WHERE dtl.wTransferTranType = 'TO' AND dtl.wTransferType IN ('CAPITAL') AND dtl.wType IN ('F')) = 0 AND
		(@sIsRtnMarker = 'N' OR (@sIsRtnMarker = 'Y' AND @sIsRtnMarker_OtherAgent = 'Y') OR (@sIsRtnMarker = 'Y' AND @sIsRtnMarker_Freeze = 'Y'))
		BEGIN
			SET @sCanUseOld = 'N'			
		END

		--OP#45194 Turn Off 10萬免申請提款額的Checking
		--不達標 
		--舊存少於300萬
		--舊--每月上限可用30萬, 每日上限10 萬
		--舊--每月1號RESET 每日0000 RESET

		--最多連續2日..第3日需要RESET / 停1日
		--最多連續10萬..> 10 萬需要RESET

		--如果轉帳要CHECK mAgentExt wIsCFTransfer

		--只有戶主/幕老先可以用
		--只有綜合可以用

		--戶主/幕佬用過IPAD3BO + 戶口有入場
		/*
		IF @sCanUseOld = 'N' AND RIGHT(@pGUID,3) IN ('STC')		
		BEGIN
			
			--只有戶主/幕老先可以用
			--只有綜合可以用
			--'CF_HADROLLING','CF_HADTRANSACTION'
			DECLARE @sCF_HADROLLING VARCHAR(1), @sCF_HADTRANSACTION VARCHAR(1) 
			SELECT @sCF_HADROLLING = ISNULL(mai.wValue,'N') FROM dbo.mAgentIdentity mai WHERE mai.wAgentCodeIn = @sAgentCodeIn AND mai.wType = 'CF_HADROLLING'
			SELECT @sCF_HADTRANSACTION = ISNULL(mai.wValue,'N') FROM dbo.mAgentIdentity mai WHERE mai.wAgentCodeIn = @sAgentCodeIn AND mai.wType = 'CF_HADTRANSACTION'

			IF @sCF_HADROLLING = 'Y' AND @sCF_HADTRANSACTION = 'Y'
			BEGIN

				--Get Last Reset
				SELECT TOP 1 @sCFAmt_ResetDate = wCurDateTime 
				FROM eTransferCentreON_Lock onl
				WHERE onl.wAgentCodeIn = @sAgentCodeIn
				AND onl.wONType = 'RESET'
				ORDER BY wCurDateTime DESC
                    
				SET @sCFAmt_ResetDate = ISNULL(@sCFAmt_ResetDate,'2000-01-01')

				--------------------------------------------------------------------
				--舊存少於300萬
				DECLARE @sOldStoreHKD DECIMAL(18,4)

				SELECT @sOldStoreHKD = SUM(mabd.wSCC_Bal_before * cl.wFxRate) 
				FROM dbo.mAgentBalDtl mabd
				INNER JOIN #sTransferCentreCurrList cl
				ON mabd.wCurrCode = cl.wCurr
				AND cl.wToCurr = 'HKD'
				WHERE mabd.wAgentCodeIn = @sAgentCodeIn

				IF @sOldStoreHKD <= 3000000
				BEGIN
					--------------------------------------------------------------------
					--只有戶主/幕老先可以用
					DECLARE @sCFCustomer NVARCHAR(50)
					SELECT @sCFCustomer = wDepositor FROM #sTransferModel 

					DECLARE @sIsOwner CHAR(1) = 'N'
			
					IF (SELECT COUNT(1) FROM dbo.mAgent ma WHERE ma.wUpLvlAgentCodeIn = @sAgentCodeIn AND ma.wType = 'AUTH' AND ma.wAuthIdentity IN ('BOSS','OWNER') AND ma.wCName = @sCFCustomer AND ma.wStatus = 'A') > 0
					BEGIN
						SET @sIsOwner = 'Y'
					END

					IF @sIsOwner = 'N' AND (SELECT COUNT(1) FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @sAgentCodeIn AND ma.wCName = @sCFCustomer) > 0
					BEGIN
						SET @sIsOwner = 'Y'
					END
				
					IF @sIsOwner = 'Y'		
					BEGIN		
						--------------------------------------------------------------------
						--如果轉帳要CHECK mAgentExt wIsCFTransfer
						DECLARE @sIsCFTransfer CHAR(1) = 'Y'

						IF (SELECT COUNT(1) FROM #sTransferModelDtl dtl WHERE dtl.wAgentCodeIn <> @sAgentCodeIn AND dtl.wTransferTranType = 'TO' AND dtl.wTransferType = 'CHIP') > 0
						BEGIN
							SELECT @sIsCFTransfer = mae.wIsCFTransfer FROM dbo.mAgentExt mae WHERE mae.wAgentCodeIn = @sAgentCodeIn
						END

						IF	@sIsCFTransfer = 'Y'
						BEGIN
							--Version 1
							--------------------------------------------------------------------
							----Check 每日上限10 萬+ 每月上限30萬
							--SELECT @sCFAmt_Monthly = ISNULL(SUM(wAmountHKD),0)
							--FROM eTransferCentreON_Lock 
							--WHERE wAgentCodeIn = @sAgentCodeIn
							--AND wDate >= DATEADD(month, DATEDIFF(month, 0, GETDATE()), 0)
							--AND wONType = 'OLD'

							--SELECT @sCFAmt_Daily = ISNULL(SUM(wAmountHKD),0)
							--FROM eTransferCentreON_Lock 
							--WHERE wAgentCodeIn = @sAgentCodeIn
							--AND wDate >= FORMAT(GETDATE(),'yyyy-MM-dd')
							--AND wONType = 'OLD'

							--IF	@sCFAmt_Daily < @sCFAmt_Daily_Limit AND @sCFAmt_Monthly < @sCFAmt_Monthly_Limit AND @sIsCFTransfer = 'Y'
							--BEGIN
							--	SET @sCanUseOld = 'Y'
							--	SET @sONLock = 'N'
							--END

							--Version 2
							--------------------------------------------------------------------
							--Check 連續3 日 + 上限10 萬
							--審批 - 提轉免批限額 可以RESET 

							--如果日數少於...LIMIT
							IF (SELECT COUNT(1) FROM (
								SELECT DISTINCT etcol.wDate 
								FROM dbo.eTransferCentreON_Lock etcol
								WHERE etcol.wAgentCodeIn = @sAgentCodeIn  
								AND etcol.wCurDateTime > @sCFAmt_ResetDate
								AND etcol.wDate BETWEEN FORMAT(DATEADD(DAY,@sCFAmt_Count_Limit * -1,GETDATE()),'yyyy-MM-dd') AND FORMAT(GETDATE(),'yyyy-MM-dd')
							) a) < @sCFAmt_Count_Limit 
							BEGIN
								--------------------------------------------------------------------
								SELECT @sCFAmt_Daily = ISNULL(SUM(wAmountHKD),0)
								FROM eTransferCentreON_Lock 
								WHERE wAgentCodeIn = @sAgentCodeIn
								AND wCurDateTime >= @sCFAmt_ResetDate
								AND wONType = 'OLD'

								IF	@sCFAmt_Daily < @sCFAmt_Daily_Limit
								BEGIN
									SET @sCanUseOld = 'Y'
									SET @sONLock = 'N'
								END

							END
						END
					END 
				END

			END
		END

		*/

		--回M
		IF (SELECT COUNT(1) FROM #sTransferModelDtl dtl WHERE dtl.wTransferTranType = 'TO' AND dtl.wTransferType IN ('IOU','SPIOU')) > 0
		BEGIN
			SET @sNewFirst = 'N'
		END

		--凍M
		IF (SELECT COUNT(1) FROM #sTransferModelDtl dtl WHERE dtl.wTransferTranType = 'TO' AND dtl.wTransferType IN ('CAPITAL') AND dtl.wType IN ('F')) > 0
		BEGIN
			SET @sNewFirst = 'N'
		END

		--如果有經過審批用舊錢先
		IF ISNULL(@sAppRID,0) > 0
		BEGIN
			SET @sNewFirst = 'N'
		END
	END

	--正常戶口
	--回M 用舊數先
	--開工用舊錢先
	IF @sCF_NON_STANDARD = 'N'
	BEGIN

		--回M
		IF (SELECT COUNT(1) FROM #sTransferModelDtl dtl WHERE dtl.wTransferTranType = 'TO' AND dtl.wTransferType IN ('IOU','SPIOU')) > 0
		BEGIN
			SET @sNewFirst = 'N'
		END

		--股本/月息
		IF (SELECT COUNT(1) FROM #sTransferModelDtl dtl WHERE dtl.wTransferTranType = 'TO' AND dtl.wTransferType IN ('CAPITAL') AND dtl.wType IN ('S','C','M','F')) > 0
		BEGIN
			SET @sNewFirst = 'N'
		END
		
		--開工
		IF	RIGHT(@pGUID,3) IN ('RTC','BTC')
		BEGIN
			SET @sNewFirst = 'N'
		END
	END

	--收工回M
	IF RIGHT(@pGUID,3) IN ('RCO','BPE')
	AND (SELECT COUNT(1) FROM #sTransferModelDtl dtl WHERE dtl.wTransferTranType = 'TO' AND dtl.wTransferType IN ('IOU','SPIOU')) > 0
	BEGIN
		SET @sNewFirst = 'Y'
	END

	--交易碼------------------------------------------------------------------------
	--開工,買入賣出 
	IF RIGHT(@pGUID,3) IN ('RTC','BTC','DTC')
	BEGIN
		SET @sCanUseDiscountChip = 'Y'
	END

	--交易碼不能跨區
	IF	@sSearchOverSea = 'Y'
	BEGIN
		SET @sCanUseDiscountChip = 'N'
	END 

	IF RIGHT(@pGUID,3) IN ('DTC')
	BEGIN
		SET @sSearchOverSea = 'N'
	END

	--黑碼不能取海外
	--黑碼可以ROLLBACK
	IF RIGHT(@pGUID,3) IN ('EBC')
	BEGIN
		SET @sSearchOverSea = 'N'
		SET @sCanVoid = 'Y'
	END
	-------------------------------------------------------------------------------

	--For Check Seq
	DECLARE @sSeqTable TABLE (wSeqNo INT, wOverSea VARCHAR(10), wStoreType VARCHAR(10), wSubType VARCHAR(10), wONType VARCHAR(10), wType VARCHAR(10))

	IF (@sIsRtnMarker = 'Y')
	BEGIN
		/*
		不達標戶口
		回自己戶口M
		1.本票2.匯款3.現金碼4.贏錢5.佣金6.現金7.新本票8.新匯款9.新現金碼10.新贏錢11.新佣金12.新現金

		沒有申請回其他人M
		1.新本票 2. 新匯款 3.新現金碼 4. 新贏錢 5. 新佣金 6. 新現金

		有申請回其他人M
		1.本票2.匯款3.現金碼4.贏錢5.佣金6.現金7.新本票8.新匯款9.新現金碼10.新贏錢11.新佣金12.新現金

		達標戶口
		回所有M
		1.本票2.匯款3.現金碼4.贏錢5.佣金6.現金7.新本票8.新匯款9.新現金碼10.新贏錢11.新佣金12.新現金
		*/
		--SET @sCanUseDiscountChip = 'Y'

		--正常 不活用先
		INSERT INTO @sSeqTable VALUES (0,'N','CHIP_DIS','D','DIS','ALL')

		INSERT INTO @sSeqTable VALUES (6 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'N','STORE_C_N','S','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (3 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'N','STORE_CC_N','S','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (1 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'N','STORE_CH_N','S','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (2 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'N','WIN_R_N','S','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (5 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'N','WIN_C_N','W','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (4 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'N','WIN_N','W','NEW','ALL')
																						
		INSERT INTO @sSeqTable VALUES (6 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'N','STORE_C','S','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (3 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'N','STORE_CC','S','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (1 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'N','STORE_CH','S','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (2 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'N','WIN_R','S','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (5 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'N','WIN_C','W','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (4 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'N','WIN','W','OLD','ALL')

		--海外 活用先
		INSERT INTO @sSeqTable VALUES (0,'Y','CHIP_DIS','D','DIS','ALL')

		INSERT INTO @sSeqTable VALUES (6 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'Y','STORE_C_N','S','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (3 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'Y','STORE_CC_N','S','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (1 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'Y','STORE_CH_N','S','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (2 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'Y','WIN_R_N','S','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (5 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'Y','WIN_C_N','W','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (4 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'Y','WIN_N','W','NEW','ALL')
																						
		INSERT INTO @sSeqTable VALUES (6 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'Y','STORE_C','S','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (3 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'Y','STORE_CC','S','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (1 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'Y','STORE_CH','S','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (2 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'Y','WIN_R','S','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (5 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'Y','WIN_C','W','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (4 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'Y','WIN','W','OLD','ALL')

	END
	ELSE IF (@sWinFirst = 'N')
	BEGIN
		--正常 不活用先
		INSERT INTO @sSeqTable VALUES (0,'N','CHIP_DIS','D','DIS','ALL')

		INSERT INTO @sSeqTable VALUES (1 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'N','STORE_C_N','S','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (2 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'N','STORE_CC_N','S','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (3 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'N','STORE_CH_N','S','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (4 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'N','WIN_R_N','S','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (5 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'N','WIN_C_N','W','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (6 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'N','WIN_N','W','NEW','ALL')
																						
		INSERT INTO @sSeqTable VALUES (1 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'N','STORE_C','S','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (2 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'N','STORE_CC','S','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (3 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'N','STORE_CH','S','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (4 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'N','WIN_R','S','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (5 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'N','WIN_C','W','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (6 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'N','WIN','W','OLD','ALL')

		--海外 活用先
		INSERT INTO @sSeqTable VALUES (0,'Y','CHIP_DIS','D','DIS','ALL')

		INSERT INTO @sSeqTable VALUES (1 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'Y','WIN_C_N','W','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (2 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'Y','WIN_N','W','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (3 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'Y','STORE_C_N','S','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (4 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'Y','STORE_CC_N','S','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (5 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'Y','STORE_CH_N','S','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (6 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'Y','WIN_R_N','S','NEW','ALL')
																						  
		INSERT INTO @sSeqTable VALUES (1 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'Y','WIN_C','W','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (2 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'Y','WIN','W','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (3 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'Y','STORE_C','S','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (4 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'Y','STORE_CC','S','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (5 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'Y','STORE_CH','S','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (6 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'Y','WIN_R','S','OLD','ALL')
	END
	ELSE
	BEGIN
		INSERT INTO @sSeqTable VALUES (0,'N','CHIP_DIS','D','DIS','ALL')

		INSERT INTO @sSeqTable VALUES (1 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'N','WIN_C_N','W','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (2 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'N','WIN_N','W','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (3 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'N','STORE_C_N','S','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (4 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'N','STORE_CC_N','S','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (5 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'N','STORE_CH_N','S','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (6 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'N','WIN_R_N','S','NEW','ALL')

		INSERT INTO @sSeqTable VALUES (1 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'N','WIN_C','W','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (2 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'N','WIN','W','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (3 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'N','STORE_C','S','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (4 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'N','STORE_CC','S','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (5 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'N','STORE_CH','S','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (6 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'N','WIN_R','S','OLD','ALL')

		INSERT INTO @sSeqTable VALUES (0,'Y','CHIP_DIS','D','DIS','ALL')

		INSERT INTO @sSeqTable VALUES (1 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'Y','WIN_C_N','W','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (2 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'Y','WIN_N','W','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (3 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'Y','STORE_C_N','S','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (4 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'Y','STORE_CC_N','S','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (5 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'Y','STORE_CH_N','S','NEW','ALL')
		INSERT INTO @sSeqTable VALUES (6 * CASE WHEN @sNewFirst = 'Y' THEN 1 ELSE 10 END,'Y','WIN_R_N','S','NEW','ALL')
																						  
		INSERT INTO @sSeqTable VALUES (1 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'Y','WIN_C','W','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (2 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'Y','WIN','W','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (3 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'Y','STORE_C','S','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (4 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'Y','STORE_CC','S','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (5 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'Y','STORE_CH','S','OLD','ALL')
		INSERT INTO @sSeqTable VALUES (6 * CASE WHEN @sNewFirst = 'N' THEN 1 ELSE 10 END,'Y','WIN_R','S','OLD','ALL')
	END

	

	--如果係交易碼買賣...限制類型
	IF RIGHT(@pGUID,3) IN ('DTC')
	BEGIN
		IF (@sIsBuyDiscountChip = 'Y')
		BEGIN
			DELETE st 
			FROM @sSeqTable st 
			WHERE st.wStoreType NOT IN ('STORE_C','STORE_C_N','WIN_C_N','WIN_N')
		END
		ELSE
		BEGIN
			DELETE st 
			FROM @sSeqTable st 
			WHERE st.wStoreType NOT IN ('STORE_C','STORE_C_N','WIN_C_N','WIN_N','CHIP_DIS')
        END
	END

	--如果B數交易...先用嬴錢
	--如果回M 用回原本次序	
	IF (RIGHT(@pGUID,3) = 'BPE'
	AND (SELECT COUNT(1) FROM #sTransferModelDtl dtl WHERE dtl.wTransferTranType = 'TO' AND dtl.wTransferType IN ('IOU','SPIOU')) = 0)
	BEGIN
		IF (@sNewFirst = 'Y')
		BEGIN
			UPDATE st SET wSeqNo = wSeqNo * -1
			FROM @sSeqTable st WHERE wStoreType = 'WIN_N'
		END
		ELSE
		BEGIN
			UPDATE st SET wSeqNo = wSeqNo * -1
			FROM @sSeqTable st WHERE wStoreType = 'WIN'
		END		
	END
	
	-------------------------------------------------------------------------------
	--Update wChipStoreType when empty
	--指定場館時開始LOOP 的類型
	--除左B數/買交易碼..以外..其他用交易碼為開始

	--回M 勾數次序不同...WIN錢先..
	DECLARE @sDefaultStoreType VARCHAR(20) = 'WIN_C', @sDefaultStoreType_N VARCHAR(20) = 'WIN_C_N'

	IF @sIsRtnMarker = 'Y'
	BEGIN
		SET @sDefaultStoreType = 'WIN' 
		SET @sDefaultStoreType_N = 'WIN_N'
	END
	------------------------------------------

	UPDATE tdd1 SET wChipStoreType = 
		CASE 
		WHEN @sIsBuyDiscountChip = 'N' AND @sCanUseDiscountChip = 'Y' AND RIGHT(@pGUID,3) NOT IN ('BPE') THEN 'CHIP_DIS'
		WHEN @sNewFirst = 'Y' THEN 
			CASE
				WHEN @sWithStore = 'Y' THEN 'STORE_C_N' 
				WHEN tdd2.wLocationGrp IS NOT NULL AND tdd1.wLocationGrp <> tdd2.wLocationGrp THEN @sDefaultStoreType_N 
				WHEN @sWinFirst = 'Y' THEN @sDefaultStoreType_N ELSE 'STORE_C_N' END 
		ELSE 
			CASE
				WHEN @sWithStore = 'Y' THEN 'STORE_C' 
				WHEN tdd2.wLocationGrp IS NOT NULL AND tdd1.wLocationGrp <> tdd2.wLocationGrp THEN @sDefaultStoreType
				WHEN @sWinFirst = 'Y' THEN @sDefaultStoreType ELSE 'STORE_C' END 
		END
	FROM #sTransferModelDtl tdd1
	LEFT JOIN 
		(SELECT TranID,wLocationGrp FROM #sTransferModelDtl WHERE wTransferTranType = 'TO' GROUP BY TranID,wLocationGrp) tdd2 ON tdd1.TranID = tdd2.TranID
	WHERE wTransferType = 'CHIP' AND wType = 'B' AND wTransferTranType = 'FROM' AND wChipStoreType = ''

	--SELECT * FROM #sTransferModelDtl
	--SELECT * FROM @sSeqTable
	
	--[WIN2] / [CS1] / [馬5] 轉帳對方戶口改為匯款

	SELECT ma.wAgentCodeIn 
	INTO #sRemittanceCard
	FROM dbo.mAgent ma WHERE ma.wAgentCode IN ('WIN2','CS1',N'馬5') AND ma.wType = 'STORE'

	IF ((SELECT COUNT(*) FROM #sRemittanceCard WHERE wAgentCodeIn = @sAgentCodeIn) > 0)
	BEGIN
		UPDATE tdd SET wChipStoreType = 'WIN_R_N'
		FROM #sTransferModelDtl tdd
		WHERE wTransferType = 'CHIP' AND wType = 'B' AND wTransferTranType = 'TO' AND wAgentCodeIn <> @sAgentCodeIn
	END



	---------------------------------------------------------------------------------------------------------------
	--TransferCentre CompNo Cage Counter RowNum Map

	SELECT wRowNum = ROW_NUMBER() OVER(ORDER BY mc.wCompNo,mc.wCageCodeIn), mc.wCompNo, mc.wCageCodeIn, '1' AS wCounter, st.wStoreType
	INTO #sRowNumMap
	FROM dbo.mCage mc WITH (NOLOCK) 
	INNER JOIN @sSeqTable st ON 1=1
	WHERE st.wOverSea = 'N'
	
	---------------------------------------------------------------------------------------------------------------
	--FinalUpdate Back CapitalSource
	SELECT * INTO #sCapitalSourceFinal
	FROM dbo.eCapitalTranFreezeSource ectfs WHERE 1=0

	--Lock Agent Lock for edit same agent -----------------------------------------------------------------------------------------
	--BEGIN TRY


	--	IF (SELECT COUNT(1) FROM #sTransferModel tm
	--		INNER JOIN eTransferCentre_lock tcl WITH (ROWLOCK,NOWAIT)
	--		ON tm.wAgentCodeIn = tcl.wAgentCodeIn
	--		AND ISNULL(tm.wAgentCodeIn,'') != ''
	--	) = 0
	--	BEGIN
	--		INSERT INTO dbo.eTransferCentre_lock
	--		SELECT TOP 1 wAgentCodeIn, @pGUID
	--		FROM #sTransferModel tm
	--		WHERE ISNULL(tm.wAgentCodeIn,'') != ''

	--	END
	--	ELSE
	--	BEGIN
	--		UPDATE tcl SET wGuid = @pGUID
	--		FROM #sTransferModel tm
	--		INNER JOIN eTransferCentre_lock tcl WITH (ROWLOCK,NOWAIT)
	--		ON tm.wAgentCodeIn = tcl.wAgentCodeIn
	--		AND tcl.wGuid != @pGUID
	--	END

	--END TRY
	--BEGIN CATCH 

	--	SET @pErrCode = 10000002
	--	SET @pErrMsg = N'因其他用戶對該代理進行操作中,請之後再做嘗試!!'

	--END CATCH

	--Keep Agent Bal Log-------------------------------------------------------------------------------------------
	DECLARE         	
	@sAgentBal_Log NVARCHAR(MAX)
			  
	SET @sAgentBal_Log = (SELECT
	ab.wAgentCodeIn
	,ab.wCompNo
	,mc.wCName AS wCompCName
	,ab.wCageCodeIn
	,mca.wCName AS wCageCName
	,ab.wCounter	
	,ab.wCurrCode
	,ab.wStoreCashChip
	,ab.wHoldChipAmt
	,ab.wChip_Store  
	,ab.wChip_Win   
	,ab.wChip_S_Cash
	,ab.wChip_S_CashChip
	,ab.wChip_S_Cheque
	,ab.wChip_W_Remittance
	,ab.wChip_W_Comm
	,ab.wChip_W_Win                           
	FROM #sTransferModelDtl tdd 
	INNER JOIN dbo.mAgentBal ab
	on ab.wAgentCodeIn = tdd.wAgentCodeIn
	INNER JOIN mCompany mc
	ON ab.wCompNo = mc.wCompNo
	INNER JOIN dbo.mCage mca
	ON ab.wCageCodeIn = mca.wCageCodeIn
	ORDER BY ab.wAgentCodeIn,ab.wCurrCode,ab.wCompNo
	FOR XML RAW('AgentBal')
	)

	---------------------------------------------------------------------------------------------

	--CheckPoint 0
	IF (SELECT COUNT(1) FROM @RunCheckPoint WHERE  CheckPointNum = 0) > 0 BEGIN
		SELECT N'Xml 原資料' AS RecordMark, * FROM #sTransferModel;
		SELECT N'Xml 原資料' AS RecordMark, * FROM #sTransferModelDtl;
		SELECT N'Xml Chip Dtl 原資料' AS RecordMark, * FROM #sChipTranDtl;
		SELECT N'Xml Chip Mapping 原資料' AS RecordMark, * FROM #sChipTranMapping;
		SELECT N'Xml IOU Dtl 原資料' AS RecordMark, * FROM #sIOUTranDtl;
		SELECT N'Xml Capital Dtl 原資料' AS RecordMark, * FROM #sCapitalTranDtl;
		SELECT N'Xml IOUTranSource Dtl 原資料' AS RecordMark, * FROM #sIOUTranSourceDtl;
	END
  
	--調整誤差--提款為小數-------------------------------------------------------------------------------
	UPDATE #sTransferModelDtl SET wAmount = ROUND(wAmount,0) 
	WHERE wTransferTranType = 'FROM' AND wTransferType = 'CHIP' AND wType ='B' AND wCompNo = 0
	
	
	--計算新增存卡數----------------------------------------------------------------------------
	SELECT tddTo.wAgentCodeIn,tddTo.wCompNo,tddTo.wCageCodeIn,tddTo.wCounter,tddTo.wCurrCode,tddTo.wAmount 
	INTO #sTransferChipAmount
	FROM #sTransferModelDtl tddFm
	INNER JOIN (SELECT TranID,wAgentCodeIn,wCompNo,wCageCodeIn,wCounter,wCurrCode,wAmount AS wAmount 
		FROM #sTransferModelDtl WHERE wTransferTranType = 'TO' AND wTransferType = 'CHIP' AND wType ='B' ) tddTo
	ON tddFm.wTransferTranType = 'FROM'
	AND wTransferType IN ('CASH','CAPITAL')
	AND tddFm.TranID = tddTo.TranID
	AND tddFm.wAgentCodeIn = tddTo.wAgentCodeIn
	GROUP BY tddTo.wAgentCodeIn,tddTo.wCompNo,tddTo.wCageCodeIn,tddTo.wCounter,tddTo.wCurrCode,tddTo.wAmount

	--計算轉帳後數,用作調整誤差--存款為小數--------------------------------------------------------------------------
	;WITH cteResultTransferAmount AS (
	SELECT tddTo.TranID,tddTo.wCurrCode, ROUND(tddTo.wAmount,0) AS wAmount
	FROM #sTransferModelDtl tddFm
	INNER JOIN (SELECT TranID,DtlID,wAgentCodeIn,wCompNo,wCageCodeIn,wCounter,wCurrCode,wAmount + wPenalty AS wAmount 
		FROM #sTransferModelDtl WHERE wTransferTranType = 'TO' AND ((wTransferType = 'CHIP' AND wType ='B') OR wTransferType IN ('CASH','IOU','CAPITAL')) ) tddTo
	ON tddFm.wTransferTranType = 'FROM'
	AND wTransferType = 'CHIP'
	AND wType = 'B'
	AND tddFm.TranID = tddTo.TranID
	GROUP BY tddTo.TranID,tddTo.wCurrCode,tddTo.DtlID,tddTo.wAmount)

	SELECT IDENTITY(INT) AS TmpID, TranID, wCurrCode, SUM(wAmount) AS wAmount
	INTO #sResultTransferAmount
	FROM cteResultTransferAmount
	GROUP BY TranID, wCurrCode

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
		@sNewOperateDBFlow CHAR(1) = 'N',
		@sOperateRefNo VARCHAR(20),
		@sForeignRefNo VARCHAR(20),
		@sBPlayRefNo VARCHAR(20)
				
		SELECT @sNewOperateDBFlow = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_OPERATE_NEW_DB_FLOW'

		SELECT @sOperateRefNo = wOperateRefNo
			   ,@sForeignRefNo = wForeignRefNo
		  	   ,@sBPlayRefNo = wBPlayRefNo 
		FROM #sCapitalTranDtl
		WHERE isnull(wOperateRefNo, '') != ''
			OR isnull(wForeignRefNo, '') != ''
			OR isnull(wBPlayRefNo, '') != ''

		-- Validation Operate-------------------------------------
		IF ISNULL(@sOperateRefNo, '') != '' AND @sNewOperateDBFlow = 'N' BEGIN

			SELECT @pErrCode = CASE WHEN COUNT(*) = 0 THEN 10000003 ELSE 0 END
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
				SET @pErrCode = 10000004				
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
					SET @pErrCode = 10000005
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
				SET @pErrCode = 10000006				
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
					SET @pErrCode = 10000007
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
  
		DECLARE @sChipIRowID BIGINT				--提單RowID
		, @sChipIOutAmt NUMERIC(18,6)			--提單金額
		, @sChipIFullAmt NUMERIC(18,6)			--提單總金額
		, @sChipIRtnIOURefNo VARCHAR(20)		--綁定單號
		, @sIOUOustandingAmt NUMERIC(18,6)		--IOU Oustanding
		, @sIOURtnAmt NUMERIC(18,6)				--IOU Rtn Amount


		SELECT 
		@sChipIRowID = ct.RowID
		,@sChipIOutAmt = wAmount
		,@sChipIRtnIOURefNo = ct.wIOURefNo
		,@sChipIFullAmt = ct.wCashChip
		FROM #sTransferModelDtl tdd
		INNER JOIN dbo.eChipTran ct
		ON tdd.wRefNo = ct.wRefNo
		AND ct.wStatus = 'O'
		WHERE tdd.wTransferTranType = 'FROM' 
		AND tdd.wTransferType = 'CHIP'
		AND tdd.wType = 'I' 


		SELECT wRefNo INTO #sChipIRtnMarker FROM dbo.eChipTranMapping ectm WHERE ectm.wChipTranRid = @sChipIRowID AND ectm.wType = 'IOU'

		--IF ISNULL(@sChipIRtnIOURefNo,'') != ''
		--BEGIN  
		--	SELECT @sIOUOustandingAmt = wOutstanding FROM dbo.mAgentIOU WHERE wRefNo = @sChipIRtnIOURefNo

		--	SELECT @sIOURtnAmt = wAmount FROM #sTransferModelDtl WHERE wRefNo = @sChipIRtnIOURefNo
		--END   
		
		IF (SELECT COUNT(*) FROM #sChipIRtnMarker) > 0
		BEGIN  
			SELECT @sIOUOustandingAmt = SUM(wOutstanding) FROM dbo.mAgentIOU iou INNER JOIN #sChipIRtnMarker crm ON iou.wRefNo = crm.wRefNo

			SELECT @sIOURtnAmt = SUM(wAmount) FROM #sTransferModelDtl tdd INNER JOIN #sChipIRtnMarker crm ON tdd.wRefNo = crm.wRefNo
		END       
		
		--如果 還部份 而 提單額 不等於 還款額...RETURN
		IF @sIOUOustandingAmt != @sIOURtnAmt AND @sChipIOutAmt != @sIOURtnAmt BEGIN
			SET @pErrCode = 10000008
			SET @pErrMsg = N'提單需要先回指定IOU' + ' ' +  @sChipIRtnIOURefNo
		END
	  
	END                             


	-------------------------------------------------------------------------------------------------
  
	

	--計算IOU數,用作調整誤差----------------------------------------------------------------------------
	DECLARE @sI_FromCurrCode VARCHAR(3)
	SELECT @sI_FromCurrCode = wCurrCode FROM #sTransferModelDtl
	WHERE wTransferTranType = 'FROM'
	GROUP BY wCurrCode	

	SELECT IDENTITY(INT) AS TmpID, TranID, wCompNo, wCageCodeIn, wCounter, wCurrCode, SUM(wAmount + wPenalty) AS wAmount
	INTO #sIOUResultTransferAmount
	FROM #sTransferModelDtl
	WHERE wType = 'IOU'
	AND wTransferTranType = 'TO'
	AND wCurrCode != @sI_FromCurrCode
	GROUP BY TranID, wCompNo, wCageCodeIn, wCounter, wCurrCode

	------------------------------------------------------------------------------------------------------------------------- 
	--如果回M 有凍結 自動解凍存卡	(凍卡出M)										--2016-06-24
	IF((SELECT COUNT(1) FROM #sTransferModelDtl tdd 
		LEFT JOIN dbo.eIOUTran iou
		ON tdd.wRefNo = iou.wRefNo
		AND tdd.wTransferType = 'IOU'
		AND RIGHT(iou.wTranType,1) = 'O'

		LEFT JOIN dbo.eSpecialIOUTran spiou
		ON tdd.wRefNo = spiou.wRefNo
		AND tdd.wTransferType = 'SPIOU'
		AND RIGHT(spiou.wTranType,1) = 'O'

		INNER JOIN dbo.eCapitalTran cap WITH (NOLOCK)
		ON tdd.wRefNo = cap.wIOURefNo
		AND cap.wType = 'H'
		AND RIGHT(cap.wTranType,1) = 'S'
		AND cap.wStatus = 'O'
		WHERE tdd.wTransferType IN ('IOU','SPIOU') 
		AND tdd.wTransferTranType = 'TO') > 0)
	BEGIN
		
		INSERT INTO #sCapitalTranDtl
			SELECT (SELECT COUNT(1) FROM #sTransferModelDtl) + tdd.DtlID AS DtlID
				,cap.wOperateRefNo														
				,cap.wForeignRefNo
				,cap.wBPlayRefNo					
				,cap.wForeignTourNo	

				,cap.wOrgDate
				,cap.wOrgDate AS wInsertDate
				,cap.wDayIssueInterest	
							
				,cap.wRate

				,cap.wIOURefNo
				,cap.wIOURid	
				,cap.wIOUType
				,cap.wMType	

				,cap.wAmount AS wTtlAmt
				,cap.wRefNo AS wRefNoOrg
				,0 AS wAmount_ToNew
				,cap.wTelbSessionID
				,cap.wTelebetRid
				,cap.wTelebetSessionID
				,NULL AS wCustExternalRollDtlRowID
				,'' AS wMIType
				,cap.wIsInterest AS wIsInterest
				,cap.wEstUnHoldDate AS wEstUnHoldDate
			FROM #sTransferModelDtl tdd 
				LEFT JOIN dbo.eIOUTran iou
				ON tdd.wRefNo = iou.wRefNo
				AND tdd.wTransferType = 'IOU'
				AND RIGHT(iou.wTranType,1) = 'O'

				LEFT JOIN dbo.eSpecialIOUTran spiou
				ON tdd.wRefNo = spiou.wRefNo
				AND tdd.wTransferType = 'SPIOU'
				AND RIGHT(spiou.wTranType,1) = 'O'

				INNER JOIN dbo.eCapitalTran cap WITH (NOLOCK)
				ON tdd.wRefNo = cap.wIOURefNo
				AND cap.wType = 'H'
				AND RIGHT(cap.wTranType,1) = 'S'
				AND cap.wStatus = 'O'
				WHERE tdd.wTransferType IN ('IOU','SPIOU') 
				AND tdd.wTransferTranType = 'TO'


		INSERT INTO #sTransferModelDtl
			SELECT wRowNum = 50000 + (SELECT wRowNum FROM #sRowNumMap WHERE wCompNo = cap.wCompNo AND wCageCodeIn = cap.wCageCodeIn AND wCounter = cap.wCounter AND wStoreType = 'STORE_C') 
				,RunData = 'Y'
				,TranID = 500				
				,DtlID = (SELECT COUNT(*) FROM #sTransferModelDtl) + tdd.DtlID 				
				,wTranSeq = (SELECT COUNT(*) FROM #sTransferModelDtl WHERE TranID = tdd.TranID) + tdd.DtlID 
				,wTransferTranType = 'FROM'
				,wTransferType = 'CAPITAL'	
				,RowID = cap.RowID				
				,wAgentCodeIn = tdd.wAgentCodeIn		
				,wType = 'H'				
				,wCompNo = cap.wCompNo 			
				,wCageCodeIn = cap.wCageCodeIn
				,wCounter = cap.wCounter
				,wAmount =  
				CASE WHEN tdd.wAmount + CASE WHEN tdd.wTransferType = 'IOU' THEN iou.wTotSetAmt ELSE spiou.wTotSetAmt END 
				< CASE WHEN tdd.wTransferType = 'IOU' THEN iou.wAmount ELSE spiou.wAmount END
				THEN tdd.wAmount * CASE WHEN tdd.wTransferType = 'IOU' THEN iou.wHoldStoreRate ELSE spiou.wHoldStoreRate END 
				ELSE cap.wAmount END 

				,wPenalty = '0' 
				,wCurrCode = cap.wCurrCode			
				,wFxRate = cap.wFxRate	
				,wFxRateToHKD = cap.wFxRate		
				,wRefNo = cap.wRefNo 				
				,wRemark = tdd.wRemark	
				,wSysRemark = tdd.wSysRemark		
				,wLocationGrp = ''
				,wChipStoreType = ''	
				,wPairNum = 0					
			FROM #sTransferModelDtl tdd 
				LEFT JOIN dbo.eIOUTran iou
				ON tdd.wRefNo = iou.wRefNo
				AND tdd.wTransferType = 'IOU'
				AND RIGHT(iou.wTranType,1) = 'O'

				LEFT JOIN dbo.eSpecialIOUTran spiou
				ON tdd.wRefNo = spiou.wRefNo
				AND tdd.wTransferType = 'SPIOU'
				AND RIGHT(spiou.wTranType,1) = 'O'

				INNER JOIN dbo.eCapitalTran cap WITH (NOLOCK)
				ON tdd.wRefNo = cap.wIOURefNo
				AND cap.wType = 'H'
				AND RIGHT(cap.wTranType,1) = 'S'
				AND cap.wStatus = 'O'
				WHERE tdd.wTransferType IN ('IOU','SPIOU') 
				AND tdd.wTransferTranType = 'TO'

	END

	--CheckPoint 17
	IF (SELECT COUNT(*) FROM @RunCheckPoint WHERE  CheckPointNum = 17) > 0 BEGIN
		SELECT N'解凍卡出M' AS RecordMark, * FROM #sTransferModelDtl;
	END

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
		,CapDtl.wTelebetRid = eCap.wTelebetRid
		,CapDtl.wTelebetSessionID = eCap.wTelebetSessionID
		,CapDtl.wMIType = eCap.wMIType
		,CapDtl.wIsInterest = eCap.wIsInterest
		,CapDtl.wEstUnHoldDate = eCap.wEstUnHoldDate
		FROM #sCapitalTranDtl CapDtl
				INNER JOIN #sTransferModelDtl tdd ON CapDtl.DtlID = tdd.DtlId
				INNER JOIN dbo.eCapitalTran eCap ON ISNULL(tdd.wRefNo,'') = ISNULL(eCap.wRefNo,'') AND ISNULL(CapDtl.wIOURefNo,'') = ISNULL(eCap.wIOURefNo,'')		
		WHERE tdd.wTransferType = 'CAPITAL' 
			AND eCap.wStatus='O'
			AND tdd.wType IN ('M','F','H')
			AND	tdd.wTransferTranType = 'FROM';

	------------------------------------- Fill Back Data ---------------------------------------------
	---------Chip I To Cash ---------如果提部份,需要加入新存單------------------------------------
	---------存入為現場
	---------如果提全部,需要加入零元記錄,目的為內部轉帳
	IF ((SELECT COUNT(1) FROM #sTransferModelDtl tdd 
							  INNER JOIN #sChipTranDtl ChipDtl ON tdd.DtlID = ChipDtl.DtlID
						 WHERE tdd.wTransferTranType = 'FROM' 
							   AND tdd.wTransferType = 'CHIP' 
							   AND tdd.wType = 'I' 
							   ) > 0)
	BEGIN
    
		WITH cte_ChipI AS (
		SELECT (SELECT COUNT(1) FROM #sTransferModelDtl) + tdd.DtlID AS DtlID, ect.RowID AS wChipTranRid
				FROM #sTransferModelDtl tdd 
				INNER JOIN dbo.eChipTran ect ON 
				ect.wType = 'I'
				AND tdd.wRefNo = ect.wRefNo
				AND ect.wTranType = 'CS'
		WHERE tdd.wTransferTranType = 'FROM'
				AND tdd.wTransferType = 'CHIP'
				AND tdd.wType = 'I')
		
		INSERT INTO #sChipTranMapping
			SELECT ect.DtlID
				,0 AS RowID			
				,0 AS wChipTranRid	
				,ectm.wType			
				,ectm.wRefRid			
				,ectm.wRefNo			
				,'I' AS RecordState		 
			FROM cte_ChipI ect
			INNER JOIN dbo.eChipTranMapping ectm
			ON ect.wChipTranRid = ectm.wChipTranRid

		INSERT INTO #sChipTranDtl
			SELECT (SELECT COUNT(1) FROM #sTransferModelDtl) + tdd.DtlID AS DtlID
				,ChipDtl.wStoreType
				,ChipDtl.wIOURefNo
				,ChipDtl.wTtlAmt
				,tdd.wRefNo
				,0 AS wCashChip_ToNew
				,ChipDtl.wSettleInstantTranNo
				,NULL AS wMonthlyRowID
				,'N' AS wIsInterest
				,'N' AS wInterestYearMth
			FROM #sTransferModelDtl tdd 
				 INNER JOIN #sChipTranDtl ChipDtl ON tdd.DtlID = ChipDtl.DtlID
			WHERE tdd.wTransferTranType = 'FROM'
				  AND tdd.wTransferType = 'CHIP'
				  AND tdd.wType = 'I'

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
				,wCageCodeIn = @pCageCodeIn
				,wCounter = @pCounter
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

		UPDATE ChipDtl SET 
				wCashChip_ToNew = ChipDtl.wTtlAmt - tdd.wAmount 
				,wRefNoOrg = tdd.wRefNo			
			FROM #sTransferModelDtl tdd 
				 INNER JOIN #sChipTranDtl ChipDtl ON tdd.DtlID = ChipDtl.DtlID
			WHERE tdd.wTransferTranType = 'FROM'
				AND	tdd.wTransferType = 'CHIP'
				AND tdd.wType = 'I'

		UPDATE tdd SET wAmount = ChipDtl.wTtlAmt
			FROM #sTransferModelDtl tdd 
				INNER JOIN #sChipTranDtl ChipDtl ON tdd.DtlID = ChipDtl.DtlID
			WHERE tdd.wTransferTranType = 'FROM'
				AND	tdd.wTransferType = 'CHIP'
				AND tdd.wType = 'I'
	END

	---------Capital To Cash ---------如果提部份,需要加入新存單------------------------------------
	/*
	H : 凍結存款		單
	F : 凍M存款		單- 但不會加新單 (2020-04)
	M : 月息單		單
	S : 股本存款		卡
	C : 海外股本存款 卡
	G : 團M			卡

	Y : 食貨存款		無用
	O : 營運存款		無用
	*/

	IF ((SELECT COUNT(1) FROM #sTransferModelDtl tdd 
							  INNER JOIN #sCapitalTranDtl CapDtl ON tdd.DtlID = CapDtl.DtlID
						  WHERE tdd.wTransferTranType = 'FROM'
								AND	tdd.wTransferType = 'CAPITAL'
								AND tdd.wType IN ('H','M')--,'F','S','C','Y','O','C','G'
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
				,CapDtl.wTelebetRid
				,CapDtl.wTelebetSessionID
				,CapDtl.wCustExternalRollDtlRowID
				,CapDtl.wMIType
				,CapDtl.wIsInterest
				,CapDtl.wEstUnHoldDate
			FROM #sTransferModelDtl tdd 
				 INNER JOIN #sCapitalTranDtl CapDtl ON tdd.DtlID = CapDtl.DtlID
			WHERE tdd.wTransferTranType = 'FROM'
				AND	tdd.wTransferType = 'CAPITAL'
				AND tdd.wType IN ('H','M')--,'F','S','C','Y','O','G'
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
				,wCageCodeIn = @pCageCodeIn
				,wCounter = @pCounter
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
				AND tdd.wType IN ('H','M')  --,'F','S','C','Y','O','G'
				AND tdd.wAmount != CapDtl.wTtlAmt;
	
		UPDATE CapDtl SET 
				wAmount_ToNew = CapDtl.wTtlAmt - tdd.wAmount 
				,wRefNoOrg = tdd.wRefNo		
			FROM #sTransferModelDtl tdd 
				 INNER JOIN #sCapitalTranDtl CapDtl	ON tdd.DtlID = CapDtl.DtlID
			WHERE tdd.wTransferTranType = 'FROM'
				AND	tdd.wTransferType = 'CAPITAL'
				AND tdd.wType IN ('H','M') --,'F','S','C','Y','O','G'
				AND tdd.wAmount != CapDtl.wTtlAmt;

		UPDATE tdd SET wAmount = CapDtl.wTtlAmt
			FROM #sTransferModelDtl tdd 
				INNER JOIN #sCapitalTranDtl CapDtl ON tdd.DtlID = CapDtl.DtlID
			WHERE tdd.wTransferTranType = 'FROM'
				AND	tdd.wTransferType = 'CAPITAL'
				AND tdd.wType IN ('H','M') --,'F','S','C','Y','O','G'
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
				,ChipDtl.wSettleInstantTranNo
				,NULL AS wMonthlyRowID
				,'N' AS wIsInterest
				,'N' AS wInterestYearMth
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
			,tdd.wCageCodeIn
			,tdd.wCounter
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
	--Part 0
	--097. 及時碼
	--098. Check 合資不活躍 CF_INACTIVE			--括免
	--099. Check 合資不達標 CF_NON_STANDARD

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
	--115. Check Capital GroupMarker AgentExt wIsExtGrp


	---------------------------
	--097. 及時碼
	
	IF (SELECT COUNT(1) FROM #sTransferModelDtl dtl 
	INNER JOIN #sIOUTranDtl sitd
	ON dtl.DtlID = sitd.DtlID
	WHERE dtl.wTransferTranType = 'FROM' 
	AND dtl.wTransferType IN ('IOU','SPIOU')
	AND sitd.wRollSource = 'TIMELY'
	) > 0
	BEGIN
		DECLARE @sAppMainType_TY VARCHAR(50) = '', @sAppliedAmt_TY NUMERIC(18,4) = 0, @sAppliedCurrCode_TY VARCHAR(3) = ''
		DECLARE @sIouAmt_TY AS NUMERIC(18,4) = 0, @sCastOurCurrCode_TY VARCHAR(3)

		SELECT @sAppMainType_TY = rad.MainType
		,@sAppliedAmt_TY = ra.AppliedAmt
		,@sAppliedCurrCode_TY = ra.CurrCode
		FROM sunerp.dbo.AgentApplication aa
		INNER JOIN sunerp.dbo.InstantRebateApplication ra
		ON aa.AppRID = ra.RowID
		INNER JOIN sunerp.dbo.InstantRebateApplicationDtl rad
		ON ra.RowID = rad.RefRID
		AND rad.RecStatus = 'A'
		WHERE aa.AgentCodeIn = @sAgentCodeIn
		AND aa.RowID = @sAppRID
		AND aa.RecType = 'INSREBATE_APP'
		AND aa.RecStatus IN ('M','A')
		AND ra.TokenStatus IN ('P','A') --未使用,使用中
		AND rad.MainType IN ('QUICK_IOU')

		;WITH ctefm AS (
			SELECT dtl.wAgentCodeIn, dtl.wCurrCode, SUM(dtl.wAmount) AS wIouAmt 
			FROM #sTransferModelDtl dtl 
			INNER JOIN #sIOUTranDtl sitd
			ON dtl.DtlID = sitd.DtlID
			WHERE dtl.wAgentCodeIn = @sAgentCodeIn 
			AND dtl.wTransferTranType = 'FROM' 
			AND dtl.wTransferType IN ('IOU','SPIOU') 
			AND sitd.wRollSource = 'TIMELY'
			GROUP BY dtl.wAgentCodeIn, dtl.wCurrCode
		)

		SELECT @sIouAmt_TY = dtl.wIouAmt
		, @sCastOurCurrCode_TY = dtl.wCurrCode
		FROM ctefm dtl
		WHERE dtl.wAgentCodeIn = @sAgentCodeIn 

		--097-A -- Check @sAppRID
		IF (@pErrCode = 0 AND @sAppRID = 0 )
		BEGIN
			SET @pErrCode = 10000042
			SET @pErrMsg = N'及時M 需要核準單'
		END

		--097-B -- Check Amt
		--SELECT @sAppRID,@sCashOut,@sAppliedAmt
		IF (@pErrCode = 0 AND @sAppRID > 0 AND @sIouAmt_TY <> @sAppliedAmt_TY)
		BEGIN
			SET @pErrCode = 10000042
			SET @pErrMsg = N'核準單金額有問題'
		END
				
		--097-C -- Check CurrCode
		IF (@pErrCode = 0 AND @sAppRID > 0 AND @sCastOurCurrCode_TY <> @sAppliedCurrCode_TY)
		BEGIN
			SET @pErrCode = 10000042
			SET @pErrMsg = N'核準單貨幣有問題'
		END
	END

	--098. Check CF_INACTIVE
	IF @pErrCode = 0 AND 
	@sBypassInactive <> 'Y' AND 
	RIGHT(@pGUID,3) IN ('STC','RTC','BTC','EBC') AND
	(SELECT COUNT(1) FROM #sTransferModelDtl dtl 
	INNER JOIN dbo.mAgentIdentity mai
	ON dtl.wAgentCodeIn = mai.wAgentCodeIn
	AND mai.wType = 'CF_INACTIVE' AND mai.wValue = 'Y') > 0
	BEGIN
		SET @pErrCode = 10000039
		SET @pErrMsg	= N'合資不活躍, 不能操作'  
	END

	--099. Check CF_NON_STANDARD
	IF @pErrCode = 0 AND 
	@sBypassInactive <> 'Y' AND
	@sCF_NON_STANDARD = 'Y' AND 
	(SELECT COUNT(1) FROM #sTransferModelDtl dtl WHERE dtl.wTransferTranType = 'FROM' AND dtl.wTransferType='CHIP' AND dtl.wType = 'B') > 0 AND 
	RIGHT(@pGUID,3) IN ('STC','RTC','BTC','EBC')
	BEGIN

		DECLARE @sCF_NON_STANDARD_Msg NVARCHAR(100) = CASE WHEN @sCF_NON_STANDARD_org = 'Y' THEN N'合資不達標, ' ELSE '' END 

		DECLARE @sBefore_Amt AS NUMERIC(18,4) = 0, @sAfter_Amt AS NUMERIC(18,4) = 0
		DECLARE @sBefore_Amt_HKD AS NUMERIC(18,4) = 0, @sAfter_Amt_HKD AS NUMERIC(18,4) = 0
		DECLARE @sCashOut AS NUMERIC(18,4) = 0, @sCastOurCurrCode VARCHAR(3)
		

		DECLARE @sAppMainType VARCHAR(50) = '', @sAppliedAmt NUMERIC(18,4) = 0, @sAppliedCurrCode VARCHAR(3) = ''

		SELECT @sAppMainType = rad.MainType
			,@sAppliedAmt = ra.AppliedAmt
			,@sAppliedCurrCode = ra.CurrCode
			FROM sunerp.dbo.AgentApplication aa
			INNER JOIN sunerp.dbo.RollingApplication ra
			ON aa.AppRID = ra.RowID
			INNER JOIN sunerp.dbo.RollingApplicationDtl rad
			ON ra.RowID = rad.RefRID
			AND rad.RecStatus = 'A'
			WHERE aa.AgentCodeIn = @sAgentCodeIn
			AND aa.RowID = @sAppRID
			AND aa.RecType = 'ROLLING_APP'
			AND aa.RecStatus IN ('M','A')
			AND ra.TokenStatus IN ('P','A') --未使用,使用中
			AND ((rad.MainType = 'PERIOD_ROLLING' AND @sCurDateTime BETWEEN ra.StartDateTime AND ISNULL(ra.EndDateTime,DATEADD(YEAR,1,GETDATE()))  ) 
				OR rad.MainType IN ('ONETIME_ROLLING','ONETOONE_CH_PROGRAM','ONETIME_WITHDRAW','ONETIME_TRANSFER','ONETIME_RTN_OTHERS_IOU'))
		
		;WITH ctefm AS (
			SELECT dtl.wAgentCodeIn, dtl.wCurrCode, SUM(dtl.wAmount) AS wCashOut FROM #sTransferModelDtl dtl
			WHERE dtl.wAgentCodeIn = @sAgentCodeIn AND dtl.wTransferTranType = 'FROM' AND dtl.wTransferType='CHIP' AND dtl.wType = 'B'
			GROUP BY dtl.wAgentCodeIn, dtl.wCurrCode
		)
		SELECT @sBefore_Amt = CASE WHEN mabd.wSCC_Bal_before < 0 THEN 0 ELSE mabd.wSCC_Bal_before END 
		, @sAfter_Amt = CASE WHEN mabd.wSCC_Bal_before < 0  THEN mabd.wSCC_Bal_after + wSCC_Bal_before ELSE mabd.wSCC_Bal_after END
		, @sBefore_Amt_HKD = CASE WHEN mabd.wSCC_Bal_before < 0 THEN 0 ELSE mabd.wSCC_Bal_before END * cl.wFxRate
		, @sAfter_Amt_HKD = CASE WHEN mabd.wSCC_Bal_before < 0  THEN mabd.wSCC_Bal_after + wSCC_Bal_before ELSE mabd.wSCC_Bal_after END * cl.wFxRate
		, @sCashOut = dtl.wCashOut
		, @sCastOurCurrCode = dtl.wCurrCode
		FROM dbo.mAgentBalDtl mabd 
		INNER JOIN #sTransferCentreCurrList cl 
		ON mabd.wCurrCode = cl.wCurr
		AND cl.wToCurr = 'HKD'
		INNER JOIN ctefm dtl
		ON mabd.wAgentCodeIn = @sAgentCodeIn 
		AND mabd.wCurrCode = dtl.wCurrCode
		
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		--1配1只能用舊錢
		IF @sAppMainType = 'ONETOONE_CH_PROGRAM'
		BEGIN
			SET @sCanUseNew = 'N'
			SET @sIsOneToOneProgram = 'Y'
			SET @sCanUseDiscountChip = 'N'
		END
		------------------------------------------------------------------------------------------------------------------------------------------------------------

		--099-A --提款 > 新存款 + 無TOKEN | 唔係回M 
		--IF @pErrCode = 0 
		--AND @sCashOut > @sAfter_Amt
		--AND @sONLock = 'Y' 
		--AND ISNULL(@sAppRID,0) = 0
		--AND (SELECT COUNT(1) FROM #sTransferModelDtl dtl WHERE dtl.wTransferTranType = 'TO' AND dtl.wTransferType IN ('IOU','SPIOU')) = 0
		--AND (SELECT COUNT(1) FROM #sTransferModelDtl dtl WHERE dtl.wTransferTranType = 'TO' AND dtl.wTransferType IN ('CAPITAL') AND dtl.wType IN ('F')) = 0
		--BEGIN
		--	SET @pErrCode = 10000040
		--	SET @pErrMsg = @sCF_NON_STANDARD_Msg + N'不能取用舊存款' + CHAR(10) + N'新存款為 ' + CAST(CONVERT(REAL,(@sAfter_Amt)/10000) AS VARCHAR(10)) + N'萬'
		--END

		--099-B --回M 去第二個戶口 | 無TOKEN
		--本戶+同線組不包括
		IF @pErrCode = 0 
		AND @sCashOut > @sAfter_Amt 
		AND ISNULL(@sAppRID,0) = 0
		AND @sIsRtnMarker_OtherAgent = 'Y'
		BEGIN
			SET @pErrCode = 10000040
			SET @pErrMsg = @sCF_NON_STANDARD_Msg + N'不能取用舊存款-回其他代理M' + CHAR(10) + N'新存款為 ' + CAST(CONVERT(REAL,(@sAfter_Amt)/10000) AS VARCHAR(10)) + N'萬'
		END

		--099-C --Check application valid
		IF (@pErrCode = 0 AND @sAppRID > 0 AND @sAppMainType = '')
		BEGIN
			SET @pErrCode = 10000040
			SET @pErrMsg = @sCF_NON_STANDARD_Msg + N'核準單有問題'
		END

		--099-D -- Check Amt
		--SELECT @sAppRID,@sCashOut,@sAppliedAmt
		IF (@pErrCode = 0 AND @sAppRID > 0 AND @sAppMainType NOT IN ('PERIOD_ROLLING','ONETOONE_CH_PROGRAM') AND @sCashOut <> @sAppliedAmt)
		BEGIN
			SET @pErrCode = 10000040
			SET @pErrMsg = @sCF_NON_STANDARD_Msg + N'核準單金額有問題'
		END

		-- ONETOONE_CH_PROGRAM 一配一實際金額為一半
		IF (@pErrCode = 0 AND @sAppRID > 0 AND @sAppMainType = 'ONETOONE_CH_PROGRAM' AND @sCashOut > (@sAppliedAmt / 2))
		BEGIN
			SET @pErrCode = 10000040
			SET @pErrMsg = @sCF_NON_STANDARD_Msg + N'一配一核準單金額有問題, 提款額最多只能一半'
		END

		--099-E -- Check CurrCode
		IF (@pErrCode = 0 AND @sAppRID > 0 AND @sAppMainType <> 'PERIOD_ROLLING' AND @sCastOurCurrCode <> @sAppliedCurrCode)
		BEGIN
			SET @pErrCode = 10000040
			SET @pErrMsg = @sCF_NON_STANDARD_Msg + N'核準單貨幣有問題'
		END

		--099-F -- Check Agent
		IF (@pErrCode = 0 AND @sAppRID > 0 AND @sAppMainType IN ('ONETIME_TRANSFER','ONETIME_RTN_OTHERS_IOU'))
		BEGIN
			DECLARE @sMissAPPAgent INT = 0

			;WITH cteAgent AS (
				SELECT DISTINCT dtl.wAgentCodeIn FROM #sTransferModelDtl dtl WHERE dtl.wAgentCodeIn != @sAgentCodeIn OR @sSelfTransfer = 'Y'
			), cteAppAgent AS (
				SELECT DISTINCT raa.AgentCodeIn FROM sunerp.dbo.AgentApplication aa
				INNER JOIN sunerp.dbo.RollingApplicationAgent raa
				ON aa.AppRID = raa.RefRID
				AND raa.RecStatus = 'A'
				WHERE aa.RowID = @sAppRID
			)

			SELECT @sMissAPPAgent = COUNT(1) 
			FROM cteAppAgent a FULL OUTER JOIN cteAgent b 
			ON a.AgentCodeIn = b.wAgentCodeIn
			WHERE a.AgentCodeIn IS NULL OR b.wAgentCodeIn IS NULL
			
			IF	@sMissAPPAgent > 0
			BEGIN
			    SET @pErrCode = 10000040
				SET @pErrMsg = @sCF_NON_STANDARD_Msg + N'核準單 收款/回M 戶口有問題'
			END			
		END

		--099-G -- Check Type
		IF (@pErrCode = 0 AND @sAppRID > 0 AND @sAppMainType = 'ONETIME_RTN_OTHERS_IOU'
		 AND (SELECT COUNT(1) FROM #sTransferModelDtl dtl WHERE dtl.wTransferTranType = 'TO' AND dtl.wTransferType IN ('IOU','SPIOU')) = 0)
		BEGIN
			SET @pErrCode = 10000040
			SET @pErrMsg = @sCF_NON_STANDARD_Msg + N'核準單類型有問題'
		END

		IF (@pErrCode = 0 AND @sAppRID > 0 AND @sAppMainType IN ('PERIOD_ROLLING','ONETIME_ROLLING','ONETOONE_CH_PROGRAM','ONETIME_WITHDRAW')
		 AND (SELECT COUNT(1) FROM #sTransferModelDtl dtl WHERE dtl.wTransferTranType = 'TO' AND dtl.wTransferType IN ('CASH')) = 0
		 AND (SELECT COUNT(1) FROM #sTransferModelDtl dtl WHERE dtl.wTransferTranType = 'TO' AND dtl.wTransferType IN ('CAPITAL') AND dtl.wType IN ('S','C','M')) = 0)
		BEGIN
			SET @pErrCode = 10000040
			SET @pErrMsg = @sCF_NON_STANDARD_Msg + N'核準單類型有問題'
		END

		IF (@pErrCode = 0 AND @sAppRID > 0 AND @sAppMainType IN ('ONETIME_TRANSFER')
		 AND (SELECT COUNT(1) FROM #sTransferModelDtl dtl WHERE dtl.wTransferTranType = 'TO' AND dtl.wTransferType IN ('CHIP')) = 0)
		BEGIN
			SET @pErrCode = 10000040
			SET @pErrMsg = @sCF_NON_STANDARD_Msg + N'核準單類型有問題'
		END
	END

	---------------------------

	--1. Check From To 
	--2. Update Only one in one Tran
	IF @pErrCode = 0 AND ISNULL(@sUpdBy,'') = '' AND @pTryRun = 'N' BEGIN
		SET @pErrCode = 10000009
		SET @pErrMsg	= N'沒有經手人,請從新輸入'  
	END  

	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 10000010 ELSE 0 END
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
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 10000011 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN 'Incorrect Update XML - Update should have refno,RowID' ELSE '' END
		FROM #sTransferModelDtl
		WHERE wTransferTranType in ('UPDATE','VOID')
			AND ISNULL(RowID, 0) = 0;
	END

	--4. DtlID is unique
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 1 THEN 10000012 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 1 THEN 'Incorrect DtlID - DtlID must be unique' ELSE '' END
		FROM #sTransferModelDtl
		GROUP BY DtlID;
	END

	--5. Check CompNo 0 Only one record  
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 1 THEN 10000013 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 1 THEN 'CompNo 0 more then 1' ELSE '' END
		FROM #sTransferModelDtl
		WHERE wCompNo = 0 
		AND wTransferType = 'FROM'
		GROUP BY TranID, wCompNo, wTransferType;
	END
	
	--6. Check wTransferType in list
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 10000014 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN 'Incorrect wTransferType - wTransferType Must Be CASH, CHIP, IOU, SPIOU, CAPITAL,IOUSTORE' ELSE '' END
		FROM #sTransferModelDtl
		WHERE wTransferType NOT IN ('CASH','CHIP','IOU','SPIOU','CAPITAL','IOUSTORE');
	END
	
	--7. Check Void Status
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 10000015 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN N'借貸單已被取消' ELSE '' END
		FROM #sTransferModelDtl tdd 
			 INNER JOIN eIOUTran eIou ON tdd.RowID = eIou.RowID
		WHERE tdd.wTransferType = 'IOU' AND tdd.wTransferTranType IN ('UPDATE','VOID','TO') AND eIou.wIsVoid = 'Y';
	END

	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 10000015 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN N'借貸單已被取消' ELSE '' END            
		FROM #sTransferModelDtl tdd 
			 INNER JOIN eSpecialIOUTran eIou ON tdd.RowID = eIou.RowID
		WHERE tdd.wTransferType = 'SPIOU' AND tdd.wTransferTranType IN ('UPDATE','VOID','TO') AND eIou.wIsVoid = 'Y';
	END
  
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 10000016 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN N'該單已被取消' ELSE '' END
		FROM #sTransferModelDtl tdd 
			 INNER JOIN dbo.eCapitalTran eCapital ON tdd.RowID = eCapital.RowID
		WHERE tdd.wTransferType = 'CAPITAL' AND tdd.wType IN ('H','M') AND tdd.wTransferTranType IN ('UPDATE','VOID','FROM') AND eCapital.wIsVoid = 'Y';
	END  
  
	IF @pErrCode = 0 BEGIN
		DECLARE @cnt INT = 0
		SELECT @cnt = COUNT(1) FROM #sTransferModelDtl tdd 
		WHERE tdd.wTransferType = 'CAPITAL' AND tdd.wType IN ('H') AND tdd.wTransferTranType IN ('TO');

		IF (@cnt > 0)
		BEGIN
			SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 10000033 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN N'營運單已綁凍單' ELSE '' END
			FROM dbo.eCapitalTran ect
			WHERE ect.wType = 'H'
				AND ect.wIsVoid = 'N'
				AND ect.wStatus = 'O'
				AND ect.wOperateRefNo = @sOperateRefNo
		END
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
	select * from mSysTable where wItemCode = 'IOU_Y_CHIPB03'	 -- 營運本金卡CodeIn, 華1 (CheckoutDate< 20131201) ==> Change 2柜 OP#1484
	select * from mSysTable where wItemCode = 'IOU_F_CHIPB'		 -- 海外本金卡CodeIn, 海1
	*/

	IF (@pErrCode = 0 AND (SELECT COUNT(*) FROM #sTransferModelDtl WHERE wTransferType = 'SPIOU' AND wType IN ('Y','F') AND wTransferTranType = 'TO' AND wAmount > 0 AND @sSkipSpecialIOU = 'N') > 0) 
	BEGIN
		
		-- for balance
		INSERT INTO #sTransferModelDtl
		SELECT wRowNum = 30000 + (SELECT wRowNum FROM #sRowNumMap WHERE wCompNo = eSPIOU.wCompNo AND wCageCodeIn = eSPIOU.wCageCodeIn AND wCounter = eSPIOU.wCounter AND wStoreType = 'STORE_C') 
			,RunData = 'Y'
			,TranID = 300 + tdd.DtlID 					
			,DtlID = (SELECT COUNT(*) FROM #sTransferModelDtl) + tdd.DtlID  				
			,wTranSeq = (SELECT COUNT(*) FROM #sTransferModelDtl WHERE TranID = tdd.TranID) + tdd.DtlID 
			,wTransferTranType = 'FROM' 
			,wTransferType = 'CASH'
			,RowID = tdd.RowID				
			,wAgentCodeIn = tdd.wAgentCodeIn		
			,wType = '' 				
			,wCompNo = eSPIOU.wCompNo 			
			,wCageCodeIn = eSPIOU.wCageCodeIn
			,wCounter = eSPIOU.wCounter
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
			AND tdd.wType IN ('Y','F')
			AND tdd.wAmount > 0		
			AND (eSPIOU.wCheckOutDateTime IS NOT NULL OR eSPIOU.wType = 'Y');

		INSERT INTO #sChipTranDtl
			SELECT (SELECT COUNT(1) FROM #sTransferModelDtl) + tdd.DtlID AS DtlID
				,(SELECT wStoreType FROM #sChipTranDtl GROUP BY wStoreType) AS wStoreType
				,NULL AS wIOURefNo
				,'0' AS wTtlAmt
				,NULL AS wTtlAmt
				,0 AS wCashChip_ToNew		
				,'' AS wSettleInstantTranNo
				,NULL AS wMonthlyRowID
				,'N' AS wIsInterest
				,'N' AS wInterestYearMth
			FROM #sTransferModelDtl tdd 
				LEFT JOIN eSpecialIOUTran eSPIOU ON tdd.wRefNo = eSPIOU.wRefNo AND eSPIOU.wStatus='O' AND eSPIOU.wTranType IN ('CIO','IO','SO','CWO','TSO')
			WHERE tdd.wTransferTranType = 'TO'
				AND	tdd.wTransferType = 'SPIOU'
				AND tdd.wType IN ('Y','F')
				AND (eSPIOU.wCheckOutDateTime IS NOT NULL OR eSPIOU.wType = 'Y');
		

		INSERT INTO #sTransferModelDtl
		SELECT wRowNum = 31000 + (SELECT wRowNum FROM #sRowNumMap WHERE wCompNo = eSPIOU.wCompNo AND wCageCodeIn = eSPIOU.wCageCodeIn AND wCounter = eSPIOU.wCounter AND wStoreType = 'STORE_C') 
			,RunData = 'Y'
			,TranID = 300 + tdd.DtlID 	 				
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
			,wCageCodeIn = eSPIOU.wCageCodeIn
			,wCounter = eSPIOU.wCounter		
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
			AND tdd.wType IN ('Y','F')
			AND tdd.wAmount > 0
			AND (eSPIOU.wCheckOutDateTime IS NOT NULL OR eSPIOU.wType = 'Y');

	END

	--CheckPoint 8
	IF (SELECT COUNT(*) FROM @RunCheckPoint WHERE  CheckPointNum = 8) > 0 BEGIN
		SELECT N'海外營運回M 補回自動轉入' AS RecordMark, * FROM #sTransferModelDtl;
		SELECT N'海外營運回M 補回自動轉入' AS RecordMark, * FROM #sChipTranDtl;
	END

	---------------------------------------------------------------------------------------------------------------------------------
	--暫存未取 補回自動轉出
	IF (@pErrCode = 0 AND (SELECT COUNT(*) FROM #sTransferModelDtl WHERE wTransferType = 'IOUSTORE' AND wType IN ('Y','F') AND wTransferTranType = 'FROM' AND wAmount > 0) > 0) BEGIN
		
		INSERT INTO #sChipTranDtl
			SELECT (SELECT COUNT(1) FROM #sTransferModelDtl) + tdd.DtlID AS DtlID
				,(SELECT wStoreType FROM #sChipTranDtl GROUP BY wStoreType) AS wStoreType
				,NULL AS wIOURefNo
				,'0' AS wTtlAmt
				,NULL AS wTtlAmt
				,0 AS wCashChip_ToNew		
				,'' AS wSettleInstantTranNo
				,NULL AS wMonthlyRowID
				,'N' AS wIsInterest
				,'N' AS wInterestYearMth
			FROM #sTransferModelDtl tdd 
			WHERE tdd.wTransferTranType = 'FROM'
				AND	tdd.wTransferType = 'IOUSTORE'
				AND tdd.wType IN ('Y','F');
		

		INSERT INTO #sTransferModelDtl
		SELECT wRowNum = 40000 + (SELECT wRowNum FROM #sRowNumMap WHERE wCompNo = tdd.wCompNo AND wCageCodeIn = tdd.wCageCodeIn AND wCounter = tdd.wCounter AND wStoreType = 'WIN') 
			,RunData = 'Y'
			,TranID = 400 				
			,DtlID = (SELECT COUNT(*) FROM #sTransferModelDtl) + tdd.DtlID 				
			,wTranSeq = (SELECT COUNT(*) FROM #sTransferModelDtl WHERE TranID = tdd.TranID) + tdd.DtlID
			,wTransferTranType = 'FROM' 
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
			,wCageCodeIn = eSPIOU.wCageCodeIn
			,wCounter = eSPIOU.wCounter
			,wAmount = tdd.wAmount 
			,Penalty = '0' 
			,wCurrCode = tdd.wCurrCode			
			,wFxRate = tdd.wFxRate	
			,wFxRateToHKD = tdd.wFxRateToHKD		
			,wRefNo = ''				
			,wRemark = tdd.wRemark		
			,wSysRemark = tdd.wSysRemark		
			,wLocationGrp = ''
			,wChipStoreType = 'WIN'
			,wPairNum = 0  	
		FROM #sTransferModelDtl tdd 
			LEFT JOIN eSpecialIOUTran eSPIOU ON tdd.wRefNo = eSPIOU.wRefNo AND eSPIOU.wStatus='O' AND eSPIOU.wTranType IN ('CWO','TSO')
		WHERE tdd.wTransferTranType = 'FROM'
			AND	tdd.wTransferType = 'IOUSTORE'
			AND tdd.wType IN ('Y','F');

		-- for balance
		INSERT INTO #sTransferModelDtl
		SELECT wRowNum = 41000 + (SELECT wRowNum FROM #sRowNumMap WHERE wCompNo = tdd.wCompNo AND wCageCodeIn = tdd.wCageCodeIn AND wCounter = tdd.wCounter AND wStoreType = 'WIN') 
			,RunData = 'Y'
			,TranID = 400			
			,DtlID = (SELECT COUNT(*) FROM #sTransferModelDtl) + tdd.DtlID  				
			,wTranSeq = (SELECT COUNT(*) FROM #sTransferModelDtl WHERE TranID = tdd.TranID) + tdd.DtlID 
			,wTransferTranType = 'TO' 
			,wTransferType = 'CASH'
			,RowID = tdd.RowID				
			,wAgentCodeIn = tdd.wAgentCodeIn		
			,wType = '' 				
			,wCompNo = tdd.wCompNo 		
			,wCageCodeIn = tdd.wCageCodeIn
			,wCounter = tdd.wCounter
			,wAmount = tdd.wAmount 
			,Penalty = '0' 
			,wCurrCode = tdd.wCurrCode			
			,wFxRate = tdd.wFxRate
			,wFxRateToHKD = tdd.wFxRateToHKD			
			,wRefNo = ''				
			,wRemark = tdd.wRemark		
			,wSysRemark = tdd.wSysRemark	
			,wLocationGrp = ''	
			,wChipStoreType = 'WIN'
			,wPairNum = 0  		
		FROM #sTransferModelDtl tdd 
		WHERE tdd.wTransferTranType = 'FROM'
			AND	tdd.wTransferType = 'IOUSTORE'
			AND tdd.wType IN ('Y','F');		

	END

	--CheckPoint 16
	IF (SELECT COUNT(*) FROM @RunCheckPoint WHERE  CheckPointNum = 16) > 0 BEGIN
		SELECT N'暫存未取 補回自動轉出' AS RecordMark, * FROM #sTransferModelDtl;
		SELECT N'暫存未取 補回自動轉出' AS RecordMark, * FROM #sChipTranDtl;
	END



	----------------------------------------------------------------------------------------------------------------------------------------

	--2016-02-03
	--凍M 提取需要按mAgentBal 查找結存提取...-------------------------------------------------------------------------------------------------------------
	--IF('FUNC' = 'OFF' AND (SELECT COUNT(*) FROM #sTransferModelDtl WHERE wTransferType = 'CAPITAL' AND wTransferTranType = 'FROM' AND wType = 'F') > 0)BEGIN
		
	--	SELECT IDENTITY(INT) AS TmpID,wRowNum,TranID,DtlID,wAmount,wCurrCode,wFxRateToHKD,wAgentCodeIn,'N' AS wUpdateBack,0 AS wSettleAmt
	--	INTO #ReleaseF_Table
	--	FROM #sTransferModelDtl 
	--	WHERE wTransferType = 'CAPITAL' AND wTransferTranType = 'FROM' AND wType = 'F'
	--	ORDER BY wAmount desc
		
	--	;WITH cteReleaseF AS (
	--		SELECT wAgentCodeIn,wCurrCode
	--		FROM #ReleaseF_Table
	--		GROUP BY wAgentCodeIn,wCurrCode
	--	)

	--	SELECT IDENTITY(INT) AS TmpID,ab.wCompNo,ab.wCageCodeIn,ab.wCounter,ab.wFreezeAmt,0 AS wSettleAmt
	--	INTO #ReleaseF_Bal_Table
	--	FROM dbo.mAgentBal ab
	--	INNER JOIN cteReleaseF rf
	--	ON ab.wAgentCodeIn = rf.wAgentCodeIn
	--	AND ab.wCurrCode = rf.wCurrCode	
	--	WHERE ab.wCageCodeIn NOT IN (SELECT wCageCodeIn FROM
	--					(SELECT	clg.wCageCodeIn, clg.wLineGrp, clg.wCounterExcludeLineGrp,
	--						wHasRight = CASE 
 --   										-- CASE 1  太陽城情況, 
 --       									--	1, 因部份內容存卡wLineGrp = '', 但內容存卡太陽城有full access
 --       									--	2, Agent的線頭於該場有櫃檯, 無權限
 --       									-- CASE 2  外線情況
 --       									--  1, Agent Line Grp一定要用User一樣,
	--										--	2, 讓場地要有外櫃counter
 --       									WHEN @sUserLineGrp = '' AND (@sAgentLineGrp != '' AND ',' + clg.wCounterExcludeLineGrp + ',' LIKE '%,' + @sAgentLineGrp + ',%') THEN 'N' 
	--										WHEN @sUserLineGrp != '' AND @sUserLineGrp = @sAgentLineGrp AND ',' + clg.wCounterExcludeLineGrp + ',' NOT LIKE '%,' + @sUserLineGrp + ',%' THEN 'N'
	--										ELSE 'Y' 
 --           							END
	--					FROM mCompanyLineGrp clg
	--					WHERE clg.wHaveCounter = 1
	--					 	AND	clg.wExpireYearMth = ''
	--						AND	wLineGrp = '') AS HasRight
	--				WHERE wHasRight = 'N')
	--	AND ab.wFreezeAmt > 0
	--	ORDER BY wFreezeAmt desc

	--	DECLARE @sF_LoopStart int = 1, @sF_CompNo INT = 0, @sF_CageCodeIn VARCHAR(14), @sF_Counter VARCHAR(2), @sF_Amount DECIMAL(18,4), @sF_SettleAmount DECIMAL(18,4), @sF_UpdateBack CHAR(1);

	--	WHILE (@sF_LoopStart <= (SELECT COUNT(1) FROM #ReleaseF_Table) )
	--	BEGIN
  
	--		WHILE ((SELECT COUNT(1) FROM #ReleaseF_Table WHERE TmpID = @sF_LoopStart AND wAmount > wSettleAmt) > 0)
	--		BEGIN
	--			SET @sF_CompNo = 0
	--			SET @sF_CageCodeIn = ''
	--			SET @sF_Counter = '1'
	--			SET @sF_Amount = 0
	--			SET @sF_SettleAmount = 0;
	--			SET @sF_UpdateBack = 'N'
	--			SELECT TOP 1 @sF_CompNo = wCompNo, @sF_CageCodeIn = wCageCodeIn, @sF_Counter = wCounter, @sF_Amount = wFreezeAmt - wSettleAmt FROM #ReleaseF_Bal_Table WHERE wFreezeAmt > wSettleAmt
	--			SELECT @sF_SettleAmount = wAmount - wSettleAmt, @sF_UpdateBack = wUpdateBack FROM #ReleaseF_Table WHERE TmpID = @sF_LoopStart
							
	--			IF (@sF_SettleAmount > @sF_Amount)
	--			BEGIN
	--				SET @sF_SettleAmount = @sF_Amount
	--			END 
								
	--			IF (@sF_UpdateBack = 'N')
	--			BEGIN
	--				--Update CompNo,CageCodeIn,Counter to data				
	--				UPDATE tdd SET 
	--				wAmount = @sF_SettleAmount,
	--				wCompNo = @sF_CompNo,
	--				wCageCodeIn = @sF_CageCodeIn,
	--				wCounter = @sF_Counter
	--				FROM #sTransferModelDtl tdd
	--				INNER JOIN #ReleaseF_Table rf
	--				ON tdd.wRowNum = rf.wRowNum
	--				AND tdd.TranID = rf.TranID
	--				AND tdd.DtlID = rf.DtlID
	--				WHERE rf.TmpID = @sF_LoopStart

	--			END              
	--			ELSE
	--			BEGIN					
					
	--				INSERT INTO #sTransferModelDtl
	--				SELECT wRowNum = 70000 + (SELECT wRowNum FROM #sRowNumMap WHERE wCompNo = @sF_CompNo AND wCageCodeIn = @sF_CageCodeIn AND wCounter = @sF_Counter AND wStoreType = 'STORE_C') 
	--					,RunData = 'Y'
	--					,TranID = tdd.TranID 
	--					,DtlID = tdd.DtlID		
	--					,wTranSeq = tdd.wTranSeq
	--					,wTransferTranType = 'FROM'	
	--					,wTransferType = 'CAPITAL'	
	--					,RowID = 0			
	--					,wAgentCodeIn = tdd.wAgentCodeIn		
	--					,wType = 'F'				
	--					,wCompNo = @sF_CompNo			
	--					,wCageCodeIn = @sF_CageCodeIn
	--					,wCounter = @sF_Counter
	--					,wAmount = @sF_SettleAmount
	--					,wPenalty = 0
	--					,wCurrCode = tdd.wCurrCode			
	--					,wFxRate = 1	
	--					,wFxRateToHKD = tdd.wFxRateToHKD		
	--					,wRefNo = ''				
	--					,wRemark = tdd.wRemark	
	--					,wSysRemark = tdd.wSysRemark
	--					,wLocationGrp = tdd.wLocationGrp
	--					,wChipStoreType = NULL
	--					,wPairNum = 0
	--				FROM #sTransferModelDtl tdd
	--				INNER JOIN #ReleaseF_Table rf
	--				ON tdd.wRowNum = rf.wRowNum
	--				AND tdd.TranID = rf.TranID
	--				AND tdd.DtlID = rf.DtlID
	--				WHERE rf.TmpID = @sF_LoopStart

	--				--Recal Seq			
	--				UPDATE tdd SET tdd.wTranSeq = t2.SortOrder 
	--					FROM #sTransferModelDtl tdd
	--							INNER JOIN
	--							(SELECT ROW_NUMBER() OVER (PARTITION BY tdd.TRANID ORDER BY tdd.TRANID,tdd.DtlID,tdd.wTranSeq) AS SortOrder, 
	--								tdd.* 
	--								FROM  #sTransferModelDtl tdd 
	--								INNER JOIN #ReleaseF_Table rf
	--								ON tdd.TranID = rf.TranID
	--								WHERE rf.TmpID = @sF_LoopStart
	--							) t2 ON tdd.wRowNum = t2.wRowNum;

	--			END              

	--			UPDATE rbt SET
 --               wSettleAmt = wSettleAmt + @sF_SettleAmount
	--			FROM #ReleaseF_Bal_Table rbt
	--			WHERE wCompNo = @sF_CompNo 
	--			AND wCageCodeIn = @sF_CageCodeIn
	--			AND wCounter = @sF_Counter
				
	--			UPDATE rft SET 
	--			wSettleAmt = wSettleAmt + @sF_SettleAmount,
	--			wUpdateBack = 'Y'
	--			FROM #ReleaseF_Table rft
	--			WHERE TmpID = @sF_LoopStart

	--			IF @sF_CompNo = 0
	--			BEGIN  
	--				--END LOOP
	--				--Not enough Credit
	--				UPDATE rft SET 
	--				wSettleAmt = wAmount
	--				FROM #ReleaseF_Table rft

	--				SET @pErrCode = 10000017;
	--				SET @pErrMsg = N'餘額不足以解凍';				              
	--			END              
	--		END      
			
			
	--		SET @sF_LoopStart = @sF_LoopStart + 1
	--	END      
					
	--END
	
	--2020-04-01
	--改成睇 eCapitalTranFreezeSource
	--存卡記錄需要加入還原...
	IF((SELECT COUNT(*) FROM #sTransferModelDtl WHERE wTransferType = 'CAPITAL' AND wTransferTranType = 'FROM' AND wType = 'F') > 0) 
	BEGIN

		--UPDATE BACK Comp and Cage Base on Refno
		UPDATE dtl SET dtl.wCompNo = ect.wCompNo
		, dtl.wCageCodeIn = ect.wCageCodeIn
		, dtl.wCounter = ect.wCounter	
		FROM #sTransferModelDtl dtl 
		INNER JOIN dbo.eCapitalTran ect
		ON dtl.wRefNo = ect.wRefNo
		AND ect.wTranType = 'CS'
		AND ect.wType = 'F'
		WHERE dtl.wTransferType = 'CAPITAL' AND dtl.wTransferTranType = 'FROM' AND dtl.wType = 'F'

		IF (
			SELECT COUNT(*)
			FROM #sTransferModelDtl dtl 
			INNER JOIN dbo.eCapitalTran ect
			ON dtl.wRefNo = ect.wRefNo
			AND ect.wTranType = 'CS'
			AND ect.wType = 'F'
			WHERE dtl.wTransferType = 'CAPITAL' AND dtl.wTransferTranType = 'FROM' AND dtl.wType = 'F'
			AND dtl.wAmount > (ect.wAmount - ect.wTotSetAmt)
		) > 0

		BEGIN  
			--END LOOP
			--Not enough Credit
		
			SET @pErrCode = 10000017;
			SET @pErrMsg = N'餘額不足以解凍';				            
		END  
		
		--Check Source, 如果有來源就需要加轉帳記錄
		BEGIN

			SELECT ROW_NUMBER() OVER (ORDER BY dtl.wTranSeq) AS RunID, dtl.* 	
			INTO #sRtnCapitalF
			FROM #sTransferModelDtl dtl 
			WHERE dtl.wTransferType = 'CAPITAL' AND dtl.wTransferTranType = 'FROM' AND dtl.wType = 'F' 

			SELECT ROW_NUMBER() OVER (PARTITION BY ect.wRefNo ORDER BY ect.wCurDateTime) AS RunID, ect.RowID,
                                                                                                   ect.wCompNo,
                                                                                                   ect.wCageCodeIn,
                                                                                                   ect.wCurDateTime,
                                                                                                   ect.wBatchGuid,
                                                                                                   ect.wGuid,
                                                                                                   ect.wRefRid,
                                                                                                   ect.wRefNo,
																								   CASE WHEN ect.wType = 'CASH' THEN 'STORE_C' ELSE ect.wType END AS wType,
																								   ect.wTranType,
																								   ect.wCurrCode,
																								   ect.wAmount,
																								   ect.wTotSetAmt,
																								   CASE WHEN ect.wSourceType = 'CASH' THEN 'STORE_C' ELSE ect.wSourceType END AS wSourceType,
                                                                                                   ect.wStatus,
                                                                                                   ect.wRemark,
                                                                                                   ect.wCurrCode_Org,
                                                                                                   ect.wFxRate,
                                                                                                   ect.wCompNo_Org,
                                                                                                   ect.wCageCodeIn_Org,
                                                                                                   ect.wAgentCodeIn_Org,
                                                                                                   ect.wAmount_Org,
                                                                                                   ect.wSettleRid,
                                                                                                   ect.wTotSetAmt_Org,
                                                                                                   ect.wRollingXML,
                                                                                                   ect.wTransferXML, 
																								   ISNULL(mai.wRateType ,'D') AS wRateType
			INTO #sRtnCapitalSource	
			FROM #sTransferModelDtl dtl 
			INNER JOIN dbo.eCapitalTranFreezeSource ect
			ON dtl.wRefNo = ect.wRefNo
			AND ect.wTranType = 'CS'
			AND ect.wStatus = 'O'
			LEFT JOIN dbo.eCapitalTran ect2
			ON ect.wRefRid = ect2.RowID
			LEFT JOIN dbo.mAgentIOU mai
			ON ect2.wIOURefNo = mai.wRefNo
			WHERE dtl.wTransferType = 'CAPITAL' AND dtl.wTransferTranType = 'FROM' AND dtl.wType = 'F' 

			DECLARE @sRtnCapitalFIdx INT = 1, @sRtnCapitalFCnt INT

            SELECT @sRtnCapitalFCnt = COUNT(*) FROM #sRtnCapitalF

			WHILE (@sRtnCapitalFIdx <= @sRtnCapitalFCnt)
			BEGIN
				DECLARE @sRtnCapitalFAmount NUMERIC(18,4), @sRtnCapitalFRefNo VARCHAR(20)
				SELECT @sRtnCapitalFAmount = wAmount, @sRtnCapitalFRefNo = wRefNo FROM #sRtnCapitalF WHERE RunID = @sRtnCapitalFIdx

				DECLARE @sRtnCapitalSourceIdx INT = 1, @sRtnCapitalSourceCnt INT
				SELECT @sRtnCapitalSourceCnt = COUNT(*) FROM #sRtnCapitalSource WHERE wRefNo = @sRtnCapitalFRefNo

				WHILE  (@sRtnCapitalSourceIdx <= @sRtnCapitalSourceCnt) AND (@sRtnCapitalFAmount > 0)
				BEGIN
				
					DECLARE @sRtnCapitalFAmount_Settle NUMERIC(18,4)
					SELECT @sRtnCapitalFAmount_Settle = wAmount - wTotSetAmt FROM #sRtnCapitalSource WHERE wRefNo = @sRtnCapitalFRefNo AND RunID = @sRtnCapitalSourceIdx

					IF	@sRtnCapitalFAmount_Settle > @sRtnCapitalFAmount
					BEGIN 
						SET @sRtnCapitalFAmount_Settle = @sRtnCapitalFAmount
					END 
					
					IF (SELECT COUNT(*) FROM #sRtnCapitalSource WHERE wRefNo = @sRtnCapitalFRefNo AND RunID = @sRtnCapitalSourceIdx
					AND (wCompNo != wCompNo_Org OR wCageCodeIn != wCageCodeIn_Org OR wCurrCode != wCurrCode_Org OR wSourceType != 'STORE_C')) > 0
					--如果解凍回M 就SKIP
					AND (SELECT COUNT(*) FROM #sTransferModelDtl WHERE wTransferType IN ('IOU','SPIOU') AND wTransferTranType = 'TO') = 0
					BEGIN

						DECLARE @sFreezeMthRateCurr VARCHAR(3), @sFreezeMthRate NUMERIC(12,4), @sFreezeDateRate NUMERIC(12,4)

						SELECT @sFreezeMthRateCurr = mai.wSourceCurrCode, @sFreezeMthRate = mai.wSourceFxRate, @sFreezeDateRate = cc.wFxRate
						FROM #sRtnCapitalSource cs
						INNER JOIN dbo.eCapitalTran ect
						ON cs.wRefRid = ect.RowID
						INNER JOIN dbo.mAgentIOU mai
						ON ect.wIOURefNo = mai.wRefNo
						LEFT JOIN #sTransferCentreCurrList cc
						ON cc.wCurr = mai.wSourceCurrCode
						AND cc.wToCurr = cs.wCurrCode_Org
						WHERE RunID = @sRtnCapitalSourceIdx 
						
						INSERT INTO #sTransferModelDtl
						SELECT wRowNum = 70000 + @sRtnCapitalFIdx * 100 + @sRtnCapitalSourceIdx * 10 + 1
							,RunData = 'Y'
							,TranID = 70000 + @sRtnCapitalFIdx * 100 + @sRtnCapitalSourceIdx * 10
							,DtlID = 70000 + @sRtnCapitalFIdx * 100 + @sRtnCapitalSourceIdx * 10 + 1		
							,wTranSeq = 1
							,wTransferTranType = 'FROM'	
							,wTransferType = 'CHIP'	
							,RowID = 0			
							,wAgentCodeIn = tdd.wAgentCodeIn		
							,wType = 'B'				
							,wCompNo = @pCompNo			
							,wCageCodeIn = @pCageCodeIn
							,wCounter = @pCounter
							,wAmount = @sRtnCapitalFAmount_Settle
							,wPenalty = 0
							,wCurrCode = tdd.wCurrCode			
							,wFxRate = CASE WHEN rf.wRateType = 'M' THEN @sFreezeMthRate ELSE 1 / rf.wFxRate	END 
							,wFxRateToHKD = tdd.wFxRateToHKD		
							,wRefNo = ''				
							,wRemark = tdd.wRemark	
							,wSysRemark = tdd.wSysRemark
							,wLocationGrp = tdd.wLocationGrp
							,wChipStoreType = 'STORE_C'
							,wPairNum = 70000 + @sRtnCapitalFIdx * 100 + @sRtnCapitalSourceIdx * 10 
						FROM #sRtnCapitalF tdd
						INNER JOIN #sRtnCapitalSource rf
						ON tdd.wRefNo = rf.wRefNo
						WHERE tdd.RunID = @sRtnCapitalFIdx
						AND rf.RunID = @sRtnCapitalSourceIdx

						INSERT INTO #sTransferModelDtl
						SELECT wRowNum = 70000 + @sRtnCapitalFIdx * 100 + @sRtnCapitalSourceIdx * 10 + 2
							,RunData = 'Y'
							,TranID = 70000 + @sRtnCapitalFIdx * 100 + @sRtnCapitalSourceIdx * 10 
							,DtlID = 70000 + @sRtnCapitalFIdx * 100 + @sRtnCapitalSourceIdx * 10 + 2		
							,wTranSeq = 2
							,wTransferTranType = 'TO'	
							,wTransferType = 'CHIP'	
							,RowID = 0			
							,wAgentCodeIn = tdd.wAgentCodeIn		
							,wType = 'B'				
							,wCompNo = rf.wCompNo_Org			
							,wCageCodeIn = rf.wCageCodeIn_Org
							,wCounter = tdd.wCounter
							,wAmount = CASE WHEN rf.wRateType = 'M'
								--如果月匯 而又3隻貨幣 KRW <> HKD <> CNY 
								--KRW <> HKD 月匯
								--HKD <> CNY 日匯
								THEN ROUND(@sRtnCapitalFAmount_Settle * @sFreezeMthRate,0)  
								--用凍結時匯率
								--THEN CASE WHEN rf.wTotSetAmt + @sRtnCapitalFAmount_Settle = rf.wAmount THEN rf.wAmount_Org - rf.wTotSetAmt_Org ELSE ROUND(@sRtnCapitalFAmount_Settle / rf.wFxRate,0) END 
								ELSE @sRtnCapitalFAmount_Settle END
							,wPenalty = 0
							,wCurrCode = CASE WHEN rf.wRateType = 'M' 
								THEN @sFreezeMthRateCurr
								ELSE rf.wCurrCode END 
							,wFxRate = 1	
							,wFxRateToHKD = CASE WHEN rf.wRateType = 'M'
								THEN (SELECT cl.wFxRate FROM #sTransferCentreCurrList cl WHERE cl.wCurr = @sFreezeMthRateCurr AND cl.wToCurr = 'HKD')	
								ELSE (SELECT cl.wFxRate FROM #sTransferCentreCurrList cl WHERE cl.wCurr = rf.wCurrCode AND cl.wToCurr = 'HKD')	END 
							,wRefNo = ''				
							,wRemark = tdd.wRemark	
							,wSysRemark = tdd.wSysRemark
							,wLocationGrp = mc.wLocationGrp
							,wChipStoreType = rf.wSourceType
							,wPairNum = 70000 + @sRtnCapitalFIdx * 100 + @sRtnCapitalSourceIdx * 10 
						FROM #sRtnCapitalF tdd
						INNER JOIN #sRtnCapitalSource rf
						ON tdd.wRefNo = rf.wRefNo
						INNER JOIN mCompany mc 
						ON rf.wCompNo_Org = mc.wCompNo
						WHERE tdd.RunID = @sRtnCapitalFIdx
						AND rf.RunID = @sRtnCapitalSourceIdx

						INSERT INTO #sChipTranDtl
						SELECT 70000 + @sRtnCapitalFIdx * 100 + @sRtnCapitalSourceIdx * 10 + 2 AS DtlID
							,rf.wSourceType AS wStoreType
							,NULL AS wIOURefNo
							,'0' AS wTtlAmt
							,NULL AS wTtlAmt
							,0 AS wCashChip_ToNew	
							,'' AS wSettleInstantTranNo
							,NULL AS wMonthlyRowID
							,'N' AS wIsInterest
							,'N' AS wInterestYearMth
						FROM #sRtnCapitalF tdd
						INNER JOIN #sRtnCapitalSource rf
						ON tdd.wRefNo = rf.wRefNo
						INNER JOIN mCompany mc 
						ON rf.wCompNo_Org = mc.wCompNo
						WHERE tdd.RunID = @sRtnCapitalFIdx
						AND rf.RunID = @sRtnCapitalSourceIdx

					END

					INSERT INTO #sCapitalSourceFinal
					(
						RowID,
						wCompNo,
						wCageCodeIn,
						wCurDateTime,
						wBatchGuid,
						wGuid,
						wRefRid,
						wRefNo,
						wType,
						wTranType,
						wCurrCode,
						wAmount,
						wTotSetAmt,
						wSourceType,
						wStatus,
						wRemark,
						wCurrCode_Org,
						wFxRate,
						wCompNo_Org,
						wCageCodeIn_Org,
						wAgentCodeIn_Org,
						wAmount_Org,
						wSettleRid,
						wTotSetAmt_Org,
						wRollingXML,
						wTransferXML
					)					
					SELECT RowID,
						wCompNo,
						wCageCodeIn,
						wCurDateTime,
						wBatchGuid,
						wGuid,
						wRefRid,
						wRefNo,
						wType,
						wTranType,
						wCurrCode,
						wAmount,
						wTotSetAmt = wTotSetAmt + @sRtnCapitalFAmount_Settle,
						wSourceType,
						wStatus = CASE WHEN wTotSetAmt + @sRtnCapitalFAmount_Settle = wAmount THEN 'C' ELSE 'O' END,
						wRemark,
						wCurrCode_Org,
						wFxRate,
						wCompNo_Org,
						wCageCodeIn_Org,
						wAgentCodeIn_Org,
						wAmount_Org,
						wSettleRid,
						wTotSetAmt_Org = CASE WHEN wTotSetAmt + @sRtnCapitalFAmount_Settle = wAmount THEN wAmount_Org ELSE wTotSetAmt + @sRtnCapitalFAmount_Settle / wFxRate END,
						wRollingXML,
						wTransferXML
					FROM #sRtnCapitalSource cs
					WHERE cs.RunID = @sRtnCapitalSourceIdx
					AND cs.wRefNo = @sRtnCapitalFRefNo

					INSERT INTO #sCapitalSourceFinal
					(
						RowID,
						wCompNo,
						wCageCodeIn,
						wCurDateTime,
						wBatchGuid,
						wGuid,
						wRefRid,
						wRefNo,
						wType,
						wTranType,
						wCurrCode,
						wAmount,
						wTotSetAmt,
						wSourceType,
						wStatus,
						wRemark,
						wCurrCode_Org,
						wFxRate,
						wCompNo_Org,
						wCageCodeIn_Org,
						wAgentCodeIn_Org,
						wAmount_Org,
						wSettleRid,
						wTotSetAmt_Org,
						wRollingXML,
						wTransferXML
					)					
					SELECT RowID = -1,
						wCompNo,
						wCageCodeIn,
						wCurDateTime,
						wBatchGuid,
						wGuid,
						wRefRid,
						wRefNo,
						wType = 'RTN_' + cs.wType,
						wTranType = 'CR',
						wCurrCode,
						wAmount = @sRtnCapitalFAmount_Settle,
						wTotSetAmt = 0,
						wSourceType,
						wStatus = 'C',
						wRemark,
						wCurrCode_Org,
						wFxRate,
						wCompNo_Org,
						wCageCodeIn_Org,
						wAgentCodeIn_Org,
						wAmount_Org =  CASE WHEN wTotSetAmt + @sRtnCapitalFAmount_Settle = wAmount THEN wAmount_Org ELSE wTotSetAmt + @sRtnCapitalFAmount_Settle / wFxRate END,
						wSettleRid = RowID,
						wTotSetAmt_Org = 0,
						wRollingXML,
						wTransferXML
					FROM #sRtnCapitalSource cs
					WHERE cs.RunID = @sRtnCapitalSourceIdx
					AND cs.wRefNo = @sRtnCapitalFRefNo

					SET @sRtnCapitalFAmount = @sRtnCapitalFAmount - @sRtnCapitalFAmount_Settle
					SET @sRtnCapitalSourceIdx = @sRtnCapitalSourceIdx + 1
				END

				--Recal Seq			
				UPDATE tdd SET tdd.wTranSeq = t2.SortOrder 
					FROM #sTransferModelDtl tdd
							INNER JOIN
							(SELECT ROW_NUMBER() OVER (PARTITION BY tdd.TRANID ORDER BY tdd.TRANID,tdd.DtlID,tdd.wTranSeq) AS SortOrder, 
								tdd.* 
								FROM  #sTransferModelDtl tdd 
								INNER JOIN #sRtnCapitalF rf
								ON tdd.TranID = rf.TranID
								WHERE rf.RunID = @sRtnCapitalFIdx
							) t2 ON tdd.wRowNum = t2.wRowNum;

				SET @sRtnCapitalFIdx = @sRtnCapitalFIdx + 1
			END

		END
                
					
	END


	--CheckPoint 15
	IF (SELECT COUNT(*) FROM @RunCheckPoint WHERE  CheckPointNum = 15) > 0 BEGIN
		SELECT N'解凍M 記錄' AS RecordMark, * FROM #sTransferModelDtl;
	END
	
	-----------------------------------------------------------------------------------------------------------------------------------------------------

	--2015-10-23--回M 如該M 被凍, 要加入 提凍M卡 > 存股東 -------------------------------------------------------------------------------------------------
	--如果解凍回M 則跳過
	IF (@pErrCode = 0 
	AND (SELECT COUNT(*) FROM #sTransferModelDtl WHERE wTransferType IN ('IOU','SPIOU') AND wTransferTranType = 'TO') > 0
	AND (SELECT COUNT(*) FROM #sTransferModelDtl WHERE wTransferType = 'CAPITAL' AND wTransferTranType = 'FROM' AND wType = 'F') = 0) 
	BEGIN
	
		;WITH cteFreezeIOU AS (
		SELECT wRefNo
		FROM #sTransferModelDtl tdd
		INNER JOIN dbo.eCapitalTranFreezeDtl ctf
			ON tdd.wRefNo = ctf.wIOURefNo
				AND ISNULL(wEndDate, '') = ''
		WHERE wTransferType IN ('IOU', 'SPIOU')
			AND wTransferTranType = 'TO'
		GROUP BY wRefNo)

		SELECT IDENTITY(INT) AS TmpID,tdd.wRowNum,tdd.TranID,tdd.DtlID,tdd.wRefNo,tdd.wAmount,tdd.wCurrCode,0 AS wSettleAmount,tdd.wFxRateToHKD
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
				wRemark	NVARCHAR(1500),
				wSysRemark NVARCHAR(1500)
			)

			WHILE (@sLoopStart <= @sReleaseFreezeLoopCount)
			BEGIN	

				IF OBJECT_ID('tempdb..#ReleaseFreezeSubTable') IS NOT NULL
				DROP TABLE #ReleaseFreezeSubTable
				IF OBJECT_ID('tempdb..#ReleaseFreezeUpdateTable') IS NOT NULL
				DROP TABLE #ReleaseFreezeUpdateTable

				SELECT IDENTITY(INT) AS TmpID,ctf.wAgentCodeIn,ctf.wIOUAgentCodeIn,ctf.wCurrCode,ctf.wFreezeAmt - ctf.wSettleAmt AS wFreezeAmt, 0 AS wSettleAmount 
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

				SELECT IDENTITY(INT) AS TmpID,rfst.wAgentCodeIn,ma.wAgentCode_Display,rfst.wCurrCode,SUM(rfst.wSettleAmount) AS wSettleAmount 
				,wRefNo,wFxRateToHKD
				INTO #ReleaseFreezeUpdateTable 
				FROM #ReleaseFreezeSubTable rfst 
				INNER JOIN dbo.mAgent ma 
				ON rfst.wIOUAgentCodeIn = ma.wAgentCodeIn
				WHERE rfst.wSettleAmount > 0 GROUP BY rfst.wAgentCodeIn,rfst.wCurrCode,rfst.wRefNo,rfst.wFxRateToHKD,ma.wAgentCode_Display


				-- 實際要解凍AGENT 及金額----------------------------------------------------------
				-- 需要係magentbal 搵對應COMPNO
				DECLARE @sFreezeLoopUpdateStart INT = 1;				

				WHILE (@sFreezeLoopUpdateStart <= (SELECT COUNT(*) FROM #ReleaseFreezeUpdateTable))
				BEGIN
				
					IF object_id('tempdb..#sRtnCapitalSource_iou') IS NOT NULL
					BEGIN
						DROP TABLE #sRtnCapitalSource_iou
					END

					SELECT ROW_NUMBER() OVER (ORDER BY ect.wCurDateTime) AS RunID, ectfs.RowID,
                                                                                   ectfs.wCompNo,
                                                                                   ectfs.wCageCodeIn,
                                                                                   ectfs.wCurDateTime,
                                                                                   ectfs.wBatchGuid,
                                                                                   ectfs.wGuid,
                                                                                   ectfs.wRefRid,
                                                                                   ectfs.wRefNo,
                                                                                   CASE WHEN ectfs.wType = 'CASH' THEN 'STORE_C' ELSE ectfs.wType END AS wType,
                                                                                   ectfs.wTranType,
                                                                                   ectfs.wCurrCode,
                                                                                   ectfs.wAmount,
                                                                                   ectfs.wTotSetAmt,
                                                                                   CASE WHEN ectfs.wSourceType = 'CASH' THEN 'STORE_C' ELSE ectfs.wSourceType END AS wSourceType,
                                                                                   ectfs.wStatus,
                                                                                   ectfs.wRemark,
                                                                                   ectfs.wCurrCode_Org,
                                                                                   ectfs.wFxRate,
                                                                                   ectfs.wCompNo_Org,
                                                                                   ectfs.wCageCodeIn_Org,
                                                                                   ectfs.wAgentCodeIn_Org,
                                                                                   ectfs.wAmount_Org,
                                                                                   ectfs.wSettleRid,
                                                                                   ectfs.wTotSetAmt_Org,
                                                                                   ectfs.wRollingXML,
                                                                                   ectfs.wTransferXML 
					INTO #sRtnCapitalSource_iou	
					FROM #ReleaseFreezeUpdateTable ut
					INNER JOIN dbo.eCapitalTran ect
					ON ut.wRefNo = ect.wIOURefNo
					AND ut.wAgentCodeIn = ect.wAgentCodeIn
					AND ect.wStatus = 'O'
					AND ect.wTranType = 'CS'
					AND ect.wType = 'F'
					INNER JOIN dbo.eCapitalTranFreezeSource ectfs
					ON ect.wRefNo = ectfs.wRefNo
					AND ectfs.wStatus = 'O'
					AND ectfs.wTranType = 'CS'
					WHERE ut.TmpID = @sFreezeLoopUpdateStart

					DECLARE @sRtnCapitalFAmount_iou NUMERIC(18,4)
					SELECT @sRtnCapitalFAmount_iou = wSettleAmount FROM #ReleaseFreezeUpdateTable WHERE TmpID = @sFreezeLoopUpdateStart

					DECLARE @sRtnCapitalSourceIdx_iou INT = 1, @sRtnCapitalSourceCnt_iou INT
					SELECT @sRtnCapitalSourceCnt_iou = COUNT(*) FROM #sRtnCapitalSource_iou 

					WHILE  (@sRtnCapitalSourceIdx_iou <= @sRtnCapitalSourceCnt_iou) AND (@sRtnCapitalFAmount_iou > 0)
					BEGIN
				
						DECLARE @sReleaseCompNo INT = 0,@sReleaseCageCodeIn VARCHAR(14),@sReleaseCounter VARCHAR(2);
						DECLARE @sRtnCapitalFAmount_Settle_iou NUMERIC(18,4), @sRtnCapitalFRefNo_iou VARCHAR(20)
						SELECT @sRtnCapitalFAmount_Settle_iou = wAmount - wTotSetAmt, @sRtnCapitalFRefNo_iou = wRefNo 
						, @sReleaseCompNo = wCompNo, @sReleaseCageCodeIn = wCageCodeIn, @sReleaseCounter = '1'
						FROM #sRtnCapitalSource_iou WHERE RunID = @sRtnCapitalSourceIdx_iou

						IF	@sRtnCapitalFAmount_Settle_iou > @sRtnCapitalFAmount_iou
						BEGIN 
							SET @sRtnCapitalFAmount_Settle_iou = @sRtnCapitalFAmount_iou
						END 

						IF (SELECT COUNT(*) FROM #sRtnCapitalSource_iou WHERE RunID = @sRtnCapitalSourceIdx_iou) > 0
						BEGIN

							IF((SELECT COUNT(*) FROM #ReleaseFreezeUpdateTable rfut    
							INNER JOIN @sReleaseFreezeRemark rfm
							ON rfut.wAgentCodeIn = rfm.wAgentCodeIn                   
							WHERE rfut.TmpID = @sFreezeLoopUpdateStart) = 0)
							BEGIN
								INSERT INTO @sReleaseFreezeRemark
								SELECT rfut.wAgentCodeIn,
								CONCAT(N'系統解凍 ' + @sRtnCapitalFRefNo_iou + '- ' ,rfut.wAgentCode_Display , N' 金額 ', FORMAT(@sRtnCapitalFAmount_Settle_iou / 10000,'#,##0.######'), N' 萬 ', mc.wCName),
								CONCAT(N'系統解凍 ' + @sRtnCapitalFRefNo_iou + N'- 借貸單 ' ,rfut.wRefNo , N' 金額 ', FORMAT(@sRtnCapitalFAmount_Settle_iou / 10000,'#,##0.######'), N' 萬 ', mc.wCName)
								FROM #ReleaseFreezeUpdateTable rfut
								INNER JOIN dbo.mCurrency mc
								ON rfut.wCurrCode = mc.wCurrCode
								WHERE rfut.TmpID = @sFreezeLoopUpdateStart							                         
								                          
							END  
							ELSE
							BEGIN
								UPDATE rfm SET 
								wRemark = CONCAT(wRemark,CHAR(10),N'系統解凍 ' + @sRtnCapitalFRefNo_iou + '- ' ,rfut.wAgentCode_Display , N' 金額 ', FORMAT(@sRtnCapitalFAmount_Settle_iou / 10000,'#,##0.######'), N' 萬 ', mc.wCName),
								wSysRemark = CONCAT(wRemark,CHAR(10),N'系統解凍 ' + @sRtnCapitalFRefNo_iou + N'- 借貸單 ' ,rfut.wRefNo , N' 金額 ', FORMAT(@sRtnCapitalFAmount_Settle_iou / 10000,'#,##0.######'), N' 萬 ', mc.wCName)
								FROM #ReleaseFreezeUpdateTable rfut    
								INNER JOIN @sReleaseFreezeRemark rfm
								ON rfut.wAgentCodeIn = rfm.wAgentCodeIn 
								INNER JOIN dbo.mCurrency mc
								ON rfut.wCurrCode = mc.wCurrCode                  
								WHERE rfut.TmpID = @sFreezeLoopUpdateStart 
							END  

							------------------------------------------------------------------------------------------------------------------------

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
								,wIOUType = iou.wMType
								,wMType = iou.wMType	

								,wTtlAmt = 0
								,wRefNoOrg = ''
								,wAmount_ToNew = 0
								,wTelbSessionID = ''
								,wTelebetRid = null
								,wTelebetSessionID = NULL
                                ,wCustExternalRollDtlRowID = NULL
								,wMIType = ''
								,wIsInterest = 'N'
								,wEstUnHoldDate = NULL
								FROM #ReleaseFreezeUpdateTable rfut 
								LEFT JOIN dbo.mAgentIOU iou ON rfut.wRefNo = iou.wRefNo
								WHERE rfut.TmpID = @sFreezeLoopUpdateStart;

	
							INSERT INTO #sTransferModelDtl
								SELECT wRowNum = 60000 + (SELECT wRowNum FROM #sRowNumMap WHERE wCompNo = @sReleaseCompNo AND wCageCodeIn = @sReleaseCageCodeIn AND wCounter = @sReleaseCounter AND wStoreType = 'STORE_C')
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
									,wCageCodeIn = @sReleaseCageCodeIn
									,wCounter = @sReleaseCounter
									,wAmount = @sRtnCapitalFAmount_Settle_iou
									,wPenalty = 0
									,wCurrCode = rfut.wCurrCode			
									,wFxRate = 1	
									,wFxRateToHKD = rfut.wFxRateToHKD		
									,wRefNo = @sRtnCapitalFRefNo_iou				
									,wRemark = CONCAT(N'系統解凍 ' + @sRtnCapitalFRefNo_iou + '- ' ,rfut.wAgentCode_Display , N' 金額 ', FORMAT(@sRtnCapitalFAmount_Settle_iou / 10000,'#,##0.######'), N' 萬 ', mc.wCName)		
									,wSysRemark = CONCAT(N'系統解凍 ' + @sRtnCapitalFRefNo_iou + N'- 借貸單 ' ,rfut.wRefNo , N' 金額 ', FORMAT(@sRtnCapitalFAmount_Settle_iou / 10000,'#,##0.######'), N' 萬 ', mc.wCName)
									,wLocationGrp = CASE WHEN @sReleaseCompNo = 30 THEN 'philip02' ELSE (SELECT wLocationGrp FROM dbo.mCompany WHERE wCompNo = @sReleaseCompNo) END 
									,wChipStoreType = 'STORE_C'
									,wPairNum = 60000 + (SELECT wRowNum FROM #sRowNumMap WHERE wCompNo = @sReleaseCompNo AND wCageCodeIn = @sReleaseCageCodeIn AND wCounter = @sReleaseCounter AND wStoreType = 'STORE_C') 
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
								,'' AS wSettleInstantTranNo
								,NULL AS wMonthlyRowID
								,'N' AS wIsInterest
								,'N' AS wInterestYearMth
 
							INSERT INTO #sTransferModelDtl
								SELECT wRowNum = 61000 + (SELECT wRowNum FROM #sRowNumMap WHERE wCompNo = @sReleaseCompNo AND wCageCodeIn = @sReleaseCageCodeIn AND wCounter = @sReleaseCounter AND wStoreType = 'STORE_C')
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
									,wCageCodeIn = @sReleaseCageCodeIn
									,wCounter = @sReleaseCounter	
									,wAmount = @sRtnCapitalFAmount_Settle_iou
									,wPenalty = 0
									,wCurrCode = rfut.wCurrCode			
									,wFxRate = 1	
									,wFxRateToHKD = rfut.wFxRateToHKD		
									,wRefNo = ''				
									,wRemark = CONCAT(N'系統解凍 ' + @sRtnCapitalFRefNo_iou + '- ' ,rfut.wAgentCode_Display , N' 金額 ', FORMAT(@sRtnCapitalFAmount_Settle_iou / 10000,'#,##0.######'), N' 萬 ', mc.wCName)		
									,wSysRemark = CONCAT(N'系統解凍 ' + @sRtnCapitalFRefNo_iou + N'- 借貸單 ' ,rfut.wRefNo , N' 金額 ', FORMAT(@sRtnCapitalFAmount_Settle_iou / 10000,'#,##0.######'), N' 萬 ', mc.wCName)
									,wLocationGrp = CASE WHEN @sReleaseCompNo = 30 THEN 'philip02' ELSE (SELECT wLocationGrp FROM dbo.mCompany WHERE wCompNo = @sReleaseCompNo) END
									,wChipStoreType = 'STORE_C'
									,wPairNum = 61000 + (SELECT wRowNum FROM #sRowNumMap WHERE wCompNo = @sReleaseCompNo AND wCageCodeIn = @sReleaseCageCodeIn AND wCounter = @sReleaseCounter AND wStoreType = 'STORE_C') 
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


							------------------------------------------------------------------------------------------------------------------------
							IF (SELECT COUNT(*) FROM #sRtnCapitalSource_iou WHERE RunID = @sRtnCapitalSourceIdx_iou
							AND (wCompNo != wCompNo_Org OR wCageCodeIn != wCageCodeIn_Org  OR wSourceType != 'STORE_C' OR (wCurrCode != wCurrCode_Org AND @sRateBase = 'M'))) > 0
							BEGIN
								
								DECLARE @sFreezeMthRateCurr_iou VARCHAR(3), @sFreezeMthRate_iou NUMERIC(12,4), @sFreezeDateRate_iou NUMERIC(12,4)
								
								IF	@sRateBase = 'M'
								BEGIN
									--SELECT mai.wFxRate,cc.*,mai.*
									SELECT @sFreezeMthRateCurr_iou = mai.wSourceCurrCode, @sFreezeMthRate_iou = mai.wSourceFxRate, @sFreezeDateRate_iou = cc.wFxRate
									FROM #sRtnCapitalSource_iou cs
									INNER JOIN dbo.eCapitalTran ect
									ON cs.wRefRid = ect.RowID
									INNER JOIN dbo.mAgentIOU mai
									ON ect.wIOURefNo = mai.wRefNo
									LEFT JOIN #sTransferCentreCurrList cc
									ON cc.wCurr = mai.wSourceCurrCode
									AND cc.wToCurr = cs.wCurrCode_Org
									WHERE RunID = @sRtnCapitalSourceIdx_iou 
								END

								DECLARE @sLocalToLocal CHAR(1) = 'N'

								SELECT @sLocalToLocal = CASE WHEN COUNT(*) = 1 THEN 'Y' ELSE 'N' END  
								FROM #sRtnCapitalSource_iou 
								WHERE RunID = @sRtnCapitalSourceIdx_iou AND wCompNo = wCompNo_Org AND wCageCodeIn = wCageCodeIn_Org AND wCurrCode = wCurrCode_Org AND wSourceType != 'STORE_C'
								

								INSERT INTO #sTransferModelDtl
								SELECT wRowNum = 70000 + @sLoopStart * 1000 + @sFreezeLoopUpdateStart * 100 + @sRtnCapitalSourceIdx_iou * 10 + 1
									,RunData = 'Y'
									,TranID = 70000 + @sLoopStart * 1000 + @sFreezeLoopUpdateStart * 100 + @sRtnCapitalSourceIdx_iou * 10
									,DtlID = 70000 + @sLoopStart * 1000 + @sFreezeLoopUpdateStart * 100 + @sRtnCapitalSourceIdx_iou * 10 + 1		
									,wTranSeq = 1
									,wTransferTranType = 'FROM'	
									,wTransferType = 'CHIP'	
									,RowID = 0			
									,wAgentCodeIn = (SELECT wAgentCodeIn FROM #ReleaseFreezeUpdateTable WHERE TmpID = @sFreezeLoopUpdateStart)		
									,wType = 'B'				
									,wCompNo = @sReleaseCompNo		
									,wCageCodeIn = @sReleaseCageCodeIn
									,wCounter = @sReleaseCounter
									,wAmount = @sRtnCapitalFAmount_Settle_iou
									,wPenalty = 0
									,wCurrCode = rf.wCurrCode			
									,wFxRate = CASE WHEN @sRateBase = 'M' THEN @sFreezeMthRate_iou  ELSE 1 / rf.wFxRate	END 
									,wFxRateToHKD =  (SELECT cl.wFxRate FROM #sTransferCentreCurrList cl WHERE cl.wCurr = rf.wCurrCode AND cl.wToCurr = 'HKD')			
									,wRefNo = ''				
									,wRemark = CONCAT(N'系統解凍 ' + @sRtnCapitalFRefNo_iou + '- ' ,rfut.wAgentCode_Display , N' 金額 ', FORMAT(@sRtnCapitalFAmount_Settle_iou / 10000,'#,##0.######'), N' 萬 ', mc.wCName)		
									,wSysRemark = CONCAT(N'系統解凍 ' + @sRtnCapitalFRefNo_iou + N'- 借貸單 ' ,rfut.wRefNo , N' 金額 ', FORMAT(@sRtnCapitalFAmount_Settle_iou / 10000,'#,##0.######'), N' 萬 ', mc.wCName)
									,wLocationGrp = mcc.wLocationGrp
									,wChipStoreType = 'STORE_C'
									,wPairNum = 70000 + @sLoopStart * 1000 + @sFreezeLoopUpdateStart * 100 + @sRtnCapitalSourceIdx_iou * 10 
								FROM #ReleaseFreezeUpdateTable rfut
								INNER JOIN #sRtnCapitalSource_iou rf
								ON 1=1
								INNER JOIN dbo.mCurrency mc
								ON rfut.wCurrCode = mc.wCurrCode
								INNER JOIN mCompany mcc 
								ON @pCompNo = mcc.wCompNo
								WHERE rfut.TmpID = @sFreezeLoopUpdateStart
								AND rf.RunID = @sRtnCapitalSourceIdx_iou

								INSERT INTO #sTransferModelDtl
								SELECT wRowNum = 70000 + @sLoopStart * 1000 + @sFreezeLoopUpdateStart * 100 + @sRtnCapitalSourceIdx_iou * 10 + 2
									,RunData = 'Y'
									,TranID = 70000 + @sLoopStart * 1000 + @sFreezeLoopUpdateStart * 100 + @sRtnCapitalSourceIdx_iou * 10 + CASE WHEN @sLocalToLocal = 'Y' THEN 1 ELSE 0 END 
									,DtlID = 70000 + @sLoopStart * 1000 + @sFreezeLoopUpdateStart * 100 + @sRtnCapitalSourceIdx_iou * 10 + 2		
									,wTranSeq = 2
									,wTransferTranType = 'TO'	
									,wTransferType = 'CHIP'	
									,RowID = 0			
									,wAgentCodeIn = (SELECT wAgentCodeIn FROM #ReleaseFreezeUpdateTable WHERE TmpID = @sFreezeLoopUpdateStart)		
									,wType = 'B'				
									,wCompNo = rf.wCompNo_Org			
									,wCageCodeIn = rf.wCageCodeIn_Org
									,wCounter = @pCounter
									,wAmount = CASE WHEN @sRateBase = 'M' 
											--如果月匯 而又3隻貨幣 KRW <> HKD <> CNY 
										--KRW <> HKD 月匯
										--HKD <> CNY 日匯
										THEN ROUND(@sRtnCapitalFAmount_Settle_iou * @sFreezeMthRate_iou ,0)   
										--用凍結時匯率
										--THEN CASE WHEN rf.wTotSetAmt + @sRtnCapitalFAmount_Settle_iou = rf.wAmount THEN rf.wAmount_Org - rf.wTotSetAmt_Org ELSE ROUND(@sRtnCapitalFAmount_Settle_iou / rf.wFxRate,0) END 
										ELSE @sRtnCapitalFAmount_Settle_iou END 
									,wPenalty = 0
									,wCurrCode =  CASE WHEN @sRateBase = 'M' 
										THEN @sFreezeMthRateCurr_iou
										ELSE rf.wCurrCode END 
									,wFxRate = 1	
									,wFxRateToHKD = CASE WHEN @sRateBase = 'M'
										THEN (SELECT cl.wFxRate FROM #sTransferCentreCurrList cl WHERE cl.wCurr = @sFreezeMthRateCurr_iou AND cl.wToCurr = 'HKD')	
										ELSE (SELECT cl.wFxRate FROM #sTransferCentreCurrList cl WHERE cl.wCurr = rf.wCurrCode AND cl.wToCurr = 'HKD')	END
									,wRefNo = ''				
									,wRemark = CONCAT(N'系統解凍 ' + @sRtnCapitalFRefNo_iou + '- ' ,rfut.wAgentCode_Display , N' 金額 ', FORMAT(@sRtnCapitalFAmount_Settle_iou / 10000,'#,##0.######'), N' 萬 ', mc.wCName)		
									,wSysRemark = CONCAT(N'系統解凍 ' + @sRtnCapitalFRefNo_iou + N'- 借貸單 ' ,rfut.wRefNo , N' 金額 ', FORMAT(@sRtnCapitalFAmount_Settle_iou / 10000,'#,##0.######'), N' 萬 ', mc.wCName)
									,wLocationGrp = mcc.wLocationGrp
									,wChipStoreType = rf.wSourceType
									,wPairNum = 70000 + @sLoopStart * 1000 + @sFreezeLoopUpdateStart * 100 + @sRtnCapitalSourceIdx_iou * 10 
								FROM #ReleaseFreezeUpdateTable rfut
								INNER JOIN #sRtnCapitalSource_iou rf
								ON 1=1
								INNER JOIN dbo.mCurrency mc
								ON rfut.wCurrCode = mc.wCurrCode
								INNER JOIN mCompany mcc 
								ON wCompNo_Org = mcc.wCompNo
								WHERE rfut.TmpID = @sFreezeLoopUpdateStart
								AND rf.RunID = @sRtnCapitalSourceIdx_iou

								INSERT INTO #sChipTranDtl
								SELECT 70000 + @sLoopStart * 1000 + @sFreezeLoopUpdateStart * 100 + @sRtnCapitalSourceIdx_iou * 10 + 2 AS DtlID
									,rf.wSourceType AS wStoreType
									,NULL AS wIOURefNo
									,'0' AS wTtlAmt
									,NULL AS wTtlAmt
									,0 AS wCashChip_ToNew	
									,'' AS wSettleInstantTranNo
									,NULL AS wMonthlyRowID
									,'N' AS wIsInterest
									,'N' AS wInterestYearMth
								FROM #sRtnCapitalSource_iou rf
								INNER JOIN mCompany mc 
								ON rf.wCompNo_Org = mc.wCompNo
								WHERE rf.RunID = @sRtnCapitalSourceIdx_iou

							END

							INSERT INTO #sCapitalSourceFinal
							(
								RowID,
								wCompNo,
								wCageCodeIn,
								wCurDateTime,
								wBatchGuid,
								wGuid,
								wRefRid,
								wRefNo,
								wType,
								wTranType,
								wCurrCode,
								wAmount,
								wTotSetAmt,
								wSourceType,
								wStatus,
								wRemark,
								wCurrCode_Org,
								wFxRate,
								wCompNo_Org,
								wCageCodeIn_Org,
								wAgentCodeIn_Org,
								wAmount_Org,
								wSettleRid,
								wTotSetAmt_Org,
								wRollingXML,
								wTransferXML
							)					
							SELECT RowID,
								wCompNo,
								wCageCodeIn,
								wCurDateTime,
								wBatchGuid,
								wGuid,
								wRefRid,
								wRefNo,
								wType,
								wTranType,
								wCurrCode,
								wAmount,
								wTotSetAmt = wTotSetAmt + @sRtnCapitalFAmount_Settle_iou,
								wSourceType,
								wStatus = CASE WHEN wTotSetAmt + @sRtnCapitalFAmount_Settle_iou = wAmount THEN 'C' ELSE 'O' END,
								wRemark,
								wCurrCode_Org,
								wFxRate,
								wCompNo_Org,
								wCageCodeIn_Org,
								wAgentCodeIn_Org,
								wAmount_Org,
								wSettleRid,
								wTotSetAmt_Org = CASE WHEN wTotSetAmt + @sRtnCapitalFAmount_Settle_iou = wAmount THEN wAmount_Org ELSE wTotSetAmt + @sRtnCapitalFAmount_Settle_iou / wFxRate END,
								wRollingXML,
								wTransferXML
							FROM #sRtnCapitalSource_iou cs
							WHERE cs.RunID = @sRtnCapitalSourceIdx_iou

							INSERT INTO #sCapitalSourceFinal
							(
								RowID,
								wCompNo,
								wCageCodeIn,
								wCurDateTime,
								wBatchGuid,
								wGuid,
								wRefRid,
								wRefNo,
								wType,
								wTranType,
								wCurrCode,
								wAmount,
								wTotSetAmt,
								wSourceType,
								wStatus,
								wRemark,
								wCurrCode_Org,
								wFxRate,
								wCompNo_Org,
								wCageCodeIn_Org,
								wAgentCodeIn_Org,
								wAmount_Org,
								wSettleRid,
								wTotSetAmt_Org,
								wRollingXML,
								wTransferXML
							)					
							SELECT RowID = -1,
								wCompNo,
								wCageCodeIn,
								wCurDateTime,
								wBatchGuid,
								wGuid,
								wRefRid,
								wRefNo,
								wType = 'RTN_' + cs.wType,
								wTranType = 'CR',
								wCurrCode,
								wAmount = @sRtnCapitalFAmount_Settle_iou,
								wTotSetAmt = 0,
								wSourceType,
								wStatus = 'C',
								wRemark,
								wCurrCode_Org,
								wFxRate,
								wCompNo_Org,
								wCageCodeIn_Org,
								wAgentCodeIn_Org,
								wAmount_Org =  CASE WHEN wTotSetAmt + @sRtnCapitalFAmount_Settle_iou = wAmount THEN wAmount_Org ELSE wTotSetAmt + @sRtnCapitalFAmount_Settle_iou / wFxRate END,
								wSettleRid = RowID,
								wTotSetAmt_Org = 0,
								wRollingXML,
								wTransferXML
							FROM #sRtnCapitalSource_iou cs
							WHERE cs.RunID = @sRtnCapitalSourceIdx_iou

						END

						SET @sRtnCapitalFAmount_iou = @sRtnCapitalFAmount_iou - @sRtnCapitalFAmount_Settle_iou
						SET @sRtnCapitalSourceIdx_iou = @sRtnCapitalSourceIdx_iou + 1
					END
		
					--Recal Seq			
					UPDATE tdd SET tdd.wTranSeq = t2.SortOrder 
						FROM #sTransferModelDtl tdd
								INNER JOIN
								(SELECT ROW_NUMBER() OVER (PARTITION BY tdd.TRANID ORDER BY tdd.TRANID,tdd.DtlID,tdd.wTranSeq) AS SortOrder, 
									tdd.* 
									FROM  #sTransferModelDtl tdd 
									WHERE TranID = 70000 + @sFreezeLoopUpdateStart * 100 + @sRtnCapitalSourceIdx_iou * 10										  
								) t2 ON tdd.wRowNum = t2.wRowNum;





					----Counter 為零表示成個CAGE 唔要
					--DECLARE	@sTmpExcludeComp_Freeze TABLE (wCompNo INT, wCageCodeIn VARCHAR(14), wCounter VARCHAR(2))
					--DECLARE @sReleaseCompNo INT = 0,@sReleaseCageCodeIn VARCHAR(14),@sReleaseCounter VARCHAR(2);

					--DELETE FROM @sTmpExcludeComp_Freeze

					--SET @sAgentLineGrp = (SELECT ISNULL(wLineGrp,'') FROM mAgent WHERE wAgentCodeIn = (SELECT TOP 1 wAgentCodeIn FROM #ReleaseFreezeUpdateTable WHERE TmpID = @sFreezeLoopUpdateStart ));
										
					--INSERT INTO @sTmpExcludeComp_Freeze
					--	SELECT wCompNo, wCageCodeIn, '0' AS wCounter FROM
					--		(SELECT	clg.wCompNo, clg.wCageCodeIn, clg.wLineGrp, clg.wCounterExcludeLineGrp,
					--			wHasRight = CASE 
    	--										-- CASE 1  太陽城情況, 
     --   										--	1, 因部份內容存卡wLineGrp = '', 但內容存卡太陽城有full access
     --   										--	2, Agent的線頭於該場有櫃檯, 無權限
     --   										-- CASE 2  外線情況
     --   										--  1, Agent Line Grp一定要用User一樣,
					--							--	2, 讓場地要有外櫃counter
     --   										WHEN @sUserLineGrp = '' AND (@sAgentLineGrp != '' AND ',' + clg.wCounterExcludeLineGrp + ',' LIKE '%,' + @sAgentLineGrp + ',%') THEN 'N' 
					--							WHEN @sUserLineGrp != '' AND @sUserLineGrp = @sAgentLineGrp AND ',' + clg.wCounterExcludeLineGrp + ',' NOT LIKE '%,' + @sUserLineGrp + ',%' THEN 'N'
					--							ELSE 'Y' 
     --       								END
					--		FROM mCompanyLineGrp clg
					--		WHERE clg.wHaveCounter = 1
					--	 		AND	clg.wExpireYearMth = ''
					--			AND	wLineGrp = '') AS HasRight
					--	WHERE wHasRight = 'N';
					
					--INSERT INTO @sTmpExcludeComp_Freeze
					--	SELECT ab.wCompNo,ab.wCageCodeIn,ab.wCounter FROM dbo.mAgentBal ab
					--	INNER JOIN #ReleaseFreezeUpdateTable rfut 
					--	ON ab.wAgentCodeIn = rfut.wAgentCodeIn
					--	AND ab.wCurrCode = rfut.wCurrCode
					--	WHERE ab.wFreezeAmt <= 0 
					--	AND ab.wCageCodeIn NOT IN (SELECT wCageCodeIn FROM @sTmpExcludeComp_Freeze WHERE wCounter = '0')
					--	AND rfut.TmpID = @sFreezeLoopUpdateStart

					---- Set SettleAmt
					--SELECT @sTmpSettleAmt = wSettleAmount FROM #ReleaseFreezeUpdateTable WHERE TmpID = @sFreezeLoopUpdateStart

					--WHILE (@sTmpSettleAmt > 0)
					--BEGIN
                    
					--	SELECT TOP 1 @sReleaseCompNo = ab.wCompNo 
					--	, @sReleaseCageCodeIn = ab.wCageCodeIn
					--	, @sReleaseCounter = ab.wCounter
					--	, @sReleaseAmount = ISNULL(CASE WHEN wFreezeAmt >= @sTmpSettleAmt THEN @sTmpSettleAmt ELSE wFreezeAmt END,0) 			
					--	FROM dbo.mAgentBal ab
					--	INNER JOIN #ReleaseFreezeUpdateTable rfut 
					--	ON ab.wAgentCodeIn = rfut.wAgentCodeIn
					--	AND ab.wCurrCode = rfut.wCurrCode
					--	WHERE ab.wCageCodeIn NOT IN (SELECT wCageCodeIn FROM @sTmpExcludeComp_Freeze WHERE wCounter = '0')
					--	AND ab.wCageCodeIn + '_' + ab.wCounter NOT IN (SELECT wCageCodeIn + '_' + ab.wCounter FROM @sTmpExcludeComp_Freeze WHERE wCounter != '0')
					--	AND rfut.TmpID = @sFreezeLoopUpdateStart
					--	ORDER BY ab.wFreezeAmt desc											

					--	IF (@sReleaseCompNo > 0)
					--	BEGIN 

					--		IF((SELECT COUNT(*) FROM #ReleaseFreezeUpdateTable rfut    
					--		INNER JOIN @sReleaseFreezeRemark rfm
					--		ON rfut.wAgentCodeIn = rfm.wAgentCodeIn                   
					--		WHERE rfut.TmpID = @sFreezeLoopUpdateStart) = 0)
					--		BEGIN
					--			INSERT INTO @sReleaseFreezeRemark
					--			SELECT rfut.wAgentCodeIn,
					--			CONCAT(N'系統解凍 - ' ,rfut.wAgentCode_Display , N' 金額 ', FORMAT(@sReleaseAmount / 10000,'#,##0.######'), N' 萬 ', mc.wCName),
					--			CONCAT(N'系統解凍 - 借貸單 ' ,rfut.wRefNo , N' 金額 ', FORMAT(@sReleaseAmount / 10000,'#,##0.######'), N' 萬 ', mc.wCName)
					--			FROM #ReleaseFreezeUpdateTable rfut
					--			INNER JOIN dbo.mCurrency mc
					--			ON rfut.wCurrCode = mc.wCurrCode
					--			WHERE rfut.TmpID = @sFreezeLoopUpdateStart							                         
								                          
					--		END  
					--		ELSE
					--		BEGIN
					--			UPDATE rfm SET 
					--			wRemark = CONCAT(wRemark,CHAR(10),N'系統解凍 - ' ,rfut.wAgentCode_Display , N' 金額 ', FORMAT(@sReleaseAmount / 10000,'#,##0.######'), N' 萬 ', mc.wCName),
					--			wSysRemark = CONCAT(wRemark,CHAR(10),N'系統解凍 - 借貸單 ' ,rfut.wRefNo , N' 金額 ', FORMAT(@sReleaseAmount / 10000,'#,##0.######'), N' 萬 ', mc.wCName)
					--			FROM #ReleaseFreezeUpdateTable rfut    
					--			INNER JOIN @sReleaseFreezeRemark rfm
					--			ON rfut.wAgentCodeIn = rfm.wAgentCodeIn 
					--			INNER JOIN dbo.mCurrency mc
					--			ON rfut.wCurrCode = mc.wCurrCode                  
					--			WHERE rfut.TmpID = @sFreezeLoopUpdateStart 
					--		END               

					--		INSERT INTO #sCapitalTranDtl
					--		SELECT (SELECT COUNT(1) FROM #sTransferModelDtl) + 100 AS DtlID
					--			,wOperateRefNo = ''
					--			,wForeignRefNo = ''
					--			,wBPlayRefNo = ''					
					--			,wForeignTourNo	= ''

					--			,wOrgDate = ''
					--			,wInsertDate = ''
					--			,wDayIssueInterest = ''	
							
					--			,wRate = 0

					--			,wIOURefNo = rfut.wRefNo
					--			,wIOURid = iou.wRefRID
					--			,wIOUType = iou.wMType
					--			,wMType = iou.wMType	

					--			,wTtlAmt = 0
					--			,wRefNoOrg = ''
					--			,wAmount_ToNew = 0
					--			,wTelbSessionID = ''
					--			,wTelebetRid = null
					--			,wTelebetSessionID = NULL
     --                           ,wCustExternalRollDtlRowID = NULL
					--			,wMIType = ''
					--			FROM #ReleaseFreezeUpdateTable rfut 
					--			LEFT JOIN dbo.mAgentIOU iou ON rfut.wRefNo = iou.wRefNo
					--			WHERE rfut.TmpID = @sFreezeLoopUpdateStart;

	
					--		INSERT INTO #sTransferModelDtl
					--			SELECT wRowNum = 60000 + (SELECT wRowNum FROM #sRowNumMap WHERE wCompNo = @sReleaseCompNo AND wCageCodeIn = @sReleaseCageCodeIn AND wCounter = @sReleaseCounter AND wStoreType = 'STORE_C')
					--				,RunData = 'Y'
					--				,TranID = 200 + @sLoopStart * 10 + @sFreezeLoopUpdateStart 
					--				,DtlID = (SELECT COUNT(1) FROM #sTransferModelDtl) + 100		
					--				,wTranSeq = 100
					--				,wTransferTranType = 'FROM'	
					--				,wTransferType = 'CAPITAL'	
					--				,RowID = 0			
					--				,wAgentCodeIn = rfut.wAgentCodeIn		
					--				,wType = 'F'				
					--				,wCompNo = @sReleaseCompNo	
					--				,wCageCodeIn = @sReleaseCageCodeIn
					--				,wCounter = @sReleaseCounter
					--				,wAmount = @sReleaseAmount
					--				,wPenalty = 0
					--				,wCurrCode = rfut.wCurrCode			
					--				,wFxRate = 1	
					--				,wFxRateToHKD = rfut.wFxRateToHKD		
					--				,wRefNo = ''				
					--				,wRemark = CONCAT(N'系統解凍 - ' ,rfut.wAgentCode_Display , N' 金額 ', FORMAT(@sReleaseAmount / 10000,'#,##0.######'), N' 萬 ', mc.wCName)		
					--				,wSysRemark = CONCAT(N'系統解凍 - 借貸單 ' ,rfut.wRefNo , N' 金額 ', FORMAT(@sReleaseAmount / 10000,'#,##0.######'), N' 萬 ', mc.wCName)
					--				,wLocationGrp = CASE WHEN @sReleaseCompNo = 30 THEN 'philip02' ELSE (SELECT wLocationGrp FROM dbo.mCompany WHERE wCompNo = @sReleaseCompNo) END 
					--				,wChipStoreType = 'STORE_C'
					--				,wPairNum = 60000 + (SELECT wRowNum FROM #sRowNumMap WHERE wCompNo = @sReleaseCompNo AND wCageCodeIn = @sReleaseCageCodeIn AND wCounter = @sReleaseCounter AND wStoreType = 'STORE_C') 
					--			FROM #ReleaseFreezeUpdateTable rfut
					--			INNER JOIN dbo.mCurrency mc
					--			ON rfut.wCurrCode = mc.wCurrCode
					--			WHERE rfut.TmpID = @sFreezeLoopUpdateStart;
								

					--		INSERT INTO #sChipTranDtl
					--		SELECT (SELECT COUNT(*) FROM #sTransferModelDtl) + 100 AS DtlID
					--			,'STORE_C' AS wStoreType
					--			,NULL AS wIOURefNo
					--			,'0' AS wTtlAmt
					--			,NULL AS wTtlAmt
					--			,0 AS wCashChip_ToNew	
					--			,'' AS wSettleInstantTranNo
					--			,NULL AS wMonthlyRowID
					--			,'N' AS wIsInterest
					--			,'N' AS wInterestYearMth
 
					--		INSERT INTO #sTransferModelDtl
					--			SELECT wRowNum = 61000 + (SELECT wRowNum FROM #sRowNumMap WHERE wCompNo = @sReleaseCompNo AND wCageCodeIn = @sReleaseCageCodeIn AND wCounter = @sReleaseCounter AND wStoreType = 'STORE_C')
					--				,RunData = 'Y'
					--				,TranID = 200 + @sLoopStart * 10 + @sFreezeLoopUpdateStart 
					--				,DtlID = (SELECT COUNT(1) FROM #sTransferModelDtl) + 100		
					--				,wTranSeq = 101
					--				,wTransferTranType = 'TO'	
					--				,wTransferType = 'CHIP'	
					--				,RowID = 0			
					--				,wAgentCodeIn = rfut.wAgentCodeIn		
					--				,wType = 'B'				
					--				,wCompNo = @sReleaseCompNo		
					--				,wCageCodeIn = @sReleaseCageCodeIn
					--				,wCounter = @sReleaseCounter	
					--				,wAmount = @sReleaseAmount
					--				,wPenalty = 0
					--				,wCurrCode = rfut.wCurrCode			
					--				,wFxRate = 1	
					--				,wFxRateToHKD = rfut.wFxRateToHKD		
					--				,wRefNo = ''				
					--				,wRemark = CONCAT(N'系統解凍 - ' ,rfut.wAgentCode_Display , N' 金額 ', FORMAT(@sReleaseAmount / 10000,'#,##0.######'), N' 萬 ', mc.wCName)		
					--				,wSysRemark = CONCAT(N'系統解凍 - 借貸單 ' ,rfut.wRefNo , N' 金額 ', FORMAT(@sReleaseAmount / 10000,'#,##0.######'), N' 萬 ', mc.wCName)
					--				,wLocationGrp = CASE WHEN @sReleaseCompNo = 30 THEN 'philip02' ELSE (SELECT wLocationGrp FROM dbo.mCompany WHERE wCompNo = @sReleaseCompNo) END
					--				,wChipStoreType = 'STORE_C'
					--				,wPairNum = 61000 + (SELECT wRowNum FROM #sRowNumMap WHERE wCompNo = @sReleaseCompNo AND wCageCodeIn = @sReleaseCageCodeIn AND wCounter = @sReleaseCounter AND wStoreType = 'STORE_C') 
					--			FROM #ReleaseFreezeUpdateTable rfut
					--			INNER JOIN dbo.mCurrency mc
					--			ON rfut.wCurrCode = mc.wCurrCode
					--			WHERE rfut.TmpID = @sFreezeLoopUpdateStart;

		
					--		--Recal Seq			
					--		UPDATE tdd SET tdd.wTranSeq = t2.SortOrder 
					--			FROM #sTransferModelDtl tdd
					--				 INNER JOIN
					--					(SELECT ROW_NUMBER() OVER (PARTITION BY tdd.TRANID ORDER BY tdd.TRANID,tdd.DtlID,tdd.wTranSeq) AS SortOrder, 
					--						tdd.* 
					--					 FROM  #sTransferModelDtl tdd 
					--					 WHERE TranID = 200 + @sLoopStart * 10 + @sFreezeLoopUpdateStart										  
					--					) t2 ON tdd.wRowNum = t2.wRowNum;

					--		INSERT INTO @sTmpExcludeComp_Freeze VALUES (@sReleaseCompNo,@sReleaseCageCodeIn,@sReleaseCounter);
					--		SET @sTmpSettleAmt = @sTmpSettleAmt - @sReleaseAmount;

					--	END
					--	ELSE
					--	BEGIN                        
					--		--END LOOP
					--		--Not enough Credit
					--		SET @sTmpSettleAmt = 0;
					--		SET @pErrCode = 10000031;
					--		SET @pErrMsg = N'餘額不足以解凍';
					--	END                   
						
					--END

					SET @sFreezeLoopUpdateStart = @sFreezeLoopUpdateStart + 1;

				END
				
				SET @sLoopStart = @sLoopStart + 1 ;
								
			END
  

			-- Reset Release Freeze Remark          
			UPDATE tdd SET
			wRemark = rfm.wRemark
			,wSysRemark = rfm.wSysRemark			          
			FROM #sTransferModelDtl tdd
			INNER JOIN @sReleaseFreezeRemark rfm
			ON tdd.wAgentCodeIn = rfm.wAgentCodeIn 
			WHERE TranID > 200 AND TranID < 300 AND wTransferTranType = 'TO' AND wTransferType = 'CHIP' AND wType = 'B'

			UPDATE tdd SET
			wRemark = rfm.wRemark
			,wSysRemark = rfm.wSysRemark			          
			FROM #sTransferModelDtl tdd
			INNER JOIN @sReleaseFreezeRemark rfm
			ON tdd.wAgentCodeIn = rfm.wAgentCodeIn 
			WHERE TranID > 70000 AND TranID < 79000 AND wTransferTranType = 'TO' AND wTransferType = 'CHIP' AND wType = 'B'

		END          

	END
	

	--2015-09-24----------------------------------Update Location Grp----------------------------------------------
	
	UPDATE tdd SET wLocationGrp = CASE WHEN tdd.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END FROM #sTransferModelDtl tdd INNER JOIN dbo.mCompany mc ON tdd.wCompNo = mc.wCompNo WHERE tdd.wCompNo > 0								
	
	------------------------------------Update wChipStoreType to Win in not same locaitongrp and not Repayment----First Time---------------------------------------------
	
	UPDATE tdd1 SET wChipStoreType = CASE WHEN @sCanUseDiscountChip = 'Y' THEN 'CHIP_DIS' WHEN @sNewFirst = 'Y' THEN 'WIN_C_N' ELSE 'WIN_C' END 
	FROM #sTransferModelDtl tdd1 
	INNER JOIN 
	(SELECT TranID,wLocationGrp,wCurrCode FROM #sTransferModelDtl WHERE wTransferTranType = 'TO' AND wTransferType NOT IN ('IOU','SPIOU') GROUP BY TranID,wLocationGrp,wCurrCode) tdd2 ON tdd1.TranID = tdd2.TranID			
	WHERE wCompNo != 0 AND wTransferTranType = 'FROM' AND wTransferType = 'CHIP' AND tdd1.wChipStoreType NOT IN ('WIN_C_N','WIN_C','WIN_N','WIN') AND (tdd1.wLocationGrp != tdd2.wLocationGrp OR tdd1.wCurrCode != tdd2.wCurrCode) AND @sDiffCurrRtnMRate = 'N' AND @sFixStoreType = 'N'
	AND @sWithStore = 'N'
	AND tdd1.TranID NOT BETWEEN 70000 AND 79000

	--Checking Part 2--------------------------------------------------------------------------------------------------------------------------------------------------------------

	--8. Check wAgentCodeIn
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 10000018 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN N'資料錯誤 - 沒有戶口號碼' ELSE '' END
		FROM #sTransferModelDtl
		WHERE ISNULL(wAgentCodeIn,'') = '';
	END

	--9. Check LocationGrp more than one in one Tran in 'TO' Record
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = 10000019 
			  ,@pErrMsg = N'資料錯誤 - 收款 地區 多於一個' 
		FROM (SELECT DISTINCT TranID,wLocationGrp FROM #sTransferModelDtl WHERE wTransferTranType = 'TO' 
		AND TranID NOT BETWEEN 200 AND 300 
		AND TranID NOT BETWEEN 70000 AND 71000) ttd
		GROUP BY TranID
		HAVING COUNT(wLocationGrp) > 1

	END
  
  	--10. Check wCurrCode more than one in one Tran in 'TO' Record
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = 10000020 
			  ,@pErrMsg = N'資料錯誤 - 收款 貨幣 多於一個'
		FROM (SELECT DISTINCT TranID,wCurrCode FROM #sTransferModelDtl WHERE wTransferTranType = 'TO'
		AND TranID NOT BETWEEN 70000 AND 71000) ttd
		GROUP BY TranID
		Having COUNT(wCurrCode) > 1
	END  

	--11. Check wCurrCode missing
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 10000021 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN N'資料錯誤 - 沒有貨幣' ELSE '' END
		FROM #sTransferModelDtl WHERE ISNULL(wCurrCode,'') = ''
	END  

	--12. Check wFxRate missing
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 10000022 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN N'資料錯誤 - 沒有貨幣兌換率' ELSE '' END
		FROM #sTransferModelDtl WHERE ISNULL(wFxRate,0) = 0 OR ISNULL(wFxRateToHKD,0) = 0
	END  

	--13. Check wAmount missing
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 10000023 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN N'資料錯誤 - 金額必須大於0' ELSE '' END
		FROM #sTransferModelDtl WHERE wTransferType != 'CHIP' AND wType != 'I' AND (ISNULL(wAmount + wPenalty,0) < 1 OR ISNULL(wAmount,0) < 0 OR ISNULL(wPenalty,0) < 0)
	END  

	--14. Check Cash out must be same CompNo
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 10000024 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN N'資料錯誤 - 不能於所在場館外作現金提款' ELSE '' END
		FROM #sTransferModelDtl WHERE wTransferType = 'CASH' AND wTransferTranType = 'TO' AND (wCompNo != @pCompNo OR wCageCodeIn != @pCageCodeIn OR wCounter != @pCounter)
		AND ((SELECT COUNT(1) FROM #sTransferModelDtl WHERE wTransferType = 'IOUSTORE') = 0)
		AND TranID NOT BETWEEN 70000 AND 71000
	END  

	--15. Check Capital GroupMarker AgentExt wIsExtGrp
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 10000025 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN N'該戶口不是外團 - 不能使用團M' ELSE '' END
		FROM #sTransferModelDtl tdd 
		INNER JOIN dbo.mAgentExt mae
		ON tdd.wAgentCodeIn = mae.wAgentCodeIn
		AND ISNULL(mae.wIsExtGrp,'N') = 'N'
		WHERE tdd.wTransferType = 'CAPITAL' AND tdd.wType = 'G'
	END 
		

	--調整指定公司提款 先取STORE 後取WIN (存卡ONLY)------------------------------------------------------------------
	--指定公司STORE 錢不足不處理,SetChipTran 會檢查可負數
	--6個類型需要以先後次序扣	

	--提凍卡回M 唔洗計算 直接用STORE_C

	--2021-01-12 12袋
	--@sCanUseOld = 可以用舊數
	--@sNewFirst = 用新錢先
	IF @pErrCode = 0 
	AND (SELECT COUNT(*) FROM #sTransferModelDtl WHERE wTransferType = 'CAPITAL' AND wTransferTranType = 'FROM' AND wType = 'F' AND TranID NOT BETWEEN 200 AND 300) = 0
	BEGIN

		SELECT IDENTITY(INT) AS TmpID,tdd1.wRowNum,tdd1.TranID,tdd1.DtlID,tdd1.wAgentCodeIn
		,tdd1.wCompNo,tdd1.wCageCodeIn,tdd1.wCounter
		,tdd1.wCurrCode,tdd1.wAmount,tdd1.wChipStoreType,tdd2.wLocationGrp, sst.wSeqNo AS wStartSeq
		,CASE WHEN tdd1.wLocationGrp = tdd2.wLocationGrp THEN 'N' ELSE 'Y' END AS wOverSea

		INTO #AdjustStoreTypeTable 

		FROM #sTransferModelDtl tdd1 
		INNER JOIN 
		(SELECT TranID,wLocationGrp FROM #sTransferModelDtl WHERE wTransferTranType = 'TO' GROUP BY TranID,wLocationGrp) tdd2 ON tdd1.TranID = tdd2.TranID
		INNER JOIN @sSeqTable sst
			ON sst.wOverSea = CASE WHEN tdd1.wLocationGrp = tdd2.wLocationGrp THEN 'N' ELSE 'Y' END
			AND tdd1.wChipStoreType = sst.wStoreType
		WHERE tdd1.wCompNo != 0 AND tdd1.wTransferTranType = 'FROM' AND tdd1.wTransferType = 'CHIP' AND tdd1.wType = 'B' 

		---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

		--加入同一條TRAN 的存卡數
		;WITH cteAgentBal AS (
			SELECT 
			tdd.wAgentCodeIn
			,tdd.wCompNo
			,tdd.wCageCodeIn
			,tdd.wCounter
			,tdd.wCurrCode
			,tdd.wAmount AS wStoreCashChip
			,0 AS wMthInterestAmt
			,0 AS wCapitalAmt
			,0 AS wForeignCapitalAmt
			,0 AS wFreezeAmt
			,0 AS wYellowAmt
			,0 AS wOperateAmt
			,0 AS wHoldChipAmt
			,0 AS wGroupMarkerAmt
			,0 AS wStoreChip
			,CASE WHEN tdd.wChipStoreType IN ('WIN_R','STORE_C','STORE_CC','STORE_CH','WIN_R_N','STORE_C_N','STORE_CC_N','STORE_CH_N') THEN tdd.wAmount ELSE 0 end AS wChip_Store
			,CASE WHEN tdd.wChipStoreType IN ('WIN_C','WIN','WIN_C_N','WIN_N') THEN tdd.wAmount ELSE 0 end AS wChip_Win
			,'' AS wLineGrp
			,CASE WHEN tdd.wChipStoreType = 'STORE_C' THEN tdd.wAmount ELSE 0 end AS wChip_S_Cash
			,CASE WHEN tdd.wChipStoreType = 'STORE_CC' THEN tdd.wAmount ELSE 0 end AS wChip_S_CashChip
			,CASE WHEN tdd.wChipStoreType = 'STORE_CH' THEN tdd.wAmount ELSE 0 end AS wChip_S_Cheque
			,CASE WHEN tdd.wChipStoreType = 'WIN_R' THEN tdd.wAmount ELSE 0 end AS wChip_W_Remittance
			,CASE WHEN tdd.wChipStoreType = 'WIN_C' THEN tdd.wAmount ELSE 0 end AS wChip_W_Comm
			,CASE WHEN tdd.wChipStoreType = 'WIN' THEN tdd.wAmount ELSE 0 end AS wChip_W_Win
			,CASE WHEN tdd.wChipStoreType = 'STORE_C_N' THEN tdd.wAmount ELSE 0 end AS wChip_S_Cash_New
			,CASE WHEN tdd.wChipStoreType = 'STORE_CC_N' THEN tdd.wAmount ELSE 0 end AS wChip_S_CashChip_New
			,CASE WHEN tdd.wChipStoreType = 'STORE_CH_N' THEN tdd.wAmount ELSE 0 end AS wChip_S_Cheque_New
			,CASE WHEN tdd.wChipStoreType = 'WIN_R_N' THEN tdd.wAmount ELSE 0 end AS wChip_W_Remittance_New
			,CASE WHEN tdd.wChipStoreType = 'WIN_C_N' THEN tdd.wAmount ELSE 0 end AS wChip_W_Comm_New
			,CASE WHEN tdd.wChipStoreType = 'WIN_N' THEN tdd.wAmount ELSE 0 end AS wChip_W_Win_New
			,CASE WHEN tdd.wChipStoreType = 'CHIP_DIS' THEN tdd.wAmount ELSE 0 end AS wChip_Discount
			FROM #AdjustStoreTypeTable at
			INNER JOIN #sTransferModelDtl tdd 
			ON at.wAgentCodeIn = tdd.wAgentCodeIn
			AND at.TranID > tdd.TranID
			AND tdd.wTransferTranType = 'TO'
			AND tdd.wTransferType = 'CHIP'
			AND tdd.wCurrCode = at.wCurrCode
			
			UNION ALL 

			SELECT ab.wAgentCodeIn,
                   ab.wCompNo,
                   ab.wCageCodeIn,
                   ab.wCounter,
                   ab.wCurrCode,
                   ab.wStoreCashChip,
                   ab.wMthInterestAmt,
                   ab.wCapitalAmt,
                   ab.wForeignCapitalAmt,
                   ab.wFreezeAmt,
                   ab.wYellowAmt,
                   ab.wOperateAmt,
                   ab.wHoldChipAmt,
                   ab.wGroupMarkerAmt,
                   ab.wStoreChip,
                   ab.wChip_Store,
                   ab.wChip_Win,
                   ab.wLineGrp,
                   ab.wChip_S_Cash,
                   ab.wChip_S_CashChip,
                   ab.wChip_S_Cheque,
                   ab.wChip_W_Remittance,
                   ab.wChip_W_Comm,
                   ab.wChip_W_Win,
                   ab.wChip_S_Cash_New,
                   ab.wChip_S_CashChip_New,
                   ab.wChip_S_Cheque_New,
                   ab.wChip_W_Remittance_New,
                   ab.wChip_W_Comm_New,
                   ab.wChip_W_Win_New,
                   ab.wChip_Discount 
			FROM #AdjustStoreTypeTable tdd1
			LEFT JOIN dbo.mAgentBal ab 
			ON tdd1.wAgentCodeIn = ab.wAgentCodeIn
			AND tdd1.wCompNo = ab.wCompNo
			AND tdd1.wCageCodeIn = ab.wCageCodeIn            
		), cteAgentBalGrp AS (
			SELECT bal.wAgentCodeIn,
                   bal.wCompNo,
                   bal.wCageCodeIn,
                   bal.wCounter,
                   bal.wCurrCode,
                   SUM(bal.wStoreCashChip) AS wStoreCashChip,
                   SUM(bal.wMthInterestAmt) AS wMthInterestAmt,
                   SUM(bal.wCapitalAmt) AS wCapitalAmt,
                   SUM(bal.wForeignCapitalAmt) AS wForeignCapitalAmt,
                   SUM(bal.wFreezeAmt) AS wFreezeAmt,
                   SUM(bal.wYellowAmt) AS wYellowAmt,
                   SUM(bal.wOperateAmt) AS wOperateAmt,
                   SUM(bal.wHoldChipAmt) AS wHoldChipAmt,
                   SUM(bal.wGroupMarkerAmt) AS wGroupMarkerAmt,
                   SUM(bal.wStoreChip) AS wStoreChip,
                   SUM(bal.wChip_Store) AS wChip_Store,
                   SUM(bal.wChip_Win) AS wChip_Win,
                   bal.wLineGrp,
                   SUM(bal.wChip_S_Cash) AS wChip_S_Cash,
                   SUM(bal.wChip_S_CashChip) AS wChip_S_CashChip,
                   SUM(bal.wChip_S_Cheque) AS wChip_S_Cheque,
                   SUM(bal.wChip_W_Remittance) AS wChip_W_Remittance,
                   SUM(bal.wChip_W_Comm) AS wChip_W_Comm,
                   SUM(bal.wChip_W_Win) AS wChip_W_Win,
                   SUM(bal.wChip_S_Cash_New) AS wChip_S_Cash_New,
                   SUM(bal.wChip_S_CashChip_New) AS wChip_S_CashChip_New,
                   SUM(bal.wChip_S_Cheque_New) AS wChip_S_Cheque_New,
                   SUM(bal.wChip_W_Remittance_New) AS wChip_W_Remittance_New,
                   SUM(bal.wChip_W_Comm_New) AS wChip_W_Comm_New,
                   SUM(bal.wChip_W_Win_New) AS wChip_W_Win_New,
                   SUM(bal.wChip_Discount) AS wChip_Discount
			FROM cteAgentBal bal
			GROUP BY 
				bal.wAgentCodeIn,
                bal.wCompNo,
                bal.wCageCodeIn,
                bal.wCounter,
                bal.wCurrCode,
				bal.wLineGrp
		), cteStoreBal AS (
			SELECT
			tdd1.TmpID,
			tdd1.wRowNum,
			tdd1.TranID,
			tdd1.DtlID,
			tdd1.wAgentCodeIn,
			tdd1.wCompNo,
			tdd1.wCageCodeIn,
			tdd1.wCounter,
			tdd1.wCurrCode,
			tdd1.wChipStoreType,
			tdd1.wLocationGrp,
			sst.wSeqNo,
			sst.wOverSea,
			sst.wStoreType,
			sst.wSubType,
			sst.wONType,
			sst.wType,
			CASE sst.wStoreType
				WHEN 'STORE_C_N' THEN ab.wChip_S_Cash_New
				WHEN 'STORE_CC_N' THEN ab.wChip_S_CashChip_New
				WHEN 'STORE_CH_N' THEN ab.wChip_S_Cheque_New
				WHEN 'WIN_R_N' THEN ab.wChip_W_Remittance_New
				WHEN 'WIN_C_N' THEN ab.wChip_W_Comm_New
				WHEN 'WIN_N' THEN ab.wChip_W_Win_New
				WHEN 'STORE_C' THEN ab.wChip_S_Cash
				WHEN 'STORE_CC' THEN ab.wChip_S_CashChip
				WHEN 'STORE_CH' THEN ab.wChip_S_Cheque
				WHEN 'WIN_R' THEN ab.wChip_W_Remittance
				WHEN 'WIN_C' THEN ab.wChip_W_Comm
				WHEN 'WIN' THEN ab.wChip_W_Win
				WHEN 'CHIP_DIS' THEN ab.wChip_Discount
			END AS wStoreAmt
			FROM #AdjustStoreTypeTable tdd1 
			INNER JOIN @sSeqTable sst
			ON sst.wOverSea = tdd1.wOverSea
			AND (sst.wSeqNo >= tdd1.wStartSeq OR sst.wOverSea = 'Y')
			LEFT JOIN cteAgentBalGrp ab 
			ON tdd1.wAgentCodeIn = ab.wAgentCodeIn
			AND tdd1.wCompNo = ab.wCompNo
			AND tdd1.wCageCodeIn = ab.wCageCodeIn
			AND tdd1.wCounter = ab.wCounter
			AND tdd1.wCurrCode = ab.wCurrCode
			WHERE FLOOR(ISNULL(ab.wStoreCashChip,0)) 
			+ FLOOR(ISNULL(ab.wChip_Discount,0))
			+ ISNULL((SELECT SUM(wAmount) FROM #sTransferChipAmount WHERE wCompNo = tdd1.wCompNo AND wCageCodeIn = tdd1.wCageCodeIn AND wCounter = tdd1.wCounter AND wCurrCode = tdd1.wCurrCode AND wAgentCodeIn = tdd1.wAgentCodeIn),0) 
			>= tdd1.wAmount
		)

		SELECT ROW_NUMBER() OVER (PARTITION BY bal.TmpID ORDER BY bal.wSeqNo) AS DtlTmpID,
			   bal.TmpID,
			   bal.wRowNum,
               bal.TranID,
               bal.DtlID,
               bal.wAgentCodeIn,
               bal.wCompNo,
               bal.wCageCodeIn,
               bal.wCounter,
               bal.wCurrCode,
               bal.wChipStoreType,
               bal.wLocationGrp,
			   mc.wLocationGrp AS wFmLocationGrp,
               bal.wSeqNo,
               bal.wOverSea,
               bal.wStoreType,
               bal.wSubType,
               bal.wONType,
               bal.wType,
               bal.wStoreAmt
		INTO #AdjustStoreTypeTableDtl
		FROM cteStoreBal bal
		INNER JOIN dbo.mCompany mc
		ON bal.wCompNo = mc.wCompNo
		WHERE ((bal.wOverSea IN ('Y','N') AND @sSearchOverSea = 'Y') OR (bal.wOverSea = 'N' AND @sSearchOverSea = 'N'))
		AND (((@sWithStore = 'Y' OR bal.wLocationGrp =  mc.wLocationGrp) AND bal.wSubType IN ('S','W','D')) OR (@sWithStore = 'N' AND bal.wSubType IN ('W','D')))
		AND ((@sCanUseOld = 'Y' AND bal.wONType IN ('OLD','NEW','DIS')) OR (@sCanUseOld = 'N' AND bal.wONType IN ('NEW','DIS')))
		AND ((@sCanUseNew = 'Y' AND bal.wONType IN ('OLD','NEW','DIS')) OR (@sCanUseNew = 'N' AND bal.wONType IN ('OLD','DIS')))
		AND ((@sCanUseDiscountChip = 'Y' AND bal.wONType IN ('OLD','NEW','DIS')) OR (@sCanUseDiscountChip = 'N' AND bal.wONType IN ('OLD','NEW')))
		AND bal.wStoreAmt > 0
		

		----------------------------------------------------------------------------------------------------------------------------------------------------------
		--SELECT * FROM @sSeqTable WHERE wOverSea = 'Y' ORDER BY wSeqNo
		--SELECT * FROM @sSeqTable WHERE wOverSea = 'N' ORDER BY wSeqNo
		--SELECT * FROM #AdjustStoreTypeTable
		--SELECT * FROM #AdjustStoreTypeTableDtl

		--CheckPoint 10 
		IF (SELECT COUNT(*) FROM @RunCheckPoint WHERE  CheckPointNum = 10) > 0 BEGIN
			SELECT N'指定公司 提款 記錄' AS RecordMark, * FROM #AdjustStoreTypeTable;
		END
  
		DECLARE @sAdjustStoreTypeLoopCount INT = (SELECT COUNT(*) FROM #AdjustStoreTypeTable);
		DECLARE @sAdjustStoreTypeLoopCountDtl INT = 0;
		
		IF @sAdjustStoreTypeLoopCount > 0 
		BEGIN
			SET @sLoopStart = 1;

			--如果為Y則UPDATE原RECORD
			DECLARE @sAdjustStoreTypeCheck CHAR(1) = 'N', @sAdjustStoreTypeAmount_Outstand DECIMAL(22,6), @sAdjustStoreTypeAmount DECIMAL(22,6)

			WHILE (@sLoopStart <= @sAdjustStoreTypeLoopCount)
			BEGIN	
				--Reset
				SET @sAdjustStoreTypeCheck = 'N'
				--提款餘數 
				SELECT @sAdjustStoreTypeAmount_Outstand = wAmount FROM #AdjustStoreTypeTable WHERE TmpID = @sLoopStart				
				SELECT @sAdjustStoreTypeLoopCountDtl = COUNT(*) FROM #AdjustStoreTypeTableDtl WHERE TmpID = @sLoopStart

				SET @sSubLoopStart = 1;
				WHILE (@sSubLoopStart <= @sAdjustStoreTypeLoopCountDtl)
				BEGIN
					SET @sAdjustStoreTypeAmount = 0
					SELECT @sAdjustStoreTypeAmount = @sAdjustStoreTypeAmount_Outstand
					
					SELECT @sAdjustStoreTypeAmount = CASE WHEN @sAdjustStoreTypeAmount > wStoreAmt THEN wStoreAmt ELSE @sAdjustStoreTypeAmount END
					FROM #AdjustStoreTypeTableDtl WHERE TmpID = @sLoopStart AND DtlTmpID = @sSubLoopStart
					
					--SELECT @sStoreOldCapital,@sStoreOldCapital_limit

					----開工 舊錢 - 達標戶口100舊可以不用審批 OP#44962
					IF @sRollingUseOld = 'Y'
					AND (SELECT TOP 1 wStoreType FROM #AdjustStoreTypeTableDtl WHERE TmpID = @sLoopStart AND DtlTmpID = @sSubLoopStart) IN ('WIN_R','STORE_C','STORE_CC','STORE_CH','WIN_C','WIN')
					AND @sCanUseOld = 'Y'
					AND @sStoreOldCapital < @sStoreOldCapital_limit
					AND ISNULL(@sAppRID,0) = 0
					BEGIN
						--如果係舊錢要CHECK 會唔會過LIMIT
						--如果過左要限制使用
						IF @sAdjustStoreTypeAmount > @sStoreOldCapital_limit - @sStoreOldCapital
						BEGIN 
							SET @sAdjustStoreTypeAmount = @sStoreOldCapital_limit - @sStoreOldCapital
						END 

						SET @sStoreOldCapital = @sStoreOldCapital + @sAdjustStoreTypeAmount
					END
					ELSE IF @sRollingUseOld = 'Y'
					AND (SELECT TOP 1 wStoreType FROM #AdjustStoreTypeTableDtl WHERE TmpID = @sLoopStart AND DtlTmpID = @sSubLoopStart) IN ('WIN_R','STORE_C','STORE_CC','STORE_CH','WIN_C','WIN')
					AND @sCanUseOld = 'Y'
					AND @sStoreOldCapital >= @sStoreOldCapital_limit
					AND ISNULL(@sAppRID,0) = 0
					BEGIN
						SET @sAdjustStoreTypeAmount = 0
					END

					SET @sAdjustStoreTypeAmount_Outstand = @sAdjustStoreTypeAmount_Outstand - @sAdjustStoreTypeAmount
					
					UPDATE dtl2 SET dtl2.wStoreAmt = dtl2.wStoreAmt - @sAdjustStoreTypeAmount
					FROM #AdjustStoreTypeTableDtl dtl1
					INNER JOIN #AdjustStoreTypeTableDtl dtl2
					ON dtl1.TranID = dtl2.TranID
					AND dtl1.wCageCodeIn = dtl2.wCageCodeIn
					AND dtl1.wCounter = dtl2.wCounter
					AND dtl1.wStoreType = dtl2.wStoreType					
					WHERE dtl1.TmpID = @sLoopStart 
					AND dtl1.DtlTmpID = @sSubLoopStart

					--如果有數就UPDATE 返, 如果已經UPDATE 左原REOCRD 就加新RECORD
					IF @sAdjustStoreTypeCheck = 'N'
					BEGIN

						SET @sAdjustStoreTypeCheck = 'Y'

						UPDATE tdd SET tdd.wAmount = @sAdjustStoreTypeAmount, tdd.wChipStoreType = dtl1.wStoreType 
						FROM #sTransferModelDtl tdd
						INNER JOIN  #AdjustStoreTypeTable dtl 
						ON tdd.wRowNum = dtl.wRowNum 
						AND tdd.TranID = dtl.TranID 
						AND tdd.DtlID = dtl.DtlID 
						AND wPairNum = 0
						INNER JOIN #AdjustStoreTypeTableDtl dtl1
						ON dtl.TmpID = dtl1.TmpID
						WHERE dtl.TmpID = @sLoopStart 
						AND dtl1.DtlTmpID = @sSubLoopStart

					END
					ELSE	
					BEGIN

						INSERT INTO #sTransferModelDtl
						SELECT wRowNum = CASE 
							WHEN @sSubLoopStart = 1 THEN 1110000 
							WHEN @sSubLoopStart = 2 THEN 1020000 
							WHEN @sSubLoopStart = 3 THEN 1030000 
							WHEN @sSubLoopStart = 4 THEN 1040000 
							WHEN @sSubLoopStart = 5 THEN 1050000 
							WHEN @sSubLoopStart = 6 THEN 1060000
							WHEN @sSubLoopStart = 7 THEN 1070000 
							WHEN @sSubLoopStart = 8 THEN 1080000 
							WHEN @sSubLoopStart = 9 THEN 1090000 
							WHEN @sSubLoopStart = 10 THEN 1100000 
							WHEN @sSubLoopStart = 11 THEN 1110000 
							WHEN @sSubLoopStart = 12 THEN 1120000
							WHEN @sSubLoopStart = 13 THEN 1130000 END  
							+ (SELECT wRowNum FROM #sRowNumMap WHERE wCompNo = tdd.wCompNo AND wCageCodeIn = tdd.wCageCodeIn AND wCounter = tdd.wCounter AND wStoreType = dtl.wStoreType) 
							,RunData = 'Y'
							,TranID = tdd.TranID				
							,DtlID = tdd.DtlID 		
							,wTranSeq = tdd.wTranSeq + @sSubLoopStart
							,wTransferTranType = tdd.wTransferTranType	
							,wTransferType = tdd.wTransferType	
							,RowID = tdd.RowID				
							,wAgentCodeIn = tdd.wAgentCodeIn		
							,wType = tdd.wType				
							,wCompNo = tdd.wCompNo		
							,wCageCodeIn = tdd.wCageCodeIn	
							,wCounter = tdd.wCounter
							,wAmount = @sAdjustStoreTypeAmount
							,wPenalty = 0
							,wCurrCode = tdd.wCurrCode			
							,wFxRate = tdd.wFxRate	
							,wFxRateToHKD = tdd.wFxRateToHKD		
							,wRefNo = tdd.wRefNo				
							,wRemark = tdd.wRemark		
							,wSysRemark = tdd.wSysRemark	
							,wLocationGrp = tdd.wLocationGrp
							,wChipStoreType = dtl.wStoreType 
							,wPairNum = tdd.wPairNum
						FROM #sTransferModelDtl tdd
							INNER JOIN  #AdjustStoreTypeTable at ON at.TmpID = @sLoopStart AND tdd.wRowNum = at.wRowNum AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID AND wPairNum = 0
							INNER JOIN #AdjustStoreTypeTableDtl dtl ON at.TmpID = dtl.TmpID AND dtl.DtlTmpID = @sSubLoopStart
						WHERE @sAdjustStoreTypeAmount > 0
					END

					--SELECT @sAdjustStoreTypeAmount_Outstand, @sAdjustStoreTypeAmount, @sLoopStart,@sSubLoopStart
					--SELECT * FROM #sTransferModelDtl
					--SELECT * FROM #AdjustStoreTypeTable
					--SELECT * FROM #AdjustStoreTypeTableDtl
					
					--餘數為0 跳走
					SET @sSubLoopStart = @sSubLoopStart + 1 + CASE WHEN @sAdjustStoreTypeAmount_Outstand = 0 THEN 100 ELSE 0 END;
				END

				--如果開工無哂舊錢又指定, 出結餘不足
				IF @sRollingUseOld = 'Y'
					AND @sStoreOldCapital >= @sStoreOldCapital_limit
					AND ISNULL(@sAppRID,0) = 0
					AND @sAdjustStoreTypeAmount_Outstand > 0
				BEGIN
					SET @pErrCode = 10000040
					SET @pErrMsg = N'不能取用 指定 舊存款, 開工舊錢上限為' + CAST(CONVERT(REAL,(@sStoreOldCapital_limit)/10000) AS VARCHAR(10)) + N'萬 ' + N'已使用舊存為' + CAST(CONVERT(REAL,(@sStoreOldCapital)/10000) AS VARCHAR(10)) + N'萬 '
				END

				--場館結餘不足 就直接扣原本TYPE 
				--如不可負數則會在SETCHIPTRAN 檢查				
				IF	@sAdjustStoreTypeAmount_Outstand > 0
				BEGIN

					IF ((SELECT COUNT(1)
						FROM #sTransferModelDtl tdd
						INNER JOIN #AdjustStoreTypeTable at
							ON at.TmpID = @sLoopStart
								AND tdd.wRowNum = at.wRowNum
								AND tdd.TranID = at.TranID
								AND tdd.DtlID = at.DtlID
								AND wPairNum = 0
								AND tdd.wChipStoreType = at.wChipStoreType) > 0)
					BEGIN
						UPDATE tdd SET wAmount = (CASE WHEN @sAdjustStoreTypeAmount_Outstand < at.wAmount THEN tdd.wAmount + @sAdjustStoreTypeAmount_Outstand ELSE @sAdjustStoreTypeAmount_Outstand END)
						FROM #sTransferModelDtl tdd
						INNER JOIN #AdjustStoreTypeTable at
							ON at.TmpID = @sLoopStart
								AND tdd.wRowNum = at.wRowNum
								AND tdd.TranID = at.TranID
								AND tdd.DtlID = at.DtlID
								AND wPairNum = 0
								AND tdd.wChipStoreType = at.wChipStoreType
					END
					ELSE
					BEGIN
						
						INSERT INTO #sTransferModelDtl
						SELECT wRowNum = 1700000 
							+ (SELECT wRowNum FROM #sRowNumMap WHERE wCompNo = tdd.wCompNo AND wCageCodeIn = tdd.wCageCodeIn AND wCounter = tdd.wCounter AND wStoreType = at.wChipStoreType) 
							,RunData = 'Y'
							,TranID = tdd.TranID				
							,DtlID = tdd.DtlID 		
							,wTranSeq = tdd.wTranSeq + @sSubLoopStart
							,wTransferTranType = tdd.wTransferTranType	
							,wTransferType = tdd.wTransferType	
							,RowID = tdd.RowID				
							,wAgentCodeIn = tdd.wAgentCodeIn		
							,wType = tdd.wType				
							,wCompNo = tdd.wCompNo		
							,wCageCodeIn = tdd.wCageCodeIn	
							,wCounter = tdd.wCounter
							,wAmount = @sAdjustStoreTypeAmount_Outstand
							,wPenalty = 0
							,wCurrCode = tdd.wCurrCode			
							,wFxRate = tdd.wFxRate	
							,wFxRateToHKD = tdd.wFxRateToHKD		
							,wRefNo = tdd.wRefNo				
							,wRemark = tdd.wRemark		
							,wSysRemark = tdd.wSysRemark	
							,wLocationGrp = tdd.wLocationGrp
							,wChipStoreType = at.wChipStoreType 
							,wPairNum = tdd.wPairNum
						FROM #sTransferModelDtl tdd
							INNER JOIN  #AdjustStoreTypeTable at ON at.TmpID = @sLoopStart AND tdd.wRowNum = at.wRowNum AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID AND wPairNum = 0
						

					END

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
	--(修改)不同Location 不用轉到LOCAL 再轉走 
	--(OP#2611)2017-01-03  修改為需要先存入再提取
	-----------------------------------------------------------------------------------------------------

	--For 不同TRANID 加存卡
	SELECT CAST('' AS varchar(20)) AS wCounterKey, * INTO #sAddAgentBalSum FROM dbo.mAgentBal WHERE 1 = 0
	-----------------------------------------------------------------------------------------------------

	--Create Auto Find Table
	--Find Seq
	--1. Transfer TO CompNo
	--2. Store > Win
	--3. Largest store 
	IF @pErrCode = 0 BEGIN
  
  		--ALL 成個COMP 唔要
		--S 只係唔要 'WIN_R','STORE_C','STORE_CC','STORE_CH'
		--W 只係唔要 'WIN_C','WIN'
		--其他則為獨立
		CREATE TABLE #sTmpExcludeComp (wCompNo INT,wCageCodeIn VARCHAR(14),wCounter VARCHAR(2),wCounterKey VARCHAR(20),wStoreType VARCHAR(10)) --排除公司名單

		--檢查COMPNO 為零 ** 每條TRAN 理論上最多得一條
		--如果TransferType = 'IOU' 開放STORE_C
		--如果@sWithStore = 'Y' 連本金 開放STORE_C		
		--如果@sWinFirst = 'Y' 先扣WIN 錢
		--2021-01-13 
		--如果@sNewFirst = 'Y' 扣新錢先
		--如果@sCanUseOld = 'Y' 可以用舊錢
		--如果@sCanUseNew = 'Y' 可以用新錢
		--如果@sCanUseDiscountChip = 'Y' 可以用交易碼


		SELECT IDENTITY(INT) AS TmpID,tdd1.wRowNum,tdd1.TranID,tdd1.DtlID,tdd1.wAgentCodeIn,tdd1.wCurrCode,tdd1.wAmount
		,tdd2.wLocationGrp AS wToLocationGrp,tdd2.wTransferType AS wToTransferType, tdd2.wCurrCode AS wToCurrCode
		,tdd1.wFxRateToHKD,tdd1.wAmount AS wAmountOrg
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
			
			--Create Temp table for mAgentBal, Case for multi Tran loop and check and update same source
			SELECT CAST('' AS varchar(20)) AS wCounterKey, * INTO #sAgentBal FROM dbo.mAgentBal WHERE 1 = 0
			
			SET @sLoopStart = 1;

			WHILE (@sLoopStart <= @sAutoFindCompNoLoopCount)
			BEGIN
				--先搵MainCompNo
				DECLARE 
				@sTmpwCompNo INT = @pCompNo,	
				@sTmpwCageCodeIn VARCHAR(14) = @pCageCodeIn,
				@sTmpwCounter VARCHAR(2) = @pCounter,
											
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
				FROM mCompanyLineGrp 
				WHERE wCompNo = @sTmpwCompNo
				AND wCageCodeIn = @sTmpwCageCodeIn
				AND wExpireYearMth = '' 
				AND wLineGrp = ''
				AND wHaveCounter = 1
				
				-- 第一次做RECORD
				-- Insert #sAgentBal when no record
				IF ((SELECT COUNT(1) 
				FROM #sAgentBal ab 
				INNER JOIN #AutoFindCompNoTable at 
				ON at.TmpID = @sLoopStart
				AND ab.wAgentCodeIn = at.wAgentCodeIn) = 0) 
				BEGIN
				
					INSERT INTO #sAgentBal
					( wCounterKey 
					,wAgentCodeIn
					,wCompNo
					,wCageCodeIn 
					,wCounter
					,wCurrCode
					,wStoreCashChip
					,wMthInterestAmt
					,wCapitalAmt
					,wForeignCapitalAmt
					,wFreezeAmt
					,wYellowAmt
					,wOperateAmt
					,wHoldChipAmt
					,wGroupMarkerAmt
					,wStoreChip
					,wChip_Store
					,wChip_Win
					,wLineGrp
					,wChip_S_Cash
					,wChip_S_CashChip
					,wChip_S_Cheque
					,wChip_W_Remittance
					,wChip_W_Comm
					,wChip_W_Win
					,wChip_S_Cash_New
					,wChip_S_CashChip_New
					,wChip_S_Cheque_New
					,wChip_W_Remittance_New
					,wChip_W_Comm_New
					,wChip_W_Win_New
					,wChip_Discount)
					SELECT 
					ab.wCageCodeIn + '_' + ab.wCounter AS wCounterKey
					,ab.wAgentCodeIn
					,ab.wCompNo
					,ab.wCageCodeIn
					,ab.wCounter
					,ab.wCurrCode
					,ab.wStoreCashChip
					,ab.wMthInterestAmt
					,ab.wCapitalAmt
					,ab.wForeignCapitalAmt
					,ab.wFreezeAmt
					,ab.wYellowAmt
					,ab.wOperateAmt
					,ab.wHoldChipAmt
					,ab.wGroupMarkerAmt
					,ab.wStoreChip
					,ab.wChip_Store
					,ab.wChip_Win
					,ab.wLineGrp
					,ab.wChip_S_Cash
					,ab.wChip_S_CashChip
					,ab.wChip_S_Cheque
					,ab.wChip_W_Remittance
					,ab.wChip_W_Comm
					,ab.wChip_W_Win 
					,ab.wChip_S_Cash_New
					,ab.wChip_S_CashChip_New
					,ab.wChip_S_Cheque_New
					,ab.wChip_W_Remittance_New
					,ab.wChip_W_Comm_New
					,ab.wChip_W_Win_New
					,ab.wChip_Discount
					FROM dbo.mAgentBal ab 
					INNER JOIN #AutoFindCompNoTable at 
					ON at.TmpID = @sLoopStart
					AND ab.wAgentCodeIn = at.wAgentCodeIn
			
					-- 如果新數同時存入+提取
					-- 2017-0720 Handle Same Agent deposit chip as before Tran----------------------------------------------------------------
					;WITH cte_AddAgentBal AS (
						SELECT 
						tdd.wCageCodeIn + '_' + tdd.wCounter AS wCounterKey
						,tdd.wAgentCodeIn
						,tdd.wCompNo
						,tdd.wCageCodeIn
						,tdd.wCounter
						,tdd.wCurrCode
						,tdd.wAmount AS wStoreCashChip
						,0 AS wMthInterestAmt
						,0 AS wCapitalAmt
						,0 AS wForeignCapitalAmt
						,0 AS wFreezeAmt
						,0 AS wYellowAmt
						,0 AS wOperateAmt
						,0 AS wHoldChipAmt
						,0 AS wGroupMarkerAmt
						,0 AS wStoreChip
						,CASE WHEN tdd.wChipStoreType IN ('WIN_R','STORE_C','STORE_CC','STORE_CH','WIN_R_N','STORE_C_N','STORE_CC_N','STORE_CH_N') THEN tdd.wAmount ELSE 0 end AS wChip_Store
						,CASE WHEN tdd.wChipStoreType IN ('WIN_C','WIN','WIN_C_N','WIN_N') THEN tdd.wAmount ELSE 0 end AS wChip_Win
						,'' AS wLineGrp
						,CASE WHEN tdd.wChipStoreType = 'STORE_C' THEN tdd.wAmount ELSE 0 end AS wChip_S_Cash
						,CASE WHEN tdd.wChipStoreType = 'STORE_CC' THEN tdd.wAmount ELSE 0 end AS wChip_S_CashChip
						,CASE WHEN tdd.wChipStoreType = 'STORE_CH' THEN tdd.wAmount ELSE 0 end AS wChip_S_Cheque
						,CASE WHEN tdd.wChipStoreType = 'WIN_R' THEN tdd.wAmount ELSE 0 end AS wChip_W_Remittance
						,CASE WHEN tdd.wChipStoreType = 'WIN_C' THEN tdd.wAmount ELSE 0 end AS wChip_W_Comm
						,CASE WHEN tdd.wChipStoreType = 'WIN' THEN tdd.wAmount ELSE 0 end AS wChip_W_Win
						,CASE WHEN tdd.wChipStoreType = 'STORE_C_N' THEN tdd.wAmount ELSE 0 end AS wChip_S_Cash_New
						,CASE WHEN tdd.wChipStoreType = 'STORE_CC_N' THEN tdd.wAmount ELSE 0 end AS wChip_S_CashChip_New
						,CASE WHEN tdd.wChipStoreType = 'STORE_CH_N' THEN tdd.wAmount ELSE 0 end AS wChip_S_Cheque_New
						,CASE WHEN tdd.wChipStoreType = 'WIN_R_N' THEN tdd.wAmount ELSE 0 end AS wChip_W_Remittance_New
						,CASE WHEN tdd.wChipStoreType = 'WIN_C_N' THEN tdd.wAmount ELSE 0 end AS wChip_W_Comm_New
						,CASE WHEN tdd.wChipStoreType = 'WIN_N' THEN tdd.wAmount ELSE 0 end AS wChip_W_Win_New
						,CASE WHEN tdd.wChipStoreType = 'CHIP_DIS' THEN tdd.wAmount ELSE 0 end AS wChip_Discount
						FROM #AutoFindCompNoTable at
						INNER JOIN #sTransferModelDtl tdd 
						ON at.wAgentCodeIn = tdd.wAgentCodeIn
						AND at.TranID > tdd.TranID
						AND tdd.wTransferTranType = 'TO'
						AND tdd.wTransferType = 'CHIP'
						AND tdd.wCurrCode = at.wCurrCode
					), cte_AddAgentBalSum AS (
						SELECT wCounterKey
						,wAgentCodeIn
						,wCompNo
						,wCageCodeIn
						,wCounter
						,wCurrCode
						,SUM(wStoreCashChip) AS wStoreCashChip
						,SUM(wMthInterestAmt) AS wMthInterestAmt
						,SUM(wCapitalAmt) AS wCapitalAmt
						,SUM(wForeignCapitalAmt) AS wForeignCapitalAmt
						,SUM(wFreezeAmt) AS wFreezeAmt
						,SUM(wYellowAmt) AS wYellowAmt
						,SUM(wOperateAmt) AS wOperateAmt
						,SUM(wHoldChipAmt) AS wHoldChipAmt
						,SUM(wGroupMarkerAmt) AS wGroupMarkerAmt
						,SUM(wStoreChip) AS wStoreChip
						,SUM(wChip_Store) AS wChip_Store
						,SUM(wChip_Win) AS wChip_Win
						,wLineGrp
						,SUM(wChip_S_Cash) AS wChip_S_Cash
						,SUM(wChip_S_CashChip) AS wChip_S_CashChip
						,SUM(wChip_S_Cheque) AS wChip_S_Cheque
						,SUM(wChip_W_Remittance) AS wChip_W_Remittance
						,SUM(wChip_W_Comm) AS wChip_W_Comm
						,SUM(wChip_W_Win) AS wChip_W_Win
						,SUM(wChip_S_Cash_New) AS wChip_S_Cash_New
						,SUM(wChip_S_CashChip_New) AS wChip_S_CashChip_New
						,SUM(wChip_S_Cheque_New) AS wChip_S_Cheque_New
						,SUM(wChip_W_Remittance_New) AS wChip_W_Remittance_New
						,SUM(wChip_W_Comm_New) AS wChip_W_Comm_New
						,SUM(wChip_W_Win_New) AS wChip_W_Win_New
						,SUM(wChip_Discount) AS wChip_Discount
						FROM cte_AddAgentBal
						GROUP BY wCounterKey
						,wAgentCodeIn
						,wCompNo
						,wCageCodeIn
						,wCounter
						,wCurrCode
						,wLineGrp
					)
					INSERT INTO #sAddAgentBalSum
					        (wCounterKey, 
							  wAgentCodeIn ,
					          wCompNo ,
					          wCurrCode ,
					          wStoreCashChip ,
					          wMthInterestAmt ,
					          wCapitalAmt ,
					          wForeignCapitalAmt ,
					          wFreezeAmt ,
					          wYellowAmt ,
					          wOperateAmt ,
					          wHoldChipAmt ,
					          wStoreChip ,
					          wChip_Store ,
					          wChip_Win ,
					          wLineGrp ,
					          wCageCodeIn ,
					          wCounter ,
					          wGroupMarkerAmt,
							  wChip_S_Cash,
							  wChip_S_CashChip,
							  wChip_S_Cheque,
							  wChip_W_Remittance,
							  wChip_W_Comm,
							  wChip_W_Win,
							  wChip_S_Cash_New,
							  wChip_S_CashChip_New,
							  wChip_S_Cheque_New,
							  wChip_W_Remittance_New,
							  wChip_W_Comm_New,
							  wChip_W_Win_New,
							  wChip_Discount
					        )
					SELECT wCounterKey, 
							  wAgentCodeIn ,
					          wCompNo ,
					          wCurrCode ,
					          wStoreCashChip ,
					          wMthInterestAmt ,
					          wCapitalAmt ,
					          wForeignCapitalAmt ,
					          wFreezeAmt ,
					          wYellowAmt ,
					          wOperateAmt ,
					          wHoldChipAmt ,
					          wStoreChip ,
					          wChip_Store ,
					          wChip_Win ,
					          wLineGrp ,
					          wCageCodeIn ,
					          wCounter ,
					          wGroupMarkerAmt,
							  wChip_S_Cash,
							  wChip_S_CashChip,
							  wChip_S_Cheque,
							  wChip_W_Remittance,
							  wChip_W_Comm,
							  wChip_W_Win,
							  wChip_S_Cash_New,
							  wChip_S_CashChip_New,
							  wChip_S_Cheque_New,
							  wChip_W_Remittance_New,
							  wChip_W_Comm_New,
							  wChip_W_Win_New,
							  wChip_Discount
					FROM cte_AddAgentBalSum

					IF (
						SELECT COUNT(1) 
						FROM #sAddAgentBalSum aabs
						INNER JOIN #sAgentBal sab
							ON aabs.wCounterKey = sab.wCounterKey
								AND aabs.wAgentCodeIn = sab.wAgentCodeIn
								AND aabs.wCompNo = sab.wCompNo
								AND aabs.wCageCodeIn = sab.wCageCodeIn
								AND aabs.wCounter = sab.wCounter
								AND aabs.wCurrCode = sab.wCurrCode
								AND aabs.wLineGrp = sab.wLineGrp
					) = 0
					BEGIN
						INSERT INTO #sAgentBal
						        ( wAgentCodeIn ,
						          wCompNo ,
						          wCurrCode ,
						          wStoreCashChip ,
						          wMthInterestAmt ,
						          wCapitalAmt ,
						          wForeignCapitalAmt ,
						          wFreezeAmt ,
						          wYellowAmt ,
						          wOperateAmt ,
						          wHoldChipAmt ,
						          wStoreChip ,
						          wChip_Store ,
						          wChip_Win ,
						          wLineGrp ,
						          wCageCodeIn ,
						          wCounter ,
						          wGroupMarkerAmt,
								  wChip_S_Cash,
								  wChip_S_CashChip,
								  wChip_S_Cheque,
								  wChip_W_Remittance,
								  wChip_W_Comm,
								  wChip_W_Win,
								  wChip_S_Cash_New,
								  wChip_S_CashChip_New,
								  wChip_S_Cheque_New,
								  wChip_W_Remittance_New,
								  wChip_W_Comm_New,
								  wChip_W_Win_New,
								  wChip_Discount
						        )
						SELECT wAgentCodeIn ,
						          wCompNo ,
						          wCurrCode ,
						          wStoreCashChip ,
						          wMthInterestAmt ,
						          wCapitalAmt ,
						          wForeignCapitalAmt ,
						          wFreezeAmt ,
						          wYellowAmt ,
						          wOperateAmt ,
						          wHoldChipAmt ,
						          wStoreChip ,
						          wChip_Store ,
						          wChip_Win ,
						          wLineGrp ,
						          wCageCodeIn ,
						          wCounter ,
						          wGroupMarkerAmt,
								  wChip_S_Cash,
								  wChip_S_CashChip,
								  wChip_S_Cheque,
								  wChip_W_Remittance,
								  wChip_W_Comm,
								  wChip_W_Win,
								  wChip_S_Cash_New,
								  wChip_S_CashChip_New,
								  wChip_S_Cheque_New,
								  wChip_W_Remittance_New,
								  wChip_W_Comm_New,
								  wChip_W_Win_New,
								  wChip_Discount 
						FROM #sAddAgentBalSum
					END 
					ELSE
					BEGIN

						UPDATE sab SET 
							wStoreCashChip = aabs.wStoreCashChip + sab.wStoreCashChip
							,wChip_Store = aabs.wChip_Store + sab.wChip_Store
							,wChip_Win = aabs.wChip_Win + sab.wChip_Win
							,wChip_S_Cash = aabs.wChip_S_Cash + sab.wChip_S_Cash
							,wChip_S_CashChip = aabs.wChip_S_CashChip + sab.wChip_S_CashChip
							,wChip_S_Cheque = aabs.wChip_S_Cheque + sab.wChip_S_Cheque
							,wChip_W_Remittance = aabs.wChip_W_Remittance + sab.wChip_W_Remittance
							,wChip_W_Comm = aabs.wChip_W_Comm + sab.wChip_W_Comm
							,wChip_W_Win = aabs.wChip_W_Win + sab.wChip_W_Win

							,wChip_S_Cash_New = aabs.wChip_S_Cash_New + sab.wChip_S_Cash_New
							,wChip_S_CashChip_New = aabs.wChip_S_CashChip_New + sab.wChip_S_CashChip_New
							,wChip_S_Cheque_New = aabs.wChip_S_Cheque_New + sab.wChip_S_Cheque_New
							,wChip_W_Remittance_New = aabs.wChip_W_Remittance_New + sab.wChip_W_Remittance_New
							,wChip_W_Comm_New = aabs.wChip_W_Comm_New + sab.wChip_W_Comm_New
							,wChip_W_Win_New = aabs.wChip_W_Win_New + sab.wChip_W_Win_New
							,wChip_Discount = aabs.wChip_Discount + sab.wChip_Discount
						FROM #sAgentBal sab
						INNER JOIN #sAddAgentBalSum aabs
							ON aabs.wCounterKey = sab.wCounterKey
								AND aabs.wAgentCodeIn = sab.wAgentCodeIn
								AND aabs.wCompNo = sab.wCompNo
								AND aabs.wCageCodeIn = sab.wCageCodeIn
								AND aabs.wCounter = sab.wCounter
								AND aabs.wCurrCode = sab.wCurrCode
								AND aabs.wLineGrp = sab.wLineGrp

					END

					------------------------------------------------------------------------------------------------------------------------
				END
				
				--2021-06-16 改寫法 統一用TABLE LOOP 現場SEQ 會優先
				--DECLARE @sWinStr VARCHAR(10) = 'WIN_C'
				--DECLARE @sWinStr_N VARCHAR(10) = 'WIN_C_N'

				--IF RIGHT(@pGUID,3) = 'BPE'
				--BEGIN
				--	SET @sWinStr = 'WIN'
				--	SET @sWinStr_N = 'WIN_N'
				--END

				---- 一定先轉比 現場
				--IF @sIsRtnMarker = 'Y'
				--BEGIN
				--	--回M 先扣本票
				--	UPDATE tdd SET tdd.wCompNo = @sTmpwCompNo,tdd.wCageCodeIn = @sTmpwCageCodeIn,tdd.wCounter = @sTmpwCounter,tdd.wTranSeq = 1000
				--	,tdd.wChipStoreType = CASE WHEN (CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END = @sTmpLoctionGrp_To AND tdd.wCurrCode = @sTmpCurrCode_To AND @sWinFirst = 'N') 
				--	OR @sTmpTransferType = 'IOU' OR @sTmpTransferType = 'SPIOU' OR (@sWithStore = 'Y' AND @sWinFirst = 'N') THEN 
				--			CASE WHEN @sNewFirst = 'Y' THEN 'STORE_CH_N' ELSE 'STORE_CH' END ELSE CASE WHEN @sNewFirst = 'Y' THEN @sWinStr_N ELSE @sWinStr END END 

				--	,@sTmpFirstChipStoreType = CASE WHEN (CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END = @sTmpLoctionGrp_To AND tdd.wCurrCode = @sTmpCurrCode_To AND @sWinFirst = 'N')  
				--	OR @sTmpTransferType = 'IOU' OR @sTmpTransferType = 'SPIOU' OR (@sWithStore = 'Y' AND @sWinFirst = 'N') THEN 
				--			CASE WHEN @sNewFirst = 'Y' THEN 'STORE_CH_N' ELSE 'STORE_CH' END ELSE CASE WHEN @sNewFirst = 'Y' THEN @sWinStr_N ELSE @sWinStr END END
  
				--	,@sTmpCompAmt = CASE WHEN (CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END = @sTmpLoctionGrp_To AND tdd.wCurrCode = @sTmpCurrCode_To AND @sWinFirst = 'N') 
				--	OR @sTmpTransferType = 'IOU' OR @sTmpTransferType = 'SPIOU' OR (@sWithStore = 'Y' AND @sWinFirst = 'N') THEN 
				--			CASE WHEN @sNewFirst = 'Y' THEN FLOOR(ISNULL(ab.wChip_S_Cheque_New,0)) ELSE FLOOR(ISNULL(ab.wChip_S_Cheque,0)) END ELSE CASE WHEN @sNewFirst = 'Y' THEN 
				--				CASE WHEN @sWinStr_N = 'WIN_N' THEN FLOOR(ISNULL(ab.wChip_W_Win_New,0)) ELSE  FLOOR(ISNULL(ab.wChip_W_Comm_New,0)) END ELSE 
				--				CASE WHEN @sWinStr = 'WIN' THEN FLOOR(ISNULL(ab.wChip_W_Win,0)) ELSE  FLOOR(ISNULL(ab.wChip_W_Comm,0)) END END END
                    
				--	FROM #sTransferModelDtl tdd
				--		 INNER JOIN #AutoFindCompNoTable at ON at.TmpID = @sLoopStart AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID
				--		 INNER JOIN dbo.mCompany mc ON mc.wCompNo = @sTmpwCompNo
				--		 LEFT JOIN #sAgentBal ab ON
				--			ab.wCompNo = @sTmpwCompNo 
				--			AND ab.wCageCodeIn = @sTmpwCageCodeIn
				--			AND ab.wCounter = @sTmpwCounter
				--			AND ab.wAgentCodeIn = at.wAgentCodeIn 
				--			AND ab.wCurrCode = at.wCurrCode 
				--		 INNER JOIN mAgent ag ON 
				--			ag.wAgentCodeIn = at.wAgentCodeIn             
				--	WHERE mc.wCurrCodeAvailable LIKE '%'+@sTmpCurrCode+'%' 
				--	AND CASE WHEN (CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END = @sTmpLoctionGrp_To AND tdd.wCurrCode = @sTmpCurrCode_To AND @sWinFirst = 'N') 
				--	OR @sTmpTransferType = 'IOU' OR @sTmpTransferType = 'SPIOU' OR (@sWithStore = 'Y' AND @sWinFirst = 'N') THEN 
				--			CASE WHEN @sNewFirst = 'Y' THEN FLOOR(ISNULL(ab.wChip_S_Cash_New,0)) ELSE FLOOR(ISNULL(ab.wChip_S_Cash,0)) END ELSE CASE WHEN @sNewFirst = 'Y' THEN 
				--				CASE WHEN @sWinStr_N = 'WIN_N' THEN FLOOR(ISNULL(ab.wChip_W_Win_New,0)) ELSE  FLOOR(ISNULL(ab.wChip_W_Comm_New,0)) END ELSE 
				--				CASE WHEN @sWinStr = 'WIN' THEN FLOOR(ISNULL(ab.wChip_W_Win,0)) ELSE  FLOOR(ISNULL(ab.wChip_W_Comm,0)) END END END  > 0
				--	AND (
				--		(@sUserLineGrp = '' AND (ISNULL(ag.wLineGrp,'') = '' OR (ISNULL(ag.wLineGrp,'') != '' AND ',' + @sCounterExcludeLineGrp + ',' NOT LIKE '%,' + ISNULL(ag.wLineGrp,'') + ',%')))
				--		OR 
				--		(@sUserLineGrp != '' AND @sUserLineGrp = ISNULL(ag.wLineGrp,''))
				--	)
				--END
				--ELSE
				--BEGIN
				--	UPDATE tdd SET tdd.wCompNo = @sTmpwCompNo,tdd.wCageCodeIn = @sTmpwCageCodeIn,tdd.wCounter = @sTmpwCounter,tdd.wTranSeq = 1000
				--		,tdd.wChipStoreType = CASE WHEN (CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END = @sTmpLoctionGrp_To AND tdd.wCurrCode = @sTmpCurrCode_To AND @sWinFirst = 'N') 
				--		OR @sTmpTransferType = 'IOU' OR @sTmpTransferType = 'SPIOU' OR (@sWithStore = 'Y' AND @sWinFirst = 'N') THEN 
				--				CASE WHEN @sNewFirst = 'Y' THEN 'STORE_C_N' ELSE 'STORE_C' END ELSE CASE WHEN @sNewFirst = 'Y' THEN @sWinStr_N ELSE @sWinStr END END 

				--		,@sTmpFirstChipStoreType = CASE WHEN (CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END = @sTmpLoctionGrp_To AND tdd.wCurrCode = @sTmpCurrCode_To AND @sWinFirst = 'N')  
				--		OR @sTmpTransferType = 'IOU' OR @sTmpTransferType = 'SPIOU' OR (@sWithStore = 'Y' AND @sWinFirst = 'N') THEN 
				--				CASE WHEN @sNewFirst = 'Y' THEN 'STORE_C_N' ELSE 'STORE_C' END ELSE CASE WHEN @sNewFirst = 'Y' THEN @sWinStr_N ELSE @sWinStr END END
  
				--		,@sTmpCompAmt = CASE WHEN (CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END = @sTmpLoctionGrp_To AND tdd.wCurrCode = @sTmpCurrCode_To AND @sWinFirst = 'N') 
				--		OR @sTmpTransferType = 'IOU' OR @sTmpTransferType = 'SPIOU' OR (@sWithStore = 'Y' AND @sWinFirst = 'N') THEN 
				--				CASE WHEN @sNewFirst = 'Y' THEN FLOOR(ISNULL(ab.wChip_S_Cash_New,0)) ELSE FLOOR(ISNULL(ab.wChip_S_Cash,0)) END ELSE CASE WHEN @sNewFirst = 'Y' THEN 
				--					CASE WHEN @sWinStr_N = 'WIN_N' THEN FLOOR(ISNULL(ab.wChip_W_Win_New,0)) ELSE  FLOOR(ISNULL(ab.wChip_W_Comm_New,0)) END ELSE 
				--					CASE WHEN @sWinStr = 'WIN' THEN FLOOR(ISNULL(ab.wChip_W_Win,0)) ELSE  FLOOR(ISNULL(ab.wChip_W_Comm,0)) END END END
                    
				--		FROM #sTransferModelDtl tdd
				--			 INNER JOIN #AutoFindCompNoTable at ON at.TmpID = @sLoopStart AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID
				--			 INNER JOIN dbo.mCompany mc ON mc.wCompNo = @sTmpwCompNo
				--			 LEFT JOIN #sAgentBal ab ON
				--				ab.wCompNo = @sTmpwCompNo 
				--				AND ab.wCageCodeIn = @sTmpwCageCodeIn
				--				AND ab.wCounter = @sTmpwCounter
				--				AND ab.wAgentCodeIn = at.wAgentCodeIn 
				--				AND ab.wCurrCode = at.wCurrCode 
				--			 INNER JOIN mAgent ag ON 
				--				ag.wAgentCodeIn = at.wAgentCodeIn             
				--		WHERE mc.wCurrCodeAvailable LIKE '%'+@sTmpCurrCode+'%' 
				--		AND CASE WHEN (CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END = @sTmpLoctionGrp_To AND tdd.wCurrCode = @sTmpCurrCode_To AND @sWinFirst = 'N') 
				--		OR @sTmpTransferType = 'IOU' OR @sTmpTransferType = 'SPIOU' OR (@sWithStore = 'Y' AND @sWinFirst = 'N') THEN 
				--				CASE WHEN @sNewFirst = 'Y' THEN FLOOR(ISNULL(ab.wChip_S_Cash_New,0)) ELSE FLOOR(ISNULL(ab.wChip_S_Cash,0)) END ELSE CASE WHEN @sNewFirst = 'Y' THEN 
				--					CASE WHEN @sWinStr_N = 'WIN_N' THEN FLOOR(ISNULL(ab.wChip_W_Win_New,0)) ELSE  FLOOR(ISNULL(ab.wChip_W_Comm_New,0)) END ELSE 
				--					CASE WHEN @sWinStr = 'WIN' THEN FLOOR(ISNULL(ab.wChip_W_Win,0)) ELSE  FLOOR(ISNULL(ab.wChip_W_Comm,0)) END END END  > 0
				--		AND (
				--			(@sUserLineGrp = '' AND (ISNULL(ag.wLineGrp,'') = '' OR (ISNULL(ag.wLineGrp,'') != '' AND ',' + @sCounterExcludeLineGrp + ',' NOT LIKE '%,' + ISNULL(ag.wLineGrp,'') + ',%')))
				--			OR 
				--			(@sUserLineGrp != '' AND @sUserLineGrp = ISNULL(ag.wLineGrp,''))
				--		)
				--END

				

				-- Update #sAgentBal---------------------------------------------------------------------
				--UPDATE ab SET  
				--wStoreCashChip = wStoreCashChip - CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END
				--,wChip_Store = wChip_Store - CASE WHEN @sTmpFirstChipStoreType IN ('WIN_R','STORE_C','STORE_CC','STORE_CH','WIN_R_N','STORE_C_N','STORE_CC_N','STORE_CH_N') THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 
				--,wChip_Win = wChip_Win - CASE WHEN @sTmpFirstChipStoreType IN ('WIN_C','WIN','WIN_C_N','WIN_N') THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 
				--,wChip_S_Cash = wChip_S_Cash - CASE WHEN @sTmpFirstChipStoreType = 'STORE_C' THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 
				--,wChip_S_CashChip = wChip_S_CashChip - CASE WHEN @sTmpFirstChipStoreType = 'STORE_CC' THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 
				--,wChip_S_Cheque = wChip_S_Cheque - CASE WHEN @sTmpFirstChipStoreType = 'STORE_CH' THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 
				--,wChip_W_Remittance = wChip_W_Remittance - CASE WHEN @sTmpFirstChipStoreType = 'WIN_R' THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 
				--,wChip_W_Comm = wChip_W_Comm - CASE WHEN @sTmpFirstChipStoreType = 'WIN_C' THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 
				--,wChip_W_Win = wChip_W_Win - CASE WHEN @sTmpFirstChipStoreType = 'WIN' THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 

				--,wChip_S_Cash_New = wChip_S_Cash_New - CASE WHEN @sTmpFirstChipStoreType = 'STORE_C_N' THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 
				--,wChip_S_CashChip_New = wChip_S_CashChip_New - CASE WHEN @sTmpFirstChipStoreType = 'STORE_CC_N' THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 
				--,wChip_S_Cheque_New = wChip_S_Cheque_New - CASE WHEN @sTmpFirstChipStoreType = 'STORE_CH_N' THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 
				--,wChip_W_Remittance_New = wChip_W_Remittance_New - CASE WHEN @sTmpFirstChipStoreType = 'WIN_R_N' THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 
				--,wChip_W_Comm_New = wChip_W_Comm_New - CASE WHEN @sTmpFirstChipStoreType = 'WIN_C_N' THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 
				--,wChip_W_Win_New = wChip_W_Win_New - CASE WHEN @sTmpFirstChipStoreType = 'WIN_N' THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 
				--FROM #sAgentBal ab 
				--INNER JOIN #AutoFindCompNoTable at 
				--ON at.TmpID = @sLoopStart
				--AND ab.wAgentCodeIn = at.wAgentCodeIn
				--AND ab.wCurrCode = at.wCurrCode
				--AND ab.wCompNo = @sTmpwCompNo
				--AND ab.wCageCodeIn = @sTmpwCageCodeIn
				--AND ab.wCounter = @sTmpwCounter
				---------------------------------------------------------------------

				IF (@sTmpCompAmt < @sTTLTmpCompAmt)
				BEGIN

					DECLARE 									
					@sTmpSeq INT = 1,							--Seq	
					@sTmpLoctionGrp VARCHAR(15)					--提款地區					


					--ALL 成個COMP 唔要
					--S 只係唔要 'WIN_R','STORE_C','STORE_CC','STORE_CH' , 'WIN_R_N','STORE_C_N','STORE_CC_N','STORE_CH_N'
					--W 只係唔要 'WIN_C','WIN' , 'WIN_C_N','WIN_N'
					--其他則為獨立
					DELETE FROM #sTmpExcludeComp
									

					--2021-06-16 改寫法 統一用TABLE LOOP 現場SEQ 會優先
					--Update Amount
					UPDATE tdd SET tdd.wAmount = @sTmpCompAmt
					FROM #sTransferModelDtl tdd
						 INNER JOIN #AutoFindCompNoTable at ON at.TmpID = @sLoopStart AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID

					
					--IF(@sTmpCompAmt > 0)
					--BEGIN
					--	UPDATE #AutoFindCompNoTable SET wAmount = wAmount - @sTmpCompAmt WHERE TmpID = @sLoopStart;
					--END
  
  					-----------------------------------------------------------------------------------------             

					SET @sAgentLineGrp = (SELECT ISNULL(wLineGrp,'') FROM mAgent WHERE wAgentCodeIn = (SELECT TOP 1 wAgentCodeIn FROM #AutoFindCompNoTable WHERE TmpID = @sLoopStart ));     
					    
					--2021-06-16 改寫法 統一用TABLE LOOP 現場SEQ 會優先
					---- 現場唔洗再CHECK	         
					--IF @sIsRtnMarker = 'Y'
					--BEGIN
					--	INSERT INTO #sTmpExcludeComp (wCompNo,wCageCodeIn,wCounter,wCounterKey,wStoreType)
					--	SELECT @sTmpwCompNo,@sTmpwCageCodeIn,@sTmpwCounter,@sTmpwCageCodeIn + '_' + @sTmpwCounter,ISNULL(@sTmpFirstChipStoreType,CASE WHEN @sWinFirst = 'Y' THEN 
					--		CASE WHEN @sNewFirst = 'Y' THEN @sWinStr_N ELSE @sWinStr END ELSE CASE WHEN @sNewFirst = 'Y' THEN 'STORE_CH_N' ELSE 'STORE_CH' END END) 
					--END
					--ELSE
					--BEGIN
					--	INSERT INTO #sTmpExcludeComp (wCompNo,wCageCodeIn,wCounter,wCounterKey,wStoreType)
					--	SELECT @sTmpwCompNo,@sTmpwCageCodeIn,@sTmpwCounter,@sTmpwCageCodeIn + '_' + @sTmpwCounter,ISNULL(@sTmpFirstChipStoreType,CASE WHEN @sWinFirst = 'Y' THEN 
					--		CASE WHEN @sNewFirst = 'Y' THEN @sWinStr_N ELSE @sWinStr END ELSE CASE WHEN @sNewFirst = 'Y' THEN 'STORE_C_N' ELSE 'STORE_C' END END) 
					--END
					
					
										
					-- 沒有權限唔洗CHECK
					INSERT INTO #sTmpExcludeComp
						SELECT wCompNo, wCageCodeIn, wCounter, wCageCodeIn + '_' + wCounter AS wCounterKey, 'ALL' FROM
							(SELECT	clg.wCompNo, rmap.wCageCodeIn, rmap.wCounter, clg.wLineGrp, clg.wCounterExcludeLineGrp,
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
							INNER JOIN #sRowNumMap rmap
							ON clg.wCageCodeIn = rmap.wCageCodeIn
							AND rmap.wStoreType = 'STORE_C'
							WHERE clg.wHaveCounter = 1
						 		AND	clg.wExpireYearMth = ''
								AND	clg.wLineGrp = '') AS HasRight
						WHERE wHasRight = 'N';
										
					/*
					--唔同LocationGrp 唔洗Check 
					2015-10-20 
					--*****@sSearchOverSea 控制同區 OR 跨區
					--改為可以不同LocationGrp 可以轉WIN 錢
					--Curr not Available		唔洗CHECK
					--不同LocationGrp冇WIN錢		唔洗CHECK					
					
					2020-11-25 OP#41837 綜合回M 鎖同區
					*/
					--PRINT @sTmpTransferType
					
					--回M/連本金 以外..海外不活用..不能用
					INSERT INTO #sTmpExcludeComp						
					SELECT mc.wCompNo, rmap.wCageCodeIn, rmap.wCounter, rmap.wCageCodeIn + '_' + rmap.wCounter AS wCounterKey, 'S'
						FROM dbo.mCompany mc
						INNER JOIN #sRowNumMap rmap
						ON mc.wCompNo = rmap.wCompNo
						AND rmap.wStoreType = 'STORE_C'
						WHERE (CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END != @sTmpLoctionGrp_To OR @sTmpCurrCode != @sTmpCurrCode_To) 
						AND (NOT (@sTmpTransferType = 'IOU' OR @sTmpTransferType = 'SPIOU' OR @sWithStore = 'Y'))
					
					--跨區外 海外全數不能用
					INSERT INTO #sTmpExcludeComp
						SELECT mc.wCompNo, rmap.wCageCodeIn, rmap.wCounter, rmap.wCageCodeIn + '_' + rmap.wCounter AS wCounterKey, 'ALL'
						FROM dbo.mCompany mc
						INNER JOIN #sRowNumMap rmap
						ON mc.wCompNo = rmap.wCompNo
						AND rmap.wStoreType = 'STORE_C'
						WHERE CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END != @sTmpLoctionGrp_To AND @sSearchOverSea = 'N'

					--不達標+ 沒有審批 不能用舊錢
					INSERT INTO #sTmpExcludeComp
						SELECT mc.wCompNo, rmap.wCageCodeIn, rmap.wCounter, rmap.wCageCodeIn + '_' + rmap.wCounter AS wCounterKey, 'OLD' 
						FROM dbo.mCompany mc
						INNER JOIN #sRowNumMap rmap
						ON mc.wCompNo = rmap.wCompNo
						AND rmap.wStoreType = 'STORE_C'
						WHERE @sCanUseOld = 'N'

					--一配一不能用新錢
					INSERT INTO #sTmpExcludeComp
						SELECT mc.wCompNo, rmap.wCageCodeIn, rmap.wCounter, rmap.wCageCodeIn + '_' + rmap.wCounter AS wCounterKey, 'NEW' 
						FROM dbo.mCompany mc
						INNER JOIN #sRowNumMap rmap
						ON mc.wCompNo = rmap.wCompNo
						AND rmap.wStoreType = 'STORE_C'
						WHERE @sCanUseNew = 'N'

					INSERT INTO #sTmpExcludeComp
						SELECT mc.wCompNo, rmap.wCageCodeIn, rmap.wCounter, rmap.wCageCodeIn + '_' + rmap.wCounter AS wCounterKey, 'DIS' 
						FROM dbo.mCompany mc
						INNER JOIN #sRowNumMap rmap
						ON mc.wCompNo = rmap.wCompNo
						AND rmap.wStoreType = 'CHIP_DIS'
						WHERE @sCanUseDiscountChip = 'N'

					--無貨幣可以SKIP
					INSERT INTO #sTmpExcludeComp
						SELECT mc.wCompNo, rmap.wCageCodeIn, rmap.wCounter, rmap.wCageCodeIn + '_' + rmap.wCounter AS wCounterKey, 'ALL' 
						FROM dbo.mCompany mc
						INNER JOIN #sRowNumMap rmap
						ON mc.wCompNo = rmap.wCompNo
						AND rmap.wStoreType = 'STORE_C'
						WHERE mc.wCurrCodeAvailable NOT LIKE '%'+@sTmpCurrCode+'%'
					
					----無WIN 錢可以SKIP
					INSERT INTO #sTmpExcludeComp
						SELECT ab.wCompNo, ab.wCageCodeIn, ab.wCounter, ab.wCageCodeIn + '_' + ab.wCounter AS wCounterKey, 'W'
						FROM #sAgentBal ab
							INNER JOIN  #AutoFindCompNoTable at 
								ON at.TmpID = @sLoopStart 
								AND ab.wAgentCodeIn = at.wAgentCodeIn 
								AND ab.wCurrCode = at.wCurrCode 
								AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM #sTmpExcludeComp WHERE wStoreType IN ('ALL','OLD','W','WIN_C','WIN','WIN_C_N','WIN_N'))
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
						
						SET @sTmpwCompNo = 0
						SET @sTmpwCageCodeIn = ''
						SET @stmpwCounter = ''
						SET @sTmpCompAmt = 0 
						SET @sTmpLoctionGrp = ''
																																	 
						;WITH ctw_data AS (
							SELECT ROW_NUMBER() OVER (ORDER BY sst.wSeqNo, 
							CASE WHEN ab.wCageCodeIn = @pCageCodeIn THEN 1 ELSE 10 END, --同館優先
							CASE WHEN sst.wStoreType = 'STORE_C' THEN ab.wChip_S_Cash
								 WHEN sst.wStoreType = 'STORE_CC' THEN ab.wChip_S_CashChip
								 WHEN sst.wStoreType = 'STORE_CH' THEN ab.wChip_S_Cheque
								 WHEN sst.wStoreType = 'WIN_R' THEN ab.wChip_W_Remittance
								 WHEN sst.wStoreType = 'WIN_C' THEN ab.wChip_W_Comm
								 WHEN sst.wStoreType = 'WIN' THEN ab.wChip_W_Win
								 WHEN sst.wStoreType = 'STORE_C_N' THEN ab.wChip_S_Cash_New
								 WHEN sst.wStoreType = 'STORE_CC_N' THEN ab.wChip_S_CashChip_New
								 WHEN sst.wStoreType = 'STORE_CH_N' THEN ab.wChip_S_Cheque_New
								 WHEN sst.wStoreType = 'WIN_R_N' THEN ab.wChip_W_Remittance_New
								 WHEN sst.wStoreType = 'WIN_C_N' THEN ab.wChip_W_Comm_New
								 WHEN sst.wStoreType = 'WIN_N' THEN ab.wChip_W_Win_New   
								 WHEN sst.wStoreType = 'CHIP_DIS' THEN ab.wChip_Discount END 
							DESC) * CASE WHEN mc.wLocationGrp = @sTmpLoctionGrp_To THEN 1 ELSE 100 END AS wCompSeq, --同區優先
								mc.wCompNo
								,ab.wCageCodeIn
								,ab.wCounter
								,ab.wCounterKey
								,CASE WHEN sst.wStoreType = 'STORE_C' THEN ab.wChip_S_Cash
								 WHEN sst.wStoreType = 'STORE_CC' THEN ab.wChip_S_CashChip
								 WHEN sst.wStoreType = 'STORE_CH' THEN ab.wChip_S_Cheque
								 WHEN sst.wStoreType = 'WIN_R' THEN ab.wChip_W_Remittance
								 WHEN sst.wStoreType = 'WIN_C' THEN ab.wChip_W_Comm
								 WHEN sst.wStoreType = 'WIN' THEN ab.wChip_W_Win
								 WHEN sst.wStoreType = 'STORE_C_N' THEN ab.wChip_S_Cash_New
								 WHEN sst.wStoreType = 'STORE_CC_N' THEN ab.wChip_S_CashChip_New
								 WHEN sst.wStoreType = 'STORE_CH_N' THEN ab.wChip_S_Cheque_New
								 WHEN sst.wStoreType = 'WIN_R_N' THEN ab.wChip_W_Remittance_New
								 WHEN sst.wStoreType = 'WIN_C_N' THEN ab.wChip_W_Comm_New
								 WHEN sst.wStoreType = 'WIN_N' THEN ab.wChip_W_Win_New 
								 WHEN sst.wStoreType = 'CHIP_DIS' THEN ab.wChip_Discount 
								 END AS wAmount
								,wlocationGrp = CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END
								,sst.wStoreType AS wChipStoreType 
								FROM #sAgentBal ab
									 INNER JOIN  #AutoFindCompNoTable at ON at.TmpID = @sLoopStart 
																			AND ab.wAgentCodeIn = at.wAgentCodeIn 
																			AND ab.wCurrCode = at.wCurrCode 																		
									 INNER JOIN dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
									 INNER JOIN @sSeqTable sst ON sst.wOverSea = CASE WHEN mc.wLocationGrp = @sTmpLoctionGrp_To THEN 'N' ELSE 'Y' END 
									 LEFT JOIN #sTmpExcludeComp stec ON ab.wCounterKey = stec.wCounterKey AND (stec.wStoreType = sst.wStoreType OR stec.wStoreType = sst.wSubType OR stec.wStoreType = sst.wONType OR stec.wStoreType = sst.wType)
								WHERE CASE WHEN sst.wStoreType = 'STORE_C' THEN FLOOR(ab.wChip_S_Cash)
								 WHEN sst.wStoreType = 'STORE_CC' THEN FLOOR(ab.wChip_S_CashChip)
								 WHEN sst.wStoreType = 'STORE_CH' THEN FLOOR(ab.wChip_S_Cheque)
								 WHEN sst.wStoreType = 'WIN_R' THEN FLOOR(ab.wChip_W_Remittance)
								 WHEN sst.wStoreType = 'WIN_C' THEN FLOOR(ab.wChip_W_Comm)
								 WHEN sst.wStoreType = 'WIN' THEN FLOOR(ab.wChip_W_Win)
								 WHEN sst.wStoreType = 'STORE_C_N' THEN FLOOR(ab.wChip_S_Cash_New)
								 WHEN sst.wStoreType = 'STORE_CC_N' THEN FLOOR(ab.wChip_S_CashChip_New)
								 WHEN sst.wStoreType = 'STORE_CH_N' THEN FLOOR(ab.wChip_S_Cheque_New)
								 WHEN sst.wStoreType = 'WIN_R_N' THEN FLOOR(ab.wChip_W_Remittance_New)
								 WHEN sst.wStoreType = 'WIN_C_N' THEN FLOOR(ab.wChip_W_Comm_New)
								 WHEN sst.wStoreType = 'WIN_N' THEN FLOOR(ab.wChip_W_Win_New) 
								 WHEN sst.wStoreType = 'CHIP_DIS' THEN FLOOR(ab.wChip_Discount) 
								 END > 0 
								AND stec.wCounterKey IS NULL 
						)                							
								        

						--Check Comp enough credit---------------------------
						SELECT TOP 1 @sTmpwCompNo = wCompNo, 
							@sTmpwCageCodeIn = wCageCodeIn,
							@sTmpwCounter = wCounter,
							@sTmpCompAmt = wAmount,
							@sTmpLoctionGrp = wlocationGrp,
							@sTmpChipStoreType = wChipStoreType
							FROM ctw_data ORDER BY ctw_data.wCompSeq

							
						--SELECT @sTmpCompAmt,@sTmpChipStoreType
						--SELECT @sStoreOldCapital,@sStoreOldCapital_limit,@sTTLTmpCompAmt

						----開工 舊錢 - 達標戶口100舊可以不用審批 OP#44962
						IF @sRollingUseOld = 'Y'
						AND @sTmpChipStoreType IN ('WIN_R','STORE_C','STORE_CC','STORE_CH','WIN_C','WIN')
						AND @sCanUseOld = 'Y'
						AND @sStoreOldCapital < @sStoreOldCapital_limit
						AND ISNULL(@sAppRID,0) = 0
						BEGIN
							--如果係舊錢要CHECK 會唔會過LIMIT
							--如果過左要限制使用
							IF CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END > @sStoreOldCapital_limit - @sStoreOldCapital
							BEGIN 
								SET @sTmpCompAmt = @sStoreOldCapital_limit - @sStoreOldCapital
							END 

							SET @sStoreOldCapital = @sStoreOldCapital + CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END

							IF @sStoreOldCapital >= @sStoreOldCapital_limit
							BEGIN
								INSERT INTO #sTmpExcludeComp
								SELECT mc.wCompNo, rmap.wCageCodeIn, rmap.wCounter, rmap.wCageCodeIn + '_' + rmap.wCounter AS wCounterKey, 'OLD' 
								FROM dbo.mCompany mc
								INNER JOIN #sRowNumMap rmap
								ON mc.wCompNo = rmap.wCompNo
								AND rmap.wStoreType = 'STORE_C'
							END
						END

						IF (@sTmpCompAmt > 0)
						BEGIN
  
							-- 如果現場冇需要貨幣 
							IF ((SELECT tdd.wCompNo FROM #sTransferModelDtl tdd
								 INNER JOIN #AutoFindCompNoTable at ON at.TmpID = @sLoopStart AND tdd.wRowNum = at.wRowNum AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID AND wPairNum = 0) = 0)
							BEGIN 				
										
								UPDATE tdd SET 
								tdd.wCompNo = @sTmpwCompNo
								,tdd.wCageCodeIn = @sTmpwCageCodeIn
								,tdd.wCounter = @sTmpwCounter
								,tdd.wTranSeq = 1000
								,tdd.wAmount = CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END
								,tdd.wLocationGrp = @sTmpLoctionGrp
								,tdd.wChipStoreType = @sTmpChipStoreType
								FROM #sTransferModelDtl tdd
									 INNER JOIN #AutoFindCompNoTable at ON at.TmpID = @sLoopStart AND tdd.wRowNum = at.wRowNum AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID
							END 
							ELSE
							BEGIN   
								INSERT INTO #sTransferModelDtl                        
									SELECT wRowNum = 100000 
										+ (SELECT wRowNum FROM #sRowNumMap WHERE wCompNo = @sTmpwCompNo AND wCageCodeIn = @sTmpwCageCodeIn AND wCounter = @sTmpwCounter AND wStoreType = @sTmpChipStoreType) 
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
										,wCageCodeIn = @sTmpwCageCodeIn
										,wCounter = @sTmpwCounter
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
										(@sTmpwCompNo = @pCompNo) OR (at.wCurrCode != wToCurrCode)
										THEN 0                                         
										ELSE 100000  
										+ (SELECT wRowNum FROM #sRowNumMap WHERE wCompNo = @sTmpwCompNo AND wCageCodeIn = @sTmpwCageCodeIn AND wCounter = @sTmpwCounter AND wStoreType = @sTmpChipStoreType)  END

									FROM #sTransferModelDtl tdd
										 INNER JOIN  #AutoFindCompNoTable at ON at.TmpID = @sLoopStart AND tdd.wRowNum = at.wRowNum AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID AND wPairNum = 0;
							
							END

							-- Update #sAgentBal
							UPDATE ab SET  
							wStoreCashChip = wStoreCashChip - CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END
							,wChip_Store = wChip_Store - CASE WHEN @sTmpChipStoreType IN ('WIN_R','STORE_C','STORE_CC','STORE_CH','WIN_R_N','STORE_C_N','STORE_CC_N','STORE_CH_N') THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 
							,wChip_Win = wChip_Win - CASE WHEN @sTmpChipStoreType IN ('WIN_C','WIN','WIN_C_N','WIN_N') THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 
							,wChip_S_Cash = wChip_S_Cash - CASE WHEN @sTmpChipStoreType = 'STORE_C' THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 
							,wChip_S_CashChip = wChip_S_CashChip - CASE WHEN @sTmpChipStoreType = 'STORE_CC' THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 
							,wChip_S_Cheque = wChip_S_Cheque - CASE WHEN @sTmpChipStoreType = 'STORE_CH' THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 
							,wChip_W_Remittance = wChip_W_Remittance - CASE WHEN @sTmpChipStoreType = 'WIN_R' THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 
							,wChip_W_Comm = wChip_W_Comm - CASE WHEN @sTmpChipStoreType = 'WIN_C' THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 
							,wChip_W_Win = wChip_W_Win - CASE WHEN @sTmpChipStoreType = 'WIN' THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 
							
							,wChip_S_Cash_New = wChip_S_Cash_New - CASE WHEN @sTmpChipStoreType = 'STORE_C_N' THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 
							,wChip_S_CashChip_New = wChip_S_CashChip_New - CASE WHEN @sTmpChipStoreType = 'STORE_CC_N' THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 
							,wChip_S_Cheque_New = wChip_S_Cheque_New - CASE WHEN @sTmpChipStoreType = 'STORE_CH_N' THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 
							,wChip_W_Remittance_New = wChip_W_Remittance_New - CASE WHEN @sTmpChipStoreType = 'WIN_R_N' THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 
							,wChip_W_Comm_New = wChip_W_Comm_New - CASE WHEN @sTmpChipStoreType = 'WIN_C_N' THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 
							,wChip_W_Win_New = wChip_W_Win_New - CASE WHEN @sTmpChipStoreType = 'WIN_N' THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 
							,ab.wChip_Discount = wChip_Discount - CASE WHEN @sTmpChipStoreType = 'CHIP_DIS' THEN CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END ELSE 0 END 
							FROM #sAgentBal ab 
							INNER JOIN #AutoFindCompNoTable at 
							ON at.TmpID = @sLoopStart
							AND ab.wAgentCodeIn = at.wAgentCodeIn
							AND ab.wCurrCode = at.wCurrCode
							AND ab.wCompNo = @sTmpwCompNo
							AND ab.wCageCodeIn = @sTmpwCageCodeIn
							AND ab.wCounter = @sTmpwCounter
														
							  
							-- Update ExcludeComp List
							INSERT INTO #sTmpExcludeComp VALUES (@sTmpwCompNo,@sTmpwCageCodeIn,@sTmpwCounter,@sTmpwCageCodeIn + '_' + @sTmpwCounter,@sTmpChipStoreType);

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
								FROM mAgent ag WITH (NOLOCK)
									 INNER JOIN  #AutoFindCompNoTable at ON at.TmpID = @sLoopStart AND ag.wAgentCodeIn = at.wAgentCodeIn AND ag.wStoreNegative = 'Y'
								GROUP BY ag.wStoreNegativeAmt,at.wFxRateToHKD;

							--Check NegativeAmt
							IF(@sTmpStoreNegativeAmt < @sTTLTmpCompAmt)
							BEGIN
								--END LOOP
								--Not enough Credit

								SET @pErrCode = 10000026;
								--SET @pErrMsg = 'Not enough Credit To Transfer';

								IF @sRollingUseOld = 'Y'
								BEGIN
								    SELECT @pErrMsg = N'保存失敗 舊存款開工上限超過100萬'
								END
								ELSE
								BEGIN

									;WITH cte_SameLocationBal AS (
										SELECT ab.wAgentCodeIn, ab.wCurrCode, 
										SUM(ab.wChip_Store) AS wChip_Store,SUM(ab.wChip_Win) AS wChip_Win,
										SUM(ab.wChip_S_Cash_New + ab.wChip_S_CashChip_New + ab.wChip_S_Cheque_New + ab.wChip_W_Remittance_New) AS wChip_Store_New,SUM(ab.wChip_W_Comm_New + ab.wChip_W_Win_New) AS wChip_Win_New,
										SUM(ab.wStoreCashChip) AS wStoreCashChip,
										SUM(ab.wChip_Discount) AS wChip_Discount
										FROM #AutoFindCompNoTable at
										INNER JOIN #sAgentBal ab
										ON at.TmpID = @sLoopStart
										AND ab.wAgentCodeIn = at.wAgentCodeIn
										AND ab.wCurrCode = at.wCurrCode
										INNER JOIN dbo.mCompany mc
										ON ab.wCompNo = mc.wCompNo
										WHERE CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END = at.wToLocationGrp
										GROUP BY ab.wAgentCodeIn, ab.wCurrCode
									), cte_DiffLocationBal AS (
										SELECT ab.wAgentCodeIn, ab.wCurrCode, 
										SUM(ab.wChip_Store) AS wChip_Store,SUM(ab.wChip_Win) AS wChip_Win,
										SUM(ab.wChip_S_Cash_New + ab.wChip_S_CashChip_New + ab.wChip_S_Cheque_New + ab.wChip_W_Remittance_New) AS wChip_Store_New,SUM(ab.wChip_W_Comm_New + ab.wChip_W_Win_New) AS wChip_Win_New,
										SUM(ab.wStoreCashChip) AS wStoreCashChip
										FROM #AutoFindCompNoTable at
										INNER JOIN #sAgentBal ab
										ON at.TmpID = @sLoopStart
										AND ab.wAgentCodeIn = at.wAgentCodeIn
										AND ab.wCurrCode = at.wCurrCode
										INNER JOIN dbo.mCompany mc
										ON ab.wCompNo = mc.wCompNo
										WHERE CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END != at.wToLocationGrp
										GROUP BY ab.wAgentCodeIn, ab.wCurrCode
									), cte_LocationGrp AS (
										SELECT 
										CASE WHEN wLocationGrp = 'philip01' THEN 'manila' ELSE wLocation END AS wLocation,
										CASE WHEN wLocationGrp = 'philip01' THEN 'philip02' ELSE wLocationGrp END AS wLocationGrp
										FROM dbo.mCompany
										GROUP BY 
										CASE WHEN wLocationGrp = 'philip01' THEN 'manila' ELSE wLocation END, 
										CASE WHEN wLocationGrp = 'philip01' THEN 'philip02' ELSE wLocationGrp END
									), cte_DisplayLocationGrp AS (
										SELECT lg.wLocation, lg.wLocationGrp, ml.wTitle
										FROM cte_LocationGrp lg
										INNER JOIN dbo.mLookUp ml
										ON lg.wLocation = ml.wCode
										AND ml.wType = 'COUNTRY'
									)

									SELECT @pErrMsg = CONCAT(
									N'結存不足', CHAR(10),CHAR(10)
									, N'戶口: ', ag.wAgentCode_DisPlay, CHAR(10)
									, N'提款貨幣: ', at.wCurrCode, CHAR(10)
									, N'收款貨幣: ', at.wToCurrCode, CHAR(10)
									, N'提款場館: ', mc.wCName, CHAR(10)
									, N'收款地區: ', lg.wTitle, CHAR(10)
									, N'可用舊數: ', @sCanUseOld , CASE WHEN @sRollingUseOld = 'Y' THEN N' 開工上限 ' + CAST(CONVERT(REAL,(@sStoreOldCapital_limit)/10000) AS VARCHAR(10)) + N'萬 ' ELSE '' END, CHAR(10)
									, N'可用新數: ', @sCanUseNew, CHAR(10)
									, N'可用交易碼: ', @sCanUseDiscountChip, CHAR(10),CHAR(10)
									, N'提款總金額: ', FORMAT(at.wAmountOrg,'##,##0.##'), CHAR(10)
									, N'提款餘金額: ', FORMAT(@sTTLTmpCompAmt,'##,##0.##'), CHAR(10),CHAR(10)
									, N'同區 可動用結存: ', CHAR(10),CHAR(11)
									, N'交易碼: ',FORMAT(ISNULL(sab.wChip_Discount,0),'##,##0.##'), CHAR(10)
									, N'不活用: ',FORMAT(ISNULL(sab.wChip_Store,0),'##,##0.##'), CHAR(10)
									, N'不活用-新數: ',FORMAT(ISNULL(sab.wChip_Store_New,0),'##,##0.##'), CHAR(10)
									, N'活用: ',FORMAT(ISNULL(sab.wChip_Win,0),'##,##0.##'), CHAR(10)
									, N'活用-新數: ',FORMAT(ISNULL(sab.wChip_Win_New,0),'##,##0.##'), CHAR(10)
									, N'總數: ',FORMAT(ISNULL(sab.wStoreCashChip,0),'##,##0.##'), CHAR(10),CHAR(10)
									, N'誇區 可動用結存: ', CHAR(10)
									, N'不活用: ',FORMAT(ISNULL(dab.wChip_Store,0),'##,##0.##'), CHAR(10)
									, N'不活用-新數: ',FORMAT(ISNULL(dab.wChip_Store_New,0),'##,##0.##'), CHAR(10)
									, N'活用: ',FORMAT(ISNULL(dab.wChip_Win,0),'##,##0.##'), CHAR(10)
									, N'活用-新數: ',FORMAT(ISNULL(dab.wChip_Win_New,0),'##,##0.##'), CHAR(10)
									, N'總數: ',FORMAT(ISNULL(dab.wStoreCashChip,0),'##,##0.##'), CHAR(10),CHAR(11),CHAR(10)
									, N'可負數金額: ',FORMAT(@sTmpStoreNegativeAmt,'##,##0.##'), CHAR(10)
									)
									FROM #AutoFindCompNoTable at
									INNER JOIN dbo.mAgent ag 
									ON at.TmpID = @sLoopStart
									AND at.wAgentCodeIn = ag.wAgentCodeIn
									LEFT JOIN cte_SameLocationBal sab
									ON at.wAgentCodeIn = sab.wAgentCodeIn
									AND at.wCurrCode = sab.wCurrCode
									LEFT JOIN cte_DiffLocationBal dab
									ON at.wAgentCodeIn = dab.wAgentCodeIn
									AND at.wCurrCode = dab.wCurrCode
									LEFT JOIN cte_DisplayLocationGrp lg
									ON at.wToLocationGrp = lg.wLocationGrp
									LEFT JOIN dbo.mCompany mc
									ON mc.wCompNo = @pCompNo
                                END

			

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
								INNER JOIN #sAgentBal ab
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

								SET @sLog1TmpErrMsg = CONCAT(
								@pErrMsg,CHAR(10),CHAR(11)
								,cast(@pXML as nvarchar(max)),CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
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
								WHERE tdd.wCompNo = 0 OR (tdd.wCompNo = @pCompNo AND tdd.wCageCodeIn = @pCageCodeIn AND tdd.wCounter = @pCounter)) = 2
								BEGIN                                 
									UPDATE tdd SET 
									tdd.wCompNo = @pCompNo
									,tdd.wCageCodeIn = @pCageCodeIn
									,tdd.wCounter = @pCounter
									,tdd.wAmount = tdd.wAmount + @sTTLTmpCompAmt
									FROM #sTransferModelDtl tdd
										 INNER JOIN #AutoFindCompNoTable at ON at.TmpID = @sLoopStart AND tdd.wRowNum = at.wRowNum AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID
									WHERE tdd.wCompNo = 0 OR (tdd.wCompNo = @pCompNo AND tdd.wCageCodeIn = @pCageCodeIn AND tdd.wCounter = @pCounter AND wChipStoreType = CASE WHEN @sWinFirst = 'Y' THEN 
										CASE WHEN @sNewFirst = 'Y' THEN 'WIN_N' ELSE 'WIN' END ELSE CASE WHEN @sNewFirst = 'Y' THEN 'STORE_C_N' ELSE 'STORE_C' END END)
								END
								ELSE IF(SELECT COUNT(*) FROM #sTransferModelDtl tdd
									 INNER JOIN #AutoFindCompNoTable at ON at.TmpID = @sLoopStart AND tdd.wRowNum = at.wRowNum AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID
								WHERE tdd.wCompNo = 0 OR (tdd.wCompNo = @pCompNo AND tdd.wCageCodeIn = @pCageCodeIn AND tdd.wCounter = @pCounter)) = 1 	
								BEGIN 
									UPDATE tdd SET 
									tdd.wCompNo = @pCompNo
									,tdd.wCageCodeIn = @pCageCodeIn
									,tdd.wCounter = @pCounter
									,tdd.wAmount = tdd.wAmount + @sTTLTmpCompAmt 
									FROM #sTransferModelDtl tdd
											INNER JOIN #AutoFindCompNoTable at ON at.TmpID = @sLoopStart AND tdd.wRowNum = at.wRowNum AND tdd.TranID = at.TranID AND tdd.DtlID = at.DtlID
									WHERE tdd.wCompNo = 0 OR (tdd.wCompNo = @pCompNo AND tdd.wCageCodeIn = @pCageCodeIn AND tdd.wCounter = @pCounter)
								END 
								ELSE
  							    BEGIN
									INSERT INTO #sTransferModelDtl
									SELECT wRowNum = 100000 + (SELECT wRowNum FROM #sRowNumMap WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn AND wCounter = @pCounter AND wStoreType = CASE WHEN @sNewFirst = 'Y' THEN 'STORE_C_N' ELSE 'STORE_C' END)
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
										,wCageCodeIn = @pCageCodeIn
										,wCounter = @pCounter
										,wAmount = @sTTLTmpCompAmt 
										,wPenalty = 0
										,wCurrCode = tdd.wCurrCode			
										,wFxRate = tdd.wFxRate	
										,wFxRateToHKD = tdd.wFxRateToHKD		
										,wRefNo = tdd.wRefNo				
										,wRemark = tdd.wRemark		
										,wSysRemark = tdd.wSysRemark	
										,wLocationGrp = (SELECT CASE WHEN wCompNo = 30 THEN 'philip02' ELSE wLocationGrp END FROM mCompany WHERE wCompNo = @pCompNo)
										,wChipStoreType = CASE WHEN @sNewFirst = 'Y' THEN 'STORE_C_N' ELSE 'STORE_C' END			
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

	-----------------------------提其他貨幣回月RATE 單-------------------------------------
	--1.Tran 1 需改HARD CODE 改為自己COMPNO 轉換貨幣
	--2.Tran 3 From 需要DEL
	--3.Tran 1 To 加入至Tran 3 FROM
	--------------------------------------------------------------------------------------
	/*
	IF @sHardCodeFlow1 = 'Y'
	BEGIN
		--Step 1 
		--1.Tran 1 需改HARD CODE 改為自己COMPNO 轉換貨幣
		DECLARE @sHardCodeFlow1_AmountHKD NUMERIC(18,4) = 0, 
		@sHardCodeFlow1_PenaltyHKD NUMERIC(18,4) = 0, 
		@sHardCodeFlow1_StoreType VARCHAR(10) = '',
		@sHardCodeFlow1_CurrCode VARCHAR(3) = 'HKD',
		@sHardCodeFlow1_ToFxRate NUMERIC(38,32) = 1,
		@sHardCodeFlow1_ToFxRateToHKD NUMERIC(12,6) = 1,
		@sHardCodeFlow1_DtlID INT = 0
		
		SELECT @sHardCodeFlow1_AmountHKD = wAmount , 
		@sHardCodeFlow1_PenaltyHKD = tdd.wPenalty ,
		@sHardCodeFlow1_StoreType = tdd.wChipStoreType ,
		@sHardCodeFlow1_CurrCode = tdd.wCurrCode ,
		@sHardCodeFlow1_ToFxRate = tdd.wFxRate,
		@sHardCodeFlow1_ToFxRateToHKD = tdd.wFxRateToHKD,
		@sHardCodeFlow1_DtlID = tdd.DtlID
		FROM #sTransferModelDtl tdd WHERE tdd.TranID = 1 AND tdd.wTransferTranType = 'TO'

		DELETE tdd FROM #sTransferModelDtl tdd WHERE tdd.TranID = 1 AND tdd.wTransferTranType = 'TO'


		SELECT 
			wRowNum = wRowNum * 1000 
			,RunData = 'Y'
			,TranID = 1
			,DtlID = @sHardCodeFlow1_DtlID
			,wTranSeq = wTranSeq * 1000 
			,wTransferTranType = 'TO'
			,wTransferType 	
			,RowID 				
			,wAgentCodeIn 		
			,wType 				
			,wCompNo 			
			,wCageCodeIn
			,wCounter
			,wAmount = FLOOR(wAmount * tdd.wFxRate)
			,wPenalty = wPenalty * tdd.wFxRate
			,wCurrCode = @sHardCodeFlow1_CurrCode
			,wFxRate = @sHardCodeFlow1_ToFxRate
			,wFxRateToHKD = @sHardCodeFlow1_ToFxRateToHKD
			,wRefNo 				
			,wRemark		
			,wSysRemark 	
			,wLocationGrp
			,wChipStoreType	= @sHardCodeFlow1_StoreType		
			,wPairNum
		INTO #sHardCodeFlow1_tb1
		FROM #sTransferModelDtl tdd 
		WHERE tdd.TranID = 1 AND tdd.wTransferTranType = 'FROM'		

		--Adjust Amount
		SELECT @sHardCodeFlow1_AmountHKD = @sHardCodeFlow1_AmountHKD - wAmount ,
		@sHardCodeFlow1_PenaltyHKD = @sHardCodeFlow1_PenaltyHKD - wPenalty
		FROM #sHardCodeFlow1_tb1

		;WITH cteUpdate AS (
		SELECT TOP 1 * FROM #sHardCodeFlow1_tb1 ORDER BY wTranSeq DESC )

		UPDATE cteUpdate SET cteUpdate.wAmount = cteUpdate.wAmount + @sHardCodeFlow1_AmountHKD, cteUpdate.wPenalty = cteUpdate.wPenalty + @sHardCodeFlow1_PenaltyHKD

		INSERT INTO #sTransferModelDtl
		SELECT * FROM #sHardCodeFlow1_tb1

		--Update PairNum
		UPDATE tdd SET wPairNum = (SELECT wRowNum FROM #sRowNumMap WHERE wCompNo = tdd.wCompNo AND wCageCodeIn = tdd.wCageCodeIn AND wCounter = tdd.wCounter AND wStoreType = tdd.wChipStoreType) 
		FROM #sTransferModelDtl tdd WHERE tdd.TranID = 1
			
		--Step 2
		--2.Tran 3 From 需要DEL
		--但要KEEP 起FxRATE
		DECLARE @sHardCodeFlow1_FxRate NUMERIC(38,32) = 1
		SELECT @sHardCodeFlow1_FxRate = ttd.wFxRate FROM #sTransferModelDtl ttd WHERE TranID = 3 AND wTransferTranType = 'FROM'

		DELETE tdd FROM #sTransferModelDtl tdd WHERE TranID = 3 AND wTransferTranType = 'FROM'

		--Step3
		--3.Tran 1 To 加入至Tran 3 FROM
		INSERT INTO #sTransferModelDtl
		SELECT 
			wRowNum * 10
			,RunData = 'Y'
			,TranID = 3
			,DtlID 
			,wTranSeq 
			,wTransferTranType = 'FROM'
			,wTransferType 	
			,RowID 				
			,wAgentCodeIn 		
			,wType 				
			,wCompNo 	
			,wCageCodeIn
			,wCounter		
			,wAmount  
			,wPenalty 
			,wCurrCode 			
			,wFxRate = @sHardCodeFlow1_FxRate	
			,wFxRateToHKD 		
			,wRefNo 				
			,wRemark		
			,wSysRemark 	
			,wLocationGrp
			,wChipStoreType			
			,wPairNum = 0
		FROM #sTransferModelDtl tdd WHERE tdd.TranID = 1 AND tdd.wTransferTranType = 'TO'

		--Recal Seq			
		UPDATE tdd SET tdd.wTranSeq = t2.SortOrder 
			FROM #sTransferModelDtl tdd
				INNER JOIN (SELECT ROW_NUMBER() OVER (PARTITION BY tdd.TRANID ORDER BY tdd.TRANID,tdd.DtlID,tdd.wTranSeq) AS SortOrder, 
								tdd.* 
								FROM  #sTransferModelDtl tdd 
							) t2 ON tdd.wRowNum = t2.wRowNum;

		--CheckPoint 2
		IF (SELECT COUNT(*) FROM @RunCheckPoint WHERE  CheckPointNum = 2) > 0 BEGIN
			SELECT N'HardCodeFlow1 計算公司零後 交易數據' AS RecordMark, * FROM #sTransferModelDtl ORDER BY TRANID,DtlID,wTranSeq;
		END
	END
	*/
	--------------------------------------------------------------------------------------
	
	------------------------- Fill CompNo Not Equal to Main CompNo------------------------------
	IF @pErrCode = 0 BEGIN

		/*
			--如非提現場..要增加一條現場提款記錄

			--檢查COMPNO 不等於現場
			--會先加入內部交易數據,wPairNum 會相等 100000 + #sRowNumMap (+StoreType)
			
			--之後再加入或修改現場COMPNO 記錄作為提取記錄(如沒有則只會作內部記錄)

			--提單會跳過 - 因為內部轉帳會跳過存入,所以不用多加提取..

			--(修改)提卡不同貨幣 - 因為內部轉帳會跳過存入,所以不用多加提取..
			
		*/
		SELECT IDENTITY(INT) AS TmpID,tddFm.TranID
		,tddFm.wCompNo,tddFm.wCageCodeIn,tddFm.wCounter,tddFm.wPairNum
		,tddFm.DtlID,tddFm.wAgentCodeIn
		,tddFm.wCurrCode,tddFm.wLocationGrp,tddFm.wAmount,tddFm.wFxRate, tddFm.wFxRateToHKD
		,tddTo.wCurrCode AS wToCurrCode, tddTo.wLocationGrp AS wToLocationGrp, tddTo.wAmount AS wToAmount,tddTo.wFxRate AS wToFxRate,tddTo.wFxRateToHKD AS wToFxRateToHKD
		,tddFm.wChipStoreType
		
		INTO #NoEqualCompNoTable 
			FROM #sTransferModelDtl tddFm 
			INNER JOIN 
				(SELECT TranID,wLocationGrp,wCurrCode,wFxRate,wFxRateToHKD, SUM(wAmount) AS wAmount 
				FROM #sTransferModelDtl WHERE wTransferTranType = 'TO' 
				GROUP BY TranID,wLocationGrp,wCurrCode,wFxRate,wFxRateToHKD) tddTo
			ON tddFm.TranID = tddTo.TranID  
			WHERE (tddFm.wCompNo != @pCompNo 
			OR tddFm.wCageCodeIn != @pCageCodeIn 
			OR tddFm.wCounter != @pCounter)
			AND tddFm.wTransferTranType = 'FROM' 
			AND tddFm.wTransferType in ('CHIP','CAPITAL') 
			AND tddFm.wType NOT IN  ('I','M','F','S','C','H','G')
			AND NOT(tddFm.wTransferType = 'CHIP' AND tddFm.wType = 'B' AND tddFm.wCurrCode != tddTo.wCurrCode) 
			AND tddFm.TranID != 400 -- special for 暫存未取
			AND tddFm.TranID NOT BETWEEN 70000 AND 79000

		--CheckPoint 3
		IF (SELECT COUNT(*) FROM @RunCheckPoint WHERE  CheckPointNum = 3) > 0 BEGIN
			SELECT N'公司不等於現場 記錄' as RecordMark, * FROM #NoEqualCompNoTable;
		END
  
		IF (SELECT COUNT(*) FROM #NoEqualCompNoTable) > 0 BEGIN
			SET @sLoopStart = 1;
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #NoEqualCompNoTable))
			BEGIN   

				-- 增加一條現場 TO Record, 作用為之後計算內部轉帳
				-- PairNum 100000 + compno
				UPDATE tdd SET tdd.wPairNum = 100000  
					+ (SELECT wRowNum FROM #sRowNumMap WHERE wCompNo = tdd.wCompNo AND wCageCodeIn = tdd.wCageCodeIn AND wCounter = tdd.wCounter AND wStoreType = tdd.wChipStoreType) 
					FROM  #sTransferModelDtl tdd
					INNER JOIN  #NoEqualCompNoTable at 
					ON at.TmpID = @sLoopStart
						AND tdd.TranID = at.TranID
						AND tdd.DtlID = at.DtlID
						AND tdd.wCompNo = at.wCompNo
						AND tdd.wCageCodeIn = at.wCageCodeIn
						AND tdd.wChipStoreType = at.wChipStoreType;

				INSERT INTO #sTransferModelDtl
					SELECT wRowNum = 20000 
						+ (SELECT wRowNum FROM #sRowNumMap WHERE wCompNo = tdd.wCompNo AND wCageCodeIn = tdd.wCageCodeIn AND wCounter = tdd.wCounter AND wStoreType = tdd.wChipStoreType)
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
						,wCageCodeIn = @pCageCodeIn
						,wCounter = @pCounter	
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
						,wPairNum = 100000  
						+ (SELECT wRowNum FROM #sRowNumMap WHERE wCompNo = tdd.wCompNo AND wCageCodeIn = tdd.wCageCodeIn AND wCounter = tdd.wCounter AND wStoreType = tdd.wChipStoreType)
					FROM #sTransferModelDtl tdd
						 INNER JOIN  #NoEqualCompNoTable at 
						ON at.TmpID = @sLoopStart
							AND tdd.TranID = at.TranID
							AND tdd.DtlID = at.DtlID
							AND tdd.wCompNo = at.wCompNo
							AND tdd.wCageCodeIn = at.wCageCodeIn
							AND tdd.wCounter = at.wCounter
							AND tdd.wChipStoreType = at.wChipStoreType;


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

			SELECT ROW_NUMBER() OVER(ORDER BY TranID) AS RunIndex, TranID 
			INTO #tmpTranIDwithIndex
			FROM #sTransferModelDtl GROUP BY TranID

			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #tmpTranIDwithIndex))
			BEGIN

				--如果提其他館需要在本管加入一條對應類別提款
				--增加 或 加大 現場提款額 記錄, 模擬 現場 提錢
				--如果 貨幣不同, 因為其他場館用RATE 卡轉換時已直接提取, 所以應變為減少
				DECLARE @sTranID_byIndex INT = 0, @sTmpID_ByIndex INT = 0
				SELECT @sTranID_byIndex = TranID FROM #tmpTranIDwithIndex WHERE RunIndex = @sLoopStart
				SELECT @sTmpID_ByIndex = TmpID FROM #NoEqualCompNoTable WHERE TranID = @sTranID_byIndex

				DECLARE @sCurrCheck CHAR(1) = (SELECT TOP 1 CASE WHEN tdd.wCurrCode = tdd2.wCurrCode THEN 'Y' ELSE 'N' END
						FROM #sTransferModelDtl tdd
							INNER JOIN #sTransferModelDtl tdd2 
							ON tdd.TranID = tdd2.TranID  
							AND tdd.wTransferTranType != tdd2.wTransferTranType      
							AND tdd.wPairNum = tdd2.wPairNum 
							AND tdd.wCompNo = tdd2.wCompNo    
							AND tdd.wCageCodeIn = tdd2.wCageCodeIn
							AND tdd.wCounter = tdd2.wCounter       
						WHERE tdd.TranID = @sTranID_byIndex
							AND tdd.wTransferTranType = 'FROM' 
							AND tdd.wTransferType in ('CHIP','CAPITAL')
							AND tdd.wPairNum = 0
							AND tdd.wCompNo = @pCompNo
							AND tdd.wCageCodeIn = @pCageCodeIn
							AND tdd.wCounter = @pCounter)

				IF (ISNULL(@sCurrCheck,'Y') = 'Y')
				BEGIN
				
					IF (SELECT COUNT(1) 
							FROM #sTransferModelDtl tdd
							WHERE tdd.TranID = @sTranID_byIndex
								AND tdd.wTransferTranType = 'FROM' 
								AND tdd.wTransferType in ('CHIP','CAPITAL')
								AND tdd.wPairNum = 0
								AND tdd.wCompNo = @pCompNo
								AND tdd.wCageCodeIn = @pCageCodeIn
								AND tdd.wCounter = @pCounter) = 0
					BEGIN

						-- 要同增加 所有類型
						;WITH cteGrpChip AS (
							SELECT sst.wSeqNo
								,nec.TranID
								,nec.wCurrCode
								,nec.wToCurrCode
								,nec.wFxRate
								,nec.wToFxRate
								,nec.wToFxRateToHKD
								,nec.wChipStoreType
								,nec.wToLocationGrp
							FROM @sSeqTable sst 
							INNER JOIN #NoEqualCompNoTable nec
							ON sst.wOverSea = 'N'
							AND sst.wStoreType = nec.wChipStoreType
							WHERE TranID = @sTranID_byIndex
							GROUP BY sst.wSeqNo
								,TranID
								,wCurrCode
								,wToCurrCode
								,wFxRate
								,wToFxRate
								,wToFxRateToHKD
								,wChipStoreType
								,wToLocationGrp
						)

						INSERT INTO #sTransferModelDtl
							SELECT wRowNum = 200000 + at.wSeqNo 
								,RunData = 'Y'
								,TranID = tdd.TranID				
								,DtlID = (SELECT TOP 1 DtlID FROM #sTransferModelDtl WHERE wPairNum != 0 AND wTransferTranType = 'FROM' AND TranID = @sTranID_byIndex ORDER BY DtlID desc )
								,wTranSeq = 200000 + at.wSeqNo  
								,wTransferTranType = 'FROM'	
								,wTransferType = tdd.wTransferType	
								,RowID = tdd.RowID				
								,wAgentCodeIn = tdd.wAgentCodeIn		
								,wType = tdd.wType				
								,wCompNo = @pCompNo			
								,wCageCodeIn = @pCageCodeIn
								,wCounter = @pCounter
								,wAmount = 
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

						-- 如果本身有提現場, 需要增加MISSING 個種類型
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
							WHERE TranID = @sTranID_byIndex
							GROUP BY TranID
								,wCurrCode
								,wToCurrCode
								,wFxRate
								,wToFxRate
								,wToFxRateToHKD
								,wChipStoreType
								,wToLocationGrp
						), cteMissStoreChip AS (
							SELECT sst.wSeqNo,gc.*
							FROM @sSeqTable sst 
							LEFT JOIN cteGrpChip gc 
							ON sst.wOverSea = 'N'
							AND sst.wStoreType = gc.wChipStoreType						
							LEFT JOIN #sTransferModelDtl tdd
							ON tdd.TranID = gc.TranID
							AND tdd.wCompNo = @pCompNo
							AND tdd.wCageCodeIn = @pCageCodeIn
							AND tdd.wCounter = @pCounter
							AND tdd.wTransferTranType = 'FROM' 
							AND tdd.wTransferType = 'CHIP'
							AND tdd.wType = 'B'
							AND tdd.wChipStoreType = sst.wStoreType
							WHERE gc.wChipStoreType IS NOT NULL
							AND tdd.wChipStoreType IS NULL 
						)
												
						INSERT INTO #sTransferModelDtl
							SELECT wRowNum = 200000 + at.wSeqNo
								,RunData = 'Y'
								,TranID = tdd.TranID				
								,DtlID = (SELECT TOP 1 DtlID FROM #sTransferModelDtl WHERE wPairNum != 0 AND wTransferTranType = 'FROM' AND TranID = @sTranID_byIndex ORDER BY DtlID desc )
								,wTranSeq = 200000 + at.wSeqNo 
								,wTransferTranType = 'FROM'	
								,wTransferType = tdd.wTransferType	
								,RowID = tdd.RowID				
								,wAgentCodeIn = tdd.wAgentCodeIn		
								,wType = tdd.wType				
								,wCompNo = @pCompNo			
								,wCageCodeIn = @pCageCodeIn
								,wCounter = @pCounter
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

						------------------------------------------------------------------------------------------------------------------------------------------------------------------------

						IF	(SELECT COUNT(*)
							FROM #sTransferModelDtl Subtdd
								INNER JOIN  #NoEqualCompNoTable at ON at.TmpID = @sTmpID_ByIndex 
																		AND Subtdd.TranID = at.TranID	
																		AND Subtdd.wTransferTranType = 'FROM' 
																		AND Subtdd.wTransferType in ('CHIP','CAPITAL')) > 0
						BEGIN

							UPDATE tdd Set tdd.wAmount = (SELECT SUM(Subtdd.wAmount)
															FROM #sTransferModelDtl Subtdd
																INNER JOIN  #NoEqualCompNoTable at ON at.TmpID = @sTmpID_ByIndex 
																									  AND Subtdd.TranID = at.TranID	
																									  AND Subtdd.wTransferTranType = 'FROM' 
																									  AND Subtdd.wTransferType in ('CHIP','CAPITAL')
															WHERE Subtdd.wChipStoreType = tdd.wChipStoreType)
								,tdd.DtlID = (SELECT TOP 1 DtlID FROM #sTransferModelDtl WHERE wPairNum != 0 AND wTransferTranType = 'FROM' AND TranID = @sTranID_byIndex ORDER BY DtlID desc )
								,tdd.wTranSeq = 1000
							FROM  #sTransferModelDtl tdd
							WHERE tdd.TranID = @sTranID_byIndex
								AND tdd.wCompNo = @pCompNo
								AND tdd.wCageCodeIn = @pCageCodeIn
								AND tdd.wCounter = @pCounter
								AND tdd.wTransferTranType = 'FROM' 
								AND tdd.wTransferType in ('CHIP','CAPITAL');

						END

					END
				END
				ELSE
				BEGIN											
                
						UPDATE tdd Set tdd.wAmount = tdd.wAmount - ISNULL((SELECT SUM(Subtdd.wAmount) 
														FROM #sTransferModelDtl Subtdd
															INNER JOIN  #NoEqualCompNoTable at ON at.TmpID = @sTmpID_ByIndex 
																								  AND Subtdd.TranID = at.TranID	
																								  AND Subtdd.wTransferTranType = 'TO' 
																								  AND Subtdd.wPairNum != 0),0)
							,tdd.wTranSeq = 1000
						FROM  #sTransferModelDtl tdd
						WHERE tdd.TranID = @sTranID_byIndex
							AND tdd.wCompNo = @pCompNo
							AND tdd.wCageCodeIn = @pCageCodeIn
							AND tdd.wCounter = @pCounter
							AND tdd.wTransferTranType = 'TO' 
							AND tdd.wPairNum = 0

				END              



				--Recal Seq
			
				UPDATE tdd SET tdd.wTranSeq = t2.SortOrder 
					FROM #sTransferModelDtl tdd
						 INNER JOIN	(SELECT ROW_NUMBER() OVER (PARTITION BY tdd.TRANID ORDER BY tdd.TRANID,tdd.DtlID,tdd.wTranSeq) AS SortOrder, 
											tdd.* 
										FROM  #sTransferModelDtl tdd
										WHERE tdd.TranID = @sTranID_byIndex 
									) t2 ON tdd.wRowNum = t2.wRowNum;

				SET @sLoopStart = @sLoopStart + 1;
			END
		END
	END	

	----Update Cash to Local
	----TranID 300 營運海外回M 入數, 要用回M COMPNO
	UPDATE tdd SET tdd.wCompNo = @pCompNo
		, tdd.wCageCodeIn = @pCageCodeIn
		, tdd.wCounter = @pCounter
		FROM #sTransferModelDtl tdd 
		WHERE tdd.wTransferTranType = 'FROM' 
			AND tdd.wTransferType = 'CASH'
			AND (TranID < 300 OR TranID > 399)
			AND (TranID NOT BETWEEN 70000 AND 79000)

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
	--099. Check 合資不達標 CF_NON_STANDARD
	---------------------------
	
	--1. Check Amount Balance 
	--2015-10-20 
	--相同貨幣AMOUNT HKD 相等
	--不同貨幣AMOUNT HKD 相差少於2%
	--not inuse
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
	-- ** 回凍卡出M 因為回M 後自動解凍..要先FREE 額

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

		;WITH cteDayRate AS (
			SELECT wCurr AS wCurrCode
				,wToCurr AS wToCurrCode
				,wFxRate
			FROM #sTransferCentreCurrList
			WHERE wToCurr = 'HKD'
		),cteTransferSum_FreeHold AS (
			SELECT wAgentCodeIn		
				,wCurrCode
				,SUM(wAmount) AS wAmount
			FROM #sTransferModelDtl tmd
			WHERE wTransferType IN ('CAPITAL')
				AND wType = 'H'
				AND wTransferTranType = 'FROM'
			GROUP BY wAgentCodeIn,wCurrCode		
		),cteFmTran AS (
				SELECT TranID, wAgentCodeIn, wCurrCode, SUM(wAmount) AS wAmount
				FROM #sTransferModelDtl
				WHERE wTransferTranType = 'FROM'
					AND wTransferType IN ('CHIP')
					AND wType = 'B'
					AND wPairNum = 0
				GROUP BY TranID, wAgentCodeIn, wCurrCode
		), cteToTran AS (
			SELECT TranID, wAgentCodeIn, wCurrCode, SUM(wAmount) AS wAmount
			FROM #sTransferModelDtl
			WHERE wTransferTranType = 'TO'
				AND wTransferType IN ('CHIP')
				AND wType = 'B'
				AND wPairNum = 0
			GROUP BY TranID, wAgentCodeIn, wCurrCode
		), cteRealToTran AS (
			SELECT tt.wAgentCodeIn,
                    tt.wCurrCode,
                    SUM(tt.wAmount) AS wAmount
			FROM cteToTran tt 
			LEFT JOIN cteFmTran ft
			ON tt.TranID = ft.TranID
			WHERE @sSelfTransfer = 'N' 
			--自己轉帳比自己需要FILTER 走
			OR NOT (@sSelfTransfer = 'Y' AND tt.wAgentCodeIn = ISNULL(ft.wAgentCodeIn,''))
			GROUP BY tt.wAgentCodeIn, tt.wCurrCode
		),cteAgentBalSum_Bal AS (
			SELECT ab.wAgentCodeIn
			,ab.wCurrCode
			,SUM(FLOOR(ISNULL(ab.wStoreCashChip,0)) + FLOOR(ISNULL(ab.wChip_Discount,0)) - ISNULL(ab.wHoldChipAmt,0))
			--加入即時存入作計算, 因月息股本等會先作存卡
			+ ISNULL((SELECT SUM(wAmount) FROM #sTransferChipAmount WHERE wCurrCode = ab.wCurrCode AND wAgentCodeIn = ab.wAgentCodeIn),0)	
			--加入即時存入2 -- 其他戶口轉帳後再提取...團M結算
			--+ ISNULL((SELECT SUM(wStoreCashChip + wChip_Discount) FROM #sAddAgentBalSum WHERE wCurrCode = ab.wCurrCode AND wAgentCodeIn = ab.wAgentCodeIn),0)	
			--加入即時存入3 -- 其他戶口轉帳後再提取...取代之前寫法
			+ ISNULL((SELECT SUM(cteRealToTran.wAmount) FROM cteRealToTran WHERE wCurrCode = ab.wCurrCode AND wAgentCodeIn = ab.wAgentCodeIn),0)	 	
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
		),cteAgentBalSum AS (
			--如果解凍需要補返
			SELECT ab.wAgentCodeIn
			,ab.wCurrCode
			,ab.wBalAmount + ISNULL(fh.wAmount,0) AS wBalAmount
			FROM cteAgentBalSum_Bal ab
			LEFT JOIN cteTransferSum_FreeHold fh
			ON ab.wAgentCodeIn = fh.wAgentCodeIn
			AND ab.wCurrCode = fh.wCurrCode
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
			SET @pErrCode = 10000027;
			--SET @pErrMsg = 'Not enough Credit';
			--SET @pErrMsg = N'全球結存不足';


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
				FROM #sTransferCentreCurrList
				WHERE wToCurr = 'HKD'
			),cteTransferSum_FreeHold AS (
				SELECT wAgentCodeIn		
					,wCurrCode
					,SUM(wAmount) AS wAmount
				FROM #sTransferModelDtl tmd
				WHERE wTransferType IN ('CAPITAL')
					AND wType = 'H'
					AND wTransferTranType = 'FROM'
				GROUP BY wAgentCodeIn,wCurrCode		
			),cteFmTran AS (
				SELECT TranID, wAgentCodeIn, wCurrCode, SUM(wAmount) AS wAmount
				FROM #sTransferModelDtl
				WHERE wTransferTranType = 'FROM'
					AND wTransferType IN ('CHIP')
					AND wType = 'B'
					AND wPairNum = 0
				GROUP BY TranID, wAgentCodeIn, wCurrCode
			), cteToTran AS (
				SELECT TranID, wAgentCodeIn, wCurrCode, SUM(wAmount) AS wAmount
				FROM #sTransferModelDtl
				WHERE wTransferTranType = 'TO'
					AND wTransferType IN ('CHIP')
					AND wType = 'B'
					AND wPairNum = 0
				GROUP BY TranID, wAgentCodeIn, wCurrCode
			), cteRealToTran AS (
				SELECT tt.wAgentCodeIn,
                       tt.wCurrCode,
                       SUM(tt.wAmount) AS wAmount
				FROM cteToTran tt 
				LEFT JOIN cteFmTran ft
				ON tt.TranID = ft.TranID
				WHERE @sSelfTransfer = 'N' 
				--自己轉帳比自己需要FILTER 走
				OR NOT (@sSelfTransfer = 'Y' AND tt.wAgentCodeIn = ISNULL(ft.wAgentCodeIn,''))
				GROUP BY tt.wAgentCodeIn, tt.wCurrCode
			),cteAgentBalSum_Bal AS (
				SELECT ab.wAgentCodeIn
				,ab.wCurrCode
				,SUM(ISNULL(ab.wStoreCashChip,0) + ISNULL(ab.wChip_Discount,0) - ISNULL(ab.wHoldChipAmt,0))
				--加入即時存入作計算, 因月息股本等會先作存卡
				+ ISNULL((SELECT SUM(wAmount) FROM #sTransferChipAmount WHERE wCurrCode = ab.wCurrCode AND wAgentCodeIn = ab.wAgentCodeIn),0)	 
				--加入即時存入2 -- 其他戶口轉帳後再提取...團M結算
				--+ ISNULL((SELECT SUM(wStoreCashChip + wChip_Discount) FROM #sAddAgentBalSum WHERE wCurrCode = ab.wCurrCode AND wAgentCodeIn = ab.wAgentCodeIn),0)	
				--加入即時存入3 -- 其他戶口轉帳後再提取...取代之前寫法
				+ ISNULL((SELECT SUM(cteRealToTran.wAmount) FROM cteRealToTran WHERE wCurrCode = ab.wCurrCode AND wAgentCodeIn = ab.wAgentCodeIn),0)
				AS wBalAmount
				,SUM(ISNULL(ab.wStoreCashChip,0) + ISNULL(ab.wChip_Discount,0))
				--加入即時存入作計算, 因月息股本等會先作存卡
				+ ISNULL((SELECT SUM(wAmount) FROM #sTransferChipAmount WHERE wCurrCode = ab.wCurrCode AND wAgentCodeIn = ab.wAgentCodeIn),0)
				--加入即時存入2 -- 其他戶口轉帳後再提取...團M結算
				--+ ISNULL((SELECT SUM(wStoreCashChip + wChip_Discount) FROM #sAddAgentBalSum WHERE wCurrCode = ab.wCurrCode AND wAgentCodeIn = ab.wAgentCodeIn),0)
				--加入即時存入3 -- 其他戶口轉帳後再提取...取代之前寫法
				+ ISNULL((SELECT SUM(cteRealToTran.wAmount) FROM cteRealToTran WHERE wCurrCode = ab.wCurrCode AND wAgentCodeIn = ab.wAgentCodeIn),0)
				AS wStoreCashChip
				,SUM(ISNULL(ab.wHoldChipAmt,0)) AS wHoldChipAmt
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
			),cteAgentBalSum AS (
				--如果解凍需要補返
				SELECT ab.wAgentCodeIn
				,ab.wCurrCode
				,ab.wBalAmount + ISNULL(fh.wAmount,0) AS wBalAmount
				,ab.wStoreCashChip
				,ab.wHoldChipAmt - ISNULL(fh.wAmount,0) AS wHoldChipAmt
				FROM cteAgentBalSum_Bal ab
				LEFT JOIN cteTransferSum_FreeHold fh
				ON ab.wAgentCodeIn = fh.wAgentCodeIn
				AND ab.wCurrCode = fh.wCurrCode
			), cteAgentBalSum_HKD AS (
				SELECT ab.wAgentCodeIn
				, SUM(ab.wBalAmount * dr.wFxRate) AS wBalAmountHKD
				, SUM(ab.wStoreCashChip * dr.wFxRate) AS wStoreCashChipHKD
				, SUM(ab.wHoldChipAmt * dr.wFxRate) AS wHoldChipAmtHKD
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
				,@sLogAmountNegative = CASE WHEN ag.wStoreNegative = 'Y' THEN ABS(ISNULL(ag.wStoreNegativeAmt, 0)) ELSE 0 END 

				,@pErrMsg = CONCAT(
				N'全球結存不足', CHAR(10),CHAR(10)
				, N'戶口: ', ag.wAgentCode_DisPlay, CHAR(10),CHAR(10)
				, N'提款金額折港幣: ', FORMAT(ts.wAmountHKD,'##,##0.##'), CHAR(10)
				, N'全球結存折港幣: ', FORMAT(cteabs.wStoreCashChipHKD,'##,##0.##'), CHAR(10)
				, N'凍結金額折港幣: ', FORMAT(cteabs.wHoldChipAmtHKD,'##,##0.##'), CHAR(10)
				, N'可負數金額: ',FORMAT(CASE WHEN ag.wStoreNegative = 'Y' THEN ABS(ISNULL(ag.wStoreNegativeAmt, 0)) ELSE 0 END,'##,##0.##'), CHAR(10)
				)

			FROM cteTransferSum_HKD ts
			LEFT JOIN cteAgentBalSum_HKD cteabs
				ON ts.wAgentCodeIn = cteabs.wAgentCodeIn
			INNER JOIN mAgent ag
				ON ag.wAgentCodeIn = ts.wAgentCodeIn
			WHERE (ISNULL(cteabs.wBalAmountHKD,0) 
				- ts.wAmountHKD 
				- CASE WHEN ag.wStoreNegative = 'Y' THEN ISNULL(ag.wStoreNegativeAmt, 0) ELSE 0 END) < 0

			SET @sLogTable = (			
				SELECT * FROM #sTransferModelDtl tmd
					FOR XML RAW('sTransferModelDtl')
			)

			SET @sTmpErrMsg = CONCAT(@pErrMsg,CHAR(10),CHAR(11),CHAR(10),CHAR(11)
			,cast(@pXML as nvarchar(max)),CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
			,'Agent : ',@sLogAgent,CHAR(10),CHAR(11)
			,'Bal : ',@sLogAmountBal,CHAR(10),CHAR(11)
			,'Amount : ',@sLogAmount,CHAR(10),CHAR(11)
			,'AmountNegative : ',@sLogAmountNegative,CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
			,@sLogTable);		
       
			-- Write Log
  			EXEC spa.WriteErrorLog @pMainCompNo, @pCompNo, 'SetTransferCentre_Check', @sTmpErrMsg, @sLogRtnCodeLog OUTPUT, @sLogErrMessageLog OUTPUT        

			--------------------------------------------------------------------------------------------------------------------------

		END
		
		-- 提取貨幣 結存不能少於凍結數				
		IF (@sCheckCredit = 0)
		BEGIN

			;WITH cteTransferSum AS (
			SELECT wAgentCodeIn		
				,wCurrCode
				,SUM(wAmount * CASE WHEN wTransferTranType = 'From' THEN 1 ELSE -1 END)
				--加入即時存入作計算, 因月息股本等會先作存卡
				- ISNULL((SELECT SUM(wAmount) FROM #sTransferChipAmount WHERE wCurrCode = tmd.wCurrCode AND wAgentCodeIn = tmd.wAgentCodeIn),0)
				AS wAmount
			FROM #sTransferModelDtl tmd
			WHERE wTransferType IN ('CHIP')
				AND wType = 'B'
			GROUP BY wAgentCodeIn,wCurrCode		
			),cteTransferSum_FreeHold AS (
			SELECT wAgentCodeIn		
				,wCurrCode
				,SUM(wAmount) AS wAmount
			FROM #sTransferModelDtl tmd
			WHERE wTransferType IN ('CAPITAL')
				AND wType = 'H'
				AND wTransferTranType = 'FROM'
			GROUP BY wAgentCodeIn,wCurrCode		
			), cteBalSum AS (
				SELECT ts.wCurrCode, ts.wAmount - ISNULL(fh.wAmount,0) AS wAmount, ag.wStoreNegative, SUM(FLOOR(ISNULL(ab.wStoreCashChip,0)) + FLOOR(ISNULL(ab.wChip_Discount,0))) AS wStoreCashChip, SUM(ISNULL(ab.wHoldChipAmt,0)) AS wHoldChipAmt
				FROM cteTransferSum ts 
				INNER JOIN dbo.mAgent ag
				ON ts.wAgentCodeIn = ag.wAgentCodeIn
				LEFT JOIN dbo.mAgentBal ab 
				ON ts.wAgentCodeIn = ab.wAgentCodeIn
				AND ts.wCurrCode = ab.wCurrCode
				LEFT JOIN cteTransferSum_FreeHold fh
				ON ts.wAgentCodeIn = fh.wAgentCodeIn
				AND ts.wCurrCode = fh.wCurrCode
				GROUP BY ts.wCurrCode, ts.wAmount, fh.wCurrCode, fh.wAmount, ag.wStoreNegative
			)

			SELECT @sCheckCredit = COUNT(1)			
			FROM cteBalSum
			WHERE wAmount > wStoreCashChip - wHoldChipAmt
			AND wStoreNegative = 'N' AND wAmount > 0
			
			IF (@sCheckCredit > 0)
			BEGIN
  
				SET @pErrCode = 10000028;
				SET @pErrMsg = N'提取貨幣大於凍結存款';

				WITH cteTransferSum AS (
				SELECT wAgentCodeIn		
					,wCurrCode
					,SUM(wAmount * CASE WHEN wTransferTranType = 'From' THEN 1 ELSE -1 END)
					--加入即時存入作計算, 因月息股本等會先作存卡
					- ISNULL((SELECT SUM(wAmount) FROM #sTransferChipAmount WHERE wCurrCode = tmd.wCurrCode AND wAgentCodeIn = tmd.wAgentCodeIn),0)
					AS wAmount
				FROM #sTransferModelDtl tmd
				WHERE wTransferType IN ('CHIP')
					AND wType = 'B'
				GROUP BY wAgentCodeIn,wCurrCode		
				), cteBalSum AS (
					SELECT ag.wAgentCodeIn, ag.wAgentCode_DisPlay, ts.wCurrCode, ts.wAmount, ag.wStoreNegative, SUM(FLOOR(ISNULL(ab.wStoreCashChip,0)) + FLOOR(ISNULL(ab.wChip_Discount,0))) AS wStoreCashChip, SUM(ISNULL(ab.wHoldChipAmt,0)) AS wHoldChipAmt
					FROM cteTransferSum ts 
					INNER JOIN dbo.mAgent ag
					ON ts.wAgentCodeIn = ag.wAgentCodeIn
					LEFT JOIN dbo.mAgentBal ab 
					ON ts.wAgentCodeIn = ab.wAgentCodeIn
					AND ts.wCurrCode = ab.wCurrCode
					GROUP BY ag.wAgentCodeIn, ag.wAgentCode_DisPlay, ts.wCurrCode, ts.wAmount, ag.wStoreNegative
				)
            
				SELECT @pErrMsg	= CONCAT(
				N'提取貨幣大於凍結存款', CHAR(10),CHAR(10)
				, N'戶口: ', wAgentCode_DisPlay, CHAR(10),CHAR(10)
				, N'提取貨幣: ', wCurrCode, CHAR(10),CHAR(10)
				
				, N'提款金額: ', FORMAT(wAmount,'##,##0.##'), CHAR(10)
				, N'可動用金額: ', FORMAT(wStoreCashChip - wHoldChipAmt,'##,##0.##'), CHAR(10),CHAR(10)
								
				, N'全球結存: ', FORMAT(wStoreCashChip,'##,##0.##'), CHAR(10)
				, N'凍結金額: ', FORMAT(wHoldChipAmt,'##,##0.##'), CHAR(10)				
				)		
				FROM cteBalSum 
				WHERE wAmount > wStoreCashChip - wHoldChipAmt
				AND wStoreNegative = 'N' 


				---------------------------------------------------------------------------------------------------------------------------------

				DECLARE         	
				@sHoldLogRtnCodeLog INT,
				@sHoldLogErrMessageLog NVARCHAR(4000),
				@sHoldTmpErrMsg NVARCHAR(MAX),
				@sHoldLogTable NVARCHAR(MAX)
			  

				SET @sLogTable = (			
					SELECT * FROM #sTransferModelDtl tmd
					FOR XML RAW('sTransferModelDtl')
				)

				SET @sHoldTmpErrMsg = CONCAT(@pErrMsg,CHAR(10),CHAR(11),CHAR(10),CHAR(11)
				,cast(@pXML as nvarchar(MAX)),CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
				,@sHoldLogTable);		
       
				-- Write Log
  				EXEC spa.WriteErrorLog @pMainCompNo, @pCompNo, 'SetTransferCentre_Hold', @sHoldTmpErrMsg, @sHoldLogRtnCodeLog OUTPUT, @sHoldLogErrMessageLog OUTPUT    

				----------------------------------------------------------------------------------------------------------------------------------------------------------------------------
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
				clg.wCompNo,clg.wCageCodeIn, clg.wLineGrp, clg.wCounterExcludeLineGrp,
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
				AND	wLineGrp = '') HasRight ON tdd.wCageCodeIn = HasRight.wCageCodeIn
		WHERE tdd.wTransferTranType = 'CHIP' 
			AND HasRight.wHasRight = 'N') > 0
		BEGIN
			SET @pErrCode = 10000029;
			SET @pErrMsg = N'沒有權限提取該場館結存';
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
			SET @pErrCode = 10000030;
			SET @pErrMsg = N'還款金額過大';
		END

		IF((SELECT SUM(CASE WHEN tdd.wAmount + IOU.wTotSetAmt > IOU.wAmount THEN 1 ELSE 0 END)
				FROM #sTransferModelDtl tdd
					 INNER JOIN eSpecialIOUTran IOU ON tdd.wRefNo = IOU.wRefNo AND IOU.wStatus='O' AND IOU.wTranType IN ('CIO','IO','SO','CWO','TSO')
				WHERE wTransferTranType = 'IOU' 
					AND	tdd.wTransferTranType = 'TO') > 0)
		BEGIN
			SET @pErrCode = 10000030;
			SET @pErrMsg = N'還款金額過大';
		END
	END
	-----------------------------------------------------------
	--099. Check 合資不達標 CF_NON_STANDARD
	IF @pErrCode = 0 AND 
	@sBypassInactive <> 'Y' AND
	@sCF_NON_STANDARD = 'Y' AND 
	(SELECT COUNT(1) FROM #sTransferModelDtl dtl WHERE dtl.wTransferTranType = 'FROM' AND dtl.wTransferType='CHIP' AND dtl.wType = 'B') > 0 AND 
	RIGHT(@pGUID,3) IN ('STC','RTC','BTC','EBC')
	BEGIN
		DECLARE @sOldCashOut AS NUMERIC(18,4) = 0
		
		;WITH ctefm AS (
			SELECT dtl.wAgentCodeIn, dtl.wCurrCode, SUM(dtl.wAmount) AS wCashOut FROM #sTransferModelDtl dtl
			WHERE dtl.wAgentCodeIn = @sAgentCodeIn AND dtl.wTransferTranType = 'FROM' AND dtl.wTransferType='CHIP' AND dtl.wType = 'B' AND dtl.wCompNo > 0 AND dtl.wChipStoreType IN ('STORE_C','STORE_CC','STORE_CH','WIN_R','WIN_C','WIN')
			GROUP BY dtl.wAgentCodeIn, dtl.wCurrCode
		)
		SELECT @sOldCashOut = wCashOut
		FROM ctefm

		--099-A --提款 指定舊類 + 無TOKEN | 唔係回M 
		IF @pErrCode = 0 
		AND @sOldCashOut > 0
		AND @sONLock = 'Y' 
		AND ISNULL(@sAppRID,0) = 0
		AND (SELECT COUNT(1) FROM #sTransferModelDtl dtl WHERE dtl.wTransferTranType = 'TO' AND dtl.wTransferType IN ('IOU','SPIOU')) = 0
		AND (SELECT COUNT(1) FROM #sTransferModelDtl dtl WHERE dtl.wTransferTranType = 'TO' AND dtl.wTransferType IN ('CAPITAL') AND dtl.wType IN ('F')) = 0
		BEGIN
			SET @pErrCode = 10000040
			SET @pErrMsg = @sCF_NON_STANDARD_Msg + N'不能取用舊存款' + CHAR(10) + N'新存款為 ' + CAST(CONVERT(REAL,(@sAfter_Amt)/10000) AS VARCHAR(10)) + N'萬'
		END

		--099-B --回M 去第二個戶口 | 指定舊類 + 無TOKEN
		--本戶+同線組不包括
		IF @pErrCode = 0 
		AND @sOldCashOut > 0 
		AND ISNULL(@sAppRID,0) = 0
		AND @sIsRtnMarker_OtherAgent = 'Y'
		BEGIN
			SET @pErrCode = 10000040
			SET @pErrMsg = @sCF_NON_STANDARD_Msg + N'不能取用舊存款-回其他代理M' + CHAR(10) + N'新存款為 ' + CAST(CONVERT(REAL,(@sAfter_Amt)/10000) AS VARCHAR(10)) + N'萬'
		END

	END

	-----------------------------------------------------------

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
			,wCageCodeIn			VARCHAR(14)
			,wCounter				VARCHAR(2)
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
			,wFxRate				NUMERIC(38,32)
			,wFxRateToHKD			NUMERIC(12,6)			
			,wPeriodCodeIn			VARCHAR(14) 
			,wShiftDate				DATE
			,wShift					CHAR(1)
			,wChipStoreType			VARCHAR(10)
			,wCustomerRid			BIGINT
			,wCustomerCName			NVARCHAR(100)			
			,wNeedGroupTran			CHAR(1) DEFAULT('N') --N = 正常 | Y = 需要GROUP | G = GROUP左
			,wPrtPage				INT	-- 1 = Print
		)

		INSERT INTO @TranTable (Update_Seq,TranID,DtlID,wTranSeq,wTranSubSeq,wTransferTranType,wTransferType,wType,wRefNo,RowID,wTranAgentCodeIn
			,wIntAgentCodeIn,wRelateAgentCodeIn,wCompNo,wCageCodeIn,wCounter,wLocationGrp,wCurrCode,wCurDateTime,wRemark,wSysRemark,wIsInternalTran
			,wAmount,wPenalty,wPairNum,wAction,wFxRate,wFxRateToHKD,wChipStoreType,wCustomerRid,wCustomerCName,wNeedGroupTran,wPrtPage)
			SELECT 0,TranID,DtlID,wTranSeq,'0',wTransferTranType,wTransferType,wType,wRefNo,RowID,wAgentCodeIn
				,null,null,wCompNo,wCageCodeIn,wCounter,wLocationGrp,wCurrCode,@sCurDateTime,wRemark,wSysRemark,'N'
				,wAmount,wPenalty,wPairNum,'Y',wFxRate,wFxRateToHKD,wChipStoreType,'-1','','N',1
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
						AND ((Dtl.wTransferType in ('CASH','CAPITAL','IOU','SPIOU','IOUSTORE') AND tt.wCompNo = @pCompNo AND tt.wCageCodeIn = @pCageCodeIn AND tt.wCounter = @pCounter)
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


		SELECT tt.TranID,tt.wCompNo,tt.wCageCodeIn,tt.wCounter,wChipStoreType,tt.wAmount 
		INTO #sSpecialStoreWinAmountLst
		FROM @TranTable tt 
		WHERE tt.wPairNum = 0 
		AND tt.wTransferType = 'CHIP'
		AND tt.wTransferTranType = 'FROM'
		AND tt.wCompNo = @pCompNo
		AND tt.wCageCodeIn = @pCageCodeIn
		AND tt.wCounter = @pCounter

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
			,tt.wCageCodeIn		AS wFmCageCodeIn
			,tt.wCounter		AS wFmCounter
			,Dtl.wCompNo		AS wToCompNo
			,Dtl.wCageCodeIn	AS wToCageCodeIn
			,Dtl.wCounter		AS wToCounter			
					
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
			- ISNULL(CASE WHEN tt.wTransferType IN ('CHIP','CAPITAL') AND tt.wType IN ('I','M','S','F','C','G') AND 
				Dtl.wTransferType IN ('CHIP','CAPITAL') AND Dtl.wType IN ('I','M','S','F','C','G') 
				THEN (SELECT SUM(wAmount + wPenalty) FROM @TranTable WHERE TranID = tt.TranID AND wTransferType IN ('IOU','SPIOU') AND wTransferTranType = 'TO') ELSE 0 END,0) 			
			AS wAmount	
			
			,(CASE 
			WHEN tt.wCurrCode != Dtl.wCurrCode THEN (tt.wAmount  + tt.wPenalty)  * ((Dtl.wAmount + Dtl.wPenalty) / Dtl.wTllToAmount)
			WHEN Dtl.wTransferType IN ('IOU','SPIOU') THEN Dtl.wAmount + Dtl.wPenalty
			ELSE tt.wAmount + tt.wPenalty END 
			- ISNULL(CASE WHEN tt.wTransferType IN ('CHIP','CAPITAL') AND tt.wType IN ('I','M','S','F','C','G') AND 
				Dtl.wTransferType IN ('CHIP','CAPITAL') AND Dtl.wType IN ('I','M','S','F','C','G') 
				THEN (SELECT SUM(wAmount + wPenalty) FROM @TranTable WHERE TranID = tt.TranID AND wTransferType IN ('IOU','SPIOU') AND wTransferTranType = 'TO') ELSE 0 END,0) )
			* CASE WHEN tt.wCurrCode != Dtl.wCurrCode THEN tt.wFxRate ELSE 1 END 
			AS wToAmount	
			,'N' AS wIsCheck
			,Dtl.wRefno		
			,Dtl.wTransferType AS wTransferType
		INTO #sSpecialStoreWinLst 
		FROM @TranTable tt
			 INNER JOIN (SELECT tdd.*
							,ChipDtl.wIOURefNo , ChipDtl.wRefNoOrg AS wChipwRefNoOrg , CapDtl.wRefNoOrg AS wCapRefNoOrg
							,(SELECT SUM(wAmount + wPenalty) FROM #sTransferModelDtl WHERE TranID = tdd.TranID AND wTransferTranType = tdd.wTransferTranType AND wPairNum = tdd.wPairNum) AS wTllToAmount
							FROM #sTransferModelDtl tdd 
								 LEFT JOIN #sChipTranDtl ChipDtl ON tdd.DtlID = ChipDtl.DtlID
								 LEFT JOIN #sCapitalTranDtl CapDtl ON tdd.DtlID = CapDtl.DtlID
							WHERE tdd.wTransferTranType = 'TO'						
						) AS Dtl ON tt.TranID = Dtl.TranID 
									AND tt.wTransferTranType != Dtl.wTransferTranType
									AND ((tt.wCompNo != Dtl.wCompNo OR tt.wCageCodeIn != Dtl.wCageCodeIn OR tt.wCounter != Dtl.wCounter) OR tt.wCurrCode != Dtl.wCurrCode)
									AND tt.wTransferTranType = 'FROM'
									AND tt.wPairNum = Dtl.wPairNum
			LEFT JOIN #sChipTranDtl ChipDtl	ON tt.DtlID = ChipDtl.DtlID 
			LEFT JOIN #sCapitalTranDtl CapDtl ON tt.DtlID = CapDtl.DtlID							
		WHERE
			-- Chip I TO CASH -- 如果係存單類,因有部份提單,或提多單. 要FILTER 走
			-- IOU 如果部份提單後會FILTER 走左,所以要加返
			(
				(
					(
					tt.wTransferType IN ('CHIP','CAPITAL') AND tt.wType IN ('I','M','S','F','C','G')
					AND ISNULL(ChipDtl.wRefNoOrg,'') = ISNULL(dtl.wChipwRefNoOrg,'')
					AND ISNULL(CapDtl.wRefNoOrg,'') = ISNULL(dtl.wCapRefNoOrg,'')
					)
				OR Dtl.wTransferType IN ('IOU','SPIOU')
				)
				-- OTHER
				OR (tt.wTransferType NOT IN ('CHIP','CAPITAL') OR tt.wType NOT IN ('I','M','S','F','C','G'))
			)
			-- 凍結存款不用做任何內部交易
			AND NOT (tt.wTransferType = 'CAPITAL' AND tt.wType = 'H')
			AND (SELECT COUNT(*) FROM #sSpecialStoreWinAmountLst) > 1
			AND tt.wCompNo = @pCompNo
			AND tt.wCageCodeIn = @pCageCodeIn
			AND tt.wCounter = @pCounter
			AND tt.TranID NOT BETWEEN 70000 AND 79000

	  --CheckPoint 12
	  IF (SELECT COUNT(1) FROM @RunCheckPoint WHERE  CheckPointNum = 12) > 0 BEGIN
	  	SELECT N'需要修正數據源' AS RecordMark, * 
	  		FROM #sSpecialStoreWinLst
	  END  
	  
	  --Speaical handle Amount from STORE and WIN
	  --如果同時提存C 贏錢 再還會JOIN 錯AMOUNT, 需要修正
	  --做法為計算最後提款數再JOIN 回原數據
	  IF ((SELECT COUNT(*) FROM #sSpecialStoreWinAmountLst) > 1 )
	  BEGIN
  
		--因為不同貨幣用比例計算,所以需要先修正..
		IF ((SELECT TOP 1 CASE WHEN wFmCurrCode != wToCurrCode THEN 'Y' END FROM #sSpecialStoreWinLst) = 'Y')
		BEGIN  

			;WITH cteSumDiffCurrCodeFmAmt AS(
				SELECT TranID, wFmCompNo, wFmCageCodeIn, wFmCounter, SUM(wAmount) AS wAmount, SUM(wToAmount) AS wToAmount
				FROM #sSpecialStoreWinLst
				GROUP BY TranID, wFmCompNo, wFmCageCodeIn, wFmCounter
			), cteSumDiffCurrCodeToAmt AS(
				SELECT TranID, wToCompNo, wToCageCodeIn, wToCounter, SUM(wAmount) AS wAmount, SUM(wToAmount) AS wToAmount
				FROM #sSpecialStoreWinLst
				GROUP BY TranID, wToCompNo, wToCageCodeIn, wToCounter
			)

			UPDATE sswl SET 
			wAmount = CASE WHEN Fmsdcca.wAmount < Tosdcca.wAmount THEN Fmsdcca.wAmount ELSE Tosdcca.wAmount END,
			wToAmount = CASE WHEN Fmsdcca.wToAmount < Tosdcca.wToAmount THEN Fmsdcca.wToAmount ELSE Tosdcca.wToAmount END 
			FROM #sSpecialStoreWinLst sswl
			INNER JOIN cteSumDiffCurrCodeFmAmt Fmsdcca
			ON sswl.wFmCompNo = Fmsdcca.wFmCompNo
			AND sswl.wFmCageCodeIn = Fmsdcca.wFmCageCodeIn
			AND sswl.wFmCounter = Fmsdcca.wFmCounter
			AND sswl.TranID = Fmsdcca.TranID
			INNER JOIN cteSumDiffCurrCodeToAmt Tosdcca
			ON sswl.wToCompNo = Tosdcca.wToCompNo
			AND sswl.wToCageCodeIn = Tosdcca.wToCageCodeIn
			AND sswl.wToCounter = Tosdcca.wToCounter
			AND sswl.TranID = Tosdcca.TranID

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
				ON sswl.TranID = sswal.TranID
				AND sswl.wFmCompNo = sswal.wCompNo
				AND sswl.wFmCageCodeIn = sswal.wCageCodeIn
				AND sswl.wFmCounter = sswal.wCounter
				AND sswl.TmpID = @sLoopStart
				AND sswl.wChipStoreType = sswal.wChipStoreType

				SET @sSpecialAmount = ISNULL(@sSpecialAmount,0)

				-- 修正記錄
				UPDATE sswl SET 
				wAmount = CASE WHEN wAmount >= @sSpecialAmount THEN @sSpecialAmount ELSE wAmount END
				,wToAmount = CASE WHEN wAmount >= @sSpecialAmount THEN @sSpecialAmount ELSE wAmount END * CASE WHEN sswl.wFmCurrCode != sswl.wToCurrCode THEN sswl.wFmFxRate ELSE 1 END  
				,wIsCheck = 'Y'         
				,@sFixAmount = CASE WHEN wAmount >= @sSpecialAmount THEN @sSpecialAmount ELSE wAmount END
				,@sFixAmountHKD = CASE WHEN wAmount >= @sSpecialAmount THEN @sSpecialAmount ELSE wAmount END * CASE WHEN sswl.wFmCurrCode != sswl.wToCurrCode THEN sswl.wFmFxRate ELSE 1 END                 
				FROM #sSpecialStoreWinLst sswl
				WHERE sswl.TmpID = @sLoopStart
				
				-- Chip Tran 會拎原本數值做內部數..所以不用修正
				-- 而IOU 或者 不用CURRCODE 因為會用結果推算所以需要修正
				IF (((SELECT COUNT(*) FROM #sSpecialStoreWinLst WHERE wTransferType IN ('IOU','SPIOU')) > 0) OR 
				 ((SELECT TOP 1 CASE WHEN wFmCurrCode != wToCurrCode THEN 'Y' END FROM #sSpecialStoreWinLst) = 'Y'))
				BEGIN 
					-- 修正次記錄
					UPDATE sswl SET 
					wAmount = sswl.wAmount - @sFixAmount
					,wToAmount = sswl.wToAmount - @sFixAmountHKD
					FROM #sSpecialStoreWinLst sswl
					INNER JOIN 
					#sSpecialStoreWinLst sswl_Org
					ON sswl.TranID = sswl_Org.TranID
					AND sswl.wFmCompNo = sswl_Org.wFmCompNo
					AND sswl.wFmCageCodeIn = sswl_Org.wFmCageCodeIn
					AND sswl.wFmCounter = sswl_Org.wFmCounter
					AND sswl.wToCompNo = sswl_Org.wToCompNo
					AND sswl.wToCageCodeIn = sswl_Org.wToCageCodeIn
					AND sswl.wToCounter = sswl_Org.wToCounter
					AND sswl.wTranSeq = sswl_Org.wTranSeq	
					AND sswl.wChipStoreType != sswl_Org.wChipStoreType
					WHERE sswl_Org.TmpID = @sLoopStart 
					AND sswl.wIsCheck = 'N' 
				END
                
				-- 修正不同貨幣其他記錄 - 因為不同貨幣按比例處理, 所以所有AMOUNT 會以該館最大可支付數(回M SUM 數)記錄, 使用後要扣減 同類型金額
				IF ((SELECT TOP 1 CASE WHEN wFmCurrCode != wToCurrCode THEN 'Y' END FROM #sSpecialStoreWinLst) = 'Y')
				BEGIN              
					UPDATE sswl SET 
					wAmount = sswl.wAmount - @sFixAmount
					,wToAmount = sswl.wToAmount - @sFixAmountHKD
					FROM #sSpecialStoreWinLst sswl
					INNER JOIN 
					#sSpecialStoreWinLst sswl_Org
					ON sswl.TranID = sswl_Org.TranID
					AND sswl.wFmCompNo = sswl_Org.wFmCompNo
					AND sswl.wFmCageCodeIn = sswl_Org.wFmCageCodeIn
					AND sswl.wFmCounter = sswl_Org.wFmCounter
					AND sswl.wToCompNo = sswl_Org.wToCompNo
					AND sswl.wToCageCodeIn = sswl_Org.wToCageCodeIn
					AND sswl.wToCounter = sswl_Org.wToCounter
					AND sswl.wChipStoreType = sswl_Org.wChipStoreType
					WHERE sswl_Org.TmpID = @sLoopStart 
					AND sswl.wIsCheck = 'N'

				END  

				-- 扣掉POOL 中金額
				UPDATE sswal SET
				wAmount = @sSpecialAmount - sswl.wAmount
				FROM #sSpecialStoreWinLst sswl 
				INNER JOIN            
				#sSpecialStoreWinAmountLst sswal
				ON sswl.TranID = sswal.TranID
				AND sswl.wFmCompNo = sswal.wCompNo
				AND sswl.wFmCageCodeIn = sswal.wCageCodeIn
				AND sswl.wFmCounter = sswal.wCounter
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
			,tt.wCageCodeIn		AS wFmCageCodeIn
			,tt.wCounter		AS wFmCounter
			,Dtl.wCompNo		AS wToCompNo
			,Dtl.wCageCodeIn	AS wToCageCodeIn
			,Dtl.wCounter		AS wToCounter					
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
			WHEN tt.wCurrCode != Dtl.wCurrCode THEN (tt.wAmount  + tt.wPenalty) * CASE WHEN @sIsRecalStoreType = 'Y' THEN 1 ELSE ((Dtl.wAmount + Dtl.wPenalty) / Dtl.wTllToAmount) END
			WHEN Dtl.wTransferType IN ('IOU','SPIOU') THEN Dtl.wAmount + Dtl.wPenalty 
			ELSE tt.wAmount  + tt.wPenalty END 			
			- ISNULL(CASE WHEN tt.wTransferType IN ('CHIP','CAPITAL') AND tt.wType IN ('I','M','S','F','C','G') AND 
				Dtl.wTransferType IN ('CHIP','CAPITAL') AND Dtl.wType IN ('I','M','S','F','C','G') 
				THEN (SELECT SUM(wAmount + wPenalty) FROM @TranTable WHERE TranID = tt.TranID AND wTransferType IN ('IOU','SPIOU') AND wTransferTranType = 'TO') ELSE 0 END,0) 			
			AS wAmount	
			
			,(CASE 
			WHEN tt.wCurrCode != Dtl.wCurrCode THEN (tt.wAmount  + tt.wPenalty) * CASE WHEN @sIsRecalStoreType = 'Y' THEN 1 ELSE ((Dtl.wAmount + Dtl.wPenalty) / Dtl.wTllToAmount) END 
			WHEN Dtl.wTransferType IN ('IOU','SPIOU') THEN Dtl.wAmount + Dtl.wPenalty
			ELSE tt.wAmount + tt.wPenalty END 
			- ISNULL(CASE WHEN tt.wTransferType IN ('CHIP','CAPITAL') AND tt.wType IN ('I','M','S','F','C','G') AND 
				Dtl.wTransferType IN ('CHIP','CAPITAL') AND Dtl.wType IN ('I','M','S','F','C','G') 
				THEN (SELECT SUM(wAmount + wPenalty) FROM @TranTable WHERE TranID = tt.TranID AND wTransferType IN ('IOU','SPIOU') AND wTransferTranType = 'TO') ELSE 0 END,0) )
			* CASE WHEN tt.wCurrCode != Dtl.wCurrCode THEN tt.wFxRate ELSE 1 END 
			AS wToAmount			
			--因為罰息改回跟IOU單所以封返
			--,CASE WHEN (tt.wPenalty > 0 OR Dtl.wPenalty > 0) AND tt.wCurrCode != Dtl.wCurrCode THEN 'D' ELSE 'M' END AS wRateType
			,@sRateBase AS wRateType
			,CASE WHEN Dtl.wTransferType IN ('IOU','SPIOU') THEN Dtl.wRefNo ELSE '' END AS wRefNo
		FROM @TranTable tt
			 INNER JOIN (SELECT tdd.*
							,ChipDtl.wIOURefNo , ChipDtl.wRefNoOrg AS wChipwRefNoOrg , CapDtl.wRefNoOrg AS wCapRefNoOrg
							,(SELECT SUM(wAmount + wPenalty) FROM #sTransferModelDtl WHERE TranID = tdd.TranID AND wTransferTranType = tdd.wTransferTranType AND wPairNum = tdd.wPairNum) AS wTllToAmount
							FROM #sTransferModelDtl tdd 
								 LEFT JOIN #sChipTranDtl ChipDtl ON tdd.DtlID = ChipDtl.DtlID
								 LEFT JOIN #sCapitalTranDtl CapDtl ON tdd.DtlID = CapDtl.DtlID
							WHERE tdd.wTransferTranType = 'TO'						
						) AS Dtl ON tt.TranID = Dtl.TranID 
									AND tt.wTransferTranType != Dtl.wTransferTranType
									AND ((tt.wCompNo != Dtl.wCompNo OR tt.wCageCodeIn != Dtl.wCageCodeIn OR tt.wCounter != Dtl.wCounter) OR tt.wCurrCode != Dtl.wCurrCode )
									AND tt.wTransferTranType = 'FROM'
									AND tt.wPairNum = Dtl.wPairNum
			LEFT JOIN #sChipTranDtl ChipDtl	ON tt.DtlID = ChipDtl.DtlID 
			LEFT JOIN #sCapitalTranDtl CapDtl ON tt.DtlID = CapDtl.DtlID							
		WHERE
			-- Chip I TO CASH -- 如果係存單類,因有部份提單,或提多單. 要FILTER 走
			-- IOU 如果部份提單後會FILTER 走左,所以要加返
			((tt.wTransferType IN ('CHIP','CAPITAL') AND tt.wType IN ('I','M','S','F','C','G')
			AND ISNULL(ChipDtl.wRefNoOrg,'') = ISNULL(dtl.wChipwRefNoOrg,'')
			AND ISNULL(CapDtl.wRefNoOrg,'') = ISNULL(dtl.wCapRefNoOrg,''))
			OR Dtl.wTransferType IN ('IOU','SPIOU')
			)
			-- OTHER
			OR (tt.wTransferType NOT IN ('CHIP','CAPITAL') OR tt.wType NOT IN ('I','M','S','F','C','G'))
			-- 凍結存款不用做任何內部交易
			AND NOT (tt.wTransferType = 'CAPITAL' AND tt.wType = 'H')
      ), cteInternalSubSource AS (
		-- 如果重新JOIN 完修正RECORD , 數字會係最後數,所以GROUP 埋佢
		SELECT 
		cis.TranID
		,cis.id_num
		,cis.wFmCompNo
		,cis.wFmCageCodeIn
		,cis.wFmCounter
		,cis.wToCompNo	
		,cis.wToCageCodeIn
		,cis.wToCounter	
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
		,ISNULL(sswl.wRefno,cis.wRefNo) AS wRefNo
		,cis.wRateType
		FROM cteInternalSource cis
		LEFT JOIN 
		#sSpecialStoreWinLst sswl
		ON cis.TranID = sswl.TranID		
		AND cis.id_num = sswl.id_num
		AND	cis.wFmCompNo = sswl.wFmCompNo
		AND cis.wFmCageCodeIn = sswl.wFmCageCodeIn
		AND cis.wFmCounter = sswl.wFmCounter
		AND cis.wToCompNo = sswl.wToCompNo
		AND cis.wToCageCodeIn = sswl.wToCageCodeIn
		AND cis.wToCounter = sswl.wToCounter
		AND cis.wChipStoreType = sswl.wChipStoreType
		WHERE ISNULL(sswl.wAmount,cis.wAmount) > 0
	  ), cteInternal AS (
		SELECT * FROM cteInternalSubSource
		GROUP BY 
		TranID
		,id_num
		,wFmCompNo
		,wFmCageCodeIn
		,wFmCounter
		,wToCompNo		
		,wToCageCodeIn
		,wToCounter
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
		,wRateType
	  )
	  
	  --有機會同一個館多過一條飛數, 需要GROUP 埋
	  SELECT IDENTITY(INT) AS TmpID
	  ,TranID
	  ,id_num
	  ,wFmCompNo
	  ,wFmCageCodeIn
	  ,wFmCounter
	  ,wToCompNo
	  ,wToCageCodeIn
	  ,wToCounter	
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

	  ,ROUND(SUM(wAmount),0) AS wAmount
	  ,ROUND(SUM(wToAmount),0) AS wToAmount
	  ,wRateType
	  INTO #InternalTranTable 
	  FROM cteInternal 
	  WHERE wAmount > 0
	  GROUP BY 
	  TranID
	  ,id_num
	  ,wFmCompNo
	  ,wFmCageCodeIn
	  ,wFmCounter
	  ,wToCompNo
	  ,wToCageCodeIn
	  ,wToCounter		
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
	  ,wRateType


	  --Special Handle
	  DELETE itt
	  FROM #InternalTranTable itt WHERE itt.TranID BETWEEN 70000 AND 79000 AND wFmTransferType = 'CASH'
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

				IF	@sResultAmount > 0 
				BEGIN
					SELECT @sTTLAmount = SUM(wToAmount)
					FROM #InternalTranTable
					WHERE TranID = @sAdjTranID
					AND wFmCurrCode != wToCurrCode

					IF	(
					SELECT  COUNT(*)
					FROM #InternalTranTable
					WHERE TranID = @sAdjTranID
					AND wFmCurrCode != wToCurrCode ) = @sResultAmount - @sTTLAmount
					BEGIN
						;WITH cteUpdateData AS (
						SELECT TOP 1000 *
						FROM #InternalTranTable
						WHERE TranID = @sAdjTranID
						AND wFmCurrCode != wToCurrCode
						ORDER BY wToAmount desc)
                    
						UPDATE cteUpdateData SET 
						wToAmount = wToAmount + 1
					END
					ELSE
					BEGIN

						;WITH cteUpdateData AS (
						SELECT TOP 1 *
						FROM #InternalTranTable
						WHERE TranID = @sAdjTranID
						AND wFmCurrCode != wToCurrCode
						ORDER BY wToAmount desc)
                    
						UPDATE cteUpdateData SET 
						wToAmount = wToAmount + (@sResultAmount - @sTTLAmount)

					END
					
				END

				SET @sLoopStart = @sLoopStart + 1
			END          	

		END    

		--1蚊雞調整, 只有不同貨幣先需要調整 -- IOU
		IF ((SELECT COUNT(*) FROM #InternalTranTable WHERE wFmCurrCode != wToCurrCode AND wToTransferType = 'IOU' AND (SELECT COUNT(*) FROM #sResultTransferAmount) = 0) > 0)
		BEGIN
			SET @sLoopStart = 1
			
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sIOUResultTransferAmount))
			BEGIN
				DECLARE @sI_ResultAmount NUMERIC(18,4),@sI_TTLAmount NUMERIC(18,4), @sI_AdjTranID INT, @sI_AdjCompNo INT  
				
				SELECT @sI_ResultAmount = wAmount,
				@sI_AdjTranID = TranID,
				@sI_AdjCompNo = wCompNo
				FROM #sIOUResultTransferAmount
				WHERE TmpID = @sLoopStart
							
				IF	@sResultAmount > 0 
				BEGIN
					SELECT @sI_TTLAmount = SUM(wToAmount)
					FROM #InternalTranTable
					WHERE TranID = @sI_AdjTranID
					AND wToCompNo = @sI_AdjCompNo
					AND wFmCurrCode != wToCurrCode 
					AND wToTransferType = 'IOU'
								
					;WITH cteUpdateData AS (
					SELECT TOP 1 *
					FROM #InternalTranTable
					WHERE TranID = @sI_AdjTranID
					AND wToCompNo = @sI_AdjCompNo
					AND wFmCurrCode != wToCurrCode 
					AND wToTransferType = 'IOU'
					ORDER BY wToAmount desc)
                    
					UPDATE cteUpdateData SET 
					wToAmount = wToAmount + (@sI_ResultAmount - @sI_TTLAmount)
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
					不同LocationGrp 不同 CurrCode		--RATE + Map table
			
			*/

			WHILE (@sLoopStart <= @sInternalLoopCount)
			BEGIN

				DECLARE @sTranCase CHAR(1), @sid_num INT
				, @sToCompNo INT, @sToCageCodeIn VARCHAR(14), @sToCounter VARCHAR(2)
				, @sToLocationGrp VARCHAR(15)
				, @sFmAmount NUMERIC(18,4)
				, @sToAmount NUMERIC(18,4), @sToCurrCode VARCHAR(5), @sToFxRate NUMERIC(38,32), @sToFxRateToHKD NUMERIC(12,6)
				, @sSameCurrCode CHAR(1) -- 如果不同貨幣,則直接提取,而不需要存入當地 --(OP#2611)2017-01-03 修改為需要先存入再提取
				, @sToTransferType VARCHAR(10) -- 唔同貨幣或者 提卡回M / 提卡凍M 先要提取, 唔同貨幣會各自提取, 而轉帳會由最後一條直接提取
				, @sRateType VARCHAR(1) 

				SELECT @sTranCase = CASE 
				WHEN wFmLocationGrp = wToLocationGrp AND wFmCurrCode = wToCurrCode THEN 1
				WHEN wFmLocationGrp = wToLocationGrp AND wFmCurrCode != wToCurrCode THEN 2
				WHEN wFmLocationGrp != wToLocationGrp AND wFmCurrCode != wToCurrCode THEN 3 
				WHEN wFmLocationGrp != wToLocationGrp AND wFmCurrCode = wToCurrCode THEN 4 END
				, @sid_num = id_num
				, @sToCompNo = wToCompNo, @sToCageCodeIn = wToCageCodeIn, @sToCounter = wToCounter
				, @sToLocationGrp = wToLocationGrp
				, @sFmAmount = wAmount
				, @sToAmount = wToAmount, @sToCurrCode = wToCurrCode, @sToFxRate = wToFxRate, @sToFxRateToHKD = wToFxRateToHKD
				, @sSameCurrCode = CASE WHEN wFmCurrCode = wToCurrCode THEN 'Y' ELSE 'N' END 
				, @sToTransferType = wToTransferType
				, @sRateType = wRateType
				FROM #InternalTranTable WHERE TmpID = @sLoopStart;

				--Get Rate AgentCodeIn---------------------------------------------------
				DECLARE @sAgentCodeIn_Rate VARCHAR(14) ,@sCustomerRid_Rate BIGINT 

				SELECT TOP 1 @sAgentCodeIn_Rate = ag.wAgentCodeIn, @sCustomerRid_Rate = RowID 
				FROM dbo.mCustomer Cust
				RIGHT JOIN 
				(SELECT TOP 1 wAgentCodeIn,wCName FROM mAgent  WHERE wType = 'STORE' AND wAgentCode = CASE WHEN @sRateType = 'D' THEN 'RATE' ELSE 'RATE2' END) ag
				ON Cust.wAgentCodeIn = ag.wAgentCodeIn

				-----------------------------------------------------

				IF  @sTranCase = 1 
				BEGIN

					--Internal Tranaction
					--AA1 
					--星際 轉5萬到 銀河
					--1. AA1 CompNo 10 Out 5萬			-- (星)自己戶口 提
					--**2. 銀河卡 CompNo 10 IN 5萬		-- (星)銀河卡   存
					--**3. 星際卡 CompNo 21 Out 5萬		-- (銀)星際卡	提
					--**4. AA1 CompNo 21 IN 5萬			-- (銀)自己戶口  存
					--**5. AA1 CompNo 21 OUT 5萬			-- (銀)自己戶口  提 跨貨幣

					--** 為內部卡交易
					-----------------------------------------

					--1. AA1 CompNo 10 Out 5萬
					UPDATE tt set wIntAgentCodeIn = (SELECT TOP 1 wAgentCodeIn FROM mAgent WHERE wType = 'STOREC' AND wCompNo = @sToCompNo AND wStatus = 'A')
						, wIsInternalTran = CASE WHEN wPairNum = 0 THEN 'N' ELSE 'Y' END
						, wPrtPage = CASE WHEN wPairNum = 0 THEN 1 ELSE 0 END
						, wAmount = FLOOR(wAmount)
					FROM @TranTable tt 
						WHERE id_num = (SELECT id_num FROM #InternalTranTable WHERE TmpID = @sLoopStart);

					--2. 銀河卡 CompNo 10 IN 5萬
					INSERT INTO @TranTable
					SELECT Update_Seq = 0
						,TranID
						,DtlID
						,wTranSeq
						,wTranSubSeq = 1 + 10 * (@sLoopStart - 1) 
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
						,wCageCodeIn
						,wCounter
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
						,wNeedGroupTran = 'N'
						,wPrtPage = 0
					FROM @TranTable tt 
					WHERE id_num = @sid_num;

					--3. 星際卡 CompNo 21 Out 5萬
					INSERT INTO @TranTable
					SELECT Update_Seq = 0
						,TranID
						,DtlID
						,wTranSeq
						,wTranSubSeq = 2 + 10 * (@sLoopStart - 1)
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
						,wCageCodeIn = @sToCageCodeIn
						,wCounter = @sToCounter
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
						,wNeedGroupTran = 'N'
						,wPrtPage = 0
					FROM @TranTable tt 
					WHERE id_num = @sid_num;
		
					--4. AA1 CompNo 21 IN 5萬
					INSERT INTO @TranTable
					SELECT Update_Seq = 0
						,TranID
						,DtlID
						,wTranSeq
						,wTranSubSeq = 3 + 10 * (@sLoopStart - 1)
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
						,wCageCodeIn = @sToCageCodeIn
						,wCounter = @sToCounter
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
						,wChipStoreType = CASE WHEN tt.TranID BETWEEN 70000 AND 79000 THEN (SELECT TOP 1 ft.wChipStoreType FROM @TranTable ft WHERE ft.TranID = tt.TranID AND ft.wTransferTranType = 'TO') ELSE ISNULL(tt.wChipStoreType,'STORE_C') END  
						,wCustomerRid = (SELECT TOP 1 RowID FROM dbo.mCustomer Cust
							INNER JOIN 
							(SELECT TOP 1 wAgentCodeIn,wCName FROM mAgent WHERE wType = 'STOREC' AND wCompNo = tt.wCompNo AND wStatus = 'A') ag
							ON Cust.wAgentCodeIn = ag.wAgentCodeIn
							AND Cust.wCustCName = ag.wCName)
						,wCustomerCName = (SELECT TOP 1 wCName FROM mAgent WHERE wType = 'STOREC' AND wCompNo = tt.wCompNo AND wStatus = 'A')                   
						,wNeedGroupTran = 'N'
						,wPrtPage = 0
					FROM @TranTable tt 
					WHERE id_num = @sid_num
						AND tt.wPairNum != 0
						AND ((tt.wTransferType = 'CHIP' AND tt.wType != 'I')
						OR (tt.wTransferType = 'CAPITAL' AND tt.wType NOT IN ('M','S','F','C','G')));

				END

                IF	@sTranCase = 2 
				BEGIN
					--1. AA1 CompNo 10 Out 5萬 CNY
					UPDATE tt set wIntAgentCodeIn = @sAgentCodeIn_Rate
						, wIsInternalTran = CASE WHEN wPairNum = 0 OR @sSameCurrCode = 'N' THEN 'N' ELSE 'Y' END
						, wPrtPage = 0
						, wAmount = FLOOR(wAmount)                      
					FROM @TranTable tt 
						WHERE id_num = @sid_num;

					--2. Rate CompNo 10 IN 5萬 CNY
					INSERT INTO @TranTable
					SELECT Update_Seq = 0
						,TranID
						,DtlID
						,wTranSeq
						,wTranSubSeq = 1 + 10 * (@sLoopStart - 1) 
						,wTransferTranType = 'TO'
						,wTransferType = 'CHIP'
						,wRelateTranType = ''
						,wType = 'B'
						,wRefNo
						,RowID = 0
						,wTranAgentCodeIn = @sAgentCodeIn_Rate
						,wIntAgentCodeIn = NULL
						,wRelateAgentCodeIn = wTranAgentCodeIn
						,wCompNo
						,wCageCodeIn
						,wCounter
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
						,wCustomerRid = @sCustomerRid_Rate
						,wCustomerCName = 'RATE'	
						,wNeedGroupTran = 'N'	
						,wPrtPage = 0
					FROM @TranTable tt 
					WHERE id_num = @sid_num;

					--3. Rate CompNo 21 Out 5萬 HKD
					INSERT INTO @TranTable
					SELECT Update_Seq = 0
						,TranID
						,DtlID
						,wTranSeq
						,wTranSubSeq = 2 + 10 * (@sLoopStart - 1)
						,wTransferTranType = 'FROM'
						,wTransferType = 'CHIP'
						,wRelateTranType = ''
						,wType = 'B'
						,wRefNo
						,RowID = 0 
						,wTranAgentCodeIn = @sAgentCodeIn_Rate
						,wIntAgentCodeIn = NULL
						,wRelateAgentCodeIn = wTranAgentCodeIn
						,wCompNo = @sToCompNo 
						,wCageCodeIn = @sToCageCodeIn
						,wCounter = @sToCounter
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
						,wCustomerRid = @sCustomerRid_Rate	
						,wCustomerCName = 'RATE'
						,wNeedGroupTran = 'N'
						,wPrtPage = 0
					FROM @TranTable tt 
					WHERE id_num = @sid_num;
					 
					--4. AA1 CompNo 21 IN 5萬 HKD
					INSERT INTO @TranTable
					SELECT Update_Seq = 0
						,TranID
						,DtlID
						,wTranSeq
						,wTranSubSeq = 3 + 10 * (@sLoopStart - 1)
						,wTransferTranType = 'TO'
						,wTransferType
						,wRelateTranType = ''
						,wType = 'B'
						,wRefNo
						,RowID = 0
						,wTranAgentCodeIn = wTranAgentCodeIn
						,wIntAgentCodeIn = NULL
						,wRelateAgentCodeIn = @sAgentCodeIn_Rate
						,wCompNo = @sToCompNo
						,wCageCodeIn = @sToCageCodeIn
						,wCounter = @sToCounter
						,wLocationGrp = @sToLocationGrp
						,wCurrCode = @sToCurrCode
						,wCurDateTime
						,wRemark
						,wSysRemark
						,wIsInternalTran = 'N'	-- marco change to 'N' at 20170314
						,wAmount = @sToAmount
						,wPenalty = 0
						,wPairNum = -1
						,wAction = 'Y'
						,wFxRate = @sToFxRate
						,wFxRateToHKD = @sToFxRateToHKD
						,wPeriodCodeIn = NULL
						,wShiftDate = NULL
						,wShift = NULL
						,wChipStoreType = CASE WHEN tt.TranID BETWEEN 70000 AND 79000 THEN (SELECT TOP 1 ft.wChipStoreType FROM @TranTable ft WHERE ft.TranID = tt.TranID AND ft.wTransferTranType = 'TO') ELSE ISNULL(tt.wChipStoreType,'STORE_C') END 
						,wCustomerRid = @sCustomerRid_Rate
						,wCustomerCName = 'RATE'	
						,wNeedGroupTran = 'N'		
						,wPrtPage = 0
					FROM @TranTable tt 
					WHERE id_num = @sid_num
						--AND tt.wPairNum != 0
						--AND @sSameCurrCode = 'Y'
						AND ((tt.wTransferType = 'CHIP' AND tt.wType != 'I')
						OR (tt.wTransferType = 'CAPITAL' AND tt.wType NOT IN ('M','S','F','C','G')))
						AND @sSelfTransfer = 'N'

					--5. AA1 CompNo 21 Out 5萬 HKD
					INSERT INTO @TranTable
					SELECT Update_Seq = 0
						,tt.TranID
						,tt.DtlID
						,tt.wTranSeq
						,wTranSubSeq = 4 + 10 * (@sLoopStart - 1)
						,wTransferTranType = 'FROM'
						,tt.wTransferType
						,wRelateTranType = ''
						,wType = 'B'
						,tt.wRefNo
						,RowID = 0
						,wTranAgentCodeIn = wTranAgentCodeIn
						,wIntAgentCodeIn = NULL
						,wRelateAgentCodeIn = NULL
						,wCompNo = @sToCompNo
						,wCageCodeIn = @sToCageCodeIn
						,wCounter = @sToCounter
						,wLocationGrp = @sToLocationGrp
						,wCurrCode = @sToCurrCode
						,tt.wCurDateTime
						,tt.wRemark
						,tt.wSysRemark
						,wIsInternalTran = 'N'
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
						,wCustomerRid = @sCustomerRID
						,wCustomerCName = @sCustomer		
						,wNeedGroupTran = 'Y'	
						,wPrtPage = 1						
					FROM @TranTable tt 
					WHERE tt.id_num = @sid_num
						--AND tt.wPairNum != 0
						AND (@sSameCurrCode = 'N' 
							OR @sToTransferType IN ('IOU','SPIOU','CAPITAL')) -- 唔同貨幣或者 提卡回M / 提卡凍M 先要提取, 唔同貨幣會各自提取, 而轉帳會由最後一條直接提取
						AND ((tt.wTransferType = 'CHIP' AND tt.wType != 'I')
						OR (tt.wTransferType = 'CAPITAL' AND tt.wType NOT IN ('M','S','F','C','G')))
						AND @sSelfTransfer = 'N'
						AND @sDiffCurrRtnMRate = 'N'
						AND tt.TranID NOT BETWEEN 70000 AND 79000
						--AND 'OFF2611' = 'OFF'
											          
				END       
				
				--Oversea agentcodein---------------------------------------------------------------------------------------------
				IF @sTranCase IN (3,4)
				BEGIN
					--Oversea agentcodein---------------------------------------------------------------------------------------------
					DECLARE @sTranAgentCodeIn VARCHAR(14),
					@sTranAgentCode NVARCHAR(100),
					@sTranCustomerRID BIGINT

					SET @sTranAgentCodeIn = ''
					SET @sTranAgentCode = ''
					SET @sTranCustomerRID = ''
					
					SELECT @sTranAgentCodeIn = wAgentCodeIn
					,@sTranAgentCode = wAgentCode
					FROM @sOSTransferMap osm 
					INNER JOIN #InternalTranTable itt ON
					itt.TmpID = @sLoopStart
					AND osm.wLocationGrp = itt.wToLocationGrp
					AND (ISNULL(osm.wCompNo,'') = '' OR PATINDEX(CONCAT('%', itt.wToCompNo , '%'), ISNULL(osm.wCompNo,'')) > 0) 
					AND PATINDEX(CONCAT('%', CASE WHEN itt.wRateType = 'D' THEN 'D' ELSE @sRateBase END , '%'), osm.wRateBase) > 0	
					AND (ISNULL(osm.wExchangeCurrCode,'') = '' OR 
					( PATINDEX(CONCAT( itt.wFmCurrCode , '%'), ISNULL(osm.wExchangeCurrCode,'')) > 0  AND PATINDEX(CONCAT('%', itt.wToCurrCode ), ISNULL(osm.wExchangeCurrCode,'')) > 0 ) 
					)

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
						AND PATINDEX(CONCAT('%', @sRateBase , '%'), osm.wRateBase) > 0	
						AND (ISNULL(osm.wExchangeCurrCode,'') = '' OR 
						( PATINDEX(CONCAT( itt.wFmCurrCode , '%'), ISNULL(osm.wExchangeCurrCode,'')) > 0  AND PATINDEX(CONCAT('%', itt.wToCurrCode ), ISNULL(osm.wExchangeCurrCode,'')) > 0 )
						)
					END				
					
					SELECT @sTranCustomerRID = RowID FROM mCustomer WHERE wAgentCodeIn = @sTranAgentCodeIn AND wCustCName = @sTranAgentCode 			

					-----------------------------------------------------------------------------------------------
				END 

				IF	@sTranCase = 3 
				BEGIN
					--1. AA1 CompNo 10 Out 5萬 CNY
					UPDATE tt set wIntAgentCodeIn = @sAgentCodeIn_Rate
						, wIsInternalTran = 'N'
						, wPrtPage = 0
						, wAmount = FLOOR(wAmount)                     
					FROM @TranTable tt 
						WHERE id_num = @sid_num;

					--2. Rate CompNo 10 IN 5萬 CNY
					INSERT INTO @TranTable
					SELECT Update_Seq = 0
						,TranID
						,DtlID
						,wTranSeq
						,wTranSubSeq = 1 + 10 * (@sLoopStart - 1) 
						,wTransferTranType = 'TO'
						,wTransferType = 'CHIP'
						,wRelateTranType = ''
						,wType = 'B'
						,wRefNo
						,RowID = 0
						,wTranAgentCodeIn = @sAgentCodeIn_Rate
						,wIntAgentCodeIn = NULL
						,wRelateAgentCodeIn = wTranAgentCodeIn
						,wCompNo
						,wCageCodeIn
						,wCounter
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
						,wNeedGroupTran = 'N'
						,wPrtPage = 0
					FROM @TranTable tt 
					WHERE id_num = @sid_num;

					--3. Rate CompNo 10 Out 5萬 HKD
					INSERT INTO @TranTable
					SELECT Update_Seq = 0
						,TranID
						,DtlID
						,wTranSeq
						,wTranSubSeq = 2 + 10 * (@sLoopStart - 1)
						,wTransferTranType = 'FROM'
						,wTransferType = 'CHIP'
						,wRelateTranType = ''
						,wType = 'B'
						,wRefNo
						,RowID = 0 
						,wTranAgentCodeIn = @sAgentCodeIn_Rate
						,wIntAgentCodeIn = NULL
						,wRelateAgentCodeIn = wTranAgentCodeIn
						,wCompNo  
						,wCageCodeIn 
						,wCounter
						,wLocationGrp 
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
						,wNeedGroupTran = 'N'
						,wPrtPage = 0
					FROM @TranTable tt 
					WHERE id_num = @sid_num;  
					
					--4. AA1 CompNo 10 IN 5萬 HKD
					INSERT INTO @TranTable
					SELECT Update_Seq = 0
						,TranID
						,DtlID
						,wTranSeq
						,wTranSubSeq = 3 + 10 * (@sLoopStart - 1)
						,wTransferTranType = 'TO'
						,wTransferType
						,wRelateTranType = ''
						,wType = 'B'
						,wRefNo
						,RowID = 0
						,wTranAgentCodeIn = wTranAgentCodeIn
						,wIntAgentCodeIn = NULL
						,wRelateAgentCodeIn = @sAgentCodeIn_Rate
						,wCompNo 
						,wCageCodeIn 
						,wCounter 
						,wLocationGrp 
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
						,wNeedGroupTran = 'N'    
						,wPrtPage = 0            
					FROM @TranTable tt 
					WHERE id_num = @sid_num
						--AND tt.wPairNum != 0
						--AND @sSameCurrCode = 'Y'
						AND ((tt.wTransferType = 'CHIP' AND tt.wType != 'I')
						OR (tt.wTransferType = 'CAPITAL' AND tt.wType NOT IN ('M','S','F','C','G')))
						AND @sSelfTransfer = 'N'

					--5. AA1 CompNo 10 Out 5萬 HKD
					INSERT INTO @TranTable
					SELECT Update_Seq = 0
						,TranID
						,DtlID
						,wTranSeq
						,wTranSubSeq = 4 + 10 * (@sLoopStart - 1)
						,wTransferTranType = 'FROM'
						,wTransferType
						,wRelateTranType = ''
						,wType = 'B'
						,wRefNo
						,RowID = 0
						,wTranAgentCodeIn = wTranAgentCodeIn
						,wIntAgentCodeIn = NULL
						,wRelateAgentCodeIn = @sTranAgentCodeIn
						,wCompNo 
						,wCageCodeIn 
						,wCounter 
						,wLocationGrp 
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
						,wNeedGroupTran = 'N'    
						,wPrtPage = 0            
					FROM @TranTable tt 
					WHERE id_num = @sid_num
						--AND tt.wPairNum != 0
						--AND @sSameCurrCode = 'Y'
						AND ((tt.wTransferType = 'CHIP' AND tt.wType != 'I')
						OR (tt.wTransferType = 'CAPITAL' AND tt.wType NOT IN ('M','S','F','C','G')))
						AND @sSelfTransfer = 'N'

					--6. 過數卡 CompNo 10 in 5萬 HKD
					INSERT INTO @TranTable
					SELECT Update_Seq = 0
						,TranID
						,DtlID
						,wTranSeq
						,wTranSubSeq = 5 + 10 * (@sLoopStart - 1)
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
						,wCageCodeIn 
						,wCounter
						,wLocationGrp 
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
						,wNeedGroupTran = 'N'
						,wPrtPage = 0
					FROM @TranTable tt 
					WHERE id_num = @sid_num;

					--7. 過數卡 CompNo 21 Out 5萬 HKD
					INSERT INTO @TranTable
					SELECT Update_Seq = 0
						,TranID
						,DtlID
						,wTranSeq
						,wTranSubSeq = 6 + 10 * (@sLoopStart - 1)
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
						,wCageCodeIn = @sToCageCodeIn
						,wCounter = @sToCounter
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
						,wNeedGroupTran = 'N'
						,wPrtPage = 0
					FROM @TranTable tt 
					WHERE id_num = @sid_num;         
					
					--8. AA1 CompNo 21 IN 5萬 HKD
					INSERT INTO @TranTable
					SELECT Update_Seq = 0
						,TranID
						,DtlID
						,wTranSeq
						,wTranSubSeq = 7 + 10 * (@sLoopStart - 1)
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
						,wCageCodeIn = @sToCageCodeIn
						,wCounter = @sToCounter
						,wLocationGrp = @sToLocationGrp
						,wCurrCode = @sToCurrCode
						,wCurDateTime
						,wRemark
						,wSysRemark
						,wIsInternalTran = 'N' 	-- marco change to 'N' at 20170314
						,wAmount = @sToAmount
						,wPenalty = 0
						,wPairNum = -1
						,wAction = 'Y'
						,wFxRate = @sToFxRate
						,wFxRateToHKD = @sToFxRateToHKD
						,wPeriodCodeIn = NULL
						,wShiftDate = NULL
						,wShift = NULL
						,wChipStoreType = CASE WHEN tt.TranID BETWEEN 70000 AND 79000 THEN (SELECT TOP 1 ft.wChipStoreType FROM @TranTable ft WHERE ft.TranID = tt.TranID AND ft.wTransferTranType = 'TO') ELSE ISNULL(tt.wChipStoreType,'STORE_C') END 
						,wCustomerRid = @sTranCustomerRID  
						,wCustomerCName = @sTranAgentCode 
						,wNeedGroupTran = 'N'    
						,wPrtPage = 0            
					FROM @TranTable tt 
					WHERE id_num = @sid_num
						--AND tt.wPairNum != 0
						--AND @sSameCurrCode = 'Y'
						AND ((tt.wTransferType = 'CHIP' AND tt.wType != 'I')
						OR (tt.wTransferType = 'CAPITAL' AND tt.wType NOT IN ('M','S','F','C','G')))
						AND @sSelfTransfer = 'N'

					--9. AA1 CompNo 21 Out 5萬 HKD
					INSERT INTO @TranTable
					SELECT Update_Seq = 0
						,tt.TranID
						,tt.DtlID
						,tt.wTranSeq
						,wTranSubSeq = 8 + 10 * (@sLoopStart - 1)
						,wTransferTranType = 'FROM'
						,tt.wTransferType
						,wRelateTranType = ''
						,wType = 'B'
						,tt.wRefNo
						,RowID = 0
						,wTranAgentCodeIn = wTranAgentCodeIn
						,wIntAgentCodeIn = NULL
						,wRelateAgentCodeIn = NULL
						,wCompNo = @sToCompNo
						,wCageCodeIn = @sToCageCodeIn
						,wCounter = @sToCounter
						,wLocationGrp = @sToLocationGrp
						,wCurrCode = @sToCurrCode
						,tt.wCurDateTime
						,tt.wRemark
						,tt.wSysRemark
						,wIsInternalTran = 'N'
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
						,wCustomerRid = @sCustomerRID  
						,wCustomerCName = @sCustomer 
						,wNeedGroupTran = 'Y'
						,wPrtPage = 1                
					FROM @TranTable tt 			
					WHERE tt.id_num = @sid_num
						--AND tt.wPairNum != 0
						AND (@sSameCurrCode = 'N' 
							OR @sToTransferType IN ('IOU','SPIOU','CAPITAL') -- 唔同貨幣或者 提卡回M / 提卡凍M 先要提取, 唔同貨幣會各自提取, 而轉帳會由最後一條直接提取
							OR (@sToTransferType = 'CHIP' AND (@sToCompNo != @pCompNo OR @sToCageCodeIn != @pCageCodeIn OR @sToCounter != @pCounter))) --轉帳至其他場館要再提取
						AND ((tt.wTransferType = 'CHIP' AND tt.wType != 'I')
							OR (tt.wTransferType = 'CAPITAL' AND tt.wType NOT IN ('M','S','F','C','G')))
						AND @sSelfTransfer = 'N'
						AND NOT (@sDiffCurrRtnMRate = 'Y' AND @sHardCodeFlow1 = 'N' AND tt.TranID = 1 ) -- OP#985 wDiffCurrRtnMRate = 'Y' HardCodeFlow1 = 'N' 第一個TRAN 唔做
						AND tt.TranID NOT BETWEEN 70000 AND 79000
						--AND 'OFF2611' = 'OFF'
					
				END        

				IF	@sTranCase = 4 
				BEGIN
					--1. AA1 CompNo 10 Out 5萬 CNY
					UPDATE tt set wIntAgentCodeIn = @sTranAgentCodeIn
						, wIsInternalTran = 'N'
						, wPrtPage = 0
						, wAmount = FLOOR(wAmount)                     
					FROM @TranTable tt 
						WHERE id_num = @sid_num;

					--2. 過數卡 CompNo 10 in 5萬 HKD
					INSERT INTO @TranTable
					SELECT Update_Seq = 0
						,TranID
						,DtlID
						,wTranSeq
						,wTranSubSeq = 1 + 10 * (@sLoopStart - 1)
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
						,wCageCodeIn 
						,wCounter
						,wLocationGrp 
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
						,wNeedGroupTran = 'N'
						,wPrtPage = 0
					FROM @TranTable tt 
					WHERE id_num = @sid_num;

					--3. 過數卡 CompNo 21 Out 5萬 HKD
					INSERT INTO @TranTable
					SELECT Update_Seq = 0
						,TranID
						,DtlID
						,wTranSeq
						,wTranSubSeq = 2 + 10 * (@sLoopStart - 1)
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
						,wCageCodeIn = @sToCageCodeIn
						,wCounter = @sToCounter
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
						,wNeedGroupTran = 'N'
						,wPrtPage = 0
					FROM @TranTable tt 
					WHERE id_num = @sid_num;         
					
					--4. AA1 CompNo 21 IN 5萬 HKD
					INSERT INTO @TranTable
					SELECT Update_Seq = 0
						,TranID
						,DtlID
						,wTranSeq
						,wTranSubSeq = 3 + 10 * (@sLoopStart - 1)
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
						,wCageCodeIn = @sToCageCodeIn
						,wCounter = @sToCounter
						,wLocationGrp = @sToLocationGrp
						,wCurrCode = @sToCurrCode
						,wCurDateTime
						,wRemark
						,wSysRemark
						,wIsInternalTran = 'N' 	-- marco change to 'N' at 20170314
						,wAmount = @sToAmount
						,wPenalty = 0
						,wPairNum = -1
						,wAction = 'Y'
						,wFxRate = @sToFxRate
						,wFxRateToHKD = @sToFxRateToHKD
						,wPeriodCodeIn = NULL
						,wShiftDate = NULL
						,wShift = NULL
						,wChipStoreType = CASE WHEN tt.TranID BETWEEN 70000 AND 79000 THEN (SELECT TOP 1 ft.wChipStoreType FROM @TranTable ft WHERE ft.TranID = tt.TranID AND ft.wTransferTranType = 'TO') ELSE ISNULL(tt.wChipStoreType,'STORE_C') END  
						,wCustomerRid = @sTranCustomerRID  
						,wCustomerCName = @sTranAgentCode 
						,wNeedGroupTran = 'N'    
						,wPrtPage = 0            
					FROM @TranTable tt 
					WHERE id_num = @sid_num
						--AND tt.wPairNum != 0
						--AND @sSameCurrCode = 'Y'
						AND ((tt.wTransferType = 'CHIP' AND tt.wType != 'I')
						OR (tt.wTransferType = 'CAPITAL' AND tt.wType NOT IN ('M','S','F','C','G')))
						AND @sSelfTransfer = 'N'

					--5. AA1 CompNo 21 Out 5萬 HKD
					INSERT INTO @TranTable
					SELECT Update_Seq = 0
						,tt.TranID
						,tt.DtlID
						,tt.wTranSeq
						,wTranSubSeq = 4 + 10 * (@sLoopStart - 1)
						,wTransferTranType = 'FROM'
						,tt.wTransferType
						,wRelateTranType = ''
						,wType = 'B'
						,tt.wRefNo
						,RowID = 0
						,wTranAgentCodeIn = wTranAgentCodeIn
						,wIntAgentCodeIn = NULL
						,wRelateAgentCodeIn = NULL
						,wCompNo = @sToCompNo
						,wCageCodeIn = @sToCageCodeIn
						,wCounter = @sToCounter
						,wLocationGrp = @sToLocationGrp
						,wCurrCode = @sToCurrCode
						,tt.wCurDateTime
						,tt.wRemark
						,tt.wSysRemark
						,wIsInternalTran = 'N'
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
						,wCustomerRid = @sCustomerRID  
						,wCustomerCName = @sCustomer 
						,wNeedGroupTran = 'Y'
						,wPrtPage = 1                
					FROM @TranTable tt 			
					WHERE tt.id_num = @sid_num
						--AND tt.wPairNum != 0
						AND (@sSameCurrCode = 'N' 
							OR @sToTransferType IN ('IOU','SPIOU','CAPITAL') -- 唔同貨幣或者 提卡回M / 提卡凍M 先要提取, 唔同貨幣會各自提取, 而轉帳會由最後一條直接提取
							OR (@sToTransferType = 'CHIP' AND (@sToCompNo != @pCompNo OR @sToCageCodeIn != @pCageCodeIn OR @sToCounter != @pCounter))) --轉帳至其他場館要再提取
						AND ((tt.wTransferType = 'CHIP' AND tt.wType != 'I')
							OR (tt.wTransferType = 'CAPITAL' AND tt.wType NOT IN ('M','S','F','C','G')))
						AND @sSelfTransfer = 'N'
						AND NOT (@sDiffCurrRtnMRate = 'Y' AND @sHardCodeFlow1 = 'N' AND tt.TranID = 1 ) -- OP#985 wDiffCurrRtnMRate = 'Y' HardCodeFlow1 = 'N' 第一個TRAN 唔做
						AND tt.TranID NOT BETWEEN 70000 AND 79000
						--AND 'OFF2611' = 'OFF'

				END   


				SET @sLoopStart = @sLoopStart + 1;
			END

  
			--需要GROUP 埋RESULT-------------------------------------------------------------------
			INSERT INTO @TranTable
			SELECT 
				MAX(tt.Update_Seq) AS Update_Seq	
				,tt.TranID	
				,MAX(tt.DtlID) AS DtlID
				,MAX(tt.wTranSeq) AS wTranSeq	 
				,MAX(tt.wTranSubSeq) AS wTranSubSeq
				,tt.wTransferTranType	
				,tt.wTransferType	
				,tt.wRelateTranType
				,tt.wType	
				,tt.wRefNo	
				,tt.RowID	
				,tt.wTranAgentCodeIn	
				,tt.wIntAgentCodeIn	
				,tt.wRelateAgentCodeIn
				,tt.wCompNo	
				,tt.wCageCodeIn
				,tt.wCounter
				,tt.wLocationGrp	
				,tt.wCurrCode	
				,tt.wCurDateTime	
				,tt.wRemark	
				,tt.wSysRemark	
				,tt.wIsInternalTran	
				,SUM(tt.wAmount) AS wAmount
				,SUM(tt.wPenalty) AS wPenalty
				,MIN(tt.wPairNum) AS wPairNum
				,tt.wAction	
				,tt.wFxRate
				,tt.wFxRateToHKD	
				,tt.wPeriodCodeIn	
				,tt.wShiftDate		
				,tt.wShift	
				,tt.wChipStoreType	
				,tt.wCustomerRid	
				,tt.wCustomerCName	
				,'G' AS wNeedGroupTran	
				,tt.wPrtPage
			FROM @TranTable tt WHERE tt.wTransferTranType = 'FROM' AND wNeedGroupTran = 'Y'
			GROUP BY 
				tt.TranID
				,tt.wTransferTranType	
				,tt.wTransferType	
				,tt.wRelateTranType
				,tt.wType	
				,tt.wRefNo	
				,tt.RowID	
				,tt.wTranAgentCodeIn	
				,tt.wIntAgentCodeIn	
				,tt.wRelateAgentCodeIn
				,tt.wCompNo	
				,tt.wCageCodeIn
				,tt.wCounter
				,tt.wLocationGrp	
				,tt.wCurrCode	
				,tt.wCurDateTime	
				,tt.wRemark	
				,tt.wSysRemark	
				,tt.wIsInternalTran	
				,tt.wAction	
				,tt.wFxRate
				,tt.wFxRateToHKD	
				,tt.wPeriodCodeIn	
				,tt.wShiftDate		
				,tt.wShift	
				,tt.wChipStoreType	
				,tt.wCustomerRid	
				,tt.wCustomerCName	
				,tt.wNeedGroupTran
				,tt.wPrtPage

		END

		-------------------------------------------------------------------------------------------------------------------------------
		--CheckPoint 18
		IF (SELECT COUNT(1) FROM @RunCheckPoint WHERE  CheckPointNum = 18) > 0 BEGIN
			SELECT N'調整完提款記錄' AS RecordMark, * 
				FROM @TranTable tt 
				WHERE tt.wNeedGroupTran != 'N'
		END  
		
		----------------------------------UPDATE ACTION-------------------------------------------
		---------------------------------Y = 做 | N = 唔做----------------------------------------

		/*
			-- CHIP I 原數據						要做 (因為會開新存單) (如果金額為零唔做,因為眼的為做內部數)

			--(CHIP 轉 CHIP)自己轉比自己			唔做
			-- CASH 如果 PairNum = 0				唔做 -1 等於內部交易		
			-- wNeedGroupTran = Y				唔做 因為會GROUP 埋

			*********************************************************
			--改判SMS 唔出
		*/

		UPDATE tt SET
			wAction = CASE WHEN wTransferType = 'CHIP' AND tt.wType = 'I' AND wPairNum = 0 AND wAmount + ISNULL(wPenalty,0) > 0 THEN 'Y'
					  WHEN tt.wTranAgentCodeIn = ISNULL(tt.wIntAgentCodeIn,tt.wRelateAgentCodeIn) AND (wTransferType = 'CHIP' AND ISNULL(wRelateTranType,'') = '') AND tt.TranID BETWEEN 70000 AND 79000 
					  AND EXISTS(SELECT 1 FROM @TranTable tt2 WHERE tt2.TranID = tt.TranID AND tt2.DtlID != tt.DtlID AND tt2.wTransferTranType != tt.wTransferTranType AND tt2.wCageCodeIn = tt.wCageCodeIn AND tt2.wPairNum = tt.wPairNum AND tt2.wChipStoreType != tt.wChipStoreType)
					  THEN 'Y' --凍M 還原類型...同館..因為同館不會產生內部交易..
					  WHEN tt.wTranAgentCodeIn = ISNULL(tt.wIntAgentCodeIn,tt.wRelateAgentCodeIn) AND (wTransferType = 'CHIP' AND ISNULL(wRelateTranType,'') = '') THEN 'N' 
					  WHEN wTransferType = 'CASH' AND wPairNum = '0'  THEN 'N'	
					  WHEN wAmount + ISNULL(wPenalty,0) = 0 THEN 'N'	
					  WHEN wNeedGroupTran = 'Y' THEN 'N'				  
					  ELSE 'Y' END,
			wPrtPage = CASE WHEN @sIsSkipSMS = 'Y' THEN 0 ELSE wPrtPage END 
		FROM @TranTable tt;
		
		
		------------------------------------------------------------------------------------------

		--Update Shift Info to Record
		UPDATE tt SET tt.wPeriodCodeIn = sp.wPeriodCodeIn, tt.wShiftDate = cs.wDate, tt.wShift = cs.wShift
		FROM @TranTable tt
			 INNER JOIN mSettlePeriod sp ON sp.wCompNo = tt.wCompNo AND sp.wCageCodeIn = tt.wCageCodeIn
			 INNER JOIN eCompShift cs ON cs.wCompNo=sp.wCompNo AND cs.wCageCodeIn = tt.wCageCodeIn and cs.wComplete=0 And cs.wDate between sp.wStartDate And sp.wEndDate;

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
		--OP#30771 轉帳後資金類改動
		--自己轉自己..類型不變
		--轉去其他戶口變為 新舊 對應現金碼
		--OP#43649 [Cage] 轉賬類型更改
		--收款類只係收 現金/現金碼
		--OP#44145 [Cage] 同戶口貸幣轉換
		--同戶口類型不變..
		IF	@sIsRecalStoreType = 'Y'
		BEGIN
		
			CREATE TABLE #RecalStoreType (
				wAgentCodeIn VARCHAR(14),
				wChipStoreType VARCHAR(10),
				wAmount NUMERIC(18,4)
			)

			SELECT  ROW_NUMBER() OVER (ORDER BY tt.id_num) AS RunID,
					tt.id_num,
                    tt.Update_Seq,
                    tt.TranID,
                    tt.DtlID,
                    tt.wTranSeq,
                    tt.wTranSubSeq,
                    tt.wTransferTranType,
                    tt.wTransferType,
                    tt.wRelateTranType,
                    tt.wType,
                    tt.wRefNo,
                    tt.RowID,
                    tt.wTranAgentCodeIn,
                    tt.wIntAgentCodeIn,
                    tt.wRelateAgentCodeIn,
                    tt.wCompNo,
                    tt.wCageCodeIn,
                    tt.wCounter,
                    tt.wLocationGrp,
                    tt.wCurrCode,
                    tt.wCurDateTime,
                    tt.wRemark,
                    tt.wSysRemark,
                    tt.wIsInternalTran,
                    ISNULL(itt.wToAmount,tt.wAmount) AS wAmount,
                    tt.wPenalty,
                    tt.wPairNum,
                    tt.wAction,
                    tt.wFxRate,
                    tt.wFxRateToHKD,
                    tt.wPeriodCodeIn,
                    tt.wShiftDate,
                    tt.wShift,
                    tt.wChipStoreType,
                    tt.wCustomerRid,
                    tt.wCustomerCName,
                    tt.wNeedGroupTran,
                    tt.wPrtPage 
			INTO #RecalStoreTypeFm
			FROM @TranTable tt 
			LEFT JOIN #InternalTranTable itt
			ON tt.TranID = itt.TranID
			AND tt.id_num = itt.id_num				
			WHERE tt.wTransferTranType = 'FROM' AND tt.wPairNum = 0 AND tt.wAction = 'Y'

			SELECT ROW_NUMBER() OVER (ORDER BY tt.id_num) AS RunID,
				   tt.id_num,
                   tt.Update_Seq,
                   tt.TranID,
                   tt.DtlID,
                   tt.wTranSeq,
                   tt.wTranSubSeq,
                   tt.wTransferTranType,
                   tt.wTransferType,
                   tt.wRelateTranType,
                   tt.wType,
                   tt.wRefNo,
                   tt.RowID,
                   tt.wTranAgentCodeIn,
                   tt.wIntAgentCodeIn,
                   tt.wRelateAgentCodeIn,
                   tt.wCompNo,
                   tt.wCageCodeIn,
                   tt.wCounter,
                   tt.wLocationGrp,
                   tt.wCurrCode,
                   tt.wCurDateTime,
                   tt.wRemark,
                   tt.wSysRemark,
                   tt.wIsInternalTran,
                   tt.wAmount,
                   tt.wPenalty,
                   tt.wPairNum,
                   tt.wAction,
                   tt.wFxRate,
                   tt.wFxRateToHKD,
                   tt.wPeriodCodeIn,
                   tt.wShiftDate,
                   tt.wShift,
                   tt.wChipStoreType,
                   tt.wCustomerRid,
                   tt.wCustomerCName,
                   tt.wNeedGroupTran,
                   tt.wPrtPage 
			INTO #RecalStoreTypeTo
			FROM @TranTable tt WHERE tt.wTransferTranType = 'TO' AND tt.wPairNum = 0 AND tt.wAction = 'Y' 

			--SELECT * FROM #RecalStoreTypeFm
			--SELECT * FROM #RecalStoreTypeTo

			DECLARE @sRecalStoreFmIndex INT = 1,
			@sRecalStoreToIndex INT = 1

			WHILE (@sRecalStoreFmIndex <= (SELECT COUNT(1) FROM #RecalStoreTypeFm))
			BEGIN
				DECLARE @sRecalStoreType_Amount NUMERIC(18,4),
				@sRecalStoreType_Agent VARCHAR(14),
				@sRecalStoreType_StoreType VARCHAR(10),
				@sRecalStoreType_ToAmount NUMERIC(18,4) = 0,
				@sRecalStoreType_ToAgent VARCHAR(14) = '',
				@sRecalStoreType_ToStoreType VARCHAR(10) = ''

				SELECT @sRecalStoreType_Amount = wAmount, @sRecalStoreType_Agent = wTranAgentCodeIn, @sRecalStoreType_StoreType = wChipStoreType FROM #RecalStoreTypeFm WHERE RunID = @sRecalStoreFmIndex

				SET @sRecalStoreToIndex = 1
				WHILE (@sRecalStoreToIndex <= (SELECT COUNT(1) FROM #RecalStoreTypeTo))
				BEGIN

					SET @sRecalStoreType_ToAmount = 0
					SET @sRecalStoreType_ToAgent = ''
					SET @sRecalStoreType_ToStoreType = ''

					IF (@sRecalStoreType_Amount > 0) 
					BEGIN

						SELECT @sRecalStoreType_ToAmount = CASE WHEN @sRecalStoreType_Amount >= wAmount THEN wAmount ELSE @sRecalStoreType_Amount END 
						, @sRecalStoreType_ToAgent = wTranAgentCodeIn
						, @sRecalStoreType_ToStoreType = CASE 
							WHEN @sRecalStoreType_Agent = wTranAgentCodeIn THEN @sRecalStoreType_StoreType 
							--WHEN @sRecalStoreType_Agent != wTranAgentCodeIn THEN CASE WHEN @sRecalStoreType_StoreType IN ('STORE_C','STORE_CC','STORE_CH','WIN_R','WIN_C','WIN') THEN 'STORE_CC' ELSE 'STORE_CC_N' END END
							WHEN @sRecalStoreType_StoreType IN ('STORE_CC','STORE_CH','WIN_R') THEN 'STORE_CC' 
							WHEN @sRecalStoreType_StoreType IN ('STORE_CC_N','STORE_CH_N','WIN_R_N') THEN 'STORE_CC_N' 
							WHEN @sRecalStoreType_StoreType IN ('STORE_C_N','WIN_C_N','WIN_N') THEN 'STORE_C_N' ELSE 'STORE_C' END 
						FROM #RecalStoreTypeTo 
						WHERE RunID = @sRecalStoreToIndex

						SET @sRecalStoreType_Amount = @sRecalStoreType_Amount - @sRecalStoreType_ToAmount

						UPDATE sto SET
                        sto.wAmount = wAmount - @sRecalStoreType_ToAmount
						FROM #RecalStoreTypeTo sto
						WHERE RunID = @sRecalStoreToIndex 

						IF (SELECT COUNT(1) FROM #RecalStoreType WHERE wAgentCodeIn = @sRecalStoreType_ToAgent AND wChipStoreType = @sRecalStoreType_ToStoreType ) > 0
						BEGIN
							UPDATE rst SET
                            wAmount = wAmount + @sRecalStoreType_ToAmount
							FROM #RecalStoreType rst
							WHERE wAgentCodeIn = @sRecalStoreType_ToAgent AND wChipStoreType = @sRecalStoreType_ToStoreType
						END 
						ELSE
                        BEGIN
							INSERT INTO #RecalStoreType
							(
							    wAgentCodeIn,
							    wChipStoreType,
							    wAmount
							)
							SELECT @sRecalStoreType_ToAgent, @sRecalStoreType_ToStoreType, @sRecalStoreType_ToAmount
							WHERE @sRecalStoreType_ToAmount > 0
						END
					END						
						
					SET @sRecalStoreToIndex = @sRecalStoreToIndex + 1
				END
                
				SET @sRecalStoreFmIndex = @sRecalStoreFmIndex + 1
			END

			--SELECT * FROM #RecalStoreTypeTo			 
			--SELECT * FROM #RecalStoreType

			--CheckPoint 20
			IF (SELECT COUNT(*) FROM @RunCheckPoint WHERE  CheckPointNum = 20) > 0 BEGIN
				SELECT N'計算資金類轉換前 交易數據' AS RecordMark, tt.*		
					FROM @TranTable tt 
					ORDER BY TranID,DtlID,wTranSeq;
			END

			--Update amount
			UPDATE tt SET 
			tt.wAmount = rst.wAmount
			FROM @TranTable tt 
			INNER JOIN #RecalStoreType rst
			ON tt.wChipStoreType = rst.wChipStoreType
			AND tt.wTranAgentCodeIn = rst.wAgentCodeIn
			WHERE tt.wTransferTranType = 'TO' AND tt.wPairNum = 0 AND tt.wAction = 'Y'
					
			--Add other StoreType
			INSERT INTO @TranTable
			(
				Update_Seq,
				TranID,
				DtlID,
				wTranSeq,
				wTranSubSeq,
				wTransferTranType,
				wTransferType,
				wRelateTranType,
				wType,
				wRefNo,
				RowID,
				wTranAgentCodeIn,
				wIntAgentCodeIn,
				wRelateAgentCodeIn,
				wCompNo,
				wCageCodeIn,
				wCounter,
				wLocationGrp,
				wCurrCode,
				wCurDateTime,
				wRemark,
				wSysRemark,
				wIsInternalTran,
				wAmount,
				wPenalty,
				wPairNum,
				wAction,
				wFxRate,
				wFxRateToHKD,
				wPeriodCodeIn,
				wShiftDate,
				wShift,
				wChipStoreType,
				wCustomerRid,
				wCustomerCName,
				wNeedGroupTran,
				wPrtPage
			)
			SELECT 
				   tt.Update_Seq,
				   tt.TranID,
				   tt.DtlID,
				   tt.wTranSeq,
				   tt.wTranSubSeq,
				   tt.wTransferTranType,
				   tt.wTransferType,
				   tt.wRelateTranType,
				   tt.wType,
				   tt.wRefNo,
				   tt.RowID,
				   tt.wTranAgentCodeIn,
				   tt.wIntAgentCodeIn,
				   tt.wRelateAgentCodeIn,
				   tt.wCompNo,
				   tt.wCageCodeIn,
				   tt.wCounter,
				   tt.wLocationGrp,
				   tt.wCurrCode,
				   tt.wCurDateTime,
				   tt.wRemark,
				   tt.wSysRemark,
				   tt.wIsInternalTran,
				   wAmount = rst.wAmount,
				   tt.wPenalty,
				   tt.wPairNum,
				   tt.wAction,
				   tt.wFxRate,
				   tt.wFxRateToHKD,
				   tt.wPeriodCodeIn,
				   tt.wShiftDate,
				   tt.wShift,
				   wChipStoreType = rst.wChipStoreType,
				   tt.wCustomerRid,
				   tt.wCustomerCName,
				   tt.wNeedGroupTran,
				   tt.wPrtPage 
			FROM @TranTable tt 
			INNER JOIN #RecalStoreType rst
			ON tt.wTranAgentCodeIn = rst.wAgentCodeIn
			AND tt.wChipStoreType != rst.wChipStoreType
			WHERE tt.wTransferTranType = 'TO' AND tt.wPairNum = 0 AND tt.wAction = 'Y'


			--Del Store_C
			DELETE tt 
			FROM @TranTable tt 
			LEFT JOIN #RecalStoreType rst
			ON tt.wChipStoreType = rst.wChipStoreType
			AND tt.wTranAgentCodeIn = rst.wAgentCodeIn
			WHERE tt.wTransferTranType = 'TO' 
			AND tt.wPairNum = 0 
			AND tt.wAction = 'Y'			
			AND rst.wChipStoreType IS NULL
		END
		----------------------------------------------------------------------------------------------------------------
		--CheckPoint 20
		IF (SELECT COUNT(*) FROM @RunCheckPoint WHERE  CheckPointNum = 20) > 0 BEGIN
			SELECT N'計算資金類轉換後 交易數據' AS RecordMark, tt.*		
				FROM @TranTable tt 
				ORDER BY TranID,DtlID,wTranSeq;
		END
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

		SELECT * INTO #sCustomerUpdate FROM dbo.mCustomer WITH (NOLOCK) WHERE 1 = 0
				
		--Final Check data problem--------------------------------------------------------------------------------------------------------------

		DECLARE         	
			@sFinalLogRtnCodeLog INT,
			@sFinalLogErrMessageLog NVARCHAR(4000),
			@sFinalLogErrMsg NVARCHAR(MAX),
			@sFinalLogTableO NVARCHAR(MAX),
			@sFinalLogTableA NVARCHAR(MAX),
			@sFinalLogTableB NVARCHAR(MAX)

		SET @sFinalLogTableA = (			
			SELECT * FROM #sTransferModelDtl tmd
				FOR XML RAW('Record'), ROOT('sTransferModelDtl')
		)

		SET @sFinalLogTableB = (			
			SELECT * FROM @TranTable tmd
				FOR XML RAW('Record'), ROOT('TranTable')
		)

		SET @sFinalLogTableO = CAST(@pXML AS NVARCHAR(MAX))

		EXEC [spq].[GetTransferCentreFinalCheck] @sFinalLogTableB, @sFinalLogTableO , @sAgentBal_Log, @sFinalLogTableA, @pMainCompNo, @pErrCode OUTPUT, @pErrMsg OUTPUT

		----------------------------------------------------------------------------------------------------------------------------------------

		----Special Checking 
		----每日APPS+帳房綜合只可以轉帳一次....而嗰一次最多只可以500萬HKD
		--DECLARE @sIsCustTransfer CHAR(1) = 'N'
		--DECLARE @sCustTransferHKD NUMERIC(18,4) = 0

		--SELECT @sIsCustTransfer = CASE WHEN COUNT(DISTINCT dtl.wAgentCodeIn) > 1 THEN 'Y' ELSE 'N' END 
		--FROM #sTransferModelDtl dtl 
		--INNER JOIN dbo.mAgent ma 
		--ON dtl.wAgentCodeIn = ma.wAgentCodeIn
		--WHERE ma.wType = 'AGENT'

		--IF @sIsCustTransfer = 'Y'
		--BEGIN
		--	IF (SELECT COUNT(1) FROM dbo.eTransferCentreDtl etcd 
		--	WHERE etcd.wAgentCodeIn = @sAgentCodeIn AND etcd.wCurDateTime >= FORMAT(GETDATE(),'yyyy-MM-dd')
		--	AND etcd.wIsTransfer = 'Y'
		--	AND etcd.wProcessType IN ('SUN','STC')) > 0
		--	BEGIN
		--		SET @pErrCode = 10005002
		--		SET @pErrMsg = CONCAT(CHAR(10),N'已超出每日轉帳次數或金額上限' )

		--	END

		--	;WITH cteToRecordSource AS (
		--		SELECT tm.TranID, tm.wTransferTranType, tm.wTransferType, tm.wType, tm.wCurrCode, tm.wFxRate, SUM(tm.wAmount) AS wAmount 
		--		FROM #sTransferModelDtl tm WHERE tm.wTransferTranType = 'TO' AND tm.wPairNum = 0
		--		GROUP BY tm.TranID, tm.wTransferTranType, tm.wTransferType, tm.wType, tm.wCurrCode, tm.wFxRate
		--	),cteToRecord AS (
		--		SELECT rt.* , stccl.wFxRate AS wFxRateToHKD, rt.wAmount * stccl.wFxRate AS wAmountHKD 
		--		FROM cteToRecordSource rt
		--		INNER JOIN #sTransferCentreCurrList stccl
		--		ON rt.wCurrCode = stccl.wCurr
		--		AND stccl.wToCurr = 'HKD'
		--	)
						
		--	SELECT @sCustTransferHKD = wAmountHKD FROM cteToRecord

		--	IF @sCustTransferHKD > 5000000
		--	BEGIN
		--		SET @pErrCode = 10005002
		--		SET @pErrMsg = CONCAT(CHAR(10),N'已超出每日轉帳次數或金額上限' )

		--	END	

		--END

		-- eTransferCentreDtl
		BEGIN

			SELECT * 
			INTO #sTransferCentreDtl
			FROM eTransferCentreDtl WHERE 1=0
			
			DECLARE @sIsTransfer CHAR(1) = 'N'
			DECLARE @sAgentCustRid BIGINT

			SELECT TOP 1 @sAgentCustRid = wCustomerRid FROM @TranTable WHERE wTranAgentCodeIn = @sAgentCodeIn

			SELECT @sIsTransfer = CASE WHEN COUNT(DISTINCT wAgentCodeIn) > 1 THEN 'Y' ELSE 'N' END FROM #sTransferModelDtl 

			--SELECT @sIsTransfer AS IsTransfer

			--From
			;WITH cteFmRecord AS (
				SELECT tm.TranID, tm.wAgentCodeIn, tm.wTransferTranType, tm.wTransferType, tm.wType, tm.wCurrCode, tm.wFxRate, SUM(tm.wAmount) AS wAmount 
				FROM #sTransferModelDtl tm WHERE tm.wTransferTranType = 'FROM' AND tm.wPairNum = 0
				GROUP BY tm.TranID, tm.wAgentCodeIn, tm.wTransferTranType, tm.wTransferType, tm.wType, tm.wCurrCode, tm.wFxRate
			)
			--To
			,cteToRecordSource AS (
				SELECT tm.TranID, tm.wTransferTranType, tm.wTransferType, tm.wType, tm.wCurrCode, tm.wFxRate, SUM(tm.wAmount) AS wAmount 
				FROM #sTransferModelDtl tm WHERE tm.wTransferTranType = 'TO' AND tm.wPairNum = 0
				GROUP BY tm.TranID, tm.wTransferTranType, tm.wTransferType, tm.wType, tm.wCurrCode, tm.wFxRate
			),cteToRecord AS (
				SELECT rt.* , stccl.wFxRate AS wFxRateToHKD, rt.wAmount * stccl.wFxRate AS wAmountHKD 
				FROM cteToRecordSource rt
				INNER JOIN #sTransferCentreCurrList stccl
				ON rt.wCurrCode = stccl.wCurr
				AND stccl.wToCurr = 'HKD'
			)

		
			INSERT INTO #sTransferCentreDtl
			(
			    wGuid,
			    wCompNo,
			    wCageCodeIn,
			    wCurDateTime,
			    wShiftDate,
			    wShift,
			    wPeriodCodeIn,
			    wAgentCodeIn,
			    wProcessType,
			    wType,
			    wSubType,
			    wRelatType,
			    wRelatSubType,
			    wFmCurrCode,
			    wFmAmount,
			    wFxRate,
			    wToCurrCode,
			    wToAmount,
			    wFxRateToHKD,
			    wAmountHKD,
			    wFreeHandlingFee,
			    wIsTransfer,
			    wCustomerRid
			)
			SELECT @pGUID,
					@pCompNo,
					@pCageCodeIn,
					dbo.fnUTC8Now() AS wCurDateTime, 
					@pMainShiftDate AS wShiftDate,
					@pMainShift AS wShift,
					sp.wPeriodCodeIn AS wPeriodCodeIn,
                    fr.wAgentCodeIn,
                    RIGHT(@pGUID,3) AS wProcessType,
                    fr.wTransferType AS wType,
					fr.wType AS wSubType,
					tr.wTransferType AS wRelatType,
					tr.wType AS wRelatSubType,
					fr.wCurrCode AS wFmCurrCode,
                    fr.wAmount AS wFmAmount,
					fr.wFxRate AS wFxRate,
                    tr.wCurrCode AS wToCurrCode,
                    tr.wAmount AS wToAmount,
					tr.wFxRateToHKD AS wFxRateToHKD,
					tr.wAmountHKD AS wAmountHKD,
                    @sIsFreeHandlingFee AS wFreeHandlingFee,
					@sIsTransfer AS wIsTransfer ,
					ISNULL(@sAgentCustRid,-1) AS wCustomerRid                          
			FROM cteFmRecord fr 
			INNER JOIN cteToRecord tr
			ON tr.TranID = fr.TranID
			INNER JOIN mSettlePeriod sp 
			ON sp.wCompNo = @pCompNo AND sp.wCageCodeIn = @pCageCodeIn AND @pMainShiftDate between sp.wStartDate And sp.wEndDate;
		END

		---- 舊錢每月可提30萬/每日可提10萬
		IF (SELECT COUNT(1) FROM #sTransferCentreDtl dtl 
			WHERE dtl.wGuid = @pGUID 
			AND dtl.wType = 'CHIP' 
			AND dtl.wSubType = 'B' 
			AND dtl.wRelatType IN ('CASH','CHIP') 
			AND dtl.wRelatSubType IN ('CASH','B')
			AND dtl.wProcessType IN ('STC','SUN')
			) > 0
		BEGIN
			IF @sBypassInactive <> 'Y' AND @sCF_NON_STANDARD = 'Y' AND @sONLock = 'N'
			BEGIN

				SELECT * 
				INTO #sTransferCentreON_Lock
				FROM eTransferCentreON_Lock 
				WHERE wAgentCodeIn = @sAgentCodeIn
				AND wDate >= DATEADD(month, DATEDIFF(month, 0, GETDATE()), 0)
			
				--ORG
				SELECT @sCFAmt_Monthly_Org = ISNULL(SUM(wAmountHKD),0)
				FROM #sTransferCentreON_Lock 
				WHERE wAgentCodeIn = @sAgentCodeIn
				AND wDate >= DATEADD(month, DATEDIFF(month, 0, GETDATE()), 0)
				AND wONType = 'OLD'

				SELECT @sCFAmt_Daily_Org = ISNULL(SUM(wAmountHKD),0)
				FROM #sTransferCentreON_Lock 
				WHERE wAgentCodeIn = @sAgentCodeIn
				--AND wDate >= FORMAT(GETDATE(),'yyyy-MM-dd')
				AND wCurDateTime >= @sCFAmt_ResetDate
				AND wONType = 'OLD'

				--Insert Current
				INSERT INTO #sTransferCentreON_Lock
				SELECT tt.wTranAgentCodeIn AS wAgentCodeIn, @pGUID AS wGuid, tt.wCurDateTime, FORMAT(tt.wCurDateTime, 'yyyy-MM-dd') AS wDate,
				CASE WHEN tt.wChipStoreType IN ('STORE_C','STORE_CC','STORE_CH','WIN_R','WIN_C','WIN') THEN 'OLD' ELSE 'NEW' END AS wONType,
				tt.wCurrCode,
				SUM(tt.wAmount) AS wAmount,
				SUM(tt.wAmount * tt.wFxRateToHKD) AS wAmountHKD
				FROM @TranTable tt 
				WHERE tt.wTranAgentCodeIn = @sAgentCodeIn 
				AND tt.wAction = 'Y' 
				AND tt.wIsInternalTran = 'N' 
				AND tt.wTransferTranType = 'FROM'
				AND tt.wPairNum = 0
				GROUP BY tt.wTranAgentCodeIn, 
				tt.wCurDateTime, 
				FORMAT(tt.wCurDateTime, 'yyyy-MM-dd'),
				CASE WHEN tt.wChipStoreType IN ('STORE_C','STORE_CC','STORE_CH','WIN_R','WIN_C','WIN') THEN 'OLD' ELSE 'NEW' END,
				tt.wCurrCode

				----------------------------------------------------------------------------------------------------------------------------------------
				--Version 1
				--SELECT @sCFAmt_Monthly = ISNULL(SUM(wAmountHKD),0)
				--FROM #sTransferCentreON_Lock 
				--WHERE wAgentCodeIn = @sAgentCodeIn
				--AND wDate >= DATEADD(month, DATEDIFF(month, 0, GETDATE()), 0)
				--AND wONType = 'OLD'

				--SELECT @sCFAmt_Daily = ISNULL(SUM(wAmountHKD),0)
				--FROM #sTransferCentreON_Lock 
				--WHERE wAgentCodeIn = @sAgentCodeIn
				--AND wDate >= FORMAT(GETDATE(),'yyyy-MM-dd')
				--AND wONType = 'OLD'

				----SELECT @sCFAmt_Daily, @sCFAmt_Daily_Limit
				----SELECT @sCFAmt_Monthly, @sCFAmt_Monthly_Limit

				--IF	@sCFAmt_Daily > @sCFAmt_Daily_Limit 
				--BEGIN
				--	SET @pErrCode = 10000041
				--	SET @pErrMsg = CONCAT(@sCF_NON_STANDARD_Msg + N'當日取舊款大於上限,',CHAR(10),
				--	N'當日已取舊存為' , FORMAT(@sCFAmt_Daily_Org / 10000,'#,##0.######') , N' 萬',CHAR(10),
				--	N'上限為' , FORMAT(@sCFAmt_Daily_Limit / 10000,'#,##0.######') , N' 萬')
				--END

				--IF @sCFAmt_Monthly > @sCFAmt_Monthly_Limit
				--BEGIN
				--	SET @pErrCode = 10000041
				--	SET @pErrMsg = CONCAT(@sCF_NON_STANDARD_Msg + N'當月取舊款大於上限,' ,CHAR(10),
				--	N'當日已取舊存為' , FORMAT(@sCFAmt_Monthly_Org / 10000,'#,##0.######') , N' 萬',CHAR(10),
				--	N'上限為' , FORMAT(@sCFAmt_Monthly_Limit / 10000,'#,##0.######') , N' 萬')
				--END

				-----------------------------------------------------------------------------
				--Version 2
				--Check 連續3 日 + 上限10 萬
				--審批 - 提轉免批限額 可以RESET 
				SELECT @sCFAmt_Daily = ISNULL(SUM(wAmountHKD),0)
				FROM eTransferCentreON_Lock 
				WHERE wAgentCodeIn = @sAgentCodeIn
				AND wCurDateTime >= @sCFAmt_ResetDate
				AND wONType = 'OLD'

				IF	@sCFAmt_Daily > @sCFAmt_Daily_Limit
				BEGIN
					SET @pErrCode = 10000041
					SET @pErrMsg = CONCAT(@sCF_NON_STANDARD_Msg + N'取舊款大於上限,',CHAR(10),
					N'已取舊存為' , FORMAT(@sCFAmt_Daily_Org / 10000,'#,##0.######') , N' 萬',CHAR(10),
					N'上限為' , FORMAT(@sCFAmt_Daily_Limit / 10000,'#,##0.######') , N' 萬')
				END
			END 
		END

		-- OP#43416 [綜合理財] 修改存卡類轉換顯示 = 需要轉成內部交易
		IF @sType != '' AND @sType != 'CRMTRAN'
		BEGIN
			UPDATE tt SET tt.wIsInternalTran = 'Y'
			FROM @TranTable tt WHERE wTransferType = 'CHIP'
		END

		--------------------------------------------Run Transaction---------------------------------
		
		IF (@pTryRun = 'N' AND @pErrCode = 0)
		BEGIN

			IF @sBeginTranCount = 0 BEGIN
        		BEGIN TRAN
			END
  
				------------------------ Insert eTransferCentre -----------------------------

				--Check duplicate GUID 
				IF @sCheckGuid = 'Y'
				BEGIN
					IF (SELECT COUNT(1) FROM dbo.eTransferCentre WITH (NOLOCK) WHERE wGuid = @pGUID) > 0  BEGIN
						SET @pErrCode = 10000001
						SET @pErrMsg = CONCAT(CHAR(10),N'唯一碼相同,記錄或已存在,請退出當前版面,及檢查相關數據是否已修改!' )
					END

					IF @pErrCode > 0 BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END	
				END  
				
				INSERT INTO eTransferCentre
				(wGuid
				,wCompNo	
				,wCageCodeIn
				,wCounter
				,wShiftDate
				,wShift			
				,wUsrLineGrp
				,wUpdBy
				,wAuthBy
				,wUpdDt
				,wCanVoid
				,wRemark
				,wSMSRemark
				,wType
				,wAppRID
				,wIsCF_Non_Standard)
				SELECT 
				@pGUID
				,@pMainCompNo
				,@pMainCageCodeIn
				,@pMainCounter
				,@pMainShiftDate
				,@pMainShift
				,@sUserLineGrp
				,@sUpdBy
				,@sAuthBy
				,dbo.fnUTC8Now()
				,@sCanVoid
				,@sRemark
				,@sSMSRemark
				,@sType
				,@sAppRID
				,@sCF_NON_STANDARD
				WHERE 
				(SELECT COUNT(*) FROM eTransferCentre WHERE wGuid = @pGUID) = 0    
				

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
					SET @pErrCode = 10000032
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
							,wCageCodeIn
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
								FROM [dbo].[mCustomer] WITH (NOLOCK) WHERE RowID = @sCustomerRID;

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
				wCustomerCName = (SELECT wCustCName FROM dbo.mCustomer WITH (NOLOCK) WHERE RowID = wCustomerRid)
				WHERE ISNULL(wCustomerCName,'') = ''  
				-------------------------------------------------              
				
				--After Customer		
				  
				------------------------ Insert eTransferCentre Dtl -----------------------------
				BEGIN TRY

					INSERT INTO dbo.eTransferCentreDtl
					(
					    wGuid,
					    wCompNo,
					    wCageCodeIn,
					    wCurDateTime,
					    wShiftDate,
					    wShift,
					    wPeriodCodeIn,
						wAgentCodeIn,
					    wProcessType,
					    wType,
					    wSubType,
					    wRelatType,
					    wRelatSubType,
					    wFmCurrCode,
					    wFmAmount,
					    wFxRate,
					    wToCurrCode,
					    wToAmount,
					    wFxRateToHKD,
					    wAmountHKD,
					    wFreeHandlingFee,
					    wIsTransfer,
						wCustomerRid
					)		
					SELECT wGuid,
                           wCompNo,
                           wCageCodeIn,
                           wCurDateTime,
                           wShiftDate,
                           wShift,
                           wPeriodCodeIn,
                           wAgentCodeIn,
                           wProcessType,
                           wType,
                           wSubType,
                           wRelatType,
                           wRelatSubType,
                           wFmCurrCode,
                           wFmAmount,
                           wFxRate,
                           wToCurrCode,
                           wToAmount,
                           wFxRateToHKD,
                           wAmountHKD,
                           wFreeHandlingFee,
                           wIsTransfer,
                           wCustomerRid 
					FROM #sTransferCentreDtl

				END TRY
				BEGIN CATCH
				END CATCH

				------------------------ Insert eTransferCentre Dtl ON Lock-----------------------------
				--取款/轉帳 需要LOG
				--戶主/幕老 上限 每月30萬 每日10萬 取舊數不用審批 1號RESET

				BEGIN
					IF (SELECT COUNT(1) FROM eTransferCentreDtl dtl 
					WHERE dtl.wGuid = @pGUID 
					AND dtl.wType = 'CHIP' 
					AND dtl.wSubType = 'B' 
					AND dtl.wRelatType IN ('CASH','CHIP') 
					AND dtl.wRelatSubType IN ('CASH','B')
					AND dtl.wProcessType IN ('STC','SUN')
					) > 0
					BEGIN

						INSERT INTO eTransferCentreON_Lock
						SELECT tt.wTranAgentCodeIn AS wAgentCodeIn, @pGUID AS wGuid, tt.wCurDateTime, FORMAT(tt.wCurDateTime, 'yyyy-MM-dd') AS wDate,
						CASE WHEN tt.wChipStoreType IN ('STORE_C','STORE_CC','STORE_CH','WIN_R','WIN_C','WIN') THEN 'OLD' ELSE 'NEW' END AS wONType,
						tt.wCurrCode,
						SUM(tt.wAmount) AS wAmount,
						SUM(tt.wAmount * tt.wFxRateToHKD) AS wAmountHKD
						FROM @TranTable tt 
						WHERE tt.wTranAgentCodeIn = @sAgentCodeIn 
						AND tt.wAction = 'Y' 
						AND tt.wIsInternalTran = 'N' 
						AND tt.wTransferTranType = 'FROM'
						AND tt.wPairNum = 0
						GROUP BY tt.wTranAgentCodeIn, 
						tt.wCurDateTime, 
						FORMAT(tt.wCurDateTime, 'yyyy-MM-dd'),
						CASE WHEN tt.wChipStoreType IN ('STORE_C','STORE_CC','STORE_CH','WIN_R','WIN_C','WIN') THEN 'OLD' ELSE 'NEW' END,
						tt.wCurrCode
							
						--SELECT * FROM eTransferCentreON_Lock

						--Checking
						IF @sBypassInactive <> 'Y' AND @sCF_NON_STANDARD = 'Y' AND @sONLock = 'N'
						BEGIN

							----Version 1
							--SELECT @sCFAmt_Monthly = ISNULL(SUM(wAmountHKD),0)
							--FROM eTransferCentreON_Lock 
							--WHERE wAgentCodeIn = @sAgentCodeIn
							--AND wDate >= DATEADD(month, DATEDIFF(month, 0, GETDATE()), 0)
							--AND wONType = 'OLD'

							--SELECT @sCFAmt_Daily = ISNULL(SUM(wAmountHKD),0)
							--FROM eTransferCentreON_Lock 
							--WHERE wAgentCodeIn = @sAgentCodeIn
							--AND wDate >= FORMAT(GETDATE(),'yyyy-MM-dd')
							--AND wONType = 'OLD'

							----SELECT @sCFAmt_Daily, @sCFAmt_Daily_Limit
							----SELECT @sCFAmt_Monthly, @sCFAmt_Monthly_Limit

							--IF	@sCFAmt_Daily > @sCFAmt_Daily_Limit 
							--BEGIN
							--	SET @pErrCode = 10000041
							--	RAISERROR ('合資不達標, 當日取舊款大於上限', 16, 1);
							--END

							--IF @sCFAmt_Monthly > @sCFAmt_Monthly_Limit
							--BEGIN
							--	SET @pErrCode = 10000041
							--	RAISERROR ('合資不達標, 當月取舊款大於上限', 16, 1);
							--END
							-----------------------------------------------------------------------------
							--Version 2
							--Check 連續3 日 + 上限10 萬
							--審批 - 提轉免批限額 可以RESET 
							SELECT @sCFAmt_Daily = ISNULL(SUM(wAmountHKD),0)
							FROM eTransferCentreON_Lock 
							WHERE wAgentCodeIn = @sAgentCodeIn
							AND wCurDateTime >= @sCFAmt_ResetDate
							AND wONType = 'OLD'

							IF	@sCFAmt_Daily > @sCFAmt_Daily_Limit
							BEGIN
								SET @pErrCode = 10000041
								RAISERROR ('合資不達標, 取舊款大於上限', 16, 1);
							END

							-----------------------------------------------------------------------------
						END 
                    END
				END	


				--------------------------------------------------------------------------------------------------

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

								-------------------EXEC Update Chip Tran Mapping--------------------------------

								IF (SELECT COUNT(*) FROM @TranTable tt INNER JOIN #sChipTranMapping Dtl ON tt.DtlID = Dtl.DtlID WHERE Update_Seq = @sLoopStart) > 0
								BEGIN
									SET @sXMLStr = ''

									SET @sXMLStr = (									
									SELECT 
									 Dtl.RowID
									,tt.RowID AS wChipTranRid
									,Dtl.wType
									,Dtl.wRefRid
									,Dtl.wRefNo		
									,Dtl.RecordState						
									FROM @TranTable tt
									INNER JOIN #sChipTranMapping Dtl
									ON tt.DtlID = Dtl.DtlID
									WHERE Update_Seq = @sLoopStart
									FOR XML RAW('Record'), ROOT('DataSet') )

									--SELECT @sXMLStr

									EXEC spa.SetChipTranMapping @sXMLStr,@pMainCompNo,@pNonceToken,'N',@pErrCode output,@pErrMsg OUTPUT

									IF @pErrCode > 0 BEGIN
									RAISERROR ('UPDATE CHIP TRAN MAPPING ERROR', 16, 1);
									END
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
									,tt.wCageCodeIn AS wCageCodeIn
									,tt.wShiftDate AS wDate
									,dateadd(millisecond,@sLoopStart,tt.wCurDateTime) AS wCurDateTime
									,tt.wShift AS wShift
									,tt.wCurDateTime AS wOrgDate
									,tt.wCounter AS wCounter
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
									,tt.wPrtPage AS wPrtPage
									,1 AS wPrtRow
									,CASE WHEN tt.wType = 'B' THEN '' ELSE Dtl.wRefNoOrg  END AS wLinkRefNo
									,@pGUID AS wGuid
									,@sUpdBy AS wUpdBy
									,@sUpdDt AS wUpdDt
									,0 AS wGrpTotAmt_Cash
									,wIsInternalTran AS wIsInternal
									,ISNULL(Dtl.wIsInterest,'N') AS wIsInterest
									,ISNULL(Dtl.wInterestYearMth,'N') AS wInterestYearMth
									,@sAuthBy AS wAuthBy
									,Dtl.wIOURefNo AS wIOURefNo
									--,wGuidType
									,tt.wCustomerRid AS wCustomerRid
									,Dtl.wSettleInstantTranNo AS wSettleInstantTranNo
									,tt.wCurrCode AS wCurrCode
									,tt.wFxRateToHKD AS wFxRate
									,Dtl.wMonthlyRowID AS wMonthlyRowID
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
								UPDATE tt SET tt.RowID = @sRowID, tt.wRefNo = (SELECT wRefNo FROM dbo.eChipTran ect WHERE RowID = @sRowID) FROM @TranTable tt WHERE Update_Seq = @sLoopStart

								-------------------Insert Chip Tran Mapping--------------------------------

								IF ((SELECT wTransferTranType FROM @TranTable WHERE Update_Seq = @sLoopStart) = 'TO'
								AND (SELECT COUNT(*) FROM @TranTable tt INNER JOIN #sChipTranMapping sctm ON tt.DtlID = sctm.DtlID) > 0)
								BEGIN
									SET @sXMLStr = ''

									SET @sXMLStr = (									
									SELECT 
									0 AS RowID
									,tt.RowID AS wChipTranRid
									,Dtl.wType
									,Dtl.wRefRid
									,Dtl.wRefNo		
									,'I' AS RecordState						
									FROM @TranTable tt
									INNER JOIN #sChipTranMapping Dtl
									ON tt.DtlID = Dtl.DtlID
									WHERE Update_Seq = @sLoopStart
									FOR XML RAW('Record'), ROOT('DataSet') )

									--SELECT @sXMLStr

									EXEC spa.SetChipTranMapping @sXMLStr,@pMainCompNo,@pNonceToken,'N',@pErrCode output,@pErrMsg OUTPUT

									IF @pErrCode > 0 BEGIN
									RAISERROR ('UPDATE CHIP TRAN MAPPING ERROR', 16, 1);
									END
								END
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
									,data.wRateType = tt.wRateType
									,data.wRollSource = tt.wRollSource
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
								EXEC spa.SetIOUTran @sXMLStr,'U',@pMainCompNo,@pMainCageCodeIn,@pMainCounter,@pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output
							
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
								EXEC spa.SetIOUTran @sXMLStr,'D',@pMainCompNo,@pMainCageCodeIn,@pMainCounter,@pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output
							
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
									,tt.wCageCodeIn AS wCageCodeIn
									,tt.wShiftDate AS wDate
									,dateadd(millisecond,@sLoopStart,tt.wCurDateTime) AS wCurDateTime
									,tt.wShift AS wShift
									,tt.wCounter AS wCounter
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
									,Dtl.wTelebetRid AS wTelebetRid
									,Dtl.wTelebetSessionID AS wTelebetSessionID
									,tt.wSysRemark AS wSysRemark
									,@pGUID AS wGuid
									,Dtl.wRollSource
									,Dtl.wRateType
									,Dtl.wHoldStoreRate
									,Dtl.wMaxIOUHoldAmt
									,Dtl.wCreditAgentCodeIn
									,Dtl.wSourceCurrCode
									,Dtl.wSourceFxRate
									,Dtl.wHoldYearMth

								FROM @TranTable tt
								LEFT JOIN #sIOUTranDtl  Dtl
								ON tt.DtlID = Dtl.DtlID
								WHERE Update_Seq = @sLoopStart								
								FOR XML RAW('Record'), ROOT('DataSet') )
								
								--------------------EXEC INSERT IOU TRAN--------------------------
								EXEC spa.SetIOUTran @sXMLStr,'I',@pMainCompNo,@pMainCageCodeIn,@pMainCounter,@pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output

								IF @pErrCode > 0 BEGIN
								RAISERROR ('UPDATE IOU ERROR', 16, 1);
								END

								--Fill RowID
								UPDATE tt SET tt.RowID = @sRowID, tt.wRefNo = (SELECT wRefNo FROM dbo.eIOUTran eit WHERE RowID = @sRowID) FROM @TranTable tt WHERE Update_Seq = @sLoopStart

								--Update Capital Dtl when hold store marker
								UPDATE capdtl SET 
								capdtl.wIOURid = @sRowID
								,capdtl.wIOURefNo = (SELECT TOP 1 wRefNo FROM dbo.eIOUTran WITH (NOLOCK) WHERE RowID = @sRowID)
								FROM #sCapitalTranDtl capdtl
								INNER JOIN @TranTable tt
								ON tt.DtlID = capdtl.DtlID
								WHERE tt.wType = 'H'
								AND capdtl.wIOURefNo = ''

								-------------------Insert IOU Source--------------------------------

								IF ((SELECT wTransferTranType FROM @TranTable WHERE Update_Seq = @sLoopStart) = 'FROM'
								AND (SELECT COUNT(*) FROM @TranTable tt INNER JOIN #sIOUTranSourceDtl sitsd ON tt.DtlID = sitsd.DtlID) > 0)
								BEGIN
									SET @sXMLStr = ''

									SET @sXMLStr = (									
									SELECT 
									0 AS RowID
									,tt.wCompNo AS wCompNo 
									,tt.wTranAgentCodeIn AS wAgentCodeIn
									,tt.wCageCodeIn AS wCageCodeIn
									,tt.wCounter AS wCounter
									,ISNULL(Dtl.wOrgDate,tt.wCurDateTime) AS wOrgDate
									,tt.wShiftDate AS wDate
									,tt.wPeriodCodeIn AS wPeriodCodeIn
									,tt.wShift AS wShift
									,dateadd(millisecond,@sLoopStart + sitsd.wRefRID,tt.wCurDateTime) AS wCurDateTime
									,dateadd(millisecond,@sLoopStart + sitsd.wRefRID,tt.wCurDateTime) AS wCheckOutDateTime
									--,wLastSettleDate
									,CASE WHEN wTransferTranType = 'FROM' THEN Dtl.wTranType ELSE REPLACE(Dtl.wTranType,'O','R') END AS wTranType
									,tt.wType AS wIOUType
									,'' AS wReturnType
									,sitsd.wIOUSource AS wIOUSource
									,(SELECT TOP 1 wRefNo FROM dbo.eIOUTran WITH (NOLOCK) WHERE RowID = @sRowID) AS wRefNo
									,@sRowID AS wRefRID
									,tt.wCurrCode AS wCurrCode
									,Dtl.wRateType AS wRateType
									,tt.wFxRateToHKD AS wFxRate
									,sitsd.wAmount AS wAmount
									,sitsd.wAmount * tt.wFxRateToHKD AS wAmountHKD
									,0 AS wTotSetAmt
									,0 AS wTotSetAmtHKD
									,sitsd.wMaxIOUHoldAmt AS wMaxIOUHoldAmt
									,CASE WHEN wTransferTranType = 'FROM' THEN 'O' ELSE 'C' END AS wStatus
									,'N' AS wIsVoid
									,sitsd.wIOUContractNo AS wIOUContractNo
									,sitsd.wCreditAgentCodeIn AS wIOUContractNoAgentCodeIn
									,sitsd.wCreditAgentCodeIn AS wCreditAgentCodeIn
									,sitsd.wCashIOUContractNo AS wCashIOUContractNo
									,@pGUID AS wGuid
									,@sUpdBy AS wUpdBy
									,@sUpdDt AS wUpdDt
									,@sAuthBy AS wAuthBy
									FROM @TranTable tt
									INNER JOIN #sIOUTranSourceDtl sitsd
									ON tt.DtlID = sitsd.DtlID
									LEFT JOIN #sIOUTranDtl  Dtl
									ON tt.DtlID = Dtl.DtlID
									WHERE Update_Seq = @sLoopStart
									FOR XML RAW('Record'), ROOT('DataSet') )

									--SELECT @sXMLStr

									EXEC spa.SetIOUTranSource @sXMLStr,'I',@pMainCompNo,@pNonceToken,'N',@pErrCode output,@pErrMsg OUTPUT

									IF @pErrCode > 0 BEGIN
									RAISERROR ('UPDATE IOU SOURCE ERROR', 16, 1);
									END
								END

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
									,data.wCheckOutDateTime = tt.wCheckOutDateTime
									,data.wTranType = tt.wTranType
									,data.wRateType = tt.wRateType
									,data.wRollSource = tt.wRollSource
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

								EXEC spa.SetSpecialIOUTran @sXMLStr,'U',@pMainCompNo,@pMainCageCodeIn,@pMainCounter,@pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output
							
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
								EXEC spa.SetSpecialIOUTran @sXMLStr,'D',@pMainCompNo,@pMainCageCodeIn,@pMainCounter,@pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output
								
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
									,tt.wCageCodeIn AS wCageCodeIn
									,tt.wShiftDate AS wDate
									,(CAST (ISNULL(Dtl.wOrgDate,tt.wCurDateTime) AS DATE)) AS wLoanDateTime
									,dateadd(millisecond,@sLoopStart,tt.wCurDateTime) AS wCurDateTime
									,tt.wCurDateTime AS wInputDateTime
									,CAST(Dtl.wCheckOutDateTime AS DATE) AS wCheckOutDateTime	
									,tt.wShift AS wShift
									,tt.wCounter AS wCounter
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
									,Dtl.wRollSource
									,Dtl.wRateType
									,Dtl.wHoldStoreRate
									,Dtl.wMaxIOUHoldAmt
									,Dtl.wCreditAgentCodeIn

								FROM @TranTable tt
								LEFT JOIN #sIOUTranDtl  Dtl
								ON tt.DtlID = Dtl.DtlID
								WHERE Update_Seq = @sLoopStart								
								FOR XML RAW('Record'), ROOT('DataSet') )

								--------------------EXEC INSERT IOU TRAN--------------------------
								EXEC spa.SetSpecialIOUTran @sXMLStr,'I',@pMainCompNo,@pMainCageCodeIn,@pMainCounter,@pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output
							
								IF @pErrCode > 0 BEGIN
								RAISERROR ('UPDATE SPECIAL IOU ERROR', 16, 1);
								END

								--Fill RowID
								UPDATE tt SET tt.RowID = @sRowID, tt.wRefNo = (SELECT wRefNo FROM dbo.eSpecialIOUTran esit WHERE RowID = @sRowID) FROM @TranTable tt WHERE Update_Seq = @sLoopStart

								--Update Capital Dtl when hold store marker
								UPDATE capdtl SET 
								capdtl.wIOURid = @sRowID
								,capdtl.wIOURefNo = (SELECT TOP 1 wRefNo FROM dbo.eSpecialIOUTran WITH (NOLOCK) WHERE RowID = @sRowID)
								FROM #sCapitalTranDtl capdtl
								INNER JOIN @TranTable tt
								ON tt.DtlID = capdtl.DtlID
								WHERE tt.wType = 'H'
								AND capdtl.wIOURefNo = ''

								-------------------Insert IOU Source--------------------------------

								IF ((SELECT wTransferTranType FROM @TranTable WHERE Update_Seq = @sLoopStart) = 'FROM'
								AND (SELECT COUNT(*) FROM @TranTable tt INNER JOIN #sIOUTranSourceDtl sitsd ON tt.DtlID = sitsd.DtlID) > 0)
								BEGIN
									SET @sXMLStr = ''

									SET @sXMLStr = (									
									SELECT 
									0 AS RowID
									,tt.wCompNo AS wCompNo 
									,tt.wTranAgentCodeIn AS wAgentCodeIn
									,tt.wCageCodeIn AS wCageCodeIn
									,tt.wCounter AS wCounter
									,ISNULL(Dtl.wOrgDate,tt.wCurDateTime) AS wOrgDate
									,tt.wShiftDate AS wDate
									,tt.wPeriodCodeIn AS wPeriodCodeIn
									,tt.wShift AS wShift
									,dateadd(millisecond,@sLoopStart + sitsd.wRefRID,tt.wCurDateTime) AS wCurDateTime
									,CAST(Dtl.wCheckOutDateTime AS DATE) AS wCheckOutDateTime
									--,wLastSettleDate
									,CASE WHEN wTransferTranType = 'FROM' THEN Dtl.wTranType ELSE REPLACE(Dtl.wTranType,'O','R') END AS wTranType
									,tt.wType AS wIOUType
									,'' AS wReturnType
									,sitsd.wIOUSource AS wIOUSource
									,(SELECT TOP 1 wRefNo FROM dbo.eSpecialIOUTran WITH (NOLOCK) WHERE RowID = @sRowID) AS wRefNo
									,@sRowID AS wRefRID
									,tt.wCurrCode AS wCurrCode
									,Dtl.wRateType AS wRateType
									,tt.wFxRateToHKD AS wFxRate
									,sitsd.wAmount AS wAmount
									,sitsd.wAmount * tt.wFxRateToHKD AS wAmountHKD
									,0 AS wTotSetAmt
									,0 AS wTotSetAmtHKD
									,sitsd.wMaxIOUHoldAmt AS wMaxIOUHoldAmt
									,CASE WHEN wTransferTranType = 'FROM' THEN 'O' ELSE 'C' END AS wStatus
									,'N' AS wIsVoid
									,sitsd.wIOUContractNo AS wIOUContractNo
									,sitsd.wCreditAgentCodeIn AS wIOUContractNoAgentCodeIn
									,sitsd.wCreditAgentCodeIn AS wCreditAgentCodeIn
									,sitsd.wCashIOUContractNo AS wCashIOUContractNo
									,@pGUID AS wGuid
									,@sUpdBy AS wUpdBy
									,@sUpdDt AS wUpdDt
									,@sAuthBy AS wAuthBy
									FROM @TranTable tt
									INNER JOIN #sIOUTranSourceDtl sitsd
									ON tt.DtlID = sitsd.DtlID
									LEFT JOIN #sIOUTranDtl  Dtl
									ON tt.DtlID = Dtl.DtlID
									WHERE Update_Seq = @sLoopStart
									FOR XML RAW('Record'), ROOT('DataSet') )

									--SELECT @sXMLStr

									EXEC spa.SetSpecialIOUTranSource @sXMLStr,'I',@pMainCompNo,@pNonceToken,'N',@pErrCode output,@pErrMsg OUTPUT
                                    
									IF @pErrCode > 0 BEGIN
									RAISERROR ('UPDATE SPECIAL IOU SOURCE ERROR', 16, 1);
									END
								END

								--------------------------------------------------------------------

							END
						END
						---------------------------------------------------------------------------------------------------------------	

						--------------------------------------------------SP IOU TRAN (IOUSTORE)----------------------------------------------------
						IF ((SELECT wTransferType FROM @TranTable WHERE Update_Seq = @sLoopStart) = 'IOUSTORE')
						BEGIN

							SET @sXMLStr = (
							SELECT
								0 AS RowID
								,tt.wCompNo AS wCompNo
								,tt.wCageCodeIn AS wCageCodeIn
								,tt.wShiftDate AS wDate
								,(CAST (ISNULL(Dtl.wOrgDate,tt.wCurDateTime) AS DATE)) AS wLoanDateTime
								,dateadd(millisecond,@sLoopStart,tt.wCurDateTime) AS wCurDateTime
								,tt.wCurDateTime AS wInputDateTime
								,CAST(Dtl.wCheckOutDateTime AS DATE) AS wCheckOutDateTime
								,tt.wShift AS wShift
								,tt.wCounter AS wCounter
								,tt.wType AS wType
								,CASE WHEN wTransferTranType = 'FROM' THEN REPLACE(Dtl.wTranType,'O','R') ELSE Dtl.wTranType END AS wTranType   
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
								,tt.wAmount * -1 AS wAmount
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
								,tt.wFxRateToHKD AS wFxRateHKD
								,(tt.wAmount * tt.wFxRateToHKD) * -1 AS wAmountHKD
								,0 AS wTotSetAmtHKD
								--,wToken
								,tt.wSysRemark AS wSysRemark
								,@pGUID AS wGuid
								,Dtl.wRollSource
								,Dtl.wRateType
								,Dtl.wHoldStoreRate
								,Dtl.wMaxIOUHoldAmt
								,Dtl.wCreditAgentCodeIn

							FROM @TranTable tt
							LEFT JOIN #sIOUTranDtl  Dtl
							ON tt.DtlID = Dtl.DtlID
							WHERE Update_Seq = @sLoopStart								
							FOR XML RAW('Record'), ROOT('DataSet') )

						--------------------EXEC INSERT IOU TRAN--------------------------
						EXEC spa.SetSpecialIOUTran @sXMLStr,'I',@pMainCompNo,@pMainCageCodeIn,@pMainCounter,@pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output
							
						IF @pErrCode > 0 BEGIN
						RAISERROR ('UPDATE SPECIAL IOU ERROR', 16, 1);
						END

						--Fill RowID
						UPDATE tt SET tt.RowID = @sRowID, tt.wRefNo = (SELECT wRefNo FROM dbo.eSpecialIOUTran esit WHERE RowID = @sRowID) FROM @TranTable tt WHERE Update_Seq = @sLoopStart

						--------------------------------------------------------------------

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
									,data.wEstUnHoldDate = tt.wEstUnHoldDate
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
								RAISERROR ('[U]UPDATE CAPITAL TRAN ERROR', 16, 1);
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
								RAISERROR ('[D]UPDATE CAPITAL TRAN ERROR', 16, 1);
								END

								--------------------------------------------------------------------

							END
							ELSE
							BEGIN

								SET @sXMLStr = (
								SELECT 
									0 AS RowID
									,tt.wCompNo AS wCompNo
									,tt.wCageCodeIn AS wCageCodeIn
									,tt.wCounter AS wCounter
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
									,CASE WHEN tt.wTransferTranType = 'FROM' AND tt.wType NOT IN ('S','C','G') THEN 'C' ELSE 'O' END AS wStatus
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
									,ISNULL(Dtl.wIsInterest,'N') AS wIsInterest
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
									,Dtl.wTelebetRid AS wTelebetRid	
									,Dtl.wTelebetSessionID AS wTelebetSessionID				
										
									,Dtl.wCustExternalRollDtlRowID AS wCustExternalRollDtlRowID	-- eCustExternalRollDtl Use			
									,Dtl.wMIType AS wMIType	
									,Dtl.wEstUnHoldDate AS wEstUnHoldDate
								FROM @TranTable tt
								LEFT JOIN #sCapitalTranDtl Dtl
								ON tt.DtlID = Dtl.DtlID
								INNER JOIN mAgent ag
								ON tt.wTranAgentCodeIn = ag.wAgentCodeIn
								WHERE Update_Seq = @sLoopStart
								FOR XML RAW('Record'), ROOT('DataSet') )	
												
								--------------------EXEC INSERT CAPITAL TRAN--------------------------
								EXEC spa.SetCapitalTran @sXMLStr,'I',@pMainCompNo,@pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg OUTPUT
                                
								IF @pErrCode > 0 BEGIN
								RAISERROR ('[I]UPDATE CAPITAL TRAN ERROR', 16, 1);
								END

								--Fill RowID
								UPDATE tt SET tt.RowID = @sRowID , tt.wRefNo = (SELECT wRefNo FROM dbo.eCapitalTran ect WHERE RowID = @sRowID) FROM @TranTable tt WHERE Update_Seq = @sLoopStart

								--------------------------------------------------------------------
							END
						END	
						---------------------------------------------------------------------------------------------------------------						
												
					END

					SET @sLoopStart = @sLoopStart + 1

				END	

				/****************************************************************************/
				
				--交易碼 買入賣出
				IF RIGHT(@pGUID,3) IN ('DTC') 
				BEGIN
					--ChipTran
					--IOUTran
					;WITH cteFmRecordSource AS (
						SELECT tt.wCompNo, tt.wCageCodeIn, tt.wTransferTranType, tt.wChipStoreType AS wSourceType,SUM(itt.wAmount) AS wFmAmount, SUM(itt.wToAmount) AS wAmount, tt.wFxRate, tt.wCurrCode, tt.wPairNum
						FROM  @TranTable tt
						INNER JOIN #InternalTranTable itt
						ON tt.id_num = itt.id_num
						WHERE (tt.wCageCodeIn <> @pCageCodeIn OR itt.wFmCurrCode != itt.wToCurrCode) AND tt.wAction = 'Y'
						AND (tt.wTransferTranType = 'FROM' AND tt.wTransferType IN ('CHIP','CAPITAL') AND tt.wType != 'I')
						AND @sIsBuyDiscountChip = 'Y'
						GROUP BY tt.wCompNo, tt.wCageCodeIn, tt.wTransferTranType, tt.wChipStoreType, tt.wFxRate, tt.wCurrCode, tt.wPairNum
					), cteToRecordSource AS (
						SELECT CASE WHEN tt.wTransferType = 'IOU' THEN 'EIOU' 
							WHEN tt.wTransferType = 'SPIOU' THEN 'ESPIOU'
							WHEN tt.wTransferType = 'CHIP' AND tt.wType = 'B' THEN 'ECHIP_B'
							WHEN tt.wTransferType = 'CHIP' AND tt.wType = 'I' THEN 'ECHIP_I'
							END AS wType
						,CASE WHEN wTransferTranType = 'VOID' THEN 'VOID' 
							WHEN wTransferTranType = 'UPDATE' THEN 'UPDATE' ELSE								
							CASE WHEN wTransferType = 'CHIP' AND tt.wType = 'B' THEN 
								CASE WHEN wTransferTranType = 'TO' THEN 'CR' ELSE 'CS' END
							WHEN wTransferType = 'CHIP' AND tt.wType = 'I' THEN 
								CASE WHEN wTransferTranType = 'TO' THEN 'ICR' ELSE 'ICS' END
							WHEN wTransferType = 'CASH' THEN
								CASE WHEN wTransferTranType = 'TO' THEN 'CASHR' ELSE 'CASHS' END
							WHEN wTransferType IN ('IOU','SPIOU')   THEN
								CASE WHEN wTransferTranType = 'FROM' THEN IOUDtl.wTranType ELSE REPLACE(IOUDtl.wTranType,'O','R') END
							WHEN wTransferType = 'CAPITAL' AND tt.wType = 'M' THEN 
								CASE WHEN wTransferTranType = 'TO' THEN 'MCR' ELSE 'MCS' END
							WHEN wTransferType = 'CAPITAL' AND tt.wType = 'H' THEN 
								CASE WHEN wTransferTranType = 'TO' THEN 'HCR' ELSE 'HCS' END
							WHEN wTransferType = 'CAPITAL' AND tt.wType = 'F' AND sctd.wMType = 'IOU' THEN 
								CASE WHEN wTransferTranType = 'TO' THEN 'FCR' ELSE 'FCS' END
							WHEN wTransferType = 'CAPITAL' AND tt.wType = 'F' AND sctd.wMType = 'F' THEN 
								CASE WHEN wTransferTranType = 'TO' THEN 'FFCR' ELSE 'FFCS' END
							WHEN wTransferType = 'CAPITAL' AND tt.wType = 'F' AND sctd.wMType = 'Y' THEN 
								CASE WHEN wTransferTranType = 'TO' THEN 'FYCR' ELSE 'FYCS' END
							WHEN wTransferType = 'CAPITAL' AND tt.wType = 'S' THEN 
								CASE WHEN wTransferTranType = 'TO' THEN 'SCR' ELSE 'SCS' END
							WHEN wTransferType = 'CAPITAL' AND tt.wType = 'C' THEN 
								CASE WHEN wTransferTranType = 'TO' THEN 'CCR' ELSE 'CCS' END
							WHEN wTransferType = 'CAPITAL' AND tt.wType = 'Y' THEN 
								CASE WHEN wTransferTranType = 'TO' THEN 'YCR' ELSE 'YCS' END
							WHEN wTransferType = 'CAPITAL' AND tt.wType = 'O' THEN 
								CASE WHEN wTransferTranType = 'TO' THEN 'OCR' ELSE 'OCS' END
							WHEN wTransferType = 'CAPITAL' AND tt.wType = 'G' THEN 
								CASE WHEN wTransferTranType = 'TO' THEN 'GCR' ELSE 'GCS' END
							WHEN wTransferType = 'IOUSTORE' AND tt.wType = 'Y' THEN 
								CASE WHEN wTransferTranType = 'TO' AND IOUDtl.wTranType = 'CWO' THEN 'CWR' 
									WHEN wTransferTranType = 'TO' AND IOUDtl.wTranType = 'TSO' THEN 'TSR' ELSE '' END
							ELSE '' END 
						END AS wTranType
						,tt.wCompNo, tt.wCageCodeIn, tt.wTransferTranType, CASE WHEN tt.wType = 'I' THEN '' ELSE ISNULL(tt.wChipStoreType,IOUDtl.wRollSource) END AS wSourceType, SUM(tt.wAmount) AS wAmount, tt.wFxRate, tt.wCurrCode, tt.RowID, tt.wRefNo, tt.wTranAgentCodeIn
						FROM @TranTable tt
						LEFT JOIN #sIOUTranDtl IOUDtl ON tt.DtlID = IOUDtl.DtlID
						LEFT JOIN #sCapitalTranDtl sctd ON tt.DtlID = sctd.DtlID
						WHERE tt.wIsInternalTran = 'N' AND tt.wCageCodeIn = @pCageCodeIn AND tt.wPrtPage = 1 AND tt.wAction = 'Y' 
						AND ((tt.wTransferTranType = 'FROM' AND tt.wTransferType IN ('CHIP','IOU','SPIOU','CAPITAL') AND tt.wType != 'I')
						OR (tt.wTransferTranType = 'TO' AND tt.wTransferType IN ('CHIP') AND tt.wType = 'I'))

						GROUP BY tt.wCompNo, tt.wCageCodeIn, tt.wTransferTranType, tt.wTransferType, tt.wType, tt.wChipStoreType, tt.wFxRate, tt.wCurrCode, IOUDtl.wRollSource, tt.RowID, tt.wRefNo, IOUDtl.wTranType, sctd.wMType, tt.wTranAgentCodeIn
					), cteTtlFmAmt AS (
						SELECT fm.wCurrCode, fm.wSourceType, SUM(fm.wAmount) AS wAmount 
						FROM cteFmRecordSource fm
						GROUP BY fm.wCurrCode, fm.wSourceType
					), cteFmRecord AS (
						SELECT fs.wCompNo,
                               fs.wCageCodeIn,
                               fs.wTransferTranType,
                               fs.wSourceType,
                               fs.wFmAmount,
                               fs.wAmount,
                               fs.wFxRate,
                               fs.wCurrCode,
                               fs.wPairNum 
						FROM cteFmRecordSource fs
						WHERE fs.wSourceType != 'CHIP_DIS'
					), cteToRecord AS (
						SELECT ts.wType,
                               ts.wTranType,
                               ts.wCompNo,
                               ts.wCageCodeIn,
                               ts.wTransferTranType,
                               ts.wSourceType,
                               ts.wAmount,
                               ts.wFxRate,
                               ts.wCurrCode,
                               ts.RowID,
                               ts.wRefNo 
						FROM cteToRecordSource ts
						WHERE ts.wSourceType != 'CHIP_DIS'
					), cteMissToAmt AS (
						SELECT 
						RowID = -1
						,wCompNo = tor.wCompNo
						,wCageCodeIn = tor.wCageCodeIn
						,wCurDateTime = @sCurDateTime
						,wDate = @pMainShiftDate
						,wAgentCodeIn = @sAgentCodeIn
						,wDepositor = @sCustomer
						,wGuid = @pGUID
						,wTranType = tor.wTranType
						,wCurrCode = tor.wCurrCode
						,wAmount = tor.wAmount - fmr.wAmount  
						,wDiffAmount = 0
						,wDiscountAmount = 0
						,wSourceType = tor.wSourceType
						,wStatus = 'O'
						,wRemark = ''
						,wCurrCode_Org = tor.wCurrCode
						,wFxRate = 1
						,wCompNo_Org = tor.wCompNo
						,wCageCodeIn_Org = tor.wCageCodeIn
						,wAgentCodeIn_Org = @sAgentCodeIn
						,wAmount_Org = tor.wAmount - fmr.wAmount 
						,wUpdBy = @sUpdBy
						,RecordStage = 'I'
						FROM cteToRecord tor
						INNER JOIN cteTtlFmAmt fmr
						ON tor.wCurrCode = fmr.wCurrCode
						AND tor.wSourceType = fmr.wSourceType
						AND tor.wAmount != fmr.wAmount
					), cteDiscountChip AS (
						SELECT ts.wType,
                               ts.wTranType,
                               ts.wCompNo,
                               ts.wCageCodeIn,
                               ts.wTransferTranType,
                               ts.wSourceType,
                               ts.wAmount,
                               ts.wFxRate,
                               ts.wCurrCode,
                               ts.RowID,
                               ts.wRefNo,
							   ts.wTranAgentCodeIn
						FROM cteToRecordSource ts
						WHERE ts.wSourceType = 'CHIP_DIS'
					), cteResult AS (
						SELECT 
						RowID = -1
						,wCompNo = tor.wCompNo
						,wCageCodeIn = tor.wCageCodeIn
						,wCurDateTime = @sCurDateTime
						,wDate = @pMainShiftDate
						,wAgentCodeIn = @sAgentCodeIn
						,wDepositor = @sCustomer
						,wGuid = @pGUID
						,wTranType = tor.wTranType
						,wCurrCode = tor.wCurrCode
						,wAmount = ISNULL(fmr.wAmount,tor.wAmount)  
						,wSourceType = tor.wSourceType
						,wStatus = 'O'
						,wRemark = ''
						,wCurrCode_Org = ISNULL(fmr.wCurrCode,tor.wCurrCode)
						,wFxRate = CASE WHEN tor.wCurrCode = ISNULL(fmr.wCurrCode,tor.wCurrCode) THEN 1 ELSE ISNULL(fmr.wFxRate,tor.wFxRate) END 
						,wCompNo_Org = ISNULL(fmr.wCompNo,tor.wCompNo)
						,wCageCodeIn_Org = ISNULL(fmr.wCageCodeIn,tor.wCageCodeIn)
						,wAgentCodeIn_Org = @sAgentCodeIn
						,wAmount_Org = ISNULL(fmr.wFmAmount,tor.wAmount) 
						,wUpdBy = @sUpdBy
						,RecordStage = 'I'
						FROM cteToRecord tor
						LEFT JOIN cteFmRecord fmr
						ON 1 = 1

						UNION ALL
            
						SELECT
						ma.RowID,
						ma.wCompNo,
						ma.wCageCodeIn,
						ma.wDate,
						ma.wCurDateTime,
						ma.wAgentCodeIn,
						ma.wDepositor,
						ma.wGuid,
						ma.wTranType,
						ma.wCurrCode,
						ma.wAmount,
						ma.wSourceType,
						ma.wStatus ,
						ma.wRemark,
						ma.wCurrCode_Org,
						ma.wFxRate,
						ma.wCompNo_Org,
						ma.wCageCodeIn_Org,
						ma.wAgentCodeIn_Org,
						ma.wAmount_Org,
						ma.wUpdBy,
						ma.RecordStage FROM cteMissToAmt ma
					), cteResultSum AS (
						SELECT r.RowID,
                            r.wCompNo,
                            r.wCageCodeIn,
                            r.wCurDateTime,
                            r.wDate,
                            r.wAgentCodeIn,
                            r.wDepositor,
                            r.wGuid,
                            r.wTranType,
                            r.wCurrCode,
                            r.wAmount,
							wAmountSum = (SELECT SUM(wAmount) FROM cteResult),
                            r.wSourceType,
                            r.wStatus,
                            r.wRemark,
                            r.wCurrCode_Org,
                            r.wFxRate,
                            r.wCompNo_Org,
                            r.wCageCodeIn_Org,
                            r.wAgentCodeIn_Org,
                            r.wAmount_Org,
                            r.wUpdBy,
                            r.RecordStage 
						FROM cteResult r
					),ctexml (xmlstr) AS (

						SELECT (SELECT rs.RowID,
							   rs.wCompNo,
							   rs.wCageCodeIn,
							   rs.wCurDateTime,
							   rs.wDate,
							   rs.wAgentCodeIn,
							   rs.wDepositor,
							   rs.wGuid,
							   CASE WHEN @sIsBuyDiscountChip = 'N' THEN 'CR' ELSE rs.wTranType END AS wTranType,
							   rs.wCurrCode,
							   rs.wAmount,
							   CASE WHEN @sIsBuyDiscountChip = 'N' THEN  ROUND(dc.wAmount * (rs.wAmount / rs.wAmountSum),0) - rs.wAmount ELSE rs.wAmount - ROUND(dc.wAmount * (rs.wAmount / rs.wAmountSum),0) END  AS wDiffAmount,
							   ROUND(dc.wAmount * (rs.wAmount / rs.wAmountSum),0) AS wDiscountAmount,
							   rs.wSourceType,
							   rs.wStatus,
							   rs.wRemark,
							   rs.wCurrCode_Org,
							   rs.wFxRate,
							   rs.wCompNo_Org,
							   rs.wCageCodeIn_Org,
							   rs.wAgentCodeIn_Org,
							   rs.wAmount_Org,
							   rs.wUpdBy,
							   rs.RecordStage 
						FROM cteResultSum rs
						LEFT JOIN cteDiscountChip dc
						ON 1 = 1
						FOR XML RAW('Record'), TYPE)
						FOR XML PATH('DataSet') 
					)
						
				
					SELECT @sXMLStr_DiscountDtl = ctexml.xmlstr FROM ctexml
					EXEC spa.SetChipTranDiscountChipLog @pXML = @sXMLStr_DiscountDtl,                 -- xml
					                                    @pMainCompNo = @pMainCompNo,             -- int
					                                    @pNonceToken = '',            -- varchar(64)
					                                    @pErrCode = @pErrCode OUTPUT, -- int
					                                    @pErrMsg = @pErrMsg OUTPUT,   -- nvarchar(200)
					                                    @pRtnTable = 'N'               -- char(1)
					
					IF @pErrCode > 0 BEGIN
						RAISERROR ('UPDATE ChipTranMTBFundInSource ERROR', 16, 1);
					END	

				END

				/****************************************************************************/
				--MTB
				--買黑洞碼 需要INSERT ChipTranMTBFundInSource
				IF RIGHT(@pGUID,3) IN ('EBC') 
				BEGIN

					--ChipTran
					--IOUTran
					;WITH cteFmRecord AS (
						SELECT tt.wCompNo, tt.wCageCodeIn, tt.wTransferTranType, tt.wChipStoreType AS wSourceType,SUM(itt.wAmount) AS wFmAmount, SUM(itt.wToAmount) AS wAmount, tt.wFxRate, tt.wCurrCode, tt.wPairNum
						FROM  @TranTable tt
						INNER JOIN #InternalTranTable itt
						ON tt.id_num = itt.id_num
						WHERE (tt.wCageCodeIn <> @pCageCodeIn OR itt.wFmCurrCode != itt.wToCurrCode) AND tt.wAction = 'Y'
						AND (tt.wTransferTranType = 'FROM' AND tt.wTransferType IN ('CHIP','CAPITAL') AND tt.wType != 'I')
						GROUP BY tt.wCompNo, tt.wCageCodeIn, tt.wTransferTranType, tt.wChipStoreType, tt.wFxRate, tt.wCurrCode, tt.wPairNum
					), cteToRecord AS (
						SELECT CASE WHEN tt.wTransferType = 'IOU' THEN 'EIOU' 
							WHEN tt.wTransferType = 'SPIOU' THEN 'ESPIOU'
							WHEN tt.wTransferType = 'CHIP' AND tt.wType = 'B' THEN 'ECHIP_B'
							WHEN tt.wTransferType = 'CHIP' AND tt.wType = 'I' THEN 'ECHIP_I'
							END AS wType
						,CASE WHEN wTransferTranType = 'VOID' THEN 'VOID' 
							WHEN wTransferTranType = 'UPDATE' THEN 'UPDATE' ELSE								
							CASE WHEN wTransferType = 'CHIP' AND tt.wType = 'B' THEN 
								CASE WHEN wTransferTranType = 'TO' THEN 'CR' ELSE 'CS' END
							WHEN wTransferType = 'CHIP' AND tt.wType = 'I' THEN 
								CASE WHEN wTransferTranType = 'TO' THEN 'ICR' ELSE 'ICS' END
							WHEN wTransferType = 'CASH' THEN
								CASE WHEN wTransferTranType = 'TO' THEN 'CASHR' ELSE 'CASHS' END
							WHEN wTransferType IN ('IOU','SPIOU')   THEN
								CASE WHEN wTransferTranType = 'FROM' THEN IOUDtl.wTranType ELSE REPLACE(IOUDtl.wTranType,'O','R') END
							WHEN wTransferType = 'CAPITAL' AND tt.wType = 'M' THEN 
								CASE WHEN wTransferTranType = 'TO' THEN 'MCR' ELSE 'MCS' END
							WHEN wTransferType = 'CAPITAL' AND tt.wType = 'H' THEN 
								CASE WHEN wTransferTranType = 'TO' THEN 'HCR' ELSE 'HCS' END
							WHEN wTransferType = 'CAPITAL' AND tt.wType = 'F' AND sctd.wMType = 'IOU' THEN 
								CASE WHEN wTransferTranType = 'TO' THEN 'FCR' ELSE 'FCS' END
							WHEN wTransferType = 'CAPITAL' AND tt.wType = 'F' AND sctd.wMType = 'F' THEN 
								CASE WHEN wTransferTranType = 'TO' THEN 'FFCR' ELSE 'FFCS' END
							WHEN wTransferType = 'CAPITAL' AND tt.wType = 'F' AND sctd.wMType = 'Y' THEN 
								CASE WHEN wTransferTranType = 'TO' THEN 'FYCR' ELSE 'FYCS' END
							WHEN wTransferType = 'CAPITAL' AND tt.wType = 'S' THEN 
								CASE WHEN wTransferTranType = 'TO' THEN 'SCR' ELSE 'SCS' END
							WHEN wTransferType = 'CAPITAL' AND tt.wType = 'C' THEN 
								CASE WHEN wTransferTranType = 'TO' THEN 'CCR' ELSE 'CCS' END
							WHEN wTransferType = 'CAPITAL' AND tt.wType = 'Y' THEN 
								CASE WHEN wTransferTranType = 'TO' THEN 'YCR' ELSE 'YCS' END
							WHEN wTransferType = 'CAPITAL' AND tt.wType = 'O' THEN 
								CASE WHEN wTransferTranType = 'TO' THEN 'OCR' ELSE 'OCS' END
							WHEN wTransferType = 'CAPITAL' AND tt.wType = 'G' THEN 
								CASE WHEN wTransferTranType = 'TO' THEN 'GCR' ELSE 'GCS' END
							WHEN wTransferType = 'IOUSTORE' AND tt.wType = 'Y' THEN 
								CASE WHEN wTransferTranType = 'TO' AND IOUDtl.wTranType = 'CWO' THEN 'CWR' 
									WHEN wTransferTranType = 'TO' AND IOUDtl.wTranType = 'TSO' THEN 'TSR' ELSE '' END
							ELSE '' END 
						END AS wTranType
						,tt.wCompNo, tt.wCageCodeIn, tt.wTransferTranType, CASE WHEN tt.wType = 'I' THEN '' ELSE ISNULL(tt.wChipStoreType,IOUDtl.wRollSource) END AS wSourceType, SUM(tt.wAmount) AS wAmount, tt.wFxRate, tt.wCurrCode, tt.RowID, tt.wRefNo
						FROM @TranTable tt
						LEFT JOIN #sIOUTranDtl IOUDtl ON tt.DtlID = IOUDtl.DtlID
						LEFT JOIN #sCapitalTranDtl sctd ON tt.DtlID = sctd.DtlID
						WHERE tt.wIsInternalTran = 'N' AND tt.wPrtPage = 1 AND tt.wAction = 'Y' 
						AND ((tt.wTransferTranType = 'FROM' AND tt.wTransferType IN ('CHIP','IOU','SPIOU','CAPITAL') AND tt.wType != 'I')
						OR (tt.wTransferTranType = 'TO' AND tt.wTransferType IN ('CHIP') AND tt.wType = 'I'))

						GROUP BY tt.wCompNo, tt.wCageCodeIn, tt.wTransferTranType, tt.wTransferType, tt.wType, tt.wChipStoreType, tt.wFxRate, tt.wCurrCode, IOUDtl.wRollSource, tt.RowID, tt.wRefNo, IOUDtl.wTranType, sctd.wMType
					), cteTtlFmAmt AS (
						SELECT fm.wCurrCode, fm.wSourceType, SUM(fm.wAmount) AS wAmount 
						FROM cteFmRecord fm
						GROUP BY fm.wCurrCode, fm.wSourceType
					), cteMissToAmt AS (
						SELECT 
						RowID = -1
						,wCompNo = tor.wCompNo
						,wCageCodeIn = tor.wCageCodeIn
						,wCurDateTime = @sCurDateTime
						,wAgentCodeIn = @sAgentCodeIn
						,wBatchGuid = @sMTBBatchGuid
						,wGuid = @pGUID
						,wRefRid = tor.RowID
						,wRefNo = tor.wRefNo
						,wType = tor.wType
						,wTranType = tor.wTranType
						,wCurrCode = tor.wCurrCode
						,wRatio = @sMTBRatio
						,wAmount = tor.wAmount - fmr.wAmount  
						,wTotSetAmt = 0
						,wSourceType = tor.wSourceType
						,wStatus = 'O'
						,wRemark = ''
						,wCurrCode_Org = tor.wCurrCode
						,wFxRate = 1
						,wCompNo_Org = tor.wCompNo
						,wCageCodeIn_Org = tor.wCageCodeIn
						,wAgentCodeIn_Org = @sAgentCodeIn
						,wAmount_Org = tor.wAmount - fmr.wAmount 
						,RecordStage = 'I'
						FROM cteToRecord tor
						INNER JOIN cteTtlFmAmt fmr
						ON tor.wCurrCode = fmr.wCurrCode
						AND tor.wSourceType = fmr.wSourceType
						AND tor.wAmount != fmr.wAmount

					),ctexml (xmlstr) AS (
						select  (SELECT * FROM (SELECT 
						RowID = -1
						,wCompNo = tor.wCompNo
						,wCageCodeIn = tor.wCageCodeIn
						,wCurDateTime = @sCurDateTime
						,wAgentCodeIn = @sAgentCodeIn
						,wBatchGuid = @sMTBBatchGuid
						,wGuid = @pGUID
						,wRefRid = tor.RowID
						,wRefNo = tor.wRefNo
						,wType = tor.wType
						,wTranType = tor.wTranType
						,wCurrCode = tor.wCurrCode
						,wRatio = @sMTBRatio
						,wAmount = ISNULL(fmr.wAmount,tor.wAmount)  
						,wTotSetAmt = 0
						,wSourceType = tor.wSourceType
						,wStatus = 'O'
						,wRemark = ''
						,wCurrCode_Org = ISNULL(fmr.wCurrCode,tor.wCurrCode)
						,wFxRate = CASE WHEN tor.wCurrCode = ISNULL(fmr.wCurrCode,tor.wCurrCode) THEN 1 ELSE ISNULL(fmr.wFxRate,tor.wFxRate) END 
						,wCompNo_Org = ISNULL(fmr.wCompNo,tor.wCompNo)
						,wCageCodeIn_Org = ISNULL(fmr.wCageCodeIn,tor.wCageCodeIn)
						,wAgentCodeIn_Org = @sAgentCodeIn
						,wAmount_Org = ISNULL(fmr.wFmAmount,tor.wAmount) 
						,RecordStage = 'I'
						FROM cteToRecord tor
						LEFT JOIN cteFmRecord fmr
						ON fmr.wSourceType = tor.wSourceType

						UNION ALL
            
						SELECT
						ma.RowID,
						ma.wCompNo,
						ma.wCageCodeIn,
						ma.wCurDateTime,
						ma.wAgentCodeIn,
						ma.wBatchGuid,
						ma.wGuid,
						ma.wRefRid,
						ma.wRefNo,
						ma.wType,
						ma.wTranType,
						ma.wCurrCode,
						ma.wRatio,
						ma.wAmount,
						ma.wTotSetAmt,
						ma.wSourceType,
						ma.wStatus ,
						ma.wRemark,
						ma.wCurrCode_Org,
						ma.wFxRate,
						ma.wCompNo_Org,
						ma.wCageCodeIn_Org,
						ma.wAgentCodeIn_Org,
						ma.wAmount_Org,
						ma.RecordStage FROM cteMissToAmt ma
						
						) AS a

						FOR XML RAW('Record'), TYPE)
						FOR XML PATH('DataSet') 
					)
				
					SELECT @sXMLStr_FundInDtl = ctexml.xmlstr FROM ctexml
					EXEC spa.SetChipTranMTBFundInSource @pXML = @sXMLStr_FundInDtl,                 -- xml
					                                    @pMainCompNo = @pMainCompNo,             -- int
					                                    @pNonceToken = '',            -- varchar(64)
					                                    @pErrCode = @pErrCode OUTPUT, -- int
					                                    @pErrMsg = @pErrMsg OUTPUT,   -- nvarchar(200)
					                                    @pRtnTable = 'N'               -- char(1)
					
					IF @pErrCode > 0 BEGIN
						RAISERROR ('UPDATE ChipTranMTBFundInSource ERROR', 16, 1);
					END	


					EXEC [SUNERP].[spa].[SetProcessMTBWalletFundInComplete] @pUUID = @sMTBBatchGuid,
																@pUUID_CHIPB = @pGUID,
																@pUpdBy = @sUpdBy,
																@pMainCompNo = @pMainCompNo,             -- int
																@pTestMode = 0,               -- int
																@pNonceToken = '',            -- varchar(64)
																@pErrCode = @pErrCode OUTPUT, -- int
																@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

					IF @pErrCode > 0 BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END	

				END
						
				/****************************************************************************/ 
				--Rolling Centre
				--Chip B | Chip I | IOU
				--@sRollingBatchGuid	
				
				IF (ISNULL(@sRollingBatchGuid,'') != '')
				BEGIN

					DECLARE @sRollingChipCode VARCHAR(10),
					@sRollingCurrCode VARCHAR(3),
					@sRollingRateType CHAR(1),
					@sRollingIsSkipNation CHAR(1),
					@sRollingSettleCurrCode VARCHAR(3),
					@sRollingMthRate NUMERIC(12,6),
					@sRollingRemark NVARCHAR(200)
					
					
					SELECT  @sRollingChipCode = ISNULL(wChipCode,''), 
					@sRollingCurrCode = ISNULL(wCurrCode,''), 
					@sRollingRateType = ISNULL(wRateType,''), 
					@sRollingIsSkipNation = ISNULL(wIsSkipNation,''), 
					@sRollingSettleCurrCode = ISNULL(wSettleCurrCode,''), 
					@sRollingMthRate = ISNULL(wMthRate,1),
					@sRollingRemark = ISNULL(wRemark,'')
					FROM #sRollingDtl


					--ChipTran
					--IOUTran
					;WITH cteFmRecord AS (
						SELECT tt.wCompNo, tt.wCageCodeIn, tt.wTransferTranType, tt.wChipStoreType AS wSourceType,SUM(itt.wAmount) AS wFmAmount, SUM(itt.wToAmount) AS wAmount, tt.wFxRate, tt.wCurrCode, tt.wPairNum
						FROM  @TranTable tt
						INNER JOIN #InternalTranTable itt
						ON tt.id_num = itt.id_num
						WHERE (tt.wCageCodeIn <> @pCageCodeIn OR itt.wFmCurrCode != itt.wToCurrCode) AND tt.wAction = 'Y'
						AND (tt.wTransferTranType = 'FROM' AND tt.wTransferType IN ('CHIP','CAPITAL') AND tt.wType != 'I')
						GROUP BY tt.wCompNo, tt.wCageCodeIn, tt.wTransferTranType, tt.wChipStoreType, tt.wFxRate, tt.wCurrCode, tt.wPairNum
					), cteToRecord AS (
						SELECT CASE WHEN tt.wTransferType = 'IOU' THEN 'EIOU' 
							WHEN tt.wTransferType = 'SPIOU' THEN 'ESPIOU'
							WHEN tt.wTransferType = 'CHIP' AND tt.wType = 'B' THEN 'ECHIP_B'
							WHEN tt.wTransferType = 'CHIP' AND tt.wType = 'I' THEN 'ECHIP_I'
							END AS wType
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
							WHEN wTransferType = 'CAPITAL' AND tt.wType = 'G' THEN 
								CASE WHEN wTransferTranType = 'FROM' THEN 'GCR' ELSE 'GCS' END
							WHEN wTransferType = 'IOUSTORE' AND tt.wType = 'Y' THEN 
								CASE WHEN wTransferTranType = 'FROM' AND IOUDtl.wTranType = 'CWO' THEN 'CWR' 
									WHEN wTransferTranType = 'FROM' AND IOUDtl.wTranType = 'TSO' THEN 'TSR' ELSE '' END
							ELSE '' END 
						END AS wTranType
						,tt.wCompNo, tt.wCageCodeIn, tt.wTransferTranType, CASE WHEN tt.wType = 'I' THEN '' ELSE ISNULL(tt.wChipStoreType,IOUDtl.wRollSource) END AS wSourceType, SUM(tt.wAmount) AS wAmount, tt.wFxRate, tt.wCurrCode, tt.RowID, tt.wRefNo
						FROM @TranTable tt
						LEFT JOIN #sIOUTranDtl IOUDtl ON tt.DtlID = IOUDtl.DtlID
						LEFT JOIN #sCapitalTranDtl sctd ON tt.DtlID = sctd.DtlID
						WHERE tt.wIsInternalTran = 'N' AND tt.wCageCodeIn = @pCageCodeIn AND tt.wPrtPage = 1 AND tt.wAction = 'Y' 
						AND ((tt.wTransferTranType = 'FROM' AND tt.wTransferType IN ('CHIP','IOU','SPIOU','CAPITAL') AND tt.wType != 'I')
						OR (tt.wTransferTranType = 'TO' AND tt.wTransferType IN ('CHIP') AND tt.wType = 'I'))

						GROUP BY tt.wCompNo, tt.wCageCodeIn, tt.wTransferTranType, tt.wTransferType, tt.wType, tt.wChipStoreType, tt.wFxRate, tt.wCurrCode, IOUDtl.wRollSource, tt.RowID, tt.wRefNo, IOUDtl.wTranType, sctd.wMType
					), cteTtlFmAmt AS (
						SELECT fm.wCurrCode, fm.wSourceType, SUM(fm.wAmount) AS wAmount 
						FROM cteFmRecord fm
						GROUP BY fm.wCurrCode, fm.wSourceType
					), cteMissToAmt AS (
						SELECT 
						RowID = -1
						,wCompNo = tor.wCompNo
						,wCageCodeIn = tor.wCageCodeIn
						,wCurDateTime = @sCurDateTime
						,wBatchGuid = @sRollingBatchGuid
						,wGuid = @pGUID
						,wRefRid = tor.RowID
						,wRefNo = tor.wRefNo
						,wType = tor.wType
						,wTranType = tor.wTranType
						,wCurrCode = tor.wCurrCode
						,wAmount = tor.wAmount - fmr.wAmount  
						,wTotSetAmt = 0
						,wSourceType = tor.wSourceType
						,wStatus = 'O'
						,wRemark = ''
						,wCurrCode_Org = tor.wCurrCode
						,wFxRate = 1
						,wCompNo_Org = tor.wCompNo
						,wCageCodeIn_Org = tor.wCageCodeIn
						,wAgentCodeIn_Org = @sAgentCodeIn
						,wAmount_Org = tor.wAmount - fmr.wAmount 
						,RecordStage = 'I'
						FROM cteToRecord tor
						INNER JOIN cteTtlFmAmt fmr
						ON tor.wCurrCode = fmr.wCurrCode
						AND tor.wSourceType = fmr.wSourceType
						AND tor.wAmount != fmr.wAmount

					),ctexml (xmlstr) AS (
						select  (SELECT * FROM (SELECT 
						RowID = -1
						,wCompNo = tor.wCompNo
						,wCageCodeIn = tor.wCageCodeIn
						,wCurDateTime = @sCurDateTime
						,wBatchGuid = @sRollingBatchGuid
						,wGuid = @pGUID
						,wRefRid = tor.RowID
						,wRefNo = tor.wRefNo
						,wType = tor.wType
						,wTranType = tor.wTranType
						,wCurrCode = tor.wCurrCode
						,wAmount = ISNULL(fmr.wAmount,tor.wAmount)  
						,wTotSetAmt = 0
						,wSourceType = tor.wSourceType
						,wStatus = CASE WHEN @sRollingCentrePlayType = 'P' THEN 'C' ELSE 'O' END 
						,wRemark = ''
						,wCurrCode_Org = ISNULL(fmr.wCurrCode,tor.wCurrCode)
						,wFxRate = CASE WHEN tor.wCurrCode = ISNULL(fmr.wCurrCode,tor.wCurrCode) THEN 1 ELSE ISNULL(fmr.wFxRate,tor.wFxRate) END 
						,wCompNo_Org = ISNULL(fmr.wCompNo,tor.wCompNo)
						,wCageCodeIn_Org = ISNULL(fmr.wCageCodeIn,tor.wCageCodeIn)
						,wAgentCodeIn_Org = @sAgentCodeIn
						,wAmount_Org = ISNULL(fmr.wFmAmount,tor.wAmount) 
						,wRollingXML = ''
						,wTransferXML = ''
						,RecordStage = 'I'
						FROM cteToRecord tor
						LEFT JOIN cteFmRecord fmr
						ON fmr.wSourceType = tor.wSourceType

						UNION ALL
            
						SELECT
						ma.RowID,
						ma.wCompNo,
						ma.wCageCodeIn,
						ma.wCurDateTime,
						ma.wBatchGuid,
						ma.wGuid,
						ma.wRefRid,
						ma.wRefNo,
						ma.wType,
						ma.wTranType,
						ma.wCurrCode,
						ma.wAmount,
						ma.wTotSetAmt,
						ma.wSourceType,
						CASE WHEN @sRollingCentrePlayType = 'P' THEN 'C' ELSE ma.wStatus END AS wStatus ,
						ma.wRemark,
						ma.wCurrCode_Org,
						ma.wFxRate,
						ma.wCompNo_Org,
						ma.wCageCodeIn_Org,
						ma.wAgentCodeIn_Org,
						ma.wAmount_Org,
						wRollingXML = '',
						wTransferXML = '',
						ma.RecordStage FROM cteMissToAmt ma
						
						UNION ALL
                        
						SELECT TOP 1
						RowID = -1
						,wCompNo = @pCompNo
						,wCageCodeIn = @pCageCodeIn
						,wCurDateTime = @sCurDateTime
						,wBatchGuid = @sRollingBatchGuid
						,wGuid = @pGUID
						,wRefRid = @sRequestRID
						,wRefNo = ''
						,wType = 'PITREQUEST'
						,wTranType = ''
						,wCurrCode = ''
						,wAmount = 0
						,wTotSetAmt = 0
						,wSourceType = ''
						,wStatus = 'C'
						,wRemark = ''
						,wCurrCode_Org = ''
						,wFxRate = 0
						,wCompNo_Org = 0
						,wCageCodeIn_Org = ''
						,wAgentCodeIn_Org = @sAgentCodeIn
						,wAmount_Org = 0
						,wRollingXML = ''
						,wTransferXML = ''
						,RecordStage = 'I'
						FROM SUNERP.dbo.PitTranRequest ptr
						LEFT JOIN dbo.eRollingCentreDtl AS ercd ON ercd.wRefRid = @sRequestRID AND ercd.wType = 'PITREQUEST'
						WHERE ptr.RowID = @sRequestRID AND @sRequestRID <> 0 AND ercd.RowID IS NULL AND @pTryRun = 'N'
						
						) AS a

						FOR XML RAW('Record'), TYPE)
						FOR XML PATH('DataSet') 
					)
				

					SELECT @sXMLStr_RollingCentreDtl = ctexml.xmlstr FROM ctexml
					EXEC spa.SetProcessRollingCentre @pRollingCentreDtlXML = @sXMLStr_RollingCentreDtl, -- xml
					@pRollingCentreRatioXML = NULL,
					@pBatchGuid = @sRollingBatchGuid, 
					@pSystage = 0, 
					@pStatus = 'O', 
					@pAgentCodeIn = @sRollingAgent, 
					@pChipCode = @sRollingChipCode, 
					@pCurrCode = @sRollingCurrCode, 
					@pRateType = @sRollingRateType, 
					@pIsSkipNation = @sRollingIsSkipNation, 
					@pSettleCurrCode = @sRollingSettleCurrCode,
					@pCompNo = @pCompNo,
					@pMainCompNo = @pMainCompNo, 
					@pUpdBy=@sUpdBy,
					@pUpdDt=@sUpdDt,
					@pNonceToken = '', 
					@pRefNo = @sRollingCentreRefNo,
					@pPlayType = @sRollingCentrePlayType,
					@pFxRate = @sRollingMthRate,
					@pRemark = @sRollingRemark,
					@pCustomerRid=@sAgentCustRid,
					@pDepositor=@sCustomer,
					@pIDNo=@sCustIDNo,
					@pIsOneToOneProgram = @sIsOneToOneProgram,
					@pIsHiddenPlay = @sIsHiddenPlay,
					@pErrCode = @pErrCode output,
					@pErrMsg = @pErrMsg OUTPUT
			
					IF @pErrCode > 0 BEGIN
						RAISERROR ('UPDATE Rolling Centre ERROR', 16, 1);
					END	
			
				END				

				/****************************************************************************/ 
				--Capital F Source
				--Capital F + TO = GEN SOURCE
				DECLARE @sXMLStr_CapitalFSource NVARCHAR(MAX)

				IF	EXISTS(
					SELECT 1 FROM @TranTable tt
					WHERE tt.wTransferType = 'CAPITAL' AND tt.wType = 'F' AND tt.wTransferTranType = 'TO'
				)
				BEGIN

					SELECT * 
					INTO #sCapitalSource
					FROM dbo.eCapitalTranFreezeSource ectfs WHERE 1 = 0

					SELECT ROW_NUMBER() OVER (ORDER BY tt.wChipStoreType) AS RunID,
					 tt.wCompNo, tt.wCageCodeIn, tt.wTransferType, tt.wTransferTranType, tt.wChipStoreType AS wSourceType,SUM(itt.wAmount) AS wFmAmount, SUM(itt.wToAmount) AS wAmount, tt.wFxRate, tt.wCurrCode, tt.wPairNum
					INTO #sCapitalSourceFm
					FROM  @TranTable tt
					INNER JOIN #InternalTranTable itt
					ON tt.id_num = itt.id_num
					WHERE (tt.wCageCodeIn <> @pCageCodeIn OR itt.wFmCurrCode != itt.wToCurrCode) AND tt.wAction = 'Y'
					AND (tt.wTransferTranType = 'FROM' AND tt.wTransferType IN ('CHIP','CAPITAL') AND tt.wType != 'I')
					GROUP BY tt.wCompNo, tt.wCageCodeIn, tt.wTransferType, tt.wTransferTranType, tt.wChipStoreType, tt.wFxRate, tt.wCurrCode, tt.wPairNum
					
					SELECT ROW_NUMBER() OVER (ORDER BY tt.wTranSeq) AS RunID, 
					tt.wCompNo, tt.wCageCodeIn, tt.wTransferTranType, CASE WHEN tt.wType = 'I' THEN '' ELSE ISNULL(tt.wChipStoreType,IOUDtl.wRollSource) END AS wSourceType, SUM(tt.wAmount) AS wAmount, tt.wFxRate, tt.wCurrCode, tt.RowID, tt.wRefNo, 0 AS wTotSettleAmt 
					INTO #sCapitalSourceTo
					FROM @TranTable tt  
					LEFT JOIN #sIOUTranDtl IOUDtl ON tt.DtlID = IOUDtl.DtlID
					LEFT JOIN #sCapitalTranDtl sctd ON tt.DtlID = sctd.DtlID
					WHERE tt.wTransferType = 'CAPITAL' AND tt.wType = 'F' AND tt.wTransferTranType = 'TO'
					GROUP BY tt.wTranSeq,tt.wCompNo, tt.wCageCodeIn, tt.wTransferTranType, tt.wTransferType, tt.wType, tt.wChipStoreType, tt.wFxRate, tt.wCurrCode, IOUDtl.wRollSource, tt.RowID, tt.wRefNo, IOUDtl.wTranType, sctd.wMType
					
					--From Cash
					IF (SELECT COUNT(*) FROM @TranTable WHERE wTransferTranType = 'FROM' AND wTransferType = 'CASH' ) = 1
					BEGIN
						INSERT INTO #sCapitalSourceFm
						SELECT RunID = (SELECT COUNT(*) FROM #sCapitalSourceFm) + 1,
                               wCompNo = tt.wCompNo,
                               wCageCodeIn = tt.wCageCodeIn,
                               wTransferType = tt.wTransferType,
                               wTransferTranType = tt.wTransferTranType,
                               wSourceType = 'CASH',
                               wFmAmount = tt.wAmount,
                               wAmount = tt.wAmount,
                               wFxRate = 1,
                               wCurrCode = tt.wCurrCode,
                               wPairNum = 0
						FROM @TranTable tt
						WHERE wTransferTranType = 'FROM' AND wTransferType = 'CASH'
					END

					--SELECT * FROM #sCapitalSourceFm
					--SELECT * FROM #sCapitalSourceTo

					IF (SELECT ISNULL(SUM(wAmount),0) FROM #sCapitalSourceFm) <> (SELECT SUM(wAmount) FROM #sCapitalSourceTo)
					BEGIN

						DECLARE @sCapitalCurrCode VARCHAR(3)
						SELECT TOP 1 @sCapitalCurrCode = wCurrCode FROM @TranTable WHERE wTransferType = 'CAPITAL' AND wTransferTranType = 'TO'

						;WITH cteFmLocal AS (
							SELECT tt.wTransferType, tt.wTransferTranType, tt.wChipStoreType, SUM(tt.wAmount) AS wAmount
							FROM @TranTable tt 
							WHERE tt.wIsInternalTran = 'N' AND  wAction = 'Y' AND tt.wCageCodeIn = @pCageCodeIn AND tt.wCurrCode = @sCapitalCurrCode AND tt.wTransferTranType = 'FROM'
							GROUP BY tt.wTransferType, tt.wTransferTranType, tt.wChipStoreType
						), cteGrpSourceFm AS (
								SELECT wSourceType, SUM(wAmount) AS wAmount FROM #sCapitalSourceFm GROUP BY wSourceType
						)

						INSERT INTO #sCapitalSourceFm
						SELECT RunID = (SELECT COUNT(*) FROM #sCapitalSourceFm) + ROW_NUMBER() OVER (ORDER BY fl.wChipStoreType),
                               wCompNo = @pCompNo,
                               wCageCodeIn = @pCageCodeIn,
                               fl.wTransferType,
                               fl.wTransferTranType,
                               wSourceType = fl.wChipStoreType,
                               wFmAmount = fl.wAmount - ISNULL(fm.wAmount,0),
                               wAmount = fl.wAmount - ISNULL(fm.wAmount,0),
                               wFxRate = 1,
                               wCurrCode = @sCapitalCurrCode,
                               wPairNum = 0
						FROM cteFmLocal fl
						INNER JOIN cteGrpSourceFm fm
						ON fl.wChipStoreType = fm.wSourceType
						AND fl.wAmount <> ISNULL(fm.wAmount,0)

						IF (SELECT ISNULL(SUM(wAmount),0) FROM #sCapitalSourceFm) <> (SELECT SUM(wAmount) FROM #sCapitalSourceTo)
						BEGIN
							
							;WITH cteFmLocal AS (
								SELECT tt.wTransferType, tt.wTransferTranType, tt.wChipStoreType, SUM(tt.wAmount) AS wAmount
								FROM @TranTable tt 
								WHERE tt.wIsInternalTran = 'N' AND  wAction = 'Y' AND tt.wCageCodeIn = @pCageCodeIn AND tt.wCurrCode = @sCapitalCurrCode AND tt.wTransferTranType = 'FROM'
								GROUP BY tt.wTransferType, tt.wTransferTranType, tt.wChipStoreType
							), cteGrpSourceFm AS (
								SELECT wSourceType, SUM(wAmount) AS wAmount FROM #sCapitalSourceFm GROUP BY wSourceType
							)

							INSERT INTO #sCapitalSourceFm
							SELECT RunID = (SELECT COUNT(*) FROM #sCapitalSourceFm) + ROW_NUMBER() OVER (ORDER BY fl.wChipStoreType),
								   wCompNo = @pCompNo,
								   wCageCodeIn = @pCageCodeIn,
								   fl.wTransferType,
								   fl.wTransferTranType,
								   wSourceType = fl.wChipStoreType,
								   wFmAmount = fl.wAmount - ISNULL(fm.wAmount,0),
								   wAmount = fl.wAmount - ISNULL(fm.wAmount,0),
								   wFxRate = 1,
								   wCurrCode = @sCapitalCurrCode,
								   wPairNum = 0
							FROM cteFmLocal fl
							LEFT JOIN cteGrpSourceFm fm
							ON fl.wChipStoreType = fm.wSourceType
							WHERE fl.wAmount <> ISNULL(fm.wAmount,0)

						END 
						
					END 	


					DECLARE @sCapitalSourceIdx INT , @sCapitalSourceCnt INT 
					SELECT @sCapitalSourceIdx = 1 , @sCapitalSourceCnt = COUNT(1) FROM #sCapitalSourceFm
					WHILE (@sCapitalSourceIdx <= @sCapitalSourceCnt)
					BEGIN
						
						DECLARE @sCapitalSourceAmount NUMERIC(18,4) = 0, @sCapitalSourceAmount_settle NUMERIC(18,4) = 0
						SELECT @sCapitalSourceAmount = wAmount FROM #sCapitalSourceFm WHERE RunID = @sCapitalSourceIdx

						DECLARE @sCapitalSourceIdx2 INT , @sCapitalSourceCnt2 INT 
						SELECT @sCapitalSourceIdx2 = 1 , @sCapitalSourceCnt2 = COUNT(1) FROM #sCapitalSourceTo

						WHILE (@sCapitalSourceIdx2 <= @sCapitalSourceCnt2)
						BEGIN
							SELECT @sCapitalSourceAmount_settle = wAmount - wTotSettleAmt FROM #sCapitalSourceTo WHERE RunID = @sCapitalSourceIdx2
							IF @sCapitalSourceAmount > 0 AND @sCapitalSourceAmount_settle > 0
							BEGIN
								
								IF	@sCapitalSourceAmount < @sCapitalSourceAmount_settle
								BEGIN
									SET @sCapitalSourceAmount_settle = @sCapitalSourceAmount
								END

								;WITH cteFm AS (
									SELECT * FROM #sCapitalSourceFm WHERE RunID = @sCapitalSourceIdx
								), cteTo AS (
									SELECT * FROM #sCapitalSourceTo WHERE RunID = @sCapitalSourceIdx2
								)

								INSERT INTO #sCapitalSource
								(
								    RowID,
								    wCompNo,
								    wCageCodeIn,
								    wCurDateTime,
								    wBatchGuid,
								    wGuid,
								    wRefRid,
								    wRefNo,
								    wType,
								    wTranType,
								    wCurrCode,
								    wAmount,
								    wTotSetAmt,
								    wSourceType,
								    wStatus,
								    wRemark,
								    wCurrCode_Org,
								    wFxRate,
								    wCompNo_Org,
								    wCageCodeIn_Org,
								    wAgentCodeIn_Org,
								    wAmount_Org,
								    wSettleRid,
								    wTotSetAmt_Org,
								    wRollingXML,
								    wTransferXML
								)
								SELECT  
								RowID = -1
								,wCompNo = tor.wCompNo
								,wCageCodeIn = tor.wCageCodeIn
								,wCurDateTime = @sCurDateTime
								,wBatchGuid = @pGUID
								,wGuid = @pGUID
								,wRefRid = tor.RowID
								,wRefNo = tor.wRefNo
								,wType = CASE WHEN fmr.wTransferType = 'CHIP' THEN 'ECHIP_B' ELSE 'CASH' END 
								,wTranType = 'CS'
								,wCurrCode = tor.wCurrCode
								,wAmount = @sCapitalSourceAmount_settle  
								,wTotSetAmt = 0
								,wSourceType = fmr.wSourceType
								,wStatus = 'O'
								,wRemark = ''
								,wCurrCode_Org = ISNULL(fmr.wCurrCode,tor.wCurrCode)
								,wFxRate = CASE WHEN tor.wCurrCode = ISNULL(fmr.wCurrCode,tor.wCurrCode) THEN 1 ELSE ISNULL(fmr.wFxRate,tor.wFxRate) END 
								,wCompNo_Org = ISNULL(fmr.wCompNo,tor.wCompNo)
								,wCageCodeIn_Org = ISNULL(fmr.wCageCodeIn,tor.wCageCodeIn)
								,wAgentCodeIn_Org = @sAgentCodeIn
								,wAmount_Org = ROUND(@sCapitalSourceAmount_settle / CASE WHEN tor.wCurrCode = ISNULL(fmr.wCurrCode,tor.wCurrCode) THEN 1 ELSE ISNULL(fmr.wFxRate,tor.wFxRate) END,0)
								,wSettleRid = NULL
								,wTotSetAmt_Org = 0
								,wRollingXML = ''
								,wTransferXML = ''
								FROM cteFm fmr
								INNER JOIN cteTo tor
								ON 1=1


								UPDATE st SET st.wTotSettleAmt = st.wTotSettleAmt + @sCapitalSourceAmount_settle FROM #sCapitalSourceTo st WHERE RunID = @sCapitalSourceIdx2
								SET @sCapitalSourceAmount = @sCapitalSourceAmount - @sCapitalSourceAmount_settle
							END

							SET @sCapitalSourceIdx2 = @sCapitalSourceIdx2 + 1
						END

						SET @sCapitalSourceIdx = @sCapitalSourceIdx + 1
					END

					--SELECT * FROM #sCapitalSource

					--Check SUM
					;WITH cteFm AS (
						SELECT * FROM #sCapitalSourceFm scsf
					), cteTo AS (
						SELECT wSourceType AS wSourceType_Org, wCompNo_Org, wCageCodeIn_Org, wCurrCode_Org , SUM(wAmount_Org) AS wAmount_Org FROM #sCapitalSource
						GROUP BY wSourceType, wCompNo_Org, wCageCodeIn_Org, wCurrCode_Org
					),cteChecking AS (
						SELECT * 
						, fmr.wFmAmount - ISNULL(tor.wAmount_Org,0) AS wDiffAmt
						FROM cteFm fmr
						LEFT JOIN cteTo tor
						ON fmr.wCompNo = tor.wCompNo_Org
						AND fmr.wCageCodeIn = tor.wCageCodeIn_Org
						AND fmr.wSourceType = tor.wSourceType_Org
						AND fmr.wCurrCode = tor.wCurrCode_Org
						
					)

					SELECT * INTO #sCapitalSourceChecking FROM cteChecking

					IF (SELECT COUNT(1) FROM #sCapitalSourceChecking cc WHERE cc.wDiffAmt != 0)> 0
					BEGIN
						RAISERROR ('UPDATE Capital F Source ERROR - DiffAmt', 16, 1);
					END

					IF (SELECT ISNULL(SUM(wAmount),0) FROM #sCapitalSourceFm) <> (SELECT SUM(wAmount) FROM #sCapitalSourceTo)
					BEGIN
						RAISERROR ('UPDATE Capital F Source ERROR - DiffAmt', 16, 1);
					END

					;WITH ctexml (xmlstr) AS (
						select  (SELECT * FROM (SELECT 
						RowID,
                        wCompNo,
                        wCageCodeIn,
                        wCurDateTime,
                        wBatchGuid,
                        wGuid,
                        wRefRid,
                        wRefNo,
                        wType,
                        wTranType,
                        wCurrCode,
                        wAmount,
                        wTotSetAmt,
                        wSourceType,
                        wStatus,
                        wRemark,
                        wCurrCode_Org,
                        wFxRate,
                        wCompNo_Org,
                        wCageCodeIn_Org,
                        wAgentCodeIn_Org,
                        wAmount_Org,
                        wSettleRid,
                        wTotSetAmt_Org,
                        wRollingXML,
                        wTransferXML
						,RecordStage = 'I'
						FROM #sCapitalSource

						) AS a

						FOR XML RAW('Record'), TYPE)
						FOR XML PATH('DataSet') 
					)


					SELECT @sXMLStr_CapitalFSource = ctexml.xmlstr FROM ctexml

					EXEC spa.SetCapitalTranFreezeSource @pXML = @sXMLStr_CapitalFSource,                 -- xml
					                                    @pMainCompNo = @pMainCompNo,             -- int
					                                    @pNonceToken = '',            -- varchar(64)
					                                    @pErrCode = @pErrCode OUTPUT, -- int
					                                    @pErrMsg = @pErrMsg OUTPUT,   -- nvarchar(200)
					                                    @pRtnTable = 'N'               -- char(1)
					
					IF @pErrCode > 0 BEGIN
						RAISERROR ('UPDATE Capital F Source ERROR', 16, 1);
					END	


				END

				/****************************************************************************/
				--Capital F Source
				IF (SELECT COUNT(*) FROM #sCapitalSourceFinal ) > 0
				BEGIN

					;WITH ctexml (xmlstr) AS (
						select  (SELECT * FROM (SELECT 
						RowID,
                        wCompNo,
                        wCageCodeIn,
                        wCurDateTime,
                        wBatchGuid,
                        wGuid = CASE WHEN RowID = -1 THEN @pGUID ELSE wGuid END,
                        wRefRid,
                        wRefNo,
                        wType,
                        wTranType,
                        wCurrCode,
                        wAmount,
                        wTotSetAmt,
                        wSourceType,
                        wStatus,
                        wRemark,
                        wCurrCode_Org,
                        wFxRate,
                        wCompNo_Org,
                        wCageCodeIn_Org,
                        wAgentCodeIn_Org,
                        wAmount_Org,
                        wSettleRid,
                        wTotSetAmt_Org,
                        wRollingXML,
                        wTransferXML
						,RecordStage = CASE WHEN RowID = -1 THEN 'I' ELSE 'U' END 
						FROM #sCapitalSourceFinal
						
						) AS a

						FOR XML RAW('Record'), TYPE)
						FOR XML PATH('DataSet') 
					)


					SELECT @sXMLStr_CapitalFSource = ctexml.xmlstr FROM ctexml

					EXEC spa.SetCapitalTranFreezeSource @pXML = @sXMLStr_CapitalFSource,                 -- xml
					                                    @pMainCompNo = @pMainCompNo,             -- int
					                                    @pNonceToken = '',            -- varchar(64)
					                                    @pErrCode = @pErrCode OUTPUT, -- int
					                                    @pErrMsg = @pErrMsg OUTPUT,   -- nvarchar(200)
					                                    @pRtnTable = 'N'               -- char(1)

					IF @pErrCode > 0 BEGIN
						RAISERROR ('UPDATE Capital F Source ERROR', 16, 1);
					END	

				END


				/****************************************************************************/ 
				--Program Centre

				IF EXISTS(
					SELECT 1 FROM @TranTable tt
							INNER JOIN SUNERP.dbo.ProgramCentreDtl pcd
							ON tt.wRefNo = pcd.RefNo
							AND pcd.RefTable = 'eCapitalTran'
							AND pcd.RecType = 'HOLD'
							WHERE tt.wTransferType = 'CAPITAL' AND tt.wType = 'H' AND tt.wTransferTranType = 'FROM'
				)
				BEGIN
					SELECT @sProgramCentreRID = pcd.ProgramCentreRID
					FROM @TranTable tt
							INNER JOIN SUNERP.dbo.ProgramCentreDtl pcd
							ON tt.wRefNo = pcd.RefNo
							AND pcd.RefTable = 'eCapitalTran'
							AND pcd.RecType = 'HOLD'
							WHERE tt.wTransferType = 'CAPITAL' AND tt.wType = 'H' AND tt.wTransferTranType = 'FROM'
				END

				IF (@sProgramCentreRID > 0) 
				BEGIN
					DECLARE @sProgramCentreJson NVARCHAR(max), @sProgramBaseJson NVARCHAR(max)

					SET @sProgramBaseJson = (SELECT '0' AS TestMode, 
							'' AS NonceToken
						FOR JSON PATH)
	
					SET @sProgramCentreJson = (
						SELECT (
							SELECT * FROM (
								SELECT 
								   0 AS RowID,
								   @sUpdDt AS CrtTimestamp,
								   @sProgramCentreRID AS ProgramCentreRID,
								   @pGUID AS UUID,
								   'eCapitalTran' AS RefTable,
								   tt.RowID AS RefRID,
								   tt.wRefNo AS RefNo,
								   'HOLD' AS RecType,
								   '' AS TranType,
								   tt.wCurrCode AS CurrCode,
								   tt.wAmount AS Amount,
								   'A' AS RecStatus,
								   @sUpdBy AS UpdBy,
								   @sUpdDt AS UpdDT,
								   'I' AS RecordState
								FROM @TranTable tt
								WHERE tt.wTransferType = 'CAPITAL' AND tt.wType = 'H' AND tt.wTransferTranType = 'TO' 
								
								UNION ALL 
								SELECT
								   pcd.RowID AS RowID,
								   pcd.CrtTimestamp AS CrtTimestamp,
								   pcd.ProgramCentreRID AS ProgramCentreRID,
								   pcd.UUID AS UUID,
								   pcd.RefTable AS RefTable,
								   pcd.RefRID AS RefRID,
								   pcd.RefNo AS RefNo,
								   pcd.RecType AS RecType,
								   pcd.TranType AS TranType,
								   pcd.CurrCode AS CurrCode,
								   pcd.Amount  AS Amount,
								   'T' AS RecStatus,
								   @sUpdBy AS UpdBy,
								   @sUpdDt AS UpdDT,
								   'U' AS RecordState
								FROM @TranTable tt
								INNER JOIN SUNERP.dbo.ProgramCentreDtl pcd
								ON tt.wRefNo = pcd.RefNo
								AND pcd.RefTable = 'eCapitalTran'
								AND pcd.RecType = 'HOLD'
								WHERE tt.wTransferType = 'CAPITAL' AND tt.wType = 'H' AND tt.wTransferTranType = 'FROM' 
							) AS a
						FOR JSON PATH))
					
					EXEC SUNERP.spa.SetProgramCentreDtl @pBaseJson = @sProgramBaseJson,             -- nvarchar(max)
					                                    @pJson = @sProgramCentreJson,                 -- nvarchar(max)
					                                    @pMainCompNo = @pMainCompNo,             -- int
					                                    @pIsReturnRID = 'N',           -- char(1)
					                                    @pErrCode = @pErrCode OUTPUT, -- int
					                                    @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			
					IF @pErrCode > 0 BEGIN
						RAISERROR ('UPDATE Program Centre ERROR', 16, 1);
					END	
			
				END	

				/****************************************************************************/ 

				--Rolling Application
				IF (@sAppRID > 0 AND @sAppMainType != '')
				BEGIN
			
					--UPDATE aa SET aa.UpdDt = @sCurDateTime,
					--aa.RecStatus = 'M'
					--FROM SUNERP.dbo.AgentApplication aa
					--WHERE aa.RowID = @sAppRID	 

					DECLARE @pErrCodeApplication INT,
					@pErrMsgApplication NVARCHAR(1000);

					IF (SELECT COUNT(1) FROM SUNERP.dbo.AgentApplication aa	WHERE aa.RowID = @sAppRID AND aa.RecStatus = 'A') > 0
					BEGIN
						EXEC SUNERP.apiSet.SUN_SetAgentApplication 
						@pAgARowID = @sAppRID	, -- 要改, AgentApplication RowID
						@pAgARecType = 'ROLLING_APP',
						@pAgASubRecType = 'ROLLING_APP',
						@pAgAExecutedBy = @sUpdBy, -- 要改
						@pAgAAgentCodeIn = '',
						@pAgARecStatus = 'M',
						@pAgAAppliedReason = NULL,
						@pAgAExaminedReason = NULL,
						@pAgADeptRemark = N'',
						@pActionType = 'U',
						@pIsExamined = NULL,
						@pMainCompNo = @pMainCompNo, -- 要改
						@pIndividualJson = NULL,
						@pDtlJson = NULL,
						@pNeedReturnResult = NULL,
						@pTestMode = 0,
						@pErrCode = @pErrCodeApplication OUTPUT,
						@pErrMsg = @pErrMsgApplication OUTPUT

						IF @pErrCodeApplication > 0 BEGIN
							RAISERROR ('UPDATE Rolling Application ERROR', 16, 1);
						END	
					END

					UPDATE ra SET ra.TokenStatus = 
						CASE WHEN rad.MainType = ('PERIOD_ROLLING') THEN 'A'						 
						ELSE 'C' END , -- OP#42692:  加”已使用” Status ('C'), "終止"狀態拆分為：中止(賬房手動中止此Token)、已使用(賬房已用此Token完成交易)
						ra.TokenUpdDt = @sCurDateTime
					FROM SUNERP.dbo.AgentApplication aa
					INNER JOIN SUNERP.dbo.RollingApplication ra
					ON aa.AppRID = ra.RowID
					AND aa.RecType = 'ROLLING_APP'		
					INNER JOIN SUNERP.dbo.RollingApplicationDtl rad
					ON ra.RowID = rad.RefRID
					AND rad.RecStatus = 'A'
					WHERE aa.RowID = @sAppRID	
				END 

				-- InstantRebate Application
				IF (@sAppRID > 0 AND @sAppMainType_TY != '')
				BEGIN
			
					DECLARE @pErrCodeApplication_TY INT,
					@pErrMsgApplication_TY NVARCHAR(1000);

					IF (SELECT COUNT(1) FROM SUNERP.dbo.AgentApplication aa	WHERE aa.RowID = @sAppRID AND aa.RecStatus = 'A') > 0
					BEGIN
						EXEC SUNERP.apiSet.SUN_SetAgentApplication 
						@pAgARowID = @sAppRID	, -- 要改, AgentApplication RowID
						@pAgARecType = 'INSREBATE_APP',
						@pAgASubRecType = 'INSREBATE_APP',
						@pAgAExecutedBy = @sUpdBy, -- 要改
						@pAgAAgentCodeIn = '',
						@pAgARecStatus = 'M',
						@pAgAAppliedReason = NULL,
						@pAgAExaminedReason = NULL,
						@pAgADeptRemark = N'',
						@pActionType = 'U',
						@pIsExamined = NULL,
						@pMainCompNo = @pMainCompNo, -- 要改
						@pIndividualJson = NULL,
						@pDtlJson = NULL,
						@pNeedReturnResult = NULL,
						@pTestMode = 0,
						@pErrCode = @pErrCodeApplication_TY OUTPUT,
						@pErrMsg = @pErrMsgApplication_TY OUTPUT

						IF @pErrCodeApplication_TY > 0 BEGIN
							RAISERROR ('UPDATE InstantRebate Application ERROR', 16, 1);
						END	
					END

					--UPDATE ra SET ra.TokenStatus = 'T' ,
					--	ra.TokenUpdDt = @sCurDateTime
					--FROM SUNERP.dbo.AgentApplication aa
					--INNER JOIN SUNERP.dbo.InstantRebateApplication ra
					--ON aa.AppRID = ra.RowID
					--AND aa.RecType = 'INSREBATE_APP'		
					--INNER JOIN SUNERP.dbo.InstantRebateApplicationDtl rad
					--ON ra.RowID = rad.RefRID
					--AND rad.RecStatus = 'A'
					--WHERE aa.RowID = @sAppRID	
				END 

				/****************************************************************************/ 
				 --SUNERP PitTranRequest
				--IF (@sRequestRID != 0 AND @pTryRun = 'N') 
				--BEGIN
				--	DECLARE @sReqXML	XML
            
				--	SET @sReqXML = ''
				--	SELECT @sReqXML = (
				--		SELECT 
				--			ptr.RowID,
				--			ptr.CompNo,
				--			ptr.CageCodeIn,
				--			ptr.TicketNumber,
				--			ptr.CrtTimestamp,
				--			ptr.AgentCodeIn,
				--			ptr.CustType,
				--			ptr.CustReferRID,
				--			ptr.CustName,
				--			ptr.CustTel,
				--			ptr.TranType,
				--			'C' AS RecStatus,
				--			ptr.RequestRemark,
				--			ptr.ResponseRemark,
				--			ptr.UUID,
				--			@pGUID AS SettleUUID,
				--			ptr.IsIVR,
				--			ptr.IVRPwd,
				--			ptr.SeqNo,
				--			ptr.FollowBy,
				--			ptr.UpdBy,
				--			ptr.UpdDT,
				--			'U' AS RecordState
				--		FROM SUNERP.dbo.PitTranRequest ptr
				--		WHERE ptr.RowID = @sRequestRID
				--		FOR XML RAW('Record'),
				--		ROOT('DataSet')
				--		);

			
				--	EXEC SUNERP.spa.SetPitTranRequest @sReqXML, @pCompNo, 0, 'N', NULL, @pErrCode OUTPUT, @pErrMsg OUTPUT
	 
				--	IF @pErrCode > 0 BEGIN
				--		SET @pErrCode = 1;
				--		RAISERROR (@pErrMsg, 16, 1);
				--	END			
				--END

				/****************************************************************************/
				--Update PitRequest 
				IF (ISNULL(@sRequestRID,0)<>0 AND @sFuncCd='FINANCIAL_CENTRE')
				BEGIN
					DECLARE @sPitRequestDtlXML XML
                    DECLARE @sUUID VARCHAR(30) = (SELECT ptr.UUID FROM SUNERP.dbo.PitTranRequest AS ptr WHERE ptr.RowID = @sRequestRID)
					DECLARE @sTranType VARCHAR(20) = (SELECT ptr.TranType FROM SUNERP.dbo.PitTranRequest AS ptr WHERE ptr.RowID = @sRequestRID)
					DECLARE @sCurrCode VARCHAR(3) = (SELECT TOP(1)ptrd.CurrCode FROM SUNERP.dbo.PitTranRequest AS ptr 
					                                               INNER JOIN sunerp.dbo.PitTranRequestDtl AS ptrd
																   ON ptr.RowID = ptrd.PitTranRequestRID
																   WHERE ptr.RowID = @sRequestRID)
					
					SET @sPitRequestDtlXML = ''
					SELECT @sPitRequestDtlXML = (
						SELECT 
							--TOP 1
							0 AS RowID,
							ptr.RowID AS PitTranRequestRID,
							'' AS ShowType,
							'' AS RollTranNo,
							'TRANSFER' AS RollType,
							@pGUID AS ReferNo,
							'' AS CurrCode,
							0 AS Amt,
							'' AS ToAgentCodeIn,
							'' AS SettleUUID,
							@sUpdBy AS UpdBy,
							dbo.fnUTC8Now() AS UpdDT,
							'I' AS RecordState 
						FROM SUNERP.dbo.PitTranRequest ptr
						INNER JOIN sunerp.dbo.PitTranRequestDtl ptrd
							ON ptrd.PitTranRequestRID = ptr.RowID
						WHERE 
							ptr.RowID = @sRequestRID OR (@sTranType = 'TRANSFER' AND ptr.UUID = @sUUID AND ptr.RowID <>@sRequestRID AND ptr.TranType = 'TRANSFER' AND ptrd.CurrCode = @sCurrCode)
						FOR XML RAW('Record'),
						ROOT('DataSet'));

					EXEC SUNERP.spa.SetPitTranRequestDtl @pXML = @sPitRequestDtlXML,                 -- xml
												  @pMainCompNo = @pMainCompNo,             -- int
												  @pTestMode = 0,               -- int
												  @pIsReturnRID = 'N',           -- char(1)
												  @pNonceToken = NULL,            -- varchar(64)
												  @pErrCode = @pErrCode OUTPUT, -- int
												  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

					IF @pErrCode > 0 BEGIN
						RAISERROR ('UPDATE PitTranRequestDtl ERROR', 16, 1);
					END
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
				-- CALL Set Queue for Over Half Rolling
				IF EXISTS (SELECT 1 FROM @TranTable WHERE wTransferType IN ('IOU','SPIOU') AND wTransferTranType = 'FROM')
				BEGIN
					DECLARE @sIsSpecialIOU BIT
					SELECT @sIsSpecialIOU = CASE WHEN wTransferType = 'SPIOU' THEN 1 ELSE 0 END FROM @TranTable WHERE wTransferType IN ('IOU','SPIOU') AND wTransferTranType = 'FROM'
					EXEC spa.SetQueProcsSMSIOUForOverOutstandingHalf @pGuid = @pGUID,       -- varchar(30)
					                                                 @pIsSpecial = @sIsSpecialIOU -- bit
				END

				 /****************************************************************************/ 
				 --Update IOU Dail case when IOUDtl wIOUDialRID not null

				 DECLARE @sIOUDialRID BIGINT = 0
				 SELECT TOP 1 @sIOUDialRID = wIOUDialRID FROM #sIOUTranDtl WHERE ISNULL(wIOUDialRID,0) > 0
				 IF (ISNULL(@sIOUDialRID,0) > 0)
				 BEGIN
					UPDATE eid SET eid.wGuid = @pGUID FROM dbo.eIOUDial eid WHERE eid.RowID = @sIOUDialRID
				 END

				 /****************************************************************************/ 
				 --12 袋 change to trigger recal
				 --Recal magentbalDtl

		--		 DECLARE @sAgentCodeInStr VARCHAR(1000) = ''

		--		 ;WITH cteAgent AS (
		--			 SELECT DISTINCT tt.wTranAgentCodeIn
		--		 	 FROM @TranTable tt
		--			 inner JOIN dbo.mAgent ma
		--			 ON tt.wTranAgentCodeIn = ma.wAgentCodeIn
		--			 WHERE ma.wType= 'AGENT'
		--		 )
		--		 SELECT @sAgentCodeInStr = @sAgentCodeInStr + tt.wTranAgentCodeIn + ',' 
		--		 FROM cteAgent tt

				 
		--		 SET @sAgentCodeInStr = SUBSTRING(@sAgentCodeInStr, 0, LEN(@sAgentCodeInStr))
				 
		--		 IF	ISNULL(@sAgentCodeInStr, '') <> ''
		--		 BEGIN

		--			 --即時-----------
		--			-- EXEC Rollsmary_Archive.dbo.RecalmAgentBalDtlTran @pAgentCodeInStr = @sAgentCodeInStr,                      -- varchar(14)
		----                           @pCutOffDate = @sUpdDt ,    -- datetime2(7)
		----                           @pCutOffDateEnd = NULL, -- datetime2(7)
		----                           @pRunUpdate = 'Y',                        -- char(1)
		----                           @pErrCode = @pErrCode OUTPUT,            -- int
		----                           @pErrMsg = @pErrMsg OUTPUT               -- nvarchar(200)

		--			--IF @pErrCode > 0 BEGIN
		--			--	RAISERROR ('UPDATE mAgentBalDtlTran ERROR', 16, 1);
		--			--END

		--			--Queue-----------
		--			DECLARE  @vXML XML,
		--				@vSpName VARCHAR(50) = 'Rollsmary_Archive.dbo.RecalmAgentBalDtlTran',
		--				@vSpParam NVARCHAR(MAX)

		--			SET @vSpParam = '@pAgentCodeInStr=' + 'N''' + @sAgentCodeInStr + '''' +  
		--							', @pCutOffDate=''' + FORMAT(@sUpdDt,'yyyy-MM-dd HH:mm:ss.fffffff') + '''' + 
		--							', @pCutOffDateEnd= NULL' + 
		--							', @pRunUpdate=''Y''' +
		--							',@pErrCode=@pErrCode OUTPUT,@pErrMsg=@pErrMsg OUTPUT '


		--			SELECT @vXML = (
		--				SELECT @pCompNo AS wCompNo,
		--					'RECALMAGENTBALDTLTRAN' AS wProcsType,
		--					@vSpName AS wSpName,
		--					@vSpParam AS wSpParam,
		--					@sUpdBy AS wUpdBy
		--				FOR XML RAW('Record'),
		--					ROOT('DataSet')
		--				)


		--			EXEC [spa].[SetQueProcs] 'RECALMAGENTBALDTLTRAN',
		--				@vXML,
		--				@pErrCode OUTPUT,
		--				@pErrMsg OUTPUT
				
		--			IF @pErrCode > 0 BEGIN
		--				RAISERROR ('UPDATE mAgentBalDtlTran ERROR', 16, 1);
		--			END
		--		END 

				/*******************************************Cal Rove*********************************************/
				--IF (SELECT COUNT(1) FROM @TranTable WHERE wTransferType IN ('CHIP','IOU','SPIOU') AND wTransferTranType != 'UPDATE' AND wIsInternalTran = 'N') > 0
				--BEGIN
				--	EXEC util.CalRoveTran
				--		@pMainCompNo = @pMainCompNo,
				--		@pGuid = @pGUID; -- varchar(1)
				--END

				/****************************************************************************/

				--Lock Agent Lock for edit same agent -----------------------------------------------------------------------------------------
				DECLARE @sKeepLockLog CHAR(1) = 'N'
				BEGIN TRY
					
					--Logic 
					--if eTransferCentre_lock wLstUpdDt > @pStartTime
					--mean another section commit between this section, need to rollback this
					
					SELECT TOP 1 @pLockAgentCodeIn = wAgentCodeIn, @pEndTime = dbo.fnUTC8Now() FROM #sTransferModel
	
					IF (SELECT COUNT(1) FROM eTransferCentre_lock tcl WITH (ROWLOCK,NOWAIT)
						WHERE tcl.wAgentCodeIn = @pLockAgentCodeIn
						AND ISNULL(@pLockAgentCodeIn,'') != ''
					) = 0
					BEGIN
						INSERT INTO dbo.eTransferCentre_lock
						SELECT @pLockAgentCodeIn, @pGUID, @pEndTime
					END
					ELSE
					BEGIN

						IF (SELECT COUNT(1) FROM eTransferCentre_lock tcl WITH (ROWLOCK,NOWAIT)
						WHERE tcl.wAgentCodeIn = @pLockAgentCodeIn
						AND ISNULL(@pLockAgentCodeIn,'') != ''
						AND wLstUpdDt > @pStartTime) = 0
						BEGIN
							UPDATE tcl SET wGuid = @pGUID, wLstUpdDt = @pEndTime
							FROM #sTransferModel tm
							INNER JOIN eTransferCentre_lock tcl WITH (ROWLOCK,NOWAIT)
							ON tm.wAgentCodeIn = tcl.wAgentCodeIn
						END 
						ELSE
						BEGIN
							SET @sKeepLockLog = 'Y'
							RAISERROR (@pErrMsg, 16, 1);
						END    
					END

				END TRY
				BEGIN CATCH 
					
					SET @sKeepLockLog = 'Y'
					
					/*
					skip agent (LIVE)
					9500031231	電投B數上下數交收
					9500031232	電投A數上下數交收
					*/
					IF (@pLockAgentCodeIn NOT IN ('9500031231','9500031232'))
					BEGIN
						IF ((SELECT COUNT(*) FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pLockAgentCodeIn AND ma.wType = 'AGENT') > 0)
						BEGIN
							SET @pErrCode = 10000002
							SET @pErrMsg = N'因其他用戶對該代理進行操作中,請之後再做嘗試!!'
						END
					END 
	
				END CATCH

				IF	@sKeepLockLog = 'Y'
				BEGIN
					INSERT INTO eTransferCentre_Lock_log
					SELECT wAgentCodeIn = @pLockAgentCodeIn
					,wGuid = @pGUID
					,wBlockByGuid = tcl.wGuid
					,wStartDt = @pStartTime
					,wEndDt = @pEndTime
					FROM eTransferCentre_lock tcl 
					WHERE tcl.wAgentCodeIn = @pLockAgentCodeIn
					AND ISNULL(@pLockAgentCodeIn,'') != ''
				END

				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END
				-----------------------------------------------------------------------------------------
				--Recal AgentBal Lock
				IF ISNULL((SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'RECAL_AGENTBAL_LOCK'),'N') = 'Y'
				BEGIN
					IF (SELECT COUNT(1) FROM #sTransferModelDtl WHERE wTransferType IN ('CHIP','CAPITAL') OR wPenalty > 0) > 0
					BEGIN
						SET @pErrCode = 10000037
						SET @pErrMsg = N'系統結算中, 請稍候2分鐘'
						RAISERROR (@pErrMsg, 16, 1);
					END
				END 
				-----------------------------------------------------------------------------------------

			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN			
        		COMMIT
			END
		END

		IF ((SELECT COUNT(*) FROM @RunCheckPoint WHERE  CheckPointNum = 19) > 0) 
		AND (ISNULL(@sRollingBatchGuid,'') != '')
		BEGIN

			--ChipTran
			--IOUTran
			;WITH cteFmRecord AS (
				SELECT tt.wCompNo, tt.wCageCodeIn, tt.wTransferTranType, tt.wChipStoreType AS wSourceType,SUM(itt.wAmount) AS wFmAmount, SUM(itt.wToAmount) AS wAmount, tt.wFxRate, tt.wCurrCode, tt.wPairNum
				FROM  @TranTable tt
				INNER JOIN #InternalTranTable itt
				ON tt.id_num = itt.id_num
				WHERE (tt.wCageCodeIn <> @pCageCodeIn OR itt.wFmCurrCode != itt.wToCurrCode) AND tt.wAction = 'Y'
				AND (tt.wTransferTranType = 'FROM' AND tt.wTransferType IN ('CHIP','CAPITAL') AND tt.wType != 'I')
				GROUP BY tt.wCompNo, tt.wCageCodeIn, tt.wTransferTranType, tt.wChipStoreType, tt.wFxRate, tt.wCurrCode, tt.wPairNum
			), cteToRecord AS (
				SELECT CASE WHEN tt.wTransferType = 'IOU' THEN 'EIOU' 
					WHEN tt.wTransferType = 'SPIOU' THEN 'ESPIOU'
					WHEN tt.wTransferType = 'CHIP' AND tt.wType = 'B' THEN 'ECHIP_B'
					WHEN tt.wTransferType = 'CHIP' AND tt.wType = 'I' THEN 'ECHIP_I'
					END AS wType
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
					WHEN wTransferType = 'CAPITAL' AND tt.wType = 'G' THEN 
						CASE WHEN wTransferTranType = 'FROM' THEN 'GCR' ELSE 'GCS' END
					WHEN wTransferType = 'IOUSTORE' AND tt.wType = 'Y' THEN 
						CASE WHEN wTransferTranType = 'FROM' AND IOUDtl.wTranType = 'CWO' THEN 'CWR' 
							WHEN wTransferTranType = 'FROM' AND IOUDtl.wTranType = 'TSO' THEN 'TSR' ELSE '' END
					ELSE '' END 
				END AS wTranType
				,tt.wCompNo, tt.wCageCodeIn, tt.wTransferTranType, CASE WHEN tt.wType = 'I' THEN '' ELSE ISNULL(tt.wChipStoreType,IOUDtl.wRollSource) END AS wSourceType, SUM(tt.wAmount) AS wAmount, tt.wFxRate, tt.wCurrCode, tt.RowID, tt.wRefNo
				FROM @TranTable tt
				LEFT JOIN #sIOUTranDtl IOUDtl ON tt.DtlID = IOUDtl.DtlID
				LEFT JOIN #sCapitalTranDtl sctd ON tt.DtlID = sctd.DtlID
				WHERE tt.wIsInternalTran = 'N' AND tt.wCageCodeIn = @pCageCodeIn AND tt.wPrtPage = 1 AND tt.wAction = 'Y' 
				AND ((tt.wTransferTranType = 'FROM' AND tt.wTransferType IN ('CHIP','IOU','SPIOU','CAPITAL') AND tt.wType != 'I')
				OR (tt.wTransferTranType = 'TO' AND tt.wTransferType IN ('CHIP') AND tt.wType = 'I'))

				GROUP BY tt.wCompNo, tt.wCageCodeIn, tt.wTransferTranType, tt.wTransferType, tt.wType, tt.wChipStoreType, tt.wFxRate, tt.wCurrCode, IOUDtl.wRollSource, tt.RowID, tt.wRefNo, IOUDtl.wTranType, sctd.wMType
			), cteTtlFmAmt AS (
				SELECT fm.wCurrCode, fm.wSourceType, SUM(fm.wAmount) AS wAmount 
				FROM cteFmRecord fm
				GROUP BY fm.wCurrCode, fm.wSourceType
			), cteMissToAmt AS (
				SELECT 
				RowID = -1
				,wCompNo = tor.wCompNo
				,wCageCodeIn = tor.wCageCodeIn
				,wCurDateTime = @sCurDateTime
				,wBatchGuid = @sRollingBatchGuid
				,wGuid = @pGUID
				,wRefRid = tor.RowID
				,wRefNo = tor.wRefNo
				,wType = tor.wType
				,wTranType = tor.wTranType
				,wCurrCode = tor.wCurrCode
				,wAmount = tor.wAmount - fmr.wAmount  
				,wTotSetAmt = 0
				,wSourceType = tor.wSourceType
				,wStatus = 'O'
				,wRemark = ''
				,wCurrCode_Org = tor.wCurrCode
				,wFxRate = 1
				,wCompNo_Org = tor.wCompNo
				,wCageCodeIn_Org = tor.wCageCodeIn
				,wAgentCodeIn_Org = @sAgentCodeIn
				,wAmount_Org = tor.wAmount - fmr.wAmount 
				,RecordStage = 'I'
				FROM cteToRecord tor
				INNER JOIN cteTtlFmAmt fmr
				ON tor.wCurrCode = fmr.wCurrCode
				AND tor.wSourceType = fmr.wSourceType
				AND tor.wAmount != fmr.wAmount

			)

			SELECT 
			RowID = -1
			,wCompNo = tor.wCompNo
			,wCageCodeIn = tor.wCageCodeIn
			,wCurDateTime = @sCurDateTime
			,wBatchGuid = @sRollingBatchGuid
			,wGuid = @pGUID
			,wRefRid = tor.RowID
			,wRefNo = tor.wRefNo
			,wType = tor.wType
			,wTranType = tor.wTranType
			,wCurrCode = tor.wCurrCode
			,wAmount = ISNULL(fmr.wAmount,tor.wAmount)  
			,wTotSetAmt = 0
			,wSourceType = tor.wSourceType
			,wStatus = 'O'
			,wRemark = ''
			,wCurrCode_Org = ISNULL(fmr.wCurrCode,tor.wCurrCode)
			,wFxRate = CASE WHEN tor.wCurrCode = ISNULL(fmr.wCurrCode,tor.wCurrCode) THEN 1 ELSE ISNULL(fmr.wFxRate,tor.wFxRate) END 
			,wCompNo_Org = ISNULL(fmr.wCompNo,tor.wCompNo)
			,wCageCodeIn_Org = ISNULL(fmr.wCageCodeIn,tor.wCageCodeIn)
			,wAgentCodeIn_Org = @sAgentCodeIn
			,wAmount_Org = ISNULL(fmr.wFmAmount,tor.wAmount) 
			,RecordStage = 'I'
			FROM cteToRecord tor
			LEFT JOIN cteFmRecord fmr
			ON fmr.wSourceType = tor.wSourceType

			UNION ALL
            
			SELECT
            ma.RowID,
            ma.wCompNo,
            ma.wCageCodeIn,
            ma.wCurDateTime,
            ma.wBatchGuid,
            ma.wGuid,
            ma.wRefRid,
            ma.wRefNo,
            ma.wType,
            ma.wTranType,
            ma.wCurrCode,
            ma.wAmount,
            ma.wTotSetAmt,
            ma.wSourceType,
            ma.wStatus,
            ma.wRemark,
            ma.wCurrCode_Org,
            ma.wFxRate,
            ma.wCompNo_Org,
            ma.wCageCodeIn_Org,
            ma.wAgentCodeIn_Org,
            ma.wAmount_Org,
            ma.RecordStage FROM cteMissToAmt ma
		

			--SELECT 'Insert eRollingCentre',tor.wType,tor.wTranType,tor.wCompNo,tor.wCageCodeIn,tor.wSourceType,tor.wCurrCode,tor.wAmount, tor.RowID, tor.wRefNo,
			--fmr.wCompNo AS wCompNo_Org,fmr.wCageCodeIn AS wCageCodeIn_Org,fmr.wSourceType AS wChipStoreType_Org,fmr.wCurrCode AS wCurrCode_Org,fmr.wAmount AS wAmount_Org,fmr.wFxRate
			--FROM cteToRecord tor
			--LEFT JOIN cteFmRecord fmr
			--ON fmr.wSourceType = tor.wSourceType	

			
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
				CASE WHEN spiou.wType = 'F' THEN (SELECT wValue FROM mSysTable WHERE wItemCode = 'IOUPENALTY_F_CHIPB')
				WHEN spiou.wType = 'CH' THEN (SELECT wValue FROM mSysTable WHERE wItemCode = 'IOUPENALTY_CH_CHIPB')
				WHEN spiou.wType = 'Y' THEN 
					-- 營運卡
					CASE WHEN spiou.wCheckOutDatetime IS NULL OR spiou.wCheckOutDatetime >= '20140301' THEN (SELECT wValue FROM mSysTable WHERE wItemCode = 'IOU_Y_CHIPB01') 
					-- 太股3388
					WHEN spiou.wCheckOutDatetime BETWEEN '20131201' AND '20140228' THEN (SELECT wValue FROM mSysTable WHERE wItemCode = 'IOU_Y_CHIPB02')
					-- 2柜 OP#1484          
					ELSE (SELECT wValue FROM mSysTable WHERE wItemCode = 'IOU_Y_CHIPB03') END 
				ELSE (SELECT wValue From mSysTable Where wItemCode = 'IOUPENALTY_CHIPB') END

				,wIntAgentCodeIn = NULL
				,wRelateAgentCodeIn = wTranAgentCodeIn
				,wCompNo
				,wCageCodeIn
				,wCounter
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
				,wCustomerRid = 0
				,wCustomerCName = ''
				,'N' AS wNeedGroupTran
				,0 AS wPrtPage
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
			WHEN wTransferType = 'CAPITAL' AND tt.wType = 'G' THEN 
				CASE WHEN wTransferTranType = 'FROM' THEN 'GCR' ELSE 'GCS' END
			WHEN wTransferType = 'IOUSTORE' AND tt.wType = 'Y' THEN 
				CASE WHEN wTransferTranType = 'FROM' AND IOUDtl.wTranType = 'CWO' THEN 'CWR' 
					WHEN wTransferTranType = 'FROM' AND IOUDtl.wTranType = 'TSO' THEN 'TSR' ELSE '' END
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
		,tt.wCageCodeIn
		,mca.wCName AS wCageCName
		,tt.wCounter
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
		,tt.wPrtPage
		
		FROM @TranTable tt 
		INNER JOIN mCompany mc on tt.wCompNo = mc.wCompNo
		INNER JOIN mCage mca ON tt.wCageCodeIn = mca.wCageCodeIn
		LEFT JOIN mAgent ag1 on tt.wTranAgentCodeIn = ag1.wAgentCodeIn
		LEFT JOIN mAgent ag2 on ISNULL(tt.wIntAgentCodeIn,tt.wRelateAgentCodeIn) = ag2.wAgentCodeIn
		LEFT JOIN #sChipTranDtl ChipDtl on tt.DtlID = ChipDtl.DtlID
		LEFT JOIN #sIOUTranDtl IOUDtl on tt.DtlID = IOUDtl.DtlID
		LEFT JOIN #sCapitalTranDtl sctd ON tt.DtlID = sctd.DtlID


		--OP#6336
		--加入[期限可動用金額] & [單次可動用金額]

		IF (SELECT mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'STOREOUT_LIMIT_CHECKING') = 'Y'
		AND (SELECT COUNT(1) FROM @Result WHERE wTransferType IN ('IOU','SPIOU') OR wTransferTranType IN ('UPDATE','VOID')) = 0
		BEGIN

			INSERT INTO @Result
			        ( TranID ,
			          DtlID ,
			          wTranSeq ,
			          wTranSubSeq ,
			          wTransferTranType ,
			          wTranType ,
			          wTransferType ,
			          wType ,
			          wStoreType ,
			          wRefNo ,
			          RowID ,
			          wTranAgentCodeIn ,
			          wTranAgentCode ,
			          wTranAgentCode_Display ,
			          wRelateAgentCodeIn ,
			          wRelateAgentCode ,
			          wCompNo ,
			          wCompCName ,
			          wLocationGrp ,
					  wCageCodeIn ,
					  wCageCName ,
					  wCounter ,
			          wCurrCode ,
			          wCurDateTime ,
			          wRemark ,
			          wSysRemark ,
			          wIsInternalTran ,
			          wAmount ,
			          wAmountHKD ,
			          wFxRate ,
			          wFxRateToHKD ,
			          wPenalty ,
			          wPenaltyHKD ,
			          wAction ,
			          wCustomerRID ,
			          wCustomer,
					  wPrtPage
			        )
			SELECT  51001 , -- TranID - int
			        0 , -- DtlID - int
			        0 , -- wTranSeq - int
			        0 , -- wTranSubSeq - int
			        'CHECK' , -- wTransferTranType - varchar(6)
			        '' , -- wTranType - varchar(6)
			        'STOREOUT_LIMIT' , -- wTransferType - varchar(20)
			        'ONETIME' , -- wType - varchar(10)
			        '' , -- wStoreType - varchar(10)
			        '' , -- wRefNo - varchar(20)
			        0 , -- RowID - bigint
			        rs.wTranAgentCodeIn , -- wTranAgentCodeIn - varchar(14)
			        rs.wTranAgentCode , -- wTranAgentCode - nvarchar(20)
			        rs.wTranAgentCode_Display , -- wTranAgentCode_Display - nvarchar(30)
			        '' , -- wRelateAgentCodeIn - varchar(14)
			        '' , -- wRelateAgentCode - nvarchar(20)
			        0 , -- wCompNo - int
			        N'' , -- wCompCName - nvarchar(20)
			        '' , -- wLocationGrp - varchar(15)
					'' , -- wCageCodeIn	- varchar(14)
					'' , -- wCageCName - nvarchar(20)
					'1' , -- wCounter - nvarchar(2)
			        'HKD' , -- wCurrCode - varchar(3)
			        dbo.fnUTC8Now() , -- wCurDateTime - datetime2
			        @sSMSRemark , -- wRemark - nvarchar(1500)
			        @sSMSRemark , -- wSysRemark - nvarchar(1500)
			        'Y' , -- wIsInternalTran - char(1)
			        SUM(rs.wAmount * rs.wFxRateToHKD) , -- wAmount - numeric
			        SUM(rs.wAmountHKD) , -- wAmountHKD - numeric
			        NULL , -- wFxRate - numeric
			        NULL , -- wFxRateToHKD - numeric
			        NULL , -- wPenalty - numeric
			        NULL , -- wPenaltyHKD - numeric
			        'Y' , -- wAction - char(1)
			        0 , -- wCustomerRID - bigint
			        N'',  -- wCustomer - nvarchar(50)
					0 -- wPrtPage - int
			FROM @Result rs
			INNER JOIN dbo.mAgentExt mae
			ON rs.wTranAgentCodeIn = mae.wAgentCodeIn
			GROUP BY rs.wTranAgentCodeIn,rs.wTranAgentCode,rs.wTranAgentCode_Display,rs.wTransferType,rs.wType,rs.wTransferTranType,rs.wIsInternalTran,mae.wStoreOutOneTimeLimit,mae.wStoreOutOneTimeLimitAmt,rs.wAction,rs.wPrtPage
			HAVING rs.wTransferType = 'CHIP'
			AND rs.wType = 'B'
			AND rs.wTransferTranType = 'FROM'
			AND rs.wIsInternalTran = 'N'
			AND rs.wAction = 'Y'
			AND rs.wPrtPage = 1
			AND mae.wStoreOutOneTimeLimit = 'Y'
			AND SUM(rs.wAmountHKD) > mae.wStoreOutOneTimeLimitAmt
						
			--DECLARE @sStoreOutLimitPeriod DATE = DATEADD(DAY,CAST((SELECT wValue FROM mSysTable WHERE wItemCode = 'STOREOUT_LIMIT_CHECKING_PERIOD') AS  DECIMAL) * -1,dbo.fnUTC8Now())

			--STOREOUT_LIMIT_CHECKING_PERIOD wValue = 1 為1日內 = 同一日
			DECLARE @sStoreOutLimitPeriod DATE = GETDATE();
			SELECT @sStoreOutLimitPeriod = DATEADD(DAY,CAST((SELECT CASE WHEN wValue > 0 THEN wValue -1 ELSE 0 END FROM mSysTable WHERE wItemCode = 'STOREOUT_LIMIT_CHECKING_PERIOD') AS  DECIMAL) * -1,ecs.wDate)
			FROM dbo.eCompShift ecs WHERE ecs.wCompNo = 95 AND ecs.wComplete = 0
					
			--外線唔計
			;WITH cteAgent AS (
				SELECT ma.wAgentCodeIn,ma.wLineGrp 
				FROM dbo.mAgent ma 
				INNER JOIN @Result rs
				ON ma.wAgentCodeIn = rs.wTranAgentCodeIn
				AND rs.wTransferType = 'CHIP'
				AND rs.wType = 'B'
				AND rs.wIsInternalTran = 'N'
				AND rs.wTransferTranType = 'FROM'
				GROUP BY ma.wAgentCodeIn,ma.wLineGrp 
			),cteIncludeCompNo AS (
				SELECT ma.wAgentCodeIn,mc.wCompNo 
				FROM mCompany mc
				LEFT JOIN cteAgent ma 
				ON mc.wStatus = 'A'
				LEFT JOIN dbo.mCompanyLineGrp mclg
				ON ma.wLineGrp = mclg.wLineGrp
				AND mc.wCompNo = mclg.wCompNo
				AND mclg.wHaveCounter = 1
				AND mclg.wExpireYearMth = ''
				AND mclg.wLineGrp != ''
				WHERE mclg.RowID IS NULL
				AND mc.wStatus = 'A'
			),cteAgentStoreOut_Period AS (
				SELECT ic.wAgentCodeIn AS wAgentCodeIn,ISNULL(SUM(ect.wCashChip * ect.wFxRate),0) AS wAmountHKD 
				FROM dbo.eChipTran ect
				INNER JOIN cteIncludeCompNo ic
				ON ect.wAgentCodeIn = ic.wAgentCodeIn
				AND ect.wCompNo = ic.wCompNo
				--AND ect.wCurDateTime > @sStoreOutLimitPeriod
				AND ect.wDate >= @sStoreOutLimitPeriod
				AND ect.wTranType = 'CR'
				AND ect.wIsInternal = 'N'
				AND ect.wPrtPage = 1
				GROUP BY ic.wAgentCodeIn
			), cteAgentStoreOut AS (			
				SELECT rs.wTranAgentCodeIn , 
			        rs.wTranAgentCode , 
			        rs.wTranAgentCode_Display ,
					SUM(rs.wAmount * rs.wFxRateToHKD) AS wAmount ,
					SUM(rs.wAmountHKD) AS wAmountHKD
				FROM @Result rs
				INNER JOIN dbo.mAgentExt mae
				ON rs.wTranAgentCodeIn = mae.wAgentCodeIn				
				WHERE  rs.wTransferType = 'CHIP'
				AND rs.wType = 'B'
				AND rs.wTransferTranType = 'FROM'
				AND rs.wIsInternalTran = 'N'
				AND rs.wAction = 'Y'
				AND rs.wPrtPage = 1
				AND mae.wStoreOutPeriodLimit = 'Y'
				GROUP BY rs.wTranAgentCodeIn,rs.wTranAgentCode,rs.wTranAgentCode_Display,rs.wTransferType,rs.wType,rs.wTransferTranType,mae.wStoreOutOneTimeLimit,rs.wAction,rs.wPrtPage
			), cteAgentStoreOut_Sum AS (
				SELECT aso.wTranAgentCodeIn , 
			        aso.wTranAgentCode , 
			        aso.wTranAgentCode_Display ,
					aso.wAmount AS wAmount ,
					aso.wAmountHKD AS wAmountHKD 
				FROM cteAgentStoreOut aso
				LEFT JOIN cteAgentStoreOut_Period asop
				ON aso.wTranAgentCodeIn = asop.wAgentCodeIn
				INNER JOIN dbo.mAgentExt mae
				ON aso.wTranAgentCodeIn = mae.wAgentCodeIn
				WHERE mae.wStoreOutPeriodLimit = 'Y'
				AND (aso.wAmount + asop.wAmountHKD) > mae.wStoreOutPeriodLimitAmt
			)
			
			INSERT INTO @Result
			        ( TranID ,
			          DtlID ,
			          wTranSeq ,
			          wTranSubSeq ,
			          wTransferTranType ,
			          wTranType ,
			          wTransferType ,
			          wType ,
			          wStoreType ,
			          wRefNo ,
			          RowID ,
			          wTranAgentCodeIn ,
			          wTranAgentCode ,
			          wTranAgentCode_Display ,
			          wRelateAgentCodeIn ,
			          wRelateAgentCode ,
			          wCompNo ,
			          wCompCName ,
			          wLocationGrp ,
					  wCageCodeIn ,
					  wCageCName ,
					  wCounter ,
			          wCurrCode ,
			          wCurDateTime ,
			          wRemark ,
			          wSysRemark ,
			          wIsInternalTran ,
			          wAmount ,
			          wAmountHKD ,
			          wFxRate ,
			          wFxRateToHKD ,
			          wPenalty ,
			          wPenaltyHKD ,
			          wAction ,
			          wCustomerRID ,
			          wCustomer , 
					  wPrtPage
			        )
			SELECT  51002 , -- TranID - int
			        0 , -- DtlID - int
			        0 , -- wTranSeq - int
			        0 , -- wTranSubSeq - int
			        'CHECK' , -- wTransferTranType - varchar(6)
			        '' , -- wTranType - varchar(6)
			        'STOREOUT_LIMIT' , -- wTransferType - varchar(20)
			        'PERIOD' , -- wType - varchar(10)
			        '' , -- wStoreType - varchar(10)
			        '' , -- wRefNo - varchar(20)
			        0 , -- RowID - bigint
			        rs.wTranAgentCodeIn , -- wTranAgentCodeIn - varchar(14)
			        rs.wTranAgentCode , -- wTranAgentCode - nvarchar(20)
			        rs.wTranAgentCode_Display , -- wTranAgentCode_Display - nvarchar(30)
			        '' , -- wRelateAgentCodeIn - varchar(14)
			        '' , -- wRelateAgentCode - nvarchar(20)
			        0 , -- wCompNo - int
			        N'' , -- wCompCName - nvarchar(20)
			        '' , -- wLocationGrp - varchar(15)
					'' , -- wCageCodeIn	- varchar(14)
					'' , -- wCageCName - nvarchar(20)
					'1' , -- wCounter - nvarchar(2)
			        'HKD' , -- wCurrCode - varchar(3)
			        dbo.fnUTC8Now() , -- wCurDateTime - datetime2
			        @sSMSRemark , -- wRemark - nvarchar(1500)
			        @sSMSRemark , -- wSysRemark - nvarchar(1500)
			        'Y' , -- wIsInternalTran - char(1)
			        rs.wAmount , -- wAmount - numeric
			        rs.wAmountHKD , -- wAmountHKD - numeric
			        NULL , -- wFxRate - numeric
			        NULL , -- wFxRateToHKD - numeric
			        NULL , -- wPenalty - numeric
			        NULL , -- wPenaltyHKD - numeric
			        'Y' , -- wAction - char(1)
			        0 , -- wCustomerRID - bigint
			        N'',  -- wCustomer - nvarchar(50)
					0 -- wPrtPage - int
			FROM cteAgentStoreOut_Sum rs			

		END


		IF (@pRtnTable = 'Y' OR @pTryRun = 'Y')
		BEGIN
			SELECT * FROM @Result
			WHERE wAction = 'Y'
			ORDER BY  TranID, DtlID, wTranSeq, wTranSubSeq 
		END
  
  		--CheckPoint 1000
		IF (SELECT COUNT(1) FROM @RunCheckPoint WHERE  CheckPointNum = 1000) > 0 BEGIN
			SELECT N'Xml Chip Dtl' AS RecordMark, * FROM #sChipTranDtl;
			SELECT N'Xml Chip Mapping' AS RecordMark, * FROM #sChipTranMapping ;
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
		
		IF	@sKeepLockLog = 'Y'
		BEGIN
			INSERT INTO eTransferCentre_Lock_log
			SELECT wAgentCodeIn = @pLockAgentCodeIn
			,wGuid = @pGUID
			,wBlockByGuid = tcl.wGuid
			,wStartDt = @pStartTime
			,wEndDt = @pEndTime
			FROM eTransferCentre_lock tcl 
			WHERE tcl.wAgentCodeIn = @pLockAgentCodeIn
			AND ISNULL(@pLockAgentCodeIn,'') != ''
		END
        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
    END CATCH

    EXEC sp_xml_removedocument @sDocHandle

	IF object_id('tempdb..#sRowNumMap') IS NOT NULL
		DROP TABLE #sRowNumMap

	IF object_id('tempdb..#AgentLockCheck') IS NOT NULL
		DROP TABLE #AgentLockCheck

	IF object_id('tempdb..#sTransferModel') IS NOT NULL
		DROP TABLE #sTransferModel	
	IF object_id('tempdb..#sTransferModelDtl') IS NOT NULL
		DROP TABLE #sTransferModelDtl	
	IF object_id('tempdb..#sRollingDtl') IS NOT NULL
		DROP TABLE #sRollingDtl
	IF object_id('tempdb..#sChipTranDtl') IS NOT NULL
		DROP TABLE #sChipTranDtl	
	IF object_id('tempdb..#sChipTranMapping') IS NOT NULL
		DROP TABLE #sChipTranMapping
	IF object_id('tempdb..#sIOUTranDtl') IS NOT NULL
		DROP TABLE #sIOUTranDtl	
	IF OBJECT_ID('tempdb..#sCapitalTranDtl') IS NOT NULL
		DROP TABLE #sCapitalTranDtl	
	IF OBJECT_ID('tempdb..#sIOUTranSourceDtl') IS NOT NULL
		DROP TABLE #sIOUTranSourceDtl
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
	IF object_id('tempdb..#AdjustStoreTypeTableDtl') IS NOT NULL
		DROP TABLE #AdjustStoreTypeTableDtl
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

	IF object_id('tempdb..#sHardCodeFlow1_tb1') IS NOT NULL
		DROP TABLE #sHardCodeFlow1_tb1

	IF object_id('tempdb..#sChipIRtnMarker') IS NOT NULL
		DROP TABLE #sChipIRtnMarker

	IF object_id('tempdb..#tmpTranIDwithIndex') IS NOT NULL
		DROP TABLE #tmpTranIDwithIndex

	IF object_id('tempdb..#sAddAgentBalSum') IS NOT NULL
		DROP TABLE #sAddAgentBalSum

	IF object_id('tempdb..#sTmpExcludeComp') IS NOT NULL
		DROP TABLE #sTmpExcludeComp

	IF object_id('tempdb..#sRemittanceCard') IS NOT NULL
		DROP TABLE #sRemittanceCard

	IF object_id('tempdb..#RecalStoreType') IS NOT NULL
		DROP TABLE #RecalStoreType

	IF object_id('tempdb..#RecalStoreTypeFm') IS NOT NULL
		DROP TABLE #RecalStoreTypeFm

	IF object_id('tempdb..#RecalStoreTypeTo') IS NOT NULL
		DROP TABLE #RecalStoreTypeTo

	IF object_id('tempdb..#sCapitalSourceFm') IS NOT NULL
		DROP TABLE #sCapitalSourceFm

	IF object_id('tempdb..#sCapitalSourceTo') IS NOT NULL
		DROP TABLE #sCapitalSourceTo

	IF object_id('tempdb..#sCapitalSource') IS NOT NULL
		DROP TABLE #sCapitalSource

	IF object_id('tempdb..#sCapitalSourceChecking') IS NOT NULL
		DROP TABLE #sCapitalSourceChecking

	IF object_id('tempdb..#sRtnCapitalF') IS NOT NULL
		DROP TABLE #sRtnCapitalF
	
	IF object_id('tempdb..#sRtnCapitalSource') IS NOT NULL
		DROP TABLE #sRtnCapitalSource

	IF object_id('tempdb..#sTransferCentreCurrList') IS NOT NULL
		DROP TABLE #sTransferCentreCurrList

	IF object_id('tempdb..#sRtnCapitalSource_iou') IS NOT NULL
		DROP TABLE #sRtnCapitalSource_iou

	IF object_id('tempdb..#sCapitalSourceFinal') IS NOT NULL
		DROP TABLE #sCapitalSourceFinal

	IF object_id('tempdb..#sTransferCentreON_Lock') IS NOT NULL
		DROP TABLE #sTransferCentreON_Lock

	IF object_id('tempdb..#sTransferCentreDtl') IS NOT NULL
		DROP TABLE #sTransferCentreDtl
	
	PRINT @pErrMsg
END

















































GO
