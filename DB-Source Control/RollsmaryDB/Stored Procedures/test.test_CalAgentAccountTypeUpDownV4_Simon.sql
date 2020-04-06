SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[test_CalAgentAccountTypeUpDownV4_Simon] (
	@pAgentList NVARCHAR(max),  --爲了方便處理,可以接收Json或單個Agent(不是Json格式)
	@pDate  DATE = NULL,  --null就GET今日
	@pFilterJson  NVARCHAR(MAX)  = N'{"ReturnAgentLimitParamIn":"Y"}'  
/*
	版面: 用於計算尊華會升降級  OP#32175, OP#34381
	FEATURE [新會籍] 尊華會條件優化
	2019-10-27_14:26:01  更新, 準備上Live Calculation Report List
	2019-10-27_18:36:17  Fix計算單場的Calculation, 只計菲律賓+西港再除以2 & 加上首次運行時不RecalAgentBalRollingDay
	2019-10-28_11:03:43  欠M及天數扣除"個人借貸" 參考spq.GetAgentCreditLabel OP#34768 欠M及天數 都要把戶口全線"凍結數"及"個人借貸"扣除後(原本已經扣除凍結數)
	2019-10-28_17:26:30  1.如果@pDate是一個月最後一日,則到期日爲今天的不算 2.到期日改爲按日對比, 如果算出的Date(e.g.2019-10-31) <= Current Date(2019-10-31),則當到期, 要更新等級 3.月轉碼只算本月/本月+向前(舊賬不算,不用向前推),單場/CheckIn要向前算
	2019-10-29_15:33:20  sms查即將降級, 只出即將降級(但現時不需要/升/降級的)
	2019-10-29_16:11:42  計算轉碼數那個LOGIC,拿走整個FOREIGN ROLLING, 不算海外單的轉碼, 需求From GZ-問題研究區 2019-10-29 16:11 ***simon**
	2019-10-29_17:22:20  尊悅 & 尊盈 的會籍日期, 每次都要更新(不管升級或降級), 用最近CheckIn的wYearMth去算, 如果不一樣, 就要更新(最後特別處理) ***simon***
	2019-10-30_10:51:19   單場要算AgentLevel = 3. (Fix AgentCodeIn:1800028479, 轉碼：5566萬，時間： 2019-10-12, 但沒升級到王者G06)
	2019-10-31_20:10:33   外線層級改爲N01, 外線加上H,去掉P, P是屬於太陽城的,傳單個戶口, 也要Exclude外線, 外線返回N01
	2019-11-01_09:32:38   傳某個戶口, 取上下線時, 也可能會是股東
	2019-11-02_15:21:34   加上 @pIsRecalAgentBal 
	2019-11-06_15:52:50  外線加上ShareGrp
	2019-11-12_16:17:19  有傳AgentList, 最近3日先有轉碼既尊華會, 也要先skip唔睇(手動除外, {"IsManual":"Y"})
	2019-11-19_10:03:38  OP#32175 FEATURE [新會籍] 尊華會條件優化


	OP#32175  Last updated on 2019-11-15 9:49 AM.
	 只改尊悅(玩家)
	 升級

	尊悅升級有兩個情況

	單場轉碼升級
	累計轉碼升級 (看本月加兩個月) (也是離場後即時的)
	升級是包所有 "單場轉碼" 和 "累計轉碼的數"
	如果跨月的數, 也需要計算作同一條數.

	降級/平級

	在月尾的時候, 看本月加前兩個月的全部轉碼, 如果不足夠, 平級的條件 (不計算已升級的轉碼數), 便會降級. 降級時會看他的轉碼能夠去到什麼層級, 然後便用最後轉碼日, 去延他們的會籍.

	(2020年) For example: 1 月這個客人是明星, 然後2月累計總轉碼達到了(本月加兩個月, 假設 12月沒有轉過碼), 離場後即時升級到明星+, 然後, 再轉了 190 萬, 現時的層級保留期是 (4月30日), 然後3月再轉多了 200萬. 好了, 去到最後的4月30日, 會看他的累計總轉碼會是多少, 本月加兩個月(不計算升級的轉碼), 只有390, 保留不了現時的層級, 但是, 因為3月的時候, 有(單場轉碼的條件達標), 他現時會降至 "明星", 然他的時間, 會用 "最後轉碼月份" 去延伸, 所以, 最新的層級保留時間, 會是"5月31日" 會籍時間, 會是 "9月30日".
	降級的時候, 需要首先看 "累計轉碼" 達到什麼標準 然後再看 "單場轉碼" 有沒有達標準.
	降級時, 是用 "最後轉碼月" 來延伸他們的會籍時間.

	月轉碼現時是用Review的日子算Extend層級日期.
	1.單場跟所有轉碼卡(wRollTranNo)算一個月, 按最後離場的時間算這張轉碼卡是屬於哪一個月,整張轉碼卡都是
	2.月轉碼, 累計按帳房月份,  並且不能能mAgentRollingDay的來算
	目標: 按升級的時間Cut開轉碼
	CaseA: 如果本月+上2個月夠升級, 或本月單場滿足升級, 則不用Cut上 次轉碼時間
	CaseB:如果不滿足升級, 則要Cut上次轉碼時間, 看跌落到哪個層級
	用轉碼時間去Cut,  即eRollTranDtl的.wRollDateTime去Cut
	3.上個月的單場算不算待確認, 暫時只算本月.
	回覆: 如果是單場 就用單場的月份... 去延長級別日期
	又改了... 他們 累計又想用最後轉碼日期去延長(只限尊悅)


	需求: updated on 2019-10-14 5:04 PM
	1.尊華
		尊華, 沒有層級保留期.

	2.尊悅(玩家)  mAgent.wAgentType='GAMBLERS'
		王者 G06 > 星級 G05 > 準星級G04 > 明星+ G03 > 明星 G02 > 新星 G01

		G01 - 玩家身份開工 
		G02 - (單場) 轉碼達200萬 | 當月+向前2個月(OP#32175要除開上次會籍轉碼數)轉碼達1000萬
		G03 - (單場) 轉碼達500萬 | 當月+向前2個月(OP#32175要除開上次會籍轉碼數)轉碼達2000萬
		G04 - (單場) 轉碼達1000萬 | 當月+向前2個月(OP#32175要除開上次會籍轉碼數)轉碼達4000萬
		G05 - (單場) 轉碼達1500萬 | 當月+向前2個月(OP#32175要除開上次會籍轉碼數)轉碼達6000萬
		G06 - 	(單場) 轉碼達5000萬 | 當月+向前2個月(OP#32175要除開上次會籍轉碼數)轉碼達2億

		身份保留週期 
		G01 - 本月+6個月(這個是會籍日期, 降去尊華的日期)
		G02~G06 - 當月+2個月(這個是級別日期)

		•升級：必需符合條件1或條件2其中一樣(當月+2個月)  2 個 OR case
		•維持等級：週期內滿足條件1或條件2其中一樣，刷新到期日(當月+2個月)
		•降級：到期日計算時，仍不滿足條件1或條件2，即時降級

		尊悅的層級保留期 :  請看列表
		新星只會有 會籍日期 : 本月+6個月, 便會降番落去 尊華, 沒有層級保留期.
		•A數、B數（只計菲律賓+西港再除以2）、即出數 (不包已即出數)、海外點數的本戶線轉碼
		轉碼數看: 本月+ 2個月(3個月), 然後按照最後一次達標的時間去延伸他的會籍日期&層級日期 < 這個動作是每天更新的. 需要查看所有尊悅戶口. 
		尊悅現時, 所有上下線, 都是獨立去計算. 
		王者現時會降級!!!!!!!!!!


	3.尊盈(代理) --沒有股本  mAgent.wAgentType='AGENT'
		至尊 A04 > 卓越 A03 > 金太陽  A02 > 太陽  A01
		A01 - 本戶連下線月轉碼2,000萬以下戶口
		A02 - 本戶連下線月轉碼2,000萬或以上，5,000萬以下戶口 | 本戶當月轉碼天數10天或以上(1個月內, 有10天轉碼入場天數)rolling day, 每天那怕轉 10次碼, 也當1次.
		A03 - 本戶連下線月轉碼5,000萬或以上，3億以下戶口
		A04 - 本戶連下線月轉碼3億或以上戶口

		•升級：必需符合條件1或條件2其中一樣(當月+1個月)
		•維持等級：週期內滿足條件1或條件2其中一樣，刷新到期日(當月+1個月)
		•降級：到期日計算時，仍不滿足條件1或條件2，即時降級

		***** 更新了. 2019/10/03
		尊盈的層級保留期 : 本月+1個月      金太陽 | 卓越 | 至尊
		太陽只會有 會籍日期 : 本月+6個月, 便會降番落去 尊華, 沒有層級保留期.
		•A數、B數（只計菲律賓+西港再除以2）、即出數(不包已即出數)、海外點數的本戶連下線轉碼
		轉碼數看: 本月, 然後按照最後一次達標的月份去延伸他的會籍日期&層級日期    < 這個動作是每天更新的 

	4.尊皇(代理)  --有股本  mAgent.wAgentType='AGENT'  &  mAgentBal.wCapitalAmt + wForeignCapitalAmt > 0
		非凡股東 S02 > 股東  S01
		S01 - 股東及二線股東
		S02 - 本戶連下線月轉碼8億或以上戶口   |    欠M不超過60天

		尊皇的層級保留期 : 本月+1個月 非凡股東
		股東 : 只要有股本, 便會是股東

		•升級：必需符合條件1+條件2。(當月+1個月)
		•維持等級：週期內滿足條件1+條件2，刷新到期日(當月+1個月)
		•降級：到期日計算時，仍不滿足條件1或條件2，即時降級

		***** 更新了. 2019/10/03
		•A數、B數（只計菲律賓+西港再除以2）、即出數(不包已即出數)、海外點數的本戶連下線轉碼

		轉碼數看: 當月 
		更新 : (2019/09/03) 當股本有變動的時候, 即時update 他的身份. 

	分析 ******
	   P1 正常的運行(不是第一次上線)

	   P2.IsFirstRun 第一次上線時(分析)
		  P2.1 尊華 
		  P2.2 尊悅(玩家)  
			CHECKIN(開工):  本月 + 前6個月有沒CheckIn,  
			ONE_GAME_ROLLING(單場):單場只需要算最近三個月即可,e.g.8,9,10,因爲8月單場符合, 層級有效期最長也是到10月底
			MONTH_ROLLING(轉碼) : 因爲過期時間是本月+2個月, 初始數據時要向前推3個階段月,算3次, Case 1: 10月當月+向前2個月轉碼達XXX萬, Case 2: 9月當月+向前2個月轉碼達XXX萬, Case 3: 8月當月+向前2個月轉碼達XXX萬
		  P2.3 尊盈(代理)
			CHECKIN(開工): 本月 + 前6個月有沒CheckIn,
			MONTH_ROLLING_WITH_DOWNLINE(轉碼): 要分別算2個月, Case1.10月轉碼(有效期到11月30) ,Case 2: 9月轉碼(有效期到10月31)
			THIS_MONTH_ROLLING_DAY(入場天數):算一個月,要分別算2次. Case1.10月(有效期到11月30) Case 2: 9月(有效期到10月31)
		  P2.4 尊皇(股東)
			ROLLING_WITH_DOWNLINE_IOU: 轉碼 + 欠M不超過60天, 要分別算2個月

	調用到這個的SP的位置
	util.GenReportCalAgentAccountTypeUpDownV4
	spa.SetQueProcsDaily_S01_IOUOverdue100Days
	spa.DailyAgentAccountTypeUpDownV4
	sunerp.spq.GetSMSDailyRollingV3
	sunerp.spa.SetSMSQueProcs_AccountTypeKeep


*/

/*
@pFilterJson
"ReturnAgentLimitParamIn":"Y" --Default  Y, 用於sms用,只返回傳過來的 但[spa].[DailyAgentAccountTypeUpDownV4] 調用時要傳N, 因爲要找下線
"ComingDegradeBeforeDay":"15"  --用於查降級前多少天未達到維持層級轉碼。發sms用,  
"IsFirstRun":"Y":  首次運行, 不管過期不過期, 全部Update,並且計算月份要延長可能到期前
"IsRunGamblersList":"N" 不睇玩家, 爲了測試方便睇數據
"IsRunAgentList":"N" 不睇Agent, 爲了測試方便睇數據
"IsRunOtherLineGrp": "N" 不睇外線, 爲了測試方便睇數據
"IsRunShareList":"N", 不睇股東, 爲了測試方便睇數據
"IsLimitNeedUpDown":"Y" 只睇升降級, 用於測試方便睇數據
"IsLimitHasUpdate":"Y" 只睇有更新, 用於測試方便睇數據
*/
)
AS 

