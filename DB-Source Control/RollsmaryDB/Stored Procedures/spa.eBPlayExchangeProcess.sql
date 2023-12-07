SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- SP for Update back settle Amount to AGENT / COMP / Participant
CREATE PROCEDURE [spa].[eBPlayExchangeProcess]
	@pBPlayTranRID bigint,
	@pUpdBy BIGINT, 
	@pRunInsert char(1) = 'N',
	@pRtnCode int output,
	@pErrMessage nvarchar(2000) output,
	@pMainCompNo int

	/*
		-- for Preview
		Declare @sRtnCode int, @sErrMessage nvarchar(2000)
		exec [spa].[eBPlayExchangeProcess] '303',1000000124,'N',@sRtnCode output,@sErrMessage output,10
		Select @sRtnCode,@sErrMessage
		exec [spa].[eBPlayExchangeProcess] '118',1000000124,'N',@sRtnCode output,@sErrMessage output,10
		Select @sRtnCode,@sErrMessage

		-- for insert
		Declare @sRtnCode int, @sErrMessage nvarchar(2000)
		exec [spa].[eBPlayExchangeProcess] '117',1000000124,'Y',@sRtnCode output,@sErrMessage output,10
		Select @sRtnCode,@sErrMessage

		-- For Checking
		Select * from eChipTran where wRefNo = 'BTA00292' --and wAgentCodeIn = '1000048719'
		Select * from eCapitalTran where wBPlayRefNo = 'BTA00292'
		Select * from eIOUTran where wBPlayRefNo = 'BTA00292'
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
--);

--select * from @ResulteChipTran
--return
DECLARE @sGuid AS varchar(30) = dbo.fnGetGuid(@pMainCompNo, 'BEP')--FORMAT( DATEADD(HOUR,8,GETUTCDATE()),'yyyyMMddHHmmssfff')

 
CREATE TABLE #ResulteChipTran
(
	RowID int primary key
	,wTranType varchar(2)
	,wAgentCodeIn varchar(14)
	,wCashChip numeric(18,4)
	,wRemark nvarchar(1000)
	,wAgentCode nvarchar(20)
	,wCName nvarchar(30)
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
RowID BIGINT PRIMARY KEY 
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
	FROM eBPlayExchangeLog
	WHERE wBPlayRefNo = (SELECT tOP 1 wRefNo FROM eBPlayTran WHERE RowID = @pBPlayTranRID)
	AND wStatus = 'A'
	SET @pRtnCode = 2
	SET @pErrMessage = 'Already Exchange'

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
*/

--Table for MAPPING AgentCodeIn
------------------------
--*** 客上 FM > TO ***--
--*** 客下 TO > FM ***--
------------------------
Create table #ExchangeMapping 
    (
		wRowId int identity(1,1) primary key,
		wAccountDesc NVARCHAR(30),												-- Desc
		wTranAgentCodeIn VARCHAR(14),											-- Account
		wRecAgentCodeIn VARCHAR(14),											-- Rec Account for display
		wMonth VARCHAR(30),														-- for check 單月雙月
		wRole VARCHAR(20),														-- AGENT / PARTICIPANT / COMP
		wType VARCHAR(20),														-- CAPITAL / COMMISSION / FREE_COMM
		wFmTo CHAR(1),															-- From / To		
		wLineGrp NVARCHAR(10) DEFAULT '',
		wCapitalType VARCHAR(10) DEFAULT ',C,I,CM,',							-- C = CASH,I = MARKER, CM = 現金M      ----M = 月息, S = 股本
		wLocation VARCHAR(100) DEFAULT 'macau,korea,philippines,vietnam',		-- Special Check 不同地區不同存卡
		wSpecialAgentCodeIn VARCHAR(14) DEFAULT '',								--Special Agent AA840 - 9000013335
		wWinLossCheck VARCHAR(3) DEFAULT 'W,L',									-- W = 客上 L = 客下
		wPlayType varchar(10) DEFAULT '',										-- LIVE, TEL
		wChipCode varchar(50) DEFAULT '',
		wCurrCode varchar(50) DEFAULT ''
	);

DECLARE
@sAllMonth varchar(30) = ',1,2,3,4,5,6,7,8,9,10,11,12,',
@sNonBimonthly varchar(30) = ',1,3,5,7,9,11,',
@sBimonthly varchar(30) = ',2,4,6,8,10,12,',
@sManilaCompNo varchar(50) = (Select convert(varchar(5),wCompNo)+',' as 'data()' FROM  dbo.fnGetCompRollMode() WHERE wLocation='manila' FOR XML PATH('')),
@sIsAllSelectModeCompNo varchar(50) = (Select convert(varchar(5),wCompNo)+',' as 'data()' FROM  dbo.fnGetCompRollMode() WHERE wAllSelectMode='1' FOR XML PATH(''));


DECLARE 
@sAgentCodeIn VARCHAR(14) = '',
@sAgentCode NVARCHAR(20) = '',
@sAgentCName NVARCHAR(100) = '',
@sAgentCodeInAgent VARCHAR(14) = 'AGENT',	
@sAgentCodeInAgentParticipant VARCHAR(14) = '',																							--Participant


@sAgentCodeIn1_WL_Agent VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_CARD01'),						--橙1
@sAgentCodeIn2_WL_Agent VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_CARD02'),						--橙2
@sAgentCodeIn3_WL_AgentV_IOU VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_CARD03'),					--橙3
@sAgentCodeIn4_WL_Share VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_CARD04'),						--橙4
@sAgentCodeIn5_WL_Operate VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_CARD05'),						--橙5
@sAgentCodeIn6_WL_Comp VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_CARD06'),						--橙6
@sAgentCodeIn7_Comm_Comp VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_CARD07'),						--橙7
@sAgentCodeIn8_WL_AgentQ_IOU VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_CARD08'),					--橙8
@sAgentCodeIn9_WL_Agent_Korea VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_CARD09'),					--橙9
@sAgentCodeIn10_WL_Agent VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_CARD10'),						--橙10
@sAgentCodeIn11_KoreaExChange VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_CARD11'),					--韓國11
@sAgentCodeInB_Comm VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_CARD_BCOMM'),						--偷食B佣
@sAgentCodeIn_ExChangeDiff VARCHAR(14) = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_EXCHANGE_CARD_EXDIFF'),				--海匯1
@sAgentCodeIn_AA840 VARCHAR(14) = (Select top 1 wAgentCodeIn from mAgent where (wAgentCode = 'AA840' or wAgentCode_Src = 'AA840' or wAgentCode_Old = 'AA840') and wType = 'AGENT')  						--AA840

DECLARE
@sRefNo VARCHAR(20)
,@pSettleRealWinLoss NUMERIC(18,4)			-- Agent win loss
,@pCapitalRealWinLoss NUMERIC(18,4)			-- 上下數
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
	
--馬尼拉公司佔成月結佣金
SELECT @sAgentCodeInAgent = @sAgentCodeInB_Comm
FROM vwBPlayTranDtl bpd 
where @sManilaCompNo LIKE '%' + CAST(bpd.wCompNo as varchar(5)) + '%' 
	and bpd.wBPlayTranRID = @pBPlayTranRID -- #2

-- Update Agent and Participant Account
SELECT 
@sAgentCode = ma.wAgentCode,
@sAgentCName = ma.wCName,
@sAgentCodeInAgent = CASE WHEN wRatio + wShareRatio > 0 THEN @sAgentCodeInAgent ELSE @sAgentCodeInB_Comm END, --CHECK 偷食
@sRefNo = bpd.wRefNo, -- Get RefNo
@sStoreLocal = bpd.wStoreLocal,
@swIsMaxIOU = bpd.wIsMaxIOU,
@sIsStoreLocal = bpd.wIsStoreLocal,
@sSettleCurrCode = bpd.wSettleCurrCode,
@sGameSite = bpd.wGameSite,
@sRolling = bpd.wRolling,
@sPaySettle = bpd.wAgentPaySettle,
@sIsSecretPlay = bpd.wIsSecretPlay
FROM vwBPlayTranDtl bpd 
INNER JOIN eBPlayTranAgent bpa  
ON bpd.wBPlayTranRID = bpa.wBPlayTranRID
AND bpd.wAgentCodeIn = bpa.wAgentCodeIn
INNER JOIN mAgent ma ON bpa.wAgentCodeIn = ma.wAgentCodeIn
WHERE bpd.wBPlayTranRID = @pBPlayTranRID 

--股東
SELECT 
@sAgentCodeInAgentParticipant = bpa.wAgentCodeIn,
@sIsManilaCompPayComm = CASE WHEN wRatio + wShareRatio > 0 and wRatio = 50 and @sAgentCodeInAgent = @sAgentCodeInB_Comm THEN 'Y' ELSE 'N' END --CHECK 偷食時, 公司是否要俾佣金 (#4)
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

--Special Replace 公司>營運
IF ((Select Count(*) from eBPlayTranAgent where wBPlayTranRID= @pBPlayTranRID and ((wRatio + wShareRatio) > 0) and wParticipantType = 'Operate')  > 0)
BEGIN
	Set @sAgentCodeIn6_WL_Comp = @sAgentCodeIn5_WL_Operate
	Set @sAgentCodeIn7_Comm_Comp = @sAgentCodeIn5_WL_Operate
END

--Insert Mapping Data
-----代理出佣金-----
--公司 > 代理
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn)values(N'橙7',@sAgentCodeIn7_Comm_Comp,@sAllMonth,'COMP','COMMISSION','F',@sAgentCodeInAgent)
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn)values(N'代理',@sAgentCodeInAgent,@sAllMonth,'COMP','COMMISSION','T',@sAgentCodeIn7_Comm_Comp)

--股東 > 代理
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn)values(N'股東',@sAgentCodeInAgentParticipant,@sAllMonth,'PARTICIPANT','COMMISSION','F',@sAgentCodeInAgent)
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn)values(N'代理',@sAgentCodeInAgent,@sAllMonth,'PARTICIPANT','COMMISSION','T',@sAgentCodeInAgentParticipant)

-----客上下-----
--		代理 > 公司 = 代理AC > 橙1,2
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn)values(N'代理',@sAgentCodeIn,@sNonBimonthly,'AGENT','CAPITAL','F',@sAgentCodeIn1_WL_Agent)
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn)values(N'代理',@sAgentCodeIn,@sBimonthly,'AGENT','CAPITAL','F',@sAgentCodeIn2_WL_Agent)

INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn)values(N'橙1',@sAgentCodeIn1_WL_Agent,@sNonBimonthly,'AGENT','CAPITAL','T',@sAgentCodeIn)
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn)values(N'橙2',@sAgentCodeIn2_WL_Agent,@sBimonthly,'AGENT','CAPITAL','T',@sAgentCodeIn)

-----------------------------------------------------------

--	普通佔成
--		公司 > 公司 = 橙6 > 橙1,2
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn)values(N'橙6',@sAgentCodeIn6_WL_Comp,@sNonBimonthly,'COMP','CAPITAL','F',@sAgentCodeIn1_WL_Agent)
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn)values(N'橙6',@sAgentCodeIn6_WL_Comp,@sBimonthly,'COMP','CAPITAL','F',@sAgentCodeIn2_WL_Agent)

INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn)values(N'橙1',@sAgentCodeIn1_WL_Agent,@sNonBimonthly,'COMP','CAPITAL','T',@sAgentCodeIn6_WL_Comp)
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn)values(N'橙2',@sAgentCodeIn2_WL_Agent,@sBimonthly,'COMP','CAPITAL','T',@sAgentCodeIn6_WL_Comp)

