SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- SP for Update back settle Amount to AGENT / COMP / Participant

CREATE PROCEDURE [test].[SetBPlayExchange_LMF]

	@pMainCompNo INT,
	@pBPlayTranRID bigint,
	@pUpdBy BIGINT, 
	@pRunInsert char(1) = 'N',
	@pRtnCode int output,
	@pErrMessage nvarchar(2000) output


	/*
		-- for Preview
		Declare @sRtnCode int, @sErrMessage nvarchar(2000)
		exec [spa].[SetBPlayExchange] 10,'360',1000000124,'N',@sRtnCode output,@sErrMessage output
		IF @sRtnCode != 0
		Select @sRtnCode,@sErrMessage


		-- for insert
		Declare @sRtnCode int, @sErrMessage nvarchar(2000)
		exec [spa].[SetBPlayExchange]  10,'117',1000000124,'Y',@sRtnCode output,@sErrMessage output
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
		2015-08-05 Nick: #3 存本地直接係vwBPlayTranDtl拎Data, 唔係#TmpSettleData拎, 因多有機會無Rolling, 無上下數
		2015-10-20 Nick: #4 馬尼拉場偷食, 股東佔50%時, 公司俾回一半佣金股東 (月結時)
		2015-11-24 Jacky: 存本地改為最開頭
		2015-12-15 Jacky: 解凍多張凍結單
		2015-12-17 Jacky: 改存C 贏錢.......
	*/

--FOR EDMX
--declare  @ResulteChipTran as TABLE
--(
--	RowID int primary key
--	,wTranType varchar(2)
--	,wAgentCodeIn varchar(14)
--	,wCashChip numeric(18,9)
--	,wRemark nvarchar(1000)
--	,wAgentCode nvarchar(20)
--	,wCName nvarchar(30)
--	,wCurrCode VARCHAR(3)
--	,wGUID	VARCHAR(30)
--);

--select * from @ResulteChipTran
--return

DECLARE 
@sTestTransferCentre CHAR(1)			= 'N',
@sTestTransferCentreError CHAR(1)		= 'N',
@sGuid varchar(30)						= dbo.fnGetGuid(@pMainCompNo, 'BPE'),--FORMAT( DATEADD(HOUR,8,GETUTCDATE()),'yyyyMMddHHmmssfff'),
@sBeginTranCount INT					= 0,
@sXMLStr NVARCHAR(MAX)					= ''

 
CREATE TABLE #ResulteChipTran
(
	RowID int primary key
	,wTranType varchar(2)
	,wAgentCodeIn varchar(14)
	,wCashChip numeric(18,4)
	,wRemark nvarchar(1000)
	,wAgentCode nvarchar(20)
	,wCName nvarchar(30)
	,wCurrCode VARCHAR(3)
	,wGUID	VARCHAR(30)
);
Create table #sCurrList
(	
	wCurr varchar(3),
	wCName nvarchar(20),
	wEName nvarchar(20),
	wFxRate NUMERIC(12,6) default 0,
	wFxRateDivide numeric(12,6) default 0,
	wToCurr varchar(3)		
);
CREATE TABLE #TmpIOULst
(
TranID INT IDENTITY
,RowID BIGINT PRIMARY KEY 
,wRefNo VARCHAR(15)
,wAmount NUMERIC(18,4)
,wRtnAmt NUMERIC(18,4) DEFAULT 0
,wNewRowID bigint 
);

Insert into #sCurrList (wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr)
	EXEC dbo.spqGetCurrList '', 'HKD', '', '';

	SET @pRtnCode = 0
	SET @pErrMessage = ''

-- Check Settle Status before start
IF NOT EXISTS (SELECT * FROM vwBPlayTranDtl WHERE wBPlayTranRID = @pBPlayTranRID AND wStatusBPlay = '11')
BEGIN

	SET @pRtnCode = 1
	SET @pErrMessage = 'Not yet settle'

END
	
-- Check Exchange Status before start
IF EXISTS (SELECT * FROM eBPlayTran WHERE RowID = @pBPlayTranRID AND isnull(wExchangeStatus,'N') = 'Y')
BEGIN

	--Load back exchange log
	
	SELECT wSeqNo AS RowID
		,wTranType
		,wAgentCodeIn
		,wCashChip
		,wRemark
		,wAgentCode
		,wCName
		,wCurrCode      
		,wGuidGen AS  wGUID
	FROM eBPlayExchangeLog
	WHERE wBPlayRefNo = (SELECT tOP 1 wRefNo FROM eBPlayTran WHERE RowID = @pBPlayTranRID)
	AND wStatus = 'A'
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
														澳門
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
		wLocation VARCHAR(100) DEFAULT 'macau,korea,philippines',				-- Special Check 不同地區不同存卡
		wLineGrp NVARCHAR(10) DEFAULT '',
		wTranAcDesc NVARCHAR(30),												-- Desc
		wTranAgentCode VARCHAR(50),												-- Account Name
		wTranAgentCodeIn VARCHAR(14),											-- Account
		wRecAcDesc NVARCHAR(30),												-- Desc
		wRecAgentCode VARCHAR(50),												-- Rec Account Name for display
		wRecAgentCodeIn VARCHAR(14),											-- Rec Account for display

		wMonth VARCHAR(30),														-- for check 單月雙月
		wRole VARCHAR(20),														-- AGENT / PARTICIPANT / COMP
		wType VARCHAR(20),														-- CAPITAL / COMMISSION / FREE_COMM
		wFmTo CHAR(1),															-- From / To		
		wCapitalType VARCHAR(10) DEFAULT ',C,I,CM,',							-- C = CASH,I = MARKER, CM = 現金M      ----M = 月息, S = 股本
		wSpecialAgentCode VARCHAR(50) DEFAULT '',								--Special Agent AA840 - 9000013335
		wSpecialAgentCodeIn VARCHAR(14) DEFAULT '',								--Special Agent AA840 - 9000013335
		wSpecialParticipantCode VARCHAR(50) DEFAULT '',							--Special Participant ZU5 
		wSpecialParticipantCodeIn VARCHAR(14) DEFAULT '',						--Special Participant ZU5 
		wWinLossCheck VARCHAR(3) DEFAULT 'W,L',									-- W = 客上 L = 客下
		wPlayType varchar(10) DEFAULT '',										-- LIVE, TEL
		wChipCode varchar(50) DEFAULT '',
		wCurrCode varchar(50) DEFAULT ''
	);
	


	
DECLARE 
@sManilaCompNo varchar(50) = (Select convert(varchar(5),wCompNo)+',' as 'data()' FROM  dbo.fnGetManilaCompNo() FOR XML PATH(''))		--Manila CompNo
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
,@sAgentCodeIn11_KoreaExChange VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_CARD11')						--韓國11
,@sAgentCodeInB_Comm VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_CARD_BCOMM')							--偷食B佣
,@sAgentCodeIn_ExChangeDiff VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_CARD_EXDIFF')					--海匯1
,@sAgentCodeIn_AA840 VARCHAR(14) = (Select top 1 wAgentCodeIn from mAgent where (wAgentCode = 'AA840' or wAgentCode_Src = 'AA840' or wAgentCode_Old = 'AA840') and wType = 'AGENT')  
,@sAgentCodeIn_ZU5 VARCHAR(14) = (Select top 1 wAgentCodeIn from mAgent where (wAgentCode = 'ZU5' or wAgentCode_Src = 'ZU5' or wAgentCode_Old = 'ZU5') and wType = 'AGENT')  