/*
exec [spa].[CalAgentAccountTypeUpDownV4] '' 
exec [spa].[CalAgentAccountTypeUpDownV4] '1000048718' 
exec [spa].[CalAgentAccountTypeUpDownV4] '1000048718', null, N'{"IsFirstRun":"Y"}' 
exec [spa].[CalAgentAccountTypeUpDownV4] N'[{"wAgentCodeIn":"1000010180"},{"wAgentCodeIn":"1000049328"},{"wAgentCodeIn":"1000010253"}]', '2019-04-06'
exec [spa].[CalAgentAccountTypeUpDownV4] N'[{"wAgentCodeIn":"1000010180"},{"wAgentCodeIn":"1000049328"},{"wAgentCodeIn":"1000010253"}]', '2019-04-06',N'{"ComingDegradeBeforeDay":"15"}' 
exec [spa].[CalAgentAccountTypeUpDownV4] N'[{"wAgentCodeIn":"1000010180"},{"wAgentCodeIn":"1000049328"},{"wAgentCodeIn":"1000010253"}]', '2019-04-06',N'{"ReturnAgentLimitParamIn":"Y"}' --Resut僅顯示傳進去的Agent
*/
BEGIN
	SET NOCOUNT ON;
	--所有查詢 With NoLock
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	/*
		2019-10-17 SP主要Logic處理

		***Part01***  
		Declare Variable

		***Part02***  
		Create temp Table
		
		***Part03***  
		取得AgentList & 初始值
		
		***Part04*** 
		取得現時AgentList的層級信息

		***Part05***  
		Calculation計算玩家要升級, 保留身份, 還是不升級

		***Part06***  
		Calculation計算Agent要升級, 保留身份, 還是不升級

		***Part07***  
		Calculation計算股東要升級, 保留身份, 還是不升級
		
		***Part08***
		根據上面算出來玩家, Agent,股東的信息, 計算最終是要升級, 保留身份, 還是不升級

	*/

	--------------***Part01***  Declare Variable-------------------------------------------
	BEGIN
		DECLARE @sIsTestModel INT = 0; --開發階段, 方便debug, @sIsTestModel = 1時, 會Select一些額外的內容

		CREATE TABLE #sAgentList_CalAgentAccountTypeUpDown (
			wIndex INT IDENTITY(1,1),
			wAgentCodeIn varchar(14)
		);

		--外面傳進來的Param 參數, 用於過濾一些Param
		DECLARE @pComingDegradeBeforeDay	INT = 0, --用於查降級前多少天未達到維持層級轉碼。發sms用
				@pReturnAgentLimitParamIn	VARCHAR(1) = 'Y',  ---Y/N  Y僅Return傳進來的AgentList, Default Y
				@pIsFirstRun				VARCHAR(1) = 'N', --首次運行, 不管過期不過期, 全部Update,並且計算月份要延長可能到期前 Default N
				@pIsRunGamblersList			VARCHAR(1) = 'Y',--是否運行玩家,, Default Y RUN
				@pIsRunAgentList			VARCHAR(1) = 'Y',--是否運行Agent, Default Y RUN
				@pIsRunOtherLineGrp			VARCHAR(1) = 'Y',--是否運行外線, Default Y RUN
				@pIsRunShareList			VARCHAR(1) = 'Y', --是否運行股東,不睇股東, Default Y RUN
				@pIsLimitNeedUpDown			VARCHAR(1) = 'N', --只睇升降級, 用於測試方便睇數據 Default N
				@pIsLimitHasUpdate			VARCHAR(1) = 'N', --只睇有更新, 用於測試方便睇數據, Default N
				@pIsRecalAgentBal			VARCHAR(1) = 'Y',--是否Recal RecalAgentBal
				@pIsManual					VARCHAR(1) = 'N',--是否手動, 手動不會去除最近3天轉碼的Agent
				@pIsTestModel				INT = 0;

		DECLARE 
			@sCurDateTime					DATETIME2(7) = dbo.fnUTC8Now(), --當前時間
			@sIsCalDateInLastDayOfMonth     VARCHAR(1),--Y/N 如果@pDate是一個月最後一日,則到期日爲今天的不算, 並且有效期改爲按日對比
			@sCurYearMth_YearMthList		VARCHAR(6), --本月 #sYearMthList where wMthCount = 0
			@sLastYearMth_YearMthList		VARCHAR(6), --上月 #sYearMthList where wMthCount = 1
			@sLoopMth						INT = 6,
			@sShareLoopMth					INT = 2,
			@sLoopYearMth					VARCHAR(6),
			@s10K							NUMERIC(18,4) = 10000, --萬
			@sCheckInMemberDateAddMonth		INT = 6 ,--CheckIn後會籍日期跟着CheckIn的月份更新,  本月+6個月( aatudr.MemberDateAddMonth FROM SUNERP.dbo.AgentAccTypeUpDownRule aatudr WHERE aatudr.RuleCheckType = 'CHECKIN')
			@sCountAgentParamIn				INT,---外面傳進來的Agent數據, 用於外線時Check是否要Join
			@sLoopIndex						INT = 0, --用來Loop AgentList Recal util.RecalAgentBalRollingDay
			@sRecalAgentCodeIn				VARCHAR(14),--用於Recal  util.RecalAgentBalRollingDay, 如果有傳AgentList時, 爲了Data的準確, 會重新算.
			@sLongTermDateTime				DATETIME2(7) = '2099-12-31 23:59:59', --永久用2099
			@sShareMarkerNoReturnDay_S02	INT, ----股東 S02 欠M不超過60天 - (SUNERP.dbo.AgentAccTypeUpDownRule AS aatudr aatudr.AccountType = 'S02')
			@sShareRollingUpAmt10K_S02		NUMERIC(18, 4),---股東, S02 - 本戶連下線月轉碼到8億(SUNERP.dbo.AgentAccTypeUpDownRule AS aatudr aatudr.AccountType = 'S02')
			
			@sShareCurPeriod				VARCHAR(6), ----暫時沒有用到, V3有,  用於算股東的當月  
			@sAgentCurPeriod				VARCHAR(6); ----暫時沒有用到, V3有, 用於算代理/玩家的當月
			--@sLastDateOfLastYearMth   DATETIME2(7), --已經不用, 因爲欠M天數只算現時


		SET @sCurDateTime = ISNULL(@pDate, @sCurDateTime); --有傳Date當前時間取傳的

		SET @pDate = ISNULL(@pDate, @sCurDateTime); ---沒有Date GET今日
		SET @sShareCurPeriod = FORMAT(DATEADD(DAY, 0, @sCurDateTime), 'yyyyMM');--暫時沒有用到, V3有
		SET @sAgentCurPeriod = FORMAT(DATEADD(DAY, 0, @sCurDateTime), 'yyyyMM');--暫時沒有用到, V3有

		SET @sIsCalDateInLastDayOfMonth =  IIF(EOMONTH(@pDate) = @pDate, 'Y','N'); --Check是否是一個月最後一天
		--@sLastDateOfLastYearMth已經不用  SET @sLastDateOfLastYearMth = FORMAT(DATEADD(DAY,-1,CAST( FORMAT(DATEADD(DAY, 0, @sCurDateTime), 'yyyy-MM-01') AS DATE)),'yyyy-MM-dd') + ' 23:59:59' --上月最後一天, 用於算股東上月欠M天數

	END
	--------------END ***Part01***  Declare Variable--------------------------------------

	--------------***Part02***  Create Temp Table-------------------------------------------
	BEGIN
		CREATE TABLE #sRtnList (
			wRowIndex	INT IDENTITY(1, 1), --用於查回自己方便一些
			wAgentCodeIn VARCHAR(14),
			wDate	   DATE, --當前的日期
			wAgentType  VARCHAR(15),
			wRuleGroup VARCHAR(14),--GAMBLER/AGENT/SHARE
			wYearMth  VARCHAR(6),--當前的年月, wAccountType_Snapshot會用這個Check			
			wHasUpdate VARCHAR(1),--Y/N  需要升降級或更新
			wIsNeedUpDown VARCHAR(1),--Y/N 需要升降級
			wIsNeedRefreshDate VARCHAR(1),----Y/N 需要更新日期
			wRuleCheckType_Cal VARCHAR(50),--中的Rule
			wYearMth_Cal  VARCHAR(6),--中Rule的年月
			wAccountType_Org VARCHAR(10),--AccountType, 當前的
			wAccountType_Cal VARCHAR(10),--AccountType,實時算的, 不考慮過期問題, 未過期的, 降級的, 同時會顯示爲階級的.
			wAccountType_New VARCHAR(10), --AccountType,新的, 加上過期處理, 未過期的, 不變.
			wRollingAmtHKD_Month  NUMERIC(18,4), --月結的轉碼
			wRollingAmtHKD_OneGame NUMERIC(18,4), --單場的轉碼
			wRollingDay  INT,--轉碼天數(用於代理)
			wIOUOverDay	 INT, --欠M天數(用於股東)			
			wRollingAmtHKD_Month_In_Cal  NUMERIC(18,4), --中的Rule層級需要的--月結的轉碼
			wRollingAmtHKD_OneGame_In_Cal NUMERIC(18,4), --中的Rule層級需要的--單場的轉碼
			wRollingDay_In_Cal  INT,--中的Rule層級需要的--轉碼天數(用於代理)
			wIOUOverDay_In_Cal	 INT, --中的Rule層級需要的--欠M天數(用於股東)
			wMemberDate_Org DATETIME2(7),--會籍日期, 當前的
			wMemberDate_Cal DATETIME2(7),--會籍日期, 實時算的
			wMemberDate_New DATETIME2(7),----會籍日期, 新的
			wLevelDate_Org DATETIME2(7),---層級日期,當前的
			wLevelDate_Cal DATETIME2(7),---層級日期,實時算的
			wLevelDate_New DATETIME2(7), --層級日期,新的
			wAccountTypeGroup_Org VARCHAR(1), ---舊的AccountType的第一個字母  N/A/S
			wAccountTypeGroup_AgentType VARCHAR(1),--現在的身份 G/A/S
			wAccountTypeGroup_Cal VARCHAR(1), ---計算的AccountType的第一個字母  N/A/S
			wAccountTypeGroup_New VARCHAR(1), ---新的AccountType的第一個字母  N/A/S
			wRuleGade_Org INT,--舊的級別Gade
			wRuleGade_Cal INT,--計算的級別Gade
			wRuleGade_New INT,--新的級別Gade(加上過期)
			wComingDegradeDay  INT,--多少天後會降級(未達到維持層級,計算還有多少天會過期)
			wNeedRollingAmtHKD_OneGame_ToNextGade NUMERIC(18,4), --單場轉碼達等值港幣[XXX萬]，即晉升 200萬
			wMoreRollingAmtHKD_ToNextGade NUMERIC(18,4), --月結前多轉碼達等值港幣[XXX萬]，即晉升  3000萬
			wThisGameMoreRollingAmtHKD_ToNextGade NUMERIC(18,4), --本場轉碼達等值港幣[XXX萬]，即晉升(wNeedRollingAmtHKD_OneGame_ToNextGade &  wThisGameMoreRollingAmtHKD_ToNextGade取最小)
			wNeedRollingAmtHKD_OneGame_ToKeepGade NUMERIC(18,4), --單場轉碼達等值港幣[XXX萬]，便能保持
			wMoreRollingAmtHKD_ToKeepGade NUMERIC(18,4), --月結前需多轉碼等值港幣[XXX萬]， 便能保持
			wNewRuleRid BIGINT, --中的Rule
			wYearMth_CheckIn VARCHAR(6), --CheckIn的月份,CheckIn後會籍日期跟着CheckIn的月份更新,  本月+6個月

			--2019-11-19_10:41:44 OP#32175 新增
			wIsLevelUp  CHAR(1), --是否升級層級(e.g.A01-->A02)
			wIsManual  CHAR(1), -- Y/N是否計算會籍或手動編輯會籍
			wIsManualChangeAcctType CHAR(1),--Y/N是否 手動編輯會籍
			wIsUpdAccTypeMemberDt CHAR(1),--Y/N 是否更新MemberDate的DateTime
			wIsUpdAccTypeLevel CHAR(1), --Y/N 更新AccountType或LevelDate的DateTime
			wRollingMaxDate  DATETIME2(7), --轉碼最大時間,用於更新MemberDate,  或者升/降到G01/A01
			wUsedRollingStartDt  DATETIME2(7), --升級用到的轉碼 (開始時間)>
			wUsedRollingEndDt  DATETIME2(7), --升級用到的轉碼 (結束時間) <=
			wOneGameRolling_RollTranNo VARCHAR(14),--單場轉碼的RollTranNo
			wSysRemark NVARCHAR(1500), --系統備註, .g.  Fix Data時可以標記
			wUpdDataSource  VARCHAR(50), --更新來源
			wUpdDataAction VARCHAR(20), --更新方法
			wUpdDataTableName VARCHAR(50), --更新的Table
			wUpdDataTableRid INT
			--END 2019-11-19_10:41:44 新增
		);

		--用於查舊的RuleGade
		CREATE TABLE #sRuleGadeList (
			wAccountType VARCHAR(10),
			wRuleGade int
		);

		----B數要算的公司（只計菲律賓+西港再除以2）
		CREATE TABLE #sBPlayCompList(
			wCompNo INT,
			wCageCodeIn VARCHAR(14)
		);


		--將傳進來的戶口或查得所有的戶口分爲三個類型: 玩家/Agent(戶口)/股東
		--玩家AgentList
		CREATE TABLE #sGamblersList (		
			wAgentCodeIn	VARCHAR(14),
			wAgentLevel		INT
		)
		--Agent(戶口)AgentList
		CREATE TABLE #sAgentList (		
			wAgentCodeIn	VARCHAR(14)
		)

		--用於最近3日先有轉碼既尊華會, 先skip唔睇
		CREATE TABLE #sNewAgentList (		
			wAgentCodeIn	VARCHAR(14)
		)

		--外線Line
		CREATE TABLE #sOtherLine (
			wLineGrp	NVARCHAR(10)
		)

		--外線戶口, 玩家/Agent都不看外線
		CREATE TABLE #sOtherLineGrpList (		
			wAgentCodeIn	VARCHAR(14)
		)

		--股東
		CREATE TABLE #sShareAgentList (		
			wAgentCodeIn	VARCHAR(14)
		)


		--用於查最近多少個月
		CREATE TABLE #sYearMthList (
			wYearMth	VARCHAR(6),
			wMthCount	INT
		)

		--玩家 (單場) 轉碼達標的List
		CREATE TABLE #sGamblersRollingOneGameList (
			wAgentCodeIn	VARCHAR(14),
			wRollingDate  DATE,--單場轉碼日期, 用於計算會籍日期&層級日期, 因爲轉碼數看: 本月, 然後按照最後一次達標的月份去延伸他的會籍日期&層級日期 
			wAccountType_Cal VARCHAR(10),
			wRollingAmtHKD_OneGame NUMERIC(18,4),
			wRollingAmtHKD_OneGame_In_Cal NUMERIC(18,4), --中的Rule層級需要的--單場的轉碼
			wRuleGade  INT,
			wRuleRid  INT,
			wRuleCheckType_Cal VARCHAR(50),--中的Rule
			wYearMth_Cal  VARCHAR(6),--中Rule的年月
		)

		--玩家 當月+向前2個月轉碼
		CREATE TABLE #sGamblerRolling (		
			wAgentCodeIn	VARCHAR(14),
			wYearMth  VARCHAR(6),--符合層級的月份,因爲過期時間是本月+2個月, 初始數據時要向前推3個階段月, Case 1: 10月當月+向前2個月轉碼達XXX萬, Case 2: 9月當月+向前2個月轉碼達XXX萬, Case 3: 8月當月+向前2個月轉碼達XXX萬
			wAccountType	VARCHAR(10),		
			wRollingAmtHKD_Month	NUMERIC(22,4)
		);

		--玩家符合的層級
		CREATE TABLE  #sGamblerRollingInRule (
			wAgentCodeIn	VARCHAR(14),
			wYearMth  VARCHAR(6),--符合層級的月份, 一般是當前月份, 但單場的, 可能查到是上月才符合條件的.
			wRuleGade	INT,
			wAccountType_Cal VARCHAR(10),
			wRuleRid BIGINT,
			wRuleCheckType_Cal VARCHAR(50),--中的Rule
			wRollingAmtHKD_Month_In_Cal  NUMERIC(18,4), --中的Rule層級需要的--月結的轉碼
			wRollingAmtHKD_OneGame_In_Cal NUMERIC(18,4) --中的Rule層級需要的--單場的轉碼
		);

		--用來判斷最近6個月是否有CheckIn
		CREATE TABLE #sAgentCheckInList (
			wRuleGroup VARCHAR(14),--GAMBLER/AGENT/SHARE
			wAgentCodeIn	VARCHAR(14),
			wYearMth  VARCHAR(6)--最近的月份,
		);

		--代理轉碼
		CREATE TABLE #sAgentRollingList (		
			wAgentCodeIn	VARCHAR(14),
			wYearMth		VARCHAR(6),---因爲是按月算, 所以要區分月
			wAccountType	VARCHAR(10),		
			wRollingAmtHKD		NUMERIC(22,4)
		)
		-- 本戶當月轉碼天數天數
		CREATE TABLE #sAgentRollingDayList (
			wAgentCodeIn	VARCHAR(14),
			wYearMth		VARCHAR(6),---因爲是按月算, 所以要區分月
			wRollingDay		int
		);

		--代理符合的層級
		CREATE TABLE  #sAgentRollingInRule (
			wAgentCodeIn	VARCHAR(14),
			wYearMth  VARCHAR(6),--符合層級的月份, 一般是當前月份, 但單場的, 可能查到是上月才符合條件的.
			wRuleGade	INT,
			wAccountType_Cal VARCHAR(10),
			wRuleCheckType  VARCHAR(50),
			wRuleRid BIGINT,
			wRollingAmtHKD_Month_In_Cal  NUMERIC(18,4), --中的Rule層級需要的--月結的轉碼
			wRollingDay_In_Cal  INT--中的Rule層級需要的--轉碼天數(用於代理)
		);

		--股東轉碼
		CREATE TABLE #sShareRollingList (
			wAgentCodeIn	VARCHAR(14),
			wYearMth		VARCHAR(6),---因爲是按月算, 所以要區分月
			wAccountType_Org VARCHAR(10),		
			wRollingAmtHKD		NUMERIC(22,4)
		);

		--股東 用於算欠M不超過xx天
		CREATE TABLE #sShareMarkerDownLineAgent(
			wAgentCodeIn		VARCHAR(14),
			wLvlAgentCodeIn		VARCHAR(14)
		);

		--股東, 用於算欠M, 查股東沒有壞賬的戶口List
		CREATE TABLE #sShareNonBadDebtLst (
			wAgentCodeIn		VARCHAR(14),
		);

		--股東,  欠M多少天, 用於查是否"欠M不超過60天", 只算現時的, 欠M不超過60天的才算
		CREATE TABLE #sShareIOUOverDayLst (
			wAgentCodeIn	VARCHAR(14),
			wIOUOverDay	   INT
		);

		--股東, 欠M天數不超過60天的, 先睇欠M天符合條件, 再睇轉碼
		CREATE TABLE #sShareAgentList_InIOUOverDayRule (
			wAgentCodeIn	VARCHAR(14)
		);

		 --股東, 符合條件的
		CREATE TABLE #sShareRollingInRule  (
			wAgentCodeIn VARCHAR(14),
			wYearMth		VARCHAR(6),
			wAccountType_Org VARCHAR(10),
			wRollingAmtHKD NUMERIC(18, 4),
			wIOUOverDay INT,
			wRuleGade_Cal INT,
			wAccountType_Cal VARCHAR(10), 
			wRuleRid_Cal INT,
			wRuleCheckType_Cal VARCHAR(50),--中的Rule
			wRollingAmtHKD_Month_In_Cal  NUMERIC(18,4), --中的Rule層級需要的--月結的轉碼
			wIOUOverDay_In_Cal	 INT --中的Rule層級需要的--欠M天數(用於股東)
		);


	END
	------------END ***Part02***  Create Temp Table---------------------------------------

	------------***Part03***  取得AgentList & 初始值------------------------------------------
	BEGIN		
	  
	    --用於取得額外的Filter
		SELECT TOP 1  @pComingDegradeBeforeDay = ComingDegradeBeforeDay, 
					  @pReturnAgentLimitParamIn = ReturnAgentLimitParamIn,
					  @pIsTestModel = IsTestModel,
					  @pIsFirstRun = IsFirstRun,
					  @pIsRunGamblersList = IsRunGamblersList,
					  @pIsRunAgentList = IsRunAgentList,
					  @pIsRunOtherLineGrp = IsRunOtherLineGrp,
					  @pIsRunShareList	= IsRunShareList, --是否運行股東,不睇股東, Default Y RUN
					  @pIsLimitNeedUpDown = IsLimitNeedUpDown, --只睇升降級, 用於測試方便睇數據 Default N
					  @pIsLimitHasUpdate	= IsLimitHasUpdate, --只睇有更新, 用於測試方便睇數據, Default N
					  @pIsRecalAgentBal = IsRecalAgentBal,
					  @pIsManual = IsManual
			FROM OPENJSON(@pFilterJson)
			WITH(
			  ComingDegradeBeforeDay INT,
			  ReturnAgentLimitParamIn VARCHAR(1),
			  IsTestModel INT,
			  IsFirstRun VARCHAR(1),
			  IsRunGamblersList VARCHAR(1),
			  IsRunAgentList VARCHAR(1),
			  IsRunOtherLineGrp VARCHAR(1),
			  IsRunShareList			VARCHAR(1),  --是否運行股東,不睇股東, Default Y RUN
			  IsLimitNeedUpDown			VARCHAR(1), --只睇升降級, 用於測試方便睇數據 Default N
			  IsLimitHasUpdate			VARCHAR(1), --只睇有更新, 用於測試方便睇數據, Default N
			  IsRecalAgentBal			VARCHAR(1),
			  IsManual					VARCHAR(1) --是否手動
			);

		--設置一些Default Value
		SET @sIsTestModel = @pIsTestModel;
		SET @pIsRunGamblersList = IIF(ISNULL(@pIsRunGamblersList,'') <> 'N','Y','N');--Default run
		SET @pIsRunAgentList = IIF(ISNULL(@pIsRunAgentList,'') <> 'N','Y','N');--Default run
		SET @pIsRunOtherLineGrp  = IIF(ISNULL(@pIsRunOtherLineGrp,'') <> 'N','Y','N');--Default run
		SET @pIsRunShareList  = IIF(ISNULL(@pIsRunShareList,'') <> 'N','Y','N');--Default run
	    SET @pIsLimitNeedUpDown  = IIF(ISNULL(@pIsLimitNeedUpDown,'') <> 'Y','N','Y');--Default N
		SET @pIsLimitHasUpdate  = IIF(ISNULL(@pIsLimitHasUpdate,'') <> 'Y','N','Y');--Default N


		----CheckIn後會籍日期跟着CheckIn的月份更新,  本月+6個月
	    SELECT @sCheckInMemberDateAddMonth = aatudr.MemberDateAddMonth
			FROM SUNERP.dbo.AgentAccTypeUpDownRule aatudr 
			WHERE aatudr.RuleCheckType = 'CHECKIN'

		--取得股東 S02的Rule的設置(轉碼達8億, 欠M天數不超過多少天), 以方便後面處理.
		SELECT TOP 1 @sShareRollingUpAmt10K_S02 =  aatudr.RollingUpAmt10K,
				  @sShareMarkerNoReturnDay_S02 = aatudr.MarkerNoReturnDay
			FROM SUNERP.dbo.AgentAccTypeUpDownRule AS aatudr 
			WHERE aatudr.RuleGroup = 'SHARE' AND aatudr.AccountType = 'S02' AND aatudr.RuleCheckType = 'ROLLING_WITH_DOWNLINE_IOU'

		--取得RuleGade
		;WITH cteRuleGadeList AS (
			SELECT aatudr.AccountType,MIN(aatudr.RuleGade) AS RuleGade
				FROM SUNERP.dbo.AgentAccTypeUpDownRule aatudr
				GROUP BY aatudr.AccountType
		)
		INSERT INTO #sRuleGadeList(wAccountType, wRuleGade)	
			SELECT crgl.AccountType, crgl.RuleGade FROM cteRuleGadeList crgl

		
		--B數（只計菲律賓+西港再除以2）
		INSERT INTO #sBPlayCompList(wCompNo, wCageCodeIn)
			SELECT mc.wCompNo,mc.wCageCodeIn		
				FROM dbo.mCage AS mc INNER JOIN		
				dbo.mCompany AS c ON c.wCompNo = mc.wCompNo
				WHERE (c.wLocationGrp = 'philip02' OR c.wCompNo = 54) AND c.wStatus = 'A' AND c.wNotForRolling = 0 AND mc.wStatus = 'A';

		-- Get Loop Period, 用於查本月 + 前幾個月
		WHILE @sLoopMth >= 0 BEGIN
			INSERT INTO #sYearMthList (wYearMth, wMthCount)
			SELECT
				CONVERT(VARCHAR(6), CAST(DATEADD(MONTH, @sLoopMth * -1, @sCurDateTime) AS DATETIME2), 112), 
				@sLoopMth

			SET @sLoopMth = @sLoopMth -1
		END

		--本月的月份, 上月的月份
		SELECT TOP 1 @sCurYearMth_YearMthList = syml.wYearMth FROM #sYearMthList AS syml WHERE syml.wMthCount = 0;
		SELECT TOP 1 @sLastYearMth_YearMthList = syml.wYearMth FROM #sYearMthList AS syml WHERE syml.wMthCount = 1
		 
		--參數或以接受單個Agent或Json格式的多個Agent List
		IF ISNULL(@pAgentList,'') <> '' 
		BEGIN
		   IF  @pAgentList LIKE '%{%'
		   BEGIN
	   			INSERT #sAgentList_CalAgentAccountTypeUpDown(wAgentCodeIn)
				 SELECT wAgentCodeIn
					FROM OPENJSON(@pAgentList)
					WITH(
					 wAgentCodeIn varchar(14)
					);
		   END
		   ELSE 
		   BEGIN
		 		INSERT #sAgentList_CalAgentAccountTypeUpDown(wAgentCodeIn)
					VALUES(@pAgentList);
		   END
		   
			--默認僅顯示傳進來的AgentList
			SET @pReturnAgentLimitParamIn = IIF(ISNULL(@pReturnAgentLimitParamIn,'') <> 'N','Y','N');

		END

		--傳進來的AgentList數量
		SELECT @sCountAgentParamIn = COUNT(1) FROM #sAgentList_CalAgentAccountTypeUpDown AS salcaatud;

		--如果沒有傳AgentList進來, 則返回所有AgentList
		IF @sCountAgentParamIn = 0
		BEGIN
			SET @pReturnAgentLimitParamIn = 'N';
		END


		--爲了數據準確, 有傳AgentList時, 就Recal一下, 爲了算轉碼準一些
		IF @sCountAgentParamIn > 0
		BEGIN
			IF ISNULL(@pIsFirstRun,'') <> 'Y' AND ISNULL(@pIsRecalAgentBal,'') <> 'N' --首次運行時, 不RecalAgentBalRollingDay
			BEGIN
				SET @sLoopIndex = 1
				PRINT('RecalAgentBal')
				WHILE @sLoopIndex <=  @sCountAgentParamIn
				BEGIN
					SELECT TOP 1 @sRecalAgentCodeIn = salcaatud.wAgentCodeIn FROM #sAgentList_CalAgentAccountTypeUpDown AS salcaatud WHERE salcaatud.wIndex = @sLoopIndex;
					EXEC util.RecalAgentBalRollingDay @sRecalAgentCodeIn, @pDate, @pDate, 0, '', 'N', 'Y'
					SET @sLoopIndex = @sLoopIndex +  1;
				END
			END
		END

		
		--先取得外線戶口
		INSERT INTO  #sOtherLine (wLineGrp)
			SELECT wLineGrp FROM [dbo].[fnAgentAccountTypeUpDownV4OtherLine]()

		--處理所有戶口
		IF @sCountAgentParamIn = 0
		BEGIN
			--取得所有的戶口		

			-- 外線 List
			INSERT INTO #sOtherLineGrpList ( wAgentCodeIn )		
			SELECT DISTINCT ma.wAgentCodeIn 
			FROM dbo.mAgent ma
			INNER JOIN #sOtherLine col
				ON (col.wLineGrp = ma.wLineGrp OR col.wLineGrp = ma.wShareGrp) --外線加上ShareGrp
				LEFT JOIN #sAgentList_CalAgentAccountTypeUpDown AS salgaatud ON salgaatud.wAgentCodeIn = ma.wAgentCodeIn
			WHERE
				ma.wType = 'AGENT'
				AND (@sCountAgentParamIn = 0 OR salgaatud.wAgentCodeIn IS NOT NULL)
			
			INSERT INTO #sOtherLineGrpList
			(
				wAgentCodeIn
			)VALUES
				('5000013343'), 
				('9500026158')
		
		
			-- 最近3日先有轉碼既尊華會, 先skip唔睇
			INSERT INTO #sNewAgentList ( wAgentCodeIn )
			SELECT
				ma.wAgentCodeIn
			FROM dbo.mAgent ma
			INNER JOIN dbo.eRollTran ert WITH (NOLOCK)
				ON ert.wAgentCodeIn = ma.wAgentCodeIn
			WHERE 
				ma.wType = 'AGENT'
				AND ma.wStatus = 'A'
				AND ma.wAccountType = 'N01'
			GROUP BY ma.wAgentCodeIn
			HAVING DATEDIFF(DAY, MIN(ert.wInDateTime), dbo.fnUTC8Now()) < 3;

			-- A1 股東List
			INSERT INTO #sShareAgentList ( wAgentCodeIn )
			SELECT 
				DISTINCT
				mab.wAgentCodeIn
			FROM dbo.mAgentBal mab WITH(NOLOCK)
			INNER JOIN dbo.mAgent ma WITH(NOLOCK)
				ON ma.wAgentCodeIn = mab.wAgentCodeIn
			LEFT JOIN #sNewAgentList snal
					ON snal.wAgentCodeIn = ma.wAgentCodeIn
			LEFT JOIN #sOtherLineGrpList solgl
						ON solgl.wAgentCodeIn = ma.wAgentCodeIn
			WHERE 
				(ISNULL(mab.wCapitalAmt, 0) + ISNULL(mab.wForeignCapitalAmt, 0)) > 0
				AND ma.wStatus IN ('A', 'I')
				AND snal.wAgentCodeIn IS NULL --最近3日先有轉碼既尊華會, 先skip唔睇
				AND solgl.wAgentCodeIn IS NULL;--股東要除外線

			--A2 Agent List
			IF ISNULL(@pIsRunAgentList,'') <> 'N'
			BEGIN
				;WITH ctetmpAgentList AS (
					SELECT ma.wAgentCodeIn 
					FROM dbo.mAgent ma
					LEFT JOIN #sShareAgentList sl
						ON sl.wAgentCodeIn = ma.wAgentCodeIn
					LEFT JOIN #sOtherLineGrpList solgl
						ON solgl.wAgentCodeIn = ma.wAgentCodeIn
					WHERE 
						ma.wAgentType = 'AGENT'
						AND ma.wType = 'AGENT'
						AND sl.wAgentCodeIn IS NULL
						AND solgl.wAgentCodeIn IS NULL
						AND ma.wAgentLevel = 3
						AND ma.wStatus IN ('A', 'I')

					UNION ALL
            
					SELECT wAgentCodeIn FROM #sShareAgentList
				)
				INSERT INTO #sAgentList	( wAgentCodeIn )
				SELECT 
					mal.wAgentCodeIn
				FROM ctetmpAgentList ctal
				INNER JOIN dbo.mAgentLevel mal
					ON ctal.wAgentCodeIn = mal.wLvlAgentCodeIn
				INNER JOIN dbo.mAgent ma
					ON ma.wAgentCodeIn = mal.wAgentCodeIn
				LEFT JOIN #sShareAgentList sl
					ON sl.wAgentCodeIn = mal.wAgentCodeIn
				LEFT JOIN #sNewAgentList snal
					ON snal.wAgentCodeIn = ma.wAgentCodeIn
				WHERE 
					ma.wAgentLevel >= 3
					AND mal.wExpireYearMth = ''
					AND sl.wAgentCodeIn IS NULL
					AND snal.wAgentCodeIn IS NULL
					AND ma.wStatus IN ('A', 'I')
				GROUP BY
					mal.wAgentCodeIn;



			END
			-- A3 玩家List
			IF ISNULL(@pIsRunGamblersList,'') <> 'N'
			BEGIN
				;WITH ctetmpAgentList AS (			
					SELECT ma.wAgentCodeIn 
					FROM dbo.mAgent ma
					LEFT JOIN #sShareAgentList sl
						ON sl.wAgentCodeIn = ma.wAgentCodeIn
					LEFT JOIN #sOtherLineGrpList solgl
						ON solgl.wAgentCodeIn = ma.wAgentCodeIn
					WHERE 
						ma.wAgentType = 'GAMBLERS'
						AND ma.wType = 'AGENT'
						AND sl.wAgentCodeIn IS NULL
						AND solgl.wAgentCodeIn IS NULL
						AND ma.wAgentLevel = 3
				)
				INSERT INTO #sGamblersList ( wAgentCodeIn, wAgentLevel )
				SELECT 
					mal.wAgentCodeIn, ma.wAgentLevel
				FROM ctetmpAgentList ctal
				INNER JOIN dbo.mAgentLevel mal
					ON ctal.wAgentCodeIn = mal.wLvlAgentCodeIn
				INNER JOIN dbo.mAgent ma
					ON ma.wAgentCodeIn = mal.wAgentCodeIn			
				LEFT JOIN #sShareAgentList sl
					ON sl.wAgentCodeIn = mal.wAgentCodeIn
				LEFT JOIN #sNewAgentList snal
					ON snal.wAgentCodeIn = ma.wAgentCodeIn
				WHERE 
					ma.wAgentLevel >= 3
					AND mal.wExpireYearMth = ''
					AND sl.wAgentCodeIn IS NULL
					AND snal.wAgentCodeIn IS NULL
					AND ma.wStatus IN ('A', 'I')
				GROUP BY
					mal.wAgentCodeIn, ma.wAgentLevel;
			END

		END
		ELSE
        BEGIN
			PRINT(N'有傳戶口')

			-- 最近3日先有轉碼既尊華會, 先skip唔睇(手動的除外)
			IF ISNULL(@pIsManual,'') <> 'Y'
			BEGIN
				INSERT INTO #sNewAgentList ( wAgentCodeIn )
				SELECT
					ma.wAgentCodeIn
				FROM dbo.mAgent ma
				INNER JOIN dbo.eRollTran ert WITH (NOLOCK)
					ON ert.wAgentCodeIn = ma.wAgentCodeIn
				WHERE 
					ma.wType = 'AGENT'
					AND ma.wStatus = 'A'
					AND ma.wAccountType = 'N01'
				GROUP BY ma.wAgentCodeIn
				HAVING DATEDIFF(DAY, MIN(ert.wInDateTime), dbo.fnUTC8Now()) < 3;
			END

			-- B1 取AgentList的股東List
			INSERT INTO #sShareAgentList ( wAgentCodeIn )
			SELECT 
				DISTINCT
				mab.wAgentCodeIn
			FROM dbo.mAgentBal mab WITH(NOLOCK)
			INNER JOIN dbo.mAgent ma WITH(NOLOCK)
				ON ma.wAgentCodeIn = mab.wAgentCodeIn
			INNER JOIN #sAgentList_CalAgentAccountTypeUpDown ta
				ON mab.wAgentCodeIn = ta.wAgentCodeIn
			LEFT JOIN #sNewAgentList snal -- 2019-11-12_16:17:19 skip 最近3日先有轉碼既尊華會
					ON snal.wAgentCodeIn = ma.wAgentCodeIn
			LEFT JOIN #sOtherLine AS sol ON (ma.wLineGrp  = sol.wLineGrp OR ma.wShareGrp = sol.wLineGrp) --有傳戶口, 股東 & Agent也要Filter外線
			WHERE 
				(ISNULL(mab.wCapitalAmt, 0) + ISNULL(mab.wForeignCapitalAmt, 0)) > 0
				AND ma.wStatus IN ('A', 'I') 
				AND snal.wAgentCodeIn IS NULL --最近3日先有轉碼既尊華會, 先skip唔睇 2019-11-12_16:17:19 有Filter Agent也要skip最近3日先有轉碼既尊華會
				AND sol.wLineGrp IS NULL --Filter外線

		 --股東(取上下線的時候, 也可能會包含股東)
		;WITH cteLv3AgentList AS (
					SELECT 
						 ma.wAgentCodeIn,
						 ma.wAgentType
					FROM dbo.mAgentLevel mal
					INNER JOIN dbo.mAgent ma
						ON ma.wAgentCodeIn = mal.wLvlAgentCodeIn
					INNER JOIN
						#sAgentList_CalAgentAccountTypeUpDown ta
						ON mal.wAgentCodeIn = ta.wAgentCodeIn
					LEFT JOIN #sOtherLine AS sol ON (ma.wLineGrp  = sol.wLineGrp OR ma.wShareGrp = sol.wLineGrp) --有傳戶口, 股東 & Agent也要Filter外線
					WHERE 
						ma.wAgentType = 'AGENT' 
						AND  mal.wAgentLevel = 3
						AND mal.wExpireYearMth = ''
						AND sol.wLineGrp IS NULL --Filter外線
			), cteAgentList AS (
					SELECT 
							mal.wAgentCodeIn
						FROM dbo.mAgentLevel mal
						INNER JOIN dbo.mAgent ma
							ON ma.wAgentCodeIn = mal.wAgentCodeIn
						INNER JOIN dbo.mAgentBal mab WITH(NOLOCK) ON mal.wAgentCodeIn = mab.wAgentCodeIn
						INNER JOIN  cteLv3AgentList lv3
							ON mal.wLvlAgentCodeIn  = lv3.wAgentCodeIn
						LEFT JOIN #sShareAgentList sl
							ON sl.wAgentCodeIn = mal.wAgentCodeIn
						LEFT JOIN #sOtherLine AS sol ON (ma.wLineGrp  = sol.wLineGrp OR ma.wShareGrp = sol.wLineGrp) --有傳戶口, 股東 & Agent也要Filter外線
						WHERE 
							ma.wAgentLevel >= 3
							AND mal.wExpireYearMth = ''
							AND sl.wAgentCodeIn IS NULL
							AND ma.wStatus IN ('A', 'I')
							AND sol.wLineGrp IS NULL --Filter外線 
							AND (ISNULL(mab.wCapitalAmt, 0) + ISNULL(mab.wForeignCapitalAmt, 0)) > 0
						GROUP BY
							mal.wAgentCodeIn
			)
			--取得股東List(上下線的股東)
			INSERT INTO #sShareAgentList(wAgentCodeIn)
				SELECT DISTINCT ca.wAgentCodeIn  
					FROM cteAgentList ca
					LEFT JOIN #sAgentList_CalAgentAccountTypeUpDown sag ON ca.wAgentCodeIn = sag.wAgentCodeIn
					LEFT JOIN #sNewAgentList snal
					ON snal.wAgentCodeIn = ca.wAgentCodeIn
					WHERE (ISNULL(@pReturnAgentLimitParamIn,'') = 'N' OR (@pReturnAgentLimitParamIn = 'Y' AND sag.wAgentCodeIn IS NOT NULL))
						  AND snal.wAgentCodeIn IS NULL --最近3日先有轉碼既尊華會, 先skip唔睇 2019-11-12_16:17:19 有Filter Agent也要skip最近3日先有轉碼既尊華會

				
			-- B2 取得第3層的戶口
			;WITH cteLv3AgentList AS (
					SELECT 
						 ma.wAgentCodeIn,
						 ma.wAgentType
					FROM dbo.mAgentLevel mal
					INNER JOIN dbo.mAgent ma
						ON ma.wAgentCodeIn = mal.wLvlAgentCodeIn
					INNER JOIN
						#sAgentList_CalAgentAccountTypeUpDown ta
						ON mal.wAgentCodeIn = ta.wAgentCodeIn
					LEFT JOIN #sOtherLine AS sol ON (ma.wLineGrp  = sol.wLineGrp OR ma.wShareGrp = sol.wLineGrp) --有傳戶口, 股東 & Agent也要Filter外線
					WHERE 
						ma.wAgentType = 'AGENT' 
						AND  mal.wAgentLevel = 3
						AND mal.wExpireYearMth = ''
						AND sol.wLineGrp IS NULL --Filter外線
			), cteAgentList AS (
					SELECT 
							mal.wAgentCodeIn
						FROM dbo.mAgentLevel mal
						INNER JOIN dbo.mAgent ma
							ON ma.wAgentCodeIn = mal.wAgentCodeIn
						INNER JOIN  cteLv3AgentList lv3
							ON mal.wLvlAgentCodeIn  = lv3.wAgentCodeIn
						LEFT JOIN #sShareAgentList sl
							ON sl.wAgentCodeIn = mal.wAgentCodeIn
						LEFT JOIN #sOtherLine AS sol ON (ma.wLineGrp  = sol.wLineGrp OR ma.wShareGrp = sol.wLineGrp) --有傳戶口, 股東 & Agent也要Filter外線
						WHERE 
							ma.wAgentLevel >= 3
							AND mal.wExpireYearMth = ''
							AND sl.wAgentCodeIn IS NULL
							AND ma.wStatus IN ('A', 'I')
							AND sol.wLineGrp IS NULL --Filter外線 
						GROUP BY
							mal.wAgentCodeIn
			)
			--取得戶口List
			INSERT INTO #sAgentList(wAgentCodeIn)
				SELECT ca.wAgentCodeIn  
					FROM cteAgentList ca
					LEFT JOIN #sAgentList_CalAgentAccountTypeUpDown sag ON ca.wAgentCodeIn = sag.wAgentCodeIn
					LEFT JOIN #sNewAgentList snal
					ON snal.wAgentCodeIn = ca.wAgentCodeIn
					WHERE (ISNULL(@pReturnAgentLimitParamIn,'') = 'N' OR (@pReturnAgentLimitParamIn = 'Y' AND sag.wAgentCodeIn IS NOT NULL))
						  AND snal.wAgentCodeIn IS NULL --最近3日先有轉碼既尊華會, 先skip唔睇 2019-11-12_16:17:19 有Filter Agent也要skip最近3日先有轉碼既尊華會

		 IF @sIsTestModel = 1
		 BEGIN
			SELECT '#sAgentList',* FROM #sAgentList
		 END

			-- B3 取得玩家List
			;WITH cteLv3AgentList AS (
					SELECT 
							ma.wAgentCodeIn,
							ma.wAgentType
					FROM dbo.mAgentLevel mal
					INNER JOIN dbo.mAgent ma
						ON ma.wAgentCodeIn = mal.wLvlAgentCodeIn
					INNER JOIN
						#sAgentList_CalAgentAccountTypeUpDown ta
						ON mal.wAgentCodeIn = ta.wAgentCodeIn
					LEFT JOIN #sOtherLine AS sol ON (ma.wLineGrp  = sol.wLineGrp OR ma.wShareGrp = sol.wLineGrp) --有傳戶口, 股東 & Agent也要Filter外線
					WHERE 
						ISNULL(ma.wAgentType,'') <> 'AGENT' 
						AND  mal.wAgentLevel = 3
						AND mal.wExpireYearMth = ''
						AND sol.wLineGrp IS NULL --Filter外線 
			), cteAgentList AS (
					SELECT 
							mal.wAgentCodeIn,  ma.wAgentLevel
						FROM dbo.mAgentLevel mal
						INNER JOIN dbo.mAgent ma
							ON ma.wAgentCodeIn = mal.wAgentCodeIn
						INNER JOIN  cteLv3AgentList lv3
							ON mal.wLvlAgentCodeIn  = lv3.wAgentCodeIn
						LEFT JOIN #sShareAgentList sl
							ON sl.wAgentCodeIn = mal.wAgentCodeIn
						LEFT JOIN #sOtherLine AS sol ON (ma.wLineGrp  = sol.wLineGrp OR ma.wShareGrp = sol.wLineGrp) --有傳戶口, 股東 & Agent也要Filter外線
						WHERE 
							ma.wAgentLevel >= 3
							AND mal.wExpireYearMth = ''
							AND sl.wAgentCodeIn IS NULL
							AND ma.wStatus IN ('A', 'I')
							AND sol.wLineGrp IS NULL --Filter外線 
							AND mal.wAgentCodeIn NOT IN('5000013343', '9500026158')
						GROUP BY
							mal.wAgentCodeIn,  ma.wAgentLevel
			)
			INSERT INTO #sGamblersList(wAgentCodeIn, wAgentLevel)
				SELECT ca.wAgentCodeIn, ca.wAgentLevel 
					FROM cteAgentList ca
					LEFT JOIN #sAgentList_CalAgentAccountTypeUpDown sag ON ca.wAgentCodeIn = sag.wAgentCodeIn
					LEFT JOIN #sNewAgentList snal
					ON snal.wAgentCodeIn = ca.wAgentCodeIn
					WHERE (ISNULL(@pReturnAgentLimitParamIn,'') = 'N' OR (@pReturnAgentLimitParamIn = 'Y' AND sag.wAgentCodeIn IS NOT NULL))
					   	  AND snal.wAgentCodeIn IS NULL --最近3日先有轉碼既尊華會, 先skip唔睇 2019-11-12_16:17:19 有Filter Agent也要skip最近3日先有轉碼既尊華會

			INSERT INTO #sOtherLineGrpList(wAgentCodeIn)
			SELECT ma.wAgentCodeIn
				FROM dbo.mAgent AS ma
				INNER JOIN
						#sAgentList_CalAgentAccountTypeUpDown ta
						ON ma.wAgentCodeIn = ta.wAgentCodeIn
				INNER JOIN #sOtherLine AS sol ON (ma.wLineGrp  = sol.wLineGrp OR ma.wShareGrp = sol.wLineGrp) --有傳戶口, 股東 & Agent也要Filter外線
				WHERE ma.wType = 'AGENT' AND  ma.wStatus IN ('A', 'I');
			
		END

	END
	------------END ***Part03***  取得AgentList & 初始值 --------------------------------------

	------------***Part04*** 取得現時AgentList的層級信息-------------------------
	BEGIN
		;WITH cteRtnList AS (
			SELECT sgl.wAgentCodeIn,wAgentType = 'GAMBLER', wRuleGroup = 'GAMBLER', ma.wAccountType AS wAccountType_Org
				FROM #sGamblersList sgl
				LEFT JOIN dbo.mAgent ma ON sgl.wAgentCodeIn = ma.wAgentCodeIn 
			UNION ALL
			SELECT sal.wAgentCodeIn,wAgentType = 'AGENT', wRuleGroup = 'AGENT', ma.wAccountType AS wAccountType_Org
				FROM #sAgentList sal
				LEFT JOIN dbo.mAgent ma ON sal.wAgentCodeIn = ma.wAgentCodeIn 
			UNION ALL
			SELECT ssal.wAgentCodeIn, wAgentType = 'SHARE' , wRuleGroup = 'SHARE', ma.wAccountType AS wAccountType_Org
				FROM #sShareAgentList ssal
				LEFT JOIN dbo.mAgent ma ON ssal.wAgentCodeIn = ma.wAgentCodeIn 
				WHERE ISNULL(@pIsRunShareList, '') <> 'N' --爲了方便測試,ParamIn "IsRunShareList":"N"  不睇股東Data
			--2019-10-30_18:58:01 外線不用List, 也不會Update
			UNION ALL
			SELECT solgl.wAgentCodeIn, wAgentType = 'OTHER' , wRuleGroup = 'OTHER', ma.wAccountType AS wAccountType_Org
				FROM #sOtherLineGrpList solgl
				LEFT JOIN dbo.mAgent AS ma ON solgl.wAgentCodeIn =  ma.wAgentCodeIn
			    WHERE ISNULL(@pIsRunOtherLineGrp,'') <> 'N' --爲了測試方便, ParamIn "IsRunOtherLineGrp":"N" 時不睇外線Data
			
		),---返回額外的,
		cteRtnAllList AS (
			SELECT salg.wAgentCodeIn,wAgentType = '', wRuleGroup = '', ma.wAccountType AS wAccountType_Org
				FROM #sAgentList_CalAgentAccountTypeUpDown salg
				LEFT JOIN  cteRtnList  crl ON crl.wAgentCodeIn = salg.wAgentCodeIn
				LEFT JOIN dbo.mAgent ma ON salg.wAgentCodeIn = ma.wAgentCodeIn 
				LEFT JOIN #sNewAgentList snal -- 2019-11-12_16:17:19 skip 最近3日先有轉碼既尊華會
					ON snal.wAgentCodeIn = salg.wAgentCodeIn
				WHERE crl.wAgentCodeIn IS NULL AND snal.wAgentCodeIn IS NULL
				UNION ALL
				SELECT crl.wAgentCodeIn, crl.wAgentType, crl.wRuleGroup, crl.wAccountType_Org
					FROM cteRtnList crl
		),
		cteRtnJoinRuleGade AS (
			SELECT cral.wAgentCodeIn, cral.wAgentType, cral.wRuleGroup, cral.wAccountType_Org,
			     LEFT(cral.wAccountType_Org, 1) AS wAccountTypeGroup_Org,
				 srgl.wRuleGade AS wRuleGade_Org
				FROM cteRtnAllList cral
				LEFT JOIN #sRuleGadeList srgl ON cral.wAccountType_Org = srgl.wAccountType
		)
		INSERT INTO #sRtnList(wAgentCodeIn, wDate,  wAgentType, wRuleGroup, wYearMth, wHasUpdate, wIsNeedUpDown, wIsNeedRefreshDate, 
				wAccountTypeGroup_AgentType, wAccountType_Org, wAccountType_Cal, wAccountType_New, wAccountTypeGroup_Org, wRuleGade_Org,
				wMemberDate_Org, wMemberDate_Cal, wMemberDate_New, wLevelDate_Org, wLevelDate_Cal, wLevelDate_New, wMoreRollingAmtHKD_ToNextGade, wRollingAmtHKD_Month, wRollingAmtHKD_OneGame, wRollingDay, wIOUOverDay, wNewRuleRid)
			 SELECT  r.wAgentCodeIn, -- wAgentCodeIn - varchar(10)
				@pDate, -- wDate - date
				r.wAgentType, -- wAgentType - varchar(15)
				r.wRuleGroup,
				''  , -- wYearMth - varchar(6)
				'N'  , -- wHasUpdate - varchar(1)
				'N'  , -- wIsNeedUpDown - varchar(1)
				'N'  , -- wIsNeedRefreshDate - varchar(1)
				LEFT(wRuleGroup,1) AS wAccountTypeGroup_AgentType,
				r.wAccountType_Org  , -- wAccountType_Org - varchar(10)
				''  , -- wAccountType_Cal - varchar(10)
				''  , -- wAccountType_New - varchar(10)
				r.wAccountTypeGroup_Org,
				r.wRuleGade_Org,
				NULL, -- wMemberDate_Org - datetime2(7)
				NULL, -- wMemberDate_Cal - datetime2(7)
				NULL, -- wMemberDate_New - datetime2(7)
				NULL, -- wLevelDate_Org - datetime2(7)
				NULL, -- wLevelDate_Cal - datetime2(7)
				NULL, -- wLevelDate_New - datetime2(7)
				NULL, -- wRollingAmtHKD_ToNextGade - decimal(18, 4)
				NULL, -- wRollingAmtHKD_Month - decimal(18, 4)
				IIF(wRuleGroup = 'GAMBLER',0, NULL), -- wRollingAmtHKD_OneGame - decimal(18, 4)
				IIF(wRuleGroup = 'AGENT',0, NULL)   , -- wRollingDay - int
				IIF(wRuleGroup = 'SHARE',0, NULL)   , -- wIOUOverDay - int
				null   -- wNewRuleRid - bigint
			 FROM cteRtnJoinRuleGade AS r ;
			 

		;WITH cteCurrentAgentAccountTypeUpdDt AS (
			SELECT
					eaattv.wAgentCodeIn,
					MAX(eaattv.wUpdDt) AS wUpdDt
			FROM dbo.eAgentAccountTypeTranV2 eaattv
			INNER JOIN  #sRtnList srl ON srl.wAgentCodeIn = eaattv.wAgentCodeIn
			GROUP BY
					eaattv.wAgentCodeIn
		)
		,cteCurrentAgentAccountTypeList AS (
			SELECT caad.wAgentCodeIn,eaattv.wAccountTypeTo,eaattv.wMemberDate,eaattv.wLevelDate
				FROM cteCurrentAgentAccountTypeUpdDt caad
				INNER JOIN dbo.eAgentAccountTypeTranV2 eaattv
						ON eaattv.wAgentCodeIn = caad.wAgentCodeIn
						AND eaattv.wUpdDt = caad.wUpdDt
		)
		--mAgent.wAccountType跟eAgentAccountTypeTranV2.wAccountTypeTo一致的, 日期才拿出來, 因爲按正常這兩個是一致的.
		UPDATE srl
				SET srl.wMemberDate_Org = caat.wMemberDate,
					srl.wLevelDate_Org = caat.wLevelDate
			FROM #sRtnList srl 
			INNER JOIN cteCurrentAgentAccountTypeList caat ON srl.wAgentCodeIn = caat.wAgentCodeIn AND srl.wAccountType_Org = caat.wAccountTypeTo

	END
	------------END ***Part04***  取得現時AgentList的層級信息----------------------

	------------***Part05***  Calculation計算玩家要升級, 保留身份, 還是不升級------------------------------------
	BEGIN
		/*
			****Part04**
			處理玩家的


			OP#32175  Last updated on 2019-11-15 9:49 AM.
				只改尊悅(玩家)
				升級

			尊悅升級有兩個情況

			單場轉碼升級
			累計轉碼升級 (看本月加兩個月) (也是離場後即時的)
			升級是包所有 "單場轉碼" 和 "累計轉碼的數"
			如果跨月的數, 也需要計算作同一條數.

			降級/平級

			在月尾的時候, 看本月加前兩個月的全部轉碼, 如果不足夠, 平級的條件 (不計算已升級的轉碼數), 便會降級. 降級時會看他的轉碼能夠去到什麼層級, 然後便用最後轉碼日, 去延他們的會籍.

			(2020年) For example: 1 月這個客人是明星, 然後2月累計總轉碼達到了(本月加兩個月, 假設 12月沒有轉過碼), 離場後即時升級到明星+, 然後, 再轉了 190 萬, 現時的層級保留期是 (4月30日), 然後3月再轉多了 200萬. 好了, 去到最後的4月30日, 會看他的累計總轉碼會是多少, 本月加兩個月(不計算升級的轉碼), 只有390, 保留不了現時的層級, 但是, 因為3月的時候, 有(單場轉碼的條件達標), 他現時會降至 "明星", 然他的時間, 會用 "最後轉碼月份" 去延伸, 所以, 最新的層級保留時間, 會是"5月31日" 會籍時間, 會是 "9月30日".
			降級的時候, 需要首先看 "累計轉碼" 達到什麼標準 然後再看 "單場轉碼" 有沒有達標準.
			降級時, 是用 "最後轉碼月" 來延伸他們的會籍時間.

			月轉碼現時是用Review的日子算Extend層級日期.
			1.單場跟所有轉碼卡(wRollTranNo)算一個月, 按最後離場的時間算這張轉碼卡是屬於哪一個月,整張轉碼卡都是
			2.月轉碼, 累計按帳房月份,  並且不能能mAgentRollingDay的來算
			目標: 按升級的時間Cut開轉碼
			CaseA: 如果本月+上2個月夠升級, 或本月單場滿足升級, 則不用Cut上 次轉碼時間
			CaseB:如果不滿足升級, 則要Cut上次轉碼時間, 看跌落到哪個層級
			用轉碼時間去Cut,  即eRollTranDtl的.wRollDateTime去Cut
			3.上個月的單場算不算待確認, 暫時只算本月.
			回覆: 如果是單場 就用單場的月份... 去延長級別日期
			又改了... 他們 累計又想用最後轉碼日期去延長(只限尊悅)

			1.尊華
			尊華, 沒有層級保留期.

			2.尊悅(玩家)  mAgent.wAgentType='GAMBLERS'
			王者 G06 > 星級 G05 > 準星級G04 > 明星+ G03 > 明星 G02 > 新星 G01

			身份保留週期
			G01 - 本月+6個月(這個是會籍日期, 降去尊華的日期)
			G02~G06 - 當月+2個月(這個是級別日期)

			•升級：必需符合條件1或條件2其中一樣(當月+2個月)  2 個 OR case
			•維持等級：週期內滿足條件1或條件2其中一樣，刷新到期日(當月+2個月)
			•降級：到期日計算時，仍不滿足條件1或條件2，即時降級

			尊悅的層級保留期 :  請看列表
			新星只會有 會籍日期 : 本月+6個月, 便會降番落去 尊華, 沒有層級保留期.
			•A數、B數（只計菲律賓+西港再除以2）、即出數 (不包已即出數)、海外點數的本戶線轉碼
			轉碼數看: 本月+ 2個月(3個月), 然後按照最後一次達標的時間去延伸他的會籍日期&層級日期 < 這個動作是每天更新的. 需要查看所有尊悅戶口.
			尊悅現時, 所有上下線, 都是獨立去計算.
			王者現時會降級!!!!!!!!!!
		*/
		--取得當月 + 2個月的轉碼記錄
		;WITH cteRollTranDtl AS (
			SELECT
			 ertd.RowID, ertd.wCompNo, ertd.wCageCodeIn, ertd.wTranNo, ertd.wSeqNo, ertd.wDate, ertd.wShift, ertd.wPeriodCodeIn, ertd.wRollDateTime, ertd.wCashType,
			 ertd.wRolling, ertd.wDailyBal, ertd.wMthBal, ertd.wRemark, ertd.wSetType, ertd.wUpdBy, ertd.wUpdDt, ertd.wPrtPage, ertd.wPrtRow, ertd.wRollTranBal,
			 ertd.wIOURefNo, ertd.wSettleInstantTranNo, ertd.wYear, ertd.wMonth, ertd.wAgentCodeIn, ertd.wCageDailyBal, ertd.wCageMthBal, ertd.wCurrCode, ertd.wFxRate,
			 ertd.wIsMthInterestRoll, ertd.wIsLocalCapital, ertd.wAuthBy, ertd.wFxRateChip, ertd.wRollingHKD, ertd.wTelbSessionID, ertd.wRollSource, ertd.wGuid
		   FROM dbo.eRollTranDtl AS ertd 
		 UNION ALL
		  SELECT
			 vrtd.RowID, vrtd.wCompNo, vrtd.wCageCodeIn, vrtd.wTranNo, vrtd.wSeqNo, vrtd.wDate, vrtd.wShift, vrtd.wPeriodCodeIn, vrtd.wRollDateTime, vrtd.wCashType,
			 vrtd.wRolling, vrtd.wDailyBal, vrtd.wMthBal, vrtd.wRemark, vrtd.wSetType, vrtd.wUpdBy, vrtd.wUpdDt, vrtd.wPrtPage, vrtd.wPrtRow, vrtd.wRollTranBal,
			 vrtd.wIOURefNo, vrtd.wSettleInstantTranNo, vrtd.wYear, vrtd.wMonth, vrtd.wAgentCodeIn, vrtd.wCageDailyBal, vrtd.wCageMthBal, vrtd.wCurrCode, vrtd.wFxRate,
			 vrtd.wIsMthInterestRoll, vrtd.wIsLocalCapital, vrtd.wAuthBy, vrtd.wFxRateChip, vrtd.wRollingHKD, vrtd.wTelbSessionID, vrtd.wRollSource, vrtd.wGuid
		  FROM arch.vwRollTranDtl AS vrtd 
		),
		cteGamblersRollTranDtl AS (
			SELECT crtd.*
				FROM cteRollTranDtl crtd
			INNER JOIN #sGamblersList al ON al.wAgentCodeIn = crtd.wAgentCodeIn
			INNER JOIN #sYearMthList syml
				ON syml.wMthCount <= 2 AND crtd.wYear + crtd.wMonth = syml.wYearMth --當月+向前2個月
		)
		SELECT * FROM cteGamblersRollTranDtl;

		--玩家  升級Logic
		BEGIN
			PRINT('---玩家開始升級Logic')
			--wIsLevelUp = 'Y'

		END


		--玩家  平級/降級Logic
		BEGIN
			PRINT('---玩家平級/降級 Logic')

		END


		--玩家  CheckIn Logic
		BEGIN
			PRINT('---玩家CheckIn Logic')

		END
		
		--玩家 1.(單場) 轉碼達
		;WITH cteRollingOnGame AS (
				SELECT 
				ma.wAgentCodeIn, 
				ertd.wTranNo,
				ertd.wYear + ertd.wMonth AS wYearMth,
				ert.wDate,
				SUM(ertd.wRolling * ertd.wFxRate * ertd.wFxRateChip) AS wRollingHKD
			FROM #sGamblersList ma
			INNER JOIN dbo.eRollTran ert
				ON ert.wAgentCodeIn = ma.wAgentCodeIn
			INNER JOIN dbo.eRollTranDtl ertd
				ON ertd.wTranNo = ert.wTranNo
			INNER JOIN #sYearMthList syml
				ON syml.wYearMth = ertd.wYear + ertd.wMonth AND syml.wMthCount <= IIF(@sIsCalDateInLastDayOfMonth = 'Y', 1,2) --單場只需要算三個月即可(e.g.8,9,10),因爲8月轉碼, 最長也是到10月底, 如果是一個月最後一日時, 只需要算2個月(9,10)
			 WHERE
				ertd.wDate <= @sCurDateTime
				AND ertd.wRolling <> 0
				AND ert.wShowType NOT IN ('B', 'BX', 'BE')
				AND ertd.wSettleInstantTranNo = ''
				--AND ma.wAgentLevel = 3 V3有當時要求玩家Level 4 or 以上只會係G01,但V4沒有這個限制, 所以去掉這個
			GROUP BY
				ma.wAgentCodeIn, 
				ertd.wTranNo,
				ertd.wYear + ertd.wMonth,
				ert.wDate
		),cteMatch AS (
			SELECT rog.*,ar.RowID AS wRuleRid, ar.RuleGade AS wRuleGade, ar.AccountType AS wAccountType,ar.RuleCheckType AS wRuleCheckType,(ar.RollingUpAmt10K * @s10K) AS wRollingAmtHKD_OneGame_In_Cal,
					wRuleGradeRank = RANK () OVER ( PARTITION BY rog.wAgentCodeIn
													ORDER BY ar.RuleGade DESC,rog.wDate DESC,rog.wRollingHKD DESC,rog.wTranNo)  
				FROM cteRollingOnGame rog
				INNER JOIN SUNERP.dbo.AgentAccTypeUpDownRule ar ON rog.wRollingHKD  >= ar.RollingUpAmt10K * @s10K AND ar.RuleGroup = 'GAMBLER' AND ar.RuleCheckType = 'ONE_GAME_ROLLING'
		),
		cteMaxMatch AS (
			SELECT cm.wRollingHKD, cm.wDate, cm.wTranNo, cm.wAgentCodeIn, cm.wRuleRid, cm.wRuleGade,cm.wAccountType, cm.wRuleCheckType, cm.wYearMth,cm.wRollingAmtHKD_OneGame_In_Cal
				FROM cteMatch cm
				WHERE cm.wRuleGradeRank = 1
			
		)
		INSERT INTO #sGamblersRollingOneGameList(wAgentCodeIn, wRollingDate, wAccountType_Cal, wRollingAmtHKD_OneGame, wRuleGade, wRuleRid,wRuleCheckType_Cal,wYearMth_Cal,wRollingAmtHKD_OneGame_In_Cal)
			SELECT r.wAgentCodeIn,r.wDate, r.wAccountType,  r.wRollingHKD, r.wRuleGade, r.wRuleRid, r.wRuleCheckType, r.wYearMth, r.wRollingAmtHKD_OneGame_In_Cal
				FROM cteMaxMatch r ;

		--玩家  2.當月+向前2個月轉碼達
		--wYearMth  VARCHAR(6),--符合層級的月份,本月當月+向前2個月轉碼達XXX萬
		--Case 1: 10月當月+向前2個月
		;WITH cteGamblersRollingList AS (
			SELECT 
				ma.wAgentCodeIn,
				syml.wYearMth,
				ma.wAccountType,
				--2019-10-29_16:11:42  計算轉碼數那個LOGIC,拿走整個FOREIGN ROLLING, 不算海外單的轉碼
				SUM(ISNULL(mabrm.wRollingAPlayHKD_WithoutInstant, 0) + ISNULL(IIF(sbpcl.wCageCodeIn IS NOT NULL,mabrm.wRollingBPlayHKD_WithoutInstant / 2, 0), 0)) AS wRollingAmtHKD
			FROM #sGamblersList al
			INNER JOIN #sYearMthList syml
				ON syml.wMthCount <= 2 --當月+向前2個月
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = al.wAgentCodeIn
			LEFT JOIN dbo.mAgentBalRollingMonth mabrm
				ON mabrm.wAgentCodeIn = al.wAgentCodeIn
				AND mabrm.wYearMth = syml.wYearMth
			LEFT JOIN  #sBPlayCompList AS sbpcl ON sbpcl.wCageCodeIn = mabrm.wCageCodeIn --B數（只計菲律賓+西港再除以2）
			GROUP BY
				ma.wAgentCodeIn, ma.wAccountType, syml.wYearMth
		)
		,cteRolling AS (
			SELECT grl.wAgentCodeIn, SUM(ISNULL(grl.wRollingAmtHKD,0)) AS wRollingAmtHKD_Month,
				(SELECT MAX(wYearMth) FROM #sYearMthList WHERE wMthCount <=2) AS wYearMth,--當月
				MAX(grl.wAccountType) AS wAccountType
				FROM cteGamblersRollingList grl
				GROUP BY grl.wAgentCodeIn
		)
		INSERT INTO #sGamblerRolling(wAgentCodeIn, wYearMth, wAccountType, wRollingAmtHKD_Month)
		  SELECT cr.wAgentCodeIn,
				 cr.wYearMth,
				 cr.wAccountType,
				 cr.wRollingAmtHKD_Month 
			 FROM cteRolling cr;

			
		IF @sIsTestModel = 1
		BEGIN
			SELECT '#sGamblerRolling',*  FROM  #sGamblerRolling
			SELECT '#sGamblerRolling',*  FROM  #sGamblerRolling

		END

		----玩家  最近6個月有CheckIn
		;WITH cteGamblersRollingList AS (
				SELECT 
					ma.wAgentCodeIn,
					syml.wYearMth
				FROM #sGamblersList al
				INNER JOIN #sYearMthList syml
					ON syml.wMthCount <= IIF(@sIsCalDateInLastDayOfMonth = 'Y',5, 6) --當月+向前6個月, 如果是本月最後一日, 有效期到今天, 所以要算少一個月
				INNER JOIN dbo.mAgent ma
					ON ma.wAgentCodeIn = al.wAgentCodeIn
				LEFT JOIN dbo.mAgentBalRollingMonth mabrm
					ON mabrm.wAgentCodeIn = al.wAgentCodeIn
					AND mabrm.wYearMth = syml.wYearMth
					--2019-10-29_16:11:42  計算轉碼數那個LOGIC,拿走整個FOREIGN ROLLING, 不算海外單的轉碼
				WHERE (ISNULL(mabrm.wRollingAPlayHKD_WithoutInstant, 0) + ISNULL(mabrm.wRollingBPlayHKD_WithoutInstant, 0)) > 0--因爲是算CheckIn, B數不用除2
				GROUP BY
					ma.wAgentCodeIn,  syml.wYearMth
			)
			,cteRolling AS (
				SELECT grl.wAgentCodeIn, MAX(grl.wYearMth) AS wYearMth --最近CheckIn日期
					FROM cteGamblersRollingList grl
					GROUP BY grl.wAgentCodeIn
			)
			INSERT INTO #sAgentCheckInList(wRuleGroup, wAgentCodeIn, wYearMth)
			  SELECT 'GAMBLER',cr.wAgentCodeIn,
					cr.wYearMth 
				 FROM cteRolling cr;

		IF @sIsTestModel  = 1
		BEGIN
			SELECT '#sAgentCheckInList',* FROM  #sAgentCheckInList
		END


		;WITH cteRollingAndCheckIn AS (
			--月轉碼
			SELECT gr.wAgentCodeIn, gr.wYearMth, aatudr.RuleGade AS wRuleGade, aatudr.AccountType AS wAccountType_Cal,aatudr.RowID AS wRuleRid, aatudr.RuleCheckType AS wRuleCheckType_Cal,
					aatudr.RollingUpAmt10K * @s10K AS wRollingAmtHKD_Month_In_Cal, NULL AS wRollingAmtHKD_OneGame_In_Cal
				FROM #sGamblerRolling gr
					INNER JOIN SUNERP.dbo.AgentAccTypeUpDownRule aatudr ON aatudr.RuleGroup  = 'GAMBLER'
						AND aatudr.RuleCheckType = 'MONTH_ROLLING'  AND gr.wRollingAmtHKD_Month >= aatudr.RollingUpAmt10K * @s10K --當月+向前2個月轉碼達1000萬~2億(G02~G06)
			UNION ALL	
			--單場
			SELECT grogl.wAgentCodeIn,FORMAT(grogl.wRollingDate,'yyyyMM') AS wYearMth, grogl.wRuleGade,grogl.wAccountType_Cal,  grogl.wRuleRid, grogl.wRuleCheckType_Cal,NULL AS wRollingAmtHKD_Month_In_Cal, grogl.wRollingAmtHKD_OneGame_In_Cal
				FROM #sGamblersRollingOneGameList grogl
			UNION ALL
			--CheckIn
			SELECT sacil.wAgentCodeIn, sacil.wYearMth, aatudr.RuleGade AS wRuleGade, aatudr.AccountType AS wAccountType_Cal,aatudr.RowID AS wRuleRid, aatudr.RuleCheckType AS wRuleCheckType_Cal,
			     NULL  AS wRollingAmtHKD_Month_In_Cal, NULL AS wRollingAmtHKD_OneGame_In_Cal
				FROM #sAgentCheckInList AS sacil --新星G01 身份保留週期: 本月+6個月(這個是會籍日期, 降去尊華的日期), 沒有層級保留期.
				INNER JOIN SUNERP.dbo.AgentAccTypeUpDownRule aatudr ON sacil.wRuleGroup = aatudr.RuleGroup AND  aatudr.RuleGroup  = 'GAMBLER' AND aatudr.RuleCheckType = 'CHECKIN'--玩家身份開工 G01 

		),cteRollingMonthRule AS (
			SELECT craci.wAgentCodeIn, craci.wYearMth, craci.wRuleGade, craci.wAccountType_Cal,craci.wRuleRid, craci.wRuleCheckType_Cal, craci.wRollingAmtHKD_Month_In_Cal,craci.wRollingAmtHKD_OneGame_In_Cal,
					wRuleGradeRank = RANK () OVER ( PARTITION BY craci.wAgentCodeIn
														ORDER BY craci.wRuleGade DESC, craci.wYearMth DESC)  
				FROM cteRollingAndCheckIn craci
		)		
		--玩家符合條件的層級
		INSERT INTO #sGamblerRollingInRule(wAgentCodeIn, wYearMth, wRuleGade, wAccountType_Cal, wRuleRid, wRuleCheckType_Cal, wRollingAmtHKD_Month_In_Cal, wRollingAmtHKD_OneGame_In_Cal)
			SELECT rmr.wAgentCodeIn, rmr.wYearMth, rmr.wRuleGade, rmr.wAccountType_Cal, rmr.wRuleRid, rmr.wRuleCheckType_Cal, rmr.wRollingAmtHKD_Month_In_Cal, rmr.wRollingAmtHKD_OneGame_In_Cal
				FROM cteRollingMonthRule rmr 
				WHERE rmr.wRuleGradeRank = 1

		--END 處理玩家的


		--更新月轉碼
		UPDATE r
			 SET r.wRollingAmtHKD_Month = grl.wRollingAmtHKD_Month
			FROM #sRtnList r
				INNER JOIN #sGamblerRolling grl ON r.wAgentCodeIn = grl.wAgentCodeIn;


		--更新單場符合的轉碼
	   UPDATE r
			SET r.wRollingAmtHKD_OneGame = grog.wRollingAmtHKD_OneGame
		  FROM #sRtnList r
		  INNER JOIN #sGamblersRollingOneGameList grog ON r.wAgentCodeIn = grog.wAgentCodeIn


		--更新玩家Rule
		UPDATE r
			SET r.wRuleCheckType_Cal = grir.wRuleCheckType_Cal,
				r.wYearMth_Cal = grir.wYearMth,
				r.wAccountType_Cal = grir.wAccountType_Cal,
				r.wRollingAmtHKD_Month_In_Cal = grir.wRollingAmtHKD_Month_In_Cal,
				r.wRollingAmtHKD_OneGame_In_Cal = grir.wRollingAmtHKD_OneGame_In_Cal,
				r.wAccountTypeGroup_Cal = LEFT(grir.wAccountType_Cal, 1),
				r.wRuleGade_Cal = grir.wRuleGade,
				r.wNewRuleRid = grir.wRuleRid,
				r.wMemberDate_Cal = dbo.fnGetAcctLevelMemberDateTime(NULL, grir.wYearMth, aatur.MemberDateAddMonth, DEFAULT),
				r.wLevelDate_Cal = dbo.fnGetAcctLevelMemberDateTime(NULL, grir.wYearMth, aatur.LevelDateAddMonth, DEFAULT)	
			
		  FROM #sRtnList r
		  INNER JOIN #sGamblerRollingInRule grir ON r.wAgentCodeIn = grir.wAgentCodeIn
		  INNER JOIN  SUNERP.dbo.AgentAccTypeUpDownRule aatur ON aatur.RowID = grir.wRuleRid
		  
		  --2019-10-29_17:22:20  尊悅 & 尊盈 的會籍日期, 每次都要更新(不管升級或降級), 用最近CheckIn的wYearMth去算, 如果不一樣, 就要更新(最後特別處理)
		  UPDATE r
			 SET r.wMemberDate_Cal = dbo.fnGetAcctLevelMemberDateTime(NULL, sacil.wYearMth, @sCheckInMemberDateAddMonth, DEFAULT),
				 r.wYearMth_CheckIn = sacil.wYearMth
			FROM #sRtnList r
			INNER  JOIN #sAgentCheckInList AS sacil ON r.wAgentCodeIn = sacil.wAgentCodeIn AND sacil.wRuleGroup = 'GAMBLER'

		IF @sIsTestModel = 1
		BEGIN
			SELECT '#sShareAgentList',*  FROM #sShareAgentList
			SELECT '#sAgentList',*  FROM #sAgentList
			SELECT '#sGamblersRollingOneGameList', *  FROM #sGamblersRollingOneGameList;
		END
	END
	------------END ***Part05***  Calculation計算玩家要升級, 保留身份, 還是不升級--------------------------------
	
	------------***Part06***  Calculation計算Agent要升級, 保留身份, 還是不升級------------------------------------
	BEGIN
		/*	
			***Part06*** 
			3.尊盈(代理) --沒有股本  mAgent.wAgentType='AGENT'
			至尊 A04 > 卓越 A03 > 金太陽  A02 > 太陽  A01
			A01 - 本戶連下線月轉碼2,000萬以下戶口
			A02 - 本戶連下線月轉碼2,000萬或以上，5,000萬以下戶口 | 本戶當月轉碼天數10天或以上(1個月內, 有10天轉碼入場天數)rolling day, 每天那怕轉 10次碼, 也當1次.
			A03 - 本戶連下線月轉碼5,000萬或以上，3億以下戶口
			A04 - 本戶連下線月轉碼3億或以上戶口

			•升級：必需符合條件1或條件2其中一樣(當月+1個月)
			•維持等級：週期內滿足條件1或條件2其中一樣，刷新到期日(當月+1個月)
			•降級：到期日計算時，仍不滿足條件1或條件2，即時降級

			***** 更新了. 2019/10/03
			尊盈的層級保留期 : 本月+1個月      金太陽 | 卓越 | 至尊
			太陽只會有 會籍日期 : 本月+6個月, 便會降番落去 尊華, 沒有層級保留期.
			•A數、B數（只計菲律賓+西港再除以2）、即出數(不包已即出數)、海外點數的本戶連下線轉碼
			轉碼數看: 本月, 然後按照最後一次達標的月份去延伸他的會籍日期&層級日期    < 這個動作是每天更新的

			--用於Check 轉碼
			SELECT *  FROM SUNERP.dbo.AgentAccTypeUpDownRule aatudr WHERE aatudr.RuleGroup = 'AGENT' AND aatudr.RuleCheckType = 'MONTH_ROLLING_WITH_DOWNLINE'
			--用於轉碼天數 
			SELECT *  FROM SUNERP.dbo.AgentAccTypeUpDownRule aatudr WHERE aatudr.RuleGroup = 'AGENT' AND aatudr.RuleCheckType = 'THIS_MONTH_ROLLING_DAY'
		*/
		PRINT('Part06')

		--SELECT '#sAgentList',*  FROM #sAgentList
		--尊盈(Agent) 取得本戶連下線月轉碼(本月), 尊盈只算本月(舊賬不算,不用向前推)
		;WITH cteAgentRollingList AS (
			SELECT 
				ma.wAgentCodeIn,
				syml.wYearMth,
				ma.wAccountType,
				--2019-10-29_16:11:42  計算轉碼數那個LOGIC,拿走整個FOREIGN ROLLING, 不算海外單的轉碼
				SUM(ISNULL(mabrm.wRollingAPlayHKD_WithoutInstant, 0) + ISNULL(IIF(sbpcl.wCageCodeIn IS NOT NULL,mabrm.wRollingBPlayHKD_WithoutInstant / 2, 0), 0)) AS wRollingInHKD
			FROM #sAgentList al
			INNER JOIN #sYearMthList syml
				ON syml.wMthCount <= 0
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = al.wAgentCodeIn
			INNER JOIN dbo.mAgentLevel mal
				ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn
				AND (mal.wEffectYearMth <= syml.wYearMth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= syml.wYearMth))
			LEFT JOIN dbo.mAgentBalRollingMonth mabrm
				ON mabrm.wAgentCodeIn = mal.wAgentCodeIn
				AND mabrm.wYearMth = syml.wYearMth
		   LEFT JOIN  #sBPlayCompList AS sbpcl ON sbpcl.wCageCodeIn = mabrm.wCageCodeIn --B數（只計菲律賓+西港再除以2）
			GROUP BY
				ma.wAgentCodeIn, ma.wAccountType, syml.wYearMth
		)
		INSERT INTO #sAgentRollingList(wAgentCodeIn, wYearMth, wAccountType, wRollingAmtHKD)
			SELECT carl.wAgentCodeIn, carl.wYearMth, carl.wAccountType, carl.wRollingInHKD  
				FROM cteAgentRollingList carl
				ORDER BY carl.wAgentCodeIn, carl.wYearMth


		--取得本戶連下線CheckIn(本月 +6個月)
		;WITH cteAgentRollingList AS (
			SELECT 
				ma.wAgentCodeIn,
				syml.wYearMth
			FROM #sAgentList al
			INNER JOIN #sYearMthList syml
				ON syml.wMthCount <= IIF(@sIsCalDateInLastDayOfMonth = 'Y',5, 6) --當月+向前6個月, 如果是本月最後一日, 有效期到今天, 所以要算少一個月
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = al.wAgentCodeIn
			INNER JOIN dbo.mAgentLevel mal
				ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn
				AND (mal.wEffectYearMth <= syml.wYearMth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= syml.wYearMth))
			LEFT JOIN dbo.mAgentBalRollingMonth mabrm
				ON mabrm.wAgentCodeIn = mal.wAgentCodeIn
				AND mabrm.wYearMth = syml.wYearMth
			WHERE (ISNULL(mabrm.wRollingAPlayHKD_WithoutInstant, 0) + ISNULL(mabrm.wRollingBPlayHKD_WithoutInstant, 0)) > 0 --2019-10-29_16:11:42  計算轉碼數那個LOGIC,拿走整個FOREIGN ROLLING, 不算海外單的轉碼
			GROUP BY
				ma.wAgentCodeIn, syml.wYearMth
		)
		,cteRolling AS (
				SELECT carl.wAgentCodeIn, MAX(carl.wYearMth) AS wYearMth
					FROM cteAgentRollingList carl
					GROUP BY carl.wAgentCodeIn
			)
			INSERT INTO #sAgentCheckInList(wRuleGroup, wAgentCodeIn, wYearMth)
			  SELECT 'AGENT',cr.wAgentCodeIn,
					cr.wYearMth 
				 FROM cteRolling cr;

		IF @sIsTestModel = 1
		BEGIN
			SELECT '#sAgentCheckInList' AS sAgentCheckInList,* FROM #sAgentCheckInList;
		END
		--INSERT INTO #sAgentRollingList(wAgentCodeIn, wYearMth, wAccountType, wRollingAmtHKD)
		--	SELECT carl.wAgentCodeIn, carl.wYearMth, carl.wAccountType, carl.wRollingInHKD  
		--		FROM cteAgentRollingList carl
		--		ORDER BY carl.wAgentCodeIn, carl.wYearMth

		--取得本戶連下線月轉碼(本月) In Rule的
		;WITH cteAgentRollingListInRule AS (
			SELECT sarl.wAgentCodeIn, sarl.wYearMth, sarl.wAccountType, sarl.wRollingAmtHKD, aatudr.RuleGade AS wRuleGade, aatudr.AccountType AS wAccountType_Cal, aatudr.RuleCheckType AS wRuleCheckType, aatudr.RowID AS wRuleRid,
					aatudr.RollingUpAmt10K * @s10K  AS wRollingAmtHKD_Month_In_Cal, 
					wRuleGradeRank = RANK () OVER ( PARTITION BY sarl.wAgentCodeIn
													ORDER BY aatudr.RuleGade DESC,sarl.wYearMth DESC,sarl.wRollingAmtHKD DESC)  
				FROM #sAgentRollingList sarl
					INNER JOIN  SUNERP.dbo.AgentAccTypeUpDownRule aatudr ON aatudr.RuleGroup = 'AGENT' AND aatudr.RuleCheckType = 'MONTH_ROLLING_WITH_DOWNLINE' AND  sarl.wRollingAmtHKD >= aatudr.RollingUpAmt10K * @s10K 
		)
		--計算本月最高的層級
		INSERT INTO #sAgentRollingInRule(wAgentCodeIn, wYearMth, wRuleGade, wAccountType_Cal, wRuleCheckType, wRuleRid, wRollingAmtHKD_Month_In_Cal)
			SELECT carlr.wAgentCodeIn, carlr.wYearMth,  carlr.wRuleGade, carlr.wAccountType_Cal, carlr.wRuleCheckType, carlr.wRuleRid, carlr.wRollingAmtHKD_Month_In_Cal
				FROM cteAgentRollingListInRule carlr
				WHERE carlr.wRuleGradeRank = 1;--最高的層級


		--本戶當月轉碼天數10天或以上(1個月內, 有10天轉碼入場天數)rolling day, 每天那怕轉 10次碼, 也當1次.  
		 ;WITH cteAgentRollingCheckIn AS (
				SELECT 
					sal.wAgentCodeIn, ertd.wYear + ertd.wMonth AS wYearMth, ertd.wDate
			FROM #sAgentList sal
			INNER JOIN dbo.eRollTran ert
				ON ert.wAgentCodeIn = sal.wAgentCodeIn
			INNER JOIN dbo.eRollTranDtl ertd
				ON ertd.wTranNo = ert.wTranNo
			INNER JOIN #sYearMthList syml
				ON syml.wYearMth = ertd.wYear + ertd.wMonth AND syml.wMthCount <= 0 -- THIS_MONTH_ROLLING_DAY(入場天數):算一個月
			 WHERE
				ertd.wDate <= @sCurDateTime
				AND ertd.wRolling <> 0
				AND ert.wShowType NOT IN ('B', 'BX', 'BE')
				AND ertd.wSettleInstantTranNo = ''
			GROUP BY
				sal.wAgentCodeIn, 
				ertd.wYear + ertd.wMonth,
				ertd.wDate
		), cteAgentCheckIn AS (
			SELECT  caci.wAgentCodeIn, caci.wYearMth,COUNT(1) AS wRollingDay			
			FROM cteAgentRollingCheckIn caci
			
			GROUP BY caci.wAgentCodeIn,caci.wYearMth
		)
		INSERT INTO #sAgentRollingDayList(wAgentCodeIn, wYearMth, wRollingDay)
			SELECT caci.wAgentCodeIn, caci.wYearMth, caci.wRollingDay  FROM cteAgentCheckIn caci


		;WITH cteAgentCheckInRule AS (
			SELECT caci.*, aatudr.RuleGade AS wRuleGade, aatudr.AccountType AS wAccountType_Cal, aatudr.RuleCheckType AS wRuleCheckType, aatudr.RowID AS wRuleRid, aatudr.RollingDay AS wRollingDay_In_Cal,
					wRuleGradeRank = RANK () OVER ( PARTITION BY caci.wAgentCodeIn
												ORDER BY aatudr.RuleGade DESC,caci.wYearMth DESC,caci.wRollingDay DESC)  
				FROM #sAgentRollingDayList caci
				INNER JOIN SUNERP.dbo.AgentAccTypeUpDownRule aatudr ON aatudr.RuleGroup = 'AGENT' AND aatudr.RuleCheckType = 'THIS_MONTH_ROLLING_DAY' AND caci.wRollingDay >= aatudr.RollingDay
		)
		INSERT INTO #sAgentRollingInRule(wAgentCodeIn, wYearMth, wRuleGade, wAccountType_Cal, wRuleCheckType, wRuleRid, wRollingDay_In_Cal)		
			SELECT cacr.wAgentCodeIn,cacr.wYearMth,  cacr.wRuleGade, cacr.wAccountType_Cal, cacr.wRuleCheckType, cacr.wRuleRid, cacr.wRollingDay_In_Cal
				FROM cteAgentCheckInRule cacr
				WHERE cacr.wRuleGradeRank = 1;


		--CheckIn
		;WITH cteCheckIn AS (
			SELECT sacil.wAgentCodeIn, sacil.wYearMth, aatudr.RuleGade AS wRuleGade, aatudr.AccountType AS wAccountType_Cal,aatudr.RowID AS wRuleRid,aatudr.RuleCheckType AS wRuleCheckType
				FROM #sAgentCheckInList AS sacil
				INNER JOIN SUNERP.dbo.AgentAccTypeUpDownRule aatudr ON sacil.wRuleGroup = aatudr.RuleGroup AND  aatudr.RuleGroup  = 'AGENT' AND aatudr.RuleCheckType = 'CHECKIN'
		)
		INSERT INTO #sAgentRollingInRule(wAgentCodeIn, wYearMth, wRuleGade, wAccountType_Cal, wRuleCheckType, wRuleRid)		
		SELECT cci.wAgentCodeIn, cci.wYearMth, cci.wRuleGade, cci.wAccountType_Cal,cci.wRuleCheckType, cci.wRuleRid  FROM cteCheckIn cci

		;WITH cteAgentRollingInRule AS (
			SELECT sarir.wAgentCodeIn, sarir.wYearMth, sarir.wRuleGade AS wRuleGade_Cal, sarir.wAccountType_Cal, sarir.wRuleCheckType, sarir.wRuleRid, sarir.wRollingAmtHKD_Month_In_Cal, sarir.wRollingDay_In_Cal,
				wRuleGradeRank = RANK () OVER ( PARTITION BY sarir.wAgentCodeIn
												ORDER BY sarir.wRuleGade DESC,sarir.wYearMth DESC,sarir.wRuleCheckType DESC)  	
				FROM #sAgentRollingInRule sarir

		)
		--更新AgentRule
		UPDATE r
			SET r.wRuleCheckType_Cal = carir.wRuleCheckType,
				r.wYearMth_Cal = carir.wYearMth,
				r.wAccountType_Cal = carir.wAccountType_Cal,
				r.wRollingAmtHKD_Month_In_Cal = carir.wRollingAmtHKD_Month_In_Cal,
				r.wRollingDay_In_Cal = carir.wRollingDay_In_Cal,
				r.wAccountTypeGroup_Cal = LEFT(carir.wAccountType_Cal, 1),
				r.wRuleGade_Cal = carir.wRuleGade_Cal,
				r.wNewRuleRid = carir.wRuleRid,
				r.wMemberDate_Cal = dbo.fnGetAcctLevelMemberDateTime(NULL, carir.wYearMth, aatur.MemberDateAddMonth, DEFAULT),
				r.wLevelDate_Cal = dbo.fnGetAcctLevelMemberDateTime(NULL, carir.wYearMth, aatur.LevelDateAddMonth, DEFAULT)			
		  FROM #sRtnList r
			INNER JOIN cteAgentRollingInRule carir ON r.wAgentCodeIn = carir.wAgentCodeIn
			INNER JOIN  SUNERP.dbo.AgentAccTypeUpDownRule aatur ON aatur.RowID = carir.wRuleRid
			WHERE carir.wRuleGradeRank = 1;


		 --2019-10-29_17:22:20  尊悅 & 尊盈 的會籍日期, 每次都要更新(不管升級或降級), 用最近CheckIn的wYearMth去算, 如果不一樣, 就要更新(最後特別處理)
		  UPDATE r
			 SET r.wMemberDate_Cal = dbo.fnGetAcctLevelMemberDateTime(NULL, sacil.wYearMth, @sCheckInMemberDateAddMonth, DEFAULT),
			 	 r.wYearMth_CheckIn = sacil.wYearMth
			FROM #sRtnList r
			INNER  JOIN #sAgentCheckInList AS sacil ON r.wAgentCodeIn = sacil.wAgentCodeIn AND sacil.wRuleGroup = 'AGENT'
			
		/*•
			升級：必需符合條件1或條件2其中一樣(當月+1個月)
			•維持等級：週期內滿足條件1或條件2其中一樣，刷新到期日(當月+1個月)
			•降級：到期日計算時，仍不滿足條件1或條件2，即時降級

			***** 更新了. 2019/10/03
			尊盈的層級保留期 : 本月+1個月      金太陽 | 卓越 | 至尊
			太陽只會有 會籍日期 : 本月+6個月, 便會降番落去 尊華, 沒有層級保留期.
			•A數、B數（只計菲律賓+西港再除以2）、即出數(不包已即出數)、海外點數的本戶連下線轉碼
			轉碼數看: 本月, 然後按照最後一次達標的月份去延伸他的會籍日期&層級日期    < 這個動作是每天更新的
			*/

		--更新wRollingAmtHKD_Month
	   UPDATE r
			SET r.wRollingAmtHKD_Month = sarl.wRollingAmtHKD
		  FROM #sRtnList r
		  INNER JOIN #sAgentRollingList sarl ON r.wAgentCodeIn = sarl.wAgentCodeIn

		--更新RollingDay
		UPDATE srl
			SET srl.wRollingDay = sardl.wRollingDay
			FROM #sRtnList AS srl 
			INNER JOIN #sAgentRollingDayList AS sardl ON sardl.wAgentCodeIn = srl.wAgentCodeIn
			


	END
	------------END ***Part06***  Calculation計算Agent要升級, 保留身份, 還是不升級--------------------------------

	------------***Part07***  Calculation計算股東要升級, 保留身份, 還是不升級------------------------------------
	BEGIN
	/*
		4.尊皇(代理)  --有股本  mAgent.wAgentType='AGENT'  &  mAgentBal.wCapitalAmt + wForeignCapitalAmt > 0
		非凡股東 S02 > 股東  S01
		S01 - 股東及二線股東
		S02 - 本戶連下線月轉碼8億或以上戶口   |    欠M不超過60天

		尊皇的層級保留期 : 本月+1個月 非凡股東
		股東 : 只要有股本, 便會是股東

		•升級：必需符合條件1+條件2。(當月+1個月)
		•維持等級：週期內滿足條件1+條件2，刷新到期日(當月+1個月)
		•降級：到期日計算時，仍不滿足條件1或條件2，即時降級

		***** 更新了. 2019/10/03
		•A數、B數（只計菲律賓+西港再除以2）、即出數(不包已即出數)、海外點數的本戶連下線轉碼

		轉碼數看: 當月
		更新 : (2019/09/03) 當股本有變動的時候, 即時update 他的身份.
	*/
		PRINT('Part07')
		
		IF @sIsTestModel = 1
		BEGIN
			SELECT '#sShareRollingList', *  FROM #sShareRollingList
		END
		--找當前的欠M天數 Logic跟spq.GetAgentCreditLabel(查數易左上角的欠M 60天或以上), 算直接授信Agent的下線, 排除其他下線.(經Joe確認@2019-10-17_18:11:13)

		;WITH cteDirectCreditAccLst AS (
				SELECT ma.wAgentCodeIn
				FROM mAgent ma
				INNER JOIN #sShareAgentList ssal ON ma.wAgentCodeIn = ssal.wAgentCodeIn
				WHERE wIsDirectCreditAcc = 'Y'
		),
		cteBadDebtLst AS (
			SELECT mae.wAgentCodeIn
				FROM dbo.mAgentExt AS mae
				INNER JOIN  cteDirectCreditAccLst cdca ON mae.wAgentCodeIn =  cdca.wAgentCodeIn
				WHERE ISNULL(mae.wCreditBlackList, '') = 'Y'
		)
		INSERT INTO #sShareNonBadDebtLst(wAgentCodeIn)
		SELECT cdca.wAgentCodeIn 
			FROM cteDirectCreditAccLst AS cdca
			LEFT JOIN  cteBadDebtLst cbd ON cdca.wAgentCodeIn = cbd.wAgentCodeIn
			WHERE cbd.wAgentCodeIn IS  NULL  --股東-- 除了信貸黑名單的股東


		;WITH cteDirectLevel AS (
			SELECT mal.wAgentCodeIn, snbdl.wAgentCodeIn AS wLvlAgentCodeIn, MAX(mal2.wAgentLevel) AS wDirectLevel
			FROM dbo.mAgentLevel mal
			INNER JOIN #sShareAgentList ssal ON mal.wLvlAgentCodeIn = ssal.wAgentCodeIn
			INNER JOIN #sShareNonBadDebtLst snbdl
				ON snbdl.wAgentCodeIn = mal.wLvlAgentCodeIn
			INNER JOIN dbo.mAgentLevel mal2
			ON mal.wAgentCodeIn = mal2.wAgentCodeIn
			AND ISNULL(mal2.wExpireYearMth,'') = ''
			INNER JOIN dbo.mAgent ma2 
			ON mal2.wLvlAgentCodeIn = ma2.wAgentCodeIn 		
			AND ma2.wIsDirectCreditAcc = 'Y'
			AND ISNULL(mal.wExpireYearMth,'') = ''
			GROUP BY mal.wAgentCodeIn, snbdl.wAgentCodeIn
		)		
		--直接授信Agent的下線,排除其他直接授信或其下線...
		INSERT INTO #sShareMarkerDownLineAgent(wAgentCodeIn, wLvlAgentCodeIn)
			SELECT dl.wAgentCodeIn, dl.wLvlAgentCodeIn
			FROM cteDirectLevel dl	
			INNER JOIN mAgentLevel mal
			ON dl.wAgentCodeIn = mal.wAgentCodeIn
			AND dl.wDirectLevel = mal.wAgentLevel
			AND ISNULL(mal.wExpireYearMth,'') = '';

		;WITH cteAgentOverdueLst AS (
			SELECT DISTINCT dla.wLvlAgentCodeIn AS wAgentCodeIn
			FROM dbo.mAgentIOU iou
			INNER JOIN #sShareMarkerDownLineAgent dla
				ON iou.wAgentCodeIn = dla.wAgentCodeIn
			WHERE (iou.wOutstanding - iou.wFreezeAmt > 0) --扣除凍結數後仲有餘數的話
			AND iou.wOverdue = 'Y'
			AND ISNULL(iou.wMType,'') <> 'CH' --欠M天數 扣除個人借貸 --2019-10-28_11:03:43  欠M及天數扣除"個人借貸" 參考spq.GetAgentCreditLabel OP#34768 

		)
		--股東欠M天數
		INSERT INTO #sShareIOUOverDayLst(wAgentCodeIn,  wIOUOverDay)
			SELECT 
				dla.wLvlAgentCodeIn,
				MAX(DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), @sCurDateTime) - ISNULL(iou.wCreditDay, 0) + 1) AS wDayPassed
			FROM dbo.mAgentIOU iou	
			INNER JOIN #sShareMarkerDownLineAgent dla
				ON iou.wAgentCodeIn = dla.wAgentCodeIn
			INNER JOIN cteAgentOverdueLst saol
				ON saol.wAgentCodeIn = dla.wLvlAgentCodeIn
			WHERE (iou.wOutstanding - iou.wFreezeAmt > 0)
			    AND ISNULL(iou.wMType,'') <> 'CH' --欠M天數 扣除個人借貸 --2019-10-28_11:03:43  欠M及天數扣除"個人借貸" 參考spq.GetAgentCreditLabel OP#34768 
			GROUP BY 
				dla.wLvlAgentCodeIn;


		--沒有IOU OverDay的, 方便下面Join, 加回來
		;WITH cteNotInShareIOUOverDayLst AS (
			SELECT ssal.wAgentCodeIn, wIOUOverDay = 0
				FROM #sShareAgentList AS ssal
				LEFT JOIN #sShareIOUOverDayLst AS ssiodl ON ssiodl.wAgentCodeIn = ssal.wAgentCodeIn
				WHERE ssiodl.wAgentCodeIn IS NULL
		)
		INSERT INTO #sShareIOUOverDayLst(wAgentCodeIn, wIOUOverDay)
			SELECT cnisiodl.wAgentCodeIn, cnisiodl.wIOUOverDay FROM cteNotInShareIOUOverDayLst cnisiodl;

		--欠M天數不超過60天規定的
		;WITH cteIOUOverDayInRuleShareAgentList AS(
				SELECT ssiodl.wAgentCodeIn
					FROM #sShareIOUOverDayLst AS ssiodl
					WHERE ssiodl.wIOUOverDay <= @sShareMarkerNoReturnDay_S02
		
		)
		INSERT INTO #sShareAgentList_InIOUOverDayRule(wAgentCodeIn)
			SELECT cidirsa.wAgentCodeIn 
				FROM cteIOUOverDayInRuleShareAgentList cidirsa;


      --取得本戶連下線月轉碼(本月),因爲後面要顯示升級需要的轉碼數, 所以要找所有
		;WITH cteAgentRollingList AS (
			SELECT 
				ma.wAgentCodeIn,
				syml.wYearMth,
				ma.wAccountType AS wAccountType_Org,
				--2019-10-29_16:11:42  計算轉碼數那個LOGIC,拿走整個FOREIGN ROLLING, 不算海外單的轉碼
				SUM(ISNULL(mabrm.wRollingAPlayHKD_WithoutInstant, 0) + ISNULL(IIF(sbpcl.wCageCodeIn IS NOT NULL,mabrm.wRollingBPlayHKD_WithoutInstant / 2, 0), 0)) AS wRollingInHKD
			FROM #sShareAgentList AS  al
			INNER JOIN #sYearMthList syml
				ON syml.wMthCount <= 0 --這個SP是For每天算的, 只需要取當前的月份
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = al.wAgentCodeIn
			INNER JOIN dbo.mAgentLevel mal
				ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn
				AND (mal.wEffectYearMth <= syml.wYearMth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= syml.wYearMth))
			LEFT JOIN dbo.mAgentBalRollingMonth mabrm
				ON mabrm.wAgentCodeIn = mal.wAgentCodeIn
				AND mabrm.wYearMth = syml.wYearMth
			LEFT JOIN  #sBPlayCompList AS sbpcl ON sbpcl.wCageCodeIn = mabrm.wCageCodeIn --B數（只計菲律賓+西港再除以2）
			GROUP BY
				ma.wAgentCodeIn, ma.wAccountType, syml.wYearMth
		)
		INSERT INTO #sShareRollingList(wAgentCodeIn, wYearMth, wAccountType_Org, wRollingAmtHKD)
			SELECT carl.wAgentCodeIn, carl.wYearMth, carl.wAccountType_Org, carl.wRollingInHKD  
				FROM cteAgentRollingList carl
				ORDER BY carl.wAgentCodeIn, carl.wYearMth;


		IF @sIsTestModel = 1
		BEGIN
			SELECT '#sShareIOUOverDayLst',*  FROM #sShareIOUOverDayLst
		END

		 -- 算股東轉碼 & 欠M天數現時的Rule	
		 ;WITH cteShareJoinRule AS ( 
			SELECT ssrl.wAgentCodeIn,
				    ssrl.wYearMth,--本月, 用於算有效期
					ssrl.wAccountType_Org,
					ssrl.wRollingAmtHKD,
					aatudr.RollingUpAmt10K  * @s10K AS wRollingUpAmtHKD_InRule,
					ssiod.wIOUOverDay,
					IIF((ssrl.wRollingAmtHKD >= aatudr.RollingUpAmt10K * @s10K),'Y',  'N') AS wIsRollingInRule, 
					IIF(ssiod.wIOUOverDay <= aatudr.MarkerNoReturnDay OR aatudr.MarkerNoReturnDay = -1, 'Y', 'N') AS wIsIOUOverDayInRule,
					aatudr.RuleGade AS wRuleGade, aatudr.AccountType AS wAccountType_Cal,
					aatudr.RowID AS wRuleRid,
					aatudr.RuleCheckType AS wRuleCheckType_Cal,
					aatudr.RollingUpAmt10K * @s10K AS wRollingAmtHKD_Month_In_Cal,
					aatudr.MarkerNoReturnDay AS wIOUOverDay_In_Cal
				FROM #sShareRollingList ssrl
					INNER JOIN #sShareIOUOverDayLst ssiod ON ssiod.wAgentCodeIn = ssrl.wAgentCodeIn
					INNER JOIN SUNERP.dbo.AgentAccTypeUpDownRule aatudr ON aatudr.RuleGroup = 'SHARE' AND aatudr.RuleCheckType = 'ROLLING_WITH_DOWNLINE_IOU'

		 ),cteShareInRule AS ( 
			SELECT csjr.wAgentCodeIn, 
			        csjr.wYearMth,--本月, 用於算有效期
					csjr.wAccountType_Org, csjr.wRollingAmtHKD, csjr.wRollingUpAmtHKD_InRule, 
					csjr.wIOUOverDay, csjr.wIsRollingInRule, csjr.wIsIOUOverDayInRule, csjr.wRuleGade AS wRuleGade_Cal, csjr.wAccountType_Cal, csjr.wRuleRid AS wRuleRid_Cal, 
					csjr.wRuleCheckType_Cal,
					csjr.wRollingAmtHKD_Month_In_Cal,
					csjr.wIOUOverDay_In_Cal,
					wRuleGradeRank = RANK () OVER ( PARTITION BY csjr.wAgentCodeIn
												ORDER BY csjr.wRuleGade DESC, csjr.wYearMth DESC, csjr.wRollingAmtHKD DESC,csjr.wIOUOverDay DESC)  
				FROM cteShareJoinRule csjr
				WHERE csjr.wIsRollingInRule = 'Y'  AND csjr.wIsIOUOverDayInRule = 'Y' 
		)
		--股東中的Rule
		INSERT INTO #sShareRollingInRule(wAgentCodeIn, wYearMth, wAccountType_Org, wRollingAmtHKD, wIOUOverDay, wRuleGade_Cal, wAccountType_Cal, wRuleRid_Cal, wRuleCheckType_Cal,wRollingAmtHKD_Month_In_Cal,wIOUOverDay_In_Cal)
			SELECT csir.wAgentCodeIn, csir.wYearMth, csir.wAccountType_Org, csir.wRollingAmtHKD,  csir.wIOUOverDay, csir.wRuleGade_Cal, csir.wAccountType_Cal, 
					csir.wRuleRid_Cal, csir.wRuleCheckType_Cal,csir.wRollingUpAmtHKD_InRule,csir.wIOUOverDay_In_Cal
				FROM cteShareInRule csir
				WHERE wRuleGradeRank = 1;
		  /*
		  
			尊皇的層級保留期 : 本月+1個月 非凡股東
			股東 : 只要有股本, 便會是股東

			•升級：必需符合條件1+條件2。(當月+1個月)
			•維持等級：週期內滿足條件1+條件2，刷新到期日(當月+1個月)
			•降級：到期日計算時，仍不滿足條件1或條件2，即時降級
		  */

		--更新股東Result
		UPDATE r
			SET	 r.wRuleCheckType_Cal = ssri.wRuleCheckType_Cal,
				 r.wYearMth_Cal = ssri.wYearMth,
				 r.wAccountType_Cal = ssri.wAccountType_Cal,
				 r.wRollingAmtHKD_Month_In_Cal = ssri.wRollingAmtHKD_Month_In_Cal,
				 r.wIOUOverDay_In_Cal = ssri.wIOUOverDay_In_Cal,
			     r.wAccountTypeGroup_Cal = LEFT(ssri.wAccountType_Cal, 1),
				 r.wRuleGade_Cal = ssri.wRuleGade_Cal,
				 r.wNewRuleRid = ssri.wRuleRid_Cal,
				 r.wMemberDate_Cal = dbo.fnGetAcctLevelMemberDateTime(null,ssri.wYearMth, aatur.MemberDateAddMonth, DEFAULT),
				 r.wLevelDate_Cal = dbo.fnGetAcctLevelMemberDateTime(null,ssri.wYearMth, aatur.LevelDateAddMonth, DEFAULT)		
				 --r.wMemberDate_Cal = @sLongTermDateTime,
				 --r.wLevelDate_Cal = IIF(ssri.wAccountType_Cal = 'S02', dbo.fnGetAcctLevelMemberDateTime(@sCurDateTime,1,DEFAULT), @sLongTermDateTime)
			FROM #sRtnList r
			INNER JOIN  #sShareRollingInRule ssri ON r.wAgentCodeIn = ssri.wAgentCodeIn
			INNER JOIN  SUNERP.dbo.AgentAccTypeUpDownRule aatur ON aatur.RowID = ssri.wRuleRid_Cal
		
	   --更新wRollingAmtHKD_OneGame
	   UPDATE r
			SET r.wRollingAmtHKD_Month = ssri.wRollingAmtHKD
		  FROM #sRtnList r
		  INNER JOIN #sShareRollingInRule ssri ON r.wAgentCodeIn = ssri.wAgentCodeIn

		--更新wIOUOverDay
		UPDATE srl
			SET srl.wIOUOverDay = ssiodl.wIOUOverDay
			FROM #sRtnList AS srl
			INNER JOIN #sShareIOUOverDayLst AS ssiodl ON ssiodl.wAgentCodeIn = srl.wAgentCodeIn


	END
	------------END ***Part07***  Calculation計算股東要升級, 保留身份, 還是不升級-------------------------------

	------------***Part08***  根據上面算出來玩家, Agent,股東的信息, 計算最終是要升級, 保留身份, 還是不升級--------
	BEGIN
		--重要,首次運行時, 只要Check到層級/日期不一致(wAccountType_Cal <> wAccountType_Org, wMemberDate_Cal <> wMemberDate_Org, wLevelDate_Cal <> wLevelDate_Org),就會強制Update,這一個會放到後面,以免被Replace

	   --玩家 &  Agent 默認, 尊華N01, 沒有符合規則的戶口, 默認是N01
	   UPDATE  srl
		SET srl.wAccountType_Cal = aatudr.AccountType,
		    srl.wAccountTypeGroup_Cal = LEFT(aatudr.AccountType,1),
			srl.wRuleCheckType_Cal = aatudr.RuleCheckType,
			srl.wRuleGade_Cal = aatudr.RuleGade,
			srl.wNewRuleRid = aatudr.RowID,
			srl.wYearMth_Cal = @sCurYearMth_YearMthList,
			srl.wMemberDate_Cal = dbo.fnGetAcctLevelMemberDateTime(@sCurDateTime, NULL, aatudr.MemberDateAddMonth, DEFAULT),
			srl.wLevelDate_Cal = dbo.fnGetAcctLevelMemberDateTime(@sCurDateTime,NULL, aatudr.MemberDateAddMonth, DEFAULT),
			srl.wRollingAmtHKD_Month_In_Cal = aatudr.RollingUpAmt10K ,
			srl.wRollingAmtHKD_OneGame_In_Cal = aatudr.RollingUpAmt10K,
			srl.wRollingDay_In_Cal = aatudr.RollingDay,
			srl.wIOUOverDay_In_Cal = aatudr.MarkerNoReturnDay
		 FROM #sRtnList AS srl
		 INNER JOIN SUNERP.dbo.AgentAccTypeUpDownRule AS aatudr ON aatudr.RuleGroup = 'D_GAMBLER_AGENT'
		 WHERE ISNULL(srl.wAccountType_Cal,'') = '' AND srl.wRuleGroup IN('GAMBLER','AGENT');

		--股東默認
	   UPDATE  srl
		SET srl.wAccountType_Cal = aatudr.AccountType,
		    srl.wAccountTypeGroup_Cal = LEFT(aatudr.AccountType,1),
			srl.wRuleCheckType_Cal = aatudr.RuleCheckType,
			srl.wRuleGade_Cal = aatudr.RuleGade,
			srl.wNewRuleRid = aatudr.RowID,
			srl.wYearMth_Cal = @sCurYearMth_YearMthList,
			srl.wMemberDate_Cal = dbo.fnGetAcctLevelMemberDateTime(@sCurDateTime, NULL, aatudr.MemberDateAddMonth, DEFAULT),
			srl.wLevelDate_Cal = dbo.fnGetAcctLevelMemberDateTime(@sCurDateTime,NULL, aatudr.MemberDateAddMonth, DEFAULT),
			srl.wRollingAmtHKD_Month_In_Cal = aatudr.RollingUpAmt10K ,
			srl.wRollingAmtHKD_OneGame_In_Cal = aatudr.RollingUpAmt10K ,
			srl.wRollingDay_In_Cal = aatudr.RollingDay,
			srl.wIOUOverDay_In_Cal = aatudr.MarkerNoReturnDay
		 FROM #sRtnList AS srl
		 INNER JOIN SUNERP.dbo.AgentAccTypeUpDownRule AS aatudr ON aatudr.RuleGroup = 'SHARE' AND aatudr.AccountType = 'S01'
		 WHERE ISNULL(srl.wAccountType_Cal,'') = '' AND srl.wRuleGroup IN('SHARE');

		 --外線默認N01
	   UPDATE  srl
		SET srl.wAccountType_Cal = aatudr.AccountType,
		    srl.wAccountTypeGroup_Cal = LEFT(aatudr.AccountType,1),
			srl.wRuleCheckType_Cal = aatudr.RuleCheckType,
			srl.wRuleGade_Cal = aatudr.RuleGade,
			srl.wNewRuleRid = aatudr.RowID,
			srl.wYearMth_Cal = @sCurYearMth_YearMthList,
			srl.wMemberDate_Cal = dbo.fnGetAcctLevelMemberDateTime(@sCurDateTime, NULL, aatudr.MemberDateAddMonth, DEFAULT),
			srl.wLevelDate_Cal = dbo.fnGetAcctLevelMemberDateTime(@sCurDateTime,NULL, aatudr.MemberDateAddMonth, DEFAULT),
			srl.wRollingAmtHKD_Month_In_Cal = aatudr.RollingUpAmt10K ,
			srl.wRollingAmtHKD_OneGame_In_Cal = aatudr.RollingUpAmt10K ,
			srl.wRollingDay_In_Cal = aatudr.RollingDay,
			srl.wIOUOverDay_In_Cal = aatudr.MarkerNoReturnDay
		 FROM #sRtnList AS srl
		 INNER JOIN SUNERP.dbo.AgentAccTypeUpDownRule AS aatudr ON aatudr.RuleGroup = 'D_GAMBLER_AGENT'
		 WHERE  srl.wRuleGroup IN('OTHER');

		 --計算外線是否要升級
		UPDATE  r
				 SET r.wAccountType_New = r.wAccountType_Cal,
				r.wMemberDate_New = r.wMemberDate_Cal,
				r.wLevelDate_New = r.wLevelDate_Cal,
				r.wAccountTypeGroup_New = r.wAccountTypeGroup_Cal,
				r.wRuleGade_New = r.wRuleGade_Cal,
				r.wHasUpdate = IIF(r.wAccountType_Org <> r.wAccountType_Cal  OR r.wMemberDate_Org IS NULL OR r.wLevelDate_Org IS NULL OR  r.wMemberDate_Org <> r.wMemberDate_Cal OR r.wLevelDate_Org <> r.wLevelDate_Cal, 'Y', 'N'),
				r.wIsNeedUpDown = IIF(r.wAccountType_Org <> r.wAccountType_Cal, 'Y','N'),
				r.wIsNeedRefreshDate = IIF(r.wMemberDate_Org IS NULL OR r.wLevelDate_Org IS NULL OR r.wMemberDate_Org <> r.wMemberDate_Cal OR r.wLevelDate_Org <> r.wLevelDate_Cal, 'Y', 'N')
		 FROM #sRtnList AS r
		 WHERE  r.wRuleGroup IN('OTHER');
	
		--計算是否需要更新
		--類別不同(計算到的不是尊華會)
		UPDATE r
			SET r.wAccountType_New = r.wAccountType_Cal,
				r.wMemberDate_New = r.wMemberDate_Cal,
				r.wLevelDate_New = r.wLevelDate_Cal,
				r.wAccountTypeGroup_New = r.wAccountTypeGroup_Cal,
				r.wRuleGade_New = r.wRuleGade_Cal,
				r.wHasUpdate = 'Y',
				r.wIsNeedUpDown = 'Y',
				r.wIsNeedRefreshDate = 'Y'
			FROM #sRtnList r
			WHERE r.wAccountType_Cal IS NOT NULL AND (r.wAccountTypeGroup_Org <> r.wAccountTypeGroup_AgentType) AND r.wAccountTypeGroup_Org IN('G','A','S') AND r.wAccountTypeGroup_AgentType IN('G','A','S')
	 
	 	
		--計算是否需要更新
		--類別不同(計算到的是尊華會-->尊悅/尊盈)
		UPDATE r
			SET r.wAccountType_New = r.wAccountType_Cal,
				r.wMemberDate_New = r.wMemberDate_Cal,
				r.wLevelDate_New = r.wLevelDate_Cal,
				r.wAccountTypeGroup_New = r.wAccountTypeGroup_Cal,
				r.wRuleGade_New = r.wRuleGade_Cal,
				r.wHasUpdate = 'Y',
				r.wIsNeedUpDown = 'Y',
				r.wIsNeedRefreshDate = 'Y'
			FROM #sRtnList r
			WHERE r.wAccountType_Cal IS NOT NULL AND (r.wAccountTypeGroup_Org <> r.wAccountTypeGroup_AgentType) 
				AND r.wAccountTypeGroup_Org IN('N') AND r.wAccountTypeGroup_Cal IN('G','A')  AND r.wAccountTypeGroup_AgentType IN('G','A')


		--類別相同, 升級
		UPDATE  r
			 SET r.wAccountType_New = r.wAccountType_Cal,
				r.wMemberDate_New = r.wMemberDate_Cal,
				r.wLevelDate_New = r.wLevelDate_Cal,
				r.wAccountTypeGroup_New = r.wAccountTypeGroup_Cal,
				r.wRuleGade_New = r.wRuleGade_Cal,
				r.wHasUpdate = IIF(r.wAccountType_Org <> r.wAccountType_Cal OR r.wMemberDate_Org <> r.wMemberDate_Cal OR r.wLevelDate_Org< > r.wLevelDate_Cal, 'Y', 'N'),
				r.wIsNeedUpDown = IIF(r.wAccountType_Org <> r.wAccountType_Cal, 'Y','N'),
				r.wIsNeedRefreshDate = IIF(r.wMemberDate_Org <> r.wMemberDate_Cal OR r.wLevelDate_Org <> r.wLevelDate_Cal, 'Y', 'N')
			FROM #sRtnList r
			WHERE r.wAccountType_Cal IS NOT NULL AND (r.wAccountTypeGroup_Org = r.wAccountTypeGroup_Cal AND ISNULL(r.wRuleGade_Cal,0) >ISNULL(r.wRuleGade_Org,0))

	  --類別相同, 更新日期(等級相同)
		UPDATE  r
			 SET r.wAccountType_New = r.wAccountType_Cal,
				r.wMemberDate_New = r.wMemberDate_Cal,
				r.wLevelDate_New = r.wLevelDate_Cal,
				r.wAccountTypeGroup_New = r.wAccountTypeGroup_Cal,
				r.wRuleGade_New = r.wRuleGade_Cal,
				r.wHasUpdate = IIF(r.wMemberDate_Org IS NULL OR r.wLevelDate_Org IS NULL OR  r.wAccountType_Org <> r.wAccountType_Cal OR r.wMemberDate_Org <> r.wMemberDate_Cal OR r.wLevelDate_Org< > r.wLevelDate_Cal, 'Y', 'N'),
				r.wIsNeedUpDown = IIF(r.wAccountType_Org <> r.wAccountType_Cal, 'Y','N'),
				r.wIsNeedRefreshDate = IIF(r.wMemberDate_Org IS NULL OR r.wLevelDate_Org IS NULL OR r.wMemberDate_Org <> r.wMemberDate_Cal OR r.wLevelDate_Org <> r.wLevelDate_Cal, 'Y', 'N')
			FROM #sRtnList r
			WHERE r.wAccountType_Cal IS NOT NULL AND (r.wAccountTypeGroup_Org = r.wAccountTypeGroup_Cal AND r.wAccountType_Cal = r.wAccountType_Org) 
			AND (r.wMemberDate_Org IS NULL OR r.wLevelDate_Org IS NULL OR  r.wMemberDate_Org <> r.wMemberDate_Cal OR r.wLevelDate_Org <> r.wLevelDate_Cal)

		--層級到期,並且是降級
		UPDATE  r
			 SET r.wAccountType_New = r.wAccountType_Cal,
				r.wMemberDate_New = r.wMemberDate_Cal,
				r.wLevelDate_New = r.wLevelDate_Cal,
				r.wAccountTypeGroup_New = r.wAccountTypeGroup_Cal,
				r.wRuleGade_New = r.wRuleGade_Cal,
				r.wHasUpdate = IIF(r.wAccountType_Org <> r.wAccountType_Cal  OR r.wMemberDate_Org IS NULL OR r.wLevelDate_Org IS NULL OR  r.wMemberDate_Org <> r.wMemberDate_Cal OR r.wLevelDate_Org <> r.wLevelDate_Cal, 'Y', 'N'),
				r.wIsNeedUpDown = IIF(r.wAccountType_Org <> r.wAccountType_Cal, 'Y','N'),
				r.wIsNeedRefreshDate = IIF(r.wMemberDate_Org IS NULL OR r.wLevelDate_Org IS NULL OR r.wMemberDate_Org <> r.wMemberDate_Cal OR r.wLevelDate_Org <> r.wLevelDate_Cal, 'Y', 'N')
			FROM #sRtnList r
			WHERE (r.wMemberDate_Org IS NULL OR r.wLevelDate_Org IS NULL OR  CAST(r.wMemberDate_Org AS DATE) <= CAST(@sCurDateTime AS DATE)  OR CAST(r.wLevelDate_Org AS DATE) <= CAST(@sCurDateTime AS DATE)) 
				AND   r.wAccountType_Cal IS NOT NULL AND (r.wAccountTypeGroup_Org = r.wAccountTypeGroup_Cal AND ISNULL(r.wRuleGade_Cal,0) < ISNULL(r.wRuleGade_Org,0))


		--尊悅 & 尊盈 的會籍日期, 每次都要更新(不管升級或降級), 用最近CheckIn的wYearMth去算, 如果不一樣, 就要更新(最後特別處理)
		UPDATE r
			 SET r.wMemberDate_New = r.wMemberDate_Cal,
				 r.wIsNeedRefreshDate = 'Y',
				 r.wHasUpdate = 'Y'
			FROM #sRtnList r
			WHERE r.wYearMth_CheckIn IS NOT NULL AND (r.wMemberDate_Org IS NULL OR r.wMemberDate_New <> r.wMemberDate_Org)


	   --重要,首次運行時, 只要Check到層級/日期不一致(wAccountType_Cal <> wAccountType_Org, wMemberDate_Cal <> wMemberDate_Org, wLevelDate_Cal <> wLevelDate_Org),就會強制Update
	   IF @pIsFirstRun = 'Y'
	   BEGIN
	      --首次運行
		  PRINT(N'首次運行')
		  UPDATE r
			 SET r.wAccountType_New = r.wAccountType_Cal,
				r.wMemberDate_New = r.wMemberDate_Cal,
				r.wLevelDate_New = r.wLevelDate_Cal,
				r.wAccountTypeGroup_New = r.wAccountTypeGroup_Cal,
				r.wRuleGade_New = r.wRuleGade_Cal,
				r.wHasUpdate = IIF(r.wAccountType_Org <> r.wAccountType_Cal OR r.wMemberDate_Org IS NULL OR r.wLevelDate_Org IS NULL OR  r.wMemberDate_Org <> r.wMemberDate_Cal OR r.wLevelDate_Org <> r.wLevelDate_Cal, 'Y', 'N'),
				r.wIsNeedUpDown = IIF(r.wAccountType_Org <> r.wAccountType_Cal, 'Y','N'),
				r.wIsNeedRefreshDate = IIF(r.wMemberDate_Org IS NULL OR r.wLevelDate_Org IS NULL OR r.wMemberDate_Org <> r.wMemberDate_Cal OR r.wLevelDate_Org <> r.wLevelDate_Cal, 'Y', 'N')
		  FROM #sRtnList r
		  WHERE (ISNULL(r.wAccountType_New,'') <> ISNULL(r.wAccountType_Org,'')) --層級不同
		        OR (r.wMemberDate_Org IS NULL OR  r.wMemberDate_Org <> r.wMemberDate_Cal)
			     OR (r.wLevelDate_Org IS NULL OR r.wLevelDate_Org <> r.wLevelDate_Cal);


	   END

	   --沒有更新的, wAccountType_New, wMemberDate_New, wLevelDate_New = *_Org
   		UPDATE  r
			 SET r.wAccountType_New = r.wAccountType_Org,
				r.wMemberDate_New = r.wMemberDate_Org,
				r.wLevelDate_New = r.wLevelDate_Org,
				r.wAccountTypeGroup_New = r.wAccountTypeGroup_Org,
				r.wRuleGade_New = r.wRuleGade_Org
			 FROM #sRtnList r
			 WHERE r.wHasUpdate = 'N'


		--計算一些值,e.g.wComingDegradeDay
		UPDATE  r
			 SET r.wComingDegradeDay = DATEDIFF(DAY, @sCurDateTime,IIF(r.wMemberDate_Org > r.wLevelDate_Org, r.wLevelDate_Org, r.wMemberDate_Org))
			 FROM #sRtnList r
			 WHERE  DATEDIFF(DAY, @sCurDateTime,IIF(r.wMemberDate_Org > r.wLevelDate_Org, r.wLevelDate_Org, r.wMemberDate_Org)) > 0 ;

		--計算升級需要的月轉碼
		UPDATE srl
			SET srl.wMoreRollingAmtHKD_ToNextGade = (aatudr.RollingUpAmt10K *  @s10K  - srl.wRollingAmtHKD_Month)
		--SELECT srl.wRollingAmtHKD_Month,aatudr.RollingUpAmt10K *  @s10K , (aatudr.RollingUpAmt10K *  @s10K  - srl.wRollingAmtHKD_Month) AS wMoreRollingAmtHKD_ToNextGade, srl.wAccountType_Cal, aatudr.AccountType
			FROM #sRtnList AS srl
			INNER JOIN SUNERP.dbo.AgentAccTypeUpDownRule AS aatudr ON srl.wRuleGroup = aatudr.RuleGroup AND 
					aatudr.RuleCheckType IN('MONTH_ROLLING','MONTH_ROLLING_WITH_DOWNLINE','ROLLING_WITH_DOWNLINE_IOU') AND srl.wRuleGade_Org + 1  = aatudr.RuleGade
			WHERE aatudr.RollingUpAmt10K *  @s10K  > srl.wRollingAmtHKD_Month;

		UPDATE srl
			SET srl.wNeedRollingAmtHKD_OneGame_ToNextGade = aatudr.RollingUpAmt10K *  @s10K
			FROM #sRtnList AS srl
			INNER JOIN SUNERP.dbo.AgentAccTypeUpDownRule AS aatudr ON srl.wRuleGroup = aatudr.RuleGroup AND aatudr.RuleCheckType IN('ONE_GAME_ROLLING') AND srl.wRuleGade_Org + 1  = aatudr.RuleGade;

		UPDATE srl
			SET srl.wThisGameMoreRollingAmtHKD_ToNextGade =  
					IIF(srl.wNeedRollingAmtHKD_OneGame_ToNextGade IS NOT NULL AND ISNULL(srl.wMoreRollingAmtHKD_ToNextGade,0) > ISNULL(srl.wNeedRollingAmtHKD_OneGame_ToNextGade,0), 
						srl.wNeedRollingAmtHKD_OneGame_ToNextGade,srl.wMoreRollingAmtHKD_ToNextGade)
				FROM #sRtnList AS srl
				WHERE srl.wMoreRollingAmtHKD_ToNextGade IS NOT NULL OR srl.wNeedRollingAmtHKD_OneGame_ToNextGade IS NOT NULL

          --計算維持需要的月轉碼
	  		UPDATE srl
			SET srl.wMoreRollingAmtHKD_ToKeepGade = (aatudr.RollingUpAmt10K *  @s10K - ISNULL(srl.wRollingAmtHKD_Month, 0))
			FROM #sRtnList AS srl
			INNER JOIN SUNERP.dbo.AgentAccTypeUpDownRule AS aatudr ON srl.wRuleGroup = aatudr.RuleGroup AND 
					aatudr.RuleCheckType IN('MONTH_ROLLING','MONTH_ROLLING_WITH_DOWNLINE','ROLLING_WITH_DOWNLINE_IOU') AND srl.wRuleGade_Org   = aatudr.RuleGade
			WHERE aatudr.RollingUpAmt10K *  @s10K > ISNULL(srl.wRollingAmtHKD_Month, 0)

			--WHERE aatudr.RollingUpAmt10K *  @s10K > ISNULL(srl.wRollingAmtHKD_Month, 0)
			--UPDATE srl
			--SET srl.wMoreRollingAmtHKD_ToKeepGade = (aatudr.RollingUpAmt10K *  @s10K - ISNULL(srl.wRollingAmtHKD_Month, 0))
			;WITH cteOneGame AS (
			  SELECT  srl.wAgentCodeIn, aatudr.RollingUpAmt10K *  @s10K AS wNeedRollingAmtHKD_OneGame_ToKeepGade	FROM #sRtnList AS srl
				INNER JOIN SUNERP.dbo.AgentAccTypeUpDownRule AS aatudr ON srl.wRuleGroup = aatudr.RuleGroup AND 
						aatudr.RuleCheckType IN('ONE_GAME_ROLLING') AND srl.wRuleGade_Org   = aatudr.RuleGade
				WHERE aatudr.RollingUpAmt10K *  @s10K > ISNULL(srl.wRollingAmtHKD_OneGame, 0) 
			)
			UPDATE srl
				SET srl.wNeedRollingAmtHKD_OneGame_ToKeepGade = cog.wNeedRollingAmtHKD_OneGame_ToKeepGade
			FROM #sRtnList AS srl
			INNER JOIN  cteOneGame cog ON cog.wAgentCodeIn = srl.wAgentCodeIn
			INNER JOIN SUNERP.dbo.AgentAccTypeUpDownRule AS aatudr ON srl.wRuleGroup = aatudr.RuleGroup AND 
					aatudr.RuleCheckType IN('MONTH_ROLLING') AND srl.wRuleGade_Org   = aatudr.RuleGade
			WHERE aatudr.RollingUpAmt10K *  @s10K > ISNULL(srl.wRollingAmtHKD_Month, 0);
    

	END
	------------END ***Part08***  根據上面算出來玩家, Agent,股東的信息, 計算最終是要升級, 保留身份, 還是不升級--------
	IF @sIsTestModel IN( 1,2)
	BEGIN
		PRINT(CONCAT('@pIsRunAgentList=',@pIsRunAgentList))
		SELECT r.*	FROM #sRtnList r
			LEFT JOIN #sAgentList_CalAgentAccountTypeUpDown sag ON r.wAgentCodeIn = sag.wAgentCodeIn
			WHERE (ISNULL(@pReturnAgentLimitParamIn,'') = 'N' OR (@pReturnAgentLimitParamIn = 'Y' AND sag.wAgentCodeIn IS NOT NULL))
				  AND (ISNULL(@pComingDegradeBeforeDay,0) = 0 OR r.wComingDegradeDay = @pComingDegradeBeforeDay);

		SELECT 'wIsNeedUpDown',r.* FROM #sRtnList r
			LEFT JOIN #sAgentList_CalAgentAccountTypeUpDown sag ON r.wAgentCodeIn = sag.wAgentCodeIn
			WHERE (ISNULL(@pReturnAgentLimitParamIn,'') = 'N' OR (@pReturnAgentLimitParamIn = 'Y' AND sag.wAgentCodeIn IS NOT NULL))
				  AND (ISNULL(@pComingDegradeBeforeDay,0) = 0 OR r.wComingDegradeDay = @pComingDegradeBeforeDay) and r.wIsNeedUpDown = 'Y'

		IF @pIsRunAgentList = 'Y'	  
		BEGIN
			SELECT N'wIsNeedUpDown分析Agent',r.wRowIndex,r.wAgentCodeIn,r.wDate,r.wRuleGroup,r.wHasUpdate,r.wNewRuleRid,r.wRuleCheckType_Cal,
				r.wYearMth_Cal,r.wAccountType_Org,r.wAccountType_New,r.wMemberDate_Org,r.wMemberDate_New,r.wLevelDate_Org,r.wLevelDate_New,
				r.wRollingAmtHKD_Month, r.wRollingDay
			FROM #sRtnList r
				LEFT JOIN #sAgentList_CalAgentAccountTypeUpDown sag ON r.wAgentCodeIn = sag.wAgentCodeIn
				WHERE (ISNULL(@pReturnAgentLimitParamIn,'') = 'N' OR (@pReturnAgentLimitParamIn = 'Y' AND sag.wAgentCodeIn IS NOT NULL))
					  AND (ISNULL(@pComingDegradeBeforeDay,0) = 0 OR r.wComingDegradeDay = @pComingDegradeBeforeDay) and r.wIsNeedUpDown = 'Y'
		END
		IF @pIsRunGamblersList = 'Y'
		BEGIN
			 SELECT N'wIsNeedUpDown分析玩家',r.wRowIndex,r.wAgentCodeIn,r.wDate,r.wRuleGroup,r.wHasUpdate,r.wNewRuleRid,r.wRuleCheckType_Cal,r.wYearMth_Cal,r.wAccountType_Org,r.wAccountType_New,
			 r.wMemberDate_Org,
			 r.wMemberDate_New,r.wLevelDate_Org,r.wLevelDate_New,
			 r.wRollingAmtHKD_Month,r.wRollingAmtHKD_OneGame
			 FROM #sRtnList r
				LEFT JOIN #sAgentList_CalAgentAccountTypeUpDown sag ON r.wAgentCodeIn = sag.wAgentCodeIn
				WHERE (ISNULL(@pReturnAgentLimitParamIn,'') = 'N' OR (@pReturnAgentLimitParamIn = 'Y' AND sag.wAgentCodeIn IS NOT NULL))
					  AND (ISNULL(@pComingDegradeBeforeDay,0) = 0 OR r.wComingDegradeDay = @pComingDegradeBeforeDay) and r.wIsNeedUpDown = 'Y'
		END
		IF @pIsRunShareList = 'Y'
		BEGIN
			 SELECT N'wIsNeedUpDown分析股東',r.wRowIndex,r.wAgentCodeIn,r.wDate,r.wRuleGroup,r.wHasUpdate,r.wNewRuleRid,r.wRuleCheckType_Cal,r.wYearMth_Cal,r.wAccountType_Org,r.wAccountType_New,r.wMemberDate_Org,
				r.wMemberDate_New,r.wLevelDate_Org,r.wLevelDate_New,
				r.wRollingAmtHKD_Month,r.wIOUOverDay
				FROM #sRtnList r
				LEFT JOIN #sAgentList_CalAgentAccountTypeUpDown sag ON r.wAgentCodeIn = sag.wAgentCodeIn
				WHERE (ISNULL(@pReturnAgentLimitParamIn,'') = 'N' OR (@pReturnAgentLimitParamIn = 'Y' AND sag.wAgentCodeIn IS NOT NULL))
					  AND (ISNULL(@pComingDegradeBeforeDay,0) = 0 OR r.wComingDegradeDay = @pComingDegradeBeforeDay) and r.wIsNeedUpDown = 'Y'
		END

	END

	--SELECT *
	-- INTO test.tempCalAgentAccountTypeUpDownV4_FirstRun
	-- FROM #sRtnList;
	
	--return
	SELECT r.wRowIndex, r.wAgentCodeIn, r.wDate, r.wAgentType, r.wRuleGroup, r.wYearMth, r.wHasUpdate, r.wIsNeedUpDown, r.wIsNeedRefreshDate, r.wRuleCheckType_Cal, r.wYearMth_Cal, 
			r.wAccountType_Org, r.wAccountType_Cal, r.wAccountType_New, r.wRollingAmtHKD_Month, r.wRollingAmtHKD_OneGame, r.wRollingDay, r.wIOUOverDay, r.wRollingAmtHKD_Month_In_Cal, r.wRollingAmtHKD_OneGame_In_Cal, 
			r.wRollingDay_In_Cal, r.wIOUOverDay_In_Cal, r.wMemberDate_Org, r.wMemberDate_Cal, r.wMemberDate_New, r.wLevelDate_Org, r.wLevelDate_Cal, r.wLevelDate_New, r.wAccountTypeGroup_Org, r.wAccountTypeGroup_AgentType, 
			r.wAccountTypeGroup_Cal, r.wAccountTypeGroup_New, r.wRuleGade_Org, r.wRuleGade_Cal, r.wRuleGade_New, r.wComingDegradeDay, r.wNeedRollingAmtHKD_OneGame_ToNextGade, r.wMoreRollingAmtHKD_ToNextGade, 
			r.wThisGameMoreRollingAmtHKD_ToNextGade, r.wNeedRollingAmtHKD_OneGame_ToKeepGade, r.wMoreRollingAmtHKD_ToKeepGade, r.wNewRuleRid, r.wYearMth_CheckIn 
		FROM #sRtnList r
		LEFT JOIN #sAgentList_CalAgentAccountTypeUpDown sag ON r.wAgentCodeIn = sag.wAgentCodeIn
		WHERE (ISNULL(@pReturnAgentLimitParamIn,'') = 'N' OR (@pReturnAgentLimitParamIn = 'Y' AND sag.wAgentCodeIn IS NOT NULL))
			  AND (ISNULL(@pComingDegradeBeforeDay,0) = 0 OR
				  (r.wComingDegradeDay <= @pComingDegradeBeforeDay AND r.wRuleGade_New = r.wRuleGade_Org AND r.wRuleGade_Org > r.wRuleGade_Cal)--For sms查即將降級
				)
			  AND (ISNULL(@pIsLimitHasUpdate, 'N') <> 'Y' OR r.wHasUpdate = 'Y')
			  AND (ISNULL(@pIsLimitNeedUpDown,'N') <> 'Y' OR r.wIsNeedUpDown = 'Y')

	IF OBJECT_ID('tempdb..#sAgentList_CalAgentAccountTypeUpDown') IS NOT NULL
		DROP TABLE #sAgentList_CalAgentAccountTypeUpDown;
	IF OBJECT_ID('tempdb..#sRule_Player') IS NOT NULL
		DROP TABLE #sRule_Player;
	IF OBJECT_ID('tempdb..#sRule_Agent') IS NOT NULL
		DROP TABLE #sRule_Agent; 
	IF OBJECT_ID('tempdb..#sRule_Share') IS NOT NULL
		DROP TABLE #sRule_Share;
	IF OBJECT_ID('tempdb..#sRtnList') IS NOT NULL
		DROP TABLE #sRtnList;
	IF OBJECT_ID('tempdb..#sGamblersList') IS NOT NULL
		DROP TABLE #sGamblersList;
	IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
		DROP TABLE #sAgentList;
	IF OBJECT_ID('tempdb..#sShareAgentList') IS  NOT NULL
		DROP TABLE #sShareAgentList;
	IF OBJECT_ID('tempdb..#sYearMthList') IS NOT NULL
		DROP TABLE #sYearMthList;
	IF OBJECT_ID('tempdb..#sGamblersRollingOneGameList') IS NOT NULL
		DROP TABLE #sGamblersRollingOneGameList;
	IF OBJECT_ID('tempdb..#sGamblerRolling') IS NOT NULL
		DROP TABLE #sGamblerRolling;
	IF OBJECT_ID('tempdb..#sGamblerRollingInRule') IS NOT NULL
		DROP TABLE #sGamblerRollingInRule;
	IF OBJECT_ID('tempdb..#sAgentRollingList') IS NOT NULL
		DROP TABLE  #sAgentRollingList;
	IF OBJECT_ID('tempdb..#sAgentRollingInRule') IS NOT NULL
		DROP TABLE  #sAgentRollingInRule;
	IF OBJECT_ID('tempdb..#sShareRollingList') IS NOT NULL
		DROP TABLE #sShareRollingList;
	IF OBJECT_ID('tempdb..#sShareMarkerDownLineAgent') IS NOT NULL
		DROP TABLE #sShareMarkerDownLineAgent;
	IF OBJECT_ID('tempdb..#sShareNonBadDebtLst') IS NOT NULL
		DROP TABLE #sShareNonBadDebtLst;
	IF OBJECT_ID('tempdb..#sShareIOUOverDayLst') IS NOT NULL
		DROP TABLE  #sShareIOUOverDayLst;
	IF OBJECT_ID('tempdb..#sShareRollingInRule') IS NOT NULL
		DROP TABLE #sShareRollingInRule;
	IF OBJECT_ID('tempdb..#sRuleGadeList') IS NOT NULL
		DROP TABLE #sRuleGadeList;
	IF OBJECT_ID('tempdb..#sNewAgentList') IS NOT NULL
		DROP TABLE #sNewAgentList;
	IF OBJECT_ID('tempdb..#sOtherLine') IS NOT NULL
		DROP TABLE #sOtherLine;
	IF OBJECT_ID('tempdb..#sOtherLineGrpList') IS NOT NULL
		DROP TABLE #sOtherLineGrpList;
	IF OBJECT_ID('tempdb..#sAgentCheckInList') IS NOT NULL
		DROP TABLE #sAgentCheckInList;
	IF OBJECT_ID('tempdb..#sAgentRollingDayList') IS NOT NULL
		DROP TABLE #sAgentRollingDayList;
	IF OBJECT_ID('tempdb..#sShareAgentList_InIOUOverDayRule') IS NOT NULL
		DROP TABLE #sShareAgentList_InIOUOverDayRule;
	IF OBJECT_ID('tempdb..#sBPlayCompList') IS NOT NULL
		DROP TABLE #sBPlayCompList;

END
GO