--	免佣佔成
--		公司 > 公司 = 橙6 > 橙4
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn)values(N'橙6',@sAgentCodeIn6_WL_Comp,@sAllMonth,'COMP','FREE_COMM','F',@sAgentCodeIn4_WL_Share)
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn)values(N'橙4',@sAgentCodeIn4_WL_Share,@sAllMonth,'COMP','FREE_COMM','T',@sAgentCodeIn6_WL_Comp)

--沒有股東佔成
IF (@sAgentCodeInAgentParticipant != '')
BEGIN
--	普通佔成
--		股東 > 公司 = 股東AC > 橙1,2
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn)values(N'股東',@sAgentCodeInAgentParticipant,@sNonBimonthly,'PARTICIPANT','CAPITAL','F',@sAgentCodeIn1_WL_Agent)
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn)values(N'股東',@sAgentCodeInAgentParticipant,@sBimonthly,'PARTICIPANT','CAPITAL','F',@sAgentCodeIn2_WL_Agent)

INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn)values(N'橙1',@sAgentCodeIn1_WL_Agent,@sNonBimonthly,'PARTICIPANT','CAPITAL','T',@sAgentCodeInAgentParticipant)
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn)values(N'橙2',@sAgentCodeIn2_WL_Agent,@sBimonthly,'PARTICIPANT','CAPITAL','T',@sAgentCodeInAgentParticipant)

--	免佣佔成
--		股東 > 公司 = 股東AC > 橙4
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn)values(N'股東',@sAgentCodeInAgentParticipant,@sAllMonth,'PARTICIPANT','FREE_COMM','F',@sAgentCodeIn4_WL_Share)
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn)values(N'橙4',@sAgentCodeIn4_WL_Share,@sAllMonth,'PARTICIPANT','FREE_COMM','T',@sAgentCodeInAgentParticipant)
END

------**** Special for V Line Marker ****  macau--------------
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wLineGrp,wRecAgentCodeIn,wCapitalType,wLocation)values(N'橙7',@sAgentCodeIn7_Comm_Comp,@sAllMonth,'COMP','COMMISSION','F','V',@sAgentCodeInAgent,',I,CM,','macau')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wLineGrp,wRecAgentCodeIn,wCapitalType,wLocation)values(N'代理',@sAgentCodeInAgent,@sAllMonth,'COMP','COMMISSION','T','V',@sAgentCodeIn7_Comm_Comp,',I,CM,','macau')

INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wLineGrp,wRecAgentCodeIn,wCapitalType,wLocation)values(N'橙3',@sAgentCodeIn3_WL_AgentV_IOU,@sAllMonth,'COMP','CAPITAL','F','V',@sAgentCodeIn4_WL_Share,',I,CM,','macau')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wLineGrp,wRecAgentCodeIn,wCapitalType,wLocation)values(N'橙4',@sAgentCodeIn4_WL_Share,@sAllMonth,'COMP','CAPITAL','T','V',@sAgentCodeIn3_WL_AgentV_IOU,',I,CM,','macau')

INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wLineGrp,wRecAgentCodeIn,wCapitalType,wLocation)values(N'橙3',@sAgentCodeIn3_WL_AgentV_IOU,@sAllMonth,'COMP','FREE_COMM','F','V',@sAgentCodeIn4_WL_Share,',I,CM,','macau')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wLineGrp,wRecAgentCodeIn,wCapitalType,wLocation)values(N'橙4',@sAgentCodeIn4_WL_Share,@sAllMonth,'COMP','FREE_COMM','T','V',@sAgentCodeIn3_WL_AgentV_IOU,',I,CM,','macau')

------**** Special for V Line ****  korea / philippines--------------
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wLineGrp,wRecAgentCodeIn,wLocation)values(N'橙7',@sAgentCodeIn7_Comm_Comp,@sAllMonth,'COMP','COMMISSION','F','V',@sAgentCodeInAgent,'korea,philippines')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wLineGrp,wRecAgentCodeIn,wLocation)values(N'代理',@sAgentCodeInAgent,@sAllMonth,'COMP','COMMISSION','T','V',@sAgentCodeIn7_Comm_Comp,'korea,philippines')

INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wLineGrp,wRecAgentCodeIn,wLocation)values(N'橙3',@sAgentCodeIn3_WL_AgentV_IOU,@sAllMonth,'COMP','CAPITAL','F','V',@sAgentCodeIn1_WL_Agent,'korea,philippines')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wLineGrp,wRecAgentCodeIn,wLocation)values(N'橙1',@sAgentCodeIn1_WL_Agent,@sAllMonth,'COMP','CAPITAL','T','V',@sAgentCodeIn3_WL_AgentV_IOU,'korea,philippines')

INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wLineGrp,wRecAgentCodeIn,wLocation)values(N'橙3',@sAgentCodeIn3_WL_AgentV_IOU,@sAllMonth,'COMP','FREE_COMM','F','V',@sAgentCodeIn1_WL_Agent,'korea,philippines')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wLineGrp,wRecAgentCodeIn,wLocation)values(N'橙1',@sAgentCodeIn1_WL_Agent,@sAllMonth,'COMP','FREE_COMM','T','V',@sAgentCodeIn3_WL_AgentV_IOU,'korea,philippines')

------**** Special for V Line ****  korea / philippines--------------客上下
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLineGrp,wLocation)values(N'代理',@sAgentCodeInAgent,@sAllMonth,'AGENT','CAPITAL','F',@sAgentCodeIn1_WL_Agent,'V','korea,philippines')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLineGrp,wLocation)values(N'橙1',@sAgentCodeIn1_WL_Agent,@sAllMonth,'AGENT','CAPITAL','T',@sAgentCodeInAgent,'V','korea,philippines')

------**** Special for Q Line Marker ****  macau--------------
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wLineGrp,wRecAgentCodeIn,wCapitalType,wLocation)values(N'橙7',@sAgentCodeIn7_Comm_Comp,@sAllMonth,'COMP','COMMISSION','F','Q',@sAgentCodeInAgent,',I,CM,','macau')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wLineGrp,wRecAgentCodeIn,wCapitalType,wLocation)values(N'代理',@sAgentCodeInAgent,@sAllMonth,'COMP','COMMISSION','T','Q',@sAgentCodeIn7_Comm_Comp,',I,CM,','macau')

INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wLineGrp,wRecAgentCodeIn,wCapitalType,wLocation)values(N'橙8',@sAgentCodeIn8_WL_AgentQ_IOU,@sAllMonth,'COMP','CAPITAL','F','Q',@sAgentCodeIn4_WL_Share,',I,CM,','macau')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wLineGrp,wRecAgentCodeIn,wCapitalType,wLocation)values(N'橙4',@sAgentCodeIn4_WL_Share,@sAllMonth,'COMP','CAPITAL','T','Q',@sAgentCodeIn8_WL_AgentQ_IOU,',I,CM,','macau')

INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wLineGrp,wRecAgentCodeIn,wCapitalType,wLocation)values(N'橙8',@sAgentCodeIn8_WL_AgentQ_IOU,@sAllMonth,'COMP','FREE_COMM','F','Q',@sAgentCodeIn4_WL_Share,',I,CM,','macau')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wLineGrp,wRecAgentCodeIn,wCapitalType,wLocation)values(N'橙4',@sAgentCodeIn4_WL_Share,@sAllMonth,'COMP','FREE_COMM','T','Q',@sAgentCodeIn8_WL_AgentQ_IOU,',I,CM,','macau')

------**** Special for Q Line Marker ****  korea / philippines--------------
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wLineGrp,wRecAgentCodeIn,wLocation)values(N'橙7',@sAgentCodeIn7_Comm_Comp,@sAllMonth,'COMP','COMMISSION','F','Q',@sAgentCodeInAgent,'korea,philippines')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wLineGrp,wRecAgentCodeIn,wLocation)values(N'代理',@sAgentCodeInAgent,@sAllMonth,'COMP','COMMISSION','T','Q',@sAgentCodeIn7_Comm_Comp,'korea,philippines')

INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wLineGrp,wRecAgentCodeIn,wLocation)values(N'橙8',@sAgentCodeIn8_WL_AgentQ_IOU,@sAllMonth,'COMP','CAPITAL','F','Q',@sAgentCodeIn4_WL_Share,'korea,philippines')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wLineGrp,wRecAgentCodeIn,wLocation)values(N'橙4',@sAgentCodeIn4_WL_Share,@sAllMonth,'COMP','CAPITAL','T','Q',@sAgentCodeIn8_WL_AgentQ_IOU,'korea,philippines')

INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wLineGrp,wRecAgentCodeIn,wLocation)values(N'橙8',@sAgentCodeIn8_WL_AgentQ_IOU,@sAllMonth,'COMP','FREE_COMM','F','Q',@sAgentCodeIn4_WL_Share,'korea,philippines')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wLineGrp,wRecAgentCodeIn,wLocation)values(N'橙4',@sAgentCodeIn4_WL_Share,@sAllMonth,'COMP','FREE_COMM','T','Q',@sAgentCodeIn8_WL_AgentQ_IOU,'korea,philippines')

------**** Special for Q Line ****  korea / philippines--------------客上下
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLineGrp,wLocation)values(N'代理',@sAgentCodeInAgent,@sAllMonth,'AGENT','CAPITAL','F',@sAgentCodeIn1_WL_Agent,'Q','korea,philippines')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLineGrp,wLocation)values(N'橙1',@sAgentCodeIn1_WL_Agent,@sAllMonth,'AGENT','CAPITAL','T',@sAgentCodeInAgent,'Q','korea,philippines')

------**** Special for aa840 ****  korea --------------
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wSpecialAgentCodeIn,wRecAgentCodeIn,wLocation)values(N'橙7',@sAgentCodeIn7_Comm_Comp,@sAllMonth,'COMP','COMMISSION','F',@sAgentCodeIn_AA840,@sAgentCodeInAgent,'korea')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wSpecialAgentCodeIn,wRecAgentCodeIn,wLocation)values(N'代理',@sAgentCodeInAgent,@sAllMonth,'COMP','COMMISSION','T',@sAgentCodeIn_AA840,@sAgentCodeIn7_Comm_Comp,'korea')

INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wSpecialAgentCodeIn,wRecAgentCodeIn,wLocation)values(N'橙9',@sAgentCodeIn9_WL_Agent_Korea,@sAllMonth,'COMP','CAPITAL','F',@sAgentCodeIn_AA840,@sAgentCodeIn4_WL_Share,'korea')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wSpecialAgentCodeIn,wRecAgentCodeIn,wLocation)values(N'橙4',@sAgentCodeIn4_WL_Share,@sAllMonth,'COMP','CAPITAL','T',@sAgentCodeIn_AA840,@sAgentCodeIn9_WL_Agent_Korea,'korea')

INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wSpecialAgentCodeIn,wRecAgentCodeIn,wLocation)values(N'橙9',@sAgentCodeIn9_WL_Agent_Korea,@sAllMonth,'COMP','FREE_COMM','F',@sAgentCodeIn_AA840,@sAgentCodeIn4_WL_Share,'korea')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wSpecialAgentCodeIn,wRecAgentCodeIn,wLocation)values(N'橙4',@sAgentCodeIn4_WL_Share,@sAllMonth,'COMP','FREE_COMM','T',@sAgentCodeIn_AA840,@sAgentCodeIn9_WL_Agent_Korea,'korea')