,@sRefNo VARCHAR(20)
,@pSettleRealWinLoss NUMERIC(18,4)			-- Agent win loss
,@pCapitalRealWinLoss NUMERIC(18,4)			-- 上下數
,@sCapital NUMERIC(18,4)					-- 本金
,@sStoreLocal NUMERIC(18,4) = 0				-- 回存金額
,@swIsMaxIOU Char(1) = 'N'					-- 柴
,@sRtnM NUMERIC(18,4) = 0					-- 最大回M金額
,@sIOUCount NUMERIC(18,4) = 0				-- 回M金額
,@sLocalExChangeRate NUMERIC(18,4) = 0		-- 本地匯率
,@sExChangeDiff NUMERIC(18,4) = 0			-- 匯差率
,@sExChangeDiffAmt NUMERIC(18,4) = 0		-- 匯差金額
,@sIsRetruenHold int                        -- > 1 = YES
,@sIsStoreLocal Char(1) = 'N'				-- 存本地
,@sSettleCurrCode VARCHAR(3) = ''			-- 結算貨幣
,@sGameSite BIGINT = '0'					-- GAME SITE
,@sRolling NUMERIC (18,4) = 0				-- 轉碼數
,@sTmpsCommDiff int							-- 計數用
,@sPaySettle Char(1) = 'N'					-- Manila 股東支付月結佣金
,@sIsSecretPlay Char(1) = 'N'				-- CHECK 偷食
,@sIsManilaCompPayComm Char(1) = 'N'		-- CHECK 馬尼拉場偷食時, 公司是否要俾佣金 (#4)
,@sCustomerCName NVARCHAR(100) = ''			-- 客人名稱
,@sCustomerRid	BIGINT = -1					-- 客人ID


-- #1 Set @sAgentCodeIn, @sAgentCodeInAgent 做原AGENT
-- 如果係馬尼拉, update @sAgentCodeInAgent 做B佣卡
-- 之後再check是否偷食
SELECT 
@sAgentCodeIn = bpa.wAgentCodeIn, --原AGENT
@sAgentCodeInAgent = bpa.wAgentCodeIn
FROM vwBPlayTranDtl bpd 
INNER JOIN eBPlayTranAgent bpa  
ON bpd.wBPlayTranRID = bpa.wBPlayTranRID
AND bpd.wAgentCodeIn = bpa.wAgentCodeIn
INNER JOIN mAgent ma ON bpa.wAgentCodeIn = ma.wAgentCodeIn
WHERE bpd.wBPlayTranRID = @pBPlayTranRID 
	

---------------------------馬尼拉公司佔成月結佣金-------------------------
SELECT @sAgentCodeInAgent = @sAgentCodeInB_Comm
FROM vwBPlayTranDtl bpd 
where @sManilaCompNo LIKE '%' + CAST(bpd.wCompNo as varchar(5)) + '%' 
	and bpd.wBPlayTranRID = @pBPlayTranRID -- #2

---------------------------Update Agent and Participant Account-------------------------
SELECT 
@sAgentCode = ma.wAgentCode,
@sAgentCName = ma.wCName,
@sAgentCodeInAgent = CASE WHEN wRatio + wShareRatio > 0 THEN @sAgentCodeInAgent ELSE @sAgentCodeInB_Comm END, --CHECK 偷食
@sRefNo = bpd.wRefNo, -- Get RefNo
@sCapital = bpd.wCapital,
@sStoreLocal = bpd.wStoreLocal,
@swIsMaxIOU = bpd.wIsMaxIOU,
@sIsStoreLocal = bpd.wIsStoreLocal,
@sSettleCurrCode = bpd.wSettleCurrCode,
@sGameSite = bpd.wGameSite,
@sRolling = bpd.wRolling,
@sPaySettle = bpd.wAgentPaySettle,
@sIsSecretPlay = bpd.wIsSecretPlay,
@sCustomerCName = bpd.wCustCName,
@sCustomerRid = bpd.wCustomerRID
FROM vwBPlayTranDtl bpd 
INNER JOIN eBPlayTranAgent bpa  
ON bpd.wBPlayTranRID = bpa.wBPlayTranRID
AND bpd.wAgentCodeIn = bpa.wAgentCodeIn
INNER JOIN mAgent ma ON bpa.wAgentCodeIn = ma.wAgentCodeIn
WHERE bpd.wBPlayTranRID = @pBPlayTranRID 

----------------------股東--------------------------------
SELECT 
@sAgentCodeInAgentParticipant = bpa.wAgentCodeIn,
@sIsManilaCompPayComm = CASE WHEN wRatio + wShareRatio > 0 and wRatio = 50 and @sAgentCodeInAgent = @sAgentCodeInB_Comm AND @sManilaCompNo LIKE '%' + CAST(bpd.wCompNo as varchar(5)) + '%' THEN 'Y' ELSE 'N' END --CHECK 偷食時, 公司是否要俾佣金 (#4)
FROM vwBPlayTranDtl bpd 
INNER JOIN eBPlayTranAgent bpa  
ON bpd.wBPlayTranRID = bpa.wBPlayTranRID
AND bpd.wAgentCodeIn != bpa.wAgentCodeIn
AND bpa.wParticipantName not in (N'公司',N'營運')
WHERE bpd.wBPlayTranRID = @pBPlayTranRID 
AND (bpa.wRatio + bpa.wShareRatio) > 0


SELECT @pSettleRealWinLoss = wSettleRealWinLoss,
@pCapitalRealWinLoss = wCapitalRealWinLoss
FROM eBPlayTranSettle 
WHERE wRefNo = @sRefNo 
AND wType = 'CUST'


Update bt SET
wLocalFxRateDiff = bt.wLocalFXRate -1 ,
@sExChangeDiff = bt.wLocalFXRate -1,
@sLocalExChangeRate = bt.wLocalFXRate * Cur.wFxRate
FROM 
eBPlayTran bt 
INNER JOIN eBPlayTranDtl ebtd ON bt.RowID = ebtd.wBPlayTranRID AND ebtd.wSeqNo = bt.wLastSeqNo
INNER JOIN #sCurrList Cur ON ebtd.wCustCurrCode = Cur.wCurr AND Cur.wToCurr = 'HKD'
WHERE bt.wRefNo = @sRefNo AND isnull(bt.wLocalFxRate,0) > 0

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
IF ((Select Count(*) from eBPlayTranAgent where wBPlayTranRID= @pBPlayTranRID and ((wRatio + wShareRatio) > 0) and wParticipantType = 'Operate')  > 0)
BEGIN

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
	-- Cal it with out commission
	,bps.wSettleRealWinLoss + CASE WHEN  bp.wAgentCodeIn = bps.wBPlayAgentCodeIn THEN bps.wSettleCommission * -1 ELSE bps.wSettleCommission END AS wReal_WL		
	
	-- Cal for Ratio Part win loss								
	,(bps.wSettleRealWinLoss + CASE WHEN  bp.wAgentCodeIn = bps.wBPlayAgentCodeIn THEN bps.wSettleCommission * -1 ELSE bps.wSettleCommission END) * CASE WHEN bpa.wRatio = 0 THEN 0 ELSE (bpa.wRatio / bps.wRatio) END AS wRatio_WL		
	
	-- Cal for Share Part win loss
	,(bps.wSettleRealWinLoss + CASE WHEN  bp.wAgentCodeIn = bps.wBPlayAgentCodeIn THEN bps.wSettleCommission * -1 ELSE bps.wSettleCommission END) * CASE WHEN bpa.wShareRatio = 0 THEN 0 ELSE (bpa.wShareRatio / bps.wRatio) END AS wShare_WL	
	
	,bps.wCustCurrCode
	,bps.wFxRate
	,CASE WHEN  bp.wAgentCodeIn = bps.wBPlayAgentCodeIn THEN 'AGENT' WHEN bps.wParticipantName in (N'公司',N'營運') THEN 'COMP' ELSE 'PARTICIPANT'  END AS wRole
	,bps.wDate
	,CONVERT(VARCHAR(2),MONTH(bps.wDate)) AS wSettleMonth
	,ISNULL((SELECT TOP 1 wLineGrp FROM mAgent where wAgentCodeIn = @sAgentCodeInAgent),'') AS wLineGrp
	,CASE WHEN @swIsMaxIOU = 'Y' THEN 'I' ELSE bp.wCapitalType END AS wCapitalType 
	, mc.wLocation as wLocation
	, CASE WHEN @sAgentCodeIn = @sAgentCodeIn_AA840 and mc.wLocation = 'korea' THEN @sAgentCodeIn_AA840
	  WHEN @sAgentCodeIn = @sAgentCodeIn_ZU5 THEN @sAgentCodeIn_ZU5 
	  ELSE '' END AS wSpecialAgentCodeIn
	, CASE WHEN @sAgentCodeInAgentParticipant = @sAgentCodeIn_ZU5 THEN @sAgentCodeIn_ZU5 
	  ELSE '' END AS wSpecialParticipantCodeIn
	, CASE WHEN @pSettleRealWinLoss < 0 THEN 'L' ELSE 'W' END wWinLossCheck
	, bp.wPlayType
	, bp.wChipCode
FROM vwBPlayTranDtl bp
LEFT JOIN eBPlayTranSettle bps
	ON bp.wBPlayTranRID = bps.wBPlayTranRID
		AND bps.wType = 'COMP'
		AND bps.wParticipantName != N'海外廳'
LEFT JOIN eBPlayTranAgent bpa
	ON bp.wBPlayTranRID = bpa.wBPlayTranRID
		AND bpa.wAgentCodeIn = bps.wBPlayAgentCodeIn
		AND bpa.wParticipantName = bps.wParticipantName
LEFT JOIN mCompany mc on mc.wCompNo = bp.wGameSite
WHERE bp.wBPlayTranRID = @pBPlayTranRID AND bp.wSeqNo = bp.wLastSeqNo)


-- Collect data
SELECT 
	wRefNo,wCageCodeIn,wCompNo,wAgentCodeIn,wBPlayAgentCodeIn,wParticipantName,wTllRatio,wRatio,wShareRatio,wSettleCommission,wSettleRealWinLoss ,wReal_WL,wRatio_WL,wShare_WL,wCustCurrCode,wFxRate,wRole,wDate,wSettleMonth

	,CASE 
	WHEN @sManilaCompNo like '%' + CAST(wCompNo as varchar(5)) + '%' then
		CASE WHEN wLineGrp not in ('C')
		THEN '' ELSE wLineGrp END 
	ELSE
		CASE WHEN 
		wLineGrp not in ('V','Q') 
		OR (wRole = 'PARTICIPANT')
		OR (wLocation in ('macau') and wCapitalType = 'C') 
		OR (wLocation in ('macau') and wRole = 'AGENT')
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

-- 因為月結Settle唔會做存卡, 所以馬尼拉偷食50%時要加回一條佣金存入B佣咭
if (@sIsManilaCompPayComm = 'Y') 
BEGIN
	declare @sAgentCommission NUMERIC(18,4);
	select @sAgentCommission = wSettleCommission from #TmpCteSettleData where wRole = 'PARTICIPANT'

	update #TmpCteSettleData 
	set 
		wRatio = 50, 
		wTllRatio = 50,
		wSettleCommission = @sAgentCommission / 2
	where wParticipantName = N'公司' and wRole = 'COMP'
end

--select * from cteSettleData 
--SELECT * FROM #ExchangeMapping 
--RETURN 

SELECT 
	IDENTITY(INT) AS ID,
	sd.wRefNo,sd.wCageCodeIn,sd.wCompNo,sd.wAgentCodeIn,sd.wBPlayAgentCodeIn,sd.wParticipantName,sd.wTllRatio,sd.wRatio,sd.wShareRatio,sd.wSettleCommission,sd.wSettleRealWinLoss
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
			CASE WHEN  em.wFmTo = 'F' THEN 1 ELSE -1 END 
			ELSE
			CASE WHEN  em.wFmTo = 'F' THEN -1 ELSE 1 END
		END 
	WHEN em.wType = 'FREE_COMM' THEN ABS(sd.wShare_WL) * 
		CASE WHEN sd.wShare_WL > 0 THEN 
			CASE WHEN  em.wFmTo = 'F' THEN 1 ELSE -1 END 
			ELSE
			CASE WHEN  em.wFmTo = 'F' THEN -1 ELSE 1 END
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
WHERE em.wMonth LIKE '%,' + sd.wSettleMonth  + ',%'
-- Filter CapitalType
AND em.wCapitalType LIKE '%,' + sd.wCapitalType + ',%'  
-- Filter Location
AND em.wLocation LIKE '%' + sd.wLocation + '%'  
-- Filter WinLoss
AND em.wWinLossCheck LIKE '%' + sd.wWinLossCheck + '%'  
-- Filter Commission
AND ((em.wType = 'COMMISSION' AND sd.wSettleCommission > 0)
-- Filter Capital
OR (em.wType = 'CAPITAL' AND sd.wRatio_WL != 0)
-- Filter Free Comm
OR (em.wType = 'FREE_COMM' AND sd.wShare_WL != 0))
-- Manila Filter
AND ((@sManilaCompNo LIKE '%' + CAST(sd.wCompNo as varchar(5)) + '%' 
	AND em.wChipCode LIKE '%,' + RTRIM(sd.wChipCode) + ',%'
	AND em.wCurrCode LIKE '%' + RTRIM(sd.wCustCurrCode) + '%'
	)
OR (@sManilaCompNo not LIKE '%' + CAST(sd.wCompNo as varchar(5)) + '%'
	AND em.wChipCode = ''
	AND em.wCurrCode = '')
	)


--SELECT * FROM #TmpSettleData return

-------------------------------------------------------------------------------------------------------------
--Check HOLD -- 是否有凍結存款 綁定B數
SELECT @sIsRetruenHold = COUNT(*) FROM eCapitalTran WHERE wBPlayRefNo = @sRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wCompNo = @sGameSite

-------------------------------------------------------------------------------------------------------------

--------------------- 即差....有用中...---------------------------

--Get Diff Digit & Diff Base 

DECLARE @sDiffDigit int = 0 , @sDiffBase int = 0
DECLARE @sCommDiff numeric(18,4),@sCommDiffAgent numeric(18,4) = 0,@sCommDiffParticipant numeric(18,4) = 0
--SELECT @sDiffDigit = wDiffDigit, @sDiffBase = wDiffBase FROM  fnGetBPlayDiffDigit (@sGameSite)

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
SET @sCommDiff = ROUND(@sCommDiff,-4,1) - (SELECT isnull(SUM(wAmount - wTotSetAmt),0) FROM eIOUTran WHERE 
wBPlayRefNo = @sRefNo
AND isnull(wIsVoid,'N') = 'N'
AND wStatus = 'O'
AND wTranType in ('CIO','IO','SO'))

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

		IF  ((SELECT COUNT(*) FROM #TmpSettleData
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
  		--Set Value
		DECLARE @sLoopCount INT = (
				SELECT COUNT(*)
				FROM #TmpSettleData
				)
				,@sLoopStart INT = 0
				,@sCurDate DATETIME2 = DATEADD(HOUR,8,GETUTCDATE())
				,@sPeriodCodeIn varchar(14) 
				,@sShiftDate DateTime2
				,@sShift int
				,@sRID bigint
				,@sStartRID bigint = 0
				,@sYearMth varchar(6)


		-- 實際做INSERT
		IF	(@pRunInsert ='Y')
		BEGIN				
		
			-- Update eBPlayTran
			Update eBPlayTran SET wExchangeStatus = 'Y', wUpdDt = @sCurDate, wUpdBy = @pUpdBy WHERE RowID = @pBPlayTranRID
			Update btd SET wUpdDt = @sCurDate, wUpdBy = @pUpdBy FROM eBPlayTran bt INNER JOIN eBPlayTranDtl btd ON bt.RowID = btd.wBPlayTranRID AND bt.wLastSeqNo = btd.wSeqNo WHERE bt.RowID = @pBPlayTranRID

			UPDATE eBPlayExchangeLog SET wGuidGen = @sGuid WHERE wBPlayRefNo = @sRefNo AND wStatus = 'A'
			
			--Update 即差
			UPDATE eBPlayTranSettle SET wDiff = @sCommDiffAgent WHERE wBPlayTranRID = @pBPlayTranRID AND  wType = 'COMP' AND  wBPlayAgentCodeIn = @sAgentCodeIn
			UPDATE eBPlayTranSettle SET wDiff = @sCommDiffParticipant WHERE wBPlayTranRID = @pBPlayTranRID AND  wType = 'COMP' AND  wBPlayAgentCodeIn = @sAgentCodeInAgentParticipant

		END
	
		----------------------------------------------------------------------------------------------------------------------------------------
		--Special for Drink

		IF (SELECT COUNT(*) FROM eBPlayTranSettle WHERE wBPlayTranRID = @pBPlayTranRID AND wType = 'COMP' AND wBPlayAgentCodeIn = @sAgentCodeIn AND wCapitalDrink > 0) > 0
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
			FROM eBPlayTranSettle  st
			INNER JOIN mAgent ag ON
			st.wBPlayAgentCodeIn = ag.wAgentCodeIn
			WHERE wBPlayTranRID = @pBPlayTranRID 
			AND st.wType = 'COMP' 
			AND wBPlayAgentCodeIn = @sAgentCodeIn 
			AND wCapitalDrink > 0
				
		END

		--SELECT * FROM #TmpSettleData
		----------------------------------------------------------------------------------------------------------------------------------------
		--Start Insert
	
		-- Get last SeqNo For insert eChipTran
		declare @sSeqNo int;
		select @sSeqNo = MAX(wSeqNo) FROM vwBPlayTranDtl WHERE wBPlayTranRID = @pBPlayTranRID

		-- 存回金額
		IF	(@pRunInsert ='Y')
		BEGIN
  
			--本地存款 (澳門沒有強制, 海外必需要存回本地, 另韓國可經用韓11 存回澳門)
			--如果存回大過本金,要分兩次存入,第二次為WIN @sStoreLocal, @sCapital
			IF (@sStoreLocal > 0)
			BEGIN
  
				DECLARE @sStoreLocal_Store NUMERIC(18,4) = 0,@sStoreLocal_WIN NUMERIC(18,4) = 0

				SET @sStoreLocal_Store = CASE WHEN @sStoreLocal <= @sCapital THEN ABS(@sStoreLocal) ELSE @sCapital END
				SET @sStoreLocal_WIN = CASE WHEN @sStoreLocal <= @sCapital THEN 0 ELSE @sStoreLocal - @sCapital END 

				SET @sXMLStr = '';
																																																																											
				SET @sXMLStr = (SELECT																																																																											 
				(SELECT 
				wMainCompNo	= @pMainCompNo
				,wCompNo = bt.wCompNo 	
				,wUpdBy	= @pUpdBy	
				,wAuthBy = 0
				,wDepositor	= @sCustomerCName
				,wCustomerRid = @sCustomerRid
				,wIDNo = ''
				,wFuncCd = 'spa.SetBPlayExchange'	
				,wAgentCodeIn = @sAgentCodeIn
				FROM dbo.eBPlayTran bt
				INNER JOIN dbo.eBPlayTranDtl btd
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
				,wAmount = @sStoreLocal_Store
				,wCurrCode = wCustCurrCode
				,wFxRate = 1
				,wFxRateToHKD = ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode),'1')
				,wRefNo = wRefNo

				,wRemark = CASE WHEN  @sIsSecretPlay = 'Y' THEN N'完場存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬' 
				ELSE N'B數單 '+@sRefNo+' - ' + @sAgentCode + N' 存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬 (存本地) ' END
				,wSysRemark = N'B數單 '+@sRefNo+' - ' + @sAgentCode + N' 存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬 (存本地) '

				FROM dbo.eBPlayTran bt
				INNER JOIN dbo.eBPlayTranDtl btd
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
				,wCompNo = bt.wCompNo
				,wAmount = @sStoreLocal_Store
				,wCurrCode = wCustCurrCode
				,wFxRate = 1
				,wFxRateToHKD = ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode),1)
				,wRefNo = wRefNo

				,wRemark = CASE WHEN  @sIsSecretPlay = 'Y' THEN N'完場存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬' 
				ELSE N'B數單 '+@sRefNo+' - ' + @sAgentCode + N' 存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬 (存本地) ' END
				,wSysRemark = N'B數單 '+@sRefNo+' - ' + @sAgentCode + N' 存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬 (存本地) '

				FROM dbo.eBPlayTran bt
				INNER JOIN dbo.eBPlayTranDtl btd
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

				exec [test].[SetTransferCentre_LMF] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
  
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
					,wCompNo = bt.wCompNo 	
					,wUpdBy	= @pUpdBy	
					,wAuthBy = 0
					,wDepositor	= @sCustomerCName
					,wCustomerRid = @sCustomerRid
					,wIDNo = ''
					,wFuncCd = 'spa.SetBPlayExchange'	
					,wAgentCodeIn = @sAgentCodeIn
					FROM dbo.eBPlayTran bt
					INNER JOIN dbo.eBPlayTranDtl btd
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
					,wAmount = @sStoreLocal_WIN
					,wCurrCode = wCustCurrCode
					,wFxRate = 1
					,wFxRateToHKD = ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode),'1')
					,wRefNo = wRefNo

					,wRemark = CASE WHEN  @sIsSecretPlay = 'Y' THEN N'完場存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬' 
					ELSE N'B數單 '+@sRefNo+' - ' + @sAgentCode + N' 存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬 (存本地) ' END
					,wSysRemark = N'B數單 '+@sRefNo+' - ' + @sAgentCode + N' 存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬 (存本地) '

					FROM dbo.eBPlayTran bt
					INNER JOIN dbo.eBPlayTranDtl btd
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
					,wCompNo = bt.wCompNo
					,wAmount = @sStoreLocal_WIN
					,wCurrCode = wCustCurrCode
					,wFxRate = 1
					,wFxRateToHKD = ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode),1)
					,wRefNo = wRefNo

					,wRemark = CASE WHEN  @sIsSecretPlay = 'Y' THEN N'完場存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬' 
					ELSE N'B數單 '+@sRefNo+' - ' + @sAgentCode + N' 存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬 (存本地) ' END
					,wSysRemark = N'B數單 '+@sRefNo+' - ' + @sAgentCode + N' 存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬 (存本地) '

					FROM dbo.eBPlayTran bt
					INNER JOIN dbo.eBPlayTranDtl btd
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

					exec [test].[SetTransferCentre_LMF] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
  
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
				-100
				,'CS'
				,@sAgentCodeIn
				,@sStoreLocal
				,CASE WHEN  @sIsSecretPlay = 'Y' THEN N'完場存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬' 
				ELSE N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬 (存本地) ' END
				,@sAgentCode
				,@sAgentCName
				,@sSettleCurrCode
				,''
			END        
		END 

		-- Loop and insert data -上下數
		WHILE (@sLoopStart < @sLoopCount)
		BEGIN	

			IF	(@pRunInsert ='Y')
			BEGIN

				--本身BPlay Exchange 會自己制造一PAIR RECORD, 而transfer center 亦會制造一PAIR, 所以只執行F 即可
				IF ((SELECT wFmTo FROM #TmpSettleData WHERE ID = @sLoopStart + 1) = 'F')
				BEGIN
				
					--如果SOTRE CARD 分開TRAN 同指定館
					DECLARE  @sSpecialTran int = 1;

					SELECT @sSpecialTran = CASE WHEN ag.wType = 'STORE' THEN 2 ELSE 1 END
					FROM #TmpSettleData tsd
					INNER JOIN mAgent ag 
					ON ag.wAgentCodeIn = CASE WHEN wTranAmt > 0 THEN wRecAgentCodeIn ELSE wTranAgentCodeIn END
					WHERE ID = @sLoopStart + 1 AND wFmTo = 'F'

					--進行交易  (上下數, 佣金)
					SET @sXMLStr = '';
																																																																											
					SET @sXMLStr = (SELECT																																																																											 
					(SELECT 
					wMainCompNo	= @pMainCompNo
					,wCompNo 	
					,wUpdBy	= @pUpdBy	
					,wAuthBy = 0
					,wDepositor	= @sCustomerCName
					,wCustomerRid = @sCustomerRid
					,wIDNo = ''
					,wFuncCd = 'spa.SetBPlayExchange'	
					,wTranAgentCodeIn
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
					,wCompNo = CASE WHEN @sSpecialTran = 2 THEN wCompNo ELSE 0 END
					,wAmount = ABS(wTranAmt)
					,wCurrCode = wCustCurrCode
					,wFxRate = 1
					,wFxRateToHKD = ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode),'1')
					,wRefNo = wRefNo

					,wRemark = N'B數單 ' + wRefNo + ' - ' + 
					CASE WHEN wType = 'COMMISSION' THEN N'佣金' WHEN wType = 'CAPITAL' THEN N'上下數' WHEN wType = 'FREE_COMM' THEN N'免佣上下數' ELSE '' END +
					CASE WHEN wTranAmt > 0 THEN wRecAgentCode ELSE wTranAgentCode END  + N' 轉出,致 ' 
					+ CASE WHEN wTranAmt > 0 THEN wTranAgentCode ELSE wRecAgentCode END + N' 金額: ' + CONVERT(NVARCHAR(20),CONVERT(REAL,ABS(wTranAmt) / 10000)) + N' 萬'
					+ CASE WHEN @sAgentCodeInB_Comm = wTranAgentCodeIn THEN N' 轉碼' + CONVERT(NVARCHAR(20),CONVERT(REAL,ABS(@sRolling) / 10000)) + N' 萬' ELSE '' END
  
					,wSysRemark = N'B數單 ' + wRefNo + ' - ' + 
					CASE WHEN wType = 'COMMISSION' THEN N'佣金' WHEN wType = 'CAPITAL' THEN N'上下數' WHEN wType = 'FREE_COMM' THEN N'免佣上下數' ELSE '' END +
					CASE WHEN wTranAmt > 0 THEN wRecAgentCode ELSE wTranAgentCode END  + N' 轉出,致 ' 
					+ CASE WHEN wTranAmt > 0 THEN wTranAgentCode ELSE wRecAgentCode END + N' 金額: ' + CONVERT(NVARCHAR(20),CONVERT(REAL,ABS(wTranAmt) / 10000)) + N' 萬'
					+ CASE WHEN @sAgentCodeInB_Comm = wTranAgentCodeIn THEN N' 轉碼' + CONVERT(NVARCHAR(20),CONVERT(REAL,ABS(@sRolling) / 10000)) + N' 萬' ELSE '' END                  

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
					,wCompNo = wCompNo
					,wAmount = ABS(wTranAmt)
					,wCurrCode = wCustCurrCode
					,wFxRate = 1
					,wFxRateToHKD = ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode),'1')
					,wRefNo = wRefNo

					,wRemark = N'B數單 ' + wRefNo + ' - ' + 
					CASE WHEN wType = 'COMMISSION' THEN N'佣金' WHEN wType = 'CAPITAL' THEN N'上下數' WHEN wType = 'FREE_COMM' THEN N'免佣上下數' ELSE '' END +
					CASE WHEN wTranAmt > 0 THEN wTranAgentCode ELSE wRecAgentCode END  + N' 轉入,由 '
					+ CASE WHEN wTranAmt > 0 THEN wRecAgentCode ELSE wTranAgentCode END + N' 金額: ' + CONVERT(NVARCHAR(20),CONVERT(REAL,ABS(wTranAmt) / 10000)) + N' 萬'
					+ CASE WHEN @sAgentCodeInB_Comm = wTranAgentCodeIn THEN N' 轉碼' + CONVERT(NVARCHAR(20),CONVERT(REAL,ABS(@sRolling) / 10000)) + N' 萬' ELSE '' END
  
					,wSysRemark = N'B數單 ' + wRefNo + ' - ' + 
					CASE WHEN wType = 'COMMISSION' THEN N'佣金' WHEN wType = 'CAPITAL' THEN N'上下數' WHEN wType = 'FREE_COMM' THEN N'免佣上下數' ELSE '' END +
					CASE WHEN wTranAmt > 0 THEN wTranAgentCode ELSE wRecAgentCode END + N' 轉入,由 '
					+ CASE WHEN wTranAmt > 0 THEN wRecAgentCode ELSE wTranAgentCode END + N' 金額: ' + CONVERT(NVARCHAR(20),CONVERT(REAL,ABS(wTranAmt) / 10000)) + N' 萬'
					+ CASE WHEN @sAgentCodeInB_Comm = wTranAgentCodeIn THEN N' 轉碼' + CONVERT(NVARCHAR(20),CONVERT(REAL,ABS(@sRolling) / 10000)) + N' 萬' ELSE '' END                  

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
						SELECT N'進行交易  (上下數, 佣金)',@sXMLStr
					END                  

					exec [test].[SetTransferCentre_LMF] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
  
					IF @pRtnCode > 0 BEGIN
  
						IF	(@sTestTransferCentreError = 'Y')
						BEGIN
							SELECT N'Error 進行交易  (上下數, 佣金)',@sXMLStr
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
					CASE WHEN wType = 'COMMISSION' THEN N'佣金' WHEN wType = 'CAPITAL' THEN N'上下數' WHEN wType = 'FREE_COMM' THEN N'免佣上下數' ELSE '' END +
					wTranAgentCode + ' ' +
					CASE WHEN wTranAmt > 0  THEN N' 轉入,由 ' ELSE N' 轉出,致 ' END 
					+ wRecAgentCode + N' 金額: ' + CONVERT(NVARCHAR(20),CONVERT(REAL,ABS(wTranAmt) / 10000)) + N' 萬'
					+ CASE WHEN @sAgentCodeInB_Comm = wTranAgentCodeIn THEN N' 轉碼' + CONVERT(NVARCHAR(20),CONVERT(REAL,ABS(@sRolling) / 10000)) + N' 萬' ELSE '' END

					,wTranAgentCode
					,wCName
					,wCustCurrCode
					,''
				FROM #TmpSettleData
				WHERE ID = @sLoopStart + 1
			END
			
			SET @sLoopStart = @sLoopStart + 1

		END

		
		IF	(@pRunInsert ='Y')
		BEGIN			

			--解凍
			IF (@sIsRetruenHold > 0)
			BEGIN

				SET @sXMLStr = '';
																																																																											
				SET @sXMLStr = (SELECT																																																																											 
				(SELECT 
				wMainCompNo	= @pMainCompNo
				,wCompNo 	
				,wUpdBy	= @pUpdBy	
				,wAuthBy = 0
				,wDepositor	= @sCustomerCName
				,wCustomerRid = @sCustomerRid
				,wIDNo = ''
				,wFuncCd = 'spa.SetBPlayExchange'	
				,wAgentCodeIn

				FROM eCapitalTran WHERE wBPlayRefNo = @sRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wCompNo = @sGameSite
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
				,wAmount
				,wCurrCode

				,wFxRate = 1
				,wFxRateToHKD = wFxRate
				,wRefNo

				,wRemark = CASE WHEN  @sIsSecretPlay = 'Y' THEN N'解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(real,wAmount/10000) AS VARCHAR(50)) + N'萬' 
							ELSE N'B數單 '+ @sRefNo + N' - 解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(real,wAmount/10000) AS VARCHAR(50)) + N'萬  結算金額:上下數' + 
							(CASE WHEN @pCapitalRealWinLoss <0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(real,@pCapitalRealWinLoss/10000)) AS VARCHAR(50)) + N'萬 ' + CONVERT(VARCHAR(50), DATEADD(HOUR,8,GETUTCDATE()), 20) END

				,wSysRemark = N'B數單 '+ @sRefNo + N' - 解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(real,wAmount/10000) AS VARCHAR(50)) + N'萬  結算金額:上下數' + 
							(CASE WHEN @pCapitalRealWinLoss <0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(real,@pCapitalRealWinLoss/10000)) AS VARCHAR(50)) + N'萬 ' + CONVERT(VARCHAR(50), DATEADD(HOUR,8,GETUTCDATE()), 20)

				FROM eCapitalTran WHERE wBPlayRefNo = @sRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wCompNo = @sGameSite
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
				,wAmount
				,wCurrCode 
				
				,wFxRate = 1
				,wFxRateToHKD = wFxRate
				,wRefNo 

				,wRemark = CASE WHEN  @sIsSecretPlay = 'Y' THEN N'解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(real,wAmount/10000) AS VARCHAR(50)) + N'萬'
							ELSE N'B數單 '+ @sRefNo + N' - 解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(real,wAmount/10000) AS VARCHAR(50)) + N'萬  結算金額:上下數' + 
							(CASE WHEN @pCapitalRealWinLoss <0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(real,@pCapitalRealWinLoss/10000)) AS VARCHAR(50)) + N'萬 ' + CONVERT(VARCHAR(50), DATEADD(HOUR,8,GETUTCDATE()), 20) END

				,wSysRemark = N'B數單 '+ @sRefNo + N' - 解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(real,wAmount/10000) AS VARCHAR(50)) + N'萬  結算金額:上下數' + 
							(CASE WHEN @pCapitalRealWinLoss <0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(real,@pCapitalRealWinLoss/10000)) AS VARCHAR(50)) + N'萬 ' + CONVERT(VARCHAR(50), DATEADD(HOUR,8,GETUTCDATE()), 20)

				FROM eCapitalTran WHERE wBPlayRefNo = @sRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wCompNo = @sGameSite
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

				FROM eCapitalTran WHERE wBPlayRefNo = @sRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wCompNo = @sGameSite
				FOR XML RAW('CapitalTranDtl'), TYPE) 

				FOR XML PATH('DataSet'))

				IF	(@sTestTransferCentre = 'Y')
				BEGIN
					SELECT N'解凍', @sXMLStr
				END         

				exec [test].[SetTransferCentre_LMF] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
  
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
			***** 總數化萬位再回M *****		
			***************************************************************/
			IF (@sStoreLocal > 0 OR @swIsMaxIOU = 'Y' OR @pSettleRealWinLoss < 0)
			BEGIN

				------計算@sRtnM 最大可回M 數-------
				IF (@swIsMaxIOU = 'Y' OR @sStoreLocal > 0 )
				BEGIN
					              
					IF (@swIsMaxIOU = 'Y' AND @sIsRetruenHold > 0)
					BEGIN
						-- 如玩柴必可全回
						SELECT @sRtnM = Sum(wAmount) 
						FROM eIOUTran ei WHERE 
						ei.wBPlayRefNo = @sRefNo
						AND isnull(wIsVoid,'N') = 'N'
						AND wStatus = 'O'
						AND wTranType in ('CIO','IO','SO')
					END
					ELSE
					BEGIN
						-- 交易數 加 存回
						SELECT @sRtnM = SUM(wTranAmt) FROM #TmpSettleData WHERE wTranAgentCodeIn = @sAgentCodeIn
						SET @sRtnM = ROUND(isnull(@sRtnM,0) + isnull(@sStoreLocal,0),-4,1)
					END
				END
				ELSE
				BEGIN
					-- 如只有客下只用交易數回
					SELECT @sRtnM = SUM(wTranAmt) FROM #TmpSettleData WHERE wTranAgentCodeIn = @sAgentCodeIn
					SET @sRtnM = ROUND(@sRtnM,-4,1)
				END
				-------------------------------------------

				--Check More than one (加彩)
				INSERT INTO #TmpIOULst
				(RowID,wRefNo,wAmount)
				SELECT 
				RowID,wRefNo,wAmount - wTotSetAmt
				FROM eIOUTran WHERE wBPlayRefNo = @sRefNo 
				AND isnull(wIsVoid,'N') = 'N'
				AND wStatus = 'O'
				AND wTranType in ('CIO','IO','SO')

				--Correct Rtn Amt
				UPDATE #TmpIOULst SET 
				@sIOUCount = @sIOUCount + wAmount,
				wRtnAmt = CASE WHEN @sRtnM > @sIOUCount THEN wAmount ELSE @sRtnM - (@sIOUCount - wAmount) END

				------------------------------------------------------------------------------------------------------
				SELECT @sLoopCount = COUNT(*) FROM #TmpIOULst WHERE wRtnAmt > 0
				
				IF @sLoopCount > 0 
				BEGIN 

					SET @sXMLStr = '';
																																																																											
					SET @sXMLStr = (SELECT																																																																											 
					(SELECT TOP 1
					wMainCompNo	= @pMainCompNo
					,wCompNo 	
					,wUpdBy	= @pUpdBy	
					,wAuthBy = 0
					,wDepositor	= @sCustomerCName
					,wCustomerRid = @sCustomerRid
					,wIDNo = ''
					,wFuncCd = 'spa.SetBPlayExchange'	
					,wAgentCodeIn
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
					,wAmount = wRtnAmt
					,wCurrCode = wCurrCode
					,wFxRate = 1
					,wFxRateToHKD = wFxRate
					,wRefNo = @sRefNo
					--,wRemark = N'B數單 '+@sRefNo+' - ' + @sAgentCode + N' 轉出' + CAST(CONVERT(real,tmp.wRtnAmt/10000) AS VARCHAR(50)) + N'萬 回M單 ' + iou.wRefNo
					--,wSysRemark = N'B數單 '+@sRefNo+' - ' + @sAgentCode + N' 轉出' + CAST(CONVERT(real,tmp.wRtnAmt/10000) AS VARCHAR(50)) + N'萬 回M單 ' + iou.wRefNo
					,wRemark =CASE WHEN  @sIsSecretPlay = 'Y' THEN '' ELSE  N'B數單 '+@sRefNo+' - ' END + @sAgentCode + Grpiou.wRemark
					,wSysRemark = N'B數單 '+@sRefNo+' - ' + @sAgentCode + Grpiou.wRemark
					FROM
					(SELECT wCurrCode,wFxRate,SUM(tmp.wRtnAmt) AS wRtnAmt, 
					
					SUBSTRING((SELECT ',' +
					 N' 轉出' + CAST(CONVERT(real,tmp.wRtnAmt/10000) AS VARCHAR(50)) + N'萬 回M單 ' + iou.wRefNo
					FROM eIOUTran iou
					INNER JOIN #TmpIOULst tmp ON iou.RowID = tmp.RowID AND tmp.wRtnAmt > 0 FOR XML PATH('')),2,1000) AS wRemark

					FROM eIOUTran iou
					INNER JOIN #TmpIOULst tmp ON iou.RowID = tmp.RowID
					WHERE tmp.wRtnAmt > 0
					GROUP BY wCurrCode,wFxRate
					) Grpiou
					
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
					,wAmount = tmp.wRtnAmt
					,wCurrCode = wCurrCode
					,wFxRate = 1
					,wFxRateToHKD = wFxRate
					,wRefNo = iou.wRefNo

					,wRemark = CASE WHEN  @sIsSecretPlay = 'Y' THEN '' ELSE N'B數單 ' + @sRefNo + ' - ' END + @sAgentCode + N' 回M單 ' + iou.wRefNo + ' ' + CAST(CONVERT(real,wRtnAmt/10000) AS VARCHAR(50)) + N'萬, 餘 ' + CAST(CONVERT(real,(tmp.wAmount - wRtnAmt)/10000) AS VARCHAR(50)) + N'萬'
					,wSysRemark = N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 回M單 ' + iou.wRefNo + ' ' + CAST(CONVERT(real,wRtnAmt/10000) AS VARCHAR(50)) + N'萬, 餘 ' + CAST(CONVERT(real,(tmp.wAmount - wRtnAmt)/10000) AS VARCHAR(50)) + N'萬'

					FROM eIOUTran iou
					INNER JOIN #TmpIOULst tmp ON iou.RowID = tmp.RowID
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

					exec [test].[SetTransferCentre_LMF] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
  
					IF @pRtnCode > 0 BEGIN
  
						IF	(@sTestTransferCentreError = 'Y')
						BEGIN
							SELECT N'Error 回M',@sXMLStr
						END
                    
						RAISERROR (@pErrMessage, 16, 1);
					END 
				
				END

			END
		
			SET @sExChangeDiffAmt = isnull(@sStoreLocal,0) - isnull(@sIOUCount,0) - (SELECT isnull(SUM(wTranAmt),0) FROM #TmpSettleData WHERE wType = 'CAPITAL' AND wRecAgentCodeIn = @sAgentCodeIn)

			-- 匯差
			-- tick 存本地 & 有存回金額
			IF (@pSettleRealWinLoss > 0 AND @sStoreLocal > 0 AND @sExChangeDiff != 0 AND @sIsStoreLocal = 'Y')
			BEGIN	
			
				--Agnet VS 海匯

				SET @sXMLStr = '';
																																																																											
				SET @sXMLStr = (SELECT																																																																											 
				(SELECT 
				wMainCompNo	= @pMainCompNo
				,wCompNo = bt.wCompNo	
				,wUpdBy	= @pUpdBy	
				,wAuthBy = 0
				,wDepositor	= @sCustomerCName
				,wCustomerRid = @sCustomerRid
				,wIDNo = ''
				,wFuncCd = 'spa.SetBPlayExchange'	
				,bt.wAgentCodeIn

				FROM dbo.eBPlayTran bt
				INNER JOIN dbo.eBPlayTranDtl btd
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
				,wAmount = ABS(@sExChangeDiff)
				,wCurrCode = wCustCurrCode
				,wFxRate = 1
				,wFxRateToHKD = ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode),'1')
				,wRefNo = wRefNo

				,wRemark = N'B數單 ' + @sRefNo + N' - 匯差 ' +
					CASE WHEN @sExChangeDiff > 0 THEN
					(SELECT wAgentCode FROM mAgent WHERE wAgentCodeIn = @sAgentCodeIn_ExChangeDiff) 
					ELSE @sAgentCode END
					+ N' 轉出 ' 
					+ CAST(CONVERT(real,(@sExChangeDiffAmt * abs(@sExChangeDiff) ) /10000) AS VARCHAR(50)) 		
					+ N'萬 匯差率 ' + CAST(CONVERT(real,@sExChangeDiff) AS VARCHAR(50)) + N' 本地存款 ' + CAST(CONVERT(real,@sExChangeDiffAmt/10000) AS VARCHAR(50)) + N'萬'

				,wSysRemark = N'B數單 ' + @sRefNo + N' - 匯差 ' +
					CASE WHEN @sExChangeDiff > 0 THEN
					(SELECT wAgentCode FROM mAgent WHERE wAgentCodeIn = @sAgentCodeIn_ExChangeDiff) 
					ELSE @sAgentCode END
					+ N' 轉出 ' 
					+ CAST(CONVERT(real,(@sExChangeDiffAmt * abs(@sExChangeDiff) ) /10000) AS VARCHAR(50)) 		
					+ N'萬 匯差率 ' + CAST(CONVERT(real,@sExChangeDiff) AS VARCHAR(50)) + N' 本地存款 ' + CAST(CONVERT(real,@sExChangeDiffAmt/10000) AS VARCHAR(50)) + N'萬'

				FROM dbo.eBPlayTran bt
				INNER JOIN dbo.eBPlayTranDtl btd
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
				,wCompNo = bt.wCompNo
				,wAmount = ABS(@sExChangeDiff)
				,wCurrCode = wCustCurrCode
				,wFxRate = 1
				,wFxRateToHKD = ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode),'1')
				,wRefNo = wRefNo

				,wRemark = N'B數單 ' + @sRefNo + N' - 匯差 ' + 
					CASE WHEN @sExChangeDiff > 0 THEN
					(SELECT wAgentCode FROM mAgent WHERE wAgentCodeIn = @sAgentCodeIn_ExChangeDiff) 
					ELSE @sAgentCode END 
					+ N' 存入 ' 
					+ CAST(CONVERT(real,(@sExChangeDiffAmt * abs(@sExChangeDiff) )/10000) AS VARCHAR(50)) 
					+ N'萬 匯差率 ' + CAST(CONVERT(real,@sExChangeDiff) AS VARCHAR(50)) + N' 本地存款 ' + CAST(CONVERT(real,@sExChangeDiffAmt/10000) AS VARCHAR(50)) + N'萬'

				,wSysRemark = N'B數單 ' + @sRefNo + N' - 匯差 ' + 
					CASE WHEN @sExChangeDiff > 0 THEN
					(SELECT wAgentCode FROM mAgent WHERE wAgentCodeIn = @sAgentCodeIn_ExChangeDiff) 
					ELSE @sAgentCode END 
					+ N' 存入 ' 
					+ CAST(CONVERT(real,(@sExChangeDiffAmt * abs(@sExChangeDiff) )/10000) AS VARCHAR(50)) 
					+ N'萬 匯差率 ' + CAST(CONVERT(real,@sExChangeDiff) AS VARCHAR(50)) + N' 本地存款 ' + CAST(CONVERT(real,@sExChangeDiffAmt/10000) AS VARCHAR(50)) + N'萬'

				FROM dbo.eBPlayTran bt
				INNER JOIN dbo.eBPlayTranDtl btd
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

				exec [test].[SetTransferCentre_LMF] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
  
				IF @pRtnCode > 0 BEGIN

					IF	(@sTestTransferCentreError = 'Y')
					BEGIN
						SELECT N'Error 匯差',@sXMLStr
					END

					RAISERROR (@pErrMessage, 16, 1);
				END 

			END
				 				             

			-- 存澳門
			-- 無 tick 存本地 & 韓國先會做, 存落中央賬房
			IF (@sIsStoreLocal = 'N' and @sExChangeDiffAmt > 0 AND @sGameSite = '35')
			BEGIN
			
				----------------------------------扣當地---------------------------------------------
												  --VS--
				----------------------------------存當地----------------------------------------------

				SET @sXMLStr = '';
																																																																											
				SET @sXMLStr = (SELECT																																																																											 
				(SELECT 
				wMainCompNo	= @pMainCompNo
				,wCompNo 	
				,wUpdBy	= @pUpdBy	
				,wAuthBy = 0
				,wDepositor	= @sCustomerCName
				,wCustomerRid = @sCustomerRid
				,wIDNo = ''
				,wFuncCd = 'spa.SetBPlayExchange'	
				,wAgentCodeIn

				FROM vwBPlayTranDtl
				WHERE 
					wStoreLocal > 0
					and wBPlayTranRID = @pBPlayTranRID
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
				,wCompNo = wCompNo
				,wAmount = ABS(@sExChangeDiffAmt)
				,wCurrCode = wCustCurrCode
				,wFxRate = 1
				,wFxRateToHKD = ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode),'1')
				,wRefNo = wRefNo

				,wRemark = N'B數單 ' + @sRefNo + N' - 存澳門 ' + @sAgentCode + N' 轉出 ' + CAST(CONVERT(real,@sExChangeDiffAmt / 10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
				,wSysRemark = N'B數單 ' + @sRefNo + N' - 存澳門 ' + @sAgentCode + N' 轉出 ' + CAST(CONVERT(real,@sExChangeDiffAmt / 10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
				
				FROM vwBPlayTranDtl
				WHERE 
					wStoreLocal > 0
					and wBPlayTranRID = @pBPlayTranRID
					and wSeqNo = @sSeqNo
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
				,wCompNo = wCompNo
				,wAmount = ABS(@sExChangeDiffAmt)
				,wCurrCode = wCustCurrCode
				,wFxRate = 1
				,wFxRateToHKD = ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode),'1')
				,wRefNo = wRefNo

				,wRemark = N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 存澳門  韓國11  存入 ' + CAST(CONVERT(real,@sExChangeDiffAmt /10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
				,wSysRemark = N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 存澳門  韓國11  存入 ' + CAST(CONVERT(real,@sExChangeDiffAmt /10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode

				FROM vwBPlayTranDtl
				WHERE 
					wStoreLocal > 0
					and wBPlayTranRID = @pBPlayTranRID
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

				exec [test].[SetTransferCentre_LMF] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
  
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
				,wCompNo = '95'	
				,wUpdBy	= @pUpdBy	
				,wAuthBy = 0
				,wDepositor	= @sCustomerCName
				,wCustomerRid = @sCustomerRid
				,wIDNo = ''
				,wFuncCd = 'spa.SetBPlayExchange'	
				,wAgentCodeIn

				FROM vwBPlayTranDtl
				WHERE 
					wStoreLocal > 0
					and wBPlayTranRID = @pBPlayTranRID
					and wSeqNo = @sSeqNo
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
				,wAmount = (@sExChangeDiffAmt * (SELECT wFxRate FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = 'HKD'))
				,wCurrCode = 'HKD'
				,wFxRate = 1
				,wFxRateToHKD = ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode),'1')
				,wRefNo = wRefNo

				,wRemark = N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 存澳門  韓國11  轉出 ' + CAST(CONVERT(real,(@sExChangeDiffAmt * (SELECT wFxRate FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = 'HKD')) /10000) AS VARCHAR(50)) + N'萬 HKD'
				,wSysRemark = N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 存澳門  韓國11  轉出 ' + CAST(CONVERT(real,(@sExChangeDiffAmt * (SELECT wFxRate FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = 'HKD')) /10000) AS VARCHAR(50)) + N'萬 HKD'

				FROM vwBPlayTranDtl
				WHERE 
					wStoreLocal > 0
					and wBPlayTranRID = @pBPlayTranRID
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
				,wAmount = (@sExChangeDiffAmt * (SELECT wFxRate FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = 'HKD'))
				,wCurrCode = 'HKD'
				,wFxRate = 1
				,wFxRateToHKD = ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode),'1')
				,wRefNo = wRefNo

				,wRemark = N'B數單 ' + @sRefNo + N' - 存澳門 ' + @sAgentCode + N' 存入 ' + CAST(CONVERT(real,(@sExChangeDiffAmt * (SELECT wFxRate FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = 'HKD')) /10000) AS VARCHAR(50)) + N'萬 HKD'
				,wSysRemark = N'B數單 ' + @sRefNo + N' - 存澳門 ' + @sAgentCode + N' 存入 ' + CAST(CONVERT(real,(@sExChangeDiffAmt * (SELECT wFxRate FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = 'HKD')) /10000) AS VARCHAR(50)) + N'萬 HKD'

				FROM vwBPlayTranDtl
				WHERE 
					wStoreLocal > 0
					and wBPlayTranRID = @pBPlayTranRID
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

				exec [test].[SetTransferCentre_LMF] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
  
				IF @pRtnCode > 0 BEGIN
  
					IF	(@sTestTransferCentreError = 'Y')
					BEGIN
						SELECT N'Error 存澳門2',@sXMLStr
					END
                
					RAISERROR (@pErrMessage, 16, 1);
				END 
								
			END	


		END
		ELSE
		BEGIN
			

			IF (@sIsRetruenHold > 0)
			BEGIN
			--解凍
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
			,wRemark = CASE WHEN  @sIsSecretPlay = 'Y' THEN N'解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(real,wAmount/10000) AS VARCHAR(50)) + N'萬'
					ELSE N'B數單 ' + @sRefNo + N' - 解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(real,wAmount/10000) AS VARCHAR(50)) + N'萬  結算金額:上下數' + 
						(CASE WHEN @pCapitalRealWinLoss <0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(real,@pCapitalRealWinLoss/10000)) AS VARCHAR(50)) + N'萬' END
			  
			,@sAgentCode
			,@sAgentCName
			,wCurrCode
			,''
			FROM eCapitalTran WHERE wBPlayRefNo = @sRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wCompNo = @sGameSite
		
			SET @sLoopStart = @sLoopStart + (SELECT COUNT(*) FROM eCapitalTran WHERE wBPlayRefNo = @sRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wCompNo = @sGameSite)
			END

			--回M
			/*
			存回 / 柴 / 客下 才回
			(客上即存回)
			***** 總數化萬位再回M *****
		
			*/
			IF (@sStoreLocal > 0 OR @swIsMaxIOU = 'Y' OR @pSettleRealWinLoss < 0)
			BEGIN

				IF (@swIsMaxIOU = 'Y' OR @sStoreLocal > 0 )
				BEGIN
					IF (@swIsMaxIOU = 'Y' AND @sIsRetruenHold > 0)
					BEGIN
						-- 如有凍單必可全回
						SELECT @sRtnM = Sum(wAmount) FROM eIOUTran ei WHERE 
						ei.wBPlayRefNo = @sRefNo
						AND isnull(wIsVoid,'N') = 'N'
						AND wStatus = 'O'
						AND wTranType in ('CIO','IO','SO')
					END
					ELSE
					BEGIN
						-- 交易數 加 存回
						SELECT @sRtnM = SUM(wTranAmt) FROM #TmpSettleData WHERE wTranAgentCodeIn = @sAgentCodeIn
						SET @sRtnM = ROUND(isnull(@sRtnM,0) + isnull(@sStoreLocal,0),-4,1)
					END
				END
				ELSE
				BEGIN
					-- 如只有客下只用交易收回
					SELECT @sRtnM = SUM(wTranAmt) FROM #TmpSettleData WHERE wTranAgentCodeIn = @sAgentCodeIn
					SET @sRtnM = ROUND(@sRtnM,-4,1)
				END

				--Check More than one (加彩)
				INSERT INTO #TmpIOULst
				(RowID,wRefNo,wAmount)
				SELECT 
				RowID,wRefNo,wAmount-wTotSetAmt
				FROM eIOUTran WHERE wBPlayRefNo = @sRefNo 
				AND isnull(wIsVoid,'N') = 'N'
				AND wStatus = 'O'
				AND wTranType in ('CIO','IO','SO')	
							
				--Correct Rtn Amt
				UPDATE #TmpIOULst SET 
				@sIOUCount = @sIOUCount + wAmount,
				wRtnAmt = CASE WHEN @sRtnM > @sIOUCount THEN wAmount ELSE @sRtnM - (@sIOUCount - wAmount) END
						
				--Update NewID
				UPDATE #TmpIOULst SET
				wNewRowID = @sLoopStart - 1 ,
				@sLoopStart = @sLoopStart + 1
				WHERE wRtnAmt > 0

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
				,wRtnAmt
				,CASE WHEN  @sIsSecretPlay = 'Y' THEN '' ELSE N'B數單 ' + @sRefNo + ' - ' END + @sAgentCode + N' 回M單 ' + tmp.wRefNo + ' ' + CAST(CONVERT(real,wRtnAmt/10000) AS VARCHAR(50)) + N'萬, 餘 ' + CAST(CONVERT(real,(tmp.wAmount - wRtnAmt)/10000) AS VARCHAR(50)) + N'萬'
				,@sAgentCode
				,@sAgentCName
				,wCurrCode
				,''
				FROM eIOUTran iou
					INNER JOIN #TmpIOULst tmp ON iou.RowID = tmp.RowID				
				WHERE wRtnAmt > 0

			END

			SET @sExChangeDiffAmt = isnull(@sStoreLocal,0) - isnull(@sIOUCount,0) - (SELECT isnull(SUM(wTranAmt),0) FROM #TmpSettleData WHERE wType = 'CAPITAL' AND wRecAgentCodeIn = @sAgentCodeIn)

			-- 匯差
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
				,N'B數單 ' + @sRefNo + N' - 匯差  海匯1 ' + CASE WHEN @sExChangeDiff < 0 THEN N' 存入 ' ELSE N' 轉出 ' END + CAST(CONVERT(real,(@sExChangeDiffAmt * abs(@sExChangeDiff) ) /10000) AS VARCHAR(50)) 
				+ N'萬 匯差率' + CAST(CONVERT(real,@sExChangeDiff) AS VARCHAR(50)) + N' 本地存款 ' + CAST(CONVERT(real,@sExChangeDiffAmt/10000) AS VARCHAR(50)) + N'萬'
				,N'海匯1'
				,N'海匯1'
				,@sSettleCurrCode
				,''
				SET @sLoopStart = @sLoopStart + 1
			
			END

			-- 存澳門
			IF (@sIsStoreLocal = 'N' and @sExChangeDiffAmt > 0 AND @sGameSite = '35')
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
				,@sAgentCodeIn11_KoreaExChange
				,@sExChangeDiffAmt
				,N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 存澳門  韓國11  存入 ' + CAST(CONVERT(real,@sExChangeDiffAmt /10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
				,N'韓國11'
				,N'韓國11'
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
				,@sAgentCodeIn11_KoreaExChange
				,@sExChangeDiffAmt * (SELECT wFxRate FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = 'HKD')
				,N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 存澳門  韓國11  轉出 ' + CAST(CONVERT(real,(@sExChangeDiffAmt * (SELECT wFxRate FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = 'HKD')) /10000) AS VARCHAR(50)) + N'萬 HKD' 
				,N'韓國11'
				,N'韓國11'
				,'HKD'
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
				,@sExChangeDiffAmt * (SELECT wFxRate FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = 'HKD')
				,N'B數單 ' + @sRefNo + N' - 存澳門 ' + @sAgentCode + N' 存入 ' + CAST(CONVERT(real,(@sExChangeDiffAmt * (SELECT wFxRate FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = 'HKD')) /10000) AS VARCHAR(50)) + N'萬 HKD' 
				,@sAgentCode
				,@sAgentCName
				,'HKD'
				,''
				SET @sLoopStart = @sLoopStart + 1
			
			END

		-- Insert to table keep log
		UPDATE eBPlayExchangeLog SET wStatus ='T' where wBPlayRefNo = @sRefNo

	
		INSERT INTO dbo.eBPlayExchangeLog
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
			wCurrCode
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
		FROM #ResulteChipTran
				
		END

	IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
    
		IF @sTestTransferCentre = 'Y' OR @sTestTransferCentreError = 'Y'
		BEGIN
			ROLLBACK;
		END
		ELSE
		BEGIN
			ROLLBACK
			--COMMIT
		END
     
	END

END
		
END TRY
BEGIN CATCH 
	    
	DECLARE @sA NVARCHAR(50);
	SET @sA = CAST(@@trancount AS NVARCHAR(10)) + ':' + CAST(XACT_STATE() AS NVARCHAR(10));
	IF XACT_STATE() != 0 AND @@trancount > 0 BEGIN
        ROLLBACK;
	END

	DECLARE @vLogInfo NVARCHAR(MAX), @sProc NVARCHAR(100)
	DECLARE @sRtnCodeLog INT;
	DECLARE @sErrMessageLog NVARCHAR(MAX)
	SET @vLogInfo = '<SessionInfo: BPlay ExChange>'
    SELECT @sProc = OBJECT_NAME(@@PROCID)
	SET @pRtnCode = -1;
	SET @pErrMessage = 'UNHANDLED_EXCEPTION';
		
	EXEC spa.WriteErrorLog @sGameSite, @sGameSite, @sProc, @vLogInfo, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	SET @pErrMessage += 'LOG: ' + CAST(@sRtnCodeLog AS NVARCHAR(5)) + @sErrMessageLog
    
END CATCH		
	
		--SELECT RowID,
		--	wTranType,
		--	wAgentCodeIn,
		--	wCashChip,
		--	wRemark,
		--	wAgentCode,
		--	wCName,
		--	wCurrCode,
		--	wGUID
		--FROM #ResulteChipTran

		SELECT wSeqNo AS RowID
			,wTranType
			,wAgentCodeIn
			,wCashChip
			,wRemark
			,wAgentCode
			,wCName
			,wCurrCode      
			,wGuidGen AS  wGUID
		FROM eBPlayExchangeLog
		WHERE wBPlayRefNo = (SELECT tOP 1 wRefNo FROM eBPlayTran WHERE RowID = @pBPlayTranRID)
		AND wStatus = 'A'


		if object_id('tempdb..#ResulteChipTran') is not null
		drop table #ResulteChipTran
		if object_id('tempdb..#TmpSettleData') is not null
		drop table #TmpSettleData
		if object_id('tempdb..#TmpCteSettleData') is not null
		drop table #TmpCteSettleData
		if object_id('tempdb..#ExchangeMapping') is not null
		drop table #ExchangeMapping
		if object_id('tempdb..#TmpIOULst') is not null
		drop table #TmpIOULst
			

END



GO
