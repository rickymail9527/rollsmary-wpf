SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- SP for Update back settle Amount to AGENT / COMP / Participant

CREATE PROCEDURE [spa].[SetSCMv3_BPlayExchange]

	/*
		版面: B數管理,交易
	*/

	@pMainCompNo INT,
	@pMainCageCodeIn VARCHAR(14),
	@pMainCounter VARCHAR(2),
	@pBPlayTranRID bigint,
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pCounter VARCHAR(2),
	@pUpdBy BIGINT, 
	@pAuthBy BIGINT = 0,
	@pRunInsert char(1) = 'N',
	@pRtnCode int output,
	@pErrMessage nvarchar(2000) OUTPUT,
	@pGuid VARCHAR(30) = '' OUTPUT,
  @pIsRtnTable CHAR(1) = 'Y' OUTPUT,
  @pRtnTable XML = '' OUTPUT,
	@pTelebetRtnAmt NUMERIC(18,4) = 0 OUTPUT
  

	/*
		-- for Preview
		Declare @sRtnCode int, @sErrMessage nvarchar(2000)
		exec [spa].[SetBPlayExchange] 10,'360',1000000124,'N',@sRtnCode output,@sErrMessage output
		IF @sRtnCode != 0
		Select @sRtnCode,@sErrMessage


		-- for insert
		Declare @sRtnCode int, @sErrMessage nvarchar(2000)
		exec [spa].[SetBPlayExchange] 10,'117',1000000124,'Y',@sRtnCode output,@sErrMessage output
		IF @sRtnCode != 0
		Select @sRtnCode,@sErrMessage

		-- For Checking
		select * from eChipTran where wGuid = '20150914230314950'
		select * from eCapitalTran where wGuid = '20150914230314950' 
		Select * from eIOUTran where wGuid = '20150914230314950'
	*/
AS
BEGIN

	SET NOCOUNT ON;

	/*
		Update:
		2015-06-25 Nick: 係#ExchangeMapping入面, manila, philippines個chip code mapping加入'CNYB'(包括C線), Checking Balance個Group by加入wChipCode.
		2015-06-29 Nick: #1 check是否馬尼拉場, update 用B佣卡 or 原AGENT
		2015-07-07 Nick: #2 B數單BTA10139 戶口VXV99 ,V線戶口的5%應由橙3交收,而不是橙6​ (Bugs)
		2015-08-05 Nick: #3 存本地直接係vwSCMv3_BPlayTranDtl拎Data, 唔係#TmpSettleData拎, 因多有機會無Rolling, 無上下數
		2015-11-24 Jacky: 存本地改為最開頭
		2015-12-15 Jacky: 解凍多張凍結單
		2015-12-17 Jacky: 改存C 贏錢.......
		2016-05-18 Jacky: 回M至百位 OP#474
		2016-05-19 Jacky: 回M Remark唔要B單NO.
		2016-08-04 Jacky: 解凍只需要解"無wIOURefNo", 有IOURefNo 回M 時自動解
		2016-11-19 Jacky: OP#5732 凍柴回M 需要自動扣其他貨幣 (地區跟現時交收次序/貨幣先用同貨幣後HKD--CNY--PHP--AUD--KRW / 先SOTRE後WIN) (先存回戶口)
		2016-12-03 Jacky: OP#6661 凍結M柴出M有加彩回M時的順序問題
		2017-02-22 Jacky: Add Cage,Counter
		2017-06-30 Jacky: wIsDiffRate = 'Y' 唔落B佣
		2017-08-15 Nick: #4 B單暫存存回
		2018-02-26 Jacky: add cambodia
	*/

--FOR EDMX
--declare @ResulteChipTran as TABLE
--(
--	RowID int primary key
--	,wTranType varchar(2)
--	,wAgentCodeIn varchar(14)
--	,wCashChip numeric(18,9)
--	,wRemark nvarchar(1000)
--	,wAgentCode nvarchar(20)
--	,wCName nvarchar(50)
--	,wCurrCode VARCHAR(3)
--	,wGUID	VARCHAR(30)
--);

--select * from @ResulteChipTran
--return

DECLARE 
@sTestTransferCentre CHAR(1)			= 'N',
@sTestTransferCentreError CHAR(1)		= 'N',
@sGuid varchar(30)						= CASE WHEN ISNULL(@pGuid,'') = '' THEN dbo.fnGetGuid(@pMainCompNo, 'BPE') ELSE @pGuid END,--FORMAT( DATEADD(HOUR,8,GETUTCDATE()),'yyyyMMddHHmmssfff'),
@sBeginTranCount INT					= 0,
@sXMLStr NVARCHAR(MAX)					= '',
@sXMLStrLog NVARCHAR(MAX)				= ''

SET @sBeginTranCount = @@trancount;
 
CREATE TABLE #ResulteChipTran
(
	RowID int primary key
	,wTranType varchar(2)
	,wAgentCodeIn varchar(14)
	,wCashChip numeric(18,4)
	,wRemark nvarchar(1000)
	,wAgentCode nvarchar(20)
	,wCName nvarchar(50)
	,wCurrCode VARCHAR(3)
	,wGUID	VARCHAR(30)
);
Create table #sCurrList
(	
	wCurr VARCHAR(3),
	wCName NVARCHAR(20),
	wEName VARCHAR(20),
	wFxRate DECIMAL(12, 6),
	wFxRateDivide DECIMAL(12, 6),
	wFxRate_Mth DECIMAL(12, 6),
	wFxRateDivide_Mth DECIMAL(12, 6),
	wToCurr VARCHAR(3),
	wCurrCodeAvailable VARCHAR(1)	
);
CREATE TABLE #TmpIOULst
(
	TranID INT IDENTITY
	,RowID BIGINT PRIMARY KEY 
	,wRefNo VARCHAR(15)
	,wAmount NUMERIC(18,4)
	,wMaxIOUHoldAmt NUMERIC(18,4)
	,wRtnAmt NUMERIC(18,4) DEFAULT 0
	,wNewRowID bigint 
);

CREATE TABLE #TmpChipI_Lst
(
	RowID BIGINT PRIMARY KEY,
	wCompNo int, 
	wCageCodeIn VARCHAR(14), 
	wAgentCodeIn VARCHAR(14), 
	wRefNo VARCHAR(15), 
	wCurrCode VARCHAR(3), 
	wAmount NUMERIC(18,4), 
	wDepositor NVARCHAR(50), 
	wCustomerRid BIGINT
);

Insert into #sCurrList (wCurr,wCName,wEName,wFxRate,wFxRateDivide,wFxRate_Mth,wFxRateDivide_Mth,wToCurr,wCurrCodeAvailable)
	EXEC spq.GetCurrList '', '', '', '';	

	SET @pRtnCode = 0
	SET @pErrMessage = ''

-- Check Settle Status before start
IF NOT EXISTS (SELECT * FROM vwSCMv3_BPlayTranDtl WHERE wBPlayTranRID = @pBPlayTranRID AND wStatusBPlay = '11')
BEGIN

	SET @pRtnCode = 1
	SET @pErrMessage = 'Not yet settle'

END
	
-- Check Exchange Status before start
IF EXISTS (SELECT * FROM eSCMv3_BPlayTran WHERE RowID = @pBPlayTranRID AND isnull(wExchangeStatus,'N') = 'Y')
BEGIN

	--Load back exchange log
	IF @pIsRtnTable = 'Y'
	BEGIN
		SELECT wSeqNo AS RowID
			,wTranType
			,wAgentCodeIn
			,wCashChip
			,wRemark
			,wAgentCode
			,wCName
			,wCurrCode   
			,wGuidGen AS wGUID
		FROM eSCMv3_BPlayExchangeLog
		WHERE wBPlayRefNo = (SELECT tOP 1 wRefNo FROM eSCMv3_BPlayTran WHERE RowID = @pBPlayTranRID)
		AND wStatus = 'A'
	END
	ELSE
	BEGIN
		SET @pRtnTable = ''

		SET @pRtnTable = (SELECT																																																																											 
			(SELECT wSeqNo AS RowID
				,wTranType
				,wAgentCodeIn
				,wCashChip
				,wRemark
				,wAgentCode
				,wCName
				,wCurrCode   
				,wGuidGen AS wGUID
			FROM eSCMv3_BPlayExchangeLog
			WHERE wBPlayRefNo = (SELECT tOP 1 wRefNo FROM eSCMv3_BPlayTran WHERE RowID = @pBPlayTranRID)
			AND wStatus = 'A' FOR XML RAW('Record'), TYPE)

			FOR XML PATH('DataSet'))
	END

	SET @pRtnCode = 2
	SET @pErrMessage = 'Already Exchange'
	

	RETURN;

END


/*
基本概念........
------------------------------
三個角色 公司 / 股東 / 代理
兩條數 上下數 / 佣金
------------------------------

代理出佣金 
公司 > 代理 = 橙7 > 代理AC
股東 > 代理 = 股東AC > 代理AC

-------------------------------
***橙1,2 單月 雙月 公司收數卡
客上	
	免佣佔成
		公司 > 公司 = 橙6 > 橙4
		股東 > 公司 = 股東AC > 橙4
	普通佔成
		公司 > 公司 = 橙6 > 橙1,2
		股東 > 公司 = 股東AC > 橙1,2

		代理 > 公司 = 代理AC > 橙1,2
客下
	免佣佔成
		公司 > 公司 = 橙4 > 橙6
		公司 > 股東 = 橙4 > 股東AC
	普通佔成
		公司 > 公司 = 橙1,2 > 橙6
		公司 > 股東 = 橙1,2 > 股東AC

		公司 > 代理 = 橙1,2 > 代理AC
----------------------------------------
** 外線另計........

														**********************************************************
														澳門 + 越南
														橙1:交收代理佔成
														橙3:交收V線MARKER佔成(5%,6%,8%),(橙3咭月結所以同橙4交收) 
														橙4:交收所有線(5%,6%,8%),(同橙3,6,8交收) 
														橙6:交收公司5%,6%,8%
														橙8:交收Q線MARKER佔成(5%,6%,8%),(橙8咭月結所以同橙4交收)


														韓國
														橙1:交收代理佔成
														橙3:交收v線佔成
														橙5:交收營運佔成&佔成佣金(代理不全佔餘數由營運佔)
														橙7:交收非華克月結佣金
														橙9:交收aa840小李哥佔成


														卡卡灣
														橙1:交收代理佔成
														橙3:交收v線佔成
														橙7:交收月結佣金 
														橙10:交收c線佔成


														偷食
														橙1:交收股東偷食佔成
														B佣:交收股東偷食佣金
														**********************************************************

----------------------------------------
如果偷食

公司 / 股東 佣金 > B佣卡
----------------------------------------

需要注意.....
***SETTLE 數中REAL WIN LOSS 為已加入COMMISSION
***REAL WIN LOSS 同時亦包括 免佣及普通佔成

另外
***SETTLE 中如有輸入免佣但沒有另一方給出佣金....則該免佣只為轉帳時用......

---------------------------------------
**********PART II***********
~~柴~~
1.如客上,存回所有上數(海外廳)
2.解除凍單
3.扣存卡回M --如果柴全回,其他只回交易總數

4.匯差
-- 客上
(存回金額 - 回M - 代理輸) * 匯差
---------------------------------------

** 存回金額 改至最開頭做, 因為需要用存回作回M 
*/

--Table for MAPPING AgentCodeIn
------------------------
--*** 客上 FM > TO ***--
--*** 客下 TO > FM ***--
------------------------
Create table #ExchangeMapping 
  (
		wRowId int ,
		wLocation VARCHAR(100) DEFAULT 'macau,korea,philippines,vietnam,australia,cambodia',		-- Special Check 不同地區不同存卡
		wLineGrp NVARCHAR(10) DEFAULT '',
		wTranAcDesc NVARCHAR(30),														-- Desc
		wTranAgentCode VARCHAR(50),														-- Account Name
		wTranAgentCodeIn VARCHAR(14),													-- Account
		wRecAcDesc NVARCHAR(30),														-- Desc
		wRecAgentCode VARCHAR(50),														-- Rec Account Name for display
		wRecAgentCodeIn VARCHAR(14),													-- Rec Account for display

		wMonth VARCHAR(30),																-- for check 單月雙月
		wRole VARCHAR(20),																-- AGENT / PARTICIPANT / COMP
		wType VARCHAR(20),																-- CAPITAL / COMMISSION / FREE_COMM
		wFmTo CHAR(1),																	-- From / To		
		wCapitalType VARCHAR(20) DEFAULT ',C,I,CM,S,M,',								-- C = CASH,I = MARKER, CM = 現金M   ----M = 月息, S = 股本
		wSpecialAgentCode VARCHAR(50) DEFAULT '',										--Special Agent AA840 - 9000013335
		wSpecialAgentCodeIn VARCHAR(14) DEFAULT '',										--Special Agent AA840 - 9000013335
		wSpecialParticipantCode VARCHAR(50) DEFAULT '',									--Special Participant ZU5 
		wSpecialParticipantCodeIn VARCHAR(14) DEFAULT '',								--Special Participant ZU5 
		wWinLossCheck VARCHAR(3) DEFAULT 'W,L',											-- W = 客上 L = 客下
		wPlayType varchar(10) DEFAULT '',												-- LIVE, TEL
		wChipCode varchar(500) DEFAULT '',
		wCurrCode varchar(500) DEFAULT ''
	);
	

DECLARE 
@sMthCommCompNo varchar(50) = (Select convert(varchar(5),wCompNo)+',' as 'data()' FROM dbo.fnGetCompRollMode() WHERE wBPlayMthComm = '1' FOR XML PATH(''))		--Manila CompNo
,@sIsCheckChipCurrCompNo varchar(50) = (Select convert(varchar(5),wCompNo)+',' as 'data()' FROM dbo.fnGetCompRollMode() WHERE wBPlayCheckChipCurr = '1' FOR XML PATH(''))
,@sAgentCodeIn VARCHAR(14) = ''																											--原AGENT
,@sAgentCode NVARCHAR(20) = ''																											--原AGENT Code
,@sAgentCName NVARCHAR(100) = ''																										--原AGENT Name
,@sAgentCodeInAgent VARCHAR(14) = 'AGENT'																								--Agent 收佣用 先入為AgentCodeIn 如果偷食或馬尼拉則改為B佣
,@sAgentCodeInAgentParticipant VARCHAR(14) = ''																							--Participant


--,@sAgentCodeIn1_WL_Agent VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_CARD01')							--橙1
--,@sAgentCodeIn2_WL_Agent VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_CARD02')							--橙2
--,@sAgentCodeIn3_WL_AgentV_IOU VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_CARD03')					--橙3
--,@sAgentCodeIn4_WL_Share VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_CARD04')							--橙4
--,@sAgentCodeIn5_WL_Operate VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_CARD05')						--橙5
--,@sAgentCodeIn6_WL_Comp VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_CARD06')							--橙6
--,@sAgentCodeIn7_Comm_Comp VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_CARD07')						--橙7
--,@sAgentCodeIn8_WL_AgentQ_IOU VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_CARD08')					--橙8
--,@sAgentCodeIn9_WL_Agent_Korea VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_CARD09')					--橙9
--,@sAgentCodeIn10_WL_Agent VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_CARD10')						--橙10
,@sAgentCodeIn10_KoreaExChange VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_K_CARD10')					--韓國10
,@sAgentCodeIn11_KoreaExChange VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_K_CARD11')					--韓國11
,@sAgentCodeIn1_AustraliaExChange VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_AUS_CARD1')				--墨1
,@sAgentCodeIn2_AustraliaExChange VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_AUS_CARD2')				--墨2
,@sAgentCodeIn3_AustraliaExChange VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_AUS_CARD3')				--墨3
,@sAgentCodeInB_Comm VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_CARD_BCOMM')							--偷食B佣
,@sAgentCodeIn_ExChangeDiff VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_CARD_EXDIFF')					--海匯1
,@sAgentCodeIn_AA840 VARCHAR(14) = (Select top 1 wAgentCodeIn from mAgent where (wAgentCode = 'AA840' or wAgentCode_Src = 'AA840' or wAgentCode_Old = 'AA840') and wType = 'AGENT') 
,@sAgentCodeIn_ZU5 VARCHAR(14) = (Select top 1 wAgentCodeIn from mAgent where (wAgentCode = 'ZU5' or wAgentCode_Src = 'ZU5' or wAgentCode_Old = 'ZU5') and wType = 'AGENT')
,@sAgentCodeIn_ZZZF24471 VARCHAR(14) = (Select top 1 wAgentCodeIn from mAgent where (wAgentCode = 'ZZZF24471' or wAgentCode_Src = 'ZZZF24471' or wAgentCode_Old = 'ZZZF24471') and wType = 'AGENT') 
,@sAgentCodeIn_VV68 VARCHAR(14) = (Select top 1 wAgentCodeIn from mAgent where (wAgentCode = 'VV68' or wAgentCode_Src = 'VV68' or wAgentCode_Old = 'VV68') and wType = 'AGENT') 
,@sBPoint VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_POINTS_CARD')


,@sRefNo VARCHAR(20)
,@pSettleRealWinLoss NUMERIC(18,4)								-- Agent win loss
,@pCapitalRealWinLoss NUMERIC(18,4)								-- 上下數
,@sCapital NUMERIC(18,4)										-- 本金
,@sStoreLocal_org NUMERIC(18,4) = 0								-- 回存金額
,@sStoreLocal NUMERIC(18,4) = 0									-- 回存金額
,@sCapitalFxRate NUMERIC(12,6) = 1								-- 本金匯率-乘
,@sCapitalFxRateDiv NUMERIC(12,6) = 1							-- 本金匯率-除
,@swIsMaxIOU Char(1) = 'N'										-- 柴
,@sRtnM NUMERIC(18,4) = 0										-- 最大回M金額
,@sRtnCurrCode VARCHAR(3) = ''									-- 回M貨幣
,@sIOUCount NUMERIC(18,4) = 0									-- 回M金額
,@sLocalExChangeRate NUMERIC(18,4) = 0							-- 本地匯率
,@sExChangeDiff NUMERIC(18,4) = 0								-- 匯差率
,@sExChangeDiffAmt NUMERIC(18,4) = 0							-- 匯差金額
,@sIsRetruenHold int											-- Check HOLD -- 是否有凍結存款 綁定B數 > 0 = Yes
,@sLocalCompNo INT												-- 本地COMPNO
,@sLocalCageCodeIn VARCHAR(14)									-- 本地CAGE 
,@sLocalCounter VARCHAR(2)										-- 本地COUNTER
,@sIsStoreLocal Char(1) = 'N'									-- 存本地
,@sCapitalCurrCode VARCHAR(3) = ''								-- 本金貨幣
,@sSettleCurrCode VARCHAR(3) = ''								-- 結算貨幣
,@sGameSite BIGINT = '0'										-- GAME SITE
,@sRolling NUMERIC (18,4) = 0									-- 轉碼數
,@sTmpsCommDiff int												-- 計數用
,@sPaySettle Char(1) = 'N'										-- Manila 股東支付月結佣金
,@sIsSecretPlay Char(1) = 'N'									-- CHECK 偷食
,@sCustomerCName NVARCHAR(100) = ''								-- 客人名稱
,@sCustomerRid	BIGINT = -1										-- 客人ID
,@sLocation	VARCHAR(50)											-- 地區
,@sExchangeCurrCode VARCHAR(3)									-- 存回澳門貨幣
,@sIOURtnDigit INT												-- 回M 致幾多個位
,@sIsDiffRate CHAR(1) = 'N'										-- 股東佣差 唔落B佣
,@sIsEasyBetBPlay CHAR(1) = 'N'									-- 是否好易投B單
,@sRateType CHAR(1) = 'D'										-- 日月RATE
,@sSourceCurrCode VARCHAR(3)									-- 月匯貨幣
,@sSourceFxRate DECIMAL(12,6)									-- 月匯率
,@sSourceFxRateHKD DECIMAL(12,6)								-- 月匯率轉港幣
,@sMthRateSecretPlayTranferBackAmt DECIMAL(18,6) = 0			-- 月匯偷食要轉回澳門
,@sIsHoldStoreMarker CHAR(1) = 'N'								-- HOLD卡出M
,@sIsParticipantRtn CHAR(1) = 'N'								-- 股東佣
,@sIsParticipantHoldMarker CHAR(1) = 'N'						-- 股東凍結


-- #1 Set @sAgentCodeIn, @sAgentCodeInAgent 做原AGENT
-- 如果係馬尼拉, update @sAgentCodeInAgent 做B佣卡
-- 之後再check是否偷食
--SELECT 
--@sAgentCodeIn = bpa.wAgentCodeIn, --原AGENT
--@sAgentCodeInAgent = bpa.wAgentCodeIn
--FROM vwSCMv3_BPlayTranDtl bpd 
--INNER JOIN eSCMv3_BPlayTranAgent bpa 
--ON bpd.wBPlayTranRID = bpa.wBPlayTranRID
--AND bpd.wAgentCodeIn = bpa.wAgentCodeIn
--INNER JOIN mAgent ma ON bpa.wAgentCodeIn = ma.wAgentCodeIn
--WHERE bpd.wBPlayTranRID = @pBPlayTranRID 
--SCM 改成.....柴戶口

SELECT @sAgentCodeIn = mst.wValue, @sAgentCodeInAgent =  mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SCMV3_B_STORE_CARD'
	

---------------------------月結佣金------------------------------
SELECT @sAgentCodeInAgent = @sAgentCodeInB_Comm
FROM vwSCMv3_BPlayTranDtl bpd 
where @sMthCommCompNo LIKE '%' + CAST(bpd.wCompNo as varchar(5)) + '%' 
	and bpd.wBPlayTranRID = @pBPlayTranRID -- #2

---------------------------Update Agent and Participant Account-------------------------
SELECT 
@sAgentCode = ma.wAgentCode,
@sAgentCName = ma.wCName,
@sAgentCodeInAgent = CASE WHEN wRatio + wShareRatio > 0 THEN @sAgentCodeInAgent ELSE @sAgentCodeInB_Comm END, --CHECK 偷食
@sRefNo = bpd.wRefNo, -- Get RefNo
@sCapital = bpd.wCapital,
@sStoreLocal_org = bpd.wStoreLocal,
@sStoreLocal = CASE WHEN bpd.wCapitalCurrCode <> bpd.wSettleCurrCode THEN bpd.wStoreLocal * bpd.wCapitalFxRate / bpd.wCapitalFxRateDiv ELSE bpd.wStoreLocal END , -- 如果本金同結算貨幣唔同...存回金額轉為結算貨幣
@sCapitalFxRate = bpd.wCapitalFxRate,
@sCapitalFxRateDiv = bpd.wCapitalFxRateDiv,
@swIsMaxIOU = bpd.wIsMaxIOU,
@sLocalCompNo = @pCompNo,
@sLocalCageCodeIn = @pCageCodeIn,
@sLocalCounter = @pCounter,
@sIsStoreLocal = bpd.wIsStoreLocal,
@sCapitalCurrCode = bpd.wCapitalCurrCode,
@sSettleCurrCode = bpd.wSettleCurrCode,
@sGameSite = bpd.wGameSite,
@sRolling = bpd.wRolling,
@sPaySettle = bpd.wAgentPaySettle,
@sIsSecretPlay = bpd.wIsSecretPlay,
@sCustomerCName = bpd.wCustCName,
@sCustomerRid = bpd.wCustomerRID,
@sLocation = mc.wLocation,
@sExchangeCurrCode = bpd.wExchangeCurrCode,
@sIOURtnDigit = bpd.wIOURtnDigit,
@sIsDiffRate = bpd.wIsDiffRate,
@sRateType = bpd.wRateType,
@sSourceCurrCode = bpd.wSourceCurrCode
FROM vwSCMv3_BPlayTranDtl bpd 
INNER JOIN eSCMv3_BPlayTranAgent bpa 
ON bpd.wBPlayTranRID = bpa.wBPlayTranRID
AND bpd.wAgentCodeIn = bpa.wAgentCodeIn
INNER JOIN mAgent ma ON bpa.wAgentCodeIn = ma.wAgentCodeIn
LEFT JOIN mCompany mc on mc.wCompNo = bpd.wGameSite
WHERE bpd.wBPlayTranRID = @pBPlayTranRID 

----------------------股東--------------------------------
SELECT 
@sAgentCodeInAgentParticipant = bpa.wAgentCodeIn
,@sIsParticipantRtn = 'Y'
FROM vwSCMv3_BPlayTranDtl bpd 
INNER JOIN eSCMv3_BPlayTranAgent bpa 
ON bpd.wBPlayTranRID = bpa.wBPlayTranRID
AND bpd.wAgentCodeIn != bpa.wAgentCodeIn
AND bpa.wParticipantName not in (N'公司',N'營運')
WHERE bpd.wBPlayTranRID = @pBPlayTranRID 
AND (bpa.wRatio + bpa.wShareRatio) > 0


SELECT @pSettleRealWinLoss = wSettleRealWinLoss,
@pCapitalRealWinLoss = wCapitalRealWinLoss
FROM eSCMv3_BPlayTranSettle 
WHERE wRefNo = @sRefNo 
AND wType = 'CUST'


Update bt SET
wLocalFxRateDiff = bt.wLocalFXRate -1 ,
@sExChangeDiff = bt.wLocalFXRate -1,
@sLocalExChangeRate = bt.wLocalFXRate * Cur.wFxRate
FROM 
eSCMv3_BPlayTran bt 
INNER JOIN eSCMv3_BPlayTranDtl ebtd ON bt.RowID = ebtd.wBPlayTranRID AND ebtd.wSeqNo = bt.wLastSeqNo
INNER JOIN #sCurrList Cur ON ebtd.wCustCurrCode = Cur.wCurr AND Cur.wToCurr = 'HKD'
WHERE bt.wRefNo = @sRefNo AND isnull(bt.wLocalFxRate,0) > 0


--------------------------- #4 Get Chip I to store local ---------------------------
INSERT INTO #TmpChipI_Lst ( RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wRefNo, wCurrCode, wAmount, wDepositor, wCustomerRid )
SELECT 
	ROW_NUMBER() OVER (ORDER BY ect.wRefNo),
	ect.wCompNo, 
	ect.wCageCodeIn, 
	ect.wAgentCodeIn, 
	ect.wRefNo, 
	ect.wCurrCode, 
	ect.wCashChip, 
	ect.wDepositor, 
	ect.wCustomerRid
FROM dbo.eChipTran ect (NOLOCK)
INNER JOIN dbo.eChipTranMapping ectm ON ectm.wChipTranRid = ect.RowID
WHERE ectm.wRefNo = @sRefNo
AND ect.wType = 'I'
AND ect.wTranType = 'CS'
AND ect.wStatus = 'O'
AND ectm.wType = 'BPLAY_B'

SELECT @sStoreLocal = @sStoreLocal + ISNULL(SUM(tcil.wAmount), 0) FROM #TmpChipI_Lst tcil


--------------------------- #5 Check BPlay is EasyBet or not ---------------------------
DECLARE @sEasyBetCount INT = 0
SELECT 
	@sEasyBetCount = COUNT(DISTINCT ettd.wBPlayRefNo)
FROM dbo.eTelebetTran ett	
INNER JOIN dbo.eTelebetTranDtl ettd
	ON ettd.wTelebetTranRid = ett.RowID
WHERE 
	ettd.wBPlayRefNo = @sRefNo

SET @sIsEasyBetBPlay = CASE WHEN ISNULL(@sEasyBetCount, 0) > 0 THEN 'Y' ELSE 'N' END

---------------------------Insert--------------------------- 

INSERT INTO #ExchangeMapping 
SELECT 
RowID
,wLocation
,wLineGrp
,wTranAcDesc
,wTranAgentCode
,wTranAgentCodeIn = CASE 
WHEN wTranAgentCode = '@AgentCodeIn_Capital' THEN @sAgentCodeIn
WHEN wTranAgentCode = '@AgentCodeIn_Comm' THEN @sAgentCodeInAgent
WHEN wTranAgentCode = '@AgentCodeIn_Participant' THEN @sAgentCodeInAgentParticipant
ELSE (Select top 1 wValue from mSysTable where wItemCode = wTranAgentCode) END
,wRecAcDesc
,wRecAgentCode
,wRecAgentCodeIn = CASE 
WHEN wRecAgentCode = '@AgentCodeIn_Capital' THEN @sAgentCodeIn
WHEN wRecAgentCode = '@AgentCodeIn_Comm' THEN @sAgentCodeInAgent
WHEN wRecAgentCode = '@AgentCodeIn_Participant' THEN @sAgentCodeInAgentParticipant
ELSE (Select top 1 wValue from mSysTable where wItemCode = wRecAgentCode) END
,wMonth
,wRole
,wType
,wFmTo
,wCapitalType
,wSpecialAgentCode
,wSpecialAgentCodeIn = CASE 
WHEN ISNULL(wSpecialAgentCode,'') = '' THEN '' 
ELSE (Select top 1 wAgentCodeIn from mAgent where (wAgentCode = wSpecialAgentCode or wAgentCode_Src = wSpecialAgentCode or wAgentCode_Old = wSpecialAgentCode) and wType = 'AGENT') END
,wSpecialParticipantCode
,wSpecialParticipantCodeIn = CASE 
WHEN ISNULL(wSpecialParticipantCode,'') = '' THEN '' 
ELSE (Select top 1 wAgentCodeIn from mAgent where (wAgentCode = wSpecialParticipantCode or wAgentCode_Src = wSpecialParticipantCode or wAgentCode_Old = wSpecialParticipantCode) and wType = 'AGENT') END
,wWinLossCheck
,wPlayType
,wChipCode
,wCurrCode
FROM dbo.mBPlayExchangeMapping

---------------------------Special Replace 公司>營運-------------------------
IF ((Select Count(*) from eSCMv3_BPlayTranAgent where wBPlayTranRID= @pBPlayTranRID and ((wRatio + wShareRatio) > 0) and wParticipantType = 'Operate' AND @sLocation = 'korea') > 0)
BEGIN

	SET @sIsDiffRate = 'N'
	UPDATE #ExchangeMapping SET wTranAgentCode = 'BPLAY_EXCHANGE_CARD05' WHERE wTranAgentCode = 'BPLAY_EXCHANGE_CARD06'
	UPDATE #ExchangeMapping SET wTranAgentCode = 'BPLAY_EXCHANGE_CARD05' WHERE wTranAgentCode = 'BPLAY_EXCHANGE_CARD07'
	UPDATE #ExchangeMapping SET wRecAgentCode = 'BPLAY_EXCHANGE_CARD05' WHERE wRecAgentCode = 'BPLAY_EXCHANGE_CARD06'
	UPDATE #ExchangeMapping SET wRecAgentCode = 'BPLAY_EXCHANGE_CARD05' WHERE wRecAgentCode = 'BPLAY_EXCHANGE_CARD07'

	UPDATE #ExchangeMapping set wTranAgentCodeIn = CASE 
		WHEN wTranAgentCode = '@AgentCodeIn_Capital' THEN @sAgentCodeIn
		WHEN wTranAgentCode = '@AgentCodeIn_Comm' THEN @sAgentCodeInAgent
		WHEN wTranAgentCode = '@AgentCodeIn_Participant' THEN @sAgentCodeInAgentParticipant
		ELSE (Select top 1 wValue from mSysTable where wItemCode = wTranAgentCode) END
		,wRecAgentCodeIn = CASE 
		WHEN wRecAgentCode = '@AgentCodeIn_Capital' THEN @sAgentCodeIn
		WHEN wRecAgentCode = '@AgentCodeIn_Comm' THEN @sAgentCodeInAgent
		WHEN wRecAgentCode = '@AgentCodeIn_Participant' THEN @sAgentCodeInAgentParticipant
		ELSE (Select top 1 wValue from mSysTable where wItemCode = wRecAgentCode) END
	WHERE wTranAgentCode = 'BPLAY_EXCHANGE_CARD05' OR wRecAgentCode = 'BPLAY_EXCHANGE_CARD05'
	
END
ELSE IF ((Select Count(*) from eSCMv3_BPlayTranAgent where wBPlayTranRID= @pBPlayTranRID and ((wRatio + wShareRatio) > 0) and wParticipantType = 'Operate' AND @sLocation IN ('macau','manila','philippines','vietnam','australia','cambodia')) > 0)
BEGIN
	SET @sIsDiffRate = 'N'
	UPDATE #ExchangeMapping SET wTranAgentCode = 'BPLAY_EXCHANGE_CARD02' WHERE wTranAgentCode = 'BPLAY_EXCHANGE_CARD06'
	UPDATE #ExchangeMapping SET wTranAgentCode = 'BPLAY_EXCHANGE_CARD02' WHERE wTranAgentCode = 'BPLAY_EXCHANGE_CARD07'
	UPDATE #ExchangeMapping SET wRecAgentCode = 'BPLAY_EXCHANGE_CARD02' WHERE wRecAgentCode = 'BPLAY_EXCHANGE_CARD06'
	UPDATE #ExchangeMapping SET wRecAgentCode = 'BPLAY_EXCHANGE_CARD02' WHERE wRecAgentCode = 'BPLAY_EXCHANGE_CARD07'

	UPDATE #ExchangeMapping set wTranAgentCodeIn = CASE 
		WHEN wTranAgentCode = '@AgentCodeIn_Capital' THEN @sAgentCodeIn
		WHEN wTranAgentCode = '@AgentCodeIn_Comm' THEN @sAgentCodeInAgent
		WHEN wTranAgentCode = '@AgentCodeIn_Participant' THEN @sAgentCodeInAgentParticipant
		ELSE (Select top 1 wValue from mSysTable where wItemCode = wTranAgentCode) END
		,wRecAgentCodeIn = CASE 
		WHEN wRecAgentCode = '@AgentCodeIn_Capital' THEN @sAgentCodeIn
		WHEN wRecAgentCode = '@AgentCodeIn_Comm' THEN @sAgentCodeInAgent
		WHEN wRecAgentCode = '@AgentCodeIn_Participant' THEN @sAgentCodeInAgentParticipant
		ELSE (Select top 1 wValue from mSysTable where wItemCode = wRecAgentCode) END
	WHERE wTranAgentCode = 'BPLAY_EXCHANGE_CARD02' OR wRecAgentCode = 'BPLAY_EXCHANGE_CARD02'

END

--股東佔成時公司佣直落B佣
IF @sIsParticipantRtn = 'Y'
BEGIN
	UPDATE #ExchangeMapping set wTranAgentCodeIn = CASE 
		WHEN wTranAgentCode = '@AgentCodeIn_Comm' THEN @sAgentCodeInB_Comm 
		ELSE wTranAgentCodeIn END
		,wRecAgentCodeIn = CASE 
		WHEN wRecAgentCode = '@AgentCodeIn_Comm' THEN @sAgentCodeInB_Comm
		ELSE wRecAgentCodeIn END
	WHERE wRole = 'COMP' AND wType = 'COMMISSION' 

END


-- For Return M
DECLARE @sMissingAmt NUMERIC(18,4),@sMissingAmt_org NUMERIC(18,4), @sConvertAmtList_NewOrder INT = 0
Create table #sConvertAmtList
(	
	RowNum int,
	wAgentCodeIn VARCHAR(14),
	wCurrCode VARCHAR(3),
	wStoreType NVARCHAR(20),
	wFxRate NUMERIC(30,10),
	wConvertAmt NUMERIC(18,4),
	wRealConvertAmt NUMERIC(18,4)	
);

INSERT INTO #sConvertAmtList 
VALUES
(1,'','HKD','STORE_C',0,0,0),
(2,'','CNY','STORE_C',0,0,0),
(3,'','PHP','STORE_C',0,0,0),
(4,'','AUD','STORE_C',0,0,0),
(5,'','KRW','STORE_C',0,0,0),
(6,'','USD','STORE_C',0,0,0),
(7,'','HKD','WIN',0,0,0),
(8,'','CNY','WIN',0,0,0),
(9,'','PHP','WIN',0,0,0),
(10,'','AUD','WIN',0,0,0),
(11,'','KRW','WIN',0,0,0),
(12,'','USD','WIN',0,0,0)

------------------------------------------------------------------------------------------

--SELECT * FROM #ExchangeMapping 
--return

-------------------------------------------------------------------------------------------------------------
--Checking Account Exist
IF (@pRtnCode = 0)
BEGIN

	IF EXISTS (SELECT *
	FROM #ExchangeMapping em
	INNER JOIN dbo.mAgent ag1
		ON em.wTranAgentCodeIn = ag1.wAgentCodeIn
			AND ISNULL(em.wTranAgentCodeIn, '') != ''
	WHERE ag1.wAgentCodeIn IS NULL)
	BEGIN
		SET @pRtnCode = 3
		SET @pErrMessage = 'Tran Agnet not Exists'
	END
 
 	IF EXISTS (SELECT *
	FROM #ExchangeMapping em
	INNER JOIN dbo.mAgent ag1
		ON em.wRecAgentCodeIn = ag1.wAgentCodeIn
			AND ISNULL(em.wRecAgentCodeIn, '') != ''
	WHERE ag1.wAgentCodeIn IS NULL)
	BEGIN
		SET @pRtnCode = 3
		SET @pErrMessage = 'Rec Agnet not Exists'
	END 

	IF EXISTS (SELECT *
	FROM #ExchangeMapping em
	INNER JOIN dbo.mAgent ag1
		ON em.wSpecialAgentCodeIn = ag1.wAgentCodeIn
			AND ISNULL(em.wSpecialAgentCodeIn, '') != ''
	WHERE ag1.wAgentCodeIn IS NULL)
	BEGIN
		SET @pRtnCode = 3
		SET @pErrMessage = 'Special Agnet not Exists'
	END


	IF (@sAgentCodeInAgentParticipant != '')
	BEGIN
		IF NOT EXISTS (SELECT * FROM mAgent WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant) 
		BEGIN
			SET @pRtnCode = 3
			SET @pErrMessage = 'PARTICIPANT not Exists'
		END
	END
END
-------------------------------------------------------------------------------------------------------------
--Create Tran Record
IF (@pRtnCode = 0)
BEGIN TRY

--Select Settle Data and assign ID
;WITH cteSettle AS(
SELECT bp.wRefNo
	,bp.wCageCodeIn
	,bp.wGameSite as wCompNo
	,bp.wAgentCodeIn
	,bps.wBPlayAgentCodeIn
	,bps.wParticipantName
	,bps.wRatio as wTllRatio
	,bpa.wRatio
	,bpa.wShareRatio
	,bps.wSettleCommission
	,bps.wSettleRealWinLoss 
	,bps.wSettleDrink
	-- Cal it with out commission
	,bps.wSettleRealWinLoss + CASE WHEN bp.wAgentCodeIn = bps.wBPlayAgentCodeIn THEN bps.wSettleCommission * -1 ELSE bps.wSettleCommission END AS wReal_WL		
	
	-- Cal for Ratio Part win loss								
	,(bps.wSettleRealWinLoss + CASE WHEN bp.wAgentCodeIn = bps.wBPlayAgentCodeIn THEN bps.wSettleCommission * -1 ELSE bps.wSettleCommission END) * CASE WHEN bpa.wRatio = 0 THEN 0 ELSE (bpa.wRatio / bps.wRatio) END AS wRatio_WL		
	
	-- Cal for Share Part win loss
	,(bps.wSettleRealWinLoss + CASE WHEN bp.wAgentCodeIn = bps.wBPlayAgentCodeIn THEN bps.wSettleCommission * -1 ELSE bps.wSettleCommission END) * CASE WHEN bpa.wShareRatio = 0 THEN 0 ELSE (bpa.wShareRatio / bps.wRatio) END AS wShare_WL	
	
	,bps.wCustCurrCode
	,bps.wFxRate
	,CASE WHEN bp.wAgentCodeIn = bps.wBPlayAgentCodeIn THEN 'AGENT' WHEN bps.wParticipantName in (N'公司',N'營運') THEN 'COMP' ELSE 'PARTICIPANT' END AS wRole
	,bps.wDate
	,CONVERT(VARCHAR(2),MONTH(bps.wDate)) AS wSettleMonth
	,ISNULL((SELECT TOP 1 wLineGrp FROM mAgent where wAgentCodeIn = @sAgentCodeIn),'') AS wLineGrp
	,CASE WHEN @swIsMaxIOU = 'Y' THEN 'I' ELSE bp.wCapitalType END AS wCapitalType 
	, mc.wLocation as wLocation
	, CASE 
	 --OP#22400 OFF
	 --WHEN @sAgentCodeIn = @sAgentCodeIn_AA840 and mc.wLocation = 'korea' THEN @sAgentCodeIn_AA840
	 WHEN @sAgentCodeIn = @sAgentCodeIn_ZU5 THEN @sAgentCodeIn_ZU5 
	 WHEN @sAgentCodeIn = @sAgentCodeIn_ZZZF24471 THEN @sAgentCodeIn_ZZZF24471
	 WHEN @sAgentCodeIn = @sAgentCodeIn_VV68 THEN @sAgentCodeIn_VV68
	 ELSE '' END AS wSpecialAgentCodeIn
	, CASE WHEN @sAgentCodeInAgentParticipant = @sAgentCodeIn_ZU5 THEN @sAgentCodeIn_ZU5 
	 WHEN @sAgentCodeInAgentParticipant = @sAgentCodeIn_ZZZF24471 THEN @sAgentCodeIn_ZZZF24471	 
	 ELSE '' END AS wSpecialParticipantCodeIn
	, CASE WHEN @pSettleRealWinLoss < 0 THEN 'L' ELSE 'W' END wWinLossCheck
	, bp.wPlayType
	, bp.wChipCode
FROM vwSCMv3_BPlayTranDtl bp
LEFT JOIN eSCMv3_BPlayTranSettle bps
	ON bp.wBPlayTranRID = bps.wBPlayTranRID
		AND bps.wType = 'COMP'
		AND bps.wParticipantName != N'海外廳'
LEFT JOIN eSCMv3_BPlayTranAgent bpa
	ON bp.wBPlayTranRID = bpa.wBPlayTranRID
		AND bpa.wAgentCodeIn = bps.wBPlayAgentCodeIn
		AND bpa.wParticipantName = bps.wParticipantName
LEFT JOIN mCompany mc on mc.wCompNo = bp.wGameSite
WHERE bp.wBPlayTranRID = @pBPlayTranRID AND bp.wSeqNo = bp.wLastSeqNo)

-- Collect data
SELECT 
	wRefNo,wCageCodeIn,wCompNo,wAgentCodeIn,wBPlayAgentCodeIn,wParticipantName,wTllRatio,wRatio,wShareRatio,wSettleCommission,wSettleDrink,wSettleRealWinLoss ,wReal_WL,wRatio_WL,wShare_WL,wCustCurrCode,wFxRate,wRole,wDate,wSettleMonth

	,CASE 
	WHEN @sMthCommCompNo like '%' + CAST(wCompNo as varchar(5)) + '%' then
		CASE WHEN wLineGrp not in ('V') --OP#13554 OFF Q LINE
		THEN '' ELSE wLineGrp END 
	ELSE
		CASE WHEN 
		wLineGrp not in ('V') --OP#13554 OFF Q LINE
		OR (wRole = 'PARTICIPANT')
		OR (wLocation in ('macau') and wCapitalType = 'C') 
		OR (wLocation in ('macau') and wRole = 'AGENT') --澳門AGENT 唔睇LINE GRP
		THEN '' ELSE wLineGrp END 
	END AS wLineGrp

	,wCapitalType 
	,wLocation
	,wSpecialAgentCodeIn
	,wSpecialParticipantCodeIn
	,wWinLossCheck
	,wPlayType
	,wChipCode
into #TmpCteSettleData
FROM cteSettle cs

--select * from #TmpCteSettleData 
--SELECT * FROM #ExchangeMapping 
--RETURN 

SELECT 
	IDENTITY(INT) AS ID,
	sd.wRefNo,sd.wCageCodeIn,sd.wCompNo,sd.wAgentCodeIn,sd.wBPlayAgentCodeIn,sd.wParticipantName,sd.wTllRatio,sd.wRatio,sd.wShareRatio,sd.wSettleCommission,sd.wSettleDrink,sd.wSettleRealWinLoss
	,sd.wReal_WL,sd.wRatio_WL,sd.wShare_WL,sd.wCustCurrCode,sd.wFxRate,sd.wRole,sd.wDate,sd.wSettleMonth,sd.wLineGrp,sd.wCapitalType,
	em.wTranAgentCodeIn,
	ag1.wAgentCode as wTranAgentCode,
	ag1.wCName as wCName,
	em.wRecAgentCodeIn,
	ag2.wAgentCode as wRecAgentCode,
	em.wMonth ,
	em.wType ,
	em.wFmTo ,
	-- Cal Tran Amt
	CASE 
	WHEN em.wType = 'COMMISSION' THEN sd.wSettleCommission * CASE WHEN em.wFmTo = 'F' THEN -1 ELSE 1 END 
	WHEN em.wType = 'CAPITAL' THEN ABS(sd.wRatio_WL) * 
		CASE WHEN sd.wRatio_WL > 0 THEN 
			CASE WHEN em.wFmTo = 'F' THEN 1 ELSE -1 END 
			ELSE
			CASE WHEN em.wFmTo = 'F' THEN -1 ELSE 1 END
		END 
	WHEN em.wType = 'FREE_COMM' THEN ABS(sd.wShare_WL) * 
		CASE WHEN sd.wShare_WL > 0 THEN 
			CASE WHEN em.wFmTo = 'F' THEN 1 ELSE -1 END 
			ELSE
			CASE WHEN em.wFmTo = 'F' THEN -1 ELSE 1 END
		END 
	END AS wTranAmt
	, sd.wPlayType
	, sd.wChipCode
	, em.wChipCode AS c2
	, em.wCurrCode AS a1
	, sd.wCustCurrCode AS a2
	, em.wRowId
	, em.wCapitalType as z1
	, sd.wSpecialAgentCodeIn
	, em.wSpecialAgentCodeIn AS sa1
	, sd.wSpecialParticipantCodeIn
	, em.wSpecialParticipantCodeIn AS sp1
INTO #TmpSettleData
FROM #TmpCteSettleData AS sd
INNER JOIN #ExchangeMapping AS em
ON sd.wRole = em.wRole
AND sd.wLineGrp = em.wLineGrp 
AND sd.wSpecialAgentCodeIn = em.wSpecialAgentCodeIn
AND sd.wSpecialParticipantCodeIn = em.wSpecialParticipantCodeIn
INNER JOIN mAgent AS ag1
ON em.wTranAgentCodeIn = ag1.wAgentCodeIn
INNER JOIN mAgent AS ag2
ON em.wRecAgentCodeIn = ag2.wAgentCodeIn

-- Filter Month
WHERE em.wMonth LIKE '%,' + sd.wSettleMonth + ',%'
-- Filter CapitalType
AND em.wCapitalType LIKE '%,' + sd.wCapitalType + ',%' 
-- Filter Location
AND em.wLocation LIKE '%' + sd.wLocation + '%' 
-- Filter WinLoss
AND em.wWinLossCheck LIKE '%' + sd.wWinLossCheck + '%' 
-- Filter Commission
AND ((em.wType = 'COMMISSION' AND sd.wSettleCommission > 0 AND @sIsDiffRate = 'N')
-- Filter Capital
OR (em.wType = 'CAPITAL' AND sd.wRatio_WL != 0)
-- Filter Free Comm
OR (em.wType = 'FREE_COMM' AND sd.wShare_WL != 0))
-- Manila Filter
AND (
	(@sIsCheckChipCurrCompNo LIKE '%' + CAST(sd.wCompNo as varchar(5)) + '%' 
	AND em.wChipCode LIKE '%,' + RTRIM(sd.wChipCode) + ',%'
	AND em.wCurrCode LIKE '%' + RTRIM(sd.wCustCurrCode) + '%'
	)
OR (@sIsCheckChipCurrCompNo not LIKE '%' + CAST(sd.wCompNo as varchar(5)) + '%'
	AND em.wChipCode = ''
	AND em.wCurrCode = '')
OR (sd.wLineGrp IN ('V')) --SKIP when V/Q --OP#13554 OFF Q LINE
)
AND em.wType != 'COMMISSION'


----------------COMMISSION 放最後做--------------------
INSERT INTO #TmpSettleData
SELECT 
	sd.wRefNo,sd.wCageCodeIn,sd.wCompNo,sd.wAgentCodeIn,sd.wBPlayAgentCodeIn,sd.wParticipantName,sd.wTllRatio,sd.wRatio,sd.wShareRatio,sd.wSettleCommission,sd.wSettleDrink,sd.wSettleRealWinLoss
	,sd.wReal_WL,sd.wRatio_WL,sd.wShare_WL,sd.wCustCurrCode,sd.wFxRate,sd.wRole,sd.wDate,sd.wSettleMonth,sd.wLineGrp,sd.wCapitalType,
	em.wTranAgentCodeIn,
	ag1.wAgentCode as wTranAgentCode,
	ag1.wCName as wCName,
	em.wRecAgentCodeIn,
	ag2.wAgentCode as wRecAgentCode,
	em.wMonth ,
	em.wType ,
	em.wFmTo ,
	-- Cal Tran Amt
	CASE 
	WHEN em.wType = 'COMMISSION' THEN sd.wSettleCommission * CASE WHEN em.wFmTo = 'F' THEN -1 ELSE 1 END 
	WHEN em.wType = 'CAPITAL' THEN ABS(sd.wRatio_WL) * 
		CASE WHEN sd.wRatio_WL > 0 THEN 
			CASE WHEN em.wFmTo = 'F' THEN 1 ELSE -1 END 
			ELSE
			CASE WHEN em.wFmTo = 'F' THEN -1 ELSE 1 END
		END 
	WHEN em.wType = 'FREE_COMM' THEN ABS(sd.wShare_WL) * 
		CASE WHEN sd.wShare_WL > 0 THEN 
			CASE WHEN em.wFmTo = 'F' THEN 1 ELSE -1 END 
			ELSE
			CASE WHEN em.wFmTo = 'F' THEN -1 ELSE 1 END
		END 
	END AS wTranAmt
	, sd.wPlayType
	, sd.wChipCode
	, em.wChipCode AS c2
	, em.wCurrCode AS a1
	, sd.wCustCurrCode AS a2
	, em.wRowId
	, em.wCapitalType as z1
	, sd.wSpecialAgentCodeIn
	, em.wSpecialAgentCodeIn AS sa1
	, sd.wSpecialParticipantCodeIn
	, em.wSpecialParticipantCodeIn AS sp1
FROM #TmpCteSettleData AS sd
INNER JOIN #ExchangeMapping AS em
ON sd.wRole = em.wRole
AND sd.wLineGrp = em.wLineGrp 
AND sd.wSpecialAgentCodeIn = em.wSpecialAgentCodeIn
AND sd.wSpecialParticipantCodeIn = em.wSpecialParticipantCodeIn
INNER JOIN mAgent AS ag1
ON em.wTranAgentCodeIn = ag1.wAgentCodeIn
INNER JOIN mAgent AS ag2
ON em.wRecAgentCodeIn = ag2.wAgentCodeIn

-- Filter Month
WHERE em.wMonth LIKE '%,' + sd.wSettleMonth + ',%'
-- Filter CapitalType
AND em.wCapitalType LIKE '%,' + sd.wCapitalType + ',%' 
-- Filter Location
AND em.wLocation LIKE '%' + sd.wLocation + '%' 
-- Filter WinLoss
AND em.wWinLossCheck LIKE '%' + sd.wWinLossCheck + '%' 
-- Filter Commission
AND ((em.wType = 'COMMISSION' AND sd.wSettleCommission > 0 AND @sIsDiffRate = 'N')
-- Filter Capital
OR (em.wType = 'CAPITAL' AND sd.wRatio_WL != 0)
-- Filter Free Comm
OR (em.wType = 'FREE_COMM' AND sd.wShare_WL != 0))
-- Manila Filter
AND (
	(@sIsCheckChipCurrCompNo LIKE '%' + CAST(sd.wCompNo as varchar(5)) + '%' 
	AND em.wChipCode LIKE '%,' + RTRIM(sd.wChipCode) + ',%'
	AND em.wCurrCode LIKE '%' + RTRIM(sd.wCustCurrCode) + '%'
	)
OR (@sIsCheckChipCurrCompNo not LIKE '%' + CAST(sd.wCompNo as varchar(5)) + '%'
	AND em.wChipCode = ''
	AND em.wCurrCode = '')
OR (sd.wLineGrp IN ('V')) --SKIP when V/Q --OP#13554 OFF Q LINE
)
AND em.wType = 'COMMISSION'
------------------------------------------------------------------------------------------------------------------------



--OP#1324 偷食積分落B佣卡---------------------------------------
INSERT INTO #TmpSettleData
SELECT 
	wRefNo,
	wCageCodeIn,
	wCompNo,
	wAgentCodeIn,
	wBPlayAgentCodeIn,
	wParticipantName,
	wTllRatio,
	wRatio,
	wShareRatio,
	0 AS wSettleCommission,
	wSettleDrink,
	wSettleRealWinLoss,
	wReal_WL,
	wRatio_WL,
	wShare_WL,
	wCustCurrCode,
	wFxRate,
	wRole,
	wDate,
	wSettleMonth,
	wLineGrp,
	wCapitalType,
	CASE WHEN wTranAgentCodeIn = @sAgentCodeInB_Comm THEN @sBPoint ELSE wTranAgentCodeIn END AS wTranAgentCodeIn,
	CASE WHEN wTranAgentCodeIn = @sAgentCodeInB_Comm THEN N'B分' ELSE wTranAgentCode END AS wTranAgentCode,
	CASE WHEN wTranAgentCodeIn = @sAgentCodeInB_Comm THEN N'B分' ELSE wCName END AS wCName,
	CASE WHEN wRecAgentCodeIn = @sAgentCodeInB_Comm THEN @sBPoint ELSE wRecAgentCodeIn END AS wRecAgentCodeIn,
	CASE WHEN wRecAgentCodeIn = @sAgentCodeInB_Comm THEN N'B分' ELSE wRecAgentCode END AS wRecAgentCode,
	wMonth ,
	'POINTS' AS wType ,
	wFmTo ,
	wSettleDrink * CASE WHEN wTranAmt > 0 THEN 1 ELSE -1 END AS wTranAmt,
	wPlayType,
	wChipCode,
	c2,
	a1,
	a2,
	wRowId,
	z1,
	wSpecialAgentCodeIn,
	sa1,
	wSpecialParticipantCodeIn,
	sp1
FROM #TmpSettleData WHERE wRole = 'PARTICIPANT' AND wType = 'COMMISSION' AND wSettleDrink > 0
-------------------------------------------------------------------------------------------------------------------------------
--for tune speed

PRINT 'start 1.1 ' + FORMAT(GETDATE(),'mm:ss ffffff')
SELECT * INTO #sIOUTran_refno 
FROM eIOUTran WITH (NOLOCK) WHERE 
wBPlayRefNo = @sRefNo

SELECT @sIsHoldStoreMarker = 'Y' FROM #sIOUTran_refno WHERE wRollSource = 'HOLD_STORE'

-------------------------------------------------------------------------------------------------------------------------------
--Get Source FxRate
IF ((SELECT COUNT(DISTINCT wSourceFxRate) FROM #sIOUTran_refno ) > 1 )
BEGIN
	SET @pRtnCode = 5
	SET @pErrMessage = N'借貸單月匯率不一'
END
ELSE
BEGIN
	SELECT TOP 1 @sSourceFxRate = wSourceFxRate FROM #sIOUTran_refno GROUP BY wSourceFxRate
	SELECT TOP 1 @sSourceFxRateHKD = wFxRate FROM #sCurrList scl WHERE scl.wCurr = @sSourceCurrCode AND scl.wToCurr = 'HKD' 
END
-------------------------------------------------------------------------------------------------------------------------------

--SELECT * FROM #TmpSettleData 
--RETURN

-------------------------------------------------------------------------------------------------------------
--Check HOLD -- 是否有凍結存款 綁定B數
SELECT @sIsRetruenHold = COUNT(*) FROM eCapitalTran WHERE wBPlayRefNo = @sRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wCompNo = @sGameSite

-------------------------------------------------------------------------------------------------------------

--------------------- 即差....冇用中...---------------------------

--Get Diff Digit & Diff Base 

DECLARE @sDiffDigit int = 0 , @sDiffBase int = 0
DECLARE @sCommDiff numeric(18,4),@sCommDiffAgent numeric(18,4) = 0,@sCommDiffParticipant numeric(18,4) = 0
--SELECT @sDiffDigit = wDiffDigit, @sDiffBase = wDiffBase FROM fnGetBPlayDiffDigit (@sGameSite)

-------------------------------------------------------------------------------------------------------------
--Special for commission 百位數轉入 DIFF_CARD AGENT

SELECT @sCommDiff = SUM(wTranAmt) FROM #TmpSettleData WHERE wAgentCodeIn = wTranAgentCodeIn


--*****************加入存本地及回M後才計算***********************

-- 總數
Set @sCommDiff = @sCommDiff + isnull(@sStoreLocal ,0)
+ (SELECT isnull(SUM(wAmount),0) FROM eCapitalTran WHERE wBPlayRefNo = @sRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wCompNo = @sGameSite 
AND (@swIsMaxIOU = 'Y' OR @sStoreLocal > 0 )) -- 有存回或柴才用凍單回M

-- 總數化萬位再回M 後才計算差額
Set @sTmpsCommDiff = @sCommDiff - ROUND(@sCommDiff,-4,1)
SET @sCommDiff = ROUND(@sCommDiff,-4,1) - (SELECT isnull(SUM(wAmount - wTotSetAmt),0) FROM #sIOUTran_refno WHERE 
wBPlayRefNo = @sRefNo
AND isnull(wIsVoid,'N') = 'N'
AND wStatus = 'O'
AND wTranType in ('CIO','IO','SO','PO'))

-- 回M 後餘數加入尾數
SET @sCommDiff = CASE WHEN @sCommDiff > 0 THEN @sCommDiff ELSE 0 END + @sTmpsCommDiff

SELECT @sDiffDigit = wDiffDigit
	,@sDiffBase = wDiffBase
	,@sCommDiff = wDiffAmt
FROM fnGetDiffDigitAmt(@sSettleCurrCode, @sCommDiff)

IF (abs(@sCommDiff) > 0 AND abs(@sCommDiff) < @sDiffBase) 
BEGIN

	SET @sCommDiffAgent = @sCommDiff

	IF ((SELECT COUNT(*) FROM #TmpSettleData WHERE wAgentCodeIn = wTranAgentCodeIn AND wType = 'CAPITAL') != 0)
	BEGIN
		UPDATE #TmpSettleData SET wTranAmt = wTranAmt - @sCommDiff
		WHERE wAgentCodeIn = wTranAgentCodeIn AND wType = 'CAPITAL'
				
		INSERT INTO #TmpSettleData
		SELECT 
			wRefNo
			,wCageCodeIn
			,wCompNo
			,wAgentCodeIn
			,wBPlayAgentCodeIn
			,wParticipantName
			,wTllRatio
			,wRatio
			,wShareRatio
			,wSettleCommission
			,wSettleRealWinLoss
			,wReal_WL
			,wRatio_WL
			,wShare_WL
			,wCustCurrCode
			,wFxRate
			,wRole
			,wDate
			,wSettleMonth
			,wLineGrp
			,wCapitalType
			,(SELECT TOP 1 wValue from mSettleInstantSet where wType = 'DIFF_CARD') AS wTranAgentCodeIn
			,(	SELECT wAgentCode
				FROM mAgent ag
				INNER JOIN mSettleInstantSet sis ON 
				ag.wAgentCodeIn = sis.wValue
				WHERE sis.wType = 'DIFF_CARD') AS wTranAgentCode
			,(	SELECT wCName
				FROM mAgent ag
				INNER JOIN mSettleInstantSet sis ON 
				ag.wAgentCodeIn = sis.wValue
				WHERE sis.wType = 'DIFF_CARD') AS wCName
			,wRecAgentCodeIn
			,wRecAgentCode
			,wMonth
			,'Diff'
			,wFmTo
			,@sCommDiff
		FROM #TmpSettleData
		WHERE wAgentCodeIn = wRecAgentCodeIn
			AND wType = 'CAPITAL'
	END
	ELSE
	BEGIN
		-- Check 如果公司沒有佔成
		DECLARE @sTmpRole NVARCHAR(20) = 'COMP'

		IF ((SELECT COUNT(*) FROM #TmpSettleData
		WHERE wAgentCodeIn = wTranAgentCodeIn 
			AND wType = 'COMMISSION' 
			AND wRole = @sTmpRole) = 0 )
		BEGIN
			SET @sTmpRole = 'PARTICIPANT'
		END 

		UPDATE #TmpSettleData SET wTranAmt = wTranAmt - @sCommDiff
		WHERE wAgentCodeIn = wTranAgentCodeIn 
			AND wType = 'COMMISSION' 
			AND wRole = @sTmpRole

		INSERT INTO #TmpSettleData
		SELECT 
			wRefNo
			,wCageCodeIn
			,wCompNo
			,wAgentCodeIn
			,wBPlayAgentCodeIn
			,wParticipantName
			,wTllRatio
			,wRatio
			,wShareRatio
			,wSettleCommission
			,wSettleRealWinLoss
			,wReal_WL
			,wRatio_WL
			,wShare_WL
			,wCustCurrCode
			,wFxRate
			,wRole
			,wDate
			,wSettleMonth
			,wLineGrp
			,wCapitalType
			,(SELECT wValue from mSettleInstantSet where wType = 'DIFF_CARD') AS wTranAgentCodeIn
			,(	SELECT wAgentCode
				FROM mAgent ag
				INNER JOIN mSettleInstantSet sis ON 
				ag.wAgentCodeIn = sis.wValue
				WHERE sis.wType = 'DIFF_CARD') AS wTranAgentCode
			,(	SELECT wCName
				FROM mAgent ag
				INNER JOIN mSettleInstantSet sis ON 
				ag.wAgentCodeIn = sis.wValue
				WHERE sis.wType = 'DIFF_CARD') AS wCName
			,wRecAgentCodeIn
			,wRecAgentCode
			,wMonth
			,'Diff'
			,wFmTo
			,@sCommDiff
		FROM #TmpSettleData
		WHERE wAgentCodeIn = wRecAgentCodeIn
			AND wType = 'COMMISSION'
			AND wRole = @sTmpRole
	END

END

--Select * from #TmpSettleData return;

-------------------------------------------------------------------------------------------------------------
--Special for commission 百位數轉入 DIFF_CARD 股東
SELECT @sCommDiff = ISNULL(SUM(wTranAmt),0) FROM #TmpSettleData WHERE @sAgentCodeInAgentParticipant = wTranAgentCodeIn 

SELECT @sDiffDigit = wDiffDigit
	,@sDiffBase = wDiffBase
	,@sCommDiff = wDiffAmt
FROM fnGetDiffDigitAmt(@sSettleCurrCode, @sCommDiff)

IF (abs(@sCommDiff) > 0 AND abs(@sCommDiff) < @sDiffBase)
BEGIN

	SET @sCommDiffParticipant = @sCommDiff

	IF ((SELECT COUNT(*) FROM #TmpSettleData WHERE @sAgentCodeInAgentParticipant = wTranAgentCodeIn AND wType = 'CAPITAL') != 0)
	BEGIN
		UPDATE #TmpSettleData SET wTranAmt = wTranAmt - @sCommDiff
		WHERE @sAgentCodeInAgentParticipant = wTranAgentCodeIn AND wType = 'CAPITAL'

		INSERT INTO #TmpSettleData
		SELECT wRefNo
			,wCageCodeIn
			,wCompNo
			,wAgentCodeIn
			,wBPlayAgentCodeIn
			,wParticipantName
			,wTllRatio
			,wRatio
			,wShareRatio
			,wSettleCommission
			,wSettleRealWinLoss
			,wReal_WL
			,wRatio_WL
			,wShare_WL
			,wCustCurrCode
			,wFxRate
			,wRole
			,wDate
			,wSettleMonth
			,wLineGrp
			,wCapitalType
			,(SELECT TOP 1 wValue from mSettleInstantSet where wType = 'DIFF_CARD') AS wTranAgentCodeIn
			,(	SELECT wAgentCode
				FROM mAgent ag
				INNER JOIN mSettleInstantSet sis ON 
				ag.wAgentCodeIn = sis.wValue
				WHERE sis.wType = 'DIFF_CARD') AS wTranAgentCode
			,(	SELECT wCName
				FROM mAgent ag
				INNER JOIN mSettleInstantSet sis ON 
				ag.wAgentCodeIn = sis.wValue
				WHERE sis.wType = 'DIFF_CARD') AS wCName
			,wRecAgentCodeIn
			,wRecAgentCode
			,wMonth
			,'Diff'
			,wFmTo
			,@sCommDiff
		FROM #TmpSettleData
		WHERE @sAgentCodeInAgentParticipant = wRecAgentCodeIn
			AND wType = 'CAPITAL'
	END
	ELSE
	BEGIN

	DECLARE @stempType VARCHAR(10) = 'COMMISSION'

		IF ((SELECT COUNT(*) FROM #TmpSettleData WHERE @sAgentCodeInAgentParticipant = wTranAgentCodeIn AND wType = 'COMMISSION') = 0)
		BEGIN
			SET @stempType = 'FREE_COMM'
		END

		UPDATE #TmpSettleData SET wTranAmt = wTranAmt - @sCommDiff
		WHERE @sAgentCodeInAgentParticipant = wTranAgentCodeIn 
			AND wType = @stempType
			
		INSERT INTO #TmpSettleData
		SELECT wRefNo
			,wCageCodeIn
			,wCompNo
			,wAgentCodeIn
			,wBPlayAgentCodeIn
			,wParticipantName
			,wTllRatio
			,wRatio
			,wShareRatio
			,wSettleCommission
			,wSettleRealWinLoss
			,wReal_WL
			,wRatio_WL
			,wShare_WL
			,wCustCurrCode
			,wFxRate
			,wRole
			,wDate
			,wSettleMonth
			,wLineGrp
			,wCapitalType
			,(SELECT wValue from mSettleInstantSet where wType = 'DIFF_CARD') AS wTranAgentCodeIn
			,(	SELECT wAgentCode
				FROM mAgent ag
				INNER JOIN mSettleInstantSet sis ON 
				ag.wAgentCodeIn = sis.wValue
				WHERE sis.wType = 'DIFF_CARD') AS wTranAgentCode
			,(	SELECT wCName
				FROM mAgent ag
				INNER JOIN mSettleInstantSet sis ON 
				ag.wAgentCodeIn = sis.wValue
				WHERE sis.wType = 'DIFF_CARD') AS wCName
			,wRecAgentCodeIn
			,wRecAgentCode
			,wMonth
			,'Diff'
			,wFmTo
			,@sCommDiff
		FROM #TmpSettleData
		WHERE @sAgentCodeInAgentParticipant = wRecAgentCodeIn
			AND wType = @stempType

	END
END



--SELECT @sCommDiff,* FROM #TmpSettleData RETURN
-------------------------------------------------------------------------------------------------------------
-- Checking Balance

--DECLARE @sCheckingBal int = 0

--SELECT @sCheckingBal = COUNT(*)
--FROM (
--	SELECT sd.wTranAgentCodeIn
--		,ag.wStoreNegative
--		--,ab.wCompNo
--		,ab.wCurrCode
--		,ISNULL(SUM(ab.wStoreCashChip),0) + sd.wTranAmt AS wTotSetAmt_Cash
--		--,ISNULL(SUM(ct.wCashChip * CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE - 1 END), 0) + sd.wTranAmt AS wTotSetAmt_Cash
--	FROM dbo.mAgentBal ab

--	INNER JOIN (
--		SELECT wTranAgentCodeIn
--			,wCompNo
--			,wCustCurrCode
--			,SUM(wTranAmt) AS wTranAmt
--		FROM #TmpSettleData
--		GROUP BY wTranAgentCodeIn,wCompNo, wCustCurrCode
--		) sd

--		ON ab.wAgentCodeIn = sd.wTranAgentCodeIn
--		--AND ab.wCompNo = sd.wCompNo
--		AND ab.wCurrCode = sd.wCustCurrCode

--	INNER JOIN mAgent ag
--		ON ab.wAgentCodeIn = ag.wAgentCodeIn

--	GROUP BY sd.wTranAgentCodeIn
--		,ag.wStoreNegative
--		,sd.wTranAmt
--		--,ab.wCompNo
--		,ab.wCurrCode
--	) AS checking
--WHERE wTotSetAmt_Cash < 0
--	AND wStoreNegative = 'N'


----IF More then one return~
--IF (@sCheckingBal > 0)
--BEGIN
--	SET @pRtnCode = 4
--	SET @pErrMessage = N'結存不足'
--END
-------------------------------------------------------------------------------------------------------------

IF (@pRtnCode = 0)
BEGIN

	IF @sBeginTranCount = 0 BEGIN
		BEGIN TRAN
	END
		-- if EasyBet BPlay, clear comm record
		IF (@sIsEasyBetBPlay = 'Y' AND @sIsSecretPlay = 'N') BEGIN
			DELETE ts 
			FROM #TmpSettleData ts
			WHERE ts.wType = 'COMMISSION'
		END		

 		--Set Value
		DECLARE @sLoopCount INT = (SELECT COUNT(*) FROM #TmpSettleData t)
				,@sLoopStart INT = 0
				,@sCurDate DATETIME2 = DATEADD(HOUR,8,GETUTCDATE())
				,@sPeriodCodeIn varchar(14) 
				,@sShiftDate DateTime2
				,@sShift int
				,@sRID bigint
				,@sStartRID bigint = 0
				,@sYearMth varchar(6)
				,@sLoopCount_StoreChip INT = 0
				,@sLoopStart_StoreChip INT = 0
				,@sTranAmt NUMERIC(18,4);


		-- 實際做INSERT
		IF	(@pRunInsert ='Y')
		BEGIN				
		
			-- Update eSCMv3_BPlayTran
			Update eSCMv3_BPlayTran SET wExchangeStatus = 'Y', wUpdDt = @sCurDate, wUpdBy = @pUpdBy WHERE RowID = @pBPlayTranRID
			Update btd SET wUpdDt = @sCurDate, wUpdBy = @pUpdBy FROM eSCMv3_BPlayTran bt INNER JOIN eSCMv3_BPlayTranDtl btd ON bt.RowID = btd.wBPlayTranRID AND bt.wLastSeqNo = btd.wSeqNo WHERE bt.RowID = @pBPlayTranRID

			UPDATE eSCMv3_BPlayExchangeLog SET wGuidGen = @sGuid WHERE wBPlayRefNo = @sRefNo AND wStatus = 'A'
			
			--Update 即差
			UPDATE eSCMv3_BPlayTranSettle SET wDiff = @sCommDiffAgent WHERE wBPlayTranRID = @pBPlayTranRID AND wType = 'COMP' AND wBPlayAgentCodeIn = @sAgentCodeIn
			UPDATE eSCMv3_BPlayTranSettle SET wDiff = @sCommDiffParticipant WHERE wBPlayTranRID = @pBPlayTranRID AND wType = 'COMP' AND wBPlayAgentCodeIn = @sAgentCodeInAgentParticipant

		END
	
		----------------------------------------------------------------------------------------------------------------------------------------
		--Special for Drink

		IF (SELECT COUNT(*) FROM eSCMv3_BPlayTranSettle WHERE wBPlayTranRID = @pBPlayTranRID AND wType = 'COMP' AND wBPlayAgentCodeIn = @sAgentCodeIn AND wCapitalDrink > 0) > 0
		BEGIN
		
			INSERT INTO #ResulteChipTran
				(RowID
				,wTranType
				,wAgentCodeIn
				,wCashChip
				,wRemark
				,wAgentCode
				,wCName
				,wCurrCode
				,wGUID)

			SELECT 9999
				,'CS'
				,ag.wAgentCodeIn
				,wCapitalDrink
				,N'B數單 ' + wRefNo + ' - ' + 
				N'食津轉入' 
				,ag.wAgentCode_Display
				,ag.wCName
				,st.wCustCurrCode
				,''
			FROM eSCMv3_BPlayTranSettle st
			INNER JOIN mAgent ag ON
			st.wBPlayAgentCodeIn = ag.wAgentCodeIn
			WHERE wBPlayTranRID = @pBPlayTranRID 
			AND st.wType = 'COMP' 
			AND wBPlayAgentCodeIn = @sAgentCodeIn 
			AND wCapitalDrink > 0
				
		END

		--SELECT wFmTo,wTranAgentCodeIn,wRecAgentCodeIn,* FROM #TmpSettleData
		----------------------------------------------------------------------------------------------------------------------------------------

		--股東 月匯上下數佣金處理
		SET @sMthRateSecretPlayTranferBackAmt = (SELECT isnull(SUM(wTranAmt),0) FROM #TmpSettleData WHERE wType IN ('CAPITAL','COMMISSION','POINTS','FREE_COMM') AND wTranAgentCodeIn = @sAgentCodeInAgentParticipant)
		
		--股東偷食月匯..上下數/佣金要 扣澳門
		IF (@sRateType = 'M' AND @sMthRateSecretPlayTranferBackAmt < 0)	
		BEGIN
			IF	(@pRunInsert ='Y')
			BEGIN
				--韓國 -扣澳門
				IF (@sGameSite in ('35','42'))
				BEGIN

					----------------------------------扣澳門---------------------------------------------
													 --VS--
					----------------------------------存澳門---------------------------------------------
					
					SET @sXMLStr = '';
																																																																											
					SET @sXMLStr = (SELECT																																																																											 
					(SELECT 
					wMainCompNo	= @pMainCompNo
					,wMainCageCodeIn = @pMainCageCodeIn
					,wMainCounter = @pMainCounter				
					,wCompNo = '95'	
					,wCageCodeIn = (SELECT TOP 1 wCageCodeIn FROM mCage WHERE wCompNo = 95)
					,wCounter = '1'
					,wUpdBy	= @pUpdBy	
					,wAuthBy = @pAuthBy
					,wDepositor	= @sCustomerCName
					,wCustomerRid = @sCustomerRid
					,wIDNo = ''
					,wFuncCd = 'spa.SetBPlayExchange'	
					,wAgentCodeIn

					FROM dbo.mAgent ma WITH (NOLOCK) WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant
					FOR XML RAW('TransferModel'), TYPE) ,
				
					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '1'
					,wTranSeq = '1'
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeInAgentParticipant
					,wTransferTranType = 'FROM'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = '0'
					,wCageCodeIn = ''
					,wCounter = ''
					,wAmount = ABS(@sMthRateSecretPlayTranferBackAmt) * @sSourceFxRate
					,wCurrCode = @sSourceCurrCode 
					,wFxRate = 1
					,wFxRateToHKD = @sSourceFxRateHKD
					,wRefNo = ''

					--,wRemark = N'B數單 ' + @sRefNo + N' - 月匯處理 ' + ma.wAgentCode + N' 轉出 ' + CAST(CONVERT(real,(ABS(@sMthRateSecretPlayTranferBackAmt) * @sSourceFxRate) /10000) AS VARCHAR(50)) + N'萬 ' + @sSourceCurrCode 
					,wRemark = N'' -- By Alfred, #OP19109
					,wSysRemark = N'B數單 ' + @sRefNo + N' - 月匯處理 ' + ma.wAgentCode + N' 轉出 ' + CAST(CONVERT(real,(ABS(@sMthRateSecretPlayTranferBackAmt) * @sSourceFxRate) /10000) AS VARCHAR(50)) + N'萬 ' + @sSourceCurrCode 

					FROM dbo.mAgent ma WITH (NOLOCK) WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '2'
					,wTranSeq = '2'
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeIn11_KoreaExChange 
					,wTransferTranType = 'TO'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = '95'
					,wCageCodeIn = (SELECT TOP 1 wCageCodeIn FROM mCage WHERE wCompNo = 95)
					,wCounter = '1'
					,wAmount = ABS(@sMthRateSecretPlayTranferBackAmt) * @sSourceFxRate
					,wCurrCode = @sSourceCurrCode 
					,wFxRate = 1
					,wFxRateToHKD = @sSourceFxRateHKD
					,wRefNo = ''

					--,wRemark = N'B數單 ' + @sRefNo + ' - ' + ma.wAgentCode + N' 月匯處理 ' + N'韓國11 存入 '
					,wRemark = N'' -- By Alfred, #OP19109
					+ CAST(CONVERT(real,(ABS(@sMthRateSecretPlayTranferBackAmt) * @sSourceFxRate) /10000) AS VARCHAR(50)) + N'萬 ' + @sSourceCurrCode  
					,wSysRemark = N'B數單 ' + @sRefNo + ' - ' + ma.wAgentCode + N' 月匯處理 ' + N'韓國11 存入 ' 
					+ CAST(CONVERT(real,(ABS(@sMthRateSecretPlayTranferBackAmt) * @sSourceFxRate) /10000) AS VARCHAR(50)) + N'萬 ' + @sSourceCurrCode 


					FROM dbo.mAgent ma WITH (NOLOCK) WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					DtlID = '1'
					,wStoreType = 'STORE_C'
					FOR XML RAW('ChipTranDtl'), TYPE), 

					(SELECT 
					DtlID = '2'
					,wStoreType = 'STORE_C'
					FOR XML RAW('ChipTranDtl'), TYPE) 

					FOR XML PATH('DataSet'))

					IF	(@sTestTransferCentre = 'Y')
					BEGIN
						SELECT N'月匯處理1', @sXMLStr
					END   
				
					SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'月匯處理1',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11))  

					exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
 
					IF @pRtnCode > 0 BEGIN
 
						IF	(@sTestTransferCentreError = 'Y')
						BEGIN
							SELECT N'Error 月匯處理1',@sXMLStr
						END
        
						RAISERROR (@pErrMessage, 16, 1);
					END 


					------------------------------------------------------------------------------------------------------------------------
									
					----------------------------------扣當地---------------------------------------------
													 --VS--
					----------------------------------存當地----------------------------------------------

					SET @sXMLStr = '';
																																																																											
					SET @sXMLStr = (SELECT																																																																											 
					(SELECT 
					wMainCompNo	= @pMainCompNo
					,wMainCageCodeIn = @pMainCageCodeIn
					,wMainCounter = @pMainCounter
					,wCompNo = @sLocalCompNo
					,wCageCodeIn = @sLocalCageCodeIn
					,wCounter = @sLocalCounter	
					,wUpdBy	= @pUpdBy	
					,wAuthBy = @pAuthBy
					,wDepositor	= @sCustomerCName
					,wCustomerRid = @sCustomerRid
					,wIDNo = ''
					,wFuncCd = 'spa.SetBPlayExchange'	
					,wAgentCodeIn 

					FROM dbo.mAgent ma WITH (NOLOCK) WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant
					FOR XML RAW('TransferModel'), TYPE) ,
				
					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '1'
					,wTranSeq = '1'
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeIn11_KoreaExChange 
					,wTransferTranType = 'FROM'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = @sLocalCompNo
					,wCageCodeIn = @sLocalCageCodeIn
					,wCounter = @sLocalCounter
					,wAmount = ABS(@sMthRateSecretPlayTranferBackAmt)
					,wCurrCode = @sSettleCurrCode
					,wFxRate = 1
					,wFxRateToHKD = @sSourceFxRate * @sSourceFxRateHKD
					,wRefNo = ''

					--,wRemark = N'B數單 ' + @sRefNo + ' - ' + ma.wAgentCode + N' 月匯處理 ' + N'韓國11' + N' 轉出 ' 
					--+ CAST(CONVERT(real,ABS(@sMthRateSecretPlayTranferBackAmt) /10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
					,wRemark = N'' -- By Alfred, #OP19109					
					,wSysRemark = N'B數單 ' + @sRefNo + ' - ' + ma.wAgentCode + N' 月匯處理 ' + N'韓國11' + N' 轉出 ' 
					+ CAST(CONVERT(real,ABS(@sMthRateSecretPlayTranferBackAmt) /10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
									
					FROM dbo.mAgent ma WITH (NOLOCK) WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '2'
					,wTranSeq = '2'
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeInAgentParticipant
					,wTransferTranType = 'TO'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = @sLocalCompNo
					,wCageCodeIn = @sLocalCageCodeIn
					,wCounter = @sLocalCounter
					,wAmount = ABS(@sMthRateSecretPlayTranferBackAmt)
					,wCurrCode = @sSettleCurrCode
					,wFxRate = 1
					,wFxRateToHKD = @sSourceFxRate * @sSourceFxRateHKD
					,wRefNo = ''

					--,wRemark = N'B數單 ' + @sRefNo + N' - 月匯處理 ' + ma.wAgentCode + N' 存入 ' 
					--+ CAST(CONVERT(real,ABS(@sMthRateSecretPlayTranferBackAmt) / 10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
					,wRemark = N'' -- By Alfred, #OP19109
					,wSysRemark = N'B數單 ' + @sRefNo + N' - 月匯處理 ' + ma.wAgentCode + N' 存入 ' 
					+ CAST(CONVERT(real,ABS(@sMthRateSecretPlayTranferBackAmt) / 10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
					
					FROM dbo.mAgent ma WITH (NOLOCK) WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					DtlID = '1'
					,wStoreType = 'STORE_C'
					FOR XML RAW('ChipTranDtl'), TYPE), 

					(SELECT 
					DtlID = '2'
					,wStoreType = 'STORE_C'
					FOR XML RAW('ChipTranDtl'), TYPE) 

					FOR XML PATH('DataSet'))

					IF	(@sTestTransferCentre = 'Y')
					BEGIN
						SELECT N'月匯處理2', @sXMLStr
					END     

					SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'月匯處理2',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11)) 

					exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
 
					IF @pRtnCode > 0 BEGIN
 
						IF	(@sTestTransferCentreError = 'Y')
						BEGIN
							SELECT N'Error 月匯處理2',@sXMLStr
						END
        
						RAISERROR (@pErrMessage, 16, 1);
					END 				
									
				END	

				--澳洲 -扣澳門
				IF (@sGameSite IN ('31','53'))
				BEGIN
														
					----------------------------------扣澳門---------------------------------------------
													 --VS--
					----------------------------------存澳門---------------------------------------------

					SET @sXMLStr = '';
																																																																											
					SET @sXMLStr = (SELECT																																																																											 
					(SELECT 
					wMainCompNo	= @pMainCompNo
					,wMainCageCodeIn = @pMainCageCodeIn
					,wMainCounter = @pMainCounter
					,wCompNo = '95'	
					,wCageCodeIn = (SELECT TOP 1 wCageCodeIn FROM mCage WHERE wCompNo = 95)
					,wCounter = '1'
					,wUpdBy	= @pUpdBy	
					,wAuthBy = @pAuthBy
					,wDepositor	= @sCustomerCName
					,wCustomerRid = @sCustomerRid
					,wIDNo = ''
					,wFuncCd = 'spa.SetBPlayExchange'	
					,wAgentCodeIn

					FROM dbo.mAgent ma WITH (NOLOCK) WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant
					FOR XML RAW('TransferModel'), TYPE) ,
				
					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '1'
					,wTranSeq = '1'
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeInAgentParticipant
					,wTransferTranType = 'FROM'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = '0'	
					,wCageCodeIn = ''
					,wCounter = ''
					,wAmount = (ABS(@sMthRateSecretPlayTranferBackAmt) * @sSourceFxRate) 
					,wCurrCode = @sExchangeCurrCode 
					,wFxRate = 1
					,wFxRateToHKD = @sSourceFxRateHKD
					,wRefNo = ''

					--,wRemark = N'B數單 ' + @sRefNo + N' - 月匯處理 ' + ma.wAgentCode + N' 轉出 ' 
					--+ CAST(CONVERT(real,(ABS(@sMthRateSecretPlayTranferBackAmt) * @sSourceFxRate) /10000) AS VARCHAR(50)) 
					--+ N'萬 ' + @sExchangeCurrCode 
					,wRemark = N'' -- By Alfred, #OP19109					
					,wSysRemark = N'B數單 ' + @sRefNo + N' - 月匯處理 ' + ma.wAgentCode + N' 轉出 ' 
					+ CAST(CONVERT(real,(ABS(@sMthRateSecretPlayTranferBackAmt) * @sSourceFxRate) /10000) AS VARCHAR(50)) 
					+ N'萬 ' + @sExchangeCurrCode

					FROM dbo.mAgent ma WITH (NOLOCK) WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '2'
					,wTranSeq = '2'
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeIn1_AustraliaExChange
					,wTransferTranType = 'TO'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = '95'	
					,wCageCodeIn = (SELECT TOP 1 wCageCodeIn FROM mCage WHERE wCompNo = 95)
					,wCounter = '1'
					,wAmount = (ABS(@sMthRateSecretPlayTranferBackAmt) * @sSourceFxRate) 
					,wCurrCode = @sExchangeCurrCode 
					,wFxRate = 1
					,wFxRateToHKD = @sSourceFxRateHKD
					,wRefNo = ''

					--,wRemark = N'B數單 ' + @sRefNo + ' - ' + ma.wAgentCode + N' 月匯處理 墨1 存入 ' 
					--+ CAST(CONVERT(real,(ABS(@sMthRateSecretPlayTranferBackAmt) * @sSourceFxRate) /10000) AS VARCHAR(50)) 
					--+ N'萬 ' + @sExchangeCurrCode  
					,wRemark = N'' -- By Alfred, #OP19109
					,wSysRemark = N'B數單 ' + @sRefNo + ' - ' + ma.wAgentCode + N' 月匯處理 墨1 存入 ' 
					+ CAST(CONVERT(real,(ABS(@sMthRateSecretPlayTranferBackAmt) * @sSourceFxRate) /10000) AS VARCHAR(50)) 
					+ N'萬 ' + @sExchangeCurrCode 										 

					FROM dbo.mAgent ma WITH (NOLOCK) WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					DtlID = '1'
					,wStoreType = 'STORE_C'
					FOR XML RAW('ChipTranDtl'), TYPE), 

					(SELECT 
					DtlID = '2'
					,wStoreType = 'STORE_C'
					FOR XML RAW('ChipTranDtl'), TYPE) 

					FOR XML PATH('DataSet'))

					IF	(@sTestTransferCentre = 'Y')
					BEGIN
						SELECT N'月匯處理1', @sXMLStr
					END   
				
					SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'月匯處理1',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11))  

					exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
 
					IF @pRtnCode > 0 BEGIN
 
						IF	(@sTestTransferCentreError = 'Y')
						BEGIN
							SELECT N'Error 月匯處理1',@sXMLStr
						END
        
						RAISERROR (@pErrMessage, 16, 1);
					END 


					------------------------------------------------------------------------------------------------------------------------
				
					----------------------------------扣當地---------------------------------------------
													 --VS--
					----------------------------------存當地----------------------------------------------

					SET @sXMLStr = '';
																																																																											
					SET @sXMLStr = (SELECT																																																																											 
					(SELECT 
					wMainCompNo	= @pMainCompNo
					,wMainCageCodeIn = @pMainCageCodeIn
					,wMainCounter = @pMainCounter
					,wCompNo = @sLocalCompNo
					,wCageCodeIn = @sLocalCageCodeIn
					,wCounter = @sLocalCounter 	
					,wUpdBy	= @pUpdBy	
					,wAuthBy = @pAuthBy
					,wDepositor	= @sCustomerCName
					,wCustomerRid = @sCustomerRid
					,wIDNo = ''
					,wFuncCd = 'spa.SetBPlayExchange'	
					,wAgentCodeIn

					FROM dbo.mAgent ma WITH (NOLOCK) WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant
					FOR XML RAW('TransferModel'), TYPE) ,
				
					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '1'
					,wTranSeq = '1'
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeIn1_AustraliaExChange
					,wTransferTranType = 'FROM'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = @sLocalCompNo
					,wCageCodeIn = @sLocalCageCodeIn
					,wCounter = @sLocalCounter
					,wAmount = ABS(@sMthRateSecretPlayTranferBackAmt)
					,wCurrCode = @sSettleCurrCode
					,wFxRate = 1
					,wFxRateToHKD = @sSourceFxRate * @sSourceFxRateHKD
					,wRefNo = ''

					--,wRemark = N'B數單 ' + @sRefNo + ' - ' + ma.wAgentCode + N' 月匯處理 墨1 轉出 ' + CAST(CONVERT(real,ABS(@sMthRateSecretPlayTranferBackAmt) /10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
					,wRemark = N'' -- By Alfred, #OP19109
					,wSysRemark = N'B數單 ' + @sRefNo + ' - ' + ma.wAgentCode + N' 月匯處理 墨1 轉出 ' + CAST(CONVERT(real,ABS(@sMthRateSecretPlayTranferBackAmt) /10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode

					FROM dbo.mAgent ma WITH (NOLOCK) WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '2'
					,wTranSeq = '2'
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeInAgentParticipant 
					,wTransferTranType = 'TO'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = @sLocalCompNo
					,wCageCodeIn = @sLocalCageCodeIn
					,wCounter = @sLocalCounter
					,wAmount = ABS(@sMthRateSecretPlayTranferBackAmt)
					,wCurrCode = @sSettleCurrCode
					,wFxRate = 1
					,wFxRateToHKD = @sSourceFxRate * @sSourceFxRateHKD
					,wRefNo = ''

					--,wRemark = N'B數單 ' + @sRefNo + N' - 月匯處理 ' + ma.wAgentCode + N' 存入' + CAST(CONVERT(real,ABS(@sMthRateSecretPlayTranferBackAmt) / 10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
					,wRemark = N'' -- By Alfred, #OP19109
					,wSysRemark = N'B數單 ' + @sRefNo + N' - 月匯處理 ' + ma.wAgentCode + N' 存入 ' + CAST(CONVERT(real,ABS(@sMthRateSecretPlayTranferBackAmt) / 10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode

					FROM dbo.mAgent ma WITH (NOLOCK) WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant
					FOR XML RAW('TransferModelDtl'), TYPE),

					(SELECT 
					DtlID = '1'
					,wStoreType = 'STORE_C'
					FOR XML RAW('ChipTranDtl'), TYPE), 

					(SELECT 
					DtlID = '2'
					,wStoreType = 'STORE_C'
					FOR XML RAW('ChipTranDtl'), TYPE) 

					FOR XML PATH('DataSet'))

					IF	(@sTestTransferCentre = 'Y')
					BEGIN
						SELECT N'月匯處理2', @sXMLStr
					END     

					SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'月匯處理2',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11)) 

					exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
 
					IF @pRtnCode > 0 BEGIN
 
						IF	(@sTestTransferCentreError = 'Y')
						BEGIN
							SELECT N'Error 月匯處理2',@sXMLStr
						END
        
						RAISERROR (@pErrMessage, 16, 1);
					END 
								
				END
			END 
			ELSE
			BEGIN 
				--韓國 -扣澳門
				IF (@sGameSite in ('35','42'))
				BEGIN

					----------------------------------扣澳門---------------------------------------------
				
					INSERT INTO #ResulteChipTran
					(RowID
					,wTranType
					,wAgentCodeIn
					,wCashChip
					,wRemark
					,wAgentCode
					,wCName
					,wCurrCode
					,wGUID)
					SELECT 
					-7004
					,'CR'
					,@sAgentCodeInAgentParticipant
					,ABS(@sMthRateSecretPlayTranferBackAmt) * @sSourceFxRate
					,N'B數單 ' + @sRefNo + N' - 月匯處理 ' + ma.wAgentCode + N' 轉出 ' 
					+ CAST(CONVERT(real,(ABS(@sMthRateSecretPlayTranferBackAmt) * @sSourceFxRate) /10000) AS VARCHAR(50)) + N'萬 ' + @sExchangeCurrCode 
					,ma.wAgentCode
					,ma.wCName
					,@sExchangeCurrCode
					,''
					FROM dbo.mAgent ma WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant

					INSERT INTO #ResulteChipTran
					(RowID
					,wTranType
					,wAgentCodeIn
					,wCashChip
					,wRemark
					,wAgentCode
					,wCName
					,wCurrCode
					,wGUID)
					SELECT 
					-7003
					,'CS'
					,@sAgentCodeIn11_KoreaExChange
					,ABS(@sMthRateSecretPlayTranferBackAmt) * @sSourceFxRate
					,N'B數單 ' + @sRefNo + ' - ' + ma.wAgentCode + N' 月匯處理 ' + N'韓國11' 
					+ N' 存入 ' + CAST(CONVERT(real,(ABS(@sMthRateSecretPlayTranferBackAmt) * @sSourceFxRate) /10000) AS VARCHAR(50)) + N'萬 ' 
					+ @sExchangeCurrCode 

					,N'韓國11' 
					,N'韓國11'
					,@sExchangeCurrCode
					,''
					FROM dbo.mAgent ma WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant

					----------------------------------存當地---------------------------------------------
						
					INSERT INTO #ResulteChipTran
					(RowID
					,wTranType
					,wAgentCodeIn
					,wCashChip
					,wRemark
					,wAgentCode
					,wCName
					,wCurrCode
					,wGUID)
					SELECT 
					-7002
					,'CR'
					,@sAgentCodeIn11_KoreaExChange 
					,ABS(@sMthRateSecretPlayTranferBackAmt)
					,N'B數單 ' + @sRefNo + ' - ' + ma.wAgentCode + N' 月匯處理 ' + N'韓國11' 
					+ N' 轉出 ' + CAST(CONVERT(real,ABS(@sMthRateSecretPlayTranferBackAmt) /10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
					,N'韓國11'
					,N'韓國11' 
					,@sSettleCurrCode
					,''
					FROM dbo.mAgent ma WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant

					INSERT INTO #ResulteChipTran
					(RowID
					,wTranType
					,wAgentCodeIn
					,wCashChip
					,wRemark
					,wAgentCode
					,wCName
					,wCurrCode
					,wGUID)
					SELECT 
					-7001
					,'CS'
					,@sAgentCodeInAgentParticipant
					,ABS(@sMthRateSecretPlayTranferBackAmt)
					,N'B數單 ' + @sRefNo + N' - 月匯處理 ' + ma.wAgentCode + N' 存入 ' + CAST(CONVERT(real,ABS(@sMthRateSecretPlayTranferBackAmt) / 10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
					,ma.wAgentCode
					,ma.wCName
					,@sSettleCurrCode
					,''
					FROM dbo.mAgent ma WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant

				END 

				--澳洲 -扣澳門
				IF (@sGameSite IN ('31','53'))
				BEGIN

					----------------------------------扣澳門---------------------------------------------
				
					INSERT INTO #ResulteChipTran
					(RowID
					,wTranType
					,wAgentCodeIn
					,wCashChip
					,wRemark
					,wAgentCode
					,wCName
					,wCurrCode
					,wGUID)
					SELECT 
					-7004
					,'CR'
					,@sAgentCodeInAgentParticipant
					,ABS(@sMthRateSecretPlayTranferBackAmt) * @sSourceFxRate
					,N'B數單 ' + @sRefNo + N' - 月匯處理 ' + ma.wAgentCode + N' 轉出 ' 
					+ CAST(CONVERT(real,(ABS(@sMthRateSecretPlayTranferBackAmt) * @sSourceFxRate) /10000) AS VARCHAR(50)) + N'萬 ' + @sExchangeCurrCode 
					,ma.wAgentCode
					,ma.wCName
					,@sExchangeCurrCode
					,''
					FROM dbo.mAgent ma WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant

					INSERT INTO #ResulteChipTran
					(RowID
					,wTranType
					,wAgentCodeIn
					,wCashChip
					,wRemark
					,wAgentCode
					,wCName
					,wCurrCode
					,wGUID)
					SELECT 
					-7003
					,'CS'
					,@sAgentCodeIn1_AustraliaExChange 
					,ABS(@sMthRateSecretPlayTranferBackAmt) * @sSourceFxRate
					,N'B數單 ' + @sRefNo + ' - ' + ma.wAgentCode + N' 月匯處理 墨1' 
					+ N' 存入 ' + CAST(CONVERT(real,(ABS(@sMthRateSecretPlayTranferBackAmt) * @sSourceFxRate) /10000) AS VARCHAR(50)) + N'萬 ' 
					+ @sExchangeCurrCode 

					,N'墨1'
					,N'墨1' 
					,@sExchangeCurrCode
					,''
					FROM dbo.mAgent ma WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant

					----------------------------------存當地---------------------------------------------
						
					INSERT INTO #ResulteChipTran
					(RowID
					,wTranType
					,wAgentCodeIn
					,wCashChip
					,wRemark
					,wAgentCode
					,wCName
					,wCurrCode
					,wGUID)
					SELECT 
					-7002
					,'CR'
					,@sAgentCodeIn1_AustraliaExChange
					,ABS(@sMthRateSecretPlayTranferBackAmt)
					,N'B數單 ' + @sRefNo + ' - ' + ma.wAgentCode + N' 月匯處理 墨1' 
					+ N' 轉出 ' + CAST(CONVERT(real,ABS(@sMthRateSecretPlayTranferBackAmt) /10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
					,N'墨1' 
					,N'墨1' 
					,@sSettleCurrCode
					,''
					FROM dbo.mAgent ma WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant

					INSERT INTO #ResulteChipTran
					(RowID
					,wTranType
					,wAgentCodeIn
					,wCashChip
					,wRemark
					,wAgentCode
					,wCName
					,wCurrCode
					,wGUID)
					SELECT 
					-7001
					,'CS'
					,@sAgentCodeInAgentParticipant
					,ABS(@sMthRateSecretPlayTranferBackAmt)
					,N'B數單 ' + @sRefNo + N' - 月匯處理 ' + ma.wAgentCode + N' 存入 ' + CAST(CONVERT(real,ABS(@sMthRateSecretPlayTranferBackAmt) / 10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
					,ma.wAgentCode
					,ma.wCName
					,@sSettleCurrCode
					,''
					FROM dbo.mAgent ma WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant

				END 
			END 
		END


		----------------------------------------------------------------------------------------------------------------------------------------

		--Start Insert
	
		-- Get last SeqNo For insert eChipTran
		declare @sSeqNo int;
		select @sSeqNo = MAX(wSeqNo) FROM vwSCMv3_BPlayTranDtl WHERE wBPlayTranRID = @pBPlayTranRID

		-- 存回金額
		IF	(@pRunInsert ='Y')
		BEGIN
 
			--本地存款 (澳門沒有強制, 海外必需要存回本地, 另韓國可經用韓11 存回澳門)
			--如果存回大過本金,要分兩次存入,第二次為WIN @sStoreLocal, @sCapital
			IF (@sStoreLocal > 0)
			BEGIN
				
				-- #4 存單存回 (B單暫存)
				SET @sLoopStart_StoreChip = 0;
				SELECT @sLoopCount_StoreChip = COUNT(*) FROM #TmpChipI_Lst tcil WHERE tcil.wAmount > 0;
				
				WHILE (@sLoopStart_StoreChip < @sLoopCount_StoreChip)
				BEGIN 
					SET @sXMLStr = '';
																																																																											
					SET @sXMLStr = (SELECT																																																																											 
					(SELECT 
					wMainCompNo	= @pMainCompNo
					,wMainCageCodeIn = @pMainCageCodeIn
					,wMainCounter = @pMainCounter
					,wCompNo = @sLocalCompNo
					,wCageCodeIn = @sLocalCageCodeIn
					,wCounter = @sLocalCounter 	
					,wUpdBy	= @pUpdBy	
					,wAuthBy = @pAuthBy
					,wDepositor	= tcil.wDepositor
					,wCustomerRid = tcil.wCustomerRid
					,wIDNo = ''
					,wFuncCd = 'spa.SetBPlayExchange'	
					,wAgentCodeIn = @sAgentCodeIn					
					FROM #TmpChipI_Lst tcil
					WHERE tcil.RowID = (@sLoopStart_StoreChip + 1) FOR XML RAW('TransferModel'), TYPE) ,
				
					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '1'
					,wTranSeq = '1'
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeIn
					,wTransferTranType = 'FROM'
					,wTransferType = 'CHIP'
					,wType = 'I'
					,wCompNo = tcil.wCompNo
					,wCageCodeIn = tcil.wCageCodeIn
					,wCounter = @sLocalCounter
					,wAmount = tcil.wAmount
					,wCurrCode = tcil.wCurrCode
					,wFxRate = 1
					,wFxRateToHKD = ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = tcil.wCurrCode AND cl.wToCurr = 'HKD'),'1')
					,wRefNo = tcil.wRefNo

					--,wRemark = CASE WHEN @sIsSecretPlay = 'Y' THEN N'提取存單編號 ' + tcil.wRefNo + ' ' + CAST(CONVERT(real,tcil.wAmount/10000) AS VARCHAR(50)) + N'萬'
					--ELSE N'B數單 '+@sRefNo+' - ' + N' 提取存單編號 ' + tcil.wRefNo + ' ' + CAST(CONVERT(real,tcil.wAmount/10000) AS VARCHAR(50)) + N'萬' END
					,wRemark = N'' -- By Alfred, #OP19109
					,wSysRemark = N'B數單 '+@sRefNo+' - ' + N' 提取存單編號 ' + tcil.wRefNo + ' ' + CAST(CONVERT(real,tcil.wAmount/10000) AS VARCHAR(50)) + N'萬'

					FROM #TmpChipI_Lst tcil
					WHERE tcil.RowID = (@sLoopStart_StoreChip + 1) FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '2'
					,wTranSeq = '2'
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeIn
					,wTransferTranType = 'TO'
					,wTransferType = 'CASH'
					,wType = 'NNCHIP'
					,wCompNo = @sLocalCompNo
					,wCageCodeIn = @sLocalCageCodeIn
					,wCounter = @sLocalCounter
					,wAmount = tcil.wAmount
					,wCurrCode = tcil.wCurrCode
					,wFxRate = 1
					,wFxRateToHKD = ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = tcil.wCurrCode AND cl.wToCurr = 'HKD'),1)
					,wRefNo = wRefNo

					--,wRemark = CASE WHEN @sIsSecretPlay = 'Y' THEN N'提取存單編號 ' + tcil.wRefNo + ' ' + CAST(CONVERT(real,tcil.wAmount/10000) AS VARCHAR(50)) + N'萬'
					--ELSE N'B數單 '+@sRefNo+' - ' + N' 提取存單編號 ' + tcil.wRefNo + ' ' + CAST(CONVERT(real,tcil.wAmount/10000) AS VARCHAR(50)) + N'萬' END
					,wRemark = N'' -- By Alfred, #OP19109
					,wSysRemark = N'B數單 '+@sRefNo+' - ' + N' 提取存單編號 ' + tcil.wRefNo + ' ' + CAST(CONVERT(real,tcil.wAmount/10000) AS VARCHAR(50)) + N'萬'

					FROM #TmpChipI_Lst tcil
					WHERE tcil.RowID = (@sLoopStart_StoreChip + 1) FOR XML RAW('TransferModelDtl'), TYPE), 
							
					(SELECT 
					DtlID = '1'
					,wStoreType = 'STORE_C'
					,wTtlAmt = tcil.wAmount 
					FROM #TmpChipI_Lst tcil
					WHERE tcil.RowID = (@sLoopStart_StoreChip + 1)
					FOR XML RAW('ChipTranDtl'), TYPE) 

					FOR XML PATH('DataSet'))

					IF	(@sTestTransferCentre = 'Y')
					BEGIN
						SELECT N'提取存單', @sXMLStr
					END     

					SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'提取存單',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11))

					exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
 
					IF @pRtnCode > 0 BEGIN
        
						IF	(@sTestTransferCentreError = 'Y')
						BEGIN
							SELECT N'Error 提取存單',@sXMLStr
						END 
        
						RAISERROR (@pErrMessage, 16, 1);
					END

					SET @sLoopStart_StoreChip = @sLoopStart_StoreChip + 1;
				END

				-- 存本地
				DECLARE @sStoreLocal_Store NUMERIC(18,4) = 0,@sStoreLocal_WIN NUMERIC(18,4) = 0

				SET @sStoreLocal_Store = CASE WHEN @sStoreLocal <= @sCapital THEN ABS(@sStoreLocal) ELSE @sCapital END
				SET @sStoreLocal_WIN = CASE WHEN @sStoreLocal <= @sCapital THEN 0 ELSE @sStoreLocal - @sCapital END 

				SET @sXMLStr = '';
																																																																											
				SET @sXMLStr = (SELECT																																																																											 
				(SELECT 
				wMainCompNo	= @pMainCompNo
				,wMainCageCodeIn = @pMainCageCodeIn
				,wMainCounter = @pMainCounter
				,wCompNo = @sLocalCompNo
				,wCageCodeIn = @sLocalCageCodeIn
				,wCounter = @sLocalCounter 	
				,wUpdBy	= @pUpdBy	
				,wAuthBy = @pAuthBy
				,wDepositor	= @sCustomerCName
				,wCustomerRid = @sCustomerRid
				,wIDNo = ''
				,wFuncCd = 'spa.SetBPlayExchange'	
				,wAgentCodeIn = @sAgentCodeIn
				FROM dbo.eSCMv3_BPlayTran bt
				INNER JOIN dbo.eSCMv3_BPlayTranDtl btd
					ON bt.RowID = btd.wBPlayTranRID
						AND btd.wSeqNo = @sSeqNo
						AND wBPlayTranRID = @pBPlayTranRID
				WHERE bt.wStoreLocal > 0 FOR XML RAW('TransferModel'), TYPE) ,
				
				(SELECT 
				RunData = 'Y'					
				,TranID = '1'
				,DtlID = '1'
				,wTranSeq = '1'
				,RowID = 0
				,wAgentCodeIn = @sAgentCodeIn
				,wTransferTranType = 'FROM'
				,wTransferType = 'CASH'
				,wType = 'CASH'
				,wCompNo = 0
				,wCageCodeIn = ''
				,wCounter = ''
				,wAmount = @sStoreLocal_Store
				,wCurrCode = wCustCurrCode
				,wFxRate = 1
				,wFxRateToHKD = ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode AND cl.wToCurr = 'HKD'),'1')
				,wRefNo = wRefNo

				--,wRemark = CASE WHEN @sIsSecretPlay = 'Y' THEN N'完場存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬' 
				--ELSE N'B數單 '+@sRefNo+' - ' + @sAgentCode + N' 存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬 (存本地) ' END
				,wRemark = N'' -- By Alfred, #OP19109
				,wSysRemark = N'B數單 '+@sRefNo+' - ' + @sAgentCode + N' 存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬 (存本地) '

				FROM dbo.eSCMv3_BPlayTran bt
				INNER JOIN dbo.eSCMv3_BPlayTranDtl btd
					ON bt.RowID = btd.wBPlayTranRID
						AND btd.wSeqNo = @sSeqNo
						AND wBPlayTranRID = @pBPlayTranRID
				WHERE bt.wStoreLocal > 0 FOR XML RAW('TransferModelDtl'), TYPE), 

				(SELECT 
				RunData = 'Y'					
				,TranID = '1'
				,DtlID = '2'
				,wTranSeq = '2'
				,RowID = 0
				,wAgentCodeIn = @sAgentCodeIn
				,wTransferTranType = 'TO'
				,wTransferType = 'CHIP'
				,wType = 'B'
				,wCompNo = @sLocalCompNo
				,wCageCodeIn = @sLocalCageCodeIn
				,wCounter = @sLocalCounter
				,wAmount = @sStoreLocal_Store
				,wCurrCode = wCustCurrCode
				,wFxRate = 1
				,wFxRateToHKD = ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode AND cl.wToCurr = 'HKD'),1)
				,wRefNo = wRefNo

				--,wRemark = CASE WHEN @sIsSecretPlay = 'Y' THEN N'完場存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬' 
				--ELSE N'B數單 '+@sRefNo+' - ' + @sAgentCode + N' 存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬 (存本地) ' END
				,wRemark = N'' -- By Alfred, #OP19109
				,wSysRemark = N'B數單 '+@sRefNo+' - ' + @sAgentCode + N' 存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬 (存本地) '

				FROM dbo.eSCMv3_BPlayTran bt
				INNER JOIN dbo.eSCMv3_BPlayTranDtl btd
					ON bt.RowID = btd.wBPlayTranRID
						AND btd.wSeqNo = @sSeqNo
						AND wBPlayTranRID = @pBPlayTranRID
				WHERE bt.wStoreLocal > 0 FOR XML RAW('TransferModelDtl'), TYPE), 
							
				(SELECT 
				DtlID = '2'
				,wStoreType = 'STORE_C'
				FOR XML RAW('ChipTranDtl'), TYPE) 

				FOR XML PATH('DataSet'))

				IF	(@sTestTransferCentre = 'Y')
				BEGIN
					SELECT N'本地存款', @sXMLStr
				END     

				SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'本地存款 Store',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11))

				exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
 
				IF @pRtnCode > 0 BEGIN
        
					IF	(@sTestTransferCentreError = 'Y')
					BEGIN
						SELECT N'Error 本地存款',@sXMLStr
					END 
        
					RAISERROR (@pErrMessage, 16, 1);
				END 
 
				--存入WIN-----------------------------------------------------------------------------------------------------------------------------------------------------
				   
				IF (@sStoreLocal_WIN > 0)
				BEGIN

					SET @sXMLStr = '';
																																																																											
					SET @sXMLStr = (SELECT																																																																											 
					(SELECT 
					wMainCompNo	= @pMainCompNo
					,wMainCageCodeIn = @pMainCageCodeIn
					,wMainCounter = @pMainCounter
					,wCompNo = @sLocalCompNo
					,wCageCodeIn = @sLocalCageCodeIn
					,wCounter = @sLocalCounter 	
					,wUpdBy	= @pUpdBy	
					,wAuthBy = @pAuthBy
					,wDepositor	= @sCustomerCName
					,wCustomerRid = @sCustomerRid
					,wIDNo = ''
					,wFuncCd = 'spa.SetBPlayExchange'	
					,wAgentCodeIn = @sAgentCodeIn
					FROM dbo.eSCMv3_BPlayTran bt
					INNER JOIN dbo.eSCMv3_BPlayTranDtl btd
						ON bt.RowID = btd.wBPlayTranRID
							AND btd.wSeqNo = @sSeqNo
							AND wBPlayTranRID = @pBPlayTranRID
					WHERE bt.wStoreLocal > 0 FOR XML RAW('TransferModel'), TYPE) ,
				
					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '1'
					,wTranSeq = '1'
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeIn
					,wTransferTranType = 'FROM'
					,wTransferType = 'CASH'
					,wType = 'CASH'
					,wCompNo = 0
					,wCageCodeIn = ''
					,wCounter = ''
					,wAmount = @sStoreLocal_WIN
					,wCurrCode = wCustCurrCode
					,wFxRate = 1
					,wFxRateToHKD = ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode AND cl.wToCurr = 'HKD'),'1')
					,wRefNo = wRefNo

					--,wRemark = CASE WHEN @sIsSecretPlay = 'Y' THEN N'完場存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬' 
					--ELSE N'B數單 '+@sRefNo+' - ' + @sAgentCode + N' 存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬 (存本地) ' END
					,wRemark = N'' -- By Alfred, #OP19109
					,wSysRemark = N'B數單 '+@sRefNo+' - ' + @sAgentCode + N' 存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬 (存本地) '

					FROM dbo.eSCMv3_BPlayTran bt
					INNER JOIN dbo.eSCMv3_BPlayTranDtl btd
						ON bt.RowID = btd.wBPlayTranRID
							AND btd.wSeqNo = @sSeqNo
							AND wBPlayTranRID = @pBPlayTranRID
					WHERE bt.wStoreLocal > 0 FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '2'
					,wTranSeq = '2'
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeIn
					,wTransferTranType = 'TO'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = @sLocalCompNo
					,wCageCodeIn = @sLocalCageCodeIn
					,wCounter = @sLocalCounter
					,wAmount = @sStoreLocal_WIN
					,wCurrCode = wCustCurrCode
					,wFxRate = 1
					,wFxRateToHKD = ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode AND cl.wToCurr = 'HKD'),1)
					,wRefNo = wRefNo

					--,wRemark = CASE WHEN @sIsSecretPlay = 'Y' THEN N'完場存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬' 
					--ELSE N'B數單 '+@sRefNo+' - ' + @sAgentCode + N' 存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬 (存本地) ' END
					,wRemark = N'' -- By Alfred, #OP19109
					,wSysRemark = N'B數單 '+@sRefNo+' - ' + @sAgentCode + N' 存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬 (存本地) '

					FROM dbo.eSCMv3_BPlayTran bt
					INNER JOIN dbo.eSCMv3_BPlayTranDtl btd
						ON bt.RowID = btd.wBPlayTranRID
							AND btd.wSeqNo = @sSeqNo
							AND wBPlayTranRID = @pBPlayTranRID
					WHERE bt.wStoreLocal > 0 FOR XML RAW('TransferModelDtl'), TYPE), 
							
					(SELECT 
					DtlID = '2'
					,wStoreType = 'WIN'
					FOR XML RAW('ChipTranDtl'), TYPE) 

					FOR XML PATH('DataSet'))

					IF	(@sTestTransferCentre = 'Y')
					BEGIN
						SELECT N'本地存款', @sXMLStr
					END     

					SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'本地存款 Win',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11))

					exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
 
					IF @pRtnCode > 0 BEGIN
        
						IF	(@sTestTransferCentreError = 'Y')
						BEGIN
							SELECT N'Error 本地存款',@sXMLStr
						END 
        
						RAISERROR (@pErrMessage, 16, 1);
					END 
				
				END     

			END
		END   
		ELSE
		BEGIN 
			--本地存款
			IF (@sStoreLocal > 0)
			BEGIN
				INSERT INTO #ResulteChipTran
				(RowID
				,wTranType
				,wAgentCodeIn
				,wCashChip
				,wRemark
				,wAgentCode
				,wCName
				,wCurrCode
				,wGUID)
				SELECT 
				-200 + tcil.RowID 
				,'CR'
				,@sAgentCodeIn
				,tcil.wAmount
				,CASE WHEN @sIsSecretPlay = 'Y' THEN N'提取存單編號 ' + tcil.wRefNo + ' ' + CAST(CONVERT(real,tcil.wAmount/10000) AS VARCHAR(50)) + N'萬'
				ELSE N'B數單 '+@sRefNo+' - ' + N' 提取存單編號 ' + tcil.wRefNo + ' ' + CAST(CONVERT(real,tcil.wAmount/10000) AS VARCHAR(50)) + N'萬' END
				,@sAgentCode
				,@sAgentCName
				,@sSettleCurrCode
				,''
				FROM #TmpChipI_Lst tcil


				INSERT INTO #ResulteChipTran
				(RowID
				,wTranType
				,wAgentCodeIn
				,wCashChip
				,wRemark
				,wAgentCode
				,wCName
				,wCurrCode
				,wGUID)
				SELECT 
				-100
				,'CS'
				,@sAgentCodeIn
				,@sStoreLocal
				,CASE WHEN @sIsSecretPlay = 'Y' THEN N'完場存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬' 
				ELSE N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬 (存本地) ' END
				,@sAgentCode
				,@sAgentCName
				,@sSettleCurrCode
				,''
			END    
		END 

		-- Loop and insert data -上下數
		-- 如果月匯+B佣...要轉用月匯處理
		WHILE (@sLoopStart < @sLoopCount)
		BEGIN	

			IF	(@pRunInsert ='Y')
			BEGIN
			
				--本身BPlay Exchange 會自己制造一PAIR RECORD, 而transfer center 亦會制造一PAIR, 所以只執行F 即可
				IF ((SELECT wFmTo FROM #TmpSettleData WHERE ID = @sLoopStart + 1 
				AND (@sRateType = 'D' OR (wTranAgentCodeIn != @sAgentCodeInB_Comm AND wRecAgentCodeIn != @sAgentCodeInB_Comm))) = 'F')
				BEGIN
				
					--如果SOTRE CARD 分開TRAN 同指定館
					DECLARE @sSpecialTran int = 1;

					SELECT @sSpecialTran = CASE WHEN ag.wType = 'STORE' THEN 2 ELSE 1 END
					FROM #TmpSettleData tsd
					INNER JOIN mAgent ag 
					ON ag.wAgentCodeIn = CASE WHEN wTranAmt > 0 THEN wRecAgentCodeIn ELSE wTranAgentCodeIn END
					WHERE ID = @sLoopStart + 1 AND wFmTo = 'F'

					--進行交易 (上下數, 佣金)
					SET @sXMLStr = '';
																																																																											
					SET @sXMLStr = (SELECT																																																																											 
					(SELECT 
					wMainCompNo	= @pMainCompNo
					,wMainCageCodeIn = @pMainCageCodeIn
					,wMainCounter = @pMainCounter
					,wCompNo = @sLocalCompNo
					,wCageCodeIn = @sLocalCageCodeIn
					,wCounter = @sLocalCounter	
					,wUpdBy	= @pUpdBy	
					,wAuthBy = @pAuthBy
					,wDepositor	= @sCustomerCName
					,wCustomerRid = @sCustomerRid
					,wIDNo = ''
					,wFuncCd = 'spa.SetBPlayExchange'	
					,wTranAgentCodeIn
					,wSearchOverSea = 'Y'
					FROM #TmpSettleData
					WHERE ID = @sLoopStart + 1 AND wFmTo = 'F'		
					FOR XML RAW('TransferModel'), TYPE) ,
				
					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '1'
					,wTranSeq = '1'
					,RowID = 0
					,wAgentCodeIn = CASE WHEN wTranAmt > 0 THEN wRecAgentCodeIn ELSE wTranAgentCodeIn END
					,wTransferTranType = 'FROM'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = CASE WHEN @sSpecialTran = 2 THEN @sLocalCompNo ELSE 0 END
					,wCageCodeIn = CASE WHEN @sSpecialTran = 2 THEN @sLocalCageCodeIn ELSE '' END
					,wCounter = CASE WHEN @sSpecialTran = 2 THEN @sLocalCounter ELSE '' END
					,wAmount = ABS(wTranAmt)
					,wCurrCode = wCustCurrCode
					,wFxRate = 1
					,wFxRateToHKD = ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode AND cl.wToCurr = 'HKD'),'1')
					,wRefNo = wRefNo

					--,wRemark = N'B數單 ' + wRefNo + ' - ' + 
					--CASE WHEN wType = 'POINTS' THEN N'積分' WHEN wType = 'COMMISSION' THEN N'佣金' WHEN wType = 'CAPITAL' THEN N'上下數' WHEN wType = 'FREE_COMM' THEN N'免佣上下數' ELSE '' END +
					--CASE WHEN wTranAmt > 0 THEN wRecAgentCode ELSE wTranAgentCode END + N' 轉出,致 ' 
					--+ CASE WHEN wTranAmt > 0 THEN wTranAgentCode ELSE wRecAgentCode END + N' 金額: ' + CONVERT(NVARCHAR(20),CONVERT(REAL,ABS(wTranAmt) / 10000),128) + N' 萬'
					--+ CASE WHEN @sAgentCodeInB_Comm = wTranAgentCodeIn THEN N' 轉碼' + CONVERT(NVARCHAR(20),CONVERT(REAL,ABS(@sRolling) / 10000),128) + N' 萬' ELSE '' END
					,wRemark = N'' -- By Alfred, #OP19109
 
					,wSysRemark = N'B數單 ' + wRefNo + ' - ' + 
					CASE WHEN wType = 'POINTS' THEN N'積分' WHEN wType = 'COMMISSION' THEN N'佣金' WHEN wType = 'CAPITAL' THEN N'上下數' WHEN wType = 'FREE_COMM' THEN N'免佣上下數' ELSE '' END +
					CASE WHEN wTranAmt > 0 THEN wRecAgentCode ELSE wTranAgentCode END + N' 轉出,致 ' 
					+ CASE WHEN wTranAmt > 0 THEN wTranAgentCode ELSE wRecAgentCode END + N' 金額: ' + CONVERT(NVARCHAR(20),CONVERT(REAL,ABS(wTranAmt) / 10000),128) + N' 萬'
					+ CASE WHEN @sAgentCodeInB_Comm = wTranAgentCodeIn THEN N' 轉碼' + CONVERT(NVARCHAR(20),CONVERT(REAL,ABS(@sRolling) / 10000),128) + N' 萬' ELSE '' END         

					FROM #TmpSettleData
					WHERE ID = @sLoopStart + 1 AND wFmTo = 'F' FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					RunData = 'Y'					
					,TranID = @sSpecialTran
					,DtlID = '2'
					,wTranSeq = '2'
					,RowID = 0
					,wAgentCodeIn = CASE WHEN wTranAmt > 0 THEN wTranAgentCodeIn ELSE wRecAgentCodeIn END
					,wTransferTranType = 'TO'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = @sLocalCompNo
					,wCageCodeIn = @sLocalCageCodeIn
					,wCounter = @sLocalCounter
					,wAmount = ABS(wTranAmt)
					,wCurrCode = wCustCurrCode
					,wFxRate = 1
					,wFxRateToHKD = ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode AND cl.wToCurr = 'HKD'),'1')
					,wRefNo = wRefNo

					--,wRemark = N'B數單 ' + wRefNo + ' - ' + 
					--CASE WHEN wType = 'POINTS' THEN N'積分' WHEN wType = 'COMMISSION' THEN N'佣金' WHEN wType = 'CAPITAL' THEN N'上下數' WHEN wType = 'FREE_COMM' THEN N'免佣上下數' ELSE '' END +
					--CASE WHEN wTranAmt > 0 THEN wTranAgentCode ELSE wRecAgentCode END + N' 轉入,由 '
					--+ CASE WHEN wTranAmt > 0 THEN wRecAgentCode ELSE wTranAgentCode END + N' 金額: ' + CONVERT(NVARCHAR(20),CONVERT(REAL,ABS(wTranAmt) / 10000),128) + N' 萬'
					--+ CASE WHEN @sAgentCodeInB_Comm = wTranAgentCodeIn THEN N' 轉碼' + CONVERT(NVARCHAR(20),CONVERT(REAL,ABS(@sRolling) / 10000),128) + N' 萬' ELSE '' END
					,wRemark = N'' -- By Alfred, #OP19109
 
					,wSysRemark = N'B數單 ' + wRefNo + ' - ' + 
					CASE WHEN wType = 'POINTS' THEN N'積分' WHEN wType = 'COMMISSION' THEN N'佣金' WHEN wType = 'CAPITAL' THEN N'上下數' WHEN wType = 'FREE_COMM' THEN N'免佣上下數' ELSE '' END +
					CASE WHEN wTranAmt > 0 THEN wTranAgentCode ELSE wRecAgentCode END + N' 轉入,由 '
					+ CASE WHEN wTranAmt > 0 THEN wRecAgentCode ELSE wTranAgentCode END + N' 金額: ' + CONVERT(NVARCHAR(20),CONVERT(REAL,ABS(wTranAmt) / 10000),128) + N' 萬'
					+ CASE WHEN @sAgentCodeInB_Comm = wTranAgentCodeIn THEN N' 轉碼' + CONVERT(NVARCHAR(20),CONVERT(REAL,ABS(@sRolling) / 10000),128) + N' 萬' ELSE '' END         

					FROM #TmpSettleData
					WHERE ID = @sLoopStart + 1 AND wFmTo = 'F' FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					DtlID = '1'
					,wStoreType = CASE WHEN @sSpecialTran = 2 THEN 'WIN' ELSE 'STORE_C' END 
					FROM #TmpSettleData
					WHERE ID = @sLoopStart + 1 AND wFmTo = 'F' FOR XML RAW('ChipTranDtl'), TYPE), 

					(SELECT 
					DtlID = '2'
					,wStoreType = CASE WHEN @sSpecialTran = 2 THEN 'WIN' ELSE 'STORE_C' END
					FROM #TmpSettleData
					WHERE ID = @sLoopStart + 1 AND wFmTo = 'F' FOR XML RAW('ChipTranDtl'), TYPE) 

					FOR XML PATH('DataSet'))

					IF	(@sTestTransferCentre = 'Y')
					BEGIN
						SELECT N'進行交易 (上下數, 佣金)',@sXMLStr
					END         

					SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'進行交易 (上下數, 佣金)',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11))

					exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
 
					IF @pRtnCode > 0 BEGIN
 
						IF	(@sTestTransferCentreError = 'Y')
						BEGIN
							SELECT N'Error 進行交易 (上下數, 佣金)',@sXMLStr
						END 
          
						RAISERROR (@pErrMessage, 16, 1);
					END 
 
				END        			

			END
			ELSE
			BEGIN
			       
				INSERT INTO #ResulteChipTran
					(RowID
					,wTranType
					,wAgentCodeIn
					,wCashChip
					,wRemark
					,wAgentCode
					,wCName
					,wCurrCode
					,wGUID)

				SELECT @sStartRID + @sLoopStart + CASE WHEN wType = 'Diff' THEN 1000 ELSE 0 END
					,CASE WHEN wTranAmt > 0 THEN 'CS' ELSE 'CR' END
					,wTranAgentCodeIn
					,ABS(wTranAmt)

					,N'B數單 ' + wRefNo + ' - ' + 
					CASE WHEN wType = 'POINTS' THEN N'積分' WHEN wType = 'COMMISSION' THEN N'佣金' WHEN wType = 'CAPITAL' THEN N'上下數' WHEN wType = 'FREE_COMM' THEN N'免佣上下數' ELSE '' END +
					wTranAgentCode + ' ' +
					CASE WHEN wTranAmt > 0 THEN N' 轉入,由 ' ELSE N' 轉出,致 ' END 
					+ wRecAgentCode + N' 金額: ' + CONVERT(NVARCHAR(20),CONVERT(REAL,ABS(wTranAmt) / 10000),128) + N' 萬'
					+ CASE WHEN @sAgentCodeInB_Comm = wTranAgentCodeIn THEN N' 轉碼' + CONVERT(NVARCHAR(20),CONVERT(REAL,ABS(@sRolling) / 10000),128) + N' 萬' ELSE '' END

					,wTranAgentCode
					,wCName
					,wCustCurrCode
					,''
				FROM #TmpSettleData				
				WHERE ID = @sLoopStart + 1
				AND (@sRateType = 'D' OR (wTranAgentCodeIn != @sAgentCodeInB_Comm AND wRecAgentCodeIn != @sAgentCodeInB_Comm AND wTranAgentCodeIn != @sBPoint AND wRecAgentCodeIn != @sBPoint))

			END

			-- 如果月匯+B佣...要轉用月匯處理
			IF ((SELECT COUNT(1) FROM #TmpSettleData				
				WHERE ID = @sLoopStart + 1
				AND (@sRateType = 'M' AND (wTranAgentCodeIn = @sAgentCodeInB_Comm OR wRecAgentCodeIn = @sAgentCodeInB_Comm OR wRecAgentCodeIn = @sBPoint) AND wFmTo = 'F')) > 0)
			BEGIN
				IF	(@pRunInsert ='Y')
				BEGIN
					--韓國 
					IF (@sGameSite in ('35','42'))
					BEGIN
					
						SET @sXMLStr = '';
																																																																											
						SET @sXMLStr = (SELECT																																																																											 
						(SELECT 
						wMainCompNo	= @pMainCompNo
						,wMainCageCodeIn = @pMainCageCodeIn
						,wMainCounter = @pMainCounter				
						,wCompNo = '95'	
						,wCageCodeIn = (SELECT TOP 1 wCageCodeIn FROM mCage WHERE wCompNo = 95)
						,wCounter = '1'
						,wUpdBy	= @pUpdBy	
						,wAuthBy = @pAuthBy
						,wDepositor	= @sCustomerCName
						,wCustomerRid = @sCustomerRid
						,wIDNo = ''
						,wFuncCd = 'spa.SetBPlayExchange'	
						,tsd.wTranAgentCodeIn AS wAgentCodeIn
						,wSearchOverSea = 'Y'

						FROM #TmpSettleData tsd				
						WHERE ID = @sLoopStart + 1
						AND (@sRateType = 'M' AND (wTranAgentCodeIn = @sAgentCodeInB_Comm OR wRecAgentCodeIn = @sAgentCodeInB_Comm OR tsd.wRecAgentCodeIn = @sBPoint))
						AND tsd.wFmTo = 'F'
						FOR XML RAW('TransferModel'), TYPE) ,
				
						(SELECT 
						RunData = 'Y'					
						,TranID = '1'
						,DtlID = '1'
						,wTranSeq = '1'
						,RowID = 0
						,wAgentCodeIn = tsd.wTranAgentCodeIn
						,wTransferTranType = 'FROM'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo = '0'
						,wCageCodeIn = ''
						,wCounter = ''
						,wAmount = ABS(tsd.wTranAmt)
						,wCurrCode = @sSettleCurrCode 
						,wFxRate = 1
						,wFxRateToHKD = @sSourceFxRate * @sSourceFxRateHKD
						,wRefNo = ''

						--,wRemark = N'B數單 ' + @sRefNo + N' - 月匯 B佣處理 ' + tsd.wTranAgentCode + N' 轉出 ' + CAST(CONVERT(real,(ABS(tsd.wTranAmt)) /10000) AS VARCHAR(50)) + N'萬 ' + @sSettleCurrCode 
						,wRemark = N'' -- By Alfred, #OP19109
						,wSysRemark = N'B數單 ' + @sRefNo + N' - 月匯 B佣處理 ' + tsd.wTranAgentCode + N' 轉出 ' + CAST(CONVERT(real,(ABS(tsd.wTranAmt)) /10000) AS VARCHAR(50)) + N'萬 ' + @sSettleCurrCode 

						FROM #TmpSettleData tsd				
						WHERE ID = @sLoopStart + 1
						AND (@sRateType = 'M' AND (wTranAgentCodeIn = @sAgentCodeInB_Comm OR wRecAgentCodeIn = @sAgentCodeInB_Comm OR tsd.wRecAgentCodeIn = @sBPoint))
						AND tsd.wFmTo = 'F'
						FOR XML RAW('TransferModelDtl'), TYPE), 

						(SELECT 
						RunData = 'Y'					
						,TranID = '1'
						,DtlID = '2'
						,wTranSeq = '2'
						,RowID = 0
						,wAgentCodeIn = @sAgentCodeIn11_KoreaExChange 
						,wTransferTranType = 'TO'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo = '95'
						,wCageCodeIn = (SELECT TOP 1 wCageCodeIn FROM mCage WHERE wCompNo = 95)
						,wCounter = '1'
						,wAmount = ABS(tsd.wTranAmt)
						,wCurrCode = @sSettleCurrCode 
						,wFxRate = 1
						,wFxRateToHKD = @sSourceFxRate * @sSourceFxRateHKD
						,wRefNo = ''

						--,wRemark = N'B數單 ' + @sRefNo + ' - ' + tsd.wTranAgentCode + N' 月匯 B佣處理 ' + N'韓國11 存入 '
						--+ CAST(CONVERT(real,(ABS(tsd.wTranAmt)) /10000) AS VARCHAR(50)) + N'萬 ' + @sSettleCurrCode  
						,wRemark = N'' -- By Alfred, #OP19109
						,wSysRemark = N'B數單 ' + @sRefNo + ' - ' + tsd.wTranAgentCode + N' 月匯 B佣處理 ' + N'韓國11 存入 ' 
						+ CAST(CONVERT(real,(ABS(tsd.wTranAmt)) /10000) AS VARCHAR(50)) + N'萬 ' + @sSettleCurrCode 
						
						FROM #TmpSettleData tsd				
						WHERE ID = @sLoopStart + 1
						AND (@sRateType = 'M' AND (wTranAgentCodeIn = @sAgentCodeInB_Comm OR wRecAgentCodeIn = @sAgentCodeInB_Comm OR tsd.wRecAgentCodeIn = @sBPoint))
						AND tsd.wFmTo = 'F'
						FOR XML RAW('TransferModelDtl'), TYPE), 

						(SELECT 
						DtlID = '1'
						,wStoreType = 'STORE_C'
						FOR XML RAW('ChipTranDtl'), TYPE), 

						(SELECT 
						DtlID = '2'
						,wStoreType = 'STORE_C'
						FOR XML RAW('ChipTranDtl'), TYPE) 

						FOR XML PATH('DataSet'))

						IF	(@sTestTransferCentre = 'Y')
						BEGIN
							SELECT N'月匯 B佣處理1', @sXMLStr
						END   
				
						SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'月匯 B佣處理1',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11))  

						exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
 
						IF @pRtnCode > 0 BEGIN
 
							IF	(@sTestTransferCentreError = 'Y')
							BEGIN
								SELECT N'Error 月匯 B佣處理1',@sXMLStr
							END
        
							RAISERROR (@pErrMessage, 16, 1);
						END 


						------------------------------------------------------------------------------------------------------------------------

						SET @sXMLStr = '';
																																																																											
						SET @sXMLStr = (SELECT																																																																											 
						(SELECT 
						wMainCompNo	= @pMainCompNo
						,wMainCageCodeIn = @pMainCageCodeIn
						,wMainCounter = @pMainCounter
						,wCompNo = @sLocalCompNo
						,wCageCodeIn = @sLocalCageCodeIn
						,wCounter = @sLocalCounter	
						,wUpdBy	= @pUpdBy	
						,wAuthBy = @pAuthBy
						,wDepositor	= @sCustomerCName
						,wCustomerRid = @sCustomerRid
						,wIDNo = ''
						,wFuncCd = 'spa.SetBPlayExchange'	
						,tsd.wRecAgentCodeIn AS wAgentCodeIn

						FROM #TmpSettleData tsd				
						WHERE ID = @sLoopStart + 1
						AND (@sRateType = 'M' AND (wTranAgentCodeIn = @sAgentCodeInB_Comm OR wRecAgentCodeIn = @sAgentCodeInB_Comm OR tsd.wRecAgentCodeIn = @sBPoint))
						AND tsd.wFmTo = 'F'
						FOR XML RAW('TransferModel'), TYPE) ,
				
						(SELECT 
						RunData = 'Y'					
						,TranID = '1'
						,DtlID = '1'
						,wTranSeq = '1'
						,RowID = 0
						,wAgentCodeIn = @sAgentCodeIn11_KoreaExChange 
						,wTransferTranType = 'FROM'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo = @sLocalCompNo
						,wCageCodeIn = @sLocalCageCodeIn
						,wCounter = @sLocalCounter
						,wAmount = ABS(tsd.wTranAmt) * @sSourceFxRate
						,wCurrCode = @sExchangeCurrCode 
						,wFxRate = 1
						,wFxRateToHKD = @sSourceFxRate 
						,wRefNo = ''

						--,wRemark = N'B數單 ' + @sRefNo + ' - ' + tsd.wRecAgentCode + N' 月匯 B佣處理 ' + N'韓國11' + N' 轉出 ' 
						--+ CAST(CONVERT(real,(ABS(tsd.wTranAmt) * @sSourceFxRate) /10000) AS VARCHAR(50)) + N'萬' + @sExchangeCurrCode
						,wRemark = N'' -- By Alfred, #OP19109
						,wSysRemark = N'B數單 ' + @sRefNo + ' - ' + tsd.wRecAgentCode + N' 月匯 B佣處理 ' + N'韓國11' + N' 轉出 ' 
						+ CAST(CONVERT(real,(ABS(tsd.wTranAmt) * @sSourceFxRate) /10000) AS VARCHAR(50)) + N'萬' + @sExchangeCurrCode
									
						FROM #TmpSettleData tsd				
						WHERE ID = @sLoopStart + 1
						AND (@sRateType = 'M' AND (wTranAgentCodeIn = @sAgentCodeInB_Comm OR wRecAgentCodeIn = @sAgentCodeInB_Comm OR tsd.wRecAgentCodeIn = @sBPoint))
						AND tsd.wFmTo = 'F'
						FOR XML RAW('TransferModelDtl'), TYPE), 

						(SELECT 
						RunData = 'Y'					
						,TranID = '1'
						,DtlID = '2'
						,wTranSeq = '2'
						,RowID = 0
						,wAgentCodeIn = tsd.wRecAgentCodeIn
						,wTransferTranType = 'TO'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo = @sLocalCompNo
						,wCageCodeIn = @sLocalCageCodeIn
						,wCounter = @sLocalCounter
						,wAmount = ABS(tsd.wTranAmt) * @sSourceFxRate
						,wCurrCode = @sExchangeCurrCode
						,wFxRate = 1
						,wFxRateToHKD = @sSourceFxRate 
						,wRefNo = ''

						--,wRemark = N'B數單 ' + @sRefNo + N' - 月匯 B佣處理 ' + tsd.wRecAgentCode + N' 存入 ' 
						--+ CAST(CONVERT(real,(ABS(tsd.wTranAmt) * @sSourceFxRate) / 10000) AS VARCHAR(50)) + N'萬' + @sExchangeCurrCode
						,wRemark = N'' -- By Alfred, #OP19109
						,wSysRemark = N'B數單 ' + @sRefNo + N' - 月匯 B佣處理 ' + tsd.wRecAgentCode + N' 存入 ' 
						+ CAST(CONVERT(real,(ABS(tsd.wTranAmt) * @sSourceFxRate) / 10000) AS VARCHAR(50)) + N'萬' + @sExchangeCurrCode
					
						FROM #TmpSettleData tsd				
						WHERE ID = @sLoopStart + 1
						AND (@sRateType = 'M' AND (wTranAgentCodeIn = @sAgentCodeInB_Comm OR wRecAgentCodeIn = @sAgentCodeInB_Comm OR tsd.wRecAgentCodeIn = @sBPoint))
						AND tsd.wFmTo = 'F'
						FOR XML RAW('TransferModelDtl'), TYPE), 

						(SELECT 
						DtlID = '1'
						,wStoreType = 'STORE_C'
						FOR XML RAW('ChipTranDtl'), TYPE), 

						(SELECT 
						DtlID = '2'
						,wStoreType = 'STORE_C'
						FOR XML RAW('ChipTranDtl'), TYPE) 

						FOR XML PATH('DataSet'))

						IF	(@sTestTransferCentre = 'Y')
						BEGIN
							SELECT N'月匯 B佣處理2', @sXMLStr
						END     

						SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'月匯 B佣處理2',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11)) 

						exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
 
						IF @pRtnCode > 0 BEGIN
 
							IF	(@sTestTransferCentreError = 'Y')
							BEGIN
								SELECT N'Error 月匯 B佣處理2',@sXMLStr
							END
        
							RAISERROR (@pErrMessage, 16, 1);
						END 				
									
					END	

					--澳洲 
					IF (@sGameSite IN ('31','53'))
					BEGIN

						SET @sXMLStr = '';
																																																																											
						SET @sXMLStr = (SELECT																																																																											 
						(SELECT 
						wMainCompNo	= @pMainCompNo
						,wMainCageCodeIn = @pMainCageCodeIn
						,wMainCounter = @pMainCounter
						,wCompNo = '95'	
						,wCageCodeIn = (SELECT TOP 1 wCageCodeIn FROM mCage WHERE wCompNo = 95)
						,wCounter = '1'
						,wUpdBy	= @pUpdBy	
						,wAuthBy = @pAuthBy
						,wDepositor	= @sCustomerCName
						,wCustomerRid = @sCustomerRid
						,wIDNo = ''
						,wFuncCd = 'spa.SetBPlayExchange'	
						,wAgentCodeIn = tsd.wTranAgentCodeIn
						,wSearchOverSea = 'Y'

						FROM #TmpSettleData tsd				
						WHERE ID = @sLoopStart + 1
						AND (@sRateType = 'M' AND (wTranAgentCodeIn = @sAgentCodeInB_Comm OR wRecAgentCodeIn = @sAgentCodeInB_Comm OR tsd.wRecAgentCodeIn = @sBPoint))
						AND tsd.wFmTo = 'F'
						FOR XML RAW('TransferModel'), TYPE) ,
				
						(SELECT 
						RunData = 'Y'					
						,TranID = '1'
						,DtlID = '1'
						,wTranSeq = '1'
						,RowID = 0
						,wAgentCodeIn = tsd.wTranAgentCodeIn
						,wTransferTranType = 'FROM'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo = '0'	
						,wCageCodeIn = ''
						,wCounter = ''
						,wAmount = ABS(tsd.wTranAmt)
						,wCurrCode = @sSettleCurrCode 
						,wFxRate = 1
						,wFxRateToHKD = @sSourceFxRateHKD * @sSourceFxRateHKD
						,wRefNo = ''

						--,wRemark = N'B數單 ' + @sRefNo + N' - 月匯 B佣處理 ' + tsd.wTranAgentCode + N' 轉出 ' 
						--+ CAST(CONVERT(real,(ABS(tsd.wTranAmt)) /10000) AS VARCHAR(50)) 
						--+ N'萬 ' + @sSettleCurrCode 
						,wRemark = N'' -- By Alfred, #OP19109
						,wSysRemark = N'B數單 ' + @sRefNo + N' - 月匯 B佣處理 ' + tsd.wTranAgentCode + N' 轉出 ' 
						+ CAST(CONVERT(real,(ABS(tsd.wTranAmt)) /10000) AS VARCHAR(50)) 
						+ N'萬 ' + @sSettleCurrCode

						FROM #TmpSettleData tsd				
						WHERE ID = @sLoopStart + 1
						AND (@sRateType = 'M' AND (wTranAgentCodeIn = @sAgentCodeInB_Comm OR wRecAgentCodeIn = @sAgentCodeInB_Comm OR tsd.wRecAgentCodeIn = @sBPoint))
						AND tsd.wFmTo = 'F'
						FOR XML RAW('TransferModelDtl'), TYPE), 

						(SELECT 
						RunData = 'Y'					
						,TranID = '1'
						,DtlID = '2'
						,wTranSeq = '2'
						,RowID = 0
						,wAgentCodeIn = @sAgentCodeIn1_AustraliaExChange
						,wTransferTranType = 'TO'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo = '95'	
						,wCageCodeIn = (SELECT TOP 1 wCageCodeIn FROM mCage WHERE wCompNo = 95)
						,wCounter = '1'
						,wAmount = ABS(tsd.wTranAmt)
						,wCurrCode = @sSettleCurrCode 
						,wFxRate = 1
						,wFxRateToHKD = @sSourceFxRateHKD * @sSourceFxRateHKD
						,wRefNo = ''

						--,wRemark = N'B數單 ' + @sRefNo + ' - ' + tsd.wTranAgentCode + N' 月匯 B佣處理 墨1 存入 ' 
						--+ CAST(CONVERT(real,(ABS(tsd.wTranAmt)) /10000) AS VARCHAR(50)) 
						--+ N'萬 ' + @sSettleCurrCode  
						,wRemark = N'' -- By Alfred, #OP19109
						,wSysRemark = N'B數單 ' + @sRefNo + ' - ' + tsd.wTranAgentCode + N' 月匯 B佣處理 墨1 存入 ' 
						+ CAST(CONVERT(real,(ABS(tsd.wTranAmt)) /10000) AS VARCHAR(50)) 
						+ N'萬 ' + @sSettleCurrCode 										 

						FROM #TmpSettleData tsd				
						WHERE ID = @sLoopStart + 1
						AND (@sRateType = 'M' AND (wTranAgentCodeIn = @sAgentCodeInB_Comm OR wRecAgentCodeIn = @sAgentCodeInB_Comm OR tsd.wRecAgentCodeIn = @sBPoint))
						AND tsd.wFmTo = 'F'
						FOR XML RAW('TransferModelDtl'), TYPE), 

						(SELECT 
						DtlID = '1'
						,wStoreType = 'STORE_C'
						FOR XML RAW('ChipTranDtl'), TYPE), 

						(SELECT 
						DtlID = '2'
						,wStoreType = 'STORE_C'
						FOR XML RAW('ChipTranDtl'), TYPE) 

						FOR XML PATH('DataSet'))

						IF	(@sTestTransferCentre = 'Y')
						BEGIN
							SELECT N'月匯 B佣處理1', @sXMLStr
						END   
				
						SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'月匯 B佣處理1',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11))  

						exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
 
						IF @pRtnCode > 0 BEGIN
 
							IF	(@sTestTransferCentreError = 'Y')
							BEGIN
								SELECT N'Error 月匯 B佣處理1',@sXMLStr
							END
        
							RAISERROR (@pErrMessage, 16, 1);
						END 

						------------------------------------------------------------------------------------------------------------------------

						SET @sXMLStr = '';
																																																																											
						SET @sXMLStr = (SELECT																																																																											 
						(SELECT 
						wMainCompNo	= @pMainCompNo
						,wMainCageCodeIn = @pMainCageCodeIn
						,wMainCounter = @pMainCounter
						,wCompNo = @sLocalCompNo
						,wCageCodeIn = @sLocalCageCodeIn
						,wCounter = @sLocalCounter 	
						,wUpdBy	= @pUpdBy	
						,wAuthBy = @pAuthBy
						,wDepositor	= @sCustomerCName
						,wCustomerRid = @sCustomerRid
						,wIDNo = ''
						,wFuncCd = 'spa.SetBPlayExchange'	
						,wAgentCodeIn = tsd.wRecAgentCodeIn

						FROM #TmpSettleData tsd				
						WHERE ID = @sLoopStart + 1
						AND (@sRateType = 'M' AND (wTranAgentCodeIn = @sAgentCodeInB_Comm OR wRecAgentCodeIn = @sAgentCodeInB_Comm OR tsd.wRecAgentCodeIn = @sBPoint))
						AND tsd.wFmTo = 'F'
						FOR XML RAW('TransferModel'), TYPE) ,
				
						(SELECT 
						RunData = 'Y'					
						,TranID = '1'
						,DtlID = '1'
						,wTranSeq = '1'
						,RowID = 0
						,wAgentCodeIn = @sAgentCodeIn1_AustraliaExChange
						,wTransferTranType = 'FROM'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo = @sLocalCompNo
						,wCageCodeIn = @sLocalCageCodeIn
						,wCounter = @sLocalCounter
						,wAmount = ABS(tsd.wTranAmt) * @sSourceFxRate
						,wCurrCode = @sExchangeCurrCode
						,wFxRate = 1
						,wFxRateToHKD = @sSourceFxRate 
						,wRefNo = ''

						--,wRemark = N'B數單 ' + @sRefNo + ' - ' + tsd.wRecAgentCode + N' 月匯 B佣處理 墨1 轉出 ' + CAST(CONVERT(real,(ABS(tsd.wTranAmt) * @sSourceFxRate) /10000) AS VARCHAR(50)) + N'萬' + @sExchangeCurrCode
						,wRemark = N'' -- By Alfred, #OP19109
						,wSysRemark = N'B數單 ' + @sRefNo + ' - ' + tsd.wRecAgentCode + N' 月匯 B佣處理 墨1 轉出 ' + CAST(CONVERT(real,(ABS(tsd.wTranAmt) * @sSourceFxRate) /10000) AS VARCHAR(50)) + N'萬' + @sExchangeCurrCode

						FROM #TmpSettleData tsd				
						WHERE ID = @sLoopStart + 1
						AND (@sRateType = 'M' AND (wTranAgentCodeIn = @sAgentCodeInB_Comm OR wRecAgentCodeIn = @sAgentCodeInB_Comm OR tsd.wRecAgentCodeIn = @sBPoint))
						AND tsd.wFmTo = 'F'
						FOR XML RAW('TransferModelDtl'), TYPE), 

						(SELECT 
						RunData = 'Y'					
						,TranID = '1'
						,DtlID = '2'
						,wTranSeq = '2'
						,RowID = 0
						,wAgentCodeIn = tsd.wRecAgentCodeIn
						,wTransferTranType = 'TO'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo = @sLocalCompNo
						,wCageCodeIn = @sLocalCageCodeIn
						,wCounter = @sLocalCounter
						,wAmount = ABS(tsd.wTranAmt) * @sSourceFxRate
						,wCurrCode = @sExchangeCurrCode
						,wFxRate = 1
						,wFxRateToHKD = @sSourceFxRate 
						,wRefNo = ''

						--,wRemark = N'B數單 ' + @sRefNo + N' - 月匯 B佣處理 ' + tsd.wRecAgentCode + N' 存入' + CAST(CONVERT(real,(ABS(tsd.wTranAmt) * @sSourceFxRate) / 10000) AS VARCHAR(50)) + N'萬' + @sExchangeCurrCode
						,wRemark = N'' -- By Alfred, #OP19109
						,wSysRemark = N'B數單 ' + @sRefNo + N' - 月匯 B佣處理 ' + tsd.wRecAgentCode + N' 存入 ' + CAST(CONVERT(real,(ABS(tsd.wTranAmt) * @sSourceFxRate) / 10000) AS VARCHAR(50)) + N'萬' + @sExchangeCurrCode

						FROM #TmpSettleData tsd				
						WHERE ID = @sLoopStart + 1
						AND (@sRateType = 'M' AND (wTranAgentCodeIn = @sAgentCodeInB_Comm OR wRecAgentCodeIn = @sAgentCodeInB_Comm OR tsd.wRecAgentCodeIn = @sBPoint))
						AND tsd.wFmTo = 'F'
						FOR XML RAW('TransferModelDtl'), TYPE),

						(SELECT 
						DtlID = '1'
						,wStoreType = 'STORE_C'
						FOR XML RAW('ChipTranDtl'), TYPE), 

						(SELECT 
						DtlID = '2'
						,wStoreType = 'STORE_C'
						FOR XML RAW('ChipTranDtl'), TYPE) 

						FOR XML PATH('DataSet'))

						IF	(@sTestTransferCentre = 'Y')
						BEGIN
							SELECT N'月匯 B佣處理2', @sXMLStr
						END     

						SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'月匯 B佣處理2',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11)) 

						exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
 
						IF @pRtnCode > 0 BEGIN
 
							IF	(@sTestTransferCentreError = 'Y')
							BEGIN
								SELECT N'Error 月匯 B佣處理2',@sXMLStr
							END
        
							RAISERROR (@pErrMessage, 16, 1);
						END 
								
					END
				END
				ELSE
				BEGIN
					--韓國 
					IF (@sGameSite in ('35','42'))
					BEGIN
				
						INSERT INTO #ResulteChipTran
						(RowID
						,wTranType
						,wAgentCodeIn
						,wCashChip
						,wRemark
						,wAgentCode
						,wCName
						,wCurrCode
						,wGUID)
						SELECT 
						CASE WHEN tsd.wRecAgentCodeIn = @sBPoint THEN 9001 ELSE 8001 END + @sLoopStart * 10
						,'CR'
						,tsd.wTranAgentCodeIn
						,ABS(tsd.wTranAmt) 
						,N'B數單 ' + @sRefNo + N' - 月匯 B佣處理 ' + tsd.wTranAgentCode + N' 轉出 ' 
						+ CAST(CONVERT(real,(ABS(tsd.wTranAmt)) /10000) AS VARCHAR(50)) + N'萬 ' + @sSettleCurrCode 
						,tsd.wTranAgentCode
						,tsd.wCName
						,@sSettleCurrCode
						,''
						FROM #TmpSettleData tsd				
						WHERE ID = @sLoopStart + 1
						AND (@sRateType = 'M' AND (wTranAgentCodeIn = @sAgentCodeInB_Comm OR wRecAgentCodeIn = @sAgentCodeInB_Comm OR tsd.wRecAgentCodeIn = @sBPoint))
						AND tsd.wFmTo = 'F'

						INSERT INTO #ResulteChipTran
						(RowID
						,wTranType
						,wAgentCodeIn
						,wCashChip
						,wRemark
						,wAgentCode
						,wCName
						,wCurrCode
						,wGUID)
						SELECT 
						CASE WHEN tsd.wRecAgentCodeIn = @sBPoint THEN 9002 ELSE 8002 END + @sLoopStart * 10
						,'CS'
						,@sAgentCodeIn11_KoreaExChange
						,ABS(tsd.wTranAmt) 
						,N'B數單 ' + @sRefNo + ' - ' + tsd.wTranAgentCode + N' 月匯 B佣處理 ' + N'韓國11' 
						+ N' 存入 ' + CAST(CONVERT(real,(ABS(tsd.wTranAmt)) /10000) AS VARCHAR(50)) + N'萬 ' 
						+ @sSettleCurrCode 

						,N'韓國11' 
						,N'韓國11'
						,@sSettleCurrCode
						,''
						FROM #TmpSettleData tsd				
						WHERE ID = @sLoopStart + 1
						AND (@sRateType = 'M' AND (wTranAgentCodeIn = @sAgentCodeInB_Comm OR wRecAgentCodeIn = @sAgentCodeInB_Comm OR tsd.wRecAgentCodeIn = @sBPoint))
						AND tsd.wFmTo = 'F'
						
						INSERT INTO #ResulteChipTran
						(RowID
						,wTranType
						,wAgentCodeIn
						,wCashChip
						,wRemark
						,wAgentCode
						,wCName
						,wCurrCode
						,wGUID)
						SELECT 
						CASE WHEN tsd.wRecAgentCodeIn = @sBPoint THEN 9003 ELSE 8003 END + @sLoopStart * 10
						,'CR'
						,@sAgentCodeIn11_KoreaExChange 
						,ABS(tsd.wTranAmt) * @sSourceFxRate
						,N'B數單 ' + @sRefNo + ' - ' + tsd.wTranAgentCode + N' 月匯 B佣處理 ' + N'韓國11' 
						+ N' 轉出 ' + CAST(CONVERT(real,(ABS(tsd.wTranAmt) * @sSourceFxRate) /10000) AS VARCHAR(50)) + N'萬' + @sExchangeCurrCode
						,N'韓國11'
						,N'韓國11' 
						,@sExchangeCurrCode
						,''
						FROM #TmpSettleData tsd				
						WHERE ID = @sLoopStart + 1
						AND (@sRateType = 'M' AND (wTranAgentCodeIn = @sAgentCodeInB_Comm OR wRecAgentCodeIn = @sAgentCodeInB_Comm OR tsd.wRecAgentCodeIn = @sBPoint))
						AND tsd.wFmTo = 'F'

						INSERT INTO #ResulteChipTran
						(RowID
						,wTranType
						,wAgentCodeIn
						,wCashChip
						,wRemark
						,wAgentCode
						,wCName
						,wCurrCode
						,wGUID)
						SELECT 
						CASE WHEN tsd.wRecAgentCodeIn = @sBPoint THEN 9004 ELSE 8004 END + @sLoopStart * 10
						,'CS'
						,tsd.wRecAgentCodeIn
						,ABS(tsd.wTranAmt) * @sSourceFxRate
						,N'B數單 ' + @sRefNo + N' - 月匯 B佣處理 ' + tsd.wTranAgentCode + N' 存入 ' + CAST(CONVERT(real,(ABS(tsd.wTranAmt) * @sSourceFxRate) /10000) AS VARCHAR(50)) + N'萬' + @sExchangeCurrCode
						,tsd.wRecAgentCode
						,ma.wCName
						,@sExchangeCurrCode
						,''
						FROM #TmpSettleData tsd		
						INNER JOIN dbo.mAgent ma
						ON tsd.wRecAgentCodeIn = ma.wAgentCodeIn			
						WHERE ID = @sLoopStart + 1
						AND (@sRateType = 'M' AND (wTranAgentCodeIn = @sAgentCodeInB_Comm OR wRecAgentCodeIn = @sAgentCodeInB_Comm OR tsd.wRecAgentCodeIn = @sBPoint))
						AND tsd.wFmTo = 'F'

					END 

					--澳洲 
					IF (@sGameSite IN ('31','53'))
					BEGIN
				
						INSERT INTO #ResulteChipTran
						(RowID
						,wTranType
						,wAgentCodeIn
						,wCashChip
						,wRemark
						,wAgentCode
						,wCName
						,wCurrCode
						,wGUID)
						SELECT 
						CASE WHEN tsd.wRecAgentCodeIn = @sBPoint THEN 9001 ELSE 8001 END + @sLoopStart * 10
						,'CR'
						,tsd.wTranAgentCodeIn
						,ABS(tsd.wTranAmt) 
						,N'B數單 ' + @sRefNo + N' - 月匯 B佣處理 ' + tsd.wTranAgentCode + N' 轉出 ' 
						+ CAST(CONVERT(real,(ABS(tsd.wTranAmt)) /10000) AS VARCHAR(50)) + N'萬 ' + @sSettleCurrCode 
						,tsd.wTranAgentCode
						,tsd.wCName
						,@sSettleCurrCode
						,''
						FROM #TmpSettleData tsd				
						WHERE ID = @sLoopStart + 1
						AND (@sRateType = 'M' AND (wTranAgentCodeIn = @sAgentCodeInB_Comm OR wRecAgentCodeIn = @sAgentCodeInB_Comm OR tsd.wRecAgentCodeIn = @sBPoint))
						AND tsd.wFmTo = 'F'

						INSERT INTO #ResulteChipTran
						(RowID
						,wTranType
						,wAgentCodeIn
						,wCashChip
						,wRemark
						,wAgentCode
						,wCName
						,wCurrCode
						,wGUID)
						SELECT 
						CASE WHEN tsd.wRecAgentCodeIn = @sBPoint THEN 9002 ELSE 8002 END + @sLoopStart * 10
						,'CS'
						,@sAgentCodeIn1_AustraliaExChange 
						,ABS(tsd.wTranAmt) 
						,N'B數單 ' + @sRefNo + ' - ' + tsd.wTranAgentCode + N' 月匯 B佣處理 墨1' 
						+ N' 存入 ' + CAST(CONVERT(real,(ABS(tsd.wTranAmt)) /10000) AS VARCHAR(50)) + N'萬 ' 
						+ @sSettleCurrCode 

						,N'墨1'
						,N'墨1' 
						,@sSettleCurrCode
						,''
						FROM #TmpSettleData tsd				
						WHERE ID = @sLoopStart + 1
						AND (@sRateType = 'M' AND (wTranAgentCodeIn = @sAgentCodeInB_Comm OR wRecAgentCodeIn = @sAgentCodeInB_Comm OR tsd.wRecAgentCodeIn = @sBPoint))
						AND tsd.wFmTo = 'F'

						INSERT INTO #ResulteChipTran
						(RowID
						,wTranType
						,wAgentCodeIn
						,wCashChip
						,wRemark
						,wAgentCode
						,wCName
						,wCurrCode
						,wGUID)
						SELECT 
						CASE WHEN tsd.wRecAgentCodeIn = @sBPoint THEN 9003 ELSE 8003 END + @sLoopStart * 10 
						,'CR'
						,@sAgentCodeIn1_AustraliaExChange
						,ABS(tsd.wTranAmt) * @sSourceFxRate
						,N'B數單 ' + @sRefNo + ' - ' + tsd.wTranAgentCode + N' 月匯 B佣處理 墨1' 
						+ N' 轉出 ' + CAST(CONVERT(real,(ABS(tsd.wTranAmt) * @sSourceFxRate) /10000) AS VARCHAR(50)) + N'萬' + @sExchangeCurrCode
						,N'墨1' 
						,N'墨1' 
						,@sExchangeCurrCode
						,''
						FROM #TmpSettleData tsd				
						WHERE ID = @sLoopStart + 1
						AND (@sRateType = 'M' AND (wTranAgentCodeIn = @sAgentCodeInB_Comm OR wRecAgentCodeIn = @sAgentCodeInB_Comm OR tsd.wRecAgentCodeIn = @sBPoint))
						AND tsd.wFmTo = 'F'

						INSERT INTO #ResulteChipTran
						(RowID
						,wTranType
						,wAgentCodeIn
						,wCashChip
						,wRemark
						,wAgentCode
						,wCName
						,wCurrCode
						,wGUID)
						SELECT 
						CASE WHEN tsd.wRecAgentCodeIn = @sBPoint THEN 9004 ELSE 8004 END + @sLoopStart * 10 
						,'CS'
						,tsd.wRecAgentCodeIn
						,ABS(tsd.wTranAmt) * @sSourceFxRate
						,N'B數單 ' + @sRefNo + N' - 月匯 B佣處理 ' + tsd.wTranAgentCode + N' 存入 ' + CAST(CONVERT(real,(ABS(tsd.wTranAmt) * @sSourceFxRate) / 10000) AS VARCHAR(50)) + N'萬' + @sExchangeCurrCode
						,tsd.wRecAgentCode
						,ma.wCName
						,@sExchangeCurrCode
						,''
						FROM #TmpSettleData tsd		
						INNER JOIN dbo.mAgent ma
						ON tsd.wRecAgentCodeIn = ma.wAgentCodeIn		
						WHERE tsd.ID = @sLoopStart + 1
						AND (@sRateType = 'M' AND (wTranAgentCodeIn = @sAgentCodeInB_Comm OR wRecAgentCodeIn = @sAgentCodeInB_Comm OR tsd.wRecAgentCodeIn = @sBPoint))
						AND tsd.wFmTo = 'F'
						
					END 
				END
			END
			
			SET @sLoopStart = @sLoopStart + 1

		END

		--解凍,回M,匯差,月匯存回澳門
		IF	(@pRunInsert ='Y')
		BEGIN

			--解凍------------------------------------------------------------------------------------------------------------------------------
			--只解凍無wIOURefNo
			IF (@sIsRetruenHold > 0 AND (SELECT COUNT(*) FROM eCapitalTran WHERE wBPlayRefNo = @sRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wCompNo = @sGameSite AND wIOURefNo IS NULL) > 0)
			BEGIN
					
				SET @sXMLStr = '';
																																																																											
				SET @sXMLStr = (SELECT																																																																											 
				(SELECT 
				wMainCompNo	= @pMainCompNo
				,wMainCageCodeIn = @pMainCageCodeIn
				,wMainCounter = @pMainCounter
				,wCompNo 	
				,wCageCodeIn
				,wCounter
				,wUpdBy	= @pUpdBy	
				,wAuthBy = @pAuthBy
				,wDepositor	= @sCustomerCName
				,wCustomerRid = @sCustomerRid
				,wIDNo = ''
				,wFuncCd = 'spa.SetBPlayExchange'	
				,wAgentCodeIn

				FROM eCapitalTran WHERE wBPlayRefNo = @sRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wCompNo = @sGameSite AND wIOURefNo IS NULL
				FOR XML RAW('TransferModel'), TYPE) ,
				
				(SELECT 
				RunData = 'Y'					
				,TranID = ROW_NUMBER() OVER (ORDER BY RowID)
				,DtlID = ROW_NUMBER() OVER (ORDER BY RowID)
				,wTranSeq = '1'
				,RowID
				,wAgentCodeIn
				,wTransferTranType = 'FROM'
				,wTransferType = 'CAPITAL'
				,wType = 'H'
				,wCompNo
				,wCageCodeIn
				,wCounter
				,wAmount
				,wCurrCode

				,wFxRate = 1
				,wFxRateToHKD = wFxRate
				,wRefNo

				--,wRemark = CASE WHEN @sIsSecretPlay = 'Y' THEN N'解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(real,wAmount/10000) AS VARCHAR(50)) + N'萬' 
				--			ELSE N'B數單 '+ @sRefNo + N' - 解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(real,wAmount/10000) AS VARCHAR(50)) + N'萬 結算金額:上下數' + 
				--			(CASE WHEN @pCapitalRealWinLoss <0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(real,@pCapitalRealWinLoss/10000)) AS VARCHAR(50)) + N'萬 ' + CONVERT(VARCHAR(50), DATEADD(HOUR,8,GETUTCDATE()), 20) END

				,wRemark = N'' -- By Alfred, #OP19109

				,wSysRemark = N'B數單 '+ @sRefNo + N' - 解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(real,wAmount/10000) AS VARCHAR(50)) + N'萬 結算金額:上下數' + 
							(CASE WHEN @pCapitalRealWinLoss <0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(real,@pCapitalRealWinLoss/10000)) AS VARCHAR(50)) + N'萬 ' + CONVERT(VARCHAR(50), DATEADD(HOUR,8,GETUTCDATE()), 20)

				FROM eCapitalTran WHERE wBPlayRefNo = @sRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wCompNo = @sGameSite AND wIOURefNo IS NULL
				FOR XML RAW('TransferModelDtl'), TYPE), 

				(SELECT 
				RunData = 'Y'					
				,TranID = ROW_NUMBER() OVER (ORDER BY RowID)
				,DtlID = ROW_NUMBER() OVER (ORDER BY RowID) + (SELECT COUNT(*) FROM eCapitalTran WHERE wBPlayRefNo = @sRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wCompNo = @sGameSite)
				,wTranSeq = '2'
				,RowID = 0
				,wAgentCodeIn
				,wTransferTranType = 'TO'
				,wTransferType = 'CASH'
				,wType = 'CASH'
				,wCompNo 
				,wCageCodeIn
				,wCounter
				,wAmount
				,wCurrCode 
				
				,wFxRate = 1
				,wFxRateToHKD = wFxRate
				,wRefNo 

				--,wRemark = CASE WHEN @sIsSecretPlay = 'Y' THEN N'解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(real,wAmount/10000) AS VARCHAR(50)) + N'萬'
				--			ELSE N'B數單 '+ @sRefNo + N' - 解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(real,wAmount/10000) AS VARCHAR(50)) + N'萬 結算金額:上下數' + 
				--			(CASE WHEN @pCapitalRealWinLoss <0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(real,@pCapitalRealWinLoss/10000)) AS VARCHAR(50)) + N'萬 ' + CONVERT(VARCHAR(50), DATEADD(HOUR,8,GETUTCDATE()), 20) END

				,wRemark = N'' -- By Alfred, #OP19109

				,wSysRemark = N'B數單 '+ @sRefNo + N' - 解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(real,wAmount/10000) AS VARCHAR(50)) + N'萬 結算金額:上下數' + 
							(CASE WHEN @pCapitalRealWinLoss <0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(real,@pCapitalRealWinLoss/10000)) AS VARCHAR(50)) + N'萬 ' + CONVERT(VARCHAR(50), DATEADD(HOUR,8,GETUTCDATE()), 20)

				FROM eCapitalTran WHERE wBPlayRefNo = @sRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wCompNo = @sGameSite AND wIOURefNo IS NULL
				FOR XML RAW('TransferModelDtl'), TYPE), 

				(SELECT 
				DtlID = ROW_NUMBER() OVER (ORDER BY RowID)
				,wOperateRefNo 
				,wOrgDate	
				,wBPlayRefNo 
				,wDayIssueInterest
				,wRate 
				,wIOURefNo 
				,wIsVoid
				,wIOURid 
				,wIOUType 
				,wForeignTourNo 
				,wFBPlayRefNo 
				,wForeignRefNo 
				,wAmountHKD 
				,wTtlAmt = wAmount
				,wMType 
				,wAmount_ToNew = 0 

				FROM eCapitalTran WHERE wBPlayRefNo = @sRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wCompNo = @sGameSite AND wIOURefNo IS NULL
				FOR XML RAW('CapitalTranDtl'), TYPE) 

				FOR XML PATH('DataSet'))

				IF	(@sTestTransferCentre = 'Y')
				BEGIN
					SELECT N'解凍', @sXMLStr
				END     

				SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'解凍',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11))

				exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
 
				IF @pRtnCode > 0 BEGIN
 
					IF	(@sTestTransferCentreError = 'Y')
					BEGIN
						SELECT N'Error 解凍',@sXMLStr
					END
        
					RAISERROR (@pErrMessage, 16, 1);
				END 
										
			END 
										
			--回M (先扣 存卡 後回 IOU)
			/**************************************************************
			存回 / 柴 / 客下 才回
			(客上即存回)
			***** 總數化萬位再回M >> 改為百位 OP#474 *****	
			***** 本金結算貨幣不同 要轉換 *****		
			***************************************************************/

			IF (@sStoreLocal > 0 OR @swIsMaxIOU = 'Y' OR @pSettleRealWinLoss < 0 OR ISNULL(@pTelebetRtnAmt,0) > 0)
			BEGIN

				------計算@sRtnM 最大可回M 數-------
				IF (@swIsMaxIOU = 'Y' OR @sStoreLocal_Org > 0 )
				BEGIN
					       
					IF (@swIsMaxIOU = 'Y' AND @sIsRetruenHold > 0)
					BEGIN
				
						-- 如玩柴必可全回
						SELECT @sRtnM = Sum(wAmount) ,
						@sRtnCurrCode = ei.wCurrCode
						FROM #sIOUTran_refno ei WHERE 
						ei.wBPlayRefNo = @sRefNo
						AND isnull(wIsVoid,'N') = 'N'
						AND wStatus = 'O'
						AND wTranType in ('CIO','IO','SO','PO')
						GROUP BY ei.wCurrCode

						-- OP#5732 凍柴回M 需要自動扣其他貨幣 (地區跟現時交收次序/貨幣先用同貨幣後HKD--CNY--PHP--AUD--KRW / 先SOTRE後WIN) (先存回戶口)
						SELECT wAgentCodeIn, wCurrCode, CAST(SUM(wAmount) AS NUMERIC(18, 4)) AS wHoldAmount, @sRtnM AS wRtnM, CAST(0 AS NUMERIC(18, 4)) AS wRealBal, CAST(0 AS NUMERIC(18, 4)) AS wRealHoldAmt, CAST(0 AS NUMERIC(18, 4)) AS wMissingAmt
						INTO #AutoConvertHoldAmt
						FROM eCapitalTran WHERE wBPlayRefNo = @sRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wCompNo = @sGameSite AND wIOURefNo IS NOT NULL
						GROUP BY wAgentCodeIn,wCurrCode


						;WITH cteAgentbal AS (
							SELECT bal.wAgentCodeIn,bal.wCurrCode,SUM(bal.wStoreCashChip) AS wStoreCashChip , SUM(bal.wHoldChipAmt) AS wHoldChipAmt, 
							(SELECT TOP 1 wFxRate FROM #sCurrList scl WHERE scl.wCurr = bal.wCurrCode AND scl.wToCurr = @sRtnCurrCode) AS wConvertFxRate,
							SUM(bal.wChip_Win) AS wChip_Win,
							SUM(bal.wChip_Store) AS wChip_Store
						
							FROM dbo.mAgentBal bal 
							WHERE bal.wAgentCodeIn IN (SELECT DISTINCT wAgentCodeIn FROM #AutoConvertHoldAmt)
							GROUP BY bal.wAgentCodeIn, bal.wCurrCode
						)
								
						SELECT bal.wAgentCodeIn,bal.wCurrCode, CAST(bal.wStoreCashChip AS NUMERIC(18, 4)) AS wStoreCashChip, CAST(bal.wHoldChipAmt AS NUMERIC(18, 4)) AS wHoldChipAmt, bal.wConvertFxRate,
						CAST(FLOOR(CASE WHEN bal.wCurrCode = @sRtnCurrCode OR bal.wChip_Win <= 0 THEN 0 ELSE 
						CASE WHEN (bal.wChip_Win - bal.wHoldChipAmt) > 0 THEN (bal.wChip_Win - bal.wHoldChipAmt) ELSE 0 END * wConvertFxRate
						END) AS NUMERIC(18, 4)) AS wConvertAmt_Win,

						CAST(FLOOR(CASE WHEN bal.wCurrCode = @sRtnCurrCode OR bal.wChip_Store <= 0 THEN 0 ELSE 
						(bal.wChip_Store - CASE WHEN bal.wChip_Win >= bal.wHoldChipAmt THEN 0 ELSE bal.wHoldChipAmt - bal.wChip_Win END) * wConvertFxRate 
						END) AS NUMERIC(18, 4)) AS wConvertAmt_Store

						INTO #TmpAgentBal_Exchange
						FROM cteAgentbal bal 
						
            
						--SELECT * FROM #TmpAgentBal_Exchange

						UPDATE acf SET acf.wRealHoldAmt = wHoldChipAmt - wHoldAmount
						, wRealBal = mab.wStoreCashChip - (wHoldChipAmt - wHoldAmount)
						, wMissingAmt = @sRtnM - (mab.wStoreCashChip - (wHoldChipAmt - wHoldAmount))
						FROM #AutoConvertHoldAmt acf
						INNER JOIN #TmpAgentBal_Exchange mab 
						ON acf.wAgentCodeIn = mab.wAgentCodeIn
						AND mab.wCurrCode = acf.wCurrCode

						--SELECT * FROM #AutoConvertHoldAmt

						UPDATE scs SET 
						scs.wAgentCodeIn = bal.wAgentCodeIn,
						scs.wConvertAmt = CASE WHEN scs.wStoreType = 'STORE_C' THEN bal.wConvertAmt_Store ELSE bal.wConvertAmt_Win END ,
						scs.wFxRate = bal.wConvertFxRate
						FROM #sConvertAmtList scs
						INNER JOIN #TmpAgentBal_Exchange bal
						ON scs.wCurrCode = bal.wCurrCode
						AND (bal.wConvertAmt_Win > 0 OR bal.wConvertAmt_Store > 0)

						DELETE FROM #sConvertAmtList WHERE wConvertAmt = 0

						--SELECT * FROM #sConvertAmtList

						IF (SELECT SUM(wConvertAmt) FROM #sConvertAmtList) < (SELECT SUM(wMissingAmt) FROM #AutoConvertHoldAmt)
						BEGIN
							SET @pErrMessage = N'結存不足以回M'
							RAISERROR (@pErrMessage, 16, 1);
						END

						SELECT @sMissingAmt = SUM(wMissingAmt), @sMissingAmt_org = SUM(wMissingAmt) FROM #AutoConvertHoldAmt
						
						UPDATE scs SET
						scs.wRealConvertAmt = CASE WHEN scs.wConvertAmt >= @sMissingAmt_org THEN @sMissingAmt_org ELSE scs.wConvertAmt END,
						@sMissingAmt_org = CASE WHEN @sMissingAmt != @sMissingAmt_org THEN @sMissingAmt ELSE @sMissingAmt_org END, 
						@sMissingAmt = CASE WHEN scs.wConvertAmt >= @sMissingAmt THEN 0 ELSE @sMissingAmt - scs.wConvertAmt END						
						FROM #sConvertAmtList scs
						
						--SELECT * FROM #sConvertAmtList

						SELECT @sLoopCount = COUNT(*) FROM #sConvertAmtList WHERE wRealConvertAmt > 0
												

						--Reorder
						UPDATE cal SET 
						cal.RowNum = @sConvertAmtList_NewOrder
						,@sConvertAmtList_NewOrder = @sConvertAmtList_NewOrder + 1
						FROM #sConvertAmtList cal
            
						--SELECT * FROM #sConvertAmtList

						IF @sLoopCount > 0
						BEGIN 

							SET @sXMLStr = '';
																																																																											
							SET @sXMLStr = (SELECT																																																																											 
							(SELECT TOP 1
							wMainCompNo	= @pMainCompNo
							,wMainCageCodeIn = @pMainCageCodeIn
							,wMainCounter = @pMainCounter
							,wCompNo = @sLocalCompNo	
							,wCageCodeIn = @sLocalCageCodeIn
							,wCounter = @sLocalCounter
							,wUpdBy	= @pUpdBy	
							,wAuthBy = @pAuthBy
							,wDepositor	= @sCustomerCName
							,wCustomerRid = @sCustomerRid
							,wIDNo = ''
							,wFuncCd = 'spa.SetBPlayExchange'	
							,wAgentCodeIn
							,wSearchOverSea = 'Y'
							,wWithStore = 'Y'
							,wSelfTransfer = 'Y'
							FROM #AutoConvertHoldAmt
							FOR XML RAW('TransferModel'), TYPE) ,

							--提取兌換 貨幣----------------------
							(SELECT 
							RunData = 'Y'					
							,TranID = cal.RowNum
							,DtlID = cal.RowNum 
							,wTranSeq = cal.RowNum
							,RowID = 0
							,wAgentCodeIn = cal.wAgentCodeIn
							,wTransferTranType = 'FROM'
							,wTransferType = 'CHIP'
							,wType = 'B'
							,wCompNo = 0
							,wCageCodeIn = ''
							,wCounter = ''
							,wAmount = cal.wRealConvertAmt / cal.wFxRate
							,wCurrCode = cal.wCurrCode 
							,wFxRate = cal.wFxRate
							,wFxRateToHKD = cur.wFxRate 

							--,wRemark = CONCAT(N'貨幣轉換 - ',CAST(CONVERT(REAL,(cal.wRealConvertAmt / cal.wFxRate)/10000) AS VARCHAR(50)), N'萬 ',cal.wCurrCode ,N' 兌換成 ', CAST(CONVERT(REAL,cal.wRealConvertAmt/10000) AS VARCHAR(50)), N'萬 ', @sRtnCurrCode , N' 匯率為 :', CAST(CONVERT(REAL,cal.wFxRate) AS VARCHAR(50)))
							,wRemark = N'' -- By Alfred, #OP19109
							,wSysRemark = CONCAT(N'貨幣轉換 - ',CAST(CONVERT(REAL,(cal.wRealConvertAmt / cal.wFxRate)/10000) AS VARCHAR(50)), N'萬 ',cal.wCurrCode ,N' 兌換成 ', CAST(CONVERT(REAL,cal.wRealConvertAmt/10000) AS VARCHAR(50)), N'萬 ', @sRtnCurrCode , N' 匯率為 :', CAST(CONVERT(REAL,cal.wFxRate) AS VARCHAR(50)))
							FROM #sConvertAmtList cal
							INNER JOIN #sCurrList cur ON cal.wCurrCode = cur.wCurr AND cur.wToCurr = 'HKD'
							WHERE wRealConvertAmt > 0
							
							FOR XML RAW('TransferModelDtl'), TYPE), 

							(SELECT 
							DtlID = cal.RowNum 
							,wStoreType = 'STORE_C'
							FROM #sConvertAmtList cal
							FOR XML RAW('ChipTranDtl'), TYPE), 
							
							--轉換成MARKER 貨幣----------------------
							(SELECT 
							RunData = 'Y'					
							,TranID = cal.RowNum 
							,DtlID = cal.RowNum * 10
							,wTranSeq = cal.RowNum * 10
							,RowID = 0
							,wAgentCodeIn = cal.wAgentCodeIn
							,wTransferTranType = 'TO'
							,wTransferType = 'CHIP'
							,wType = 'B'
							,wCompNo = @sLocalCompNo
							,wCageCodeIn = @sLocalCageCodeIn
							,wCounter = @sLocalCounter
							,wAmount = cal.wRealConvertAmt
							,wCurrCode = @sRtnCurrCode
							,wFxRate = 1
							,wFxRateToHKD = cur.wFxRate
														
							--,wRemark = CONCAT(N'貨幣轉換 - ',CAST(CONVERT(REAL,(cal.wRealConvertAmt / cal.wFxRate)/10000) AS VARCHAR(50)), N'萬 ',cal.wCurrCode ,N' 兌換成 ', CAST(CONVERT(REAL,cal.wRealConvertAmt/10000) AS VARCHAR(50)), N'萬 ', @sRtnCurrCode , N' 匯率為 :', CAST(CONVERT(REAL,cal.wFxRate) AS VARCHAR(50)))
							,wRemark = N'' -- By Alfred, #OP19109
							,wSysRemark = CONCAT(N'貨幣轉換 - ',CAST(CONVERT(REAL,(cal.wRealConvertAmt / cal.wFxRate)/10000) AS VARCHAR(50)), N'萬 ',cal.wCurrCode ,N' 兌換成 ', CAST(CONVERT(REAL,cal.wRealConvertAmt/10000) AS VARCHAR(50)), N'萬 ', @sRtnCurrCode , N' 匯率為 :', CAST(CONVERT(REAL,cal.wFxRate) AS VARCHAR(50)))

							FROM #sConvertAmtList cal
							INNER JOIN #sCurrList cur ON cur.wCurr = @sRtnCurrCode AND cur.wToCurr = 'HKD'
							WHERE wRealConvertAmt > 0

							FOR XML RAW('TransferModelDtl'), TYPE),
																					
							(SELECT 
							DtlID = cal.RowNum * 10 
							,wStoreType = 'STORE_C'
							FROM #sConvertAmtList cal
							FOR XML RAW('ChipTranDtl'), TYPE), 

							--存回戶口----------------------
							(SELECT 
							RunData = 'Y'					
							,TranID = cal.RowNum * 10
							,DtlID = cal.RowNum * 100
							,wTranSeq = cal.RowNum * 100
							,RowID = 0
							,wAgentCodeIn = cal.wAgentCodeIn
							,wTransferTranType = 'TO'
							,wTransferType = 'CHIP'
							,wType = 'B'
							,wCompNo = @sLocalCompNo
							,wCageCodeIn = @sLocalCageCodeIn
							,wCounter = @sLocalCounter
							,wAmount = cal.wRealConvertAmt
							,wCurrCode = @sRtnCurrCode
							,wFxRate = 1
							,wFxRateToHKD = cur.wFxRate
														
							--,wRemark = CONCAT(N'貨幣轉換 - ',CAST(CONVERT(REAL,(cal.wRealConvertAmt / cal.wFxRate)/10000) AS VARCHAR(50)), N'萬 ',cal.wCurrCode ,N' 兌換成 ', CAST(CONVERT(REAL,cal.wRealConvertAmt/10000) AS VARCHAR(50)), N'萬 ', @sRtnCurrCode , N' 匯率為 :', CAST(CONVERT(REAL,cal.wFxRate) AS VARCHAR(50)))
							,wRemark = N'' -- By Alfred, #OP19109
							,wSysRemark = CONCAT(N'貨幣轉換 - ',CAST(CONVERT(REAL,(cal.wRealConvertAmt / cal.wFxRate)/10000) AS VARCHAR(50)), N'萬 ',cal.wCurrCode ,N' 兌換成 ', CAST(CONVERT(REAL,cal.wRealConvertAmt/10000) AS VARCHAR(50)), N'萬 ', @sRtnCurrCode , N' 匯率為 :', CAST(CONVERT(REAL,cal.wFxRate) AS VARCHAR(50)))

							FROM #sConvertAmtList cal
							INNER JOIN #sCurrList cur ON cur.wCurr = @sRtnCurrCode AND cur.wToCurr = 'HKD'
							WHERE wRealConvertAmt > 0

							FOR XML RAW('TransferModelDtl'), TYPE),
																					
							(SELECT 
							DtlID = cal.RowNum * 100 
							,wStoreType = 'STORE_C'
							FROM #sConvertAmtList cal
							FOR XML RAW('ChipTranDtl'), TYPE) 

							
							FOR XML PATH('DataSet'))

							IF	(@sTestTransferCentre = 'Y')
							BEGIN
								SELECT N'內部轉帳', @sXMLStr
							END     

							SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'內部轉帳',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11))
							
							--SELECT @sXMLStr
							exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
 
 							IF @pRtnCode > 0 BEGIN
 
								IF	(@sTestTransferCentreError = 'Y')
								BEGIN
									SELECT N'Error 內部轉帳' + @pErrMessage, @sXMLStr
								END
          
								RAISERROR (@pErrMessage, 16, 1);
							END 
				
						END


						-------------------------------------------------------------------------------------------------------------------------
					END
					ELSE
					BEGIN
						-- 交易數 加 存回
						SELECT @sRtnM = SUM(wTranAmt) FROM #TmpSettleData WHERE wTranAgentCodeIn = @sAgentCodeIn
						SET @sRtnM = ROUND(isnull(@sRtnM,0) + isnull(@sStoreLocal_Org,0),@sIOURtnDigit,1)
					END
				END
				ELSE
				BEGIN
					-- 如只有客下只用交易數回
					SELECT @sRtnM = SUM(wTranAmt) FROM #TmpSettleData WHERE wTranAgentCodeIn = @sAgentCodeIn
					SET @sRtnM = ROUND(@sRtnM,@sIOURtnDigit,1)
				END

				--HOLD卡出M 需全回
				IF (ISNULL(@swIsMaxIOU,'N') = 'N' AND @sIsHoldStoreMarker = 'Y') 
				BEGIN

					--回M 總數
					SELECT @sRtnM = SUM(wAmount) ,
					@sRtnCurrCode = ei.wCurrCode
					FROM #sIOUTran_refno ei WHERE 
					ei.wBPlayRefNo = @sRefNo
					AND isnull(wIsVoid,'N') = 'N'
					AND wStatus = 'O'
					AND wTranType in ('CIO','IO','SO','PO')
					AND ei.wRollSource = 'HOLD_STORE'
					GROUP BY ei.wCurrCode
					
					SELECT ct.wAgentCodeIn, ct.wCurrCode AS wCurrCode, SUM(ct.wAmount) AS wHoldAmount, @sRtnM AS wRtnM, CONVERT(DECIMAL(22,6),0) AS wRealBal, CONVERT(DECIMAL(22,6),0) AS wRealHoldAmt, CONVERT(DECIMAL(22,6),0) AS wMissingAmt
					INTO #AutoConvertHoldAmt_HS
					FROM eCapitalTran ct
					INNER JOIN #sIOUTran_refno iou
					ON ct.wIOURefNo = iou.wRefNo
					AND iou.wStatus = 'O'
					AND iou.wTranType in ('CIO','IO','SO','PO')
					WHERE ct.wBPlayRefNo = @sRefNo AND ct.wTranType = 'CS' AND ct.wType = 'H' AND ct.wStatus = 'O' AND ct.wCompNo = @sGameSite AND ct.wIOURefNo IS NOT NULL
					GROUP BY ct.wAgentCodeIn, ct.wCurrCode

					--回M 總數扣減上下數 = 實際需要提卡回M 數字
					DECLARE @sRtnM_HS NUMERIC(18,4) = @sRtnM - (SELECT ISNULL(SUM(wTranAmt),0) FROM #TmpSettleData WHERE wTranAgentCodeIn = (SELECT DISTINCT wAgentCodeIn FROM #AutoConvertHoldAmt_HS))
						- ISNULL(@sStoreLocal ,0) - ISNULL(@pTelebetRtnAmt,0)

					UPDATE acf SET wRtnM = @sRtnM_HS
					FROM #AutoConvertHoldAmt_HS acf	

					--存卡結餘
					;WITH cteAgentbal AS (
						SELECT bal.wAgentCodeIn,bal.wCurrCode,SUM(bal.wStoreCashChip) AS wStoreCashChip , SUM(bal.wHoldChipAmt) AS wHoldChipAmt, 

						(SELECT TOP 1 CASE WHEN @sRateType = 'D' THEN wFxRate  ELSE (1 / @sSourceFxRate) * wFxRate END   
						FROM #sCurrList scl 
						WHERE scl.wCurr = bal.wCurrCode 
						AND scl.wToCurr = CASE WHEN @sRateType = 'D' THEN @sRtnCurrCode ELSE @sSourceCurrCode END) AS wConvertFxRate,

						SUM(bal.wChip_Win) AS wChip_Win,
						SUM(bal.wChip_Store) AS wChip_Store

						FROM dbo.mAgentBal bal 
						WHERE bal.wAgentCodeIn IN (SELECT DISTINCT wAgentCodeIn FROM #AutoConvertHoldAmt_HS)
						--AND (@sRateType = 'D' OR (@sRateType = 'M' AND @sSettleCurrCode <> bal.wCurrCode))
						GROUP BY bal.wAgentCodeIn, bal.wCurrCode      

					), cteData AS (
						SELECT cte.wAgentCodeIn,
							cte.wCurrCode,
							SUM(cte.wStoreCashChip) AS wStoreCashChip,
							SUM(cte.wHoldChipAmt) AS wHoldChipAmt,
							cte.wConvertFxRate,
							SUM(cte.wChip_Win) AS wChip_Win,
							SUM(cte.wChip_Store) AS wChip_Store
						FROM cteAgentbal cte
						GROUP BY cte.wAgentCodeIn,
							cte.wCurrCode,
							cte.wConvertFxRate
					)
								
					SELECT bal.wAgentCodeIn,bal.wCurrCode, bal.wStoreCashChip , bal.wHoldChipAmt, bal.wConvertFxRate,
					FLOOR(CASE WHEN (bal.wCurrCode = @sRtnCurrCode AND  @sRtnCurrCode = @sSourceCurrCode) OR bal.wChip_Win <= 0 THEN 0 ELSE 
					CASE WHEN (bal.wChip_Win - bal.wHoldChipAmt + acf.wHoldAmount) > 0 THEN (bal.wChip_Win - bal.wHoldChipAmt + acf.wHoldAmount) ELSE 0 END * wConvertFxRate
					END) AS wConvertAmt_Win,

					FLOOR(CASE WHEN (bal.wCurrCode = @sRtnCurrCode AND  @sRtnCurrCode = @sSourceCurrCode) OR bal.wChip_Store <= 0 THEN 0 ELSE 
					(bal.wChip_Store - CASE WHEN (bal.wChip_Win - bal.wHoldChipAmt + acf.wHoldAmount) > 0 THEN 0 ELSE (bal.wChip_Win - bal.wHoldChipAmt + acf.wHoldAmount) * -1 END) * wConvertFxRate 
					END) AS wConvertAmt_Store
					INTO #TmpAgentBal_Exchange_HS
					FROM cteAgentbal bal 
					LEFT JOIN #AutoConvertHoldAmt_HS acf
					ON bal.wCurrCode = acf.wCurrCode
					AND bal.wAgentCodeIn = acf.wAgentCodeIn
						            
					--SELECT N'存卡結餘',* FROM #TmpAgentBal_Exchange_HS
					
					--計算相同貨幣直接回M 不足額
					--如果wMissingAmt = 負數則有足夠餘額
					UPDATE acf SET acf.wRealHoldAmt = wHoldChipAmt - wHoldAmount
					, wRealBal = mab.wStoreCashChip - (wHoldChipAmt - wHoldAmount)
					, wMissingAmt = @sRtnM_HS - ((mab.wStoreCashChip - (wHoldChipAmt - wHoldAmount)) * CASE WHEN @sRtnCurrCode <> acf.wCurrCode THEN mab.wConvertFxRate ELSE 1 END)
					FROM #AutoConvertHoldAmt_HS acf
					INNER JOIN #TmpAgentBal_Exchange_HS mab 
					ON acf.wAgentCodeIn = mab.wAgentCodeIn
					AND mab.wCurrCode = acf.wCurrCode;

					--SELECT * FROM #AutoConvertHoldAmt_HS
					
					--其餘貨幣可回M金額
					UPDATE scs SET 
					scs.wAgentCodeIn = bal.wAgentCodeIn,
					scs.wConvertAmt = CASE WHEN scs.wStoreType = 'STORE_C' THEN bal.wConvertAmt_Store ELSE bal.wConvertAmt_Win END ,
					scs.wFxRate = bal.wConvertFxRate
					FROM #sConvertAmtList scs
					INNER JOIN #TmpAgentBal_Exchange_HS bal
					ON scs.wCurrCode = bal.wCurrCode
					AND (bal.wConvertAmt_Win > 0 OR bal.wConvertAmt_Store > 0)

					DELETE FROM #sConvertAmtList WHERE wConvertAmt = 0

					--SELECT * FROM #sConvertAmtList
									
					IF (SELECT SUM(wConvertAmt) FROM #sConvertAmtList) < (SELECT SUM(wMissingAmt) FROM #AutoConvertHoldAmt_HS)
					BEGIN
						SET @pErrMessage = N'結存不足以回M'
						RAISERROR (@pErrMessage, 16, 1);
					END
					
					--SELECT 1,* FROM #sConvertAmtList

					--Update Month Rate CurrCode first
					IF @sRateType = 'M' AND @sRtnCurrCode != @sSourceCurrCode
					BEGIN
						SELECT @sMissingAmt = SUM(wRtnM), @sMissingAmt_org = SUM(wRtnM) FROM #AutoConvertHoldAmt_HS

						UPDATE scs SET
						scs.wRealConvertAmt = CASE WHEN scs.wConvertAmt >= @sMissingAmt_org THEN @sMissingAmt_org ELSE scs.wConvertAmt END,
						@sMissingAmt_org = CASE WHEN @sMissingAmt != @sMissingAmt_org THEN @sMissingAmt ELSE @sMissingAmt_org END, 
						@sMissingAmt = CASE WHEN scs.wConvertAmt >= @sMissingAmt THEN 0 ELSE @sMissingAmt - scs.wConvertAmt END						
						FROM #sConvertAmtList scs WHERE scs.wCurrCode = @sSourceCurrCode
					END

					SELECT @sMissingAmt = SUM(wMissingAmt), @sMissingAmt_org = SUM(wMissingAmt) FROM #AutoConvertHoldAmt_HS

					UPDATE scs SET
					scs.wRealConvertAmt = CASE WHEN scs.wConvertAmt >= @sMissingAmt_org THEN @sMissingAmt_org ELSE scs.wConvertAmt END,
					@sMissingAmt_org = CASE WHEN @sMissingAmt != @sMissingAmt_org THEN @sMissingAmt ELSE @sMissingAmt_org END, 
					@sMissingAmt = CASE WHEN scs.wConvertAmt >= @sMissingAmt THEN 0 ELSE @sMissingAmt - scs.wConvertAmt END						
					FROM #sConvertAmtList scs WHERE scs.wCurrCode != @sSourceCurrCode
	
					--SELECT 2,* FROM #sConvertAmtList

						
					--Reorder
					;WITH cteData AS (
						SELECT ROW_NUMBER() OVER (ORDER BY CASE WHEN cal.wCurrCode = @sRtnCurrCode THEN 0 ELSE 1 END, RowNum) AS RN, 
						cal.RowNum 
						FROM #sConvertAmtList cal
					)
					UPDATE cal SET 
					cal.RowNum = RN
					FROM #sConvertAmtList cal
					INNER JOIN cteData cd ON cd.RowNum = cal.RowNum;
            
					--SELECT * FROM #sConvertAmtList

					--提前解凍
					IF (@sIsRetruenHold > 0 AND (SELECT COUNT(*) FROM eCapitalTran WHERE wBPlayRefNo = @sRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wCompNo = @sGameSite AND wIOURefNo IS NOT NULL) > 0)
					BEGIN
					
						SET @sXMLStr = '';
																																																																											
						SET @sXMLStr = (SELECT																																																																											 
						(SELECT 
						wMainCompNo	= @pMainCompNo
						,wMainCageCodeIn = @pMainCageCodeIn
						,wMainCounter = @pMainCounter
						,wCompNo 	
						,wCageCodeIn
						,wCounter
						,wUpdBy	= @pUpdBy	
						,wAuthBy = @pAuthBy
						,wDepositor	= @sCustomerCName
						,wCustomerRid = @sCustomerRid
						,wIDNo = ''
						,wFuncCd = 'spa.SetBPlayExchange'	
						,wAgentCodeIn

						FROM eCapitalTran WHERE wBPlayRefNo = @sRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wCompNo = @sGameSite AND wIOURefNo IS NOT NULL
						FOR XML RAW('TransferModel'), TYPE) ,
				
						(SELECT 
						RunData = 'Y'					
						,TranID = ROW_NUMBER() OVER (ORDER BY RowID)
						,DtlID = ROW_NUMBER() OVER (ORDER BY RowID)
						,wTranSeq = '1'
						,RowID
						,wAgentCodeIn
						,wTransferTranType = 'FROM'
						,wTransferType = 'CAPITAL'
						,wType = 'H'
						,wCompNo
						,wCageCodeIn
						,wCounter
						,wAmount
						,wCurrCode

						,wFxRate = 1
						,wFxRateToHKD = wFxRate
						,wRefNo

						--,wRemark = CASE WHEN @sIsSecretPlay = 'Y' THEN N'解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(real,wAmount/10000) AS VARCHAR(50)) + N'萬' 
						--			ELSE N'B數單 '+ @sRefNo + N' - 解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(real,wAmount/10000) AS VARCHAR(50)) + N'萬 結算金額:上下數' + 
						--			(CASE WHEN @pCapitalRealWinLoss <0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(real,@pCapitalRealWinLoss/10000)) AS VARCHAR(50)) + N'萬 ' + CONVERT(VARCHAR(50), DATEADD(HOUR,8,GETUTCDATE()), 20) END

						,wRemark = N'' -- By Alfred, #OP19109

						,wSysRemark = N'B數單 '+ @sRefNo + N' - 解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(real,wAmount/10000) AS VARCHAR(50)) + N'萬 結算金額:上下數' + 
									(CASE WHEN @pCapitalRealWinLoss <0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(real,@pCapitalRealWinLoss/10000)) AS VARCHAR(50)) + N'萬 ' + CONVERT(VARCHAR(50), DATEADD(HOUR,8,GETUTCDATE()), 20)

						FROM eCapitalTran WHERE wBPlayRefNo = @sRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wCompNo = @sGameSite AND wIOURefNo IS NOT NULL
						FOR XML RAW('TransferModelDtl'), TYPE), 

						(SELECT 
						RunData = 'Y'					
						,TranID = ROW_NUMBER() OVER (ORDER BY RowID)
						,DtlID = ROW_NUMBER() OVER (ORDER BY RowID) + (SELECT COUNT(*) FROM eCapitalTran WHERE wBPlayRefNo = @sRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wCompNo = @sGameSite)
						,wTranSeq = '2'
						,RowID = 0
						,wAgentCodeIn
						,wTransferTranType = 'TO'
						,wTransferType = 'CASH'
						,wType = 'CASH'
						,wCompNo 
						,wCageCodeIn
						,wCounter
						,wAmount
						,wCurrCode 
				
						,wFxRate = 1
						,wFxRateToHKD = wFxRate
						,wRefNo 

						--,wRemark = CASE WHEN @sIsSecretPlay = 'Y' THEN N'解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(real,wAmount/10000) AS VARCHAR(50)) + N'萬'
						--			ELSE N'B數單 '+ @sRefNo + N' - 解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(real,wAmount/10000) AS VARCHAR(50)) + N'萬 結算金額:上下數' + 
						--			(CASE WHEN @pCapitalRealWinLoss <0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(real,@pCapitalRealWinLoss/10000)) AS VARCHAR(50)) + N'萬 ' + CONVERT(VARCHAR(50), DATEADD(HOUR,8,GETUTCDATE()), 20) END

						,wRemark = N'' -- By Alfred, #OP19109

						,wSysRemark = N'B數單 '+ @sRefNo + N' - 解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(real,wAmount/10000) AS VARCHAR(50)) + N'萬 結算金額:上下數' + 
									(CASE WHEN @pCapitalRealWinLoss <0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(real,@pCapitalRealWinLoss/10000)) AS VARCHAR(50)) + N'萬 ' + CONVERT(VARCHAR(50), DATEADD(HOUR,8,GETUTCDATE()), 20)

						FROM eCapitalTran WHERE wBPlayRefNo = @sRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wCompNo = @sGameSite AND wIOURefNo IS NOT NULL
						FOR XML RAW('TransferModelDtl'), TYPE), 

						(SELECT 
						DtlID = ROW_NUMBER() OVER (ORDER BY RowID)
						,wOperateRefNo 
						,wOrgDate	
						,wBPlayRefNo 
						,wDayIssueInterest
						,wRate 
						,wIOURefNo 
						,wIsVoid
						,wIOURid 
						,wIOUType 
						,wForeignTourNo 
						,wFBPlayRefNo 
						,wForeignRefNo 
						,wAmountHKD 
						,wTtlAmt = wAmount
						,wMType 
						,wAmount_ToNew = 0 

						FROM eCapitalTran WHERE wBPlayRefNo = @sRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wCompNo = @sGameSite AND wIOURefNo IS NOT NULL
						FOR XML RAW('CapitalTranDtl'), TYPE) 

						FOR XML PATH('DataSet'))

						IF	(@sTestTransferCentre = 'Y')
						BEGIN
							SELECT N'解凍', @sXMLStr
						END     

						SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'解凍',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11))

						exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
 
						IF @pRtnCode > 0 BEGIN
 
							IF	(@sTestTransferCentreError = 'Y')
							BEGIN
								SELECT N'Error 解凍',@sXMLStr
							END
        
							RAISERROR (@pErrMessage, 16, 1);
						END 
										
					END 

					SET @sLoopCount = 0
					--同回M 貨幣相同+月匯
					SELECT @sLoopCount = COUNT(*) FROM #sConvertAmtList WHERE wRealConvertAmt > 0 AND wCurrCode = @sRtnCurrCode AND @sRateType = 'M';

					IF @sLoopCount > 0
					BEGIN 

						SET @sXMLStr = '';
																																																																											
						SET @sXMLStr = (SELECT																																																																											 
						(SELECT TOP 1
						wMainCompNo	= @pMainCompNo
						,wMainCageCodeIn = @pMainCageCodeIn
						,wMainCounter = @pMainCounter
						,wCompNo = @sLocalCompNo	
						,wCageCodeIn = @sLocalCageCodeIn
						,wCounter = @sLocalCounter
						,wUpdBy	= @pUpdBy	
						,wAuthBy = @pAuthBy
						,wDepositor	= @sCustomerCName
						,wCustomerRid = @sCustomerRid
						,wIDNo = ''
						,wFuncCd = 'spa.SetBPlayExchange'	
						,wAgentCodeIn
						,wSearchOverSea = 'Y'
						,wWithStore = 'Y'
						,wSelfTransfer = 'Y'
						FROM #AutoConvertHoldAmt_HS
						FOR XML RAW('TransferModel'), TYPE) ,

						--提取兌換 貨幣----------------------
						(SELECT 
						RunData = 'Y'					
						,TranID = cal.RowNum
						,DtlID = cal.RowNum 
						,wTranSeq = cal.RowNum
						,RowID = 0
						,wAgentCodeIn = cal.wAgentCodeIn
						,wTransferTranType = 'FROM'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo = 0
						,wCageCodeIn = ''
						,wCounter = ''
						,wAmount = FLOOR(cal.wRealConvertAmt / cal.wFxRate)
						,wCurrCode = cal.wCurrCode 
						,wFxRate = cal.wFxRate
						,wFxRateToHKD = cur.wFxRate 

						--,wRemark = CONCAT(N'貨幣轉換 - ',CAST(CONVERT(REAL,FLOOR(cal.wRealConvertAmt / cal.wFxRate)/10000) AS VARCHAR(50)), N'萬 ',cal.wCurrCode ,N' 兌換成 ', CAST(CONVERT(REAL,cal.wRealConvertAmt/10000) AS VARCHAR(50)), N'萬 ', @sRtnCurrCode , N' 匯率為 :', CAST(CONVERT(REAL,cal.wFxRate) AS VARCHAR(50)))
						,wRemark = N'' -- By Alfred, #OP19109
						,wSysRemark = CONCAT(N'貨幣轉換 - ',CAST(CONVERT(REAL,FLOOR(cal.wRealConvertAmt / cal.wFxRate)/10000) AS VARCHAR(50)), N'萬 ',cal.wCurrCode ,N' 兌換成 ', CAST(CONVERT(REAL,cal.wRealConvertAmt/10000) AS VARCHAR(50)), N'萬 ', @sRtnCurrCode , N' 匯率為 :', CAST(CONVERT(REAL,cal.wFxRate) AS VARCHAR(50)))
						FROM #sConvertAmtList cal
						INNER JOIN #sCurrList cur ON cal.wCurrCode = cur.wCurr AND cur.wToCurr = 'HKD'
						WHERE wRealConvertAmt > 0
						AND wCurrCode = @sRtnCurrCode
						ORDER BY cal.RowNum
						FOR XML RAW('TransferModelDtl'), TYPE), 

						(SELECT 
						DtlID = cal.RowNum 
						,wStoreType = 'STORE_C'
						FROM #sConvertAmtList cal
						FOR XML RAW('ChipTranDtl'), TYPE), 

						--轉換成MARKER 貨幣----------------------
						(SELECT 
						RunData = 'Y'					
						,TranID = cal.RowNum 
						,DtlID = cal.RowNum + 1
						,wTranSeq = cal.RowNum + 1
						,RowID = 0
						,wAgentCodeIn = @sAgentCodeIn_ExChangeDiff
						,wTransferTranType = 'TO'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo = @sLocalCompNo
						,wCageCodeIn = @sLocalCageCodeIn
						,wCounter = @sLocalCounter
						,wAmount = FLOOR(cal.wRealConvertAmt / cal.wFxRate)
						,wCurrCode = cal.wCurrCode 
						,wFxRate = cal.wFxRate
						,wFxRateToHKD = cur.wFxRate 
														
						--,wRemark = CONCAT(N'貨幣轉換 - ',CAST(CONVERT(REAL,FLOOR(cal.wRealConvertAmt / cal.wFxRate)/10000) AS VARCHAR(50)), N'萬 ',cal.wCurrCode ,N' 兌換成 ', CAST(CONVERT(REAL,cal.wRealConvertAmt/10000) AS VARCHAR(50)), N'萬 ', @sRtnCurrCode , N' 匯率為 :', CAST(CONVERT(REAL,cal.wFxRate) AS VARCHAR(50)))
						,wRemark = N'' -- By Alfred, #OP19109
						,wSysRemark = CONCAT(N'貨幣轉換 - ',CAST(CONVERT(REAL,FLOOR(cal.wRealConvertAmt / cal.wFxRate)/10000) AS VARCHAR(50)), N'萬 ',cal.wCurrCode ,N' 兌換成 ', CAST(CONVERT(REAL,cal.wRealConvertAmt/10000) AS VARCHAR(50)), N'萬 ', @sRtnCurrCode , N' 匯率為 :', CAST(CONVERT(REAL,cal.wFxRate) AS VARCHAR(50)))

						FROM #sConvertAmtList cal
						INNER JOIN #sCurrList cur ON cur.wCurr = @sRtnCurrCode AND cur.wToCurr = 'HKD'
						WHERE wRealConvertAmt > 0
						AND wCurrCode = @sRtnCurrCode
						ORDER BY cal.RowNum

						FOR XML RAW('TransferModelDtl'), TYPE),
																					
						(SELECT 
						DtlID = cal.RowNum + 1
						,wStoreType = 'STORE_C'
						FROM #sConvertAmtList cal
						FOR XML RAW('ChipTranDtl'), TYPE), 

						--提取海匯----------------------

						(SELECT 
						RunData = 'Y'					
						,TranID = cal.RowNum + 1
						,DtlID = cal.RowNum * 10
						,wTranSeq = cal.RowNum * 10
						,RowID = 0
						,wAgentCodeIn = @sAgentCodeIn_ExChangeDiff
						,wTransferTranType = 'FROM'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo = @sLocalCompNo
						,wCageCodeIn = @sLocalCageCodeIn
						,wCounter = @sLocalCounter
						,wAmount = cal.wRealConvertAmt
						,wCurrCode = @sRtnCurrCode
						,wFxRate = 1
						,wFxRateToHKD = cur.wFxRate
														
						--,wRemark = CONCAT(N'貨幣轉換 - ',CAST(CONVERT(REAL,FLOOR(cal.wRealConvertAmt / cal.wFxRate)/10000) AS VARCHAR(50)), N'萬 ',cal.wCurrCode ,N' 兌換成 ', CAST(CONVERT(REAL,cal.wRealConvertAmt/10000) AS VARCHAR(50)), N'萬 ', @sRtnCurrCode , N' 匯率為 :', CAST(CONVERT(REAL,cal.wFxRate) AS VARCHAR(50)))
						,wRemark = N'' -- By Alfred, #OP19109
						,wSysRemark = CONCAT(N'貨幣轉換 - ',CAST(CONVERT(REAL,FLOOR(cal.wRealConvertAmt / cal.wFxRate)/10000) AS VARCHAR(50)), N'萬 ',cal.wCurrCode ,N' 兌換成 ', CAST(CONVERT(REAL,cal.wRealConvertAmt/10000) AS VARCHAR(50)), N'萬 ', @sRtnCurrCode , N' 匯率為 :', CAST(CONVERT(REAL,cal.wFxRate) AS VARCHAR(50)))

						FROM #sConvertAmtList cal
						INNER JOIN #sCurrList cur ON cur.wCurr = @sRtnCurrCode AND cur.wToCurr = 'HKD'
						WHERE wRealConvertAmt > 0
						AND wCurrCode = @sRtnCurrCode
						ORDER BY cal.RowNum

						FOR XML RAW('TransferModelDtl'), TYPE),
																					
						(SELECT 
						DtlID = cal.RowNum * 10
						,wStoreType = 'STORE_C'
						FROM #sConvertAmtList cal
						FOR XML RAW('ChipTranDtl'), TYPE),


						--存回戶口----------------------
						(SELECT 
						RunData = 'Y'					
						,TranID = cal.RowNum + 1
						,DtlID = cal.RowNum * 11
						,wTranSeq = cal.RowNum * 11
						,RowID = 0
						,wAgentCodeIn = cal.wAgentCodeIn
						,wTransferTranType = 'TO'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo = @sLocalCompNo
						,wCageCodeIn = @sLocalCageCodeIn
						,wCounter = @sLocalCounter
						,wAmount = cal.wRealConvertAmt
						,wCurrCode = @sRtnCurrCode
						,wFxRate = 1
						,wFxRateToHKD = cur.wFxRate
														
						--,wRemark = CONCAT(N'貨幣轉換 - ',CAST(CONVERT(REAL,FLOOR(cal.wRealConvertAmt / cal.wFxRate)/10000) AS VARCHAR(50)), N'萬 ',cal.wCurrCode ,N' 兌換成 ', CAST(CONVERT(REAL,cal.wRealConvertAmt/10000) AS VARCHAR(50)), N'萬 ', @sRtnCurrCode , N' 匯率為 :', CAST(CONVERT(REAL,cal.wFxRate) AS VARCHAR(50)))
						,wRemark = N'' -- By Alfred, #OP19109
						,wSysRemark = CONCAT(N'貨幣轉換 - ',CAST(CONVERT(REAL,FLOOR(cal.wRealConvertAmt / cal.wFxRate)/10000) AS VARCHAR(50)), N'萬 ',cal.wCurrCode ,N' 兌換成 ', CAST(CONVERT(REAL,cal.wRealConvertAmt/10000) AS VARCHAR(50)), N'萬 ', @sRtnCurrCode , N' 匯率為 :', CAST(CONVERT(REAL,cal.wFxRate) AS VARCHAR(50)))

						FROM #sConvertAmtList cal
						INNER JOIN #sCurrList cur ON cur.wCurr = @sRtnCurrCode AND cur.wToCurr = 'HKD'
						WHERE wRealConvertAmt > 0
						AND wCurrCode = @sRtnCurrCode
						ORDER BY cal.RowNum

						FOR XML RAW('TransferModelDtl'), TYPE),
																					
						(SELECT 
						DtlID = cal.RowNum * 11 
						,wStoreType = 'STORE_C'
						FROM #sConvertAmtList cal
						WHERE wRealConvertAmt > 0
						FOR XML RAW('ChipTranDtl'), TYPE) 

							
						FOR XML PATH('DataSet'))

						IF	(@sTestTransferCentre = 'Y')
						BEGIN
							SELECT N'內部轉帳', @sXMLStr
						END     

						SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'內部轉帳',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11))
							
						--SELECT @sXMLStr
						exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
 
 						IF @pRtnCode > 0 BEGIN
 
							IF	(@sTestTransferCentreError = 'Y')
							BEGIN
								SELECT N'Error 內部轉帳' + @pErrMessage, @sXMLStr
							END
          
							RAISERROR (@pErrMessage, 16, 1);
						END 
				
					END

					SET @sLoopCount = 0
					--同回M 貨幣不同
					SELECT @sLoopCount = COUNT(*) FROM #sConvertAmtList WHERE wRealConvertAmt > 0 AND wCurrCode != @sRtnCurrCode;
					
					IF @sLoopCount > 0
					BEGIN 

						SET @sXMLStr = '';
																																																																											
						SET @sXMLStr = (SELECT																																																																											 
						(SELECT TOP 1
						wMainCompNo	= @pMainCompNo
						,wMainCageCodeIn = @pMainCageCodeIn
						,wMainCounter = @pMainCounter
						,wCompNo = @sLocalCompNo	
						,wCageCodeIn = @sLocalCageCodeIn
						,wCounter = @sLocalCounter
						,wUpdBy	= @pUpdBy	
						,wAuthBy = @pAuthBy
						,wDepositor	= @sCustomerCName
						,wCustomerRid = @sCustomerRid
						,wIDNo = ''
						,wFuncCd = 'spa.SetBPlayExchange'	
						,wAgentCodeIn
						,wSearchOverSea = 'Y'
						,wWithStore = 'Y'
						,wSelfTransfer = 'Y'
						,wRateBase = @sRateType
						FROM #AutoConvertHoldAmt_HS
						FOR XML RAW('TransferModel'), TYPE) ,

						--提取兌換 貨幣----------------------
						(SELECT 
						RunData = 'Y'					
						,TranID = cal.RowNum
						,DtlID = cal.RowNum 
						,wTranSeq = cal.RowNum
						,RowID = 0
						,wAgentCodeIn = cal.wAgentCodeIn
						,wTransferTranType = 'FROM'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo = 0
						,wCageCodeIn = ''
						,wCounter = ''
						,wAmount = FLOOR(cal.wRealConvertAmt / cal.wFxRate)
						,wCurrCode = cal.wCurrCode 
						,wFxRate = cal.wFxRate
						,wFxRateToHKD = cur.wFxRate 

						--,wRemark = CONCAT(N'貨幣轉換 - ',CAST(CONVERT(REAL,FLOOR(cal.wRealConvertAmt / cal.wFxRate)/10000) AS VARCHAR(50)), N'萬 ',cal.wCurrCode ,N' 兌換成 ', CAST(CONVERT(REAL,cal.wRealConvertAmt/10000) AS VARCHAR(50)), N'萬 ', @sRtnCurrCode , N' 匯率為 :', CAST(CONVERT(REAL,cal.wFxRate) AS VARCHAR(50)))
						,wRemark = N'' -- By Alfred, #OP19109
						,wSysRemark = CONCAT(N'貨幣轉換 - ',CAST(CONVERT(REAL,FLOOR(cal.wRealConvertAmt / cal.wFxRate)/10000) AS VARCHAR(50)), N'萬 ',cal.wCurrCode ,N' 兌換成 ', CAST(CONVERT(REAL,cal.wRealConvertAmt/10000) AS VARCHAR(50)), N'萬 ', @sRtnCurrCode , N' 匯率為 :', CAST(CONVERT(REAL,cal.wFxRate) AS VARCHAR(50)))
						FROM #sConvertAmtList cal
						INNER JOIN #sCurrList cur ON cal.wCurrCode = cur.wCurr AND cur.wToCurr = 'HKD'
						WHERE wRealConvertAmt > 0
						AND wCurrCode != @sRtnCurrCode
						ORDER BY cal.RowNum
						FOR XML RAW('TransferModelDtl'), TYPE), 

						(SELECT 
						DtlID = cal.RowNum 
						,wStoreType = 'STORE_C'
						FROM #sConvertAmtList cal
						INNER JOIN #sCurrList cur ON cal.wCurrCode = cur.wCurr AND cur.wToCurr = 'HKD'
						WHERE wRealConvertAmt > 0
						AND wCurrCode != @sRtnCurrCode
						ORDER BY cal.RowNum
						FOR XML RAW('ChipTranDtl'), TYPE), 

						--轉換成MARKER 貨幣----------------------
						(SELECT 
						RunData = 'Y'					
						,TranID = cal.RowNum 
						,DtlID = cal.RowNum * 10
						,wTranSeq = cal.RowNum * 10
						,RowID = 0
						,wAgentCodeIn = cal.wAgentCodeIn
						,wTransferTranType = 'TO'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo = @sLocalCompNo
						,wCageCodeIn = @sLocalCageCodeIn
						,wCounter = @sLocalCounter
						,wAmount = cal.wRealConvertAmt
						,wCurrCode = @sRtnCurrCode
						,wFxRate = 1
						,wFxRateToHKD = cur.wFxRate
														
						--,wRemark = CONCAT(N'貨幣轉換 - ',CAST(CONVERT(REAL,FLOOR(cal.wRealConvertAmt / cal.wFxRate)/10000) AS VARCHAR(50)), N'萬 ',cal.wCurrCode ,N' 兌換成 ', CAST(CONVERT(REAL,cal.wRealConvertAmt/10000) AS VARCHAR(50)), N'萬 ', @sRtnCurrCode , N' 匯率為 :', CAST(CONVERT(REAL,cal.wFxRate) AS VARCHAR(50)))
						,wRemark = N'' -- By Alfred, #OP19109
						,wSysRemark = CONCAT(N'貨幣轉換 - ',CAST(CONVERT(REAL,FLOOR(cal.wRealConvertAmt / cal.wFxRate)/10000) AS VARCHAR(50)), N'萬 ',cal.wCurrCode ,N' 兌換成 ', CAST(CONVERT(REAL,cal.wRealConvertAmt/10000) AS VARCHAR(50)), N'萬 ', @sRtnCurrCode , N' 匯率為 :', CAST(CONVERT(REAL,cal.wFxRate) AS VARCHAR(50)))

						FROM #sConvertAmtList cal
						INNER JOIN #sCurrList cur ON cur.wCurr = @sRtnCurrCode AND cur.wToCurr = 'HKD'
						WHERE wRealConvertAmt > 0
						AND wCurrCode != @sRtnCurrCode
						ORDER BY cal.RowNum

						FOR XML RAW('TransferModelDtl'), TYPE),
																					
						(SELECT 
						DtlID = cal.RowNum * 10 
						,wStoreType = 'STORE_C'
						FROM #sConvertAmtList cal
						INNER JOIN #sCurrList cur ON cur.wCurr = @sRtnCurrCode AND cur.wToCurr = 'HKD'
						WHERE wRealConvertAmt > 0
						AND wCurrCode != @sRtnCurrCode
						ORDER BY cal.RowNum
						FOR XML RAW('ChipTranDtl'), TYPE), 

						--存回戶口----------------------
						(SELECT 
						RunData = 'Y'					
						,TranID = cal.RowNum * 10
						,DtlID = cal.RowNum * 100
						,wTranSeq = cal.RowNum * 100
						,RowID = 0
						,wAgentCodeIn = cal.wAgentCodeIn
						,wTransferTranType = 'TO'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo = @sLocalCompNo
						,wCageCodeIn = @sLocalCageCodeIn
						,wCounter = @sLocalCounter
						,wAmount = cal.wRealConvertAmt
						,wCurrCode = @sRtnCurrCode
						,wFxRate = 1
						,wFxRateToHKD = cur.wFxRate
														
						--,wRemark = CONCAT(N'貨幣轉換 - ',CAST(CONVERT(REAL,FLOOR(cal.wRealConvertAmt / cal.wFxRate)/10000) AS VARCHAR(50)), N'萬 ',cal.wCurrCode ,N' 兌換成 ', CAST(CONVERT(REAL,cal.wRealConvertAmt/10000) AS VARCHAR(50)), N'萬 ', @sRtnCurrCode , N' 匯率為 :', CAST(CONVERT(REAL,cal.wFxRate) AS VARCHAR(50)))
						,wRemark = N'' -- By Alfred, #OP19109
						,wSysRemark = CONCAT(N'貨幣轉換 - ',CAST(CONVERT(REAL,FLOOR(cal.wRealConvertAmt / cal.wFxRate)/10000) AS VARCHAR(50)), N'萬 ',cal.wCurrCode ,N' 兌換成 ', CAST(CONVERT(REAL,cal.wRealConvertAmt/10000) AS VARCHAR(50)), N'萬 ', @sRtnCurrCode , N' 匯率為 :', CAST(CONVERT(REAL,cal.wFxRate) AS VARCHAR(50)))

						FROM #sConvertAmtList cal
						INNER JOIN #sCurrList cur ON cur.wCurr = @sRtnCurrCode AND cur.wToCurr = 'HKD'
						WHERE wRealConvertAmt > 0
						AND wCurrCode != @sRtnCurrCode
						ORDER BY cal.RowNum

						FOR XML RAW('TransferModelDtl'), TYPE),
																					
						(SELECT 
						DtlID = cal.RowNum * 100 
						,wStoreType = 'STORE_C'
						FROM #sConvertAmtList cal
						WHERE wRealConvertAmt > 0
						FOR XML RAW('ChipTranDtl'), TYPE) 

							
						FOR XML PATH('DataSet'))

						IF	(@sTestTransferCentre = 'Y')
						BEGIN
							SELECT N'內部轉帳', @sXMLStr
						END     

						SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'內部轉帳',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11))
							
						--SELECT @sXMLStr
						exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
 
 						IF @pRtnCode > 0 BEGIN
 
							IF	(@sTestTransferCentreError = 'Y')
							BEGIN
								SELECT N'Error 內部轉帳' + @pErrMessage, @sXMLStr
							END
          
							RAISERROR (@pErrMessage, 16, 1);
						END 
				
					END

				-------------------------------------------------------------------------------------------------------------------------
				END
				-------------------------------------------

				SET @sRtnM = @sRtnM + ISNULL(@pTelebetRtnAmt,0)

				--Check More than one (加彩)
				INSERT INTO #TmpIOULst
				(RowID,wRefNo,wAmount,wMaxIOUHoldAmt)
				SELECT 
				RowID,wRefNo,
				CASE WHEN wAmount - wMaxIOUHoldAmt - wTotSetAmt > 0 THEN wAmount - wMaxIOUHoldAmt - wTotSetAmt ELSE 0 END,
				CASE WHEN wAmount - wTotSetAmt > wMaxIOUHoldAmt THEN wMaxIOUHoldAmt ELSE wAmount - wTotSetAmt END AS wMaxIOUHoldAmt
				FROM #sIOUTran_refno WHERE wBPlayRefNo = @sRefNo 
				AND isnull(wIsVoid,'N') = 'N'
				AND wStatus = 'O'
				AND wTranType in ('CIO','IO','SO','PO')

				--Correct Rtn Amt
				UPDATE #TmpIOULst SET 
				@sIOUCount = @sIOUCount + wAmount,
				wRtnAmt = CASE WHEN @sRtnM > @sIOUCount THEN wAmount ELSE @sRtnM - (@sIOUCount - wAmount) END

				--Correct Rtn MaxHold Amt
				UPDATE #TmpIOULst SET 
				@sIOUCount = @sIOUCount + wMaxIOUHoldAmt,
				wRtnAmt = wRtnAmt + CASE WHEN @sRtnM > @sIOUCount THEN wMaxIOUHoldAmt ELSE CASE WHEN @sRtnM - (@sIOUCount - wMaxIOUHoldAmt) > 0 THEN @sRtnM - (@sIOUCount - wMaxIOUHoldAmt) ELSE 0 END END

				------------------------------------------------------------------------------------------------------
				SELECT @sLoopCount = COUNT(*) FROM #TmpIOULst WHERE wRtnAmt > 0
				
				IF @sLoopCount > 0 
				BEGIN 

					SET @sXMLStr = '';
																																																																											
					SET @sXMLStr = (SELECT																																																																											 
					(SELECT TOP 1
					wMainCompNo	= @pMainCompNo
					,wMainCageCodeIn = @pMainCageCodeIn
					,wMainCounter = @pMainCounter
					,wCompNo 	
					,wCageCodeIn
					,wCounter
					,wUpdBy	= @pUpdBy	
					,wAuthBy = @pAuthBy
					,wDepositor	= @sCustomerCName
					,wCustomerRid = @sCustomerRid
					,wIDNo = ''
					,wFuncCd = 'spa.SetBPlayExchange'	
					,wAgentCodeIn
					,wSearchOverSea = 'Y'
					FROM eIOUTran iou
					INNER JOIN #TmpIOULst tmp ON iou.RowID = tmp.RowID
					WHERE tmp.wRtnAmt > 0
					FOR XML RAW('TransferModel'), TYPE) ,

					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = @sLoopCount 
					,wTranSeq = '1'
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeIn
					,wTransferTranType = 'FROM'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = 0
					,wCageCodeIn = ''
					,wCounter = ''
					,wAmount = CASE WHEN @sCapitalCurrCode <> @sSettleCurrCode THEN wRtnAmt * @sCapitalFxRate / @sCapitalFxRateDiv ELSE wRtnAmt END 
					,wCurrCode = CASE WHEN @sCapitalCurrCode <> @sSettleCurrCode THEN @sSettleCurrCode ELSE wCurrCode END 
					,wFxRate = CASE WHEN @sCapitalCurrCode <> @sSettleCurrCode THEN 1 / @sCapitalFxRate * @sCapitalFxRateDiv ELSE 1 END
					,wFxRateToHKD = CASE WHEN @sCapitalCurrCode <> @sSettleCurrCode THEN Capcur.wFxRate ELSE cur.wFxRate END
					,wRefNo = @sRefNo
					--,wRemark = N'B數單 '+@sRefNo+' - ' + @sAgentCode + N' 轉出' + CAST(CONVERT(real,tmp.wRtnAmt/10000) AS VARCHAR(50)) + N'萬 回M單 ' + iou.wRefNo
					--,wSysRemark = N'B數單 '+@sRefNo+' - ' + @sAgentCode + N' 轉出' + CAST(CONVERT(real,tmp.wRtnAmt/10000) AS VARCHAR(50)) + N'萬 回M單 ' + iou.wRefNo
					--,wRemark =CASE WHEN @sIsSecretPlay = 'Y' THEN '' ELSE N'B數單 '+@sRefNo+' - ' END + @sAgentCode + Grpiou.wRemark
					--,wRemark = @sAgentCode + Grpiou.wRemark
					,wRemark = N'' -- By Alfred, #OP19109
					,wSysRemark = N'B數單 '+@sRefNo+' - ' + @sAgentCode + Grpiou.wRemark
					FROM
					(SELECT wCurrCode,SUM(tmp.wRtnAmt) AS wRtnAmt, 
					
					SUBSTRING((SELECT ',' +
					CASE WHEN @sCapitalCurrCode <> @sSettleCurrCode THEN 
					 N' 轉出 ' + @sSettleCurrCode + ' ' + CAST(CONVERT(real,tmp.wRtnAmt/10000 * @sCapitalFxRate / @sCapitalFxRateDiv) AS VARCHAR(50)) + N'萬 兌換成 ' + iou.wCurrCode + ' ' + CAST(CONVERT(real,tmp.wRtnAmt/10000) AS VARCHAR(50)) + N'萬 回M單 ' + iou.wRefNo
					ELSE 
					 N' 轉出' + CAST(CONVERT(real,tmp.wRtnAmt/10000) AS VARCHAR(50)) + N'萬 回M單 ' + iou.wRefNo
					END
					FROM eIOUTran iou
					INNER JOIN #TmpIOULst tmp ON iou.RowID = tmp.RowID AND tmp.wRtnAmt > 0 FOR XML PATH('')),2,1000) AS wRemark

					FROM eIOUTran iou
					INNER JOIN #TmpIOULst tmp ON iou.RowID = tmp.RowID
					WHERE tmp.wRtnAmt > 0
					GROUP BY wCurrCode
					) Grpiou
					INNER JOIN #sCurrList cur ON Grpiou.wCurrCode = cur.wCurr AND cur.wToCurr = 'HKD'
					INNER JOIN #sCurrList Capcur ON @sSettleCurrCode = Capcur.wCurr AND Capcur.wToCurr = 'HKD'
					
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = @sLoopCount * tmp.TranID * 100
					,wTranSeq = '2'
					,RowID = iou.RowID
					,wAgentCodeIn = @sAgentCodeIn
					,wTransferTranType = 'TO'
					,wTransferType = 'IOU'
					,wType = wIOUType
					,wCompNo = wCompNo
					,wCageCodeIn = wCageCodeIn
					,wCounter = wCounter
					,wAmount = tmp.wRtnAmt
					,wCurrCode = wCurrCode
					,wFxRate = 1
					,wFxRateToHKD = cur.wFxRate
					,wRefNo = iou.wRefNo

					--,wRemark = CASE WHEN @sIsSecretPlay = 'Y' THEN '' ELSE N'B數單 ' + @sRefNo + ' - ' END + @sAgentCode + N' 回M單 ' + iou.wRefNo + ' ' + CAST(CONVERT(real,wRtnAmt/10000) AS VARCHAR(50)) + N'萬, 餘 ' + CAST(CONVERT(real,(tmp.wAmount + tmp.wMaxIOUHoldAmt - wRtnAmt)/10000) AS VARCHAR(50)) + N'萬'
					--,wRemark = @sAgentCode + N' 回M單 ' + iou.wRefNo + ' ' + CAST(CONVERT(real,wRtnAmt/10000) AS VARCHAR(50)) + N'萬, 餘 ' + CAST(CONVERT(real,(tmp.wAmount + tmp.wMaxIOUHoldAmt - wRtnAmt)/10000) AS VARCHAR(50)) + N'萬'
					,wRemark = N'' -- By Alfred, #OP19109
					,wSysRemark = N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 回M單 ' + iou.wRefNo + ' ' + CAST(CONVERT(real,wRtnAmt/10000) AS VARCHAR(50)) + N'萬, 餘 ' + CAST(CONVERT(real,(tmp.wAmount + tmp.wMaxIOUHoldAmt - wRtnAmt)/10000) AS VARCHAR(50)) + N'萬'

					FROM eIOUTran iou
					INNER JOIN #TmpIOULst tmp ON iou.RowID = tmp.RowID
					INNER JOIN #sCurrList cur ON iou.wCurrCode = cur.wCurr AND cur.wToCurr = 'HKD'
					WHERE tmp.wRtnAmt > 0
					FOR XML RAW('TransferModelDtl'), TYPE),

					(SELECT 
					DtlID = @sLoopCount 
					,wStoreType = 'STORE_C'
					--,wIOURefNo = iou.wRefNo
					,wTtlAmt = SUM(tmp.wRtnAmt)
					--,wRefNoOrg = iou.wRefNo
					FROM eIOUTran iou
					INNER JOIN #TmpIOULst tmp ON iou.RowID = tmp.RowID
					WHERE tmp.wRtnAmt > 0
					FOR XML RAW('ChipTranDtl'), TYPE), 

					(SELECT 
					DtlID = @sLoopCount * tmp.TranID * 100
					,wReturnType = 'C'
					,wTranType 
					,wAgentCodeInRoll
					,wCreditDay 
					,wPenaltyRate 
					,wBadDebt	
					,wBPlayRefNo	
					,wConditionType 
					,wOrgDate	
					,wCheckOutDateTime	
					FROM eIOUTran iou
					INNER JOIN #TmpIOULst tmp ON iou.RowID = tmp.RowID
					WHERE tmp.wRtnAmt > 0
					FOR XML RAW('IOUTranDtl'), TYPE) 

					FOR XML PATH('DataSet'))

					IF	(@sTestTransferCentre = 'Y')
					BEGIN
						SELECT N'回M', @sXMLStr
					END     

					SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'回M',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11))

					exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
 
					IF @pRtnCode > 0 BEGIN
 
						IF	(@sTestTransferCentreError = 'Y')
						BEGIN
							SELECT N'Error 回M' + @pErrMessage, @sXMLStr
						END
          
						RAISERROR (@pErrMessage, 16, 1);
					END 	
				END

				--上線的佔成交收先用作凍結同場M單				
				IF (SELECT SUM(ISNULL(wAmount, 0) + ISNULL(wMaxIOUHoldAmt, 0) - ISNULL(wRtnAmt, 0)) FROM #TmpIOULst) > 0 AND (SELECT SUM(ISNULL(wTranAmt, 0)) FROM #TmpSettleData WHERE wTranAgentCodeIn = @sAgentCodeInAgentParticipant AND wType = 'CAPITAL') > 0
				BEGIN
					SET @sIsParticipantHoldMarker = 'Y'					

					--上線 上下數
					SELECT	@sTranAmt = SUM(tmp.wTranAmt)
                    FROM #TmpSettleData tmp
					WHERE tmp.wTranAgentCodeIn = @sAgentCodeInAgentParticipant
					AND tmp.wType = 'CAPITAL';

					SET @sXMLStr = '';

					WITH cteDataSource AS (
						SELECT ROW_NUMBER() OVER (ORDER BY iou.RowID) AS wNewRowID,
						iou.wTranType,
						iou.wIOUType,
						iou.wCurrCode,
						tmp.wRefNo,
						tmp.RowID,
						CASE WHEN (@sTranAmt > SUM(ISNULL(tmp.wAmount, 0) + ISNULL(tmp.wMaxIOUHoldAmt, 0) - CASE WHEN ISNULL(tmp.wRtnAmt, 0) > 0 THEN ISNULL(tmp.wRtnAmt, 0) ELSE 0 END) OVER (ORDER BY tmp.RowID)) 
							THEN (ISNULL(tmp.wAmount, 0) + ISNULL(tmp.wMaxIOUHoldAmt, 0) - CASE WHEN ISNULL(tmp.wRtnAmt, 0) > 0 THEN ISNULL(tmp.wRtnAmt, 0) ELSE 0 END) 
							WHEN (@sTranAmt > (SUM(ISNULL(tmp.wAmount, 0) + ISNULL(tmp.wMaxIOUHoldAmt, 0) - CASE WHEN ISNULL(tmp.wRtnAmt, 0) > 0 THEN ISNULL(tmp.wRtnAmt, 0) ELSE 0 END) OVER (ORDER BY tmp.RowID) - (ISNULL(tmp.wAmount, 0) + ISNULL(tmp.wMaxIOUHoldAmt, 0) - CASE WHEN ISNULL(tmp.wRtnAmt, 0) > 0 THEN ISNULL(tmp.wRtnAmt, 0) ELSE 0 END))) 
							THEN @sTranAmt - (SUM(ISNULL(tmp.wAmount, 0) + ISNULL(tmp.wMaxIOUHoldAmt, 0) - CASE WHEN ISNULL(tmp.wRtnAmt, 0) > 0 THEN ISNULL(tmp.wRtnAmt, 0) ELSE 0 END) OVER (ORDER BY tmp.RowID) - (ISNULL(tmp.wAmount, 0) + ISNULL(tmp.wMaxIOUHoldAmt, 0) - CASE WHEN ISNULL(tmp.wRtnAmt, 0) > 0 THEN ISNULL(tmp.wRtnAmt, 0) ELSE 0 END)) 
						ELSE 0 END AS wCashChip, --不停按借貸單扣數
						N'[貸款單號 ' + CASE iou.wTranType WHEN 'SO' THEN 'M' WHEN 'IO' THEN 'U' WHEN 'CIO' THEN N'公司U' WHEN 'PO' THEN 'Poker Marker' ELSE '' END + '#' + tmp.wRefNo + N' 金額(萬) ' +
						CONVERT(NVARCHAR(20),CONVERT(REAL,
						CASE WHEN (@sTranAmt > SUM(ISNULL(tmp.wAmount, 0) + ISNULL(tmp.wMaxIOUHoldAmt, 0) - CASE WHEN ISNULL(tmp.wRtnAmt, 0) > 0 THEN ISNULL(tmp.wRtnAmt, 0) ELSE 0 END) OVER (ORDER BY tmp.RowID)) 
							THEN (ISNULL(tmp.wAmount, 0) + ISNULL(tmp.wMaxIOUHoldAmt, 0) - CASE WHEN ISNULL(tmp.wRtnAmt, 0) > 0 THEN ISNULL(tmp.wRtnAmt, 0) ELSE 0 END) 
							WHEN (@sTranAmt > (SUM(ISNULL(tmp.wAmount, 0) + ISNULL(tmp.wMaxIOUHoldAmt, 0) - CASE WHEN ISNULL(tmp.wRtnAmt, 0) > 0 THEN ISNULL(tmp.wRtnAmt, 0) ELSE 0 END) OVER (ORDER BY tmp.RowID) - (ISNULL(tmp.wAmount, 0) + ISNULL(tmp.wMaxIOUHoldAmt, 0) - CASE WHEN ISNULL(tmp.wRtnAmt, 0) > 0 THEN ISNULL(tmp.wRtnAmt, 0) ELSE 0 END))) 
							THEN @sTranAmt - (SUM(ISNULL(tmp.wAmount, 0) + ISNULL(tmp.wMaxIOUHoldAmt, 0) - CASE WHEN ISNULL(tmp.wRtnAmt, 0) > 0 THEN ISNULL(tmp.wRtnAmt, 0) ELSE 0 END) OVER (ORDER BY tmp.RowID) - (ISNULL(tmp.wAmount, 0) + ISNULL(tmp.wMaxIOUHoldAmt, 0) - CASE WHEN ISNULL(tmp.wRtnAmt, 0) > 0 THEN ISNULL(tmp.wRtnAmt, 0) ELSE 0 END)) 
						ELSE 0 END / 10000),128) + ' ' + iou.wCurrCode + ']' AS wRemark
						FROM eIOUTran iou
							INNER JOIN #TmpIOULst tmp ON iou.RowID = tmp.RowID
						WHERE (ISNULL(tmp.wAmount, 0) + ISNULL(tmp.wMaxIOUHoldAmt, 0) - CASE WHEN ISNULL(tmp.wRtnAmt, 0) > 0 THEN ISNULL(tmp.wRtnAmt, 0) ELSE 0 END) > 0
					), cteData AS (
						SELECT * FROM cteDataSource WHERE cteDataSource.wCashChip > 0
					)


					SELECT @sXMLStr = (SELECT (SELECT 
					wMainCompNo	= @pMainCompNo
					,wMainCageCodeIn = @pMainCageCodeIn
					,wMainCounter = @pMainCounter
					,wCompNo = @sLocalCompNo
					,wCageCodeIn = @sLocalCageCodeIn
					,wCounter = @sLocalCounter	
					,wUpdBy	= @pUpdBy	
					,wAuthBy = @pAuthBy
					,wDepositor	= @sCustomerCName
					,wCustomerRid = @sCustomerRid
					,wIDNo = ''
					,wFuncCd = 'spa.SetBPlayExchange'	
					,wAgentCodeIn
					,wSearchOverSea = 'Y'
					FROM dbo.mAgent ma WITH (NOLOCK) WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant
					FOR XML RAW('TransferModel'), TYPE),

					(SELECT (SELECT 
					RunData = 'Y'					
					,TranID = 1
					,DtlID = 1
					,wTranSeq = 1
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeInAgentParticipant
					,wTransferTranType = 'FROM'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = 0
					,wCageCodeIn = ''
					,wCounter = ''
					,wAmount = SUM(cdd.wCashChip)
					,wCurrCode = cdd.wCurrCode
					,wFxRate = 1
					,wFxRateToHKD = ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = cdd.wCurrCode AND cl.wToCurr = 'HKD'),'1')
					,wRefNo = ''
					,wRemark = N''
					,wSysRemark = N'[提取 ' + (SELECT TOP 1 wAgentCode_Display FROM dbo.mAgent WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant) + N' 金額(萬) ' 
					+ CONVERT(NVARCHAR(20),CONVERT(REAL,@sTranAmt / 10000),128) + ' ' + cdd.wCurrCode + N'][新增凍結借貸卡 金額(萬) ' 
					+ CONVERT(NVARCHAR(20),CONVERT(REAL,@sTranAmt / 10000),128) + ' ' + cdd.wCurrCode + ']' + STUFF((SELECT CHAR(13)+CHAR(10) 
					+ cdx.wRemark FROM cteData cdx FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '')
					FROM cteData cdd 
					GROUP BY cdd.wCurrCode
					FOR XML RAW('TransferModelDtl'), TYPE),

					(SELECT 
					RunData = 'Y'					
					,TranID = 1
					,DtlID = cd.wNewRowID * 2
					,wTranSeq = cd.wNewRowID * 2
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeInAgentParticipant
					,wTransferTranType = 'TO'
					,wTransferType = 'CAPITAL'
					,wType = 'F'
					,wCompNo = @sLocalCompNo
					,wCageCodeIn = @sLocalCageCodeIn
					,wCounter = @sLocalCounter
					,wAmount = cd.wCashChip
					,wCurrCode = cd.wCurrCode
					,wFxRate = 1
					,wFxRateToHKD = ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = cd.wCurrCode AND cl.wToCurr = 'HKD'),'1')
					,wRefNo = ''
					,wRemark = N''
					,wSysRemark = N'[提取 ' + (SELECT TOP 1 wAgentCode_Display FROM dbo.mAgent WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant) + N' 金額(萬) ' + CONVERT(NVARCHAR(20),CONVERT(REAL,@sTranAmt / 10000),128) + ' ' + cd.wCurrCode + N'][新增凍結借貸卡 金額(萬) ' + CONVERT(NVARCHAR(20),CONVERT(REAL,@sTranAmt / 10000),128) + ' ' + cd.wCurrCode + ']' + STUFF((SELECT CHAR(13)+CHAR(10) + cdx.wRemark FROM cteData cdx FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '')
					FROM cteData cd
					FOR XML RAW('TransferModelDtl'), TYPE
					),

					(SELECT
					DtlID = 1
					,wStoreType = ''
					,wTtlAmt = 0
					FOR XML RAW('ChipTranDtl'), TYPE
					),

					(SELECT 
					wDayIssueInterest = 0
					,wRate = 0
					,wIOURefNo = cd.wRefNo
					,wIOURid = cd.RowID
					,wIOUType = cd.wIOUType
					,wMType = cd.wIOUType
					,wTtlAmt = 0
					,DtlID = cd.wNewRowID * 2
					,wStoreType = 'STORE_C'
					FROM cteData cd
					FOR XML RAW('CapitalTranDtl'), TYPE
					)

					FOR XML PATH(''), TYPE)
					FOR XML PATH('DataSet'));									

					IF	(@sTestTransferCentre = 'Y')
					BEGIN
						SELECT N'進行交易 (上線的佔成交收先用作凍結同場M單)',@sXMLStr
					END         

					SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'進行交易 (上線的佔成交收先用作凍結同場M單)',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11))

					exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT

					IF @pRtnCode > 0 BEGIN
 
						IF	(@sTestTransferCentreError = 'Y')
						BEGIN
							SELECT N'Error 進行交易 (上線的佔成交收先用作凍結同場M單)',@sXMLStr
						END 
          
						RAISERROR (@pErrMessage, 16, 1);
					END 

				END;							
			END
		
			------------------------------------------------------------------------------------------------------------------------------------------------------------------
			
			SET @sExChangeDiffAmt = isnull(@sStoreLocal,0) - 
			CASE WHEN @sCapitalCurrCode <> @sSettleCurrCode THEN ISNULL(@sIOUCount,0) * @sCapitalFxRate / @sCapitalFxRateDiv ELSE ISNULL(@sIOUCount,0) END - 
			(SELECT isnull(SUM(wTranAmt),0) FROM #TmpSettleData WHERE wType IN ('CAPITAL','COMMISSION') AND wRecAgentCodeIn = @sAgentCodeIn)

			-- 客下+回M有額數------------------------------------------------------------------------------------------------------------------------------
			IF	(@sIsStoreLocal = 'N' AND @sExChangeDiffAmt < 0 AND ISNULL(@sIOUCount,0) > @sRtnM)
			BEGIN 
				SET @sExChangeDiffAmt = (ISNULL(@sStoreLocal,0) - (SELECT isnull(SUM(wTranAmt),0) FROM #TmpSettleData WHERE wType = 'CAPITAL' AND wRecAgentCodeIn = @sAgentCodeIn)) - @sRtnM
			END

			-- 匯差------------------------------------------------------------------------------------------------------------------------------
			-- tick 存本地 & 有存回金額
			IF (@pSettleRealWinLoss > 0 AND @sStoreLocal > 0 AND @sExChangeDiff != 0 AND @sIsStoreLocal = 'Y')
			BEGIN	
			
				--Agnet VS 海匯

				SET @sXMLStr = '';
																																																																											
				SET @sXMLStr = (SELECT																																																																											 
				(SELECT 
				wMainCompNo	= @pMainCompNo
				,wMainCageCodeIn = @pMainCageCodeIn
				,wMainCounter = @pMainCounter
				,wCompNo = @sLocalCompNo
				,wCageCodeIn = @sLocalCageCodeIn
				,wCounter = @sLocalCounter	
				,wUpdBy	= @pUpdBy	
				,wAuthBy = @pAuthBy
				,wDepositor	= @sCustomerCName
				,wCustomerRid = @sCustomerRid
				,wIDNo = ''
				,wFuncCd = 'spa.SetBPlayExchange'	
				,bt.wAgentCodeIn

				FROM dbo.eSCMv3_BPlayTran bt
				INNER JOIN dbo.eSCMv3_BPlayTranDtl btd
					ON bt.RowID = btd.wBPlayTranRID
						AND btd.wSeqNo = @sSeqNo
						AND wBPlayTranRID = @pBPlayTranRID
				WHERE bt.wStoreLocal > 0
				FOR XML RAW('TransferModel'), TYPE) ,
				
				(SELECT 
				RunData = 'Y'					
				,TranID = '1'
				,DtlID = '1'
				,wTranSeq = '1'
				,RowID = 0
				,wAgentCodeIn = CASE WHEN @sExChangeDiff > 0 THEN @sAgentCodeIn_ExChangeDiff ELSE @sAgentCodeIn END
				,wTransferTranType = 'FROM'
				,wTransferType = 'CHIP'
				,wType = 'B'
				,wCompNo = 0
				,wCageCodeIn = ''
				,wCounter = ''
				,wAmount = @sExChangeDiffAmt * abs(@sExChangeDiff)
				,wCurrCode = wCustCurrCode
				,wFxRate = 1
				,wFxRateToHKD = ISNULL((SELECT CASE WHEN @sRateType = 'D' THEN wFxRate ELSE cl.wFxRate_Mth END FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode AND cl.wToCurr = 'HKD'),'1')
				,wRefNo = wRefNo

				--,wRemark = N'B數單 ' + @sRefNo + N' - 匯差 ' +
				--	CASE WHEN @sExChangeDiff > 0 THEN
				--	(SELECT wAgentCode FROM mAgent WHERE wAgentCodeIn = @sAgentCodeIn_ExChangeDiff) 
				--	ELSE @sAgentCode END
				--	+ N' 轉出 ' 
				--	+ CAST(CONVERT(real,(@sExChangeDiffAmt * abs(@sExChangeDiff) ) /10000) AS VARCHAR(50)) 		
				--	+ N'萬 匯差率 ' + CAST(CONVERT(real,@sExChangeDiff) AS VARCHAR(50)) + N' 本地存款 ' + CAST(CONVERT(real,@sExChangeDiffAmt/10000) AS VARCHAR(50)) + N'萬'
				,wRemark = N'' -- By Alfred, #OP19109

				,wSysRemark = N'B數單 ' + @sRefNo + N' - 匯差 ' +
					CASE WHEN @sExChangeDiff > 0 THEN
					(SELECT wAgentCode FROM mAgent WHERE wAgentCodeIn = @sAgentCodeIn_ExChangeDiff) 
					ELSE @sAgentCode END
					+ N' 轉出 ' 
					+ CAST(CONVERT(real,(@sExChangeDiffAmt * abs(@sExChangeDiff) ) /10000) AS VARCHAR(50)) 		
					+ N'萬 匯差率 ' + CAST(CONVERT(real,@sExChangeDiff) AS VARCHAR(50)) + N' 本地存款 ' + CAST(CONVERT(real,@sExChangeDiffAmt/10000) AS VARCHAR(50)) + N'萬'

				FROM dbo.eSCMv3_BPlayTran bt
				INNER JOIN dbo.eSCMv3_BPlayTranDtl btd
					ON bt.RowID = btd.wBPlayTranRID
						AND btd.wSeqNo = @sSeqNo
						AND wBPlayTranRID = @pBPlayTranRID
				WHERE bt.wStoreLocal > 0
				FOR XML RAW('TransferModelDtl'), TYPE), 

				(SELECT 
				RunData = 'Y'					
				,TranID = '1'
				,DtlID = '2'
				,wTranSeq = '2'
				,RowID = 0
				,wAgentCodeIn = CASE WHEN @sExChangeDiff > 0 THEN @sAgentCodeIn ELSE @sAgentCodeIn_ExChangeDiff END
				,wTransferTranType = 'TO'
				,wTransferType = 'CHIP'
				,wType = 'B'
				,wCompNo = @sLocalCompNo
				,wCageCodeIn = @sLocalCageCodeIn
				,wCounter = @sLocalCounter
				,wAmount = @sExChangeDiffAmt * abs(@sExChangeDiff)
				,wCurrCode = wCustCurrCode
				,wFxRate = 1
				,wFxRateToHKD = ISNULL((SELECT CASE WHEN @sRateType = 'D' THEN wFxRate ELSE cl.wFxRate_Mth END FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode AND cl.wToCurr = 'HKD'),'1')
				,wRefNo = wRefNo

				--,wRemark = N'B數單 ' + @sRefNo + N' - 匯差 ' + 
				--	CASE WHEN @sExChangeDiff > 0 THEN
				--	(SELECT wAgentCode FROM mAgent WHERE wAgentCodeIn = @sAgentCodeIn_ExChangeDiff) 
				--	ELSE @sAgentCode END 
				--	+ N' 存入 ' 
				--	+ CAST(CONVERT(real,(@sExChangeDiffAmt * abs(@sExChangeDiff) )/10000) AS VARCHAR(50)) 
				--	+ N'萬 匯差率 ' + CAST(CONVERT(real,@sExChangeDiff) AS VARCHAR(50)) + N' 本地存款 ' + CAST(CONVERT(real,@sExChangeDiffAmt/10000) AS VARCHAR(50)) + N'萬'
				,wRemark = N'' -- By Alfred, #OP19109

				,wSysRemark = N'B數單 ' + @sRefNo + N' - 匯差 ' + 
					CASE WHEN @sExChangeDiff > 0 THEN
					(SELECT wAgentCode FROM mAgent WHERE wAgentCodeIn = @sAgentCodeIn_ExChangeDiff) 
					ELSE @sAgentCode END 
					+ N' 存入 ' 
					+ CAST(CONVERT(real,(@sExChangeDiffAmt * abs(@sExChangeDiff) )/10000) AS VARCHAR(50)) 
					+ N'萬 匯差率 ' + CAST(CONVERT(real,@sExChangeDiff) AS VARCHAR(50)) + N' 本地存款 ' + CAST(CONVERT(real,@sExChangeDiffAmt/10000) AS VARCHAR(50)) + N'萬'

				FROM dbo.eSCMv3_BPlayTran bt
				INNER JOIN dbo.eSCMv3_BPlayTranDtl btd
					ON bt.RowID = btd.wBPlayTranRID
						AND btd.wSeqNo = @sSeqNo
						AND wBPlayTranRID = @pBPlayTranRID
				WHERE bt.wStoreLocal > 0
				FOR XML RAW('TransferModelDtl'), TYPE), 

				(SELECT 
				DtlID = '1'
				,wStoreType = 'STORE_C'
				FOR XML RAW('ChipTranDtl'), TYPE), 
				
				(SELECT 
				DtlID = '2'
				,wStoreType = 'STORE_C'
				FOR XML RAW('ChipTranDtl'), TYPE) 

				FOR XML PATH('DataSet'))

				IF	(@sTestTransferCentre = 'Y')
				BEGIN
					SELECT N'匯差', @sXMLStr
				END     

				SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'匯差',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11))

				exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
 
				IF @pRtnCode > 0 BEGIN

					IF	(@sTestTransferCentreError = 'Y')
					BEGIN
						SELECT N'Error 匯差',@sXMLStr
					END

					RAISERROR (@pErrMessage, 16, 1);
				END 

			END
				 				       

			-- 韓國 ------------------------------------------------------------------------------------------------------------------------------
			IF (@sGameSite in ('35','42'))
			BEGIN
				--AGENT 存回/上下數 存澳門------------------------------------------------------------------------------------------------------------------------------
				-- 無 tick 存本地 & 韓國先會做, 存落中央賬房
				IF (@sIsStoreLocal = 'N' and @sExChangeDiffAmt > 0)
				BEGIN

			
					----------------------------------扣當地---------------------------------------------
													 --VS--
					----------------------------------存當地----------------------------------------------

					SET @sXMLStr = '';
																																																																											
					SET @sXMLStr = (SELECT																																																																											 
					(SELECT 
					wMainCompNo	= @pMainCompNo
					,wMainCageCodeIn = @pMainCageCodeIn
					,wMainCounter = @pMainCounter
					,wCompNo = @sLocalCompNo
					,wCageCodeIn = @sLocalCageCodeIn
					,wCounter = @sLocalCounter	
					,wUpdBy	= @pUpdBy	
					,wAuthBy = @pAuthBy
					,wDepositor	= @sCustomerCName
					,wCustomerRid = @sCustomerRid
					,wIDNo = ''
					,wFuncCd = 'spa.SetBPlayExchange'	
					,wAgentCodeIn

					FROM vwSCMv3_BPlayTranDtl
					WHERE 
						wBPlayTranRID = @pBPlayTranRID
						and wSeqNo = @sSeqNo
					FOR XML RAW('TransferModel'), TYPE) ,
				
					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '1'
					,wTranSeq = '1'
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeIn
					,wTransferTranType = 'FROM'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = @sLocalCompNo
					,wCageCodeIn = @sLocalCageCodeIn
					,wCounter = @sLocalCounter
					,wAmount = ABS(@sExChangeDiffAmt)
					,wCurrCode = wCustCurrCode
					,wFxRate = 1
					,wFxRateToHKD = ISNULL((SELECT CASE WHEN @sRateType = 'D' THEN wFxRate ELSE @sSourceFxRate * @sSourceFxRateHKD END FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode AND cl.wToCurr = 'HKD'),'1')
					,wRefNo = wRefNo

					--,wRemark = N'B數單 ' + @sRefNo + N' - 存澳門 ' + @sAgentCode + N' 轉出 ' + CAST(CONVERT(real,@sExChangeDiffAmt / 10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
					,wRemark = N'' -- By Alfred, #OP19109
					,wSysRemark = N'B數單 ' + @sRefNo + N' - 存澳門 ' + @sAgentCode + N' 轉出 ' + CAST(CONVERT(real,@sExChangeDiffAmt / 10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
				
					FROM vwSCMv3_BPlayTranDtl
					WHERE 
						wBPlayTranRID = @pBPlayTranRID
						and wSeqNo = @sSeqNo
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '2'
					,wTranSeq = '2'
					,RowID = 0
					,wAgentCodeIn = CASE WHEN @sRateType = 'D' THEN @sAgentCodeIn10_KoreaExChange ELSE @sAgentCodeIn11_KoreaExChange END 
					,wTransferTranType = 'TO'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = @sLocalCompNo
					,wCageCodeIn = @sLocalCageCodeIn
					,wCounter = @sLocalCounter
					,wAmount = ABS(@sExChangeDiffAmt)
					,wCurrCode = wCustCurrCode
					,wFxRate = 1
					,wFxRateToHKD = ISNULL((SELECT CASE WHEN @sRateType = 'D' THEN wFxRate ELSE @sSourceFxRate * @sSourceFxRateHKD END FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode AND cl.wToCurr = 'HKD'),'1')
					,wRefNo = wRefNo

					--,wRemark = N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 存澳門 ' + CASE WHEN @sRateType = 'D' THEN N'韓國10' ELSE N'韓國11' END + N' 存入 ' + CAST(CONVERT(real,@sExChangeDiffAmt /10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
					,wRemark = N'' -- By Alfred, #OP19109
					,wSysRemark = N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 存澳門 ' + CASE WHEN @sRateType = 'D' THEN N'韓國10' ELSE N'韓國11' END + N' 存入 ' + CAST(CONVERT(real,@sExChangeDiffAmt /10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode

					FROM vwSCMv3_BPlayTranDtl
					WHERE 
						wBPlayTranRID = @pBPlayTranRID
						and wSeqNo = @sSeqNo
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					DtlID = '1'
					,wStoreType = 'STORE_C'
					FOR XML RAW('ChipTranDtl'), TYPE), 

					(SELECT 
					DtlID = '2'
					,wStoreType = 'STORE_C'
					FOR XML RAW('ChipTranDtl'), TYPE) 

					FOR XML PATH('DataSet'))

					IF	(@sTestTransferCentre = 'Y')
					BEGIN
						SELECT N'存澳門1', @sXMLStr
					END   
				
					SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'存澳門1',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11))  

					exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
 
					IF @pRtnCode > 0 BEGIN
 
						IF	(@sTestTransferCentreError = 'Y')
						BEGIN
							SELECT N'Error 存澳門1',@sXMLStr
						END
        
						RAISERROR (@pErrMessage, 16, 1);
					END 


					------------------------------------------------------------------------------------------------------------------------
				
					----------------------------------扣澳門---------------------------------------------
													 --VS--
					----------------------------------存澳門---------------------------------------------

					SET @sXMLStr = '';
																																																																											
					SET @sXMLStr = (SELECT																																																																											 
					(SELECT 
					wMainCompNo	= @pMainCompNo
					,wMainCageCodeIn = @pMainCageCodeIn
					,wMainCounter = @pMainCounter				
					,wCompNo = '95'	
					,wCageCodeIn = (SELECT TOP 1 wCageCodeIn FROM mCage WHERE wCompNo = 95)
					,wCounter = '1'
					,wUpdBy	= @pUpdBy	
					,wAuthBy = @pAuthBy
					,wDepositor	= @sCustomerCName
					,wCustomerRid = @sCustomerRid
					,wIDNo = ''
					,wFuncCd = 'spa.SetBPlayExchange'	
					,wAgentCodeIn

					FROM vwSCMv3_BPlayTranDtl
					WHERE 
						wBPlayTranRID = @pBPlayTranRID
						and wSeqNo = @sSeqNo
					FOR XML RAW('TransferModel'), TYPE) ,
				
					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '1'
					,wTranSeq = '1'
					,RowID = 0
					,wAgentCodeIn = CASE WHEN @sRateType = 'D' THEN @sAgentCodeIn10_KoreaExChange ELSE @sAgentCodeIn11_KoreaExChange END
					,wTransferTranType = 'FROM'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = '95'
					,wCageCodeIn = (SELECT TOP 1 wCageCodeIn FROM mCage WHERE wCompNo = 95)
					,wCounter = '1'
					,wAmount = (@sExChangeDiffAmt * (SELECT CASE WHEN @sRateType = 'D' THEN wFxRate ELSE @sSourceFxRate END FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = @sExchangeCurrCode)) 
					,wCurrCode = @sExchangeCurrCode 
					,wFxRate = 1
					,wFxRateToHKD = ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = wExchangeCurrCode AND cl.wToCurr = 'HKD'),'1')
					,wRefNo = wRefNo

					--,wRemark = N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 存澳門 ' + CASE WHEN @sRateType = 'D' THEN N'韓國10 轉出 ' ELSE N'韓國11 轉出 ' END 
					--+ CAST(CONVERT(real,(@sExChangeDiffAmt * (SELECT CASE WHEN @sRateType = 'D' THEN wFxRate ELSE @sSourceFxRate END FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = @sExchangeCurrCode)) /10000) AS VARCHAR(50)) 
					--+ N'萬 ' + @sExchangeCurrCode  
					,wRemark = N'' -- By Alfred, #OP19109
					,wSysRemark = N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 存澳門 ' + CASE WHEN @sRateType = 'D' THEN N'韓國10 轉出 ' ELSE N'韓國11 轉出 ' END 
					+ CAST(CONVERT(real,(@sExChangeDiffAmt * (SELECT CASE WHEN @sRateType = 'D' THEN wFxRate ELSE @sSourceFxRate END FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = @sExchangeCurrCode)) /10000) AS VARCHAR(50)) 
					+ N'萬 ' + @sExchangeCurrCode 

					FROM vwSCMv3_BPlayTranDtl
					WHERE 
						wBPlayTranRID = @pBPlayTranRID
						and wSeqNo = @sSeqNo
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '2'
					,wTranSeq = '2'
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeIn
					,wTransferTranType = 'TO'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = '95'
					,wCageCodeIn = (SELECT TOP 1 wCageCodeIn FROM mCage WHERE wCompNo = 95)
					,wCounter = '1'
					,wAmount = (@sExChangeDiffAmt * (SELECT CASE WHEN @sRateType = 'D' THEN wFxRate ELSE @sSourceFxRate END FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = @sExchangeCurrCode)) 
					,wCurrCode = @sExchangeCurrCode 
					,wFxRate = 1
					,wFxRateToHKD = ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = wExchangeCurrCode AND cl.wToCurr = 'HKD'),'1')
					,wRefNo = wRefNo

					--,wRemark = N'B數單 ' + @sRefNo + N' - 存澳門 ' + @sAgentCode + N' 存入 ' + CAST(CONVERT(real,(@sExChangeDiffAmt * (SELECT CASE WHEN @sRateType = 'D' THEN wFxRate ELSE @sSourceFxRate END FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = @sExchangeCurrCode)) /10000) AS VARCHAR(50)) + N'萬 ' + @sExchangeCurrCode 
					,wRemark = N'' -- By Alfred, #OP19109
					,wSysRemark = N'B數單 ' + @sRefNo + N' - 存澳門 ' + @sAgentCode + N' 存入 ' + CAST(CONVERT(real,(@sExChangeDiffAmt * (SELECT CASE WHEN @sRateType = 'D' THEN wFxRate ELSE @sSourceFxRate END FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = @sExchangeCurrCode)) /10000) AS VARCHAR(50)) + N'萬 ' + @sExchangeCurrCode 

					FROM vwSCMv3_BPlayTranDtl
					WHERE 
						wBPlayTranRID = @pBPlayTranRID
						and wSeqNo = @sSeqNo
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					DtlID = '1'
					,wStoreType = 'STORE_C'
					FOR XML RAW('ChipTranDtl'), TYPE), 

					(SELECT 
					DtlID = '2'
					,wStoreType = 'STORE_C'
					FOR XML RAW('ChipTranDtl'), TYPE) 

					FOR XML PATH('DataSet'))

					IF	(@sTestTransferCentre = 'Y')
					BEGIN
						SELECT N'存澳門2', @sXMLStr
					END     

					SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'存澳門2',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11)) 

					exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
 
					IF @pRtnCode > 0 BEGIN
 
						IF	(@sTestTransferCentreError = 'Y')
						BEGIN
							SELECT N'Error 存澳門2',@sXMLStr
						END
        
						RAISERROR (@pErrMessage, 16, 1);
					END 
								
				END
				
				--股東偷食月匯..上下數/佣金要 存澳門 -- 無凍結
				IF (@sRateType = 'M' AND @sMthRateSecretPlayTranferBackAmt > 0 AND @sIsParticipantHoldMarker ='N')
				BEGIN

					----------------------------------扣當地---------------------------------------------
													 --VS--
					----------------------------------存當地----------------------------------------------

					SET @sXMLStr = '';
																																																																											
					SET @sXMLStr = (SELECT																																																																											 
					(SELECT 
					wMainCompNo	= @pMainCompNo
					,wMainCageCodeIn = @pMainCageCodeIn
					,wMainCounter = @pMainCounter
					,wCompNo = @sLocalCompNo
					,wCageCodeIn = @sLocalCageCodeIn
					,wCounter = @sLocalCounter	
					,wUpdBy	= @pUpdBy	
					,wAuthBy = @pAuthBy
					,wDepositor	= @sCustomerCName
					,wCustomerRid = @sCustomerRid
					,wIDNo = ''
					,wFuncCd = 'spa.SetBPlayExchange'	
					,wAgentCodeIn 

					FROM dbo.mAgent ma WITH (NOLOCK) WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant
					FOR XML RAW('TransferModel'), TYPE) ,
				
					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '1'
					,wTranSeq = '1'
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeInAgentParticipant
					,wTransferTranType = 'FROM'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = @sLocalCompNo
					,wCageCodeIn = @sLocalCageCodeIn
					,wCounter = @sLocalCounter
					,wAmount = ABS(@sMthRateSecretPlayTranferBackAmt)
					,wCurrCode = @sSettleCurrCode
					,wFxRate = 1
					,wFxRateToHKD = @sSourceFxRate * @sSourceFxRateHKD
					,wRefNo = ''
					--,wRemark = N'B數單 ' + @sRefNo + N' - 月匯處理 ' + ma.wAgentCode + N' 轉出 ' + CAST(CONVERT(real,@sMthRateSecretPlayTranferBackAmt / 10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
					,wRemark = N'' -- By Alfred, #OP19109
					,wSysRemark = N'B數單 ' + @sRefNo + N' - 月匯處理 ' + ma.wAgentCode + N' 轉出 ' + CAST(CONVERT(real,@sMthRateSecretPlayTranferBackAmt / 10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
				
					FROM dbo.mAgent ma WITH (NOLOCK) WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '2'
					,wTranSeq = '2'
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeIn11_KoreaExChange 
					,wTransferTranType = 'TO'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = @sLocalCompNo
					,wCageCodeIn = @sLocalCageCodeIn
					,wCounter = @sLocalCounter
					,wAmount = ABS(@sMthRateSecretPlayTranferBackAmt)
					,wCurrCode = @sSettleCurrCode
					,wFxRate = 1
					,wFxRateToHKD = @sSourceFxRate * @sSourceFxRateHKD
					,wRefNo = ''

					--,wRemark = N'B數單 ' + @sRefNo + ' - ' + ma.wAgentCode + N' 月匯處理 ' + N'韓國11' + N' 存入 ' 
					,wRemark = N'' -- By Alfred, #OP19109
					+ CAST(CONVERT(real,@sMthRateSecretPlayTranferBackAmt /10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
					,wSysRemark = N'B數單 ' + @sRefNo + ' - ' + ma.wAgentCode + N' 月匯處理 ' + N'韓國11' + N' 存入 ' 
					+ CAST(CONVERT(real,@sMthRateSecretPlayTranferBackAmt /10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode

					FROM dbo.mAgent ma WITH (NOLOCK) WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					DtlID = '1'
					,wStoreType = 'STORE_C'
					FOR XML RAW('ChipTranDtl'), TYPE), 

					(SELECT 
					DtlID = '2'
					,wStoreType = 'STORE_C'
					FOR XML RAW('ChipTranDtl'), TYPE) 

					FOR XML PATH('DataSet'))

					IF	(@sTestTransferCentre = 'Y')
					BEGIN
						SELECT N'月匯處理1', @sXMLStr
					END   
				
					SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'月匯處理1',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11))  

					exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
 
					IF @pRtnCode > 0 BEGIN
 
						IF	(@sTestTransferCentreError = 'Y')
						BEGIN
							SELECT N'Error 月匯處理1',@sXMLStr
						END
        
						RAISERROR (@pErrMessage, 16, 1);
					END 


					------------------------------------------------------------------------------------------------------------------------
				
					----------------------------------扣澳門---------------------------------------------
													 --VS--
					----------------------------------存澳門---------------------------------------------

					SET @sXMLStr = '';
																																																																											
					SET @sXMLStr = (SELECT																																																																											 
					(SELECT 
					wMainCompNo	= @pMainCompNo
					,wMainCageCodeIn = @pMainCageCodeIn
					,wMainCounter = @pMainCounter				
					,wCompNo = '95'	
					,wCageCodeIn = (SELECT TOP 1 wCageCodeIn FROM mCage WHERE wCompNo = 95)
					,wCounter = '1'
					,wUpdBy	= @pUpdBy	
					,wAuthBy = @pAuthBy
					,wDepositor	= @sCustomerCName
					,wCustomerRid = @sCustomerRid
					,wIDNo = ''
					,wFuncCd = 'spa.SetBPlayExchange'	
					,wAgentCodeIn

					FROM dbo.mAgent ma WITH (NOLOCK) WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant
					FOR XML RAW('TransferModel'), TYPE) ,
				
					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '1'
					,wTranSeq = '1'
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeIn11_KoreaExChange
					,wTransferTranType = 'FROM'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = '95'
					,wCageCodeIn = (SELECT TOP 1 wCageCodeIn FROM mCage WHERE wCompNo = 95)
					,wCounter = '1'
					,wAmount = ABS(@sMthRateSecretPlayTranferBackAmt) * @sSourceFxRate
					,wCurrCode = @sSourceCurrCode 
					,wFxRate = 1
					,wFxRateToHKD = @sSourceFxRateHKD
					,wRefNo = ''

					--,wRemark = N'B數單 ' + @sRefNo + ' - ' + ma.wAgentCode + N' 月匯處理 ' + N'韓國11 轉出 '
					,wRemark = N'' -- By Alfred, #OP19109
					+ CAST(CONVERT(real,(@sMthRateSecretPlayTranferBackAmt * @sSourceFxRate) /10000) AS VARCHAR(50)) + N'萬 ' + @sSourceCurrCode  
					,wSysRemark = N'B數單 ' + @sRefNo + ' - ' + ma.wAgentCode + N' 月匯處理 ' + N'韓國11 轉出 ' 
					+ CAST(CONVERT(real,(@sMthRateSecretPlayTranferBackAmt * @sSourceFxRate) /10000) AS VARCHAR(50)) + N'萬 ' + @sSourceCurrCode 

					FROM dbo.mAgent ma WITH (NOLOCK) WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '2'
					,wTranSeq = '2'
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeInAgentParticipant
					,wTransferTranType = 'TO'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = '95'
					,wCageCodeIn = (SELECT TOP 1 wCageCodeIn FROM mCage WHERE wCompNo = 95)
					,wCounter = '1'
					,wAmount = ABS(@sMthRateSecretPlayTranferBackAmt) * @sSourceFxRate
					,wCurrCode = @sSourceCurrCode 
					,wFxRate = 1
					,wFxRateToHKD = @sSourceFxRateHKD
					,wRefNo = ''

					--,wRemark = N'B數單 ' + @sRefNo + N' - 月匯處理 ' + ma.wAgentCode + N' 存入 ' 
					,wRemark = N'' -- By Alfred, #OP19109
					+ CAST(CONVERT(real,(@sMthRateSecretPlayTranferBackAmt * @sSourceFxRate) /10000) AS VARCHAR(50)) + N'萬 ' + @sSourceCurrCode 
					,wSysRemark = N'B數單 ' + @sRefNo + N' - 月匯處理 ' + ma.wAgentCode + N' 存入 ' 
					+ CAST(CONVERT(real,(@sMthRateSecretPlayTranferBackAmt * @sSourceFxRate) /10000) AS VARCHAR(50)) + N'萬 ' + @sSourceCurrCode 

					FROM dbo.mAgent ma WITH (NOLOCK) WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					DtlID = '1'
					,wStoreType = 'STORE_C'
					FOR XML RAW('ChipTranDtl'), TYPE), 

					(SELECT 
					DtlID = '2'
					,wStoreType = 'STORE_C'
					FOR XML RAW('ChipTranDtl'), TYPE) 

					FOR XML PATH('DataSet'))

					IF	(@sTestTransferCentre = 'Y')
					BEGIN
						SELECT N'月匯處理2', @sXMLStr
					END     

					SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'月匯處理2',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11)) 

					exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
 
					IF @pRtnCode > 0 BEGIN
 
						IF	(@sTestTransferCentreError = 'Y')
						BEGIN
							SELECT N'Error 月匯處理2',@sXMLStr
						END
        
						RAISERROR (@pErrMessage, 16, 1);
					END 				
									
				END	
			END


			-- 澳洲 ------------------------------------------------------------------------------------------------------------------------------
			IF (@sGameSite IN ('31','53'))
			BEGIN
				--AGENT 存回/上下數 存澳門------------------------------------------------------------------------------------------------------------------------------
				-- 無 tick 存本地 & 澳洲先會做, 存落中央賬房
				IF (@sIsStoreLocal = 'N' and @sExChangeDiffAmt > 0)
				BEGIN

					----------------------------------扣當地---------------------------------------------
													 --VS--
					----------------------------------存當地----------------------------------------------

					SET @sXMLStr = '';
																																																																											
					SET @sXMLStr = (SELECT																																																																											 
					(SELECT 
					wMainCompNo	= @pMainCompNo
					,wMainCageCodeIn = @pMainCageCodeIn
					,wMainCounter = @pMainCounter
					,wCompNo = @sLocalCompNo
					,wCageCodeIn = @sLocalCageCodeIn
					,wCounter = @sLocalCounter 	
					,wUpdBy	= @pUpdBy	
					,wAuthBy = @pAuthBy
					,wDepositor	= @sCustomerCName
					,wCustomerRid = @sCustomerRid
					,wIDNo = ''
					,wFuncCd = 'spa.SetBPlayExchange'	
					,wAgentCodeIn

					FROM vwSCMv3_BPlayTranDtl
					WHERE 
						wBPlayTranRID = @pBPlayTranRID
						and wSeqNo = @sSeqNo
					FOR XML RAW('TransferModel'), TYPE) ,
				
					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '1'
					,wTranSeq = '1'
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeIn
					,wTransferTranType = 'FROM'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = @sLocalCompNo
					,wCageCodeIn = @sLocalCageCodeIn
					,wCounter = @sLocalCounter
					,wAmount = ABS(@sExChangeDiffAmt)
					,wCurrCode = wCustCurrCode
					,wFxRate = 1
					,wFxRateToHKD = ISNULL((SELECT CASE WHEN @sRateType = 'D' THEN wFxRate ELSE @sSourceFxRate * @sSourceFxRateHKD END FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode AND cl.wToCurr = 'HKD'),'1')
					,wRefNo = wRefNo

					--,wRemark = N'B數單 ' + @sRefNo + N' - 存澳門 ' + @sAgentCode + N' 轉出 ' + CAST(CONVERT(real,@sExChangeDiffAmt / 10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
					,wRemark = N'' -- By Alfred, #OP19109
					,wSysRemark = N'B數單 ' + @sRefNo + N' - 存澳門 ' + @sAgentCode + N' 轉出 ' + CAST(CONVERT(real,@sExChangeDiffAmt / 10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
				
					FROM vwSCMv3_BPlayTranDtl
					WHERE 
						wBPlayTranRID = @pBPlayTranRID
						and wSeqNo = @sSeqNo
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '2'
					,wTranSeq = '2'
					,RowID = 0
					,wAgentCodeIn = CASE WHEN @sRateType = 'M' THEN @sAgentCodeIn1_AustraliaExChange WHEN @sSettleCurrCode = 'HKD' OR @sExchangeCurrCode = 'HKD' THEN @sAgentCodeIn2_AustraliaExChange ELSE @sAgentCodeIn3_AustraliaExChange END  
					,wTransferTranType = 'TO'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = @sLocalCompNo
					,wCageCodeIn = @sLocalCageCodeIn
					,wCounter = @sLocalCounter
					,wAmount = ABS(@sExChangeDiffAmt)
					,wCurrCode = wCustCurrCode
					,wFxRate = 1
					,wFxRateToHKD = ISNULL((SELECT CASE WHEN @sRateType = 'D' THEN wFxRate ELSE @sSourceFxRate * @sSourceFxRateHKD END FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode AND cl.wToCurr = 'HKD'),'1')
					,wRefNo = wRefNo

					--,wRemark = N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 存澳門 '
					--+ CASE WHEN @sRateType = 'M' THEN N'墨1' WHEN @sSettleCurrCode = 'HKD' OR @sExchangeCurrCode = 'HKD' THEN N'墨2' ELSE N'墨3' END
					--+N' 存入 ' + CAST(CONVERT(real,@sExChangeDiffAmt /10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
					,wRemark = N'' -- By Alfred, #OP19109
					,wSysRemark = N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 存澳門 '
					+ CASE WHEN @sRateType = 'M' THEN N'墨1' WHEN @sSettleCurrCode = 'HKD' OR @sExchangeCurrCode = 'HKD' THEN N'墨2' ELSE N'墨3' END
					+N' 存入 ' + CAST(CONVERT(real,@sExChangeDiffAmt /10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode

					FROM vwSCMv3_BPlayTranDtl
					WHERE 
						wBPlayTranRID = @pBPlayTranRID
						and wSeqNo = @sSeqNo
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					DtlID = '1'
					,wStoreType = 'STORE_C'
					FOR XML RAW('ChipTranDtl'), TYPE), 

					(SELECT 
					DtlID = '2'
					,wStoreType = 'STORE_C'
					FOR XML RAW('ChipTranDtl'), TYPE) 

					FOR XML PATH('DataSet'))

					IF	(@sTestTransferCentre = 'Y')
					BEGIN
						SELECT N'存澳門1', @sXMLStr
					END   
				
					SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'存澳門1',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11))  

					exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
 
					IF @pRtnCode > 0 BEGIN
 
						IF	(@sTestTransferCentreError = 'Y')
						BEGIN
							SELECT N'Error 存澳門1',@sXMLStr
						END
        
						RAISERROR (@pErrMessage, 16, 1);
					END 


					------------------------------------------------------------------------------------------------------------------------
				
					----------------------------------扣澳門---------------------------------------------
													 --VS--
					----------------------------------存澳門---------------------------------------------

					SET @sXMLStr = '';
																																																																											
					SET @sXMLStr = (SELECT																																																																											 
					(SELECT 
					wMainCompNo	= @pMainCompNo
					,wMainCageCodeIn = @pMainCageCodeIn
					,wMainCounter = @pMainCounter
					,wCompNo = '95'	
					,wCageCodeIn = (SELECT TOP 1 wCageCodeIn FROM mCage WHERE wCompNo = 95)
					,wCounter = '1'
					,wUpdBy	= @pUpdBy	
					,wAuthBy = @pAuthBy
					,wDepositor	= @sCustomerCName
					,wCustomerRid = @sCustomerRid
					,wIDNo = ''
					,wFuncCd = 'spa.SetBPlayExchange'	
					,wAgentCodeIn

					FROM vwSCMv3_BPlayTranDtl
					WHERE 
						wBPlayTranRID = @pBPlayTranRID
						and wSeqNo = @sSeqNo
					FOR XML RAW('TransferModel'), TYPE) ,
				
					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '1'
					,wTranSeq = '1'
					,RowID = 0
					,wAgentCodeIn = CASE WHEN @sRateType = 'M' THEN @sAgentCodeIn1_AustraliaExChange WHEN @sSettleCurrCode = 'HKD' OR @sExchangeCurrCode = 'HKD' THEN @sAgentCodeIn2_AustraliaExChange ELSE @sAgentCodeIn3_AustraliaExChange END
					,wTransferTranType = 'FROM'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = '95'	
					,wCageCodeIn = (SELECT TOP 1 wCageCodeIn FROM mCage WHERE wCompNo = 95)
					,wCounter = '1'
					,wAmount = (@sExChangeDiffAmt * (SELECT CASE WHEN @sRateType = 'D' THEN wFxRate ELSE @sSourceFxRate END FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = @sExchangeCurrCode)) 
					,wCurrCode = @sExchangeCurrCode 
					,wFxRate = 1
					,wFxRateToHKD = ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = @sExchangeCurrCode AND cl.wToCurr = 'HKD'),'1')
					,wRefNo = wRefNo

					--,wRemark = N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 存澳門 '
					--+ CASE WHEN @sRateType = 'M' THEN N'墨1' WHEN @sSettleCurrCode = 'HKD' OR @sExchangeCurrCode = 'HKD' THEN N'墨2' ELSE N'墨3' END
					--+ N' 轉出 ' 
					--+ CAST(CONVERT(real,(@sExChangeDiffAmt * (SELECT CASE WHEN @sRateType = 'D' THEN wFxRate ELSE @sSourceFxRate END FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = @sExchangeCurrCode)) /10000) AS VARCHAR(50)) 
					--+ N'萬 ' + @sExchangeCurrCode  
					,wRemark = N'' -- By Alfred, #OP19109
					,wSysRemark = N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 存澳門 ' 
					+ CASE WHEN @sRateType = 'M' THEN N'墨1' WHEN @sSettleCurrCode = 'HKD' OR @sExchangeCurrCode = 'HKD' THEN N'墨2' ELSE N'墨3' END				
					+ N' 轉出 ' 
					+ CAST(CONVERT(real,(@sExChangeDiffAmt * (SELECT CASE WHEN @sRateType = 'D' THEN wFxRate ELSE @sSourceFxRate END FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = @sExchangeCurrCode)) /10000) AS VARCHAR(50)) 
					+ N'萬 ' + @sExchangeCurrCode 

					FROM vwSCMv3_BPlayTranDtl
					WHERE 
						wBPlayTranRID = @pBPlayTranRID
						and wSeqNo = @sSeqNo
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '2'
					,wTranSeq = '2'
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeIn
					,wTransferTranType = 'TO'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = '95'	
					,wCageCodeIn = (SELECT TOP 1 wCageCodeIn FROM mCage WHERE wCompNo = 95)
					,wCounter = '1'
					,wAmount = (@sExChangeDiffAmt * (SELECT CASE WHEN @sRateType = 'D' THEN wFxRate ELSE @sSourceFxRate END FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = @sExchangeCurrCode)) 
					,wCurrCode = @sExchangeCurrCode 
					,wFxRate = 1
					,wFxRateToHKD = ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = @sExchangeCurrCode AND cl.wToCurr = 'HKD'),'1')
					,wRefNo = wRefNo

					--,wRemark = N'B數單 ' + @sRefNo + N' - 存澳門 ' + @sAgentCode + N' 存入 ' 
					--+ CAST(CONVERT(real,(@sExChangeDiffAmt * (SELECT CASE WHEN @sRateType = 'D' THEN wFxRate ELSE @sSourceFxRate END FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = @sExchangeCurrCode)) /10000) AS VARCHAR(50)) 
					--+ N'萬 ' + @sExchangeCurrCode 
					,wRemark = N'' -- By Alfred, #OP19109
					,wSysRemark = N'B數單 ' + @sRefNo + N' - 存澳門 ' + @sAgentCode + N' 存入 ' 
					+ CAST(CONVERT(real,(@sExChangeDiffAmt * (SELECT CASE WHEN @sRateType = 'D' THEN wFxRate ELSE @sSourceFxRate END FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = @sExchangeCurrCode)) /10000) AS VARCHAR(50)) 
					+ N'萬 ' + @sExchangeCurrCode 

					FROM vwSCMv3_BPlayTranDtl
					WHERE 
						wBPlayTranRID = @pBPlayTranRID
						and wSeqNo = @sSeqNo
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					DtlID = '1'
					,wStoreType = 'STORE_C'
					FOR XML RAW('ChipTranDtl'), TYPE), 

					(SELECT 
					DtlID = '2'
					,wStoreType = 'STORE_C'
					FOR XML RAW('ChipTranDtl'), TYPE) 

					FOR XML PATH('DataSet'))

					IF	(@sTestTransferCentre = 'Y')
					BEGIN
						SELECT N'存澳門2', @sXMLStr
					END     

					SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'存澳門2',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11)) 

					exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
 
					IF @pRtnCode > 0 BEGIN
 
						IF	(@sTestTransferCentreError = 'Y')
						BEGIN
							SELECT N'Error 存澳門2',@sXMLStr
						END
        
						RAISERROR (@pErrMessage, 16, 1);
					END 
								
				END	

				--股東偷食月匯..上下數/佣金要 存澳門 -- 無凍結
				IF (@sRateType = 'M' AND @sMthRateSecretPlayTranferBackAmt > 0 AND @sIsParticipantHoldMarker ='N')
				BEGIN

					----------------------------------扣當地---------------------------------------------
													 --VS--
					----------------------------------存當地----------------------------------------------

					SET @sXMLStr = '';
																																																																											
					SET @sXMLStr = (SELECT																																																																											 
					(SELECT 
					wMainCompNo	= @pMainCompNo
					,wMainCageCodeIn = @pMainCageCodeIn
					,wMainCounter = @pMainCounter
					,wCompNo = @sLocalCompNo
					,wCageCodeIn = @sLocalCageCodeIn
					,wCounter = @sLocalCounter 	
					,wUpdBy	= @pUpdBy	
					,wAuthBy = @pAuthBy
					,wDepositor	= @sCustomerCName
					,wCustomerRid = @sCustomerRid
					,wIDNo = ''
					,wFuncCd = 'spa.SetBPlayExchange'	
					,wAgentCodeIn

					FROM dbo.mAgent ma WITH (NOLOCK) WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant
					FOR XML RAW('TransferModel'), TYPE) ,
				
					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '1'
					,wTranSeq = '1'
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeInAgentParticipant
					,wTransferTranType = 'FROM'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = @sLocalCompNo
					,wCageCodeIn = @sLocalCageCodeIn
					,wCounter = @sLocalCounter
					,wAmount = ABS(@sMthRateSecretPlayTranferBackAmt)
					,wCurrCode = @sSettleCurrCode
					,wFxRate = 1
					,wFxRateToHKD = @sSourceFxRate * @sSourceFxRateHKD
					,wRefNo = ''

					--,wRemark = N'B數單 ' + @sRefNo + N' - 月匯處理 ' + ma.wAgentCode + N' 轉出 ' + CAST(CONVERT(real,ABS(@sMthRateSecretPlayTranferBackAmt) / 10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
					,wRemark = N'' -- By Alfred, #OP19109
					,wSysRemark = N'B數單 ' + @sRefNo + N' - 月匯處理 ' + ma.wAgentCode + N' 轉出 ' + CAST(CONVERT(real,ABS(@sMthRateSecretPlayTranferBackAmt) / 10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
				
					FROM dbo.mAgent ma WITH (NOLOCK) WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '2'
					,wTranSeq = '2'
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeIn1_AustraliaExChange 
					,wTransferTranType = 'TO'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = @sLocalCompNo
					,wCageCodeIn = @sLocalCageCodeIn
					,wCounter = @sLocalCounter
					,wAmount = ABS(@sMthRateSecretPlayTranferBackAmt)
					,wCurrCode = @sSettleCurrCode
					,wFxRate = 1
					,wFxRateToHKD = @sSourceFxRate * @sSourceFxRateHKD
					,wRefNo = ''

					--,wRemark = N'B數單 ' + @sRefNo + ' - ' + ma.wAgentCode + N' 月匯處理 墨1 存入 ' + CAST(CONVERT(real,ABS(@sMthRateSecretPlayTranferBackAmt) /10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
					,wRemark = N'' -- By Alfred, #OP19109
					,wSysRemark = N'B數單 ' + @sRefNo + ' - ' + ma.wAgentCode + N' 月匯處理 墨1 存入 ' + CAST(CONVERT(real,ABS(@sMthRateSecretPlayTranferBackAmt) /10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode

					FROM dbo.mAgent ma WITH (NOLOCK) WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					DtlID = '1'
					,wStoreType = 'STORE_C'
					FOR XML RAW('ChipTranDtl'), TYPE), 

					(SELECT 
					DtlID = '2'
					,wStoreType = 'STORE_C'
					FOR XML RAW('ChipTranDtl'), TYPE) 

					FOR XML PATH('DataSet'))

					IF	(@sTestTransferCentre = 'Y')
					BEGIN
						SELECT N'月匯處理1', @sXMLStr
					END   
				
					SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'月匯處理1',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11))  

					exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
 
					IF @pRtnCode > 0 BEGIN
 
						IF	(@sTestTransferCentreError = 'Y')
						BEGIN
							SELECT N'Error 月匯處理1',@sXMLStr
						END
        
						RAISERROR (@pErrMessage, 16, 1);
					END 


					------------------------------------------------------------------------------------------------------------------------
				
					----------------------------------扣澳門---------------------------------------------
													 --VS--
					----------------------------------存澳門---------------------------------------------

					SET @sXMLStr = '';
																																																																											
					SET @sXMLStr = (SELECT																																																																											 
					(SELECT 
					wMainCompNo	= @pMainCompNo
					,wMainCageCodeIn = @pMainCageCodeIn
					,wMainCounter = @pMainCounter
					,wCompNo = '95'	
					,wCageCodeIn = (SELECT TOP 1 wCageCodeIn FROM mCage WHERE wCompNo = 95)
					,wCounter = '1'
					,wUpdBy	= @pUpdBy	
					,wAuthBy = @pAuthBy
					,wDepositor	= @sCustomerCName
					,wCustomerRid = @sCustomerRid
					,wIDNo = ''
					,wFuncCd = 'spa.SetBPlayExchange'	
					,wAgentCodeIn

					FROM dbo.mAgent ma WITH (NOLOCK) WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant
					FOR XML RAW('TransferModel'), TYPE) ,
				
					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '1'
					,wTranSeq = '1'
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeIn1_AustraliaExChange
					,wTransferTranType = 'FROM'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = '95'	
					,wCageCodeIn = (SELECT TOP 1 wCageCodeIn FROM mCage WHERE wCompNo = 95)
					,wCounter = '1'
					,wAmount = (ABS(@sMthRateSecretPlayTranferBackAmt) * @sSourceFxRate) 
					,wCurrCode = @sExchangeCurrCode 
					,wFxRate = 1
					,wFxRateToHKD = @sSourceFxRateHKD
					,wRefNo = ''

					--,wRemark = N'B數單 ' + @sRefNo + ' - ' + ma.wAgentCode + N' 月匯處理 墨1 轉出 ' 
					--+ CAST(CONVERT(real,(ABS(@sMthRateSecretPlayTranferBackAmt) * @sSourceFxRate) /10000) AS VARCHAR(50)) 
					--+ N'萬 ' + @sExchangeCurrCode  
					,wRemark = N'' -- By Alfred, #OP19109
					,wSysRemark = N'B數單 ' + @sRefNo + ' - ' + ma.wAgentCode + N' 月匯處理 墨1 轉出 ' 
					+ CAST(CONVERT(real,(ABS(@sMthRateSecretPlayTranferBackAmt) * @sSourceFxRate) /10000) AS VARCHAR(50)) 
					+ N'萬 ' + @sExchangeCurrCode 

					FROM dbo.mAgent ma WITH (NOLOCK) WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '2'
					,wTranSeq = '2'
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeInAgentParticipant
					,wTransferTranType = 'TO'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = '95'	
					,wCageCodeIn = (SELECT TOP 1 wCageCodeIn FROM mCage WHERE wCompNo = 95)
					,wCounter = '1'
					,wAmount = (ABS(@sMthRateSecretPlayTranferBackAmt) * @sSourceFxRate) 
					,wCurrCode = @sExchangeCurrCode 
					,wFxRate = 1
					,wFxRateToHKD = @sSourceFxRateHKD
					,wRefNo = ''

					--,wRemark = N'B數單 ' + @sRefNo + N' - 月匯處理 ' + ma.wAgentCode + N' 存入 ' 
					--+ CAST(CONVERT(real,(ABS(@sMthRateSecretPlayTranferBackAmt) * @sSourceFxRate) /10000) AS VARCHAR(50)) 
					--+ N'萬 ' + @sExchangeCurrCode 
					,wRemark = N'' -- By Alfred, #OP19109
					,wSysRemark = N'B數單 ' + @sRefNo + N' - 月匯處理 ' + ma.wAgentCode + N' 存入 ' 
					+ CAST(CONVERT(real,(ABS(@sMthRateSecretPlayTranferBackAmt) * @sSourceFxRate) /10000) AS VARCHAR(50)) 
					+ N'萬 ' + @sExchangeCurrCode 

					FROM dbo.mAgent ma WITH (NOLOCK) WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					DtlID = '1'
					,wStoreType = 'STORE_C'
					FOR XML RAW('ChipTranDtl'), TYPE), 

					(SELECT 
					DtlID = '2'
					,wStoreType = 'STORE_C'
					FOR XML RAW('ChipTranDtl'), TYPE) 

					FOR XML PATH('DataSet'))

					IF	(@sTestTransferCentre = 'Y')
					BEGIN
						SELECT N'月匯處理2', @sXMLStr
					END     

					SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'月匯處理2',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11)) 

					exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
 
					IF @pRtnCode > 0 BEGIN
 
						IF	(@sTestTransferCentreError = 'Y')
						BEGIN
							SELECT N'Error 月匯處理2',@sXMLStr
						END
        
						RAISERROR (@pErrMessage, 16, 1);
					END 
								
				END	
			END
			---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

			UPDATE eSCMv3_BPlayExchangeLog SET wRequestLog = @sXMLStrLog WHERE wBPlayRefNo = @sRefNo AND wStatus = 'A'

		END
		ELSE
		BEGIN

			IF (@sIsRetruenHold > 0)
			BEGIN
			--解凍-------------------------------------------------------------------
			INSERT INTO #ResulteChipTran
				(RowID
				,wTranType
				,wAgentCodeIn
				,wCashChip
				,wRemark
				,wAgentCode
				,wCName
				,wCurrCode
				,wGUID)
			SELECT
			@sLoopStart - 1 + ROW_NUMBER() OVER (ORDER BY RowID) + 2000
			,'CR'
			,wAgentCodeIn
			,wAmount
			,wRemark = CASE WHEN @sIsSecretPlay = 'Y' THEN N'解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(real,wAmount/10000) AS VARCHAR(50)) + N'萬'
					ELSE N'B數單 ' + @sRefNo + N' - 解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(real,wAmount/10000) AS VARCHAR(50)) + N'萬 結算金額:上下數' + 
						(CASE WHEN @pCapitalRealWinLoss <0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(real,@pCapitalRealWinLoss/10000)) AS VARCHAR(50)) + N'萬' END
			 
			,@sAgentCode
			,@sAgentCName
			,wCurrCode
			,''
			FROM eCapitalTran WHERE wBPlayRefNo = @sRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wCompNo = @sGameSite
		
			SET @sLoopStart = @sLoopStart + (SELECT COUNT(*) FROM eCapitalTran WHERE wBPlayRefNo = @sRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wCompNo = @sGameSite)
			END

			--回M (先扣 存卡 後回 IOU)
			/**************************************************************
			存回 / 柴 / 客下 才回
			(客上即存回)
			***** 總數化萬位再回M >> 改為百位 OP#474 *****	
			***** 本金結算貨幣不同 要轉換 *****		
			***************************************************************/
			IF (@sStoreLocal > 0 OR @swIsMaxIOU = 'Y' OR @pSettleRealWinLoss < 0 OR ISNULL(@pTelebetRtnAmt,0) > 0)
			BEGIN

				IF (@swIsMaxIOU = 'Y' OR @sStoreLocal_Org > 0 )
				BEGIN
					IF (@swIsMaxIOU = 'Y' AND @sIsRetruenHold > 0)
					BEGIN
						-- 如玩柴必可全回
						SELECT @sRtnM = SUM(wAmount) ,
						@sRtnCurrCode = ei.wCurrCode
						FROM #sIOUTran_refno ei WHERE 
						ei.wBPlayRefNo = @sRefNo
						AND isnull(wIsVoid,'N') = 'N'
						AND wStatus = 'O'
						AND wTranType in ('CIO','IO','SO','PO')
						GROUP BY ei.wCurrCode
					

						-- OP#5732 凍柴回M 需要自動扣其他貨幣 (地區跟現時交收次序/貨幣先用同貨幣後HKD--CNY--PHP--AUD--KRW / 先SOTRE後WIN) (先存回戶口)
						SELECT wAgentCodeIn, wCurrCode, CAST(SUM(wAmount) AS NUMERIC(18, 4)) AS wHoldAmount, @sRtnM AS wRtnM, CAST(0 AS NUMERIC(18, 4)) AS wRealBal, CAST(0 AS NUMERIC(18, 4)) AS wRealHoldAmt, CAST(0 AS NUMERIC(18, 4)) AS wMissingAmt
						INTO #AutoConvertHoldAmt_Display
						FROM eCapitalTran WHERE wBPlayRefNo = @sRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wCompNo = @sGameSite AND wIOURefNo IS NOT NULL
						GROUP BY wAgentCodeIn,wCurrCode

						DECLARE @sRtnM_Display NUMERIC(18,4) = @sRtnM - (SELECT ISNULL(SUM(wTranAmt),0) FROM #TmpSettleData WHERE wTranAgentCodeIn = (SELECT DISTINCT wAgentCodeIn FROM #AutoConvertHoldAmt_Display))
						- ISNULL(@sStoreLocal ,0) - ISNULL(@pTelebetRtnAmt,0)

						UPDATE acf SET wRtnM = @sRtnM_Display
						FROM #AutoConvertHoldAmt_Display acf	
								
						;WITH cteAgentbal AS (
							SELECT bal.wAgentCodeIn,bal.wCurrCode,SUM(bal.wStoreCashChip) AS wStoreCashChip , SUM(bal.wHoldChipAmt) AS wHoldChipAmt, 
							(SELECT TOP 1 wFxRate FROM #sCurrList scl WHERE scl.wCurr = bal.wCurrCode AND scl.wToCurr = @sRtnCurrCode) AS wConvertFxRate,
							SUM(bal.wChip_Win) AS wChip_Win,
							SUM(bal.wChip_Store) AS wChip_Store
						
							FROM dbo.mAgentBal bal 
							WHERE bal.wAgentCodeIn IN (SELECT DISTINCT wAgentCodeIn FROM #AutoConvertHoldAmt_Display)
							GROUP BY bal.wAgentCodeIn, bal.wCurrCode
						)
								
						SELECT bal.wAgentCodeIn,bal.wCurrCode, CAST(bal.wStoreCashChip AS NUMERIC(18, 4)) AS wStoreCashChip, CAST(bal.wHoldChipAmt AS NUMERIC(18, 4)) AS wHoldChipAmt, bal.wConvertFxRate,
						CAST(FLOOR(CASE WHEN bal.wCurrCode = @sRtnCurrCode OR bal.wChip_Win <= 0 THEN 0 ELSE 
						CASE WHEN (bal.wChip_Win - bal.wHoldChipAmt) > 0 THEN (bal.wChip_Win - bal.wHoldChipAmt) ELSE 0 END * wConvertFxRate
						END) AS NUMERIC(18, 4)) AS wConvertAmt_Win,

						CAST(FLOOR(CASE WHEN bal.wCurrCode = @sRtnCurrCode OR bal.wChip_Store <= 0 THEN 0 ELSE 
						(bal.wChip_Store - CASE WHEN bal.wChip_Win >= bal.wHoldChipAmt THEN 0 ELSE bal.wHoldChipAmt - bal.wChip_Win END) * wConvertFxRate 
						END) AS NUMERIC(18, 4)) AS wConvertAmt_Store

						INTO #TmpAgentBal_Exchange_Display
						FROM cteAgentbal bal 
						            
						--SELECT * FROM #TmpAgentBal_Exchange_Display
						
						UPDATE acf SET acf.wRealHoldAmt = wHoldChipAmt - wHoldAmount
						, wRealBal = mab.wStoreCashChip - (wHoldChipAmt - wHoldAmount)
						, wMissingAmt = @sRtnM_Display - (mab.wStoreCashChip - (wHoldChipAmt - wHoldAmount))
						FROM #AutoConvertHoldAmt_Display acf
						INNER JOIN #TmpAgentBal_Exchange_Display mab 
						ON acf.wAgentCodeIn = mab.wAgentCodeIn
						AND mab.wCurrCode = acf.wCurrCode

						--SELECT * FROM #AutoConvertHoldAmt_Display
						
						UPDATE scs SET 
						scs.wAgentCodeIn = bal.wAgentCodeIn,
						scs.wConvertAmt = CASE WHEN scs.wStoreType = 'STORE_C' THEN bal.wConvertAmt_Store ELSE bal.wConvertAmt_Win END ,
						scs.wFxRate = bal.wConvertFxRate
						FROM #sConvertAmtList scs
						INNER JOIN #TmpAgentBal_Exchange_Display bal
						ON scs.wCurrCode = bal.wCurrCode
						AND (bal.wConvertAmt_Win > 0 OR bal.wConvertAmt_Store > 0)

						DELETE FROM #sConvertAmtList WHERE wConvertAmt = 0

						--SELECT * FROM #sConvertAmtList

						IF (SELECT SUM(wConvertAmt) FROM #sConvertAmtList) < (SELECT SUM(wMissingAmt) FROM #AutoConvertHoldAmt_Display)
						BEGIN
							SET @pErrMessage = N'結存不足以回M'
							RAISERROR (@pErrMessage, 16, 1);
						END
												
						SELECT @sMissingAmt = SUM(wMissingAmt), @sMissingAmt_org = SUM(wMissingAmt) FROM #AutoConvertHoldAmt_Display
						
						UPDATE scs SET
						scs.wRealConvertAmt = CASE WHEN scs.wConvertAmt >= @sMissingAmt_org THEN @sMissingAmt_org ELSE scs.wConvertAmt END,
						@sMissingAmt_org = CASE WHEN @sMissingAmt != @sMissingAmt_org THEN @sMissingAmt ELSE @sMissingAmt_org END, 
						@sMissingAmt = CASE WHEN scs.wConvertAmt >= @sMissingAmt THEN 0 ELSE @sMissingAmt - scs.wConvertAmt END						
						FROM #sConvertAmtList scs
						
						--SELECT * FROM #sConvertAmtList

						SELECT @sLoopCount = COUNT(*) FROM #sConvertAmtList WHERE wRealConvertAmt > 0
						
						--Reorder
						UPDATE cal SET 
						cal.RowNum = @sConvertAmtList_NewOrder
						,@sConvertAmtList_NewOrder = @sConvertAmtList_NewOrder + 1
						FROM #sConvertAmtList cal
            
						--SELECT * FROM #sConvertAmtList

						IF @sLoopCount > 0
						BEGIN 

							INSERT INTO #ResulteChipTran
							(RowID
							,wTranType
							,wAgentCodeIn
							,wCashChip
							,wRemark
							,wAgentCode
							,wCName
							,wCurrCode 
							,wGUID)
							SELECT 
							RowNum + 2500
							,'CR'
							,cal.wAgentCodeIn
							,cal.wRealConvertAmt / cal.wFxRate 
							,CONCAT(@sAgentCode, N' 貨幣轉換 - ',CAST(CONVERT(REAL,(cal.wRealConvertAmt / cal.wFxRate)/10000) AS VARCHAR(50)), N'萬 ',cal.wCurrCode ,N' 兌換成 ', CAST(CONVERT(REAL,cal.wRealConvertAmt/10000) AS VARCHAR(50)), N'萬 ', @sRtnCurrCode , N' 匯率為 :', CAST(CONVERT(REAL,cal.wFxRate) AS VARCHAR(50)))
							,ma.wAgentCode
							,ma.wCName
							,cal.wCurrCode
							,''
							FROM #sConvertAmtList cal 
							INNER JOIN dbo.mAgent ma
							ON cal.wAgentCodeIn = ma.wAgentCodeIn
							WHERE wRealConvertAmt > 0

							INSERT INTO #ResulteChipTran
							(RowID
							,wTranType
							,wAgentCodeIn
							,wCashChip
							,wRemark
							,wAgentCode
							,wCName
							,wCurrCode 
							,wGUID)
							SELECT 
							RowNum + 2600
							,'CS'
							,cal.wAgentCodeIn
							,wRealConvertAmt
							,CONCAT(@sAgentCode, N' 貨幣轉換 - ',CAST(CONVERT(REAL,(cal.wRealConvertAmt / cal.wFxRate)/10000) AS VARCHAR(50)), N'萬 ',cal.wCurrCode ,N' 兌換成 ', CAST(CONVERT(REAL,cal.wRealConvertAmt/10000) AS VARCHAR(50)), N'萬 ', @sRtnCurrCode , N' 匯率為 :', CAST(CONVERT(REAL,cal.wFxRate) AS VARCHAR(50)))
							,ma.wAgentCode
							,ma.wCName
							,@sRtnCurrCode
							,''
							FROM #sConvertAmtList cal 
							INNER JOIN dbo.mAgent ma
							ON cal.wAgentCodeIn = ma.wAgentCodeIn
							WHERE wRealConvertAmt > 0
				
						END

						-------------------------------------------------------------------------------------------------------------------------

					END
					ELSE
					BEGIN
						-- 交易數 加 存回
						SELECT @sRtnM = SUM(wTranAmt) FROM #TmpSettleData WHERE wTranAgentCodeIn = @sAgentCodeIn
						SET @sRtnM = ROUND(isnull(@sRtnM,0) + isnull(@sStoreLocal_Org,0),@sIOURtnDigit,1)
					END
				END
				ELSE
				BEGIN
					-- 如只有客下只用交易收回
					SELECT @sRtnM = SUM(wTranAmt) FROM #TmpSettleData WHERE wTranAgentCodeIn = @sAgentCodeIn
					SET @sRtnM = ROUND(@sRtnM,@sIOURtnDigit,1)
				END
				
				--HOLD卡出M 需全回
				IF (ISNULL(@swIsMaxIOU,'N') = 'N' AND @sIsHoldStoreMarker = 'Y') 
				BEGIN

					--回M 總數
					SELECT @sRtnM = SUM(wAmount) ,
					@sRtnCurrCode = ei.wCurrCode
					FROM #sIOUTran_refno ei WHERE 
					ei.wBPlayRefNo = @sRefNo
					AND isnull(wIsVoid,'N') = 'N'
					AND wStatus = 'O'
					AND wTranType in ('CIO','IO','SO','PO')
					AND ei.wRollSource = 'HOLD_STORE'
					GROUP BY ei.wCurrCode
					
					SELECT ct.wAgentCodeIn, ct.wCurrCode AS wCurrCode, SUM(ct.wAmount) AS wHoldAmount, @sRtnM AS wRtnM, CONVERT(DECIMAL(22,6),0) AS wRealBal, CONVERT(DECIMAL(22,6),0) AS wRealHoldAmt, CONVERT(DECIMAL(22,6),0) AS wMissingAmt
					INTO #AutoConvertHoldAmt_Display_HS
					FROM eCapitalTran ct
					INNER JOIN #sIOUTran_refno iou
					ON ct.wIOURefNo = iou.wRefNo
					AND iou.wStatus = 'O'
					AND iou.wTranType in ('CIO','IO','SO','PO')
					WHERE ct.wBPlayRefNo = @sRefNo AND ct.wTranType = 'CS' AND ct.wType = 'H' AND ct.wStatus = 'O' AND ct.wCompNo = @sGameSite AND ct.wIOURefNo IS NOT NULL
					GROUP BY ct.wAgentCodeIn, ct.wCurrCode

					--回M 總數扣減上下數 = 實際需要提卡回M 數字
					DECLARE @sRtnM_Display_HS NUMERIC(18,4) = @sRtnM - (SELECT ISNULL(SUM(wTranAmt),0) FROM #TmpSettleData WHERE wTranAgentCodeIn = (SELECT DISTINCT wAgentCodeIn FROM #AutoConvertHoldAmt_Display_HS))
						- ISNULL(@sStoreLocal ,0) - ISNULL(@pTelebetRtnAmt,0)

					UPDATE acf SET wRtnM = @sRtnM_Display_HS
					FROM #AutoConvertHoldAmt_Display_HS acf	

					--SELECT @sRtnM AS [@sRtnM], @sRtnCurrCode AS [@sRtnCurrCode], @sRtnM_Display_HS AS [@sRtnM_Display_HS], @sSourceFxRate AS [@sSourceFxRate];
				

					--存卡結餘
					;WITH cteAgentbal AS (						

						SELECT bal.wAgentCodeIn,bal.wCurrCode,SUM(bal.wStoreCashChip) AS wStoreCashChip , SUM(bal.wHoldChipAmt) AS wHoldChipAmt, 

						(SELECT TOP 1 CASE WHEN @sRateType = 'D' THEN wFxRate  ELSE (1 / @sSourceFxRate) * wFxRate END   
						FROM #sCurrList scl 
						WHERE scl.wCurr = bal.wCurrCode 
						AND scl.wToCurr = CASE WHEN @sRateType = 'D' THEN @sRtnCurrCode ELSE @sSourceCurrCode END) AS wConvertFxRate,

						SUM(bal.wChip_Win) AS wChip_Win,
						SUM(bal.wChip_Store) AS wChip_Store

						FROM dbo.mAgentBal bal 
						WHERE bal.wAgentCodeIn IN (SELECT DISTINCT wAgentCodeIn FROM #AutoConvertHoldAmt_Display_HS)
						--AND (@sRateType = 'D' OR (@sRateType = 'M' AND @sSettleCurrCode <> bal.wCurrCode))
						GROUP BY bal.wAgentCodeIn, bal.wCurrCode


					), cteData AS (
						SELECT cte.wAgentCodeIn,
							cte.wCurrCode,
							SUM(cte.wStoreCashChip) AS wStoreCashChip,
							SUM(cte.wHoldChipAmt) AS wHoldChipAmt,
							cte.wConvertFxRate,
							SUM(cte.wChip_Win) AS wChip_Win,
							SUM(cte.wChip_Store) AS wChip_Store
						FROM cteAgentbal cte
						GROUP BY cte.wAgentCodeIn,
							cte.wCurrCode,
							cte.wConvertFxRate
					)

					SELECT bal.wAgentCodeIn,bal.wCurrCode, bal.wStoreCashChip , bal.wHoldChipAmt, bal.wConvertFxRate,
					FLOOR(CASE WHEN (bal.wCurrCode = @sRtnCurrCode AND  @sRtnCurrCode = @sSourceCurrCode) OR bal.wChip_Win <= 0 THEN 0 ELSE 
					CASE WHEN (bal.wChip_Win - bal.wHoldChipAmt + acf.wHoldAmount) > 0 THEN (bal.wChip_Win - bal.wHoldChipAmt + acf.wHoldAmount) ELSE 0 END * wConvertFxRate
					END) AS wConvertAmt_Win,

					FLOOR(CASE WHEN (bal.wCurrCode = @sRtnCurrCode AND  @sRtnCurrCode = @sSourceCurrCode) OR bal.wChip_Store <= 0 THEN 0 ELSE 
					(bal.wChip_Store - CASE WHEN (bal.wChip_Win - bal.wHoldChipAmt + acf.wHoldAmount) > 0 THEN 0 ELSE (bal.wChip_Win - bal.wHoldChipAmt + acf.wHoldAmount) * -1 END) * wConvertFxRate 
					END) AS wConvertAmt_Store
					INTO #TmpAgentBal_Exchange_Display_HS
					FROM cteData bal 
					LEFT JOIN #AutoConvertHoldAmt_Display_HS acf
					ON bal.wCurrCode = acf.wCurrCode
					AND bal.wAgentCodeIn = acf.wAgentCodeIn
						            
					--SELECT * FROM #TmpAgentBal_Exchange_Display_HS

					--計算相同貨幣直接回M 不足額
					--如果wMissingAmt = 負數則有足夠餘額
					UPDATE acf SET acf.wRealHoldAmt = wHoldChipAmt - wHoldAmount
					, wRealBal = mab.wStoreCashChip - (wHoldChipAmt - wHoldAmount)
					, wMissingAmt = @sRtnM_Display_HS - ((mab.wStoreCashChip - (wHoldChipAmt - wHoldAmount)) * CASE WHEN @sRtnCurrCode <> acf.wCurrCode THEN mab.wConvertFxRate ELSE 1 END)
					FROM #AutoConvertHoldAmt_Display_HS acf
					INNER JOIN #TmpAgentBal_Exchange_Display_HS mab 
					ON acf.wAgentCodeIn = mab.wAgentCodeIn
					AND mab.wCurrCode = acf.wCurrCode;
					
					--SELECT * FROM #AutoConvertHoldAmt_Display_HS
						
					--其餘貨幣可回M金額
					UPDATE scs SET 
					scs.wAgentCodeIn = bal.wAgentCodeIn,
					scs.wConvertAmt = CASE WHEN scs.wStoreType = 'STORE_C' THEN bal.wConvertAmt_Store ELSE bal.wConvertAmt_Win END ,
					scs.wFxRate = bal.wConvertFxRate
					FROM #sConvertAmtList scs
					INNER JOIN #TmpAgentBal_Exchange_Display_HS bal
					ON scs.wCurrCode = bal.wCurrCode
					AND (bal.wConvertAmt_Win > 0 OR bal.wConvertAmt_Store > 0)

					DELETE FROM #sConvertAmtList WHERE wConvertAmt = 0

					--SELECT * FROM #sConvertAmtList


					IF (SELECT SUM(wConvertAmt) FROM #sConvertAmtList) < (SELECT SUM(wMissingAmt) FROM #AutoConvertHoldAmt_Display_HS)
					BEGIN
						SET @pErrMessage = N'結存不足以回M'
						RAISERROR (@pErrMessage, 16, 1);
					END
					;				

				
					--SELECT 1,* FROM #sConvertAmtList

					--Update Month Rate CurrCode first
					IF @sRateType = 'M' AND @sRtnCurrCode != @sSourceCurrCode
					BEGIN
						SELECT @sMissingAmt = SUM(wRtnM), @sMissingAmt_org = SUM(wRtnM) FROM #AutoConvertHoldAmt_Display_HS

						UPDATE scs SET
						scs.wRealConvertAmt = CASE WHEN scs.wConvertAmt >= @sMissingAmt_org THEN @sMissingAmt_org ELSE scs.wConvertAmt END,
						@sMissingAmt_org = CASE WHEN @sMissingAmt != @sMissingAmt_org THEN @sMissingAmt ELSE @sMissingAmt_org END, 
						@sMissingAmt = CASE WHEN scs.wConvertAmt >= @sMissingAmt THEN 0 ELSE @sMissingAmt - scs.wConvertAmt END						
						FROM #sConvertAmtList scs WHERE scs.wCurrCode = @sSourceCurrCode
					END

					SELECT @sMissingAmt = SUM(wMissingAmt), @sMissingAmt_org = SUM(wMissingAmt) FROM #AutoConvertHoldAmt_Display_HS

					UPDATE scs SET
					scs.wRealConvertAmt = CASE WHEN scs.wConvertAmt >= @sMissingAmt_org THEN @sMissingAmt_org ELSE scs.wConvertAmt END,
					@sMissingAmt_org = CASE WHEN @sMissingAmt != @sMissingAmt_org THEN @sMissingAmt ELSE @sMissingAmt_org END, 
					@sMissingAmt = CASE WHEN scs.wConvertAmt >= @sMissingAmt THEN 0 ELSE @sMissingAmt - scs.wConvertAmt END						
					FROM #sConvertAmtList scs WHERE scs.wCurrCode != @sSourceCurrCode
	
					--SELECT 2,* FROM #sConvertAmtList

					----------------------------------------------																

					--Reorder
					;WITH cteData AS (
						SELECT ROW_NUMBER() OVER (ORDER BY CASE WHEN cal.wCurrCode = @sRtnCurrCode THEN 0 ELSE 1 END, RowNum) AS RN, 
						cal.RowNum 
						FROM #sConvertAmtList cal
					)
					UPDATE cal SET 
					cal.RowNum = RN
					FROM #sConvertAmtList cal
					INNER JOIN cteData cd ON cd.RowNum = cal.RowNum;
										            
					--SELECT * FROM #sConvertAmtList
					SET @sLoopCount = 0
					SELECT @sLoopCount = COUNT(*) FROM #sConvertAmtList WHERE wRealConvertAmt > 0 AND wCurrCode = @sRtnCurrCode AND @sRateType = 'M';
					IF @sLoopCount > 0
					BEGIN 

						INSERT INTO #ResulteChipTran
						(RowID
						,wTranType
						,wAgentCodeIn
						,wCashChip
						,wRemark
						,wAgentCode
						,wCName
						,wCurrCode 
						,wGUID)
						SELECT 
						RowNum + 2500
						,'CR'
						,cal.wAgentCodeIn
						,FLOOR(cal.wRealConvertAmt / cal.wFxRate)
						,CONCAT(@sAgentCode, N' 貨幣轉換 - ',CAST(CONVERT(REAL,FLOOR(cal.wRealConvertAmt / cal.wFxRate)/10000) AS VARCHAR(50)), N'萬 ',cal.wCurrCode ,N' 兌換成 ', CAST(CONVERT(REAL,cal.wRealConvertAmt/10000) AS VARCHAR(50)), N'萬 ', @sRtnCurrCode , N' 匯率為 :', CAST(CONVERT(REAL,cal.wFxRate) AS VARCHAR(50)))
						,ma.wAgentCode
						,ma.wCName
						,cal.wCurrCode
						,''
						FROM #sConvertAmtList cal 
						INNER JOIN dbo.mAgent ma
						ON cal.wAgentCodeIn = ma.wAgentCodeIn
						WHERE wRealConvertAmt > 0
						AND wCurrCode = @sRtnCurrCode
						ORDER BY cal.RowNum

						INSERT INTO #ResulteChipTran
						(RowID
						,wTranType
						,wAgentCodeIn
						,wCashChip
						,wRemark
						,wAgentCode
						,wCName
						,wCurrCode 
						,wGUID)
						SELECT 
						RowNum + 2510
						,'CS'
						,@sAgentCodeIn_ExChangeDiff
						,FLOOR(cal.wRealConvertAmt / cal.wFxRate)
						,CONCAT(@sAgentCode, N' 貨幣轉換 - ',CAST(CONVERT(REAL,FLOOR(cal.wRealConvertAmt / cal.wFxRate)/10000) AS VARCHAR(50)), N'萬 ',cal.wCurrCode ,N' 兌換成 ', CAST(CONVERT(REAL,cal.wRealConvertAmt/10000) AS VARCHAR(50)), N'萬 ', @sRtnCurrCode , N' 匯率為 :', CAST(CONVERT(REAL,cal.wFxRate) AS VARCHAR(50)))
						,ma.wAgentCode
						,ma.wCName
						,cal.wCurrCode
						,''
						FROM #sConvertAmtList cal 
						INNER JOIN dbo.mAgent ma
						ON @sAgentCodeIn_ExChangeDiff = ma.wAgentCodeIn
						WHERE wRealConvertAmt > 0
						AND wCurrCode = @sRtnCurrCode
						ORDER BY cal.RowNum

						INSERT INTO #ResulteChipTran
						(RowID
						,wTranType
						,wAgentCodeIn
						,wCashChip
						,wRemark
						,wAgentCode
						,wCName
						,wCurrCode 
						,wGUID)
						SELECT 
						RowNum + 2520
						,'CR'
						,@sAgentCodeIn_ExChangeDiff
						,wRealConvertAmt
						,CONCAT(@sAgentCode, N' 貨幣轉換 - ',CAST(CONVERT(REAL,FLOOR(cal.wRealConvertAmt / cal.wFxRate)/10000) AS VARCHAR(50)), N'萬 ',cal.wCurrCode ,N' 兌換成 ', CAST(CONVERT(REAL,cal.wRealConvertAmt/10000) AS VARCHAR(50)), N'萬 ', @sRtnCurrCode , N' 匯率為 :', CAST(CONVERT(REAL,cal.wFxRate) AS VARCHAR(50)))
						,ma.wAgentCode
						,ma.wCName
						,@sRtnCurrCode
						,''
						FROM #sConvertAmtList cal 
						INNER JOIN dbo.mAgent ma
						ON @sAgentCodeIn_ExChangeDiff = ma.wAgentCodeIn
						WHERE wRealConvertAmt > 0
						AND wCurrCode = @sRtnCurrCode
						ORDER BY cal.RowNum

						INSERT INTO #ResulteChipTran
						(RowID
						,wTranType
						,wAgentCodeIn
						,wCashChip
						,wRemark
						,wAgentCode
						,wCName
						,wCurrCode 
						,wGUID)
						SELECT 
						RowNum + 2530
						,'CS'
						,cal.wAgentCodeIn
						,wRealConvertAmt
						,CONCAT(@sAgentCode, N' 貨幣轉換 - ',CAST(CONVERT(REAL,FLOOR(cal.wRealConvertAmt / cal.wFxRate)/10000) AS VARCHAR(50)), N'萬 ',cal.wCurrCode ,N' 兌換成 ', CAST(CONVERT(REAL,cal.wRealConvertAmt/10000) AS VARCHAR(50)), N'萬 ', @sRtnCurrCode , N' 匯率為 :', CAST(CONVERT(REAL,cal.wFxRate) AS VARCHAR(50)))
						,ma.wAgentCode
						,ma.wCName
						,@sRtnCurrCode
						,''
						FROM #sConvertAmtList cal 
						INNER JOIN dbo.mAgent ma
						ON cal.wAgentCodeIn = ma.wAgentCodeIn
						WHERE wRealConvertAmt > 0
						AND wCurrCode = @sRtnCurrCode
						ORDER BY cal.RowNum
					END

					SET @sLoopCount = 0
					SELECT @sLoopCount = COUNT(*) FROM #sConvertAmtList WHERE wRealConvertAmt > 0 AND wCurrCode != @sRtnCurrCode;
					IF @sLoopCount > 0
					BEGIN 

						INSERT INTO #ResulteChipTran
						(RowID
						,wTranType
						,wAgentCodeIn
						,wCashChip
						,wRemark
						,wAgentCode
						,wCName
						,wCurrCode 
						,wGUID)
						SELECT 
						RowNum + 2600
						,'CR'
						,cal.wAgentCodeIn
						,FLOOR(cal.wRealConvertAmt / cal.wFxRate)
						,CONCAT(@sAgentCode, N' 貨幣轉換 - ',CAST(CONVERT(REAL,FLOOR(cal.wRealConvertAmt / cal.wFxRate)/10000) AS VARCHAR(50)), N'萬 ',cal.wCurrCode ,N' 兌換成 ', CAST(CONVERT(REAL,cal.wRealConvertAmt/10000) AS VARCHAR(50)), N'萬 ', @sRtnCurrCode , N' 匯率為 :', CAST(CONVERT(REAL,cal.wFxRate) AS VARCHAR(50)))
						,ma.wAgentCode
						,ma.wCName
						,cal.wCurrCode
						,''
						FROM #sConvertAmtList cal 
						INNER JOIN dbo.mAgent ma
						ON cal.wAgentCodeIn = ma.wAgentCodeIn
						WHERE wRealConvertAmt > 0
						AND wCurrCode != @sRtnCurrCode
						ORDER BY cal.RowNum

						INSERT INTO #ResulteChipTran
						(RowID
						,wTranType
						,wAgentCodeIn
						,wCashChip
						,wRemark
						,wAgentCode
						,wCName
						,wCurrCode 
						,wGUID)
						SELECT 
						RowNum + 2650
						,'CS'
						,cal.wAgentCodeIn
						,wRealConvertAmt
						,CONCAT(@sAgentCode, N' 貨幣轉換 - ',CAST(CONVERT(REAL,FLOOR(cal.wRealConvertAmt / cal.wFxRate)/10000) AS VARCHAR(50)), N'萬 ',cal.wCurrCode ,N' 兌換成 ', CAST(CONVERT(REAL,cal.wRealConvertAmt/10000) AS VARCHAR(50)), N'萬 ', @sRtnCurrCode , N' 匯率為 :', CAST(CONVERT(REAL,cal.wFxRate) AS VARCHAR(50)))
						,ma.wAgentCode
						,ma.wCName
						,@sRtnCurrCode
						,''
						FROM #sConvertAmtList cal 
						INNER JOIN dbo.mAgent ma
						ON cal.wAgentCodeIn = ma.wAgentCodeIn
						WHERE wRealConvertAmt > 0
						AND wCurrCode != @sRtnCurrCode
						ORDER BY cal.RowNum
					END

					-------------------------------------------------------------------------------------------------------------------------
				END

				SET @sRtnM = @sRtnM + ISNULL(@pTelebetRtnAmt,0)

				--Check More than one (加彩)
				INSERT INTO #TmpIOULst
				(RowID,wRefNo,wAmount,wMaxIOUHoldAmt)
				SELECT 
				RowID,wRefNo,
				CASE WHEN wAmount - wMaxIOUHoldAmt - wTotSetAmt > 0 THEN wAmount - wMaxIOUHoldAmt - wTotSetAmt ELSE 0 END,
				CASE WHEN wAmount - wTotSetAmt > wMaxIOUHoldAmt THEN wMaxIOUHoldAmt ELSE wAmount - wTotSetAmt END AS wMaxIOUHoldAmt
				FROM #sIOUTran_refno WHERE wBPlayRefNo = @sRefNo 
				AND isnull(wIsVoid,'N') = 'N'
				AND wStatus = 'O'
				AND wTranType in ('CIO','IO','SO','PO')	

				--Correct Rtn Amt
				UPDATE #TmpIOULst SET 
				@sIOUCount = @sIOUCount + wAmount,
				wRtnAmt = CASE WHEN @sRtnM > @sIOUCount THEN wAmount ELSE @sRtnM - (@sIOUCount - wAmount) END
				
				--Correct Rtn MaxHold Amt
				UPDATE #TmpIOULst SET 
				@sIOUCount = @sIOUCount + wMaxIOUHoldAmt,
				wRtnAmt = wRtnAmt + CASE WHEN @sRtnM > @sIOUCount THEN wMaxIOUHoldAmt ELSE CASE WHEN @sRtnM - (@sIOUCount - wMaxIOUHoldAmt) > 0 THEN @sRtnM - (@sIOUCount - wMaxIOUHoldAmt) ELSE 0 END END
						
				--Update NewID
				UPDATE #TmpIOULst SET
				wNewRowID = @sLoopStart - 1 ,
				@sLoopStart = @sLoopStart + 1
				--WHERE wRtnAmt > 0

				INSERT INTO #ResulteChipTran
				(RowID
				,wTranType
				,wAgentCodeIn
				,wCashChip
				,wRemark
				,wAgentCode
				,wCName
				,wCurrCode 
				,wGUID)
				SELECT 
				wNewRowID + 3000
				,'CR'
				,@sAgentCodeIn
				,CASE WHEN @sCapitalCurrCode <> @sSettleCurrCode THEN wRtnAmt * @sCapitalFxRate / @sCapitalFxRateDiv ELSE wRtnAmt END 
				--,CASE WHEN @sIsSecretPlay = 'Y' THEN '' ELSE N'B數單 ' + @sRefNo + ' - ' END + @sAgentCode + N' 回M單 ' + tmp.wRefNo + ' ' + CAST(CONVERT(real,wRtnAmt/10000) AS VARCHAR(50)) + N'萬, 餘 ' + CAST(CONVERT(real,(tmp.wAmount + tmp.wMaxIOUHoldAmt - wRtnAmt)/10000) AS VARCHAR(50)) + N'萬'
				,@sAgentCode + N' 回M單 ' + tmp.wRefNo + ' ' + CAST(CONVERT(real,wRtnAmt/10000) AS VARCHAR(50)) + N'萬, 餘 ' + CAST(CONVERT(real,(tmp.wAmount + tmp.wMaxIOUHoldAmt - wRtnAmt)/10000) AS VARCHAR(50)) + N'萬'
				,@sAgentCode
				,@sAgentCName
				,CASE WHEN @sCapitalCurrCode <> @sSettleCurrCode THEN @sSettleCurrCode ELSE wCurrCode END
				,''
				FROM eIOUTran iou
					INNER JOIN #TmpIOULst tmp ON iou.RowID = tmp.RowID				
				WHERE wRtnAmt > 0;
				
				--上線的佔成交收先用作凍結同場M單
				IF (SELECT SUM(ISNULL(wAmount, 0) + ISNULL(wMaxIOUHoldAmt, 0) - ISNULL(wRtnAmt, 0)) FROM #TmpIOULst) > 0 AND (SELECT SUM(ISNULL(wTranAmt, 0)) FROM #TmpSettleData WHERE wTranAgentCodeIn = @sAgentCodeInAgentParticipant AND wType = 'CAPITAL') > 0
				BEGIN
					SET @sIsParticipantHoldMarker = 'Y'					

					--上線 上下數
					SELECT	@sTranAmt = SUM(tmp.wTranAmt)
                    FROM #TmpSettleData tmp
					WHERE tmp.wTranAgentCodeIn = @sAgentCodeInAgentParticipant
					AND tmp.wType = 'CAPITAL';

					WITH cteDataSource AS (
						SELECT tmp.wNewRowID,
						iou.wTranType,
						iou.wIOUType,
						iou.wCurrCode,
						tmp.wRefNo,
						tmp.RowID,
						CASE WHEN (@sTranAmt > SUM(ISNULL(tmp.wAmount, 0) + ISNULL(tmp.wMaxIOUHoldAmt, 0) - CASE WHEN ISNULL(wRtnAmt, 0) > 0 THEN ISNULL(wRtnAmt, 0) ELSE 0 END ) OVER (ORDER BY tmp.RowID)) 
							THEN (ISNULL(tmp.wAmount, 0) + ISNULL(tmp.wMaxIOUHoldAmt, 0) - CASE WHEN ISNULL(wRtnAmt, 0) > 0 THEN ISNULL(wRtnAmt, 0) ELSE 0 END) 
							WHEN (@sTranAmt > (SUM(ISNULL(tmp.wAmount, 0) + ISNULL(tmp.wMaxIOUHoldAmt, 0) - CASE WHEN ISNULL(wRtnAmt, 0) > 0 THEN ISNULL(wRtnAmt, 0) ELSE 0 END) OVER (ORDER BY tmp.RowID) - (ISNULL(tmp.wAmount, 0) + ISNULL(tmp.wMaxIOUHoldAmt, 0) - CASE WHEN ISNULL(wRtnAmt, 0) > 0 THEN ISNULL(wRtnAmt, 0) ELSE 0 END))) 
							THEN @sTranAmt - (SUM(ISNULL(tmp.wAmount, 0) + ISNULL(tmp.wMaxIOUHoldAmt, 0) - CASE WHEN ISNULL(wRtnAmt, 0) > 0 THEN ISNULL(wRtnAmt, 0) ELSE 0 END) OVER (ORDER BY tmp.RowID) - (ISNULL(tmp.wAmount, 0) + ISNULL(tmp.wMaxIOUHoldAmt, 0) - CASE WHEN ISNULL(wRtnAmt, 0) > 0 THEN ISNULL(wRtnAmt, 0) ELSE 0 END)) 
						ELSE 0 END AS wCashChip, --不停按借貸單扣數
						N'[貸款單號 ' + CASE iou.wTranType WHEN 'SO' THEN 'M' WHEN 'IO' THEN 'U' WHEN 'CIO' THEN N'公司U' WHEN 'PO' THEN 'Poker Marker' ELSE '' END + '#' + tmp.wRefNo + N' 金額(萬) ' +
						CONVERT(NVARCHAR(20),CONVERT(REAL,
						CASE WHEN (@sTranAmt > SUM(ISNULL(tmp.wAmount, 0) + ISNULL(tmp.wMaxIOUHoldAmt, 0) - CASE WHEN ISNULL(wRtnAmt, 0) > 0 THEN ISNULL(wRtnAmt, 0) ELSE 0 END) OVER (ORDER BY tmp.RowID)) 
							THEN (ISNULL(tmp.wAmount, 0) + ISNULL(tmp.wMaxIOUHoldAmt, 0) - CASE WHEN ISNULL(wRtnAmt, 0) > 0 THEN ISNULL(wRtnAmt, 0) ELSE 0 END) 
							WHEN (@sTranAmt > (SUM(ISNULL(tmp.wAmount, 0) + ISNULL(tmp.wMaxIOUHoldAmt, 0) - CASE WHEN ISNULL(wRtnAmt, 0) > 0 THEN ISNULL(wRtnAmt, 0) ELSE 0 END) OVER (ORDER BY tmp.RowID) - (ISNULL(tmp.wAmount, 0) + ISNULL(tmp.wMaxIOUHoldAmt, 0) - CASE WHEN ISNULL(wRtnAmt, 0) > 0 THEN ISNULL(wRtnAmt, 0) ELSE 0 END))) 
							THEN @sTranAmt - (SUM(ISNULL(tmp.wAmount, 0) + ISNULL(tmp.wMaxIOUHoldAmt, 0) - CASE WHEN ISNULL(wRtnAmt, 0) > 0 THEN ISNULL(wRtnAmt, 0) ELSE 0 END) OVER (ORDER BY tmp.RowID) - (ISNULL(tmp.wAmount, 0) + ISNULL(tmp.wMaxIOUHoldAmt, 0) - CASE WHEN ISNULL(wRtnAmt, 0) > 0 THEN ISNULL(wRtnAmt, 0) ELSE 0 END)) 
						ELSE 0 END / 10000),128) + ' ' + iou.wCurrCode + ']' AS wRemark
						FROM eIOUTran iou
							INNER JOIN #TmpIOULst tmp ON iou.RowID = tmp.RowID
						WHERE (ISNULL(tmp.wAmount, 0) + ISNULL(tmp.wMaxIOUHoldAmt, 0) - CASE WHEN ISNULL(wRtnAmt, 0) > 0 THEN ISNULL(wRtnAmt, 0) ELSE 0 END) > 0
					), cteData AS (
						SELECT * FROM cteDataSource WHERE cteDataSource.wCashChip > 0
					)

					INSERT INTO #ResulteChipTran
						(RowID
						,wTranType
						,wAgentCodeIn
						,wCashChip
						,wRemark
						,wAgentCode
						,wCName
						,wCurrCode
						,wGUID)
					SELECT cd.wNewRowID + 3500,
					'CR',
					@sAgentCodeInAgentParticipant,
					cd.wCashChip,
					N'[提取 ' + ma.wAgentCode_Display + N' 金額(萬) ' + CONVERT(NVARCHAR(20),CONVERT(REAL,@sTranAmt / 10000),128) + ' ' + cd.wCurrCode + N'][新增凍結借貸卡 金額(萬) ' + CONVERT(NVARCHAR(20),CONVERT(REAL,@sTranAmt / 10000),128) + ' ' + cd.wCurrCode + ']' + STUFF((SELECT CHAR(13)+CHAR(10) + cdx.wRemark FROM cteData cdx FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, ''),
					ma.wAgentCode,
					ma.wCName,
					cd.wCurrCode,
					''
                    FROM cteData cd
					INNER JOIN dbo.mAgent ma ON 1 = 1 AND ma.wAgentCodeIn = @sAgentCodeInAgentParticipant

					--UNION ALL

					--SELECT cd.wNewRowID + 3600,
					--'CS',
					--@sAgentCodeInAgentParticipant,
					--cd.wCashChip,
					--N'[提取 ' + ma.wAgentCode_Display + N' 金額(萬) ' + CONVERT(NVARCHAR(20),CONVERT(REAL,@sTranAmt / 10000),128) + ' ' + cd.wCurrCode + N'][新增凍結借貸卡 金額(萬) ' + CONVERT(NVARCHAR(20),CONVERT(REAL,@sTranAmt / 10000),128) + ' ' + cd.wCurrCode + ']' + STUFF((SELECT CHAR(13)+CHAR(10) + cdx.wRemark FROM cteData cdx FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, ''),
					--ma.wAgentCode,
					--ma.wCName,
					--cd.wCurrCode,
					--''
     --               FROM cteData cd
					--INNER JOIN dbo.mAgent ma ON 1 = 1 AND ma.wAgentCodeIn = @sAgentCodeInAgentParticipant;
										
				END;				              
			END

			--匯差----------------------------------------------------------------------------------------------------------------------------------------------------------------
			
			--Agent 
			SET @sExChangeDiffAmt = isnull(@sStoreLocal,0) - 
			CASE WHEN @sCapitalCurrCode <> @sSettleCurrCode THEN ISNULL(@sIOUCount,0) * @sCapitalFxRate / @sCapitalFxRateDiv ELSE ISNULL(@sIOUCount,0) END - 
			(SELECT isnull(SUM(wTranAmt),0) FROM #TmpSettleData WHERE wType IN ('CAPITAL','COMMISSION') AND wRecAgentCodeIn = @sAgentCodeIn)
			

			-- 客下+回M有額數---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
			IF	(@sIsStoreLocal = 'N' AND @sExChangeDiffAmt < 0 AND ISNULL(@sIOUCount,0) > @sRtnM)
			BEGIN 
				SET @sExChangeDiffAmt = (ISNULL(@sStoreLocal,0) - (SELECT isnull(SUM(wTranAmt),0) FROM #TmpSettleData WHERE wType = 'CAPITAL' AND wRecAgentCodeIn = @sAgentCodeIn)) - @sRtnM
			END
			
			-- 匯差---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
			-- tick 存本地 & 有存回金額
			IF (@pSettleRealWinLoss > 0 AND @sStoreLocal > 0 AND @sExChangeDiff != 0 AND @sIsStoreLocal = 'Y')
			BEGIN	
		
				INSERT INTO #ResulteChipTran
				(RowID
				,wTranType
				,wAgentCodeIn
				,wCashChip
				,wRemark
				,wAgentCode
				,wCName
				,wCurrCode
				,wGUID)
				SELECT 
				@sLoopStart + 4000
				,CASE WHEN @sExChangeDiff > 0 THEN 'CS' ELSE 'CR' END
				,@sAgentCodeIn
				,@sExChangeDiffAmt * abs(@sExChangeDiff) 
				,N'B數單 ' + @sRefNo + N' - 匯差 ' + @sAgentCode + CASE WHEN @sExChangeDiff > 0 THEN N' 存入 ' ELSE N' 轉出 ' END + CAST(CONVERT(real,(@sExChangeDiffAmt * abs(@sExChangeDiff) )/10000) AS VARCHAR(50)) 
				+ N'萬 匯差率 ' + CAST(CONVERT(real,@sExChangeDiff) AS VARCHAR(50)) + N' 本地存款 ' + CAST(CONVERT(real,@sExChangeDiffAmt/10000) AS VARCHAR(50)) + N'萬'
				,@sAgentCode
				,@sAgentCName
				,@sSettleCurrCode
				,''
				SET @sLoopStart = @sLoopStart + 1

				INSERT INTO #ResulteChipTran
				(RowID
				,wTranType
				,wAgentCodeIn
				,wCashChip
				,wRemark
				,wAgentCode
				,wCName
				,wCurrCode
				,wGUID)
				SELECT 
				@sLoopStart + 5000
				,CASE WHEN @sExChangeDiff < 0 THEN 'CS' ELSE 'CR' END
				,@sAgentCodeIn_ExChangeDiff
				,@sExChangeDiffAmt * abs(@sExChangeDiff) 
				,N'B數單 ' + @sRefNo + N' - 匯差 海匯1 ' + CASE WHEN @sExChangeDiff < 0 THEN N' 存入 ' ELSE N' 轉出 ' END + CAST(CONVERT(real,(@sExChangeDiffAmt * abs(@sExChangeDiff) ) /10000) AS VARCHAR(50)) 
				+ N'萬 匯差率' + CAST(CONVERT(real,@sExChangeDiff) AS VARCHAR(50)) + N' 本地存款 ' + CAST(CONVERT(real,@sExChangeDiffAmt/10000) AS VARCHAR(50)) + N'萬'
				,N'海匯1'
				,N'海匯1'
				,@sSettleCurrCode
				,''
				SET @sLoopStart = @sLoopStart + 1
			
			END

			--韓國 存澳門 -------------------------------------------------------------------------------------------------------------------
			IF (@sGameSite in ('35','42'))
			BEGIN
				--AGENT 存回/上下數 存澳門------------------------------------------------------------------------------------------------------------------------------
				-- 無 tick 存本地 & 韓國先會做, 存落中央賬房
				IF (@sIsStoreLocal = 'N' and @sExChangeDiffAmt > 0 )
				BEGIN

					----------------------------------扣當地---------------------------------------------
					INSERT INTO #ResulteChipTran
					(RowID
					,wTranType
					,wAgentCodeIn
					,wCashChip
					,wRemark
					,wAgentCode
					,wCName
					,wCurrCode
					,wGUID)
					SELECT 
					@sLoopStart + 6000
					,'CR'
					,@sAgentCodeIn
					,@sExChangeDiffAmt
					,N'B數單 ' + @sRefNo + N' - 存澳門 ' + @sAgentCode + N' 轉出 ' + CAST(CONVERT(real,@sExChangeDiffAmt / 10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
					,@sAgentCode
					,@sAgentCName
					,@sSettleCurrCode
					,''
					SET @sLoopStart = @sLoopStart + 1


					INSERT INTO #ResulteChipTran
					(RowID
					,wTranType
					,wAgentCodeIn
					,wCashChip
					,wRemark
					,wAgentCode
					,wCName
					,wCurrCode
					,wGUID)
					SELECT 
					@sLoopStart + 6100
					,'CS'
					,CASE WHEN @sRateType = 'D' THEN @sAgentCodeIn10_KoreaExChange ELSE @sAgentCodeIn11_KoreaExChange END 
					,@sExChangeDiffAmt
					,N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 存澳門 ' + CASE WHEN @sRateType = 'D' THEN N'韓國10' ELSE N'韓國11' END + N' 存入 ' + CAST(CONVERT(real,@sExChangeDiffAmt /10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
					,CASE WHEN @sRateType = 'D' THEN N'韓國10' ELSE N'韓國11' END 
					,CASE WHEN @sRateType = 'D' THEN N'韓國10' ELSE N'韓國11' END 
					,@sSettleCurrCode
					,''

					SET @sLoopStart = @sLoopStart + 1

					----------------------------------存澳門---------------------------------------------
				
					INSERT INTO #ResulteChipTran
					(RowID
					,wTranType
					,wAgentCodeIn
					,wCashChip
					,wRemark
					,wAgentCode
					,wCName
					,wCurrCode
					,wGUID)
					SELECT 
					@sLoopStart + 6200
					,'CR'
					,CASE WHEN @sRateType = 'D' THEN @sAgentCodeIn10_KoreaExChange ELSE @sAgentCodeIn11_KoreaExChange END 
					,@sExChangeDiffAmt * (SELECT CASE WHEN @sRateType = 'D' THEN wFxRate ELSE @sSourceFxRate END FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = @sExchangeCurrCode)
					,N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 存澳門 ' + CASE WHEN @sRateType = 'D' THEN N'韓國10' ELSE N'韓國11' END 
					+ N' 轉出 ' + CAST(CONVERT(real,(@sExChangeDiffAmt * (SELECT CASE WHEN @sRateType = 'D' THEN wFxRate ELSE @sSourceFxRate END FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = @sExchangeCurrCode)) /10000) AS VARCHAR(50)) + N'萬 ' 
					+ @sExchangeCurrCode 

					,CASE WHEN @sRateType = 'D' THEN N'韓國10' ELSE N'韓國11' END 
					,CASE WHEN @sRateType = 'D' THEN N'韓國10' ELSE N'韓國11' END 
					,@sExchangeCurrCode
					,''
					SET @sLoopStart = @sLoopStart + 1

					INSERT INTO #ResulteChipTran
					(RowID
					,wTranType
					,wAgentCodeIn
					,wCashChip
					,wRemark
					,wAgentCode
					,wCName
					,wCurrCode
					,wGUID)
					SELECT 
					@sLoopStart + 6300
					,'CS'
					,@sAgentCodeIn
					,@sExChangeDiffAmt * (SELECT CASE WHEN @sRateType = 'D' THEN wFxRate ELSE @sSourceFxRate END FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = @sExchangeCurrCode)
					,N'B數單 ' + @sRefNo + N' - 存澳門 ' + @sAgentCode + N' 存入 ' 
					+ CAST(CONVERT(real,(@sExChangeDiffAmt * (SELECT CASE WHEN @sRateType = 'D' THEN wFxRate ELSE @sSourceFxRate END FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = @sExchangeCurrCode)) /10000) AS VARCHAR(50)) + N'萬 ' + @sExchangeCurrCode 
					,@sAgentCode
					,@sAgentCName
					,@sExchangeCurrCode
					,''

					SET @sLoopStart = @sLoopStart + 1
			
				END

				--股東偷食月匯..上下數/佣金要 存澳門 -- 無凍結
				IF (@sRateType = 'M' AND @sMthRateSecretPlayTranferBackAmt > 0 AND @sIsParticipantHoldMarker ='N')
				BEGIN

					----------------------------------扣當地---------------------------------------------
					INSERT INTO #ResulteChipTran
					(RowID
					,wTranType
					,wAgentCodeIn
					,wCashChip
					,wRemark
					,wAgentCode
					,wCName
					,wCurrCode
					,wGUID)
					SELECT 
					@sLoopStart + 7000
					,'CR'
					,@sAgentCodeInAgentParticipant
					,@sMthRateSecretPlayTranferBackAmt
					,N'B數單 ' + @sRefNo + N' - 月匯處理 ' + ma.wAgentCode + N' 轉出 ' + CAST(CONVERT(real,@sMthRateSecretPlayTranferBackAmt / 10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
					,ma.wAgentCode
					,ma.wCName
					,@sSettleCurrCode
					,''
					FROM dbo.mAgent ma WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant

					SET @sLoopStart = @sLoopStart + 1

					INSERT INTO #ResulteChipTran
					(RowID
					,wTranType
					,wAgentCodeIn
					,wCashChip
					,wRemark
					,wAgentCode
					,wCName
					,wCurrCode
					,wGUID)
					SELECT 
					@sLoopStart + 7100
					,'CS'
					,@sAgentCodeIn11_KoreaExChange
					,@sMthRateSecretPlayTranferBackAmt
					,N'B數單 ' + @sRefNo + ' - ' + ma.wAgentCode + N' 月匯處理 ' + N'韓國11' 
					+ N' 存入 ' + CAST(CONVERT(real,@sMthRateSecretPlayTranferBackAmt /10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
					,N'韓國11' 
					,N'韓國11' 
					,@sSettleCurrCode
					,''
					FROM dbo.mAgent ma WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant

					SET @sLoopStart = @sLoopStart + 1

					----------------------------------存澳門---------------------------------------------
				
					INSERT INTO #ResulteChipTran
					(RowID
					,wTranType
					,wAgentCodeIn
					,wCashChip
					,wRemark
					,wAgentCode
					,wCName
					,wCurrCode
					,wGUID)
					SELECT 
					@sLoopStart + 7200
					,'CR'
					,CASE WHEN @sExchangeCurrCode = 'CNY' THEN @sAgentCodeIn10_KoreaExChange ELSE @sAgentCodeIn11_KoreaExChange END 
					,@sMthRateSecretPlayTranferBackAmt * @sSourceFxRate
					,N'B數單 ' + @sRefNo + ' - ' + ma.wAgentCode + N' 月匯處理 ' + N'韓國11'  
					+ N' 轉出 ' + CAST(CONVERT(real,(@sMthRateSecretPlayTranferBackAmt * @sSourceFxRate) /10000) AS VARCHAR(50)) + N'萬 ' 
					+ @sExchangeCurrCode 

					,N'韓國11'
					,N'韓國11' 
					,@sExchangeCurrCode
					,''
					FROM dbo.mAgent ma WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant

					SET @sLoopStart = @sLoopStart + 1

					INSERT INTO #ResulteChipTran
					(RowID
					,wTranType
					,wAgentCodeIn
					,wCashChip
					,wRemark
					,wAgentCode
					,wCName
					,wCurrCode
					,wGUID)
					SELECT 
					@sLoopStart + 7300
					,'CS'
					,@sAgentCodeInAgentParticipant
					,@sMthRateSecretPlayTranferBackAmt * @sSourceFxRate
					,N'B數單 ' + @sRefNo + N' - 月匯處理 ' + ma.wAgentCode + N' 存入 ' 
					+ CAST(CONVERT(real,(@sMthRateSecretPlayTranferBackAmt * @sSourceFxRate) /10000) AS VARCHAR(50)) + N'萬 ' + @sExchangeCurrCode 
					,ma.wAgentCode
					,ma.wCName
					,@sExchangeCurrCode
					,''
					FROM dbo.mAgent ma WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant

					SET @sLoopStart = @sLoopStart + 1
									
				END
			END

			--澳洲 存澳門 -------------------------------------------------------------------------------------------------------------------
			IF (@sGameSite IN ('31','53'))
			BEGIN
				--AGENT 存回/上下數 存澳門------------------------------------------------------------------------------------------------------------------------------
				-- 無 tick 存本地 & 澳洲先會做, 存落中央賬房				
				IF (@sIsStoreLocal = 'N' and @sExChangeDiffAmt > 0)
				BEGIN

					----------------------------------扣當地---------------------------------------------
					INSERT INTO #ResulteChipTran
					(RowID
					,wTranType
					,wAgentCodeIn
					,wCashChip
					,wRemark
					,wAgentCode
					,wCName
					,wCurrCode
					,wGUID)
					SELECT 
					@sLoopStart + 6000
					,'CR'
					,@sAgentCodeIn
					,@sExChangeDiffAmt
					,N'B數單 ' + @sRefNo + N' - 存澳門 ' + @sAgentCode + N' 轉出 ' + CAST(CONVERT(real,@sExChangeDiffAmt / 10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
					,@sAgentCode
					,@sAgentCName
					,@sSettleCurrCode
					,''
					SET @sLoopStart = @sLoopStart + 1

				
					INSERT INTO #ResulteChipTran
					(RowID
					,wTranType
					,wAgentCodeIn
					,wCashChip
					,wRemark
					,wAgentCode
					,wCName
					,wCurrCode
					,wGUID)
					SELECT 
					@sLoopStart + 6100
					,'CS'
					,CASE WHEN @sRateType = 'M' THEN @sAgentCodeIn1_AustraliaExChange WHEN @sSettleCurrCode = 'HKD' OR @sExchangeCurrCode = 'HKD' THEN @sAgentCodeIn2_AustraliaExChange ELSE @sAgentCodeIn3_AustraliaExChange END 
					,@sExChangeDiffAmt
					,N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 存澳門 ' 
					+ CASE WHEN @sRateType = 'M' THEN N'墨1' WHEN @sSettleCurrCode = 'HKD' OR @sExchangeCurrCode = 'HKD' THEN N'墨2' ELSE N'墨3' END
					+N' 存入 ' + CAST(CONVERT(real,@sExChangeDiffAmt /10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
					,CASE WHEN @sRateType = 'M' THEN N'墨1' WHEN @sSettleCurrCode = 'HKD' OR @sExchangeCurrCode = 'HKD' THEN N'墨2' ELSE N'墨3' END
					,CASE WHEN @sRateType = 'M' THEN N'墨1' WHEN @sSettleCurrCode = 'HKD' OR @sExchangeCurrCode = 'HKD' THEN N'墨2' ELSE N'墨3' END
					,@sSettleCurrCode
					,''

					SET @sLoopStart = @sLoopStart + 1
					----------------------------------存澳門---------------------------------------------

					INSERT INTO #ResulteChipTran
					(RowID
					,wTranType
					,wAgentCodeIn
					,wCashChip
					,wRemark
					,wAgentCode
					,wCName
					,wCurrCode
					,wGUID)
					SELECT 
					@sLoopStart + 6200
					,'CR'
					,CASE WHEN @sRateType = 'M' THEN @sAgentCodeIn1_AustraliaExChange WHEN @sSettleCurrCode = 'HKD' OR @sExchangeCurrCode = 'HKD' THEN @sAgentCodeIn2_AustraliaExChange ELSE @sAgentCodeIn3_AustraliaExChange END 
					,@sExChangeDiffAmt * (SELECT CASE WHEN @sRateType = 'D' THEN wFxRate ELSE @sSourceFxRate END FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = @sExchangeCurrCode)
					,N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 存澳門 ' 
					+ CASE WHEN @sRateType = 'M' THEN N'墨1' WHEN @sSettleCurrCode = 'HKD' OR @sExchangeCurrCode = 'HKD' THEN N'墨2' ELSE N'墨3' END
					+N' 轉出 ' + CAST(CONVERT(real,(@sExChangeDiffAmt * (SELECT CASE WHEN @sRateType = 'D' THEN wFxRate ELSE @sSourceFxRate END FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = @sExchangeCurrCode)) /10000) AS VARCHAR(50)) + N'萬 ' + @sExchangeCurrCode 
					,CASE WHEN @sRateType = 'M' THEN N'墨1' WHEN @sSettleCurrCode = 'HKD' OR @sExchangeCurrCode = 'HKD' THEN N'墨2' ELSE N'墨3' END
					,CASE WHEN @sRateType = 'M' THEN N'墨1' WHEN @sSettleCurrCode = 'HKD' OR @sExchangeCurrCode = 'HKD' THEN N'墨2' ELSE N'墨3' END
					,@sExchangeCurrCode
					,''
					SET @sLoopStart = @sLoopStart + 1

					INSERT INTO #ResulteChipTran
					(RowID
					,wTranType
					,wAgentCodeIn
					,wCashChip
					,wRemark
					,wAgentCode
					,wCName
					,wCurrCode
					,wGUID)
					SELECT 
					@sLoopStart + 6300
					,'CS'
					,@sAgentCodeIn
					,@sExChangeDiffAmt * (SELECT CASE WHEN @sRateType = 'D' THEN wFxRate ELSE @sSourceFxRate END FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = @sExchangeCurrCode)
					,N'B數單 ' + @sRefNo + N' - 存澳門 ' + @sAgentCode + N' 存入 ' + CAST(CONVERT(real,(@sExChangeDiffAmt * (SELECT CASE WHEN @sRateType = 'D' THEN wFxRate ELSE @sSourceFxRate END FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = @sExchangeCurrCode)) /10000) AS VARCHAR(50)) + N'萬 ' + @sExchangeCurrCode 
					,@sAgentCode
					,@sAgentCName
					,@sExchangeCurrCode
					,''

					SET @sLoopStart = @sLoopStart + 1
			
				END

				--股東偷食月匯..上下數/佣金要 存澳門 -- 無凍結
				IF (@sRateType = 'M' AND @sMthRateSecretPlayTranferBackAmt > 0 AND @sIsParticipantHoldMarker ='N')
				BEGIN

					----------------------------------扣當地---------------------------------------------
					INSERT INTO #ResulteChipTran
					(RowID
					,wTranType
					,wAgentCodeIn
					,wCashChip
					,wRemark
					,wAgentCode
					,wCName
					,wCurrCode
					,wGUID)
					SELECT 
					@sLoopStart + 7000
					,'CR'
					,@sAgentCodeInAgentParticipant
					,@sMthRateSecretPlayTranferBackAmt
					,N'B數單 ' + @sRefNo + N' - 月匯處理 ' + ma.wAgentCode + N' 轉出 ' + CAST(CONVERT(real,@sMthRateSecretPlayTranferBackAmt / 10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
					,ma.wAgentCode
					,ma.wCName
					,@sSettleCurrCode
					,''
					FROM dbo.mAgent ma WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant

					SET @sLoopStart = @sLoopStart + 1

					INSERT INTO #ResulteChipTran
					(RowID
					,wTranType
					,wAgentCodeIn
					,wCashChip
					,wRemark
					,wAgentCode
					,wCName
					,wCurrCode
					,wGUID)
					SELECT 
					@sLoopStart + 7100
					,'CS'
					,@sAgentCodeIn1_AustraliaExChange
					,@sMthRateSecretPlayTranferBackAmt
					,N'B數單 ' + @sRefNo + ' - ' + ma.wAgentCode + N' 月匯處理 墨1 '
					+ N' 存入 ' + CAST(CONVERT(real,@sMthRateSecretPlayTranferBackAmt /10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
					, N'墨1' 
					, N'墨1' 
					,@sSettleCurrCode
					,''
					FROM dbo.mAgent ma WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant

					SET @sLoopStart = @sLoopStart + 1

					----------------------------------存澳門---------------------------------------------
				
					INSERT INTO #ResulteChipTran
					(RowID
					,wTranType
					,wAgentCodeIn
					,wCashChip
					,wRemark
					,wAgentCode
					,wCName
					,wCurrCode
					,wGUID)
					SELECT 
					@sLoopStart + 7200
					,'CR'
					,@sAgentCodeIn1_AustraliaExChange
					,@sMthRateSecretPlayTranferBackAmt * @sSourceFxRate
					,N'B數單 ' + @sRefNo + ' - ' + ma.wAgentCode + N' 月匯處理 墨1' 
					+ N' 轉出 ' + CAST(CONVERT(real,(@sMthRateSecretPlayTranferBackAmt * @sSourceFxRate) /10000) AS VARCHAR(50)) + N'萬 ' 
					+ @sExchangeCurrCode 

					, N'墨1'
					, N'墨1'
					,@sExchangeCurrCode
					,''
					FROM dbo.mAgent ma WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant

					SET @sLoopStart = @sLoopStart + 1

					INSERT INTO #ResulteChipTran
					(RowID
					,wTranType
					,wAgentCodeIn
					,wCashChip
					,wRemark
					,wAgentCode
					,wCName
					,wCurrCode
					,wGUID)
					SELECT 
					@sLoopStart + 7300
					,'CS'
					,@sAgentCodeInAgentParticipant
					,@sMthRateSecretPlayTranferBackAmt * @sSourceFxRate
					,N'B數單 ' + @sRefNo + N' - 月匯處理 ' + ma.wAgentCode + N' 存入 ' 
					+ CAST(CONVERT(real,(@sMthRateSecretPlayTranferBackAmt * @sSourceFxRate) /10000) AS VARCHAR(50)) + N'萬 ' + @sExchangeCurrCode 
					,ma.wAgentCode
					,ma.wCName
					,@sExchangeCurrCode
					,''
					FROM dbo.mAgent ma WHERE wAgentCodeIn = @sAgentCodeInAgentParticipant

					SET @sLoopStart = @sLoopStart + 1
									
				END
			END
		---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

		-- Insert to table keep log
		UPDATE eSCMv3_BPlayExchangeLog SET wStatus ='T' where wBPlayRefNo = @sRefNo


	
		INSERT INTO dbo.eSCMv3_BPlayExchangeLog
		(
			wBPlayRefNo,
			wSeqNo,
			wTranType,
			wAgentCodeIn,
			wCashChip,
			wRemark,
			wAgentCode,
			wCName,
			wGuidGen,
			wGuidVoid,
			wStatus,
			wCurrCode,
			wRequestLog
		)
		SELECT @sRefNo
			,RowID
			,wTranType
			,wAgentCodeIn
			,wCashChip
			,wRemark
			,wAgentCode
			,wCName
			,''--@sGuid Update by Jacky Preview no guid
			,''
			,'A'
			,wCurrCode
			,''
		FROM #ResulteChipTran
				
		END

	IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
  
		IF @sTestTransferCentre = 'Y' OR @sTestTransferCentreError = 'Y'
		BEGIN
			ROLLBACK;
		END
		ELSE
		BEGIN
			COMMIT
		END
   
	END

END
		
END TRY
BEGIN CATCH 
	  
	DECLARE @sA NVARCHAR(50);
	SET @sA = CAST(@@trancount AS NVARCHAR(10)) + ':' + CAST(XACT_STATE() AS NVARCHAR(10));

	DECLARE @xstate INT
	SELECT @xstate = XACT_STATE()

  IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		-- transaction created within this sp
    ROLLBACK;
	END

	DECLARE @vLogInfo NVARCHAR(MAX), @sProc NVARCHAR(100)
	DECLARE @sRtnCodeLog INT;
	DECLARE @sErrMessageLog NVARCHAR(MAX)
	SET @vLogInfo = '<SessionInfo: BPlay ExChange>'
  SELECT @sProc = OBJECT_NAME(@@PROCID)

		
	EXEC spa.WriteErrorLog @sGameSite, @sGameSite, @sProc, @vLogInfo, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	SET @pErrMessage += 'LOG: ' + CAST(@sRtnCodeLog AS NVARCHAR(5)) + @sErrMessageLog
  
END CATCH		
	
		IF @pIsRtnTable = 'Y'
		BEGIN
			SELECT wSeqNo AS RowID
				,wTranType
				,wAgentCodeIn
				,wCashChip
				,wRemark
				,wAgentCode
				,wCName
				,wCurrCode   
				,wGuidGen AS wGUID
				,@sLocalCompNo AS wCompNo
				,@sLocalCageCodeIn AS wCageCodeIn
			FROM eSCMv3_BPlayExchangeLog
			WHERE wBPlayRefNo = (SELECT tOP 1 wRefNo FROM eSCMv3_BPlayTran WHERE RowID = @pBPlayTranRID)
			AND wStatus = 'A'
		END
		ELSE
		BEGIN
			SET @pRtnTable = ''

			SET @pRtnTable = (SELECT																																																																											 
				(SELECT wSeqNo AS RowID
					,wTranType
					,wAgentCodeIn
					,wCashChip
					,wRemark
					,wAgentCode
					,wCName
					,wCurrCode   
					,wGuidGen AS wGUID
					,@sLocalCompNo AS wCompNo
					,@sLocalCageCodeIn AS wCageCodeIn
				FROM eSCMv3_BPlayExchangeLog
				WHERE wBPlayRefNo = (SELECT tOP 1 wRefNo FROM eSCMv3_BPlayTran WHERE RowID = @pBPlayTranRID)
				AND wStatus = 'A' FOR XML RAW('Record'), TYPE)

				FOR XML PATH('DataSet'))
		END

		if object_id('tempdb..#ResulteChipTran') is not null
		drop TABLE #ResulteChipTran
		if object_id('tempdb..#TmpSettleData') is not null
		drop TABLE #TmpSettleData
		if object_id('tempdb..#TmpCteSettleData') is not null
		drop TABLE #TmpCteSettleData
		if object_id('tempdb..#ExchangeMapping') is not null
		drop TABLE #ExchangeMapping
		if object_id('tempdb..#TmpIOULst') is not null
		drop TABLE #TmpIOULst
		if object_id('tempdb..#AutoConvertHoldAmt') is not null
		drop TABLE #AutoConvertHoldAmt
		if object_id('tempdb..#TmpAgentBal_Exchange') is not null
		DROP TABLE #TmpAgentBal_Exchange
		if object_id('tempdb..#sConvertAmtList') is not null
		DROP TABLE #sConvertAmtList
		if object_id('tempdb..#sCurrList') is not null
		DROP TABLE #sCurrList
		if object_id('tempdb..#sIOUTran_refno') is not null
		DROP TABLE #sIOUTran_refno

		if object_id('tempdb..#AutoConvertHoldAmt_Display_HS') is not null
		DROP TABLE #AutoConvertHoldAmt_Display_HS
		if object_id('tempdb..#AutoConvertHoldAmt_HS') is not null
		DROP TABLE  #AutoConvertHoldAmt_HS
		IF object_id('tempdb..#TmpAgentBal_Exchange_Display_HS') is not null
		DROP TABLE #TmpAgentBal_Exchange_Display_HS
		if object_id('tempdb..#TmpAgentBal_Exchange_HS') is not null
		DROP TABLE #TmpAgentBal_Exchange_HS

		if object_id('tempdb..#TmpChipI_Lst') is not null
		DROP TABLE #TmpChipI_Lst

END






























GO