------**** Special for aa840 ****  korea -------------------客上
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wSpecialAgentCodeIn,wLocation,wWinLossCheck)values(N'橙9',@sAgentCodeIn9_WL_Agent_Korea,@sAllMonth,'AGENT','CAPITAL','F',@sAgentCodeIn1_WL_Agent,@sAgentCodeIn_AA840,'korea','W')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wSpecialAgentCodeIn,wLocation,wWinLossCheck)values(N'橙1',@sAgentCodeIn1_WL_Agent,@sAllMonth,'AGENT','CAPITAL','T',@sAgentCodeIn9_WL_Agent_Korea,@sAgentCodeIn_AA840,'korea','W')

------**** Special for aa840 ****  korea -------------------客下
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wSpecialAgentCodeIn,wLocation,wWinLossCheck)values(N'代理',@sAgentCodeInAgent,@sAllMonth,'AGENT','CAPITAL','F',@sAgentCodeIn1_WL_Agent,@sAgentCodeIn_AA840,'korea','L')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wSpecialAgentCodeIn,wLocation,wWinLossCheck)values(N'橙1',@sAgentCodeIn1_WL_Agent,@sAllMonth,'AGENT','CAPITAL','T',@sAgentCodeInAgent,@sAgentCodeIn_AA840,'korea','L')


------**** Special for C Line ****  philippines--------------
--		(橙10) > 橙1
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wLineGrp,wRecAgentCodeIn,wLocation)values(N'股東',@sAgentCodeInAgentParticipant ,@sAllMonth,'PARTICIPANT','COMMISSION','F','C',@sAgentCodeInAgent,'philippines')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wLineGrp,wRecAgentCodeIn,wLocation)values(N'B佣|代理',@sAgentCodeInAgent,@sAllMonth,'PARTICIPANT','COMMISSION','T','C',@sAgentCodeInAgentParticipant,'philippines')

INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wLineGrp,wRecAgentCodeIn,wLocation)values(N'橙10',@sAgentCodeIn10_WL_Agent ,@sAllMonth,'COMP','COMMISSION','F','C',@sAgentCodeInAgent,'philippines')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wLineGrp,wRecAgentCodeIn,wLocation)values(N'B佣|代理',@sAgentCodeInAgent,@sAllMonth,'COMP','COMMISSION','T','C',@sAgentCodeIn7_Comm_Comp,'philippines')

------**** Special for 馬尼拉 ****  philippines--------------
--		普通佔成
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLocation,wChipCode,wCurrCode)values(N'股東',@sAgentCodeInAgentParticipant,@sAllMonth,'PARTICIPANT','CAPITAL','F',@sAgentCodeIn1_WL_Agent,'manila,philippines',',HKD,PHP,PHPA,PHPB,CNYB,','CNY,PHP,HKD')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLocation,wChipCode,wCurrCode)values(N'橙1',@sAgentCodeIn1_WL_Agent,@sAllMonth,'PARTICIPANT','CAPITAL','T',@sAgentCodeInAgentParticipant,'manila,philippines',',HKD,PHP,PHPA,PHPB,CNYB,','CNY,PHP,HKD')

INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLocation,wChipCode,wCurrCode)values(N'橙6',@sAgentCodeIn6_WL_Comp,@sAllMonth,'COMP','CAPITAL','F',@sAgentCodeIn1_WL_Agent,'manila,philippines',',HKD,PHP,PHPA,PHPB,CNYB,','CNY,PHP,HKD')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLocation,wChipCode,wCurrCode)values(N'橙1',@sAgentCodeIn1_WL_Agent,@sAllMonth,'COMP','CAPITAL','T',@sAgentCodeIn6_WL_Comp,'manila,philippines',',HKD,PHP,PHPA,PHPB,CNYB,','CNY,PHP,HKD')

INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLocation,wChipCode,wCurrCode)values(N'代理',@sAgentCodeIn,@sAllMonth,'AGENT','CAPITAL','F',@sAgentCodeIn1_WL_Agent,'manila,philippines',',HKD,PHP,PHPA,PHPB,CNYB,','CNY,PHP,HKD')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLocation,wChipCode,wCurrCode)values(N'橙1',@sAgentCodeIn1_WL_Agent,@sAllMonth,'AGENT','CAPITAL','T',@sAgentCodeIn,'manila,philippines',',HKD,PHP,PHPA,PHPB,CNYB,','CNY,PHP,HKD')

--		免佣佔成
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLocation,wChipCode,wCurrCode)values(N'股東',@sAgentCodeInAgentParticipant,@sAllMonth,'PARTICIPANT','FREE_COMM','F',@sAgentCodeIn4_WL_Share,'manila,philippines',',HKD,PHP,PHPA,PHPB,CNYB,','CNY,PHP,HKD')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLocation,wChipCode,wCurrCode)values(N'橙4',@sAgentCodeIn4_WL_Share,@sAllMonth,'PARTICIPANT','FREE_COMM','T',@sAgentCodeInAgentParticipant,'manila,philippines',',HKD,PHP,PHPA,PHPB,CNYB,','CNY,PHP,HKD')

INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLocation,wChipCode,wCurrCode)values(N'橙6',@sAgentCodeIn6_WL_Comp,@sAllMonth,'COMP','FREE_COMM','F',@sAgentCodeIn4_WL_Share,'manila,philippines',',HKD,PHP,PHPA,PHPB,CNYB,','CNY,PHP,HKD')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLocation,wChipCode,wCurrCode)values(N'橙4',@sAgentCodeIn4_WL_Share,@sAllMonth,'COMP','FREE_COMM','T',@sAgentCodeIn6_WL_Comp,'manila,philippines',',HKD,PHP,PHPA,PHPB,CNYB,','CNY,PHP,HKD')

--		佣金
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLocation,wChipCode,wCurrCode)values(N'股東',@sAgentCodeInAgentParticipant,@sAllMonth,'PARTICIPANT','COMMISSION','F',@sAgentCodeInAgent,'manila,philippines',',HKD,PHP,PHPA,PHPB,CNYB,','CNY,PHP,HKD')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLocation,wChipCode,wCurrCode)values(N'B佣|代理',@sAgentCodeInAgent,@sAllMonth,'PARTICIPANT','COMMISSION','T',@sAgentCodeInAgentParticipant,'manila,philippines',',HKD,PHP,PHPA,PHPB,CNYB,','CNY,PHP,HKD')

INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLocation,wChipCode,wCurrCode)values(N'橙7',@sAgentCodeIn7_Comm_Comp,@sAllMonth,'COMP','COMMISSION','F',@sAgentCodeInAgent,'manila,philippines',',HKD,PHP,PHPA,PHPB,CNYB,','CNY,PHP,HKD')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLocation,wChipCode,wCurrCode)values(N'B佣|代理',@sAgentCodeInAgent,@sAllMonth,'COMP','COMMISSION','T',@sAgentCodeIn7_Comm_Comp,'manila,philippines',',HKD,PHP,PHPA,PHPB,CNYB,','CNY,PHP,HKD')

--Special for Line C 馬尼拉

INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLocation,wChipCode,wCurrCode,wLineGrp)values(N'橙10',@sAgentCodeIn10_WL_Agent,@sAllMonth,'PARTICIPANT','CAPITAL','F',@sAgentCodeIn1_WL_Agent,'manila,philippines',',HKD,PHP,PHPA,PHPB,CNYB,','CNY,PHP,HKD','C')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLocation,wChipCode,wCurrCode,wLineGrp)values(N'橙1',@sAgentCodeIn1_WL_Agent,@sAllMonth,'PARTICIPANT','CAPITAL','T',@sAgentCodeIn10_WL_Agent,'manila,philippines',',HKD,PHP,PHPA,PHPB,CNYB,','CNY,PHP,HKD','C')

INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLocation,wChipCode,wCurrCode,wLineGrp)values(N'橙6',@sAgentCodeIn6_WL_Comp,@sAllMonth,'COMP','CAPITAL','F',@sAgentCodeIn1_WL_Agent,'manila,philippines',',HKD,PHP,PHPA,PHPB,CNYB,','CNY,PHP,HKD','C')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLocation,wChipCode,wCurrCode,wLineGrp)values(N'橙1',@sAgentCodeIn1_WL_Agent,@sAllMonth,'COMP','CAPITAL','T',@sAgentCodeIn6_WL_Comp,'manila,philippines',',HKD,PHP,PHPA,PHPB,CNYB,','CNY,PHP,HKD','C')

INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLocation,wChipCode,wCurrCode,wLineGrp)values(N'代理',@sAgentCodeIn,@sAllMonth,'AGENT','CAPITAL','F',@sAgentCodeIn1_WL_Agent,'manila,philippines',',HKD,PHP,PHPA,PHPB,CNYB,','CNY,PHP,HKD','C')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLocation,wChipCode,wCurrCode,wLineGrp)values(N'橙1',@sAgentCodeIn1_WL_Agent,@sAllMonth,'AGENT','CAPITAL','T',@sAgentCodeIn,'manila,philippines',',HKD,PHP,PHPA,PHPB,CNYB,','CNY,PHP,HKD','C')

--		免佣佔成
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLocation,wChipCode,wCurrCode,wLineGrp)values(N'橙10',@sAgentCodeIn10_WL_Agent,@sAllMonth,'PARTICIPANT','FREE_COMM','F',@sAgentCodeIn4_WL_Share,'manila,philippines',',HKD,PHP,PHPA,PHPB,CNYB,','CNY,PHP,HKD','C')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLocation,wChipCode,wCurrCode,wLineGrp)values(N'橙4',@sAgentCodeIn4_WL_Share,@sAllMonth,'PARTICIPANT','FREE_COMM','T',@sAgentCodeIn10_WL_Agent,'manila,philippines',',HKD,PHP,PHPA,PHPB,CNYB,','CNY,PHP,HKD','C')

INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLocation,wChipCode,wCurrCode,wLineGrp)values(N'橙6',@sAgentCodeIn6_WL_Comp,@sAllMonth,'COMP','FREE_COMM','F',@sAgentCodeIn4_WL_Share,'manila,philippines',',HKD,PHP,PHPA,PHPB,CNYB,','CNY,PHP,HKD','C')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLocation,wChipCode,wCurrCode,wLineGrp)values(N'橙4',@sAgentCodeIn4_WL_Share,@sAllMonth,'COMP','FREE_COMM','T',@sAgentCodeIn6_WL_Comp,'manila,philippines',',HKD,PHP,PHPA,PHPB,CNYB,','CNY,PHP,HKD','C')


INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLocation,wChipCode,wCurrCode,wLineGrp)values(N'橙10',@sAgentCodeIn10_WL_Agent,@sAllMonth,'PARTICIPANT','COMMISSION','F',@sAgentCodeInAgent,'manila,philippines',',HKD,PHP,PHPA,PHPB,CNYB,','CNY,PHP,HKD','C')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLocation,wChipCode,wCurrCode,wLineGrp)values(N'B佣|代理',@sAgentCodeInAgent,@sAllMonth,'PARTICIPANT','COMMISSION','T',@sAgentCodeIn10_WL_Agent,'manila,philippines',',HKD,PHP,PHPA,PHPB,CNYB,','CNY,PHP,HKD','C')

INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLocation,wChipCode,wCurrCode,wLineGrp)values(N'橙7',@sAgentCodeIn7_Comm_Comp,@sAllMonth,'COMP','COMMISSION','F',@sAgentCodeInAgent,'manila,philippines',',HKD,PHP,PHPA,PHPB,CNYB,','CNY,PHP,HKD','C')
INSERT INTO #ExchangeMapping (wAccountDesc,wTranAgentCodeIn,wMonth,wRole,wType,wFmTo,wRecAgentCodeIn,wLocation,wChipCode,wCurrCode,wLineGrp)values(N'B佣|代理',@sAgentCodeInAgent,@sAllMonth,'COMP','COMMISSION','T',@sAgentCodeIn7_Comm_Comp,'manila,philippines',',HKD,PHP,PHPA,PHPB,CNYB,','CNY,PHP,HKD','C')


--SELECT * FROM #ExchangeMapping return

-------------------------------------------------------------------------------------------------------------
--Checking Account Exist
IF (@pRtnCode = 0)
BEGIN
	IF NOT EXISTS (SELECT * FROM mAgent WHERE wAgentCodeIn = @sAgentCodeInAgent) 
	OR NOT EXISTS (SELECT * FROM mAgent WHERE wAgentCodeIn = @sAgentCodeIn1_WL_Agent)
	OR NOT EXISTS (SELECT * FROM mAgent WHERE wAgentCodeIn = @sAgentCodeIn2_WL_Agent)
	--OR NOT EXISTS (SELECT * FROM mAgent WHERE wAgentCodeIn = @sAgentCodeIn3_WL_AgentV_IOU)
	OR NOT EXISTS (SELECT * FROM mAgent WHERE wAgentCodeIn = @sAgentCodeIn4_WL_Share)
	OR NOT EXISTS (SELECT * FROM mAgent WHERE wAgentCodeIn = @sAgentCodeIn5_WL_Operate)
	OR NOT EXISTS (SELECT * FROM mAgent WHERE wAgentCodeIn = @sAgentCodeIn6_WL_Comp)
	OR NOT EXISTS (SELECT * FROM mAgent WHERE wAgentCodeIn = @sAgentCodeIn7_Comm_Comp)
	--OR NOT EXISTS (SELECT * FROM mAgent WHERE wAgentCodeIn = @sAgentCodeIn8_WL_AgentQ_IOU)
	OR NOT EXISTS (SELECT * FROM mAgent WHERE wAgentCodeIn = @sAgentCodeIn9_WL_Agent_Korea)
	OR NOT EXISTS (SELECT * FROM mAgent WHERE wAgentCodeIn = @sAgentCodeIn10_WL_Agent)
	OR NOT EXISTS (SELECT * FROM mAgent WHERE wAgentCodeIn = @sAgentCodeIn11_KoreaExChange)
	OR NOT EXISTS (SELECT * FROM mAgent WHERE wAgentCodeIn = @sAgentCodeIn_ExChangeDiff)	
	BEGIN
		SET @pRtnCode = 3
		SET @pErrMessage = 'Agnet not Exists'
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
	, CASE WHEN @sAgentCodeInAgent = @sAgentCodeIn_AA840 and mc.wLocation = 'korea' THEN @sAgentCodeIn_AA840 ELSE '' END AS wSpecialAgentCodeIn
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

	--,CASE WHEN 
	--wLineGrp not in ('V','Q','C') 
	--OR (wRole = 'PARTICIPANT' AND wLineGrp != 'C')
	--OR (wLocation in ('macau') and wCapitalType = 'C') 
	--OR (wLocation in ('macau') and wRole = 'AGENT')
	--OR wChipCode != ''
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
--SELECT * FROM #ExchangeMapping RETURN 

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
	, em.wRowId,
	em.wCapitalType as z1
INTO #TmpSettleData
FROM #TmpCteSettleData AS sd
INNER JOIN #ExchangeMapping AS em
ON sd.wRole = em.wRole
AND sd.wLineGrp = em.wLineGrp 
AND sd.wSpecialAgentCodeIn = em.wSpecialAgentCodeIn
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
AND ((@sIsAllSelectModeCompNo LIKE '%' + CAST(sd.wCompNo as varchar(5)) + '%' 
	AND em.wChipCode LIKE '%,' + RTRIM(sd.wChipCode) + ',%'
	AND em.wCurrCode LIKE '%' + RTRIM(sd.wCustCurrCode) + '%'
	)
OR (@sIsAllSelectModeCompNo not LIKE '%' + CAST(sd.wCompNo as varchar(5)) + '%'
	AND em.wChipCode = ''
	AND em.wCurrCode = ''))


--SELECT * FROM #TmpSettleData return

-------------------------------------------------------------------------------------------------------------
--Check HOLD
SELECT @sIsRetruenHold = COUNT(*) FROM eCapitalTran WHERE wBPlayRefNo = @sRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wCompNo = @sGameSite

-------------------------------------------------------------------------------------------------------------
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
Set @sTmpsCommDiff = @sCommDiff - ROUND(@sCommDiff,-2,1)
SET @sCommDiff = ROUND(@sCommDiff,-2,1) - (SELECT isnull(SUM(wAmount - wTotSetAmt),0) FROM eIOUTran WHERE 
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

--IF(@sCommDiff > 0)
--BEGIN
--	SET @sCommDiff = @sCommDiff - ROUND(@sCommDiff,@sDiffDigit,1)
--END
--ELSE
--BEGIN
--	SET @sCommDiff = ABS(@sDiffBase - (ROUND(@sCommDiff,@sDiffDigit,1) - @sCommDiff))
--END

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

--IF(@sCommDiff > 0)
--BEGIN
--	SET @sCommDiff = @sCommDiff - ROUND(@sCommDiff,@sDiffDigit,1)
--END
--ELSE
--BEGIN
--	SET @sCommDiff = ABS(@sDiffBase - (ROUND(@sCommDiff,@sDiffDigit,1) - @sCommDiff))
--END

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

DECLARE @sCheckingBal int = 0

SELECT @sCheckingBal = COUNT(*)
FROM (
	SELECT sd.wTranAgentCodeIn
		,ag.wStoreNegative
		,ct.wCompNo
		,ct.wChipCode
		,ISNULL(SUM(ct.wCashChip * CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE - 1 END), 0) + sd.wTranAmt AS wTotSetAmt_Cash
	FROM eChipTran ct

	INNER JOIN (
		SELECT wTranAgentCodeIn
			,wCompNo
			,wChipCode
			,SUM(wTranAmt) AS wTranAmt
		FROM #TmpSettleData
		GROUP BY wTranAgentCodeIn,wCompNo, wChipCode
		) sd

		ON ct.wAgentCodeIn = sd.wTranAgentCodeIn
		AND ct.wCompNo = sd.wCompNo
		AND ct.wChipCode = sd.wChipCode
		AND ct.wType = 'B'

	INNER JOIN mAgent ag
		ON ct.wAgentCodeIn = ag.wAgentCodeIn

	GROUP BY sd.wTranAgentCodeIn
		,ag.wStoreNegative
		,sd.wTranAmt
		,ct.wCompNo
		,ct.wChipCode
	) AS checking
WHERE wTotSetAmt_Cash < 0
	AND wStoreNegative = 'N'
	
	
----IF More then one return~
--IF (@sCheckingBal > 0)
--BEGIN
--	SET @pRtnCode = 4
--	SET @pErrMessage = 'Account Not enough credit'
--END
-------------------------------------------------------------------------------------------------------------

IF (@pRtnCode = 0)
BEGIN TRAN ExchangeTran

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

	IF	(@pRunInsert ='Y')
	BEGIN					
		--Update 即差
		UPDATE eBPlayTranSettle SET wDiff = @sCommDiffAgent WHERE wBPlayTranRID = @pBPlayTranRID AND  wType = 'COMP' AND  wBPlayAgentCodeIn = @sAgentCodeIn
		UPDATE eBPlayTranSettle SET wDiff = @sCommDiffParticipant WHERE wBPlayTranRID = @pBPlayTranRID AND  wType = 'COMP' AND  wBPlayAgentCodeIn = @sAgentCodeInAgentParticipant

		--Get New row ID
		EXEC spaGetRowID @pMainCompNo, 'eChipTran', @sLoopCount, @rtn = @sRID output ;
		SET @sStartRID = @sRID - (@sLoopCount-1)
	END

	-- GET @sPeriodCodeIn, @sShiftDate, @sShift
	SELECT @sPeriodCodeIn = isnull(sp.wPeriodCodeIn, '')
		   ,@sYearMth=sp.wYear+sp.wMonth	
		   ,@sShiftDate=cs.wDate
		   ,@sShift = cs.wShift 
	From mSettlePeriod sp
	inner Join eCompShift cs on cs.wCompNo=sp.wCompNo
	Where cs.wCompno= @sGameSite and cs.wComplete=0 And cs.wDate between sp.wStartDate And sp.wEndDate  
	
	----------------------------------------------------------------------------------------------------------------------------------------
	--Special for Drink

	IF (SELECT COUNT(*) FROM eBPlayTranSettle WHERE wBPlayTranRID = @pBPlayTranRID AND wType = 'COMP' AND wBPlayAgentCodeIn = @sAgentCodeIn AND wCapitalDrink > 0) > 0
	BEGIN

		IF	(@pRunInsert = 'Y')
		BEGIN
			Declare	@sStartBFTranRID bigint = 0
			DECLARE @sRecCount INT = (
				Select count(*)+1 from eBPlayTranSettle st
				INNER JOIN mAgent ag ON
					st.wBPlayAgentCodeIn = ag.wAgentCodeIn
				WHERE 
					wBPlayTranRID = @pBPlayTranRID 
					AND st.wType = 'COMP' 
					AND wBPlayAgentCodeIn = @sAgentCodeIn 
					AND wCapitalDrink > 0);	

			--- (remark at 20150605 marco), Month End 先可以出, 如果即出Lee D 積分會歸公司
			/*
				EXEC spaGetRowID @pMainCompNo, 'eBFTran', @sRecCount, @rtn = @sRID output ;
				SET @sStartBFTranRID = @sRID - (@sRecCount-1)

				INSERT INTO eBFTran			
					(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, 
					wCurrCode, wInAmt, wItemGrp, wRemark, 
					wStatus, wUpdBy, wUpdDt, wFxRate, wInAmtHKD, 
					wOutAmtHKD, wTotSetAmtHKD, wExpirePeriod, wPeriodCodeIn_Process, wSettleInstantTranNo, wSettleTranNo,wGuid)

				SELECT @sStartBFTranRID, ebt.wCompNo, ebt.wCageCodeIn, @sPeriodCodeIn, @sShiftDate, @sShift,dateadd(millisecond,@sLoopStart,@sCurDate), @sStartRID, ebt.wAgentCodeIn,
					st.wCapitalCurrCode, st.wCapitalDrink, 'DRINK', 'B數單 ' + st.wRefNo + ' - ' + '食津轉入',
					'O', @pUpdBy, @sCurDate, st.wFxRate, (st.wCapitalDrink * ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = st.wCapitalCurrCode AND wToCurr = 'HKD'), 1)), 
					0 as wOutAmtHKD, 0,	convert(varchar(6), dateadd(month, 1, convert(datetime, @sYearMth +'01')), 112) as wExpirePeriod, @sPeriodCodeIn, '','',@sGuid
					--convert(char(2),ebtd.wCompNo) + '_' + convert(char(6), dateadd(month,1,@sShiftDate),112) + '_00'
				FROM eBPlayTranSettle  st
				INNER JOIN mAgent ag ON
					st.wBPlayAgentCodeIn = ag.wAgentCodeIn
				INNER JOIN dbo.eBPlayTran ebt ON
					ebt.RowID = st.wBPlayTranRID
				WHERE st.wBPlayTranRID = @pBPlayTranRID 
				AND st.wType = 'COMP' 
				AND wBPlayAgentCodeIn = @sAgentCodeIn 
				AND wCapitalDrink > 0
			*/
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
				,wCName)

			SELECT 9999
				,'CS'
				,ag.wAgentCodeIn
				,wCapitalDrink
				,N'B數單 ' + wRefNo + ' - ' + 
				N'食津轉入' 
				,ag.wAgentCode_Display
				,ag.wCName
			FROM eBPlayTranSettle  st
			INNER JOIN mAgent ag ON
			st.wBPlayAgentCodeIn = ag.wAgentCodeIn
			WHERE wBPlayTranRID = @pBPlayTranRID 
			AND st.wType = 'COMP' 
			AND wBPlayAgentCodeIn = @sAgentCodeIn 
			AND wCapitalDrink > 0

		END

	END

	--SELECT * FROM #TmpSettleData
	----------------------------------------------------------------------------------------------------------------------------------------
	--Start Insert
	
	-- #3 Get last SeqNo For insert eChipTran
	declare @sSeqNo int;
	select @sSeqNo = MAX(wSeqNo) FROM vwBPlayTranDtl WHERE wBPlayTranRID = @pBPlayTranRID

	-- Loop and insert data
	WHILE (@sLoopStart < @sLoopCount)
	BEGIN
	
		DECLARE @sTotSetAmt_Cash NUMERIC(18, 4) = 0,
		@sTotSetAmt_NN NUMERIC(18, 4) = 0

		SELECT @sTotSetAmt_Cash = ISNULL(SUM(ct.wCashChip * CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END),0),
		 @sTotSetAmt_NN = ISNULL(SUM(ct.wNNChip * CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END),0)
		FROM eChipTran ct 
		INNER JOIN (SELECT * FROM #TmpSettleData WHERE ID = @sLoopStart + 1) sd 
		ON ct.wAgentCodeIn = sd.wTranAgentCodeIn
		AND ct.wType = 'B' and ct.wCompNo = @sGameSite


		IF	(@pRunInsert ='Y')
		BEGIN

			--進行交易
			INSERT INTO eChipTran
				(RowID
				,wCompNo,wCageCodeIn,wDate,wCurDateTime,wShift,wOrgDate,wCounter
				,wTranType
				,wAgentCodeIn,wDepositor,wRefNo,wChipCode,wCashChip
				,wNNChip,wStoreType,wType
				,wRemark
				,wStatus,wTotSetAmt_Cash
				,wTotSetAmt_NN,wPeriodCodeIn
				,wPrtPage,wPrtRow,wGuid,wUpdBy,wUpdDt
				,wGrpTotAmt_Cash,wIsInternal,wIsInterest,wAuthBy,wCustomerRid,wCurrCode,wFxRate,wToken)

			SELECT @sStartRID + @sLoopStart
				,wCompNo,wCageCodeIn,@sShiftDate,dateadd(millisecond,@sLoopStart,@sCurDate),@sShift,@sCurDate,'1'
				,CASE WHEN wTranAmt > 0 THEN 'CS' ELSE 'CR' END
				,wTranAgentCodeIn,'',wRefNo,'HKD',ABS(wTranAmt)
				,0,'STORE_C','B'

				,N'B數單 ' + wRefNo + ' - ' + 
				CASE WHEN wType = 'COMMISSION' THEN N'佣金' WHEN wType = 'CAPITAL' THEN N'上下數' WHEN wType = 'FREE_COMM' THEN N'免佣上下數' ELSE '' END +
				wTranAgentCode + ' ' +
				CASE WHEN wTranAmt > 0  THEN N' 轉入,由 ' ELSE N' 轉出,致 ' END 
				+ wRecAgentCode + N' 金額: ' + CONVERT(NVARCHAR(20),CONVERT(REAL,ABS(wTranAmt) / 10000)) + N' 萬'
				+ CASE WHEN @sAgentCodeInB_Comm = wTranAgentCodeIn THEN N' 轉碼' + CONVERT(NVARCHAR(20),CONVERT(REAL,ABS(@sRolling) / 10000)) + N' 萬' ELSE '' END
 		
				,'O',@sTotSetAmt_Cash + (wTranAmt * CASE WHEN wTranAmt > 0 THEN 1 ELSE -1 END)
				,@sTotSetAmt_NN,@sPeriodCodeIn
				,1,1,@sGuid,@pUpdBy,@sCurDate
				,@sTotSetAmt_Cash + (wTranAmt * CASE WHEN wTranAmt > 0 THEN 1 ELSE -1 END)
				,'N','N',0,NULL,wCustCurrCode,
				ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode),'1') AS wFxRate,NULL
			FROM #TmpSettleData
			WHERE ID = @sLoopStart + 1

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
				,wCName)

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
			FROM #TmpSettleData
			WHERE ID = @sLoopStart + 1
		END
			
		SET @sLoopStart = @sLoopStart + 1

	END

	-------------------------------------------------------------------------------------------------------------


	--SELECT * FROM #ExchangeMapping
	--SELECT * FROM #TmpSettleData return

	-- #3 存本地唔睇#TmpSettleData, 直接係vwBPlayTranDtl拎Data
	IF	(@pRunInsert ='Y')
	BEGIN
		-- Update eBPlayTran
		Update eBPlayTran SET wExchangeStatus = 'Y' WHERE RowID = @pBPlayTranRID
		UPDATE eBPlayExchangeLog SET wGuidGen = @sGuid WHERE wBPlayRefNo = @sRefNo AND wStatus = 'A'

		--本地存款
		IF (@sStoreLocal > 0)
		BEGIN
			EXEC spaGetRowID @pMainCompNo, 'eChipTran', 1, @rtn = @sRID output ;
			
			SELECT @sTotSetAmt_Cash = ISNULL(SUM(ct.wCashChip * CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END),0),
				@sTotSetAmt_NN = ISNULL(SUM(ct.wNNChip * CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END),0)
			FROM eChipTran ct 
			where ct.wAgentCodeIn = @sAgentCodeIn AND ct.wType = 'B' AND ct.wCompNo = @sGameSite

			INSERT INTO eChipTran
				(RowID
				,wCompNo,wCageCodeIn,wDate,wCurDateTime,wShift,wOrgDate,wCounter
				,wTranType
				,wAgentCodeIn,wDepositor,wRefNo,wChipCode,wCashChip
				,wNNChip,wStoreType,wType
				,wRemark
				,wStatus,wTotSetAmt_Cash
				,wTotSetAmt_NN,wPeriodCodeIn
				,wPrtPage,wPrtRow,wGuid,wUpdBy,wUpdDt
				,wGrpTotAmt_Cash,wIsInternal,wIsInterest,wAuthBy,wCustomerRid,wCurrCode,wFxRate,wToken)

			SELECT @sRID
				,wCompNo,wCageCodeIn,@sShiftDate,dateadd(millisecond,@sLoopStart,@sCurDate),@sShift,@sCurDate,'1'
				,'CS'
				,@sAgentCodeIn
				,'',wRefNo,'HKD',ABS(@sStoreLocal)
				,0,'STORE_C','B'
				,N'B數單 '+@sRefNo+' - ' + @sAgentCode + N' 存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬 (存本地) ' 		
				,'O',@sTotSetAmt_Cash + @sStoreLocal
				,@sTotSetAmt_NN,@sPeriodCodeIn
				,1,1,@sGuid,@pUpdBy,@sCurDate
				,@sTotSetAmt_Cash + @sStoreLocal
				,'N','N',0,NULL,wCustCurrCode
				,ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode),1)  AS wFxRate,NULL
			FROM vwBPlayTranDtl
			WHERE 
				wStoreLocal > 0
				and wBPlayTranRID = @pBPlayTranRID
				and wSeqNo = @sSeqNo
		
			SET @sLoopStart = @sLoopStart + 1
		END

		--解凍
		IF (@sIsRetruenHold > 0)
		BEGIN
			INSERT INTO eCapitalTran
			(wCompNo,wCageCodeIn,wDate,wCurDateTime,wShift,wOrgDate,wTranType,wAgentCodeIn,wDepositor,wRefNo,wChipCode,wAmount,wAmount_ToNew,wDayIssueInterest,wType,wRemark,wStatus,wLastSettleDate,wTotSetAmt,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,wGuid,wUpdBy,wUpdDt,wIsInternal,wIsInterest,wInterestYearMth,wAuthBy,wCustomerRid,wRate,wIsIncludeCredit,wVoidRid,wIsVoid,wIOURid,wIOUType,wIOURefNo,wFreezeType,wOperateRefNo,wForeignRefNo,wForeignTourNo,wCurrCode,wFxRate,wAmountHKD,wAmount_ToNewHKD,wTotSetAmtHKD,wMType,wBPlayRefNo)
			SELECT
			wCompNo,wCageCodeIn
			,@sShiftDate as wDate
			,DATEADD(HOUR,8,GETUTCDATE()) as wCurDateTime
			,@sShift as wShift
			,DATEADD(HOUR,8,GETUTCDATE()) as wOrgDate
			,'CR'
			,wAgentCodeIn,wDepositor,wRefNo,wChipCode,wAmount,wAmount_ToNew,wDayIssueInterest,wType
			,N'B數單 '+ @sRefNo + N' - 解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(real,wAmount/10000) AS VARCHAR(50)) + N'萬  結算金額:上下數' + 
							(CASE WHEN @pCapitalRealWinLoss <0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(real,@pCapitalRealWinLoss/10000)) AS VARCHAR(50)) + N'萬 ' + CONVERT(VARCHAR(50), DATEADD(HOUR,8,GETUTCDATE()), 20) as wRemark
			,wStatus
			,wLastSettleDate
			,wTotSetAmt
			,@sPeriodCodeIn as wPeriodCodeIn
			,wPrtPage,wPrtRow,wLinkRefNo,@sGuid
			,@pUpdBy,@sCurDate
			,wIsInternal,wIsInterest,wInterestYearMth,wAuthBy,wCustomerRid,wRate,wIsIncludeCredit,wVoidRid,wIsVoid,wIOURid,wIOUType,wIOURefNo,wFreezeType,wOperateRefNo,wForeignRefNo,wForeignTourNo,wCurrCode,wFxRate,wAmountHKD,wAmount_ToNewHKD,wTotSetAmtHKD,wMType,wBPlayRefNo
			FROM eCapitalTran WHERE wBPlayRefNo = @sRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wCompNo = @sGameSite

		
		END 

		--Update Back Record
		UPDATE eCapitalTran SET 
		wTotSetAmt = wAmount
		,wTotSetAmtHKD = wAmountHKD
		,wStatus = 'C' 
		,wLastSettleDate = DATEADD(HOUR,8,GETUTCDATE())
		WHERE wBPlayRefNo = @sRefNo AND wStatus = 'O'
				
		--回M (先扣 存卡 後回 IOU)
		/*
		存回 / 柴 / 客下 才回
		(客上即存回)
		***** 總數化萬位再回M *****		
		*/
		IF (@sStoreLocal > 0 OR @swIsMaxIOU = 'Y' OR @pSettleRealWinLoss < 0)
		BEGIN

			IF (@swIsMaxIOU = 'Y' OR @sStoreLocal > 0 )
			BEGIN
				IF (@sIsRetruenHold > 0)
				BEGIN
					-- 如有凍單必可全回
					SELECT @sRtnM = Sum(wAmount) FROM eIOUTran ei WHERE 
					ei.wBPlayRefNo = @sRefNo
					AND isnull(wIsVoid,'N') = 'N'
					AND wStatus = 'O'
					AND wTranType in ('CIO','IO','SO','PO')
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

			--Check More than one (加彩)
			INSERT INTO #TmpIOULst
			(RowID,wRefNo,wAmount)
			SELECT 
			RowID,wRefNo,wAmount - wTotSetAmt
			FROM eIOUTran WHERE wBPlayRefNo = @sRefNo 
			AND isnull(wIsVoid,'N') = 'N'
			AND wStatus = 'O'
			AND wTranType in ('CIO','IO','SO','PO')

			--Correct Rtn Amt
			UPDATE #TmpIOULst SET 
			@sIOUCount = @sIOUCount + wAmount,
			wRtnAmt = CASE WHEN @sRtnM > @sIOUCount THEN wAmount ELSE @sRtnM - (@sIOUCount - wAmount) END

			------------------------------------------------------------------------------------------------------

			--Create new ID for ChipTran
			SELECT @sLoopCount = COUNT(*) FROM #TmpIOULst WHERE wRtnAmt > 0
			EXEC spaGetRowID @pMainCompNo, 'eChipTran', @sLoopCount, @rtn = @sRID output ;

			SET @sStartRID = @sRID - @sLoopCount

			--Update NewID for ChipTran
			UPDATE #TmpIOULst SET
			wNewRowID = @sStartRID,
			@sStartRID = @sStartRID +1
			WHERE wRtnAmt > 0

			SELECT @sTotSetAmt_Cash = ISNULL(SUM(ct.wCashChip * CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END),0),
				@sTotSetAmt_NN = ISNULL(SUM(ct.wNNChip * CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END),0)
			FROM eChipTran ct 
			where ct.wAgentCodeIn = @sAgentCodeIn AND ct.wType = 'B' AND ct.wCompNo = @sGameSite

			INSERT INTO eChipTran
				(RowID
				,wCompNo,wCageCodeIn,wDate,wCurDateTime,wShift,wOrgDate,wCounter
				,wTranType
				,wAgentCodeIn,wDepositor,wRefNo,wChipCode,wCashChip
				,wNNChip,wStoreType,wType
				,wRemark
				,wStatus,wTotSetAmt_Cash
				,wTotSetAmt_NN,wPeriodCodeIn
				,wPrtPage,wPrtRow,wGuid,wUpdBy,wUpdDt
				,wGrpTotAmt_Cash,wIsInternal,wIsInterest,wAuthBy,wCustomerRid,wCurrCode,wFxRate,wToken)

			SELECT tmp.wNewRowID
				,wCompNo,wCageCodeIn,@sShiftDate,dateadd(millisecond,@sLoopStart,@sCurDate),@sShift,@sCurDate,'1'
				,'CR'
				,@sAgentCodeIn
				,'',@sRefNo,'HKD',tmp.wRtnAmt
				,0,'STORE_C','B'
				,N'B數單 '+@sRefNo+' - ' + @sAgentCode + N' 轉出' + CAST(CONVERT(real,tmp.wRtnAmt/10000) AS VARCHAR(50)) + N'萬 回M單 ' + iou.wRefNo		
				,'O',@sTotSetAmt_Cash - tmp.wRtnAmt
				,@sTotSetAmt_NN,@sPeriodCodeIn
				,1,1,@sGuid,@pUpdBy,@sCurDate
				,@sTotSetAmt_Cash - tmp.wRtnAmt
				,'N','N',0,NULL,wCurrCode,
				wFxRate,NULL
			FROM eIOUTran iou
			INNER JOIN #TmpIOULst tmp ON iou.RowID = tmp.RowID
			WHERE tmp.wRtnAmt > 0

			SET @sLoopStart = @sLoopStart + 1
			----------------------------------------------------------------------------------------------

			--Create new ID for iou
			EXEC spaGetRowID @pMainCompNo, 'eIOUTran', @sLoopCount, @rtn = @sRID output ;
			SET @sStartRID = @sRID - @sLoopCount

			--Update NewID for iou
			UPDATE #TmpIOULst SET
			wNewRowID = @sStartRID,
			@sStartRID = @sStartRID +1
			WHERE wRtnAmt > 0

			--Insert to Table
			INSERT INTO eIOUTran
			(
				RowID, wCompNo, wCageCodeIn
				, wDate, wCurDateTime, wShift, wCounter
				, wTranType, wIOUType, wAgentCodeIn, wAgentCodeInRoll
				, wAgentStaff, wBorrower, wOrgDate, wRefNo
				, wCurrCode, wAmount, wAmount_ToNew, wCreditDay
				, wPenaltyRate, wRemark, wGuarantorCodeIn, wChqCodeIn
				, wStatus, wLastSettleDate, wTotSetAmt, wReferRID
				, wLinkRefNo, wPeriodCodeIn, wUpdBy, wUpdDt, wReturnType
				, wAuthBy, wConditionType, wIsMthInterestIOU, wAgentCodeInFroze
				, wFrozeDt, wPenaltyRtnAmount, wPenaltyRtnRid, wCustomerRid
				, wVoidRid, wIsVoid, wCageTotal, wGroupTotal, wGroupAllTotal
				, wEliteCodeIn, wSettleCompNo, wSPIOURefNo, wBadDebt
				, wFxRate, wAmountHKD, wAmount_ToNewHKD, wTotSetAmtHKD
				, wPenaltyRtnAmountHKD, wToken, wIOUContractNo, wIOUContractNoAgentCodeIn
				, wCashIOUContractNo, wSettleInstantTranNo, wCheckOutDateTime
				, wBPlayRefNo, wFBPlayRefNo,wGuid
			)
			SELECT 
				tmp.wNewRowID, wCompNo, wCageCodeIn
				,@sShiftDate as wDate
				,DATEADD(HOUR,8,GETUTCDATE()) as wCurDateTime
				,@sShift as wShift
				, wCounter
				, REPLACE(wTranType,'O','R') as wTranType, wIOUType, wAgentCodeIn, wAgentCodeInRoll
				, wAgentStaff, wBorrower, wOrgDate, iou.wRefNo
				, wCurrCode
				, tmp.wRtnAmt
				, wAmount_ToNew, wCreditDay
				, wPenaltyRate
				, N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 回M單 ' + iou.wRefNo + ' ' + CAST(CONVERT(real,wRtnAmt/10000) AS VARCHAR(50)) + N'萬, 餘 ' + CAST(CONVERT(real,(tmp.wAmount - wRtnAmt)/10000) AS VARCHAR(50)) + N'萬' as wRemark
				, wGuarantorCodeIn, wChqCodeIn
				, 'O', null, null, wReferRID
				, wLinkRefNo
				,@sPeriodCodeIn as wPeriodCodeIn
				,@pUpdBy,@sCurDate, 'C'
				, null, null, null, null
				, null, wPenaltyRtnAmount, null, wCustomerRid
				, wVoidRid, wIsVoid, wCageTotal, wGroupTotal, wGroupAllTotal
				, wEliteCodeIn
				, @sGameSite as wSettleCompNo
				, wSPIOURefNo, wBadDebt
				, wFxRate
				, tmp.wRtnAmt * wFxRate as wAmountHKD
				, 0, 0,0, NULL, wIOUContractNo, wIOUContractNoAgentCodeIn
				, wCashIOUContractNo, wSettleInstantTranNo
				, DATEADD(HOUR,8,GETUTCDATE()) as wCheckOutDateTime
				, wBPlayRefNo, wFBPlayRefNo,@sGuid
			FROM eIOUTran iou
			INNER JOIN #TmpIOULst tmp ON iou.RowID = tmp.RowID
			WHERE tmp.wRtnAmt > 0

			UPDATE iou SET 
			wStatus = CASE WHEN tmp.wAmount = (tmp.wRtnAmt + wTotSetAmt) THEN 'C' ELSE 'O' END
			,wLastSettleDate = DATEADD(HOUR,8,GETUTCDATE())
			,wTotSetAmt = tmp.wRtnAmt + wTotSetAmt
			,wTotSetAmtHKD = (tmp.wRtnAmt * wFxRate) + wTotSetAmtHKD
			FROM eIOUTran iou
			INNER JOIN #TmpIOULst tmp ON iou.RowID = tmp.RowID
			WHERE tmp.wRtnAmt > 0

		END
		
		SET @sExChangeDiffAmt = isnull(@sStoreLocal,0) - isnull(@sIOUCount,0) - (SELECT isnull(SUM(wTranAmt),0) FROM #TmpSettleData WHERE wType = 'CAPITAL' AND wRecAgentCodeIn = @sAgentCodeIn)

		-- 匯差
		-- tick 存本地 & 有存回金額
		IF (@pSettleRealWinLoss > 0 AND @sStoreLocal > 0 AND @sExChangeDiff != 0 AND @sIsStoreLocal = 'Y')
		BEGIN	

			--Agnet
			EXEC spaGetRowID @pMainCompNo, 'eChipTran', 1, @rtn = @sRID output ;

			SELECT @sTotSetAmt_Cash = ISNULL(SUM(ct.wCashChip * CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END),0),
				@sTotSetAmt_NN = ISNULL(SUM(ct.wNNChip * CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END),0)
			FROM eChipTran ct 
			where ct.wAgentCodeIn = @sAgentCodeIn AND ct.wType = 'B' AND ct.wCompNo = @sGameSite

			INSERT INTO eChipTran
				(RowID
				,wCompNo,wCageCodeIn,wDate,wCurDateTime,wShift,wOrgDate,wCounter
				,wTranType
				,wAgentCodeIn,wDepositor,wRefNo,wChipCode,wCashChip
				,wNNChip,wStoreType,wType
				,wRemark
				,wStatus,wTotSetAmt_Cash
				,wTotSetAmt_NN,wPeriodCodeIn
				,wPrtPage,wPrtRow,wGuid,wUpdBy,wUpdDt
				,wGrpTotAmt_Cash,wIsInternal,wIsInterest,wAuthBy,wCustomerRid,wCurrCode,wFxRate,wToken)
	
			SELECT @sRID
				,wCompNo,wCageCodeIn,@sShiftDate,dateadd(millisecond,@sLoopStart,@sCurDate),@sShift,@sCurDate,'1'
				,CASE WHEN @sExChangeDiff > 0 THEN 'CS' ELSE 'CR' END
				,@sAgentCodeIn
				,'',wRefNo,'HKD',ABS(@sExChangeDiffAmt * abs(@sExChangeDiff) )
				,0,'STORE_C','B'
				,N'B數單 ' + @sRefNo + N' - 匯差 ' + @sAgentCode + CASE WHEN @sExChangeDiff > 0 THEN N' 存入 ' ELSE N' 轉出 ' END + CAST(CONVERT(real,(@sExChangeDiffAmt * abs(@sExChangeDiff) )/10000) AS VARCHAR(50)) 
				+ N'萬 匯差率 ' + CAST(CONVERT(real,@sExChangeDiff) AS VARCHAR(50)) + N' 本地存款 ' + CAST(CONVERT(real,@sExChangeDiffAmt/10000) AS VARCHAR(50)) + N'萬'
				 		
				,'O',@sTotSetAmt_Cash + (@sExChangeDiffAmt * abs(@sExChangeDiff) * CASE WHEN @sExChangeDiff > 0 THEN 1 ELSE -1 END)
				,@sTotSetAmt_NN,@sPeriodCodeIn
				,1,1,@sGuid,@pUpdBy,@sCurDate
				,@sTotSetAmt_Cash + (@sExChangeDiffAmt * abs(@sExChangeDiff) * CASE WHEN @sExChangeDiff > 0 THEN 1 ELSE -1 END)
				,'N','N',0,NULL,wCustCurrCode,
				ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode),'1') AS wFxRate,NULL
			FROM vwBPlayTranDtl
			WHERE 
				wStoreLocal > 0
				and wBPlayTranRID = @pBPlayTranRID
				and wSeqNo = @sSeqNo

			SET @sLoopStart = @sLoopStart + 1

			--海匯
			EXEC spaGetRowID @pMainCompNo, 'eChipTran', 1, @rtn = @sRID output ;

			SELECT @sTotSetAmt_Cash = ISNULL(SUM(ct.wCashChip * CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END),0),
				@sTotSetAmt_NN = ISNULL(SUM(ct.wNNChip * CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END),0)
			FROM eChipTran ct 
			where ct.wAgentCodeIn = @sAgentCodeIn_ExChangeDiff AND ct.wType = 'B' AND ct.wCompNo = @sGameSite

			INSERT INTO eChipTran
				(RowID
				,wCompNo,wCageCodeIn,wDate,wCurDateTime,wShift,wOrgDate,wCounter
				,wTranType
				,wAgentCodeIn,wDepositor,wRefNo,wChipCode,wCashChip
				,wNNChip,wStoreType,wType
				,wRemark
				,wStatus,wTotSetAmt_Cash
				,wTotSetAmt_NN,wPeriodCodeIn
				,wPrtPage,wPrtRow,wGuid,wUpdBy,wUpdDt
				,wGrpTotAmt_Cash,wIsInternal,wIsInterest,wAuthBy,wCustomerRid,wCurrCode,wFxRate,wToken)

			SELECT @sRID
				,wCompNo,wCageCodeIn,@sShiftDate,dateadd(millisecond,@sLoopStart,@sCurDate),@sShift,@sCurDate,'1'
				,CASE WHEN @sExChangeDiff < 0 THEN 'CS' ELSE 'CR' END
				,@sAgentCodeIn_ExChangeDiff
				,'',wRefNo,'HKD',ABS(@sExChangeDiffAmt * abs(@sExChangeDiff) )
				,0,'STORE_C','B'
				,N'B數單 ' + @sRefNo + N' - 匯差 ' + (SELECT wAgentCode FROM mAgent WHERE wAgentCodeIn = @sAgentCodeIn_ExChangeDiff) + CASE WHEN @sExChangeDiff < 0 THEN N' 存入 ' ELSE N' 轉出 ' END 
				+ CAST(CONVERT(real,(@sExChangeDiffAmt * abs(@sExChangeDiff) ) /10000) AS VARCHAR(50)) 		
				+ N'萬 匯差率 ' + CAST(CONVERT(real,@sExChangeDiff) AS VARCHAR(50)) + N' 本地存款 ' + CAST(CONVERT(real,@sExChangeDiffAmt/10000) AS VARCHAR(50)) + N'萬'

				,'O',@sTotSetAmt_Cash + (@sExChangeDiffAmt * abs(@sExChangeDiff)  * CASE WHEN @sExChangeDiff < 0 THEN 1 ELSE -1 END)
				,@sTotSetAmt_NN,@sPeriodCodeIn
				,1,1,@sGuid,@pUpdBy,@sCurDate
				,@sTotSetAmt_Cash + (@sExChangeDiffAmt * abs(@sExChangeDiff) * CASE WHEN @sExChangeDiff < 0 THEN 1 ELSE -1 END)
				,'N','N',0,NULL,wCustCurrCode,
				ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode),'1') AS wFxRate,NULL
			FROM vwBPlayTranDtl
			WHERE 
				wStoreLocal > 0
				and wBPlayTranRID = @pBPlayTranRID
				and wSeqNo = @sSeqNo

			SET @sLoopStart = @sLoopStart + 1
		END

		-- 存澳門
		-- 無 tick 存本地 & 韓國先會做, 存落中央賬房
		IF (@sIsStoreLocal = 'N' and @sExChangeDiffAmt > 0 AND @sGameSite = '35')
		BEGIN

			----------------------------------扣當地---------------------------------------------

			EXEC spaGetRowID @pMainCompNo, 'eChipTran', 1, @rtn = @sRID output ;

			SELECT @sTotSetAmt_Cash = ISNULL(SUM(ct.wCashChip * CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END),0),
				@sTotSetAmt_NN = ISNULL(SUM(ct.wNNChip * CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END),0)
			FROM eChipTran ct 
			where ct.wAgentCodeIn = @sAgentCodeIn AND ct.wType = 'B' AND ct.wCompNo = @sGameSite

			INSERT INTO eChipTran
				(RowID
				,wCompNo,wCageCodeIn,wDate,wCurDateTime,wShift,wOrgDate,wCounter
				,wTranType
				,wAgentCodeIn,wDepositor,wRefNo,wChipCode,wCashChip
				,wNNChip,wStoreType,wType
				,wRemark
				,wStatus,wTotSetAmt_Cash
				,wTotSetAmt_NN,wPeriodCodeIn
				,wPrtPage,wPrtRow,wGuid,wUpdBy,wUpdDt
				,wGrpTotAmt_Cash,wIsInternal,wIsInterest,wAuthBy,wCustomerRid,wCurrCode,wFxRate,wToken)

			SELECT @sRID
				,wCompNo,wCageCodeIn,@sShiftDate,dateadd(millisecond,@sLoopStart,@sCurDate),@sShift,@sCurDate,'1'
				,'CR'
				,@sAgentCodeIn
				,'',wRefNo,'HKD',@sExChangeDiffAmt
				,0,'STORE_C','B'
				,N'B數單 ' + @sRefNo + N' - 存澳門 ' + @sAgentCode + N' 轉出 ' + CAST(CONVERT(real,@sExChangeDiffAmt / 10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
				,'O',@sTotSetAmt_Cash - @sExChangeDiffAmt
				,@sTotSetAmt_NN,@sPeriodCodeIn
				,1,1,@sGuid,@pUpdBy,@sCurDate
				,@sTotSetAmt_Cash - @sExChangeDiffAmt
				,'N','N',0,NULL,wCustCurrCode,
				ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode),'1') AS wFxRate,NULL
			FROM vwBPlayTranDtl
			WHERE 
				wStoreLocal > 0
				and wBPlayTranRID = @pBPlayTranRID
				and wSeqNo = @sSeqNo

			SET @sLoopStart = @sLoopStart + 1

			-----------------------------------------存當地---------------------------------------------------

			EXEC spaGetRowID @pMainCompNo, 'eChipTran', 1, @rtn = @sRID output ;

			SELECT @sTotSetAmt_Cash = ISNULL(SUM(ct.wCashChip * CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END),0),
				@sTotSetAmt_NN = ISNULL(SUM(ct.wNNChip * CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END),0)
			FROM eChipTran ct 
			where ct.wAgentCodeIn = @sAgentCodeIn11_KoreaExChange AND ct.wType = 'B' AND ct.wCompNo = @sGameSite

			INSERT INTO eChipTran
				(RowID
				,wCompNo,wCageCodeIn,wDate,wCurDateTime,wShift,wOrgDate,wCounter
				,wTranType
				,wAgentCodeIn,wDepositor,wRefNo,wChipCode,wCashChip
				,wNNChip,wStoreType,wType
				,wRemark
				,wStatus,wTotSetAmt_Cash
				,wTotSetAmt_NN,wPeriodCodeIn
				,wPrtPage,wPrtRow,wGuid,wUpdBy,wUpdDt
				,wGrpTotAmt_Cash,wIsInternal,wIsInterest,wAuthBy,wCustomerRid,wCurrCode,wFxRate,wToken)

			SELECT @sRID
				,wCompNo,wCageCodeIn,@sShiftDate,dateadd(millisecond,@sLoopStart,@sCurDate),@sShift,@sCurDate,'1'
				,'CS'
				,@sAgentCodeIn11_KoreaExChange
				,'',wRefNo,'HKD',@sExChangeDiffAmt
				,0,'STORE_C','B'
				,N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 存澳門  韓國11  存入 ' + CAST(CONVERT(real,@sExChangeDiffAmt /10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
				,'O',@sTotSetAmt_Cash + @sExChangeDiffAmt
				,@sTotSetAmt_NN,@sPeriodCodeIn
				,1,1,@sGuid,@pUpdBy,@sCurDate
				,@sTotSetAmt_Cash + @sExChangeDiffAmt
				,'N','N',0,NULL,wCustCurrCode,
				 ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode),'1') AS wFxRate,NULL
			FROM vwBPlayTranDtl
			WHERE 
				wStoreLocal > 0
				and wBPlayTranRID = @pBPlayTranRID
				and wSeqNo = @sSeqNo

			SET @sLoopStart = @sLoopStart + 1

			----------------------------------扣澳門---------------------------------------------
			
			EXEC spaGetRowID @pMainCompNo, 'eChipTran', 1, @rtn = @sRID output ;

			SELECT @sTotSetAmt_Cash = ISNULL(SUM(ct.wCashChip * CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END),0),
				@sTotSetAmt_NN = ISNULL(SUM(ct.wNNChip * CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END),0)
			FROM eChipTran ct 
			where ct.wAgentCodeIn = @sAgentCodeIn11_KoreaExChange AND ct.wType = 'B' AND ct.wCompNo = '95'

			INSERT INTO eChipTran
				(RowID
				,wCompNo,wCageCodeIn,wDate,wCurDateTime,wShift,wOrgDate,wCounter
				,wTranType
				,wAgentCodeIn,wDepositor,wRefNo,wChipCode,wCashChip
				,wNNChip,wStoreType,wType
				,wRemark
				,wStatus,wTotSetAmt_Cash
				,wTotSetAmt_NN,wPeriodCodeIn
				,wPrtPage,wPrtRow,wGuid,wUpdBy,wUpdDt
				,wGrpTotAmt_Cash,wIsInternal,wIsInterest,wAuthBy,wCustomerRid,wCurrCode,wFxRate,wToken)

			SELECT @sRID
				,'95',(Select top 1 wCageCodeIn from mCage where wCompNo = '95'),@sShiftDate,dateadd(millisecond,@sLoopStart,@sCurDate),@sShift,@sCurDate,'1'
				,'CR'
				,@sAgentCodeIn11_KoreaExChange
				,'',wRefNo,'HKD',(@sExChangeDiffAmt * (SELECT wFxRate FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = 'HKD'))
				,0,'STORE_C','B'
				,N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 存澳門  韓國11  轉出 ' + CAST(CONVERT(real,(@sExChangeDiffAmt * (SELECT wFxRate FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = 'HKD')) /10000) AS VARCHAR(50)) + N'萬 HKD'
				,'O',@sTotSetAmt_Cash - (@sExChangeDiffAmt * (SELECT wFxRate FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = 'HKD'))
				,@sTotSetAmt_NN,@sPeriodCodeIn
				,1,1,@sGuid,@pUpdBy,@sCurDate
				,@sTotSetAmt_Cash - (@sExChangeDiffAmt * (SELECT wFxRate FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = 'HKD'))
				,'N','N',0,NULL,'HKD',
				 ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode),'1') AS wFxRate,NULL
			FROM vwBPlayTranDtl
			WHERE 
				wStoreLocal > 0
				and wBPlayTranRID = @pBPlayTranRID
				and wSeqNo = @sSeqNo

			SET @sLoopStart = @sLoopStart + 1

			----------------------------------存澳門---------------------------------------------

			EXEC spaGetRowID @pMainCompNo, 'eChipTran', 1, @rtn = @sRID output ;

			SELECT @sTotSetAmt_Cash = ISNULL(SUM(ct.wCashChip * CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END),0),
				@sTotSetAmt_NN = ISNULL(SUM(ct.wNNChip * CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END),0)
			FROM eChipTran ct 
			where ct.wAgentCodeIn = @sAgentCodeIn AND ct.wType = 'B' AND ct.wCompNo = '95'

			INSERT INTO eChipTran
				(RowID
				,wCompNo,wCageCodeIn,wDate,wCurDateTime,wShift,wOrgDate,wCounter
				,wTranType
				,wAgentCodeIn,wDepositor,wRefNo,wChipCode,wCashChip
				,wNNChip,wStoreType,wType
				,wRemark
				,wStatus,wTotSetAmt_Cash
				,wTotSetAmt_NN,wPeriodCodeIn
				,wPrtPage,wPrtRow,wGuid,wUpdBy,wUpdDt
				,wGrpTotAmt_Cash,wIsInternal,wIsInterest,wAuthBy,wCustomerRid,wCurrCode,wFxRate,wToken)

			SELECT @sRID
				,'95',(Select top 1 wCageCodeIn from mCage where wCompNo = '95'),@sShiftDate,dateadd(millisecond,@sLoopStart,@sCurDate),@sShift,@sCurDate,'1'
				,'CS'
				,@sAgentCodeIn
				,'',wRefNo,'HKD',(@sExChangeDiffAmt * (SELECT wFxRate FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = 'HKD'))
				,0,'STORE_C','B'
				,N'B數單 ' + @sRefNo + N' - 存澳門 ' + @sAgentCode + N' 存入 ' + CAST(CONVERT(real,(@sExChangeDiffAmt * (SELECT wFxRate FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = 'HKD')) /10000) AS VARCHAR(50)) + N'萬 HKD'
				,'O',@sTotSetAmt_Cash + (@sExChangeDiffAmt * (SELECT wFxRate FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = 'HKD'))
				,@sTotSetAmt_NN,@sPeriodCodeIn
				,1,1,@sGuid,@pUpdBy,@sCurDate
				,@sTotSetAmt_Cash + (@sExChangeDiffAmt * (SELECT wFxRate FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = 'HKD'))
				,'N','N',0,NULL,'HKD',
				 ISNULL((SELECT wFxRate FROM #sCurrList AS cl WHERE cl.wCurr = wCustCurrCode),'1') AS wFxRate,NULL
			FROM vwBPlayTranDtl
			WHERE 
				wStoreLocal > 0
				and wBPlayTranRID = @pBPlayTranRID
				and wSeqNo = @sSeqNo

			SET @sLoopStart = @sLoopStart + 1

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
			,wCName)
			SELECT 
			@sLoopStart
			,'CS'
			,@sAgentCodeIn
			,@sStoreLocal
			,N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 存入' + CAST(CONVERT(real,@sStoreLocal/10000) AS VARCHAR(50)) + N'萬 (存本地) '
			,@sAgentCode
			,@sAgentCName

			SET @sLoopStart = @sLoopStart + 1
		END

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
			,wCName)
		SELECT
		@sLoopStart
		,'CR'
		,wAgentCodeIn
		,wAmount
		,N'B數單 ' + @sRefNo + N' - 解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(real,wAmount/10000) AS VARCHAR(50)) + N'萬  結算金額:上下數' + 
						(CASE WHEN @pCapitalRealWinLoss <0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(real,@pCapitalRealWinLoss/10000)) AS VARCHAR(50)) + N'萬' as wRemark
		,@sAgentCode
		,@sAgentCName
		FROM eCapitalTran WHERE wBPlayRefNo = @sRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wCompNo = @sGameSite
		
		SET @sLoopStart = @sLoopStart + 1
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
				IF (@sIsRetruenHold > 0)
				BEGIN
					-- 如有凍單必可全回
					SELECT @sRtnM = Sum(wAmount) FROM eIOUTran ei WHERE 
					ei.wBPlayRefNo = @sRefNo
					AND isnull(wIsVoid,'N') = 'N'
					AND wStatus = 'O'
					AND wTranType in ('CIO','IO','SO','PO')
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
			AND wTranType in ('CIO','IO','SO','PO')	
							
			--Correct Rtn Amt
			UPDATE #TmpIOULst SET 
			@sIOUCount = @sIOUCount + wAmount,
			wRtnAmt = CASE WHEN @sRtnM > @sIOUCount THEN wAmount ELSE @sRtnM - (@sIOUCount - wAmount) END
						
			--Update NewID
			UPDATE #TmpIOULst SET
			wNewRowID = @sLoopStart - 1,
			@sLoopStart = @sLoopStart + 1
			WHERE wRtnAmt > 0

			INSERT INTO #ResulteChipTran
			(RowID
			,wTranType
			,wAgentCodeIn
			,wCashChip
			,wRemark
			,wAgentCode
			,wCName)
			SELECT 
			wNewRowID
			,'CR'
			,@sAgentCodeIn
			,wRtnAmt
			,N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 回M單 ' + wRefNo + ' ' + CAST(CONVERT(real,wRtnAmt/10000) AS VARCHAR(50)) + N'萬, 餘 ' + CAST(CONVERT(real,(wAmount - wRtnAmt)/10000) AS VARCHAR(50)) + N'萬'
			,@sAgentCode
			,@sAgentCName
			FROM #TmpIOULst WHERE wRtnAmt > 0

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
			,wCName)
			SELECT 
			@sLoopStart
			,CASE WHEN @sExChangeDiff > 0 THEN 'CS' ELSE 'CR' END
			,@sAgentCodeIn
			,@sExChangeDiffAmt * abs(@sExChangeDiff)  
			,N'B數單 ' + @sRefNo + N' - 匯差 ' + @sAgentCode + CASE WHEN @sExChangeDiff > 0 THEN N' 存入 ' ELSE N' 轉出 ' END + CAST(CONVERT(real,(@sExChangeDiffAmt * abs(@sExChangeDiff) )/10000) AS VARCHAR(50)) 
			+ N'萬 匯差率 ' + CAST(CONVERT(real,@sExChangeDiff) AS VARCHAR(50)) + N' 本地存款 ' + CAST(CONVERT(real,@sExChangeDiffAmt/10000) AS VARCHAR(50)) + N'萬'
			,@sAgentCode
			,@sAgentCName

			SET @sLoopStart = @sLoopStart + 1

			INSERT INTO #ResulteChipTran
			(RowID
			,wTranType
			,wAgentCodeIn
			,wCashChip
			,wRemark
			,wAgentCode
			,wCName)
			SELECT 
			@sLoopStart
			,CASE WHEN @sExChangeDiff < 0 THEN 'CS' ELSE 'CR' END
			,@sAgentCodeIn_ExChangeDiff
			,@sExChangeDiffAmt * abs(@sExChangeDiff)  
			,N'B數單 ' + @sRefNo + N' - 匯差  海匯1 ' + CASE WHEN @sExChangeDiff < 0 THEN N' 存入 ' ELSE N' 轉出 ' END + CAST(CONVERT(real,(@sExChangeDiffAmt * abs(@sExChangeDiff) ) /10000) AS VARCHAR(50)) 
			+ N'萬 匯差率' + CAST(CONVERT(real,@sExChangeDiff) AS VARCHAR(50)) + N' 本地存款 ' + CAST(CONVERT(real,@sExChangeDiffAmt/10000) AS VARCHAR(50)) + N'萬'
			,N'海匯1'
			,N'海匯1'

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
			,wCName)
			SELECT 
			@sLoopStart
			,'CR'
			,@sAgentCodeIn
			,@sExChangeDiffAmt
			,N'B數單 ' + @sRefNo + N' - 存澳門 ' + @sAgentCode + N' 轉出 ' + CAST(CONVERT(real,@sExChangeDiffAmt / 10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
			,@sAgentCode
			,@sAgentCName

			SET @sLoopStart = @sLoopStart + 1

			INSERT INTO #ResulteChipTran
			(RowID
			,wTranType
			,wAgentCodeIn
			,wCashChip
			,wRemark
			,wAgentCode
			,wCName)
			SELECT 
			@sLoopStart
			,'CS'
			,@sAgentCodeIn11_KoreaExChange
			,@sExChangeDiffAmt
			,N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 存澳門  韓國11  存入 ' + CAST(CONVERT(real,@sExChangeDiffAmt /10000) AS VARCHAR(50)) + N'萬' + @sSettleCurrCode
			,N'韓國11'
			,N'韓國11'

			SET @sLoopStart = @sLoopStart + 1

			----------------------------------存澳門---------------------------------------------
			
			INSERT INTO #ResulteChipTran
			(RowID
			,wTranType
			,wAgentCodeIn
			,wCashChip
			,wRemark
			,wAgentCode
			,wCName)
			SELECT 
			@sLoopStart
			,'CR'
			,@sAgentCodeIn11_KoreaExChange
			,@sExChangeDiffAmt * (SELECT wFxRate FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = 'HKD')
			,N'B數單 ' + @sRefNo + ' - ' + @sAgentCode + N' 存澳門  韓國11  轉出 ' + CAST(CONVERT(real,(@sExChangeDiffAmt * (SELECT wFxRate FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = 'HKD')) /10000) AS VARCHAR(50)) + N'萬 HKD' 
			,N'韓國11'
			,N'韓國11'

			SET @sLoopStart = @sLoopStart + 1

			INSERT INTO #ResulteChipTran
			(RowID
			,wTranType
			,wAgentCodeIn
			,wCashChip
			,wRemark
			,wAgentCode
			,wCName)
			SELECT 
			@sLoopStart
			,'CS'
			,@sAgentCodeIn
			,@sExChangeDiffAmt * (SELECT wFxRate FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = 'HKD')
			,N'B數單 ' + @sRefNo + N' - 存澳門 ' + @sAgentCode + N' 存入 ' + CAST(CONVERT(real,(@sExChangeDiffAmt * (SELECT wFxRate FROM #sCurrList WHERE wCurr = @sSettleCurrCode AND wToCurr = 'HKD')) /10000) AS VARCHAR(50)) + N'萬 HKD' 
			,@sAgentCode
			,@sAgentCName

			SET @sLoopStart = @sLoopStart + 1
			
		END

		-- Insert to table keep log
		--DELETE FROM eBPlayExchangeLog where wBPlayRefNo = @sRefNo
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
	    wStatus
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
		FROM #ResulteChipTran
				
	END

COMMIT TRAN ExchangeTran		
END TRY
BEGIN CATCH 
	    
	DECLARE @sA NVARCHAR(50);
	SET @sA = CAST(@@trancount AS NVARCHAR(10)) + ':' + CAST(XACT_STATE() AS NVARCHAR(10));
	IF XACT_STATE() != 0 AND @@trancount > 0 BEGIN
        ROLLBACK TRANSACTION;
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
	
		SELECT RowID,
			wTranType,
			wAgentCodeIn,
			wCashChip,
			wRemark,
			wAgentCode,
			wCName
		FROM #ResulteChipTran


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
