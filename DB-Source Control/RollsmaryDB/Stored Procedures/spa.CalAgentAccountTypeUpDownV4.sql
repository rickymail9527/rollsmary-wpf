SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [spa].[CalAgentAccountTypeUpDownV4] (
/*
版面:   OP#32175, OP#34846, OP#35589,OP#35026, OP#36096,OP#36675  用於計算尊華會升降級, FEATURE [新會籍] 尊悅條件更新, 
Update:	2020-02-17_14:41:32
*/
	@pAgentList NVARCHAR(max),  --爲了方便處理,可以接收Json或單個Agent(不是Json格式)
	@pDate  DATE = NULL,  --null就GET今日
	@pFilterJson  NVARCHAR(MAX)  = N'{"ReturnAgentLimitParamIn":"Y"}',
	@pUpdDataSource VARCHAR(50) = '',--更新來源
	@pUpdDataAction VARCHAR(20) = '',--更新的Action
	@pRtnResult CHAR(1) = 'Y',
	@pResultJson NVARCHAR(max)  = '' OUTPUT

/*
@pFilterJson
 "IsLimitThisMonthNearlyDown": "Y"/"N"	--Y:只返回月底即將要降級的, N: 忽略這個即將降級的條件
 "IsLimitThisMonthNoRolling": "Y"/"N"	--Y:只返回這個月沒有轉碼的, N: 忽略這個本月沒轉碼的條件
 "ReturnAgentLimitParamIn":"Y" --Default  Y, 用於sms用,只返回傳過來的 但[spa].[DailyAgentAccountTypeUpDownV4] 調用時要傳N, 因爲要找下線
"IsFirstRun":"Y":  首次運行, 不管過期不過期, 全部Update,並且計算月份要延長可能到期前
"IsRunGamblersList":"N" 不睇玩家, 爲了測試方便睇數據
"IsRunAgentList":"N" 不睇Agent, 爲了測試方便睇數據
"IsRunOtherLineGrp": "N" 不睇外線, 爲了測試方便睇數據
"IsRunShareList":"N", 不睇股東, 爲了測試方便睇數據
"IsLimitNeedUpDown":"Y" 只睇升降級, 用於測試方便睇數據
"IsLimitHasUpdate":"Y" 只睇有更新, 用於測試方便睇數據
----此參數要去掉, 因爲不用了  "ComingDegradeBeforeDay":"15"  --用於查降級前多少天未達到維持層級轉碼。發sms用,  
'GAMBLER','AGENT','SHARE'
--RuleGroup: GAMBLER 玩家/AGENT 代理/SHARE 股東/N01NEW_ROLLING 新轉碼/N01_OTHER 外線/N01_COMP_ACC 公司戶口/UN_STATUS_T 停用戶口/UN_GROUP 未分組
*/
/*
exec  [spa].[CalAgentAccountTypeUpDownV4]  '1000010580',NULL,N'{"TestModel":20}','spa.SetCounterRollingCheckOut','CHECKOUT'
exec [spa].[CalAgentAccountTypeUpDownV4] '1000010580',null, N'{"ReturnAgentLimitParamIn":"N"}'
exec  [spa].[CalAgentAccountTypeUpDownV4]  '1000010580',NULL,NULL,'spa.SetCounterRollingCheckOut','CHECKOUT'
exec  [spa].[CalAgentAccountTypeUpDownV4]  '1000010580',NULL,NULL,'spa.SetCounterRollingCheckOut','CHECKOUT'
exec [spa].[CalAgentAccountTypeUpDownV4] '', null,N'{"IsLimitHasUpdate":"Y"}', 'demo','View'
exec [spa].[CalAgentAccountTypeUpDownV4] '1000048718' 
exec [spa].[CalAgentAccountTypeUpDownV4] '',NULL,NULL,'spa.SetCounterRollingCheckOut','CHECKOUT'
exec [spa].[CalAgentAccountTypeUpDownV4] '1000048718', null, N'{"IsFirstRun":"Y"}' 
exec [spa].[CalAgentAccountTypeUpDownV4] N'[{"wAgentCodeIn":"1000010020"}]','','', 'demo','View'
exec [spa].[CalAgentAccountTypeUpDownV4] N'[{"wAgentCodeIn":"1000010180"},{"wAgentCodeIn":"1000049328"},{"wAgentCodeIn":"1000010253"}]', '2019-04-06',N'{"ComingDegradeBeforeDay":"15"}' 
exec [spa].[CalAgentAccountTypeUpDownV4] N'[{"wAgentCodeIn":"1000010180"},{"wAgentCodeIn":"1000049328"},{"wAgentCodeIn":"1000010253"}]', '2019-04-06',N'{"ReturnAgentLimitParamIn":"Y"}' --Resut僅顯示傳進去的Agent
*/

)
AS 
/*
	版面: 用於計算尊華會升降級  OP#32175, OP#34381,OP#35589
	FEATURE [新會籍] 尊華會條件優化
	2020-02-17_16:41:44  手動計算玩家算出來的是N01處理 
	2020-02-17_12:23:33 N01更新wMemberDate(計算出來的是N01並且AgentAccType沒有Record時會有Error) 
	2020-02-12_18:40:04  玩家 來自轉RuleGroup ,並且計算出來 的是N01, 則更新 
	2020-01-30_20:44:47  更新G01-->N01的Case
	2020-01-19_14:44:36 OP#36096 FEATURE [新會籍] 澳洲場館的負轉碼數不計算在會籍 V3.10
	2019-12-31_12:12:21 更新MemberDate
	2019-12-09_17:08:44 優化 Return
	2019-12-09_09:43:26 [信貸] 欠M label logic 更新(新會籍參考的是 [spq].[GetAgentCreditLabel] ,用到了dbo.fnGetDirectCreditAccAgentList這個, 要相應更新)
	2019-12-06_17:37:53 OP#35589 [新會籍] 公司戶口不應該有會籍
	2019-12-01_07:54:42  OP#32175 FEATURE [新會籍] 尊華會條件優化
	2019-11-12_16:17:19  有傳AgentList, 最近3日先有轉碼既尊華會, 也要先skip唔睇(手動除外, {"IsManual":"Y"})
	2019-11-06_15:52:50  外線加上ShareGrp
	2019-11-02_15:21:34   加上 @pIsRecalAgentBal 
	2019-11-01_09:32:38   傳某個戶口, 取上下線時, 也可能會是股東
	--------以下爲10月前的Update--------------
	2019-10-27_14:26:01  更新, 準備上Live Calculation Report List
	2019-10-27_18:36:17  Fix計算單場的Calculation, 只計菲律賓+西港再除以2 & 加上首次運行時不RecalAgentBalRollingDay
	2019-10-28_11:03:43  欠M及天數扣除"個人借貸" 參考spq.GetAgentCreditLabel OP#34768 欠M及天數 都要把戶口全線"凍結數"及"個人借貸"扣除後(原本已經扣除凍結數)
	2019-10-28_17:26:30  1.如果@pDate是一個月最後一日,則到期日爲今天的不算 2.到期日改爲按日對比, 如果算出的Date(e.g.2019-10-31) <= Current Date(2019-10-31),則當到期, 要更新等級 3.月轉碼只算本月/本月+向前(舊賬不算,不用向前推),單場/CheckIn要向前算
	2019-10-29_15:33:20  sms查即將降級, 只出即將降級(但現時不需要/升/降級的)
	2019-10-29_16:11:42  計算轉碼數那個LOGIC,拿走整個FOREIGN ROLLING, 不算海外單的轉碼, 需求From GZ-問題研究區 2019-10-29 16:11 ***simon**
	2019-10-29_17:22:20  尊悅 & 尊盈 的會籍日期, 每次都要更新(不管升級或降級), 用最近CheckIn的wYearMth去算, 如果不一樣, 就要更新(最後特別處理) ***simon***
	2019-10-30_10:51:19   單場要算AgentLevel = 3. (Fix AgentCodeIn:1800028479, 轉碼：5566萬，時間： 2019-10-12, 但沒升級到王者G06)
	2019-10-31_20:10:33   外線層級改爲N01, 外線加上H,去掉P, P是屬於太陽城的,傳單個戶口, 也要Exclude外線, 外線返回N01
	  	 
	即時更新:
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
		•A數、B數（只計菲律賓+西港再除以2）、即出數 (不包已即出數)本戶線轉碼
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
		•A數、B數（只計菲律賓+西港再除以2）、即出數(不包已即出數)本戶連下線轉碼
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
				@pTestModel				INT = 0, -- 開發階段, 方便debug, @pTestModel = 1時, 會Select一些額外的內容
				@pIsLimitThisMonthNearlyDown VARCHAR(1) = 'N',--Y:只返回月底即將要降級的, N: 忽略這個即將降級的條件
				@pIsLimitThisMonthNoRolling VARCHAR(1) = 'N', --Y:只返回這個月沒有轉碼的, N: 忽略這個本月沒轉碼的條件
				@pCalVersion			     VARCHAR(10) = '', ---'V4'/'V4.3'  --
				@sSysRemark				   NVARCHAR(1500) = '';


		DECLARE 
			@sCurDateTime					DATETIME2(7) = dbo.fnUTC8Now(), --當前時間
			@sThisMonthLastDay			    DATE, ---本月最後一天, 月底即將降級的要用這個去算 @pIsLimitThisMonthNearlyDown = 'Y'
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
			@sNullDateUseMinCompare			DATE = '1900-01-01', --爲了方便處理包括null值的Data的對比是否相等, 加上了Min date
			@sShareMarkerNoReturnDay_S02	INT, ----股東 S02 欠M不超過60天 - (SUNERP.dbo.AgentAccTypeUpDownRule AS aatudr aatudr.AccountType = 'S02')
			@sShareRollingUpAmt10K_S02		NUMERIC(18, 4),---股東, S02 - 本戶連下線月轉碼到8億(SUNERP.dbo.AgentAccTypeUpDownRule AS aatudr aatudr.AccountType = 'S02')
			
			@sShareCurPeriod				VARCHAR(6), ----暫時沒有用到, V3有,  用於算股東的當月  
			@sAgentCurPeriod				VARCHAR(6); ----暫時沒有用到, V3有, 用於算代理/玩家的當月
			--@sLastDateOfLastYearMth   DATETIME2(7), --已經不用, 因爲欠M天數只算現時


		DECLARE @sAgentListJson NVARCHAR(max),
				@sResultJson	NVARCHAR(max);

		-- OP#34846 尊悅條件更新
		DECLARE	@pIsFmManualChangeAcctType CHAR(1)  = 'N', --Y/N 是否 手動編輯會籍, @pUpdDataAction = 'MANUAL_CHG_ACCT_TYPE'時爲Y
				@pIsFmManualRecal CHAR(1) = 'N',  --Y/N  手動計算會籍
				@pUpdDataTableName VARCHAR(50) = '', --更新的Table
				@pUpdDataTableRid  BIGINT = 0,
				@sMinRollingOneGame NUMERIC(18,4) = 2000000.0000 --單場最小, 用於查詢單場時縮小範圍


		SET @sCurDateTime = ISNULL(@pDate, @sCurDateTime); --有傳Date當前時間取傳的
		SET @pDate = ISNULL(@pDate, @sCurDateTime); ---沒有Date GET今日
		SET @sThisMonthLastDay = DATEADD(DAY,-1,(DATEADD(MONTH, 1, FORMAT(DATEADD(DAY, 0, @pDate), 'yyyy-MM-01'))));
		SET @sShareCurPeriod = FORMAT(DATEADD(DAY, 0, @sCurDateTime), 'yyyyMM');--暫時沒有用到, V3有
		SET @sAgentCurPeriod = FORMAT(DATEADD(DAY, 0, @sCurDateTime), 'yyyyMM');--暫時沒有用到, V3有
		SET @pIsFmManualChangeAcctType = IIF(@pUpdDataAction = 'MANUAL_CHG_ACCT_TYPE', 'Y','N');
		SET @pIsFmManualRecal = IIF(@pUpdDataAction = 'MANUAL_RECAL', 'Y','N');

		SET @sIsCalDateInLastDayOfMonth =  IIF(EOMONTH(@pDate) = @pDate, 'Y','N'); --Check是否是一個月最後一天



		--@sLastDateOfLastYearMth已經不用  SET @sLastDateOfLastYearMth = FORMAT(DATEADD(DAY,-1,CAST( FORMAT(DATEADD(DAY, 0, @sCurDateTime), 'yyyy-MM-01') AS DATE)),'yyyy-MM-dd') + ' 23:59:59' --上月最後一天, 用於算股東上月欠M天數

	END
	--------------END ***Part01***  Declare Variable--------------------------------------

	--------------***Part02***  Create Temp Table-------------------------------------------
	BEGIN
	     
		CREATE TABLE #sRtnList (
			wRowIndex	INT IDENTITY(1, 1), --用於查回自己方便一些
			wAgentCodeIn VARCHAR(14) PRIMARY KEY,
			wSysRemark NVARCHAR(4000) DEFAULT(''), --系統備註, .g.  Fix Data時可以標記
			wCalUpKeepJson  NVARCHAR(MAX) DEFAULT(''),
			wDate	   DATE, --當前的日期
			wAgentType  VARCHAR(15),
			wRuleGroup VARCHAR(14),--GAMBLER/AGENT/SHARE
			wYearMth  VARCHAR(6),--當前的年月, wAccountType_Snapshot會用這個Check			
			wHasUpdate VARCHAR(1),--Y/N  需要升降級或更新
			wIsNeedUpDown VARCHAR(1),--Y/N 需要升降級
			wIsNeedRefreshDate VARCHAR(1),----Y/N 需要更新日期
			wRuleCheckType_Cal VARCHAR(50) DEFAULT(''),--中的Rule
			wYearMth_Cal  VARCHAR(6) DEFAULT(''),--中Rule的年月
			wAccountType_Org VARCHAR(10),--AccountType, 當前的
			wAccountType_Cal VARCHAR(10),--AccountType,實時算的, 不考慮過期問題, 未過期的, 降級的, 同時會顯示爲階級的.
			wAccountType_New VARCHAR(10), --AccountType,新的, 加上過期處理, 未過期的, 不變.
			wRollingAmtHKD_Month  NUMERIC(18,4), --月結的轉碼(沒有排除,用於計算升級)
			wRollingAmtHKD_OneGame NUMERIC(18,4), --單場的轉碼
			wRollingDay  INT,--轉碼天數(用於代理)
			wIOUOverDay	 INT, --欠M天數(用於股東)			
			wRollingUpAmt_Month_Rule  NUMERIC(18,4), --中的Rule層級需要的--月結的轉碼
			wRollingUpAmt_OneGame_Rule NUMERIC(18,4), --中的Rule層級需要的--單場的轉碼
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
			wRuleGroupOrg VARCHAR(14),--GAMBLER/AGENT/SHARE
			wRuleCheckType_New VARCHAR(50),--中的Rule
			wRuleYearMth_New   VARCHAR(6), --中的Rule的月份, 用這個月份延長相應的層級或會籍日期
			wRollingAmtHKD_Month_ExcludeUsed NUMERIC(18,4),--月轉碼(排除上次用的, 可用於計算保持身份)
			wIsManual  CHAR(1) DEFAULT(''), -- Y/N是否計算會籍或手動編輯會籍
			wIsFmManualChangeAcctType CHAR(1),--Y/N是否 手動編輯會籍
			wIsFmChangeRuleGroup  CHAR(1),--Y/N  更改身份
			wIsFmFirstCal CHAR(1) DEFAULT('N'),--Y/N 第一條記錄
			wIsFmManualRecal CHAR(1),--Y/N是否 手動編輯會籍
			wIsFmExpired CHAR(1), --Y/N  會籍到期
			wIsFmKeepUpdAccType CHAR(1),--保持身份也Update(會籍過期,手動編輯會國)
			wRsIsUp  CHAR(1) DEFAULT('N'),--是否升級層級(e.g.A01-->A02)
			wRsIsDown  CHAR(1) DEFAULT('N'), --是否降級(e.g.A02-->A01) 
			wRsIsExtendMemberDt CHAR(1) DEFAULT('N'),--是否延長MemberDate的DateTime
			wRsIsExtendLevelDt CHAR(1) DEFAULT('N'), --延長了 LevelDate的DateTime
			wRsIsUpdUsedRollingDt CHAR(1) DEFAULT('N'),--是否更新了AgentAccType.UsedRollingStartDt/UsedRollingEndDt
			wRsIsThisMonthNearlyDown CHAR(1) DEFAULT('N'),--本月即將降級
			wRollingMaxDate  DATETIME2(7), --轉碼最大時間,用於更新MemberDate,  或者升/降到G01/A01
			wUsedRollingStartDt  DATETIME2(7), --升級用到的轉碼 (開始時間)>
			wUsedRollingEndDt  DATETIME2(7), --升級用到的轉碼 (結束時間) <=
			wOneGameRolling_RollTranNo VARCHAR(14),--單場轉碼的RollTranNo
			wLevelUsedLastRollTranNo VARCHAR(14),--層級用到最新的轉碼RollTranNo
			wRecKey   VARCHAR(36), --每條Record重新生成, 用於關聯AgentAccType或Log
			wUpdDataSource  VARCHAR(50), --更新來源
			wUpdDataAction VARCHAR(20), --更新方法
			wUpdDataTableName VARCHAR(50), --更新的Table
			wUpdDataTableRid INT,
			wAgentLevel int
			--END 2019-11-19_10:41:44 新增
		);

		--用於查舊的RuleGade
		CREATE TABLE #sRuleGadeList_All (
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
			wAgentLevel		INT,
			wRuleGroupFm  VARCHAR(14) DEFAULT 'GAMBLER',
			wRuleGroupTo  VARCHAR(14) DEFAULT 'GAMBLER',--玩家 #sGamblersList都是算出來玩家才會放到這個Table
			wIsFmFirstCal CHAR(1) DEFAULT 'N',
			wIsFmChangeRuleGroup CHAR(1) DEFAULT 'N',
			wIsFmExpired CHAR(1) DEFAULT 'N',
			wSysRemark NVARCHAR(1500) DEFAULT('') --系統備註, .g.  Fix Data時可以標記
		)

		--Agent(戶口)AgentList
		CREATE TABLE #sAgentList (		
			wAgentCodeIn	VARCHAR(14),
			wRuleGroupFm  VARCHAR(14) DEFAULT 'AGENT',
			wRuleGroupTo  VARCHAR(14) DEFAULT 'AGENT',--Agent(戶口)AgentList都是算出來玩家才會放到這個Table
			wIsFmFirstCal CHAR(1) DEFAULT 'N',
			wIsFmChangeRuleGroup CHAR(1) DEFAULT 'N',
			wIsFmExpired CHAR(1) DEFAULT 'N',
			wSysRemark NVARCHAR(1500) DEFAULT('') --系統備註, .g.  Fix Data時可以標記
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

		--OP#35589 COMP_ACC 公司戶口不應該有會籍
		CREATE TABLE #sCompAccList (
			wAgentCodeIn	VARCHAR(14)
		);

		--股東
		CREATE TABLE #sShareAgentList (		
			wAgentCodeIn	VARCHAR(14),
			wRuleGroupFm  VARCHAR(14) DEFAULT 'SHARE',
			wRuleGroupTo  VARCHAR(14) DEFAULT 'SHARE',--股東都是算出來玩家才會放到這個Table
			wIsFmFirstCal CHAR(1) DEFAULT 'N',
			wIsFmChangeRuleGroup CHAR(1) DEFAULT 'N',
			wIsFmExpired CHAR(1) DEFAULT 'N',
			wSysRemark NVARCHAR(1500) DEFAULT('') --系統備註, .g.  Fix Data時可以標記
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
			wRollingUpAmt_OneGame_Rule NUMERIC(18,4), --中的Rule層級需要的--單場的轉碼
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
			wRollingUpAmt_Month_Rule  NUMERIC(18,4), --中的Rule層級需要的--月結的轉碼
			wRollingUpAmt_OneGame_Rule NUMERIC(18,4) --中的Rule層級需要的--單場的轉碼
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
			wRollingUpAmt_Month_Rule  NUMERIC(18,4), --中的Rule層級需要的--月結的轉碼
			wRollingDay_In_Cal  INT--中的Rule層級需要的--轉碼天數(用於代理)
		);

		--股東轉碼(#sShareRollingList_LocationType 匯總)
		CREATE TABLE #sShareRollingList (
			wAgentCodeIn	VARCHAR(14),
			wYearMth		VARCHAR(6),---因爲是按月算, 所以要區分月
			wAccountType_Org VARCHAR(10),		
			wRollingAmtHKD		NUMERIC(22,4)
		);

		--OP#36096 分爲所有會籍場館(除澳洲), 澳洲場館(因爲澳洲場館不計負轉碼)
		CREATE TABLE #sShareRollingList_LocationType (
			wAgentCodeIn	VARCHAR(14),
			wLocationType	VARCHAR(15),--all_ex_aust/aust01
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
			wRollingUpAmt_Month_Rule  NUMERIC(18,4), --中的Rule層級需要的--月結的轉碼
			wIOUOverDay_In_Cal	 INT --中的Rule層級需要的--欠M天數(用於股東)
		);



	-----OP#34846 尊悅條件更新 新增Declare-------------
	BEGIN
		-----取得開數 Agent wRatio =0, 有B數單爲偷食
		CREATE TABLE #TelebetTranAPlayBEX_Cal
		(
			AdmissionID BIGINT
		)

		--用於算轉碼RollTranDtl的原始數據, 僅過濾Agent &  YearMonth
		CREATE TABLE #sOrgRollTranDtl ([RowID] [BIGINT] NOT NULL,
			[wCompNo] [INT] NOT NULL,
			[wCageCodeIn] [VARCHAR](14) NOT NULL,
			[wTranNo] [VARCHAR](14) NOT NULL,
			[wSeqNo] [INT] NOT NULL,
			[wDate] [DATE] NULL,
			[wShift] [CHAR](1) NOT NULL,
			[wPeriodCodeIn] [VARCHAR](14) NULL,
			[wRollDateTime] [DATETIME2](7) NOT NULL,
			[wCashType] [VARCHAR](5) NOT NULL,
			[wRolling] [NUMERIC](22, 4) NOT NULL,
			[wDailyBal] [NUMERIC](22, 4) NOT NULL,
			[wMthBal] [NUMERIC](22, 4) NOT NULL,
			[wRemark] [NVARCHAR](100) NULL,
			[wSetType] [VARCHAR](5) NULL,
			[wUpdBy] [BIGINT] NULL,
			[wUpdDt] [DATETIME2](7) NULL,
			[wPrtPage] [INT] NULL,
			[wPrtRow] [INT] NULL,
			[wRollTranBal] [NUMERIC](22, 4) NULL,
			[wIOURefNo] [VARCHAR](50) NULL,
			[wSettleInstantTranNo] [VARCHAR](20) NULL,
			[wYear] [VARCHAR](4) NULL,
			[wMonth] [VARCHAR](2) NULL,
			[wAgentCodeIn] [VARCHAR](14) NULL,
			[wCageDailyBal] [NUMERIC](22, 4) NULL,
			[wCageMthBal] [NUMERIC](22, 4) NULL,
			[wCurrCode] [VARCHAR](3) NOT NULL,
			[wFxRate] [NUMERIC](12, 6) NOT NULL,
			[wIsMthInterestRoll] [CHAR](1) NULL,
			[wIsLocalCapital] [CHAR](1) NULL,
			[wAuthBy] [BIGINT] NULL,
			[wFxRateChip] [NUMERIC](12, 6) NOT NULL,
			[wRollingHKD] [NUMERIC](22, 4) NOT NULL,
			[wTelbSessionID] [VARCHAR](35) NULL,
			[wRollSource] [VARCHAR](15) NOT NULL,
			[wGuid] [VARCHAR](30) NOT NULL);

		--Agent的轉碼記錄, 本月 + 2個月的數據, 用於算升級
		CREATE TABLE #sGamblersRollTranDtl (
			[wAgentCodeIn] [VARCHAR](14) NULL,
			[wDate] [DATE] NULL,
			[wCompNo] [INT] NOT NULL,
			[wCageCodeIn] [VARCHAR](14) NOT NULL,
			[wYearMth] [VARCHAR](6) NULL,
			[wRollDateTime] [DATETIME2](7) NOT NULL,
			[wRollingAmtHKD] [NUMERIC](38, 6) NULL
		) 

		--玩家 計算升級的轉碼數 本月 + 上2月
		CREATE TABLE #sGamblersRollingAmtHKD_Month_Up (
		   wAgentCodeIn VARCHAR(14),
		   wRollingAmtHKD_Month NUMERIC(18,4)
		);
		
		CREATE TABLE #sGamblersRollingAmtHKD_Month_Keep (
		   wAgentCodeIn VARCHAR(14),
		   wRollingAmtHKD_Month NUMERIC(18,4),
		   wIsNeedCalKeep  CHAR(1) --是否需要計算維持等級(重新計算, 或已過期)
		);

		--玩家  計算月轉碼UserdRolling
		CREATE TABLE #sGamblersAgentListByMonthUp_UsedRolling(
			wAgentCodeIn VARCHAR(14),
			wYearMth_Cal VARCHAR(6),
			wUsedRollingEndDt DATETIME2(7),
			wUsedRollingAmtHKD NUMERIC(18,4),
			wRollingUpAmt_Rule NUMERIC(18,4)
		);

		CREATE TABLE #sGamblersAgentListByMonthKeep_UsedRolling(
			wAgentCodeIn VARCHAR(14),
			wYearMth_Cal VARCHAR(6),
			wUsedRollingEndDt DATETIME2(7),
			wUsedRollingAmtHKD NUMERIC(18,4),
			wRollingUpAmt_Rule NUMERIC(18,4)
		);
	
		--RuleGade(要Filter RuleGroup)
		CREATE TABLE #sRuleGadeList (
			RuleGroup VARCHAR(20),
			AccountType VARCHAR(10),
			RuleGade INT 
		);

		--本月或最近2個月, 單場轉碼達200萬的原始記錄
		CREATE TABLE #sRollTranOneGame (
			wAgentCodeIn VARCHAR(14),
			wTranNo VARCHAR(14),
			wYearMth VARCHAR(6),
			wOutDateTime DATETIME2(7),
			wRollingAmtHKD_OneGame NUMERIC(18,4)
		);

		
		--玩家 用月轉碼算升級的AgentList Up
		CREATE TABLE #sGamblersAgentListByMonthUp (
			wAgentCodeIn VARCHAR(14),
			wAccountType_Cal VARCHAR(10),
			wYearMth_Cal VARCHAR(6),
			wRuleGade_Cal INT,
			wRollingUpAmt_Rule NUMERIC(18,4),
			wAccountType_Org VARCHAR(10),
			wRuleGade_Org INT,
			wUsedRollingStartDt DATETIME2(7),
			wUsedRollingEndDt DATETIME2(7),
			wRollingAmtHKD_Month NUMERIC(18,4)
		);

		CREATE TABLE #sGamblersAgentListByMonthKeep (
			wAgentCodeIn VARCHAR(14),
			wAccountType_Cal VARCHAR(10),
			wYearMth_Cal VARCHAR(6),
			wRuleGade_Cal INT,
			wRollingUpAmt_Rule NUMERIC(18,4),
			wAccountType_Org VARCHAR(10),
			wRuleGade_Org INT,
			wUsedRollingStartDt DATETIME2(7),
			wUsedRollingEndDt DATETIME2(7),
			wRollingAmtHKD_Month NUMERIC(18,4)
		);

		--玩家 單場升級的
		CREATE TABLE #sGamblersAgentListByOneGameUp (
			wAgentCodeIn VARCHAR(14),
			wAccountType_Cal VARCHAR(10),
			wYearMth_Cal VARCHAR(6),
			wRuleGade_Cal INT,
			wRollingUpAmt_Rule NUMERIC(18,4),
			wAccountType_Org VARCHAR(10),
			wRuleGade_Org INT,
			wUsedRollingStartDt DATETIME2(7),
			wUsedRollingEndDt DATETIME2(7),
			wTranNo VARCHAR(14),
			wOutDateTime DATETIME2(7),
			wRollingAmtHKD_OneGame NUMERIC(18, 4)
	
		);

		CREATE TABLE #sGamblersAgentListByOneGameKeep (
			wAgentCodeIn VARCHAR(14),
			wAccountType_Cal VARCHAR(10),
			wYearMth_Cal VARCHAR(6),
			wRuleGade_Cal INT,
			wRollingUpAmt_Rule NUMERIC(18,4),
			wAccountType_Org VARCHAR(10),
			wRuleGade_Org INT,
			wUsedRollingStartDt DATETIME2(7),
			wUsedRollingEndDt DATETIME2(7),
			wTranNo VARCHAR(14),
			wOutDateTime DATETIME2(7),
			wRollingAmtHKD_OneGame NUMERIC(18, 4)
	
		);


		--玩家 用升級的AgentList Up
		CREATE TABLE #sGamblersAgentListUp (
			wAgentCodeIn VARCHAR(14),
			wRuleRid_Cal BIGINT, --中的Rule Rid
			wRuleCheckType_Cal VARCHAR(50),--中的Rule
			wYearMth_Cal VARCHAR(6),
			wAccountType_Cal VARCHAR(10),
			wRuleGade_Cal INT,
			wRollingUpAmt_Rule NUMERIC(18,4),
			wAccountType_Org VARCHAR(10),
			wRuleGade_Org INT,
			wUsedRollingStartDt DATETIME2(7),
			wUsedRollingEndDt DATETIME2(7),
			wRollingAmtHKD_Month NUMERIC(18,4),--月轉碼
			wTranNo VARCHAR(14),
			wOutDateTime DATETIME2(7),
			wRollingAmtHKD_OneGame NUMERIC(18, 4)--升級用到的單場的轉碼

		);

		CREATE TABLE #sGamblersAgentListKeep (
			wAgentCodeIn VARCHAR(14),
			wRuleCheckType_Cal VARCHAR(50),--中的Rule
			wYearMth_Cal VARCHAR(6),
			wAccountType_Cal VARCHAR(10),
			wRuleGade_Cal INT,
			wRollingUpAmt_Rule NUMERIC(18,4),
			wAccountType_Org VARCHAR(10),
			wRuleGade_Org INT,
			wUsedRollingStartDt DATETIME2(7),
			wUsedRollingEndDt DATETIME2(7),
			wRollingAmtHKD_Month NUMERIC(18,4),
			wTranNo VARCHAR(14),
			wOutDateTime DATETIME2(7),
			wRollingAmtHKD_OneGame NUMERIC(18, 4)

		);

		--取得RuleGroup
		 CREATE TABLE #sAgentRuleGroupList_CalAgentAccountTypeUpDownV4
		  (		
				AgentCodeIn	   VARCHAR(14),
				RuleGroup		VARCHAR(14),
				RuleGroupDesc	NVARCHAR(300),
				AgentLevel	    INT,
				HasFind		  CHAR(1) DEFAULT 'N'
		  );

		 --要更新MemberDate的List
		 CREATE TABLE #sGamblersMemberDateUpdateList (
			wAgentCodeIn VARCHAR(14),
			wMemberDate_Cal  DATETIME2(7),
			wYearMth_CheckIn VARCHAR(6)
		 );
	END
	------End OP#34846 尊悅條件更新 新增Declare-------------------------------

	--OP#36096 澳洲場館的負轉碼數不計算在會籍  
	--澳洲場館 eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
		CREATE TABLE #sAustCompList_Cal(
			wCompNo INT,
			wCageCodeIn VARCHAR(14)
		);
	--END  OP#36096 澳洲場館的負轉碼數不計算在會籍------------------------------

	END
	------------END ***Part02***  Create Temp Table---------------------------------------
	-----------***Part02***  Create Temp Table 'V4.3'-------------------
	BEGIN
		-----OP#35026 Declare -----------
		CREATE TABLE #sAgentIOUOverDayList (
				AgentCodeIn			VARCHAR(14),
				IOUOverDay			INT,
				IsIOUOverDayInRule  CHAR(1)--Y/N
		);

		--保持身份(月轉碼或單場)
		CREATE TABLE #sGamblersAgentKeepRollingStartDt (
			wAgentCodeIn VARCHAR(14),
			wUsedRollingStartDt DATETIME2(7)
		);
		-----END OP#35026 Declare -----------

		CREATE TABLE #sAccTypeRule(
			RuleGroup VARCHAR(14),
			AccountType VARCHAR(10),
			AccountTypeRuleGade INT,
			RuleCheckType VARCHAR(50),
			RollingUpAmt NUMERIC(18,4),
			RollingUpAmtDesc NVARCHAR(50)
		);

		CREATE TABLE #sCalRollingUp_CalAcct
		(
			RowIndex					 BIGINT IDENTITY(1, 1), --用於查回自己方便一些
			AgentCodeIn                  VARCHAR(14),
			UpType					     VARCHAR(10),--UP/KEEP  
			RuleCheckType				 VARCHAR(50),
			RsIsMain					 CHAR(1) DEFAULT('N'),
			RecIsUpLevel                 CHAR(1), --Y/N
			RecIsUpMaxLevel             CHAR(1), --Y/N
			RankByAgent                  BIGINT,
			RollTranDtlRid               BIGINT,
			TranNo                       VARCHAR(14),
			WDate                        DATE,
			CompNo                       INT,
			CageCodeIn                   VARCHAR(14),
			YearMth                      VARCHAR(6),
			CheckInRollingMaxDateTime	DATETIME2(7),
			RollDateTime                 DATETIME2(7),
			OutDateTime					 DATETIME2(7),
			RollingAmtHKD                NUMERIC(38, 6),
			RollingAmtHKD_OneGame		 NUMERIC(38, 6),
			TotRollingAmtHKD              NUMERIC(38, 6),
			Rule_RollingUpAmt				NUMERIC(38, 6),
			UpToAccountType              VARCHAR(10),
			UpToLevelDate               DATETIME2(7),
			UpToMemberDate               DATETIME2(7),
			TotRollingAmtHKDDesc		 NVARCHAR(50),
			Rule_RollingUpAmtDesc		 NVARCHAR(50),			
			TotRollingAmtHKD_Month        NUMERIC(38, 6),
			TotRollingAmtHKD_Month_ExcludeUsed NUMERIC(38, 6),
			ParamRollDateTimeStartGreaterThan DATETIME2(7),
			ParamRollDateTimeEnd              DATETIME2(7),
			ParamAccountTypeMin               VARCHAR(10), ---G02, 用於計算升級
			ParamAccountTypeMax               VARCHAR(10), --G06
			CalUpKeepJson					 NVARCHAR(MAX) DEFAULT(''),
		);


		
		CREATE TABLE  #sCheckInList_CalAcct
		(
				AgentCodeIn				VARCHAR(14),
				UpToAccountType         VARCHAR(10),
				YearMth                 VARCHAR(6),
				RollingMaxDateTime		DATETIME2(7)
		);

	END
	-----------END ***Part02***  Create Temp Table 'V4.3'-------------------

	------------***Part03***  取得AgentList & 初始值------------------------------------------
	BEGIN	
	    --用於取得額外的Filter
		IF ISNULL(@pFilterJson,'') <> ''
		BEGIN
			SELECT TOP 1  @pComingDegradeBeforeDay = ComingDegradeBeforeDay, 
						  @pReturnAgentLimitParamIn = ReturnAgentLimitParamIn,
						  @pTestModel = TestModel,
						  @pIsFirstRun = IsFirstRun,
						  @pIsRunGamblersList = IsRunGamblersList,
						  @pIsRunAgentList = IsRunAgentList,
						  @pIsRunOtherLineGrp = IsRunOtherLineGrp,
						  @pIsRunShareList	= IsRunShareList, --是否運行股東,不睇股東, Default Y RUN
						  @pIsLimitNeedUpDown = IsLimitNeedUpDown, --只睇升降級, 用於測試方便睇數據 Default N
						  @pIsLimitHasUpdate	= IsLimitHasUpdate, --只睇有更新, 用於測試方便睇數據, Default N
						  @pIsRecalAgentBal = IsRecalAgentBal,
						  @pIsManual = IsManual,
						  @pIsLimitThisMonthNearlyDown = IsLimitThisMonthNearlyDown,
						  @pIsLimitThisMonthNoRolling = IsLimitThisMonthNoRolling,
						  @pCalVersion = CalVersion
				FROM OPENJSON(@pFilterJson)
				WITH(
				  ComingDegradeBeforeDay INT,
				  ReturnAgentLimitParamIn VARCHAR(1),
				  TestModel INT,
				  IsFirstRun VARCHAR(1),
				  IsRunGamblersList VARCHAR(1),
				  IsRunAgentList VARCHAR(1),
				  IsRunOtherLineGrp VARCHAR(1),
				  IsRunShareList			VARCHAR(1),  --是否運行股東,不睇股東, Default Y RUN
				  IsLimitNeedUpDown			VARCHAR(1), --只睇升降級, 用於測試方便睇數據 Default N
				  IsLimitHasUpdate			VARCHAR(1), --只睇有更新, 用於測試方便睇數據, Default N
				  IsRecalAgentBal			VARCHAR(1),
				  IsManual					VARCHAR(1), --是否手動
				  IsLimitThisMonthNearlyDown VARCHAR(1),
				  IsLimitThisMonthNoRolling VARCHAR(1),
				  CalVersion			    VARCHAR(10)
				);
		END
		--設置一些Default Value
		SET @pTestModel = ISNULL(@pTestModel,0);
		SET @pIsRunGamblersList = IIF(ISNULL(@pIsRunGamblersList,'') <> 'N','Y','N');--Default run
		SET @pIsRunAgentList = IIF(ISNULL(@pIsRunAgentList,'') <> 'N','Y','N');--Default run
		SET @pIsRunOtherLineGrp  = IIF(ISNULL(@pIsRunOtherLineGrp,'') <> 'N','Y','N');--Default run
		SET @pIsRunShareList  = IIF(ISNULL(@pIsRunShareList,'') <> 'N','Y','N');--Default run
	    SET @pIsLimitNeedUpDown  = IIF(ISNULL(@pIsLimitNeedUpDown,'') <> 'Y','N','Y');--Default N
		SET @pIsLimitHasUpdate  = IIF(ISNULL(@pIsLimitHasUpdate,'') <> 'Y','N','Y');--Default N
		SET @pIsLimitThisMonthNearlyDown  = IIF(ISNULL(@pIsLimitThisMonthNearlyDown,'') <> 'Y','N','Y');--Default N
		SET @pIsLimitThisMonthNoRolling  = IIF(ISNULL(@pIsLimitThisMonthNoRolling,'') <> 'Y','N','Y');--Default N
		--OP#35026 [新會籍] 欠M 60/100天內容優化, 2019年12月31日後才生效
		IF DATEDIFF(DAY,'2019-12-31',@pDate) > 0  
		BEGIN
			SET @pCalVersion = 'V4.3'
		END
		ELSE IF DATEDIFF(DAY,'2019-12-31',@pDate) = 0 
		BEGIN
			DECLARE @sDailyAllAgentLogUpdDataAction VARCHAR(30) = '',
					@sIsRunDailyAllAgent CHAR(1) = 'N'
			SET @sDailyAllAgentLogUpdDataAction = CONCAT('DAILY_ALL_AGENT_DONE_',FORMAT(@pDate, 'yyyyMMdd'));
			SET @sIsRunDailyAllAgent = 'N'
			IF EXISTS(SELECT 1 FROM SUNERP.dbo.AgentAccTypeLog AS aatl WHERE aatl.AgentCodeIn = '' AND aatl.UpdDataAction = @sDailyAllAgentLogUpdDataAction)
			BEGIN
				SET @sIsRunDailyAllAgent = 'Y'
			END
			IF @pUpdDataAction = 'DAILY_ALL_AGENT'  OR @sIsRunDailyAllAgent = 'Y'
			BEGIN
				SET @pCalVersion = 'V4.3'
			END
		END

		IF ISNULL(@pCalVersion,'') NOT IN('V4','V4.3')
		BEGIN
			IF  EXISTS(SELECT 1 FROM Rollsmary.dbo.mSysTable mst WHERE mst.wItemCode = 'CalAgentAccountTypeUpDownV4_Version' AND mst.wValue  = 'V4.3')
			BEGIN
				SET @pCalVersion = 'V4.3'
			END		
			ELSE 
			BEGIN
				SET @pCalVersion = 'V4'
			END
		END


		PRINT('@pIsLimitHasUpdate')
		PRINT(@pIsLimitHasUpdate)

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
				
	   	INSERT INTO #sRuleGadeList(RuleGroup, AccountType, RuleGade)
			SELECT aatudr.RuleGroup,aatudr.AccountType,aatudr.RuleGade
				FROM SUNERP.dbo.AgentAccTypeUpDownRule aatudr 
				WHERE aatudr.RuleGroup NOT IN('D_GAMBLER_AGENT')
				GROUP BY aatudr.RuleGroup,aatudr.AccountType,aatudr.RuleGade;

		INSERT INTO #sRuleGadeList(RuleGroup, AccountType, RuleGade)
			VALUES('AGENT','N01', 0),
				  ('GAMBLER','N01',0)

		--SELECT '##sRuleGadeList',* FROM #sRuleGadeList;
		;WITH cteRuleGadeList AS (
			SELECT aatudr.AccountType,SUNERP.dbo.fnGetAccountTypeRuleGadeV4(aatudr.AccountType) AS RuleGade
				FROM SUNERP.dbo.AgentAccTypeUpDownRule aatudr
				GROUP BY aatudr.AccountType
		)
		INSERT INTO #sRuleGadeList_All(wAccountType, wRuleGade)	
			SELECT crgl.AccountType, crgl.RuleGade FROM cteRuleGadeList crgl

		
		SELECT @sMinRollingOneGame =  MIN(aatudr.RollingUpAmt10K) *  @s10K FROM SUNERP.dbo.AgentAccTypeUpDownRule AS aatudr WHERE aatudr.RuleCheckType = 'ONE_GAME_ROLLING';
		
		--B數（只計菲律賓+西港再除以2）
		INSERT INTO #sBPlayCompList(wCompNo, wCageCodeIn)
			SELECT mc.wCompNo,mc.wCageCodeIn		
				FROM dbo.mCage AS mc INNER JOIN		
				dbo.mCompany AS c ON c.wCompNo = mc.wCompNo
				WHERE (c.wLocationGrp = 'philip02' OR c.wCompNo = 54) AND c.wStatus = 'A' AND c.wNotForRolling = 0 AND mc.wStatus = 'A';

		-- OP#36096 澳洲兩個場館( "墨爾本皇冠" 和 "悉尼星億" ) eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
		INSERT INTO #sAustCompList_Cal(wCompNo, wCageCodeIn)
			SELECT mc.wCompNo,mc.wCageCodeIn		
				FROM Rollsmary.dbo.mCage AS mc INNER JOIN		
				Rollsmary.dbo.mCompany AS c ON c.wCompNo = mc.wCompNo
				WHERE (c.wLocationGrp = 'aust01') AND c.wStatus = 'A' AND c.wNotForRolling = 0 AND mc.wStatus = 'A';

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

		IF @pTestModel = 5
		BEGIN
			SELECT '##sAgentList_CalAgentAccountTypeUpDown',* FROM #sAgentList_CalAgentAccountTypeUpDown
		END

		--傳進來的AgentList數量
		SELECT @sCountAgentParamIn = COUNT(1) FROM #sAgentList_CalAgentAccountTypeUpDown AS salcaatud;

		--如果沒有傳AgentList進來, 則返回所有AgentList
		IF @sCountAgentParamIn = 0
		BEGIN
			SET @pReturnAgentLimitParamIn = 'N';
		END

		
		--先取得外線戶口
		INSERT INTO  #sOtherLine (wLineGrp)
			SELECT wLineGrp FROM [dbo].[fnAgentAccountTypeUpDownV4OtherLine]()

		--公司戶口(只是需要把那個戶口設定係公司戶口, 不需要整條線.)
		INSERT INTO #sCompAccList
		   SELECT mac.wValue 
			FROM  Rollsmary.dbo.mAgentCategory mac
			WHERE mac.wType = 'COMP_ACC'
			GROUP BY mac.wValue;
		
	 DECLARE  @sRuleGroupResultJson NVARCHAR(max);

	  SET @sAgentListJson = ''
	 IF @sCountAgentParamIn = 0
	 BEGIN
		SELECT @sAgentListJson = (
			SELECT AgentCodeIn = ma.wAgentCodeIn
				FROM Rollsmary.dbo.mAgent AS ma
				WHERE ma.wType = 'AGENT'
				FOR JSON PATH
		);
	 END
	 ELSE
     BEGIN
		 SELECT @sAgentListJson = (
			SELECT AgentCodeIn = ds.wAgentCodeIn
				FROM #sAgentList_CalAgentAccountTypeUpDown ds
				FOR JSON PATH
			);

	 END

	EXEC SUNERP.spq.GetAgentRuleGroupV4 @pAgentList = @sAgentListJson, -- nvarchar(max)
		@pIsManual = @pIsFmManualRecal, -- char(1)
		@pRtnResult = 'N', -- char(1)
		@pResultJson = @sRuleGroupResultJson OUTPUT -- nvarchar(max)

	INSERT INTO #sAgentRuleGroupList_CalAgentAccountTypeUpDownV4(AgentCodeIn, RuleGroup, RuleGroupDesc, AgentLevel, HasFind)
	 SELECT AgentCodeIn, RuleGroup, RuleGroupDesc, AgentLevel, HasFind
		FROM OPENJSON(@sRuleGroupResultJson)
		WITH(AgentCodeIn	   VARCHAR(14),
				RuleGroup		VARCHAR(14),
				RuleGroupDesc	NVARCHAR(300),
				AgentLevel	    INT,
				HasFind		  CHAR(1));


	IF @sCountAgentParamIn = 1  AND EXISTS(SELECT 1 FROM #sAgentRuleGroupList_CalAgentAccountTypeUpDownV4 WHERE RuleGroup IN('AGENT','SHARE','N01_NEWROLLING') AND AgentLevel > 3)
	BEGIN
		SET @sAgentListJson = '';

		SELECT @sAgentListJson = (
			SELECT AgentCodeIn = mal.wLvlAgentCodeIn
				FROM #sAgentRuleGroupList_CalAgentAccountTypeUpDownV4 ds
				INNER JOIN dbo.mAgentLevel mal
					ON ds.AgentCodeIn = mal.wAgentCodeIn
				WHERE  mal.wExpireYearMth = '' AND mal.wAgentLevel < ds.AgentLevel AND mal.wAgentLevel >=3 AND mal.wLvlAgentCodeIn <> ds.AgentCodeIn
			GROUP BY mal.wLvlAgentCodeIn
			FOR JSON PATH
		);

		SET @sRuleGroupResultJson = '';
	
		 EXEC SUNERP.spq.GetAgentRuleGroupV4 @pAgentList = @sAgentListJson, -- nvarchar(max)
			@pIsManual = @pIsFmManualRecal, -- char(1)
			@pRtnResult = 'N', -- char(1)
			@pResultJson = @sRuleGroupResultJson OUTPUT -- nvarchar(max)

		  INSERT INTO #sAgentRuleGroupList_CalAgentAccountTypeUpDownV4(AgentCodeIn, RuleGroup, RuleGroupDesc, AgentLevel, HasFind)
			 SELECT AgentCodeIn, RuleGroup, RuleGroupDesc, AgentLevel, HasFind
				FROM OPENJSON(@sRuleGroupResultJson)
				WITH(AgentCodeIn	   VARCHAR(14),
						RuleGroup		VARCHAR(14),
						RuleGroupDesc	NVARCHAR(300),
						AgentLevel	    INT,
						HasFind		  CHAR(1));


	END
		
		--爲了數據準確, 有傳AgentList時, 就Recal一下, 爲了算轉碼準一些
		
		/*
		IF @sCountAgentParamIn > 0
		BEGIN
			IF ISNULL(@pIsFirstRun,'') <> 'Y' AND ISNULL(@pIsRecalAgentBal,'') <> 'N' --首次運行時, 不RecalAgentBalRollingDay
			BEGIN
				SET @sLoopIndex = 1
				PRINT('RecalAgentBal')
				WHILE @sLoopIndex <=  @sCountAgentParamIn
				BEGIN
					SELECT TOP 1 @sRecalAgentCodeIn = salcaatud.wAgentCodeIn FROM #sAgentList_CalAgentAccountTypeUpDown AS salcaatud WHERE salcaatud.wIndex = @sLoopIndex;
					--玩家不用Recal, 因爲已經不從gentBalRollingDay或Month裏面取
					IF NOT EXISTS(SELECT 1 FROM #sGamblersList sgl WHERE sgl.wAgentCodeIn  = @sRecalAgentCodeIn)
					BEGIN
						PRINT('RecalAgentBal Start')
						PRINT(@sRecalAgentCodeIn)		
					--	EXEC util.RecalAgentBalRollingDay @sRecalAgentCodeIn, @pDate, @pDate, 0, '', 'N', 'Y'
						PRINT('RecalAgentBal END')
					END
					SET @sLoopIndex = @sLoopIndex +  1;
				END
			END
		END
		*/

		
	END
	------------END ***Part03***  取得AgentList & 初始值 --------------------------------------

	------------***Part03***  取得AgentList & 初始值 V4.3------------------------------------------
	BEGIN
		SET @sResultJson = ''
		EXEC SUNERP.spq.GetAccTypeRuleV4 '','','N', @sResultJson OUTPUT;

		IF ISNULL(@sResultJson, '') <> ''
		BEGIN
			INSERT INTO #sAccTypeRule(RuleGroup, AccountType, AccountTypeRuleGade, RuleCheckType, RollingUpAmt, RollingUpAmtDesc)
				SELECT RuleGroup, AccountType, AccountTypeRuleGade, RuleCheckType, RollingUpAmt, RollingUpAmtDesc
					FROM OPENJSON(@sResultJson)
					WITH(
						RuleGroup VARCHAR(14),
						AccountType VARCHAR(10),
						AccountTypeRuleGade INT,
						RuleCheckType VARCHAR(50),
						RollingUpAmt NUMERIC(18,4),
						RollingUpAmtDesc NVARCHAR(50)
					);
		END
		IF @pTestModel = 20
		BEGIN
			SELECT '##sAccTypeRule',* FROM #sAccTypeRule 
		END

	END
   ------------END ***Part03***  取得AgentList & 初始值 V4.3------------------------------------------

	------------***Part04*** 取得現時AgentList的層級信息-------------------------
	BEGIN

		SET @sSysRemark = CONCAT('Cal Sp Start,  Param, Agent:',@pAgentList,' Filter:',@pFilterJson);
		SET @sSysRemark = CONCAT(@sSysRemark, ' ***Init Logic***>> ')
						

		;WITH cteAllList AS (
			SELECT wAgentCodeIn = sarg.AgentCodeIn,wAgentType = sarg.RuleGroup, wRuleGroup = sarg.RuleGroup, wAccountType_Org = ma.wAccountType,
			   wAccountTypeGroup_Org =  LEFT(ma.wAccountType, 1), wRuleGade_Org = srgl.wRuleGade, wSysRemark = sarg.RuleGroupDesc, wAgentLevel = sarg.AgentLevel
				FROM #sAgentRuleGroupList_CalAgentAccountTypeUpDownV4 AS sarg
				INNER JOIN Rollsmary.dbo.mAgent AS ma ON sarg.AgentCodeIn = ma.wAgentCodeIn
				LEFT JOIN #sRuleGadeList_All srgl ON ma.wAccountType = srgl.wAccountType
		)
		
		INSERT INTO #sRtnList(wAgentCodeIn, wDate,  wAgentType, wRuleGroup, wYearMth, wHasUpdate, wIsNeedUpDown, wIsNeedRefreshDate, 
				wAccountTypeGroup_AgentType, wAccountType_Org, wAccountType_Cal, wAccountType_New, wAccountTypeGroup_Org, wRuleGade_Org,
				wMemberDate_Org, wMemberDate_Cal, wMemberDate_New, wLevelDate_Org, wLevelDate_Cal, wLevelDate_New, wMoreRollingAmtHKD_ToNextGade, wRollingAmtHKD_Month, wRollingAmtHKD_OneGame, wRollingDay, wIOUOverDay, wNewRuleRid,
				wIsManual, wIsFmManualChangeAcctType, wIsFmManualRecal, wSysRemark,
				wRecKey, wUpdDataSource, wUpdDataAction, wUpdDataTableName, wUpdDataTableRid,wAgentLevel)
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
				NULL,  -- wNewRuleRid - bigint
				ISNULL(@pIsManual, 'N'), @pIsFmManualChangeAcctType, @pIsFmManualRecal, CONCAT(r.wSysRemark,' #CC101D Into RtnList:',wRuleGroup),
				CONVERT(VARCHAR(36), NEWID()), @pUpdDataSource, @pUpdDataAction, @pUpdDataTableName, @pUpdDataTableRid, r.wAgentLevel
			 FROM cteAllList AS r ;
		

		--wIsFmFirstCal
		UPDATE r
			SET r.wIsFmFirstCal = IIF(aat.AgentCodeIn IS NULL, 'Y','N'),
				r.wRuleGroupOrg = ISNULL(aat.RuleGroup,''),
			    r.wSysRemark = CONCAT(r.wSysRemark, 
					N', #CC102A 原始層級 Agent:',r.wAccountType_Org,
					', AgentAccType:',aat.AccountType,
					',LevelDate:',FORMAT(aat.LevelDate,'yyyy-MM-dd'),
					',MemDate:',FORMAT(aat.MemberDate,'yyyy-MM-dd'),
					',RuleGroupFm:',aat.RuleGroup,
					',RuleGroupTo:', r.wRuleGroup,
					IIF(aat.AgentCodeIn IS NULL, N', #CC102B 初次RUN',''))
			FROM #sRtnList AS r 
				LEFT JOIN  SUNERP.dbo.AgentAccType aat ON aat.AgentCodeIn = r.wAgentCodeIn			 

		--mAgent.wAccountType跟eAgentAccountTypeTranV2.wAccountTypeTo一致的, 日期才拿出來, 因爲按正常這兩個是一致的.
		UPDATE srl
				SET srl.wMemberDate_Org = aat.MemberDate,
					srl.wLevelDate_Org = aat.LevelDate,
					srl.wMemberDate_Cal= aat.MemberDate,
					srl.wLevelDate_Cal = aat.LevelDate,
					srl.wMemberDate_New= aat.MemberDate,
					srl.wLevelDate_New = aat.LevelDate,
					srl.wSysRemark = CONCAT(srl.wSysRemark, N', #CC102C mAgent=AgentAccType層級')					
			FROM #sRtnList srl 
			INNER JOIN SUNERP.dbo.AgentAccType AS aat  ON srl.wAgentCodeIn = aat.AgentCodeIn AND srl.wAccountType_Org = aat.AccountType


		--手動的, 先要按上次升級的AgentAccType.LastUpdUsedRollingDtTranV2Rid的wAccountTypeFm來算是否要升級
		--最後再更新回來
		IF @pIsFmManualRecal = 'Y'
		BEGIN
			UPDATE r
				SET r.wAccountType_Org =  eaattv.wAccountTypeFm,
					r.wRuleGade_Org = srgl.wRuleGade,
					r.wSysRemark = CONCAT(r.wSysRemark, N', #CC102F 手動舊層級跟上次,LastUpdUsedRollingDtTranV2Rid=',aat.LastUpdUsedRollingDtTranV2Rid,',srgl.wRuleGade=',srgl.wRuleGade,',eaattv.wAccountTypeFm=',eaattv.wAccountTypeFm)
				FROM #sRtnList r
				INNER JOIN  SUNERP.dbo.AgentAccType AS aat ON aat.AgentCodeIn = r.wAgentCodeIn
				INNER JOIN Rollsmary.dbo.eAgentAccountTypeTranV2 AS eaattv ON aat.LastUpdUsedRollingDtTranV2Rid = eaattv.RowID
				LEFT JOIN #sRuleGadeList_All srgl ON eaattv.wAccountTypeFm = srgl.wAccountType
				WHERE r.wRuleGroup = 'GAMBLER' AND aat.LastUpdUsedRollingDtTranV2Rid <> 0


		END
			
		--wIsFmChangeRuleGroup
		UPDATE r
			 SET r.wIsFmChangeRuleGroup = IIF(r.wRuleGroupOrg = r.wRuleGroup, 'N','Y'),
				 r.wIsFmManualChangeAcctType = @pIsFmManualChangeAcctType,
				 r.wIsFmManualRecal = @pIsFmManualRecal,
			 	r.wSysRemark = CONCAT(r.wSysRemark,N', #CC102D 來自:',IIF(r.wRuleGroupOrg = r.wRuleGroup, '',N' 改RuleGroup'),
									IIF(@pIsFmManualChangeAcctType = 'Y',N' ManualChangeAcctType',''),
									IIF(@pIsFmManualRecal = 'Y',N' ManualRecal','')
								  )
			FROM #sRtnList AS r ;


		;WITH cteRtnList AS (
			 SELECT r.wRowIndex,
					wIsFmExpired = IIF(CAST(aat.LevelDate AS DATE) <= CAST(@pDate AS DATE) OR CAST(aat.MemberDate AS DATE) <= CAST(@pDate AS DATE), 'Y', 'N')					
				FROM #sRtnList AS r 
				INNER JOIN  SUNERP.dbo.AgentAccType aat ON aat.AgentCodeIn = r.wAgentCodeIn
		)
		UPDATE r
			SET r.wIsFmExpired = cr.wIsFmExpired,
				r.wSysRemark = CONCAT(r.wSysRemark,N', #CC102E 過期:', cr.wIsFmExpired)
			FROM #sRtnList AS r 
				INNER JOIN  cteRtnList cr ON r.wRowIndex = cr.wRowIndex;

						

		--爲了提高效率, 先預處理
		--處理只返回月底即將要降級的
		IF @pIsLimitThisMonthNearlyDown = 'Y'
		BEGIN
			IF @pTestModel = 5
			BEGIN
				SELECT '#sRtnList_before__delete',EOMONTH(@pDate),* FROM #sRtnList
			END
			--爲了提高效率, 刪除一些不可能降級的
			DELETE #sRtnList WHERE wAccountType_Org IN('N01','S01');
			DELETE #sRtnList WHERE wAccountType_Org NOT IN('A01','G01') AND  CAST(wLevelDate_Org AS DATE) > EOMONTH(@pDate) --層級日期下個月的不會過期
			DELETE #sRtnList WHERE wAccountType_Org IN('A01','G01') AND CAST(wMemberDate_Org AS DATE) > EOMONTH(@pDate) --A01/G01會籍日期下個月的也不會過期
			DELETE #sRtnList WHERE wRuleGroup IN('UN_STATUS_T','N01_OTHER','N01_COMP_ACC','UN_GROUP')
			IF @pTestModel = 5
			BEGIN
				SELECT '#sRtnList_before__deleted',* FROM #sRtnList
			END

	
		END

		--本月有轉碼的, 刪除
		IF @pIsLimitThisMonthNoRolling = 'Y'
		BEGIN
			DELETE  srl
				FROM #sRtnList AS srl
				INNER JOIN  SUNERP.dbo.AgentAccType AS aat ON srl.wAgentCodeIn = aat.AgentCodeIn
				WHERE CONVERT(DATE,aat.RollingMaxDate) > EOMONTH(DATEADD(MONTH,-1,@pDate))

		
		END

		IF @sCountAgentParamIn > 0
		BEGIN
			--代理的, 有傳戶口時, 只睇上線或傳的戶口, 或改了戶口類型的
			DELETE r
				FROM #sRtnList AS r
			    INNER JOIN Rollsmary.dbo.mAgent AS ma ON r.wAgentCodeIn = ma.wAgentCodeIn
				LEFT JOIN #sAgentList_CalAgentAccountTypeUpDown AS salcaatud ON r.wAgentCodeIn = salcaatud.wAgentCodeIn
				WHERE ma.wAgentLevel <> 3  AND  salcaatud.wAgentCodeIn IS  NULL  AND r.wIsFmChangeRuleGroup <> 'Y'

		END
		  		
		
		--GAMBLER
		INSERT INTO #sGamblersList(wAgentCodeIn, wAgentLevel, wSysRemark, wIsFmFirstCal, wIsFmChangeRuleGroup, wRuleGroupFm,wRuleGroupTo,wIsFmExpired)
			SELECT r.wAgentCodeIn, r.wAgentLevel, r.wSysRemark,r.wIsFmFirstCal,r.wIsFmChangeRuleGroup,r.wRuleGroupOrg,r.wRuleGroup, r.wIsFmExpired
				FROM #sRtnList r
				WHERE r.wRuleGroup = 'GAMBLER';


		--AGENT
		INSERT INTO #sAgentList(wAgentCodeIn, wSysRemark,wIsFmFirstCal, wIsFmChangeRuleGroup, wRuleGroupFm,wRuleGroupTo,wIsFmExpired)
			SELECT r.wAgentCodeIn,  r.wSysRemark,r.wIsFmFirstCal,r.wIsFmChangeRuleGroup,r.wRuleGroupOrg,r.wRuleGroup, r.wIsFmExpired
				FROM #sRtnList r
					WHERE r.wRuleGroup = 'AGENT';

		--SHARE
		INSERT INTO #sShareAgentList(wAgentCodeIn,  wSysRemark,wIsFmFirstCal, wIsFmChangeRuleGroup, wRuleGroupFm,wRuleGroupTo,wIsFmExpired)
	  		SELECT r.wAgentCodeIn, r.wSysRemark,r.wIsFmFirstCal,r.wIsFmChangeRuleGroup,r.wRuleGroupOrg,r.wRuleGroup, r.wIsFmExpired
				FROM #sRtnList r
					WHERE r.wRuleGroup = 'SHARE';

	END
	------------END ***Part04***  取得現時AgentList的層級信息----------------------

	------------***Part04 V4.3*** 取得現時AgentList的層級信息---------------------
	BEGIN
	   PRINT('Part04 V4.3')
	   SET @sAgentListJson = ''
	   SELECT @sAgentListJson = (
		  SELECT AgentCodeIn = r.wAgentCodeIn
			FROM #sRtnList AS r
			WHERE r.wRuleGroup IN('GAMBLER', 'AGENT', 'SHARE')
			FOR JSON PATH
	   );

	   EXEC SUNERP.spq.GetAgentAcctTypeIOUOverDayV4 @sAgentListJson, @pDate, @pTestModel, 'N', @sResultJson OUTPUT;

	   IF ISNULL(@sResultJson,'') <> ''
	   BEGIN
			INSERT INTO #sAgentIOUOverDayList(AgentCodeIn, IOUOverDay, IsIOUOverDayInRule)
				SELECT AgentCodeIn, IOUOverDay, IsIOUOverDayInRule
					FROM OPENJSON(@sResultJson) 
					WITH(
						AgentCodeIn			VARCHAR(14),
						IOUOverDay			INT,
						IsIOUOverDayInRule  CHAR(1)--Y/N
					);		
	   END

	   SET @sResultJson = ''
	   SET @sAgentListJson = '';

		SELECT @sAgentListJson = (
		    SELECT AgentCodeIn = r.wAgentCodeIn
				FROM #sRtnList AS r	
				WHERE r.wRuleGroup IN('GAMBLER')
				FOR JSON PATH
		);
		EXEC sunerp.spq.GetAgentAcctTypeRollingCheckInV4 @pGamblersList= @sAgentListJson, -- nvarchar(max)
		    @pIsWithDownLine='N', -- char(1)
		    @pDate= @pDate, -- datetime2(7)
		    @pTestMode=  @pTestModel, -- int
		    @pIsRtnDtl='N', -- char(1)
		    @pRtnResult='N', -- char(1)
		    @pResultJson=@sResultJson OUTPUT -- nvarchar(max)


	   IF ISNULL(@sResultJson,'') <> ''
	   BEGIN
			INSERT INTO #sCheckInList_CalAcct(AgentCodeIn, UpToAccountType, YearMth, RollingMaxDateTime)
				  SELECT AgentCodeIn, UpToAccountType, YearMth, RollingMaxDateTime
					FROM OPENJSON(@sResultJson)
					WITH (
						AgentCodeIn				VARCHAR(14),
						UpToAccountType         VARCHAR(10),
						YearMth                 VARCHAR(6),
						RollingMaxDateTime		DATETIME2(7)
					);

		END 
	    
		SET @sResultJson = ''
	    SET @sAgentListJson = '';

		SELECT @sAgentListJson = (
		    SELECT AgentCodeIn = r.wAgentCodeIn
				FROM #sRtnList AS r	
				WHERE r.wRuleGroup IN('AGENT', 'SHARE')
				FOR JSON PATH
		);
		EXEC sunerp.spq.GetAgentAcctTypeRollingCheckInV4 @pGamblersList= @sAgentListJson, -- nvarchar(max)
		    @pIsWithDownLine='Y', -- char(1)
		    @pDate= @pDate, -- datetime2(7)
		    @pTestMode=  @pTestModel, -- int
		    @pIsRtnDtl='N', -- char(1)
		    @pRtnResult='N', -- char(1)
		    @pResultJson=@sResultJson OUTPUT -- nvarchar(max)

	   IF ISNULL(@sResultJson,'') <> ''
	   BEGIN
			INSERT INTO #sCheckInList_CalAcct(AgentCodeIn, UpToAccountType, YearMth, RollingMaxDateTime)
				  SELECT AgentCodeIn, UpToAccountType, YearMth, RollingMaxDateTime
					FROM OPENJSON(@sResultJson)
					WITH (
						AgentCodeIn				VARCHAR(14),
						UpToAccountType         VARCHAR(10),
						YearMth                 VARCHAR(6),
						RollingMaxDateTime		DATETIME2(7)
					);
		END

		UPDATE r
			 SET r.wRollingMaxDate = chk.RollingMaxDateTime,
				 r.wYearMth_CheckIn = chk.YearMth,
				  r.wSysRemark = CONCAT(r.wSysRemark, ', #CC106A CheckIn ',
											 chk.RollingMaxDateTime)
			FROM #sRtnList AS r
			INNER JOIN #sCheckInList_CalAcct AS chk ON r.wAgentCodeIn = chk.AgentCodeIn


	  IF @pTestModel = 10
	  BEGIN
		SELECT '##sAgentIOUOverDayList',* FROM #sAgentIOUOverDayList
	  END

	  UPDATE srl
			 SET srl.wIsFmKeepUpdAccType = IIF(ISNULL(@pIsFmManualRecal, '') = 'Y' OR srl.wIsFmExpired = 'Y' OR srl.wIsFmChangeRuleGroup = 'Y', 'Y','N')
		FROM #sRtnList AS srl

		UPDATE srl
			SET srl.wIOUOverDay = saiodl.IOUOverDay			
			FROM #sRtnList AS srl
			INNER JOIN #sAgentIOUOverDayList AS saiodl ON srl.wAgentCodeIn = saiodl.AgentCodeIn
		

	END
	------------END ***Part04 V4.3*** 取得現時AgentList的層級信息---------------------

	------------***Part05***  Calculation計算玩家要升級, 保留身份, 還是不升級------------------------------------
	IF @pCalVersion = 'V4'
	BEGIN
		 PRINT(@pCalVersion)
	     UPDATE srl
				SET srl.wMemberDate_Cal = srl.wMemberDate_Org,
					srl.wMemberDate_New = srl.wMemberDate_Org,
					srl.wSysRemark = CONCAT(srl.wSysRemark,
											N', #CG102 設MemDt Cal&New:',FORMAT(srl.wMemberDate_Org,'yyyy-MM-dd'),
											N' ***玩家升級Logic***>> ')
			FROM #sRtnList AS srl
			WHERE srl.wRuleGroup = 'GAMBLER'

		--Log SysRemark
		--UPDATE r
		--	SET r.wSysRemark =  CONCAT(r.wSysRemark,N' ***玩家升級Logic***>> ') 
		--	FROM #sRtnList AS r
		--	WHERE r.wRuleGroup = 'GAMBLER'

		--尊悅升級 Logic Init
		BEGIN
			INSERT INTO #TelebetTranAPlayBEX_Cal(AdmissionID )
				SELECT tt.AdmissionID --取得開數 Agent wRatio =0, 有B數單爲偷食
				FROM SUNERP.dbo.TelebetTran tt
				INNER JOIN #sGamblersList AS sgl ON   tt.AgentCodeIn = sgl.wAgentCodeIn
				INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
				INNER JOIN dbo.eBPlayTran ebpt ON ebpt.wRefNo = ttpti.RefNo
				INNER JOIN dbo.eBPlayTranAgent ebpta ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
				WHERE ebpta.wRatio = 0;
			--月轉碼原始data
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
					SELECT 
						crtd.*
						FROM cteRollTranDtl crtd
						INNER JOIN #sGamblersList al ON al.wAgentCodeIn = crtd.wAgentCodeIn
						INNER JOIN #sYearMthList syml
							ON syml.wMthCount <=  IIF(@sIsCalDateInLastDayOfMonth = 'Y', 1,2) AND crtd.wYear + crtd.wMonth = syml.wYearMth --當月+向前2個月
				)
				INSERT INTO #sOrgRollTranDtl(RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wPeriodCodeIn, wRollDateTime, wCashType, wRolling, wDailyBal, 
					wMthBal, wRemark, wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wRollTranBal, wIOURefNo, wSettleInstantTranNo, wYear, wMonth, wAgentCodeIn, wCageDailyBal, 
						wCageMthBal, wCurrCode, wFxRate, wIsMthInterestRoll, wIsLocalCapital, wAuthBy, wFxRateChip, wRollingHKD, wTelbSessionID, wRollSource, wGuid)
				SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wPeriodCodeIn, wRollDateTime, wCashType, wRolling, wDailyBal, 
						wMthBal, wRemark, wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wRollTranBal, wIOURefNo, wSettleInstantTranNo, wYear, wMonth, wAgentCodeIn, wCageDailyBal, 
						wCageMthBal, wCurrCode, wFxRate, wIsMthInterestRoll, wIsLocalCapital, wAuthBy, wFxRateChip, wRollingHKD, wTelbSessionID, wRollSource, wGuid
					FROM cteGamblersRollTranDtl cgrtd;


			--Log SysRemark
			UPDATE r
					SET r.wSysRemark = CONCAT(r.wSysRemark,N', #CG103A 最近轉碼',FORMAT(sortd.wRollDateTime,'yyyy-MM-dd HH:mm '),FORMAT(sortd.wRollingHKD/10000, 'C0'),'w')				
				FROM #sRtnList AS r
				OUTER APPLY(SELECT TOP 1 sortd.wRollDateTime,sortd.wRollingHKD, sortd.wRolling, sortd.wCurrCode FROM #sOrgRollTranDtl AS sortd WHERE sortd.wAgentCodeIn = r.wAgentCodeIn ORDER BY sortd.wRollDateTime desc) AS sortd
				WHERE r.wRuleGroup = 'GAMBLER' 


			;WITH cteAllRollTran AS
			(
				SELECT CASE WHEN ert.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE ert.wShowType END AS wShowType, 
				wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode 
				FROM dbo.eRollTran AS ert WITH (NOLOCK)
				LEFT JOIN #TelebetTranAPlayBEX_Cal ttapb
					ON wTelbSessionID = ttapb.AdmissionID
				UNION ALL
				SELECT wShowType, wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode FROM arch.vwRollTran AS vrt WITH (NOLOCK)
			),
			cteRollTranDtlOrg AS (
				SELECT 	srtd.wAgentCodeIn,
						srtd.wDate,
						srtd.wCompNo,
						srtd.wCageCodeIn,
						wYearMth = srtd.wYear + srtd.wMonth,
						srtd.wRollDateTime,
						wRollingAPlayHKD_WithoutInstant = (CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN IIF(ISNULL(srtd.wSettleInstantTranNo, '') <> '', 0, srtd.wRolling * srtd.wFxRate * srtd.wFxRateChip) ELSE 0 END),
						wRollingBPlayHKD_WithoutInstant = (CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN IIF(ISNULL(srtd.wSettleInstantTranNo, '') <> '', 0, srtd.wRolling * srtd.wFxRate * srtd.wFxRateChip) ELSE 0 END)		
					FROM #sOrgRollTranDtl AS srtd 
					INNER JOIN cteAllRollTran rt ON rt.wTranNo = srtd.wTranNo 
			),
			cteRollTranDtl AS (
				SELECT crtd.wAgentCodeIn, crtd.wDate, crtd.wCompNo, crtd.wCageCodeIn, crtd.wYearMth, crtd.wRollDateTime, 
					(ISNULL(crtd.wRollingAPlayHKD_WithoutInstant, 0) + ISNULL(IIF(sbpcl.wCageCodeIn IS NOT NULL,crtd.wRollingBPlayHKD_WithoutInstant / 2, 0), 0)) AS wRollingAmtHKD
				FROM cteRollTranDtlOrg crtd
				LEFT JOIN  #sBPlayCompList AS sbpcl ON sbpcl.wCageCodeIn = crtd.wCageCodeIn --B數（只計菲律賓+西港再除以2）
			)
			INSERT INTO #sGamblersRollTranDtl(wAgentCodeIn, wDate, wCompNo, wCageCodeIn, wYearMth, wRollDateTime, wRollingAmtHKD)	
				SELECT  wAgentCodeIn, wDate, wCompNo, wCageCodeIn, wYearMth, wRollDateTime, wRollingAmtHKD
				FROM cteRollTranDtl crtd
					ORDER BY crtd.wRollDateTime;

			--Log SysRemark
			UPDATE r
					SET r.wSysRemark = CONCAT(r.wSysRemark, N', #CG103B 最近A+B數的轉碼',FORMAT(sortd.wRollDateTime,'yyyy-MM-dd HH:mm'),FORMAT(sortd.wRollingAmtHKD/10000, 'C0'),'w')				
				FROM #sRtnList AS r
				OUTER APPLY(SELECT TOP 1 sortd.wRollDateTime,sortd.wRollingAmtHKD FROM #sGamblersRollTranDtl AS sortd WHERE sortd.wAgentCodeIn = r.wAgentCodeIn ORDER BY sortd.wRollDateTime desc) AS sortd
				WHERE r.wRuleGroup = 'GAMBLER' ;


			IF @pTestModel = 5
			BEGIN
				SELECT '##sGamblersRollTranDtl',* FROM #sGamblersRollTranDtl ORDER BY wRollDateTime desc;
			END

			--單場原始Data
			;WITH cteAllRollTran AS
			(
				SELECT CASE WHEN ert.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE ert.wShowType END AS wShowType, 
				wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode, wOutDateTime
				FROM dbo.eRollTran AS ert WITH (NOLOCK)
				LEFT JOIN #TelebetTranAPlayBEX_Cal ttapb
					ON wTelbSessionID = ttapb.AdmissionID
				UNION ALL
				SELECT wShowType, wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode, wOutDateTime FROM arch.vwRollTran AS vrt WITH (NOLOCK)
			), cteTranNoOneGame AS (
				SELECT ertd.wTranNo, ertd.wAgentCodeIn
					FROM Rollsmary.dbo.eRollTranDtl AS ertd
					INNER JOIN Rollsmary.dbo.eRollTran AS ert ON ertd.wTranNo = ert.wTranNo
					INNER JOIN  #sGamblersList AS sgl ON sgl.wAgentCodeIn = ertd.wAgentCodeIn
					INNER JOIN #sYearMthList AS syml ON ertd.wYear + ertd.wMonth = syml.wYearMth
					WHERE ert.wStatus = 'C'--已經離場的
					GROUP BY ertd.wTranNo, ertd.wAgentCodeIn
			)
			,cteRollingOneGame AS(SELECT srtd.wAgentCodeIn, srtd.wTranNo,MAX(srtd.wYear + srtd.wMonth) AS wYearMth,wOutDateTime = MAX(rt.wOutDateTime),
	    			wRollingAPlayHKD_WithoutInstant = SUM((CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN IIF(ISNULL(srtd.wSettleInstantTranNo, '') <> '', 0, srtd.wRolling * srtd.wFxRate * srtd.wFxRateChip) ELSE 0 END)),
						wRollingBPlayHKD_WithoutInstant =SUM((CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN IIF(ISNULL(srtd.wSettleInstantTranNo, '') <> '', 0, srtd.wRolling * srtd.wFxRate * srtd.wFxRateChip) ELSE 0 END))
				FROM Rollsmary.dbo.eRollTranDtl AS srtd 
				INNER JOIN cteTranNoOneGame ctog ON ctog.wAgentCodeIn = srtd.wAgentCodeIn AND ctog.wTranNo = srtd.wTranNo
				INNER JOIN cteAllRollTran rt ON rt.wTranNo = srtd.wTranNo 
				GROUP BY srtd.wAgentCodeIn, srtd.wTranNo
			)
			INSERT INTO #sRollTranOneGame(wAgentCodeIn, wTranNo, wYearMth, wOutDateTime, wRollingAmtHKD_OneGame)
				SELECT crog.wAgentCodeIn, crog.wTranNo, crog.wYearMth, crog.wOutDateTime, 
						wRollingAmtHKD_OneGame = (crog.wRollingAPlayHKD_WithoutInstant + crog.wRollingBPlayHKD_WithoutInstant)
					FROM cteRollingOneGame crog
					INNER JOIN  #sYearMthList AS syml ON syml.wYearMth = crog.wYearMth AND syml.wMthCount <= IIF(@sIsCalDateInLastDayOfMonth = 'Y', 1,2)
					WHERE (crog.wRollingAPlayHKD_WithoutInstant +  wRollingBPlayHKD_WithoutInstant) >= @sMinRollingOneGame;


		 --Log SysRemark
			;WITH cteRollTranOneGame AS (
				SELECT srtog.wAgentCodeIn, wSysRemark = STRING_AGG(CONCAT(FORMAT(srtog.wRollingAmtHKD_OneGame/10000, 'C0'),'w',' TranNo:',srtog.wTranNo,' ',FORMAT(wOutDateTime,'yyyy-MM-dd HH:mm')), '/')
					FROM #sRollTranOneGame AS srtog 
					GROUP BY srtog.wAgentCodeIn
			)	
			UPDATE r
					SET r.wSysRemark = CONCAT(r.wSysRemark,N', #CG103C 單場達200萬:',crog.wSysRemark)				
				FROM #sRtnList AS r
				 INNER JOIN cteRollTranOneGame crog ON r.wAgentCodeIn = crog.wAgentCodeIn
				WHERE r.wRuleGroup = 'GAMBLER' ;
		END
		--End 尊悅升級 Logic Init

		--尊悅升級 Logic G_Up_Step1 計算月轉碼升級
		BEGIN 
			;WITH cteRollingGroup AS (
				SELECT srtd.wAgentCodeIn, SUM(ISNULL(srtd.wRollingAmtHKD,0)) AS wRollingAmtHKD_Month_Up
					FROM #sGamblersRollTranDtl srtd
					INNER JOIN dbo.mAgent ma
					ON ma.wAgentCodeIn = srtd.wAgentCodeIn
					GROUP BY srtd.wAgentCodeIn, ma.wAccountType
			)
			--記錄轉碼
			INSERT INTO #sGamblersRollingAmtHKD_Month_Up(wAgentCodeIn,wRollingAmtHKD_Month)
				SELECT crg.wAgentCodeIn, crg.wRollingAmtHKD_Month_Up
				FROM cteRollingGroup crg;

		--更新wRollingAmtHKD_Month  月轉碼(沒有排除,用於計算升級)
		 UPDATE r
			 SET r.wRollingAmtHKD_Month = grl.wRollingAmtHKD_Month,
				r.wSysRemark =  CONCAT(r.wSysRemark, N', #CG104A 本+上2月轉碼',FORMAT(grl.wRollingAmtHKD_Month/10000, 'C0'),'w') 
			FROM #sRtnList r
				INNER JOIN #sGamblersRollingAmtHKD_Month_Up grl ON r.wAgentCodeIn = grl.wAgentCodeIn
			WHERE r.wRuleGroup = 'GAMBLER' 
			
			--SELECT '##sGamblersRollingAmtHKD_Month_Up',* FROM #sGamblersRollingAmtHKD_Month_Up AS sgrahmu ORDER BY sgrahmu.wRollingAmtHKD_Month desc

			--先算月轉碼的升級
			--用現在的AccountType來Check(如果是改變層級, 則設置wRuleGade_Org爲0)
				;WITH cteGamblersRollingInfo AS (
					SELECT sgrahmu.wAgentCodeIn, sgrahmu.wRollingAmtHKD_Month, srl.wAccountType_Org ,wRuleGade_Org = IIF(srl.wIsFmChangeRuleGroup = 'Y', 0, srl.wRuleGade_Org)
						FROM #sGamblersRollingAmtHKD_Month_Up AS sgrahmu
							INNER JOIN #sRtnList AS srl ON srl.wAgentCodeIn = sgrahmu.wAgentCodeIn --手動舊層級要跟上一次自動算的
  						  --INNER JOIN Rollsmary.dbo.mAgent AS ma ON ma.wAgentCodeIn = sgrahmu.wAgentCodeIn
						--LEFT JOIN #sRuleGadeList AS srgl  ON  srgl.RuleGroup = 'GAMBLER' AND srl.wAccountType = srgl.AccountType
				),
				cteRollingHasUp AS (
				SELECT gr.wAgentCodeIn, gr.wRollingAmtHKD_Month,
					wRollingUpAmt_Rule = (aatudr.RollingUpAmt10K  * @s10K), --升級需要的金額, 後面會Recursive
					wAccountType_Cal = aatudr.AccountType ,wRuleGade_Cal =  aatudr.RuleGade, gr.wAccountType_Org, gr.wRuleGade_Org,
	   				wRuleGradeRank = RANK () OVER ( PARTITION BY gr.wAgentCodeIn
															ORDER BY aatudr.RuleGade DESC)  
				FROM cteGamblersRollingInfo gr
				INNER JOIN SUNERP.dbo.AgentAccTypeUpDownRule aatudr ON aatudr.RuleGroup  = 'GAMBLER' AND aatudr.RuleCheckType = 'MONTH_ROLLING'  AND gr.wRollingAmtHKD_Month >= aatudr.RollingUpAmt10K * @s10K
				WHERE aatudr.RuleGade > gr.wRuleGade_Org --升級,  當月+向前2個月轉碼達1000萬~2億(G02~G06)
	
				)
			INSERT INTO #sGamblersAgentListByMonthUp(wAgentCodeIn, wAccountType_Cal, wRuleGade_Cal, wRollingUpAmt_Rule, wAccountType_Org, wRuleGade_Org, wUsedRollingStartDt,wUsedRollingEndDt, wRollingAmtHKD_Month)
				SELECT cruhu.wAgentCodeIn,  cruhu.wAccountType_Cal, cruhu.wRuleGade_Cal,  cruhu.wRollingUpAmt_Rule,cruhu.wAccountType_Org, cruhu.wRuleGade_Org, NULL,NULL, cruhu.wRollingAmtHKD_Month
					FROM cteRollingHasUp cruhu
					WHERE cruhu.wRuleGradeRank = 1;

			--Log SysRemark
			UPDATE r
				SET r.wSysRemark =  CONCAT(r.wSysRemark, N', #CG104B 月轉碼可升 ',up.wAccountType_Cal,FORMAT(up.wRollingAmtHKD_Month/10000, 'C0'),'w') 
				FROM #sRtnList AS r
				INNER JOIN #sGamblersAgentListByMonthUp up ON r.wAgentCodeIn = up.wAgentCodeIn
				WHERE r.wRuleGroup = 'GAMBLER'
			--SELECT '##sGamblersAgentListByMonthUp',* FROM #sGamblersAgentListByMonthUp;
			--SELECT TOP 10 '##sGamblersRollTranDtl',srtd.* FROM #sGamblersRollTranDtl AS srtd  INNER JOIN #sGamblersAgentListByMonthUp AS sgalbmu ON sgalbmu.wAgentCodeIn = srtd.wAgentCodeIn	

			;WITH cteRollTranDtl AS (
					SELECT
					wRank = RANK () OVER (PARTITION BY srtd.wAgentCodeIn ORDER BY srtd.wRollDateTime ) ,
					srtd.wAgentCodeIn,
					srtd.wYearMth,
					srtd.wRollDateTime,
					srtd.wDate,
					srtd.wRollingAmtHKD,
					sgalbmu.wRollingUpAmt_Rule
					FROM #sGamblersRollTranDtl AS srtd
					INNER JOIN  #sGamblersAgentListByMonthUp AS sgalbmu ON sgalbmu.wAgentCodeIn = srtd.wAgentCodeIn
			),cteLoop AS (
					SELECT crgbd.wRank,crgbd.wAgentCodeIn, crgbd.wYearMth, crgbd.wRollDateTime, crgbd.wDate, crgbd.wRollingAmtHKD,crgbd.wRollingUpAmt_Rule
							FROM cteRollTranDtl crgbd
							WHERE crgbd.wRank = 1
					UNION ALL
					SELECT crgbd.wRank,cl.wAgentCodeIn, cl.wYearMth, crgbd.wRollDateTime, cl.wDate, (cl.wRollingAmtHKD + crgbd.wRollingAmtHKD) AS wRollingAmtHKD,
							crgbd.wRollingUpAmt_Rule
							FROM cteLoop cl
							INNER JOIN cteRollTranDtl crgbd ON cl.wRank + 1 = crgbd.wRank AND crgbd.wAgentCodeIn = cl.wAgentCodeIn 
							WHERE cl.wRollingAmtHKD < cl.wRollingUpAmt_Rule

			)
			INSERT INTO #sGamblersAgentListByMonthUp_UsedRolling(wAgentCodeIn, wYearMth_Cal, wUsedRollingEndDt, wUsedRollingAmtHKD, wRollingUpAmt_Rule)
				SELECT cl.wAgentCodeIn,cl.wYearMth,cl.wRollDateTime,cl.wRollingAmtHKD,cl.wRollingUpAmt_Rule  FROM cteLoop  cl  
					WHERE cl.wRollingAmtHKD >= cl.wRollingUpAmt_Rule 
					OPTION(MAXRECURSION 30000);

			--SELECT '##sGamblersAgentListByMonthUp_UsedRolling',* FROM #sGamblersAgentListByMonthUp_UsedRolling;



			UPDATE sgalbmu
					SET sgalbmu.wYearMth_Cal = sgalbmuur.wYearMth_Cal,
						sgalbmu.wUsedRollingEndDt = sgalbmuur.wUsedRollingEndDt
				FROM #sGamblersAgentListByMonthUp AS sgalbmu
				INNER JOIN #sGamblersAgentListByMonthUp_UsedRolling AS sgalbmuur ON sgalbmuur.wAgentCodeIn = sgalbmu.wAgentCodeIn


			--Log SysRemark
			UPDATE r 
				SET r.wSysRemark =  CONCAT(r.wSysRemark, N', #CG104C 月轉UsedRollDt ',up.wAccountType_Cal,FORMAT(sgalbmuur.wUsedRollingAmtHKD/10000, 'C0'),'w ',FORMAT(sgalbmuur.wUsedRollingEndDt,'yyyy-MM-dd HH:mm' )) 
				FROM #sRtnList AS r
				INNER JOIN #sGamblersAgentListByMonthUp up ON r.wAgentCodeIn = up.wAgentCodeIn
				INNER JOIN #sGamblersAgentListByMonthUp_UsedRolling AS sgalbmuur ON sgalbmuur.wAgentCodeIn = up.wAgentCodeIn 
				WHERE r.wRuleGroup = 'GAMBLER'

		END
		--END 尊悅升級 Logic G_Up_Step1 計算月轉碼升級

		--尊悅升級 Logic G_Up_Step2 單場的升級
		BEGIN	
			;WITH cteRollTranOneGameInfo AS (
				SELECT srtog.wAgentCodeIn, srtog.wTranNo, srtog.wYearMth, srtog.wOutDateTime, srtog.wRollingAmtHKD_OneGame,
					srl.wAccountType_Org , wRuleGade_Org = IIF(srl.wIsFmChangeRuleGroup = 'Y', 0, srl.wRuleGade_Org)
					FROM #sRollTranOneGame AS srtog
						INNER JOIN #sRtnList AS srl ON srl.wAgentCodeIn = srtog.wAgentCodeIn --手動舊層級要跟上一次自動算的
					--INNER JOIN  Rollsmary.dbo.mAgent AS ma ON ma.wAgentCodeIn = srtog.wAgentCodeIn
					--LEFT JOIN #sRuleGadeList AS srgl  ON  srgl.RuleGroup = 'GAMBLER' AND ma.wAccountType = srgl.AccountType
			)
			,cteRollTranOneGameUp AS (
				SELECT ri.wAgentCodeIn, ri.wTranNo, ri.wYearMth, ri.wOutDateTime, ri.wRollingAmtHKD_OneGame, wAccountType_Cal = aatudr.AccountType ,wRuleGade_Cal =  aatudr.RuleGade,
					ri.wAccountType_Org, ri.wRuleGade_Org,wRollingUpAmt_Rule = aatudr.RollingUpAmt10K * @s10K,
					wRuleGradeRank = RANK () OVER ( PARTITION BY ri.wAgentCodeIn
															ORDER BY aatudr.RuleGade DESC,ri.wYearMth, ri.wOutDateTime)  
					FROM cteRollTranOneGameInfo AS ri
					INNER JOIN SUNERP.dbo.AgentAccTypeUpDownRule aatudr ON aatudr.RuleGroup  = 'GAMBLER' AND aatudr.RuleCheckType = 'ONE_GAME_ROLLING'  AND ri.wRollingAmtHKD_OneGame >= aatudr.RollingUpAmt10K * @s10K
					WHERE  aatudr.RuleGade > ri.wRuleGade_Org  
			)
			INSERT INTO #sGamblersAgentListByOneGameUp(wAgentCodeIn, wTranNo, wYearMth_Cal, wOutDateTime, wRollingAmtHKD_OneGame, wAccountType_Cal, wRuleGade_Cal,wRollingUpAmt_Rule, wAccountType_Org, wRuleGade_Org, wUsedRollingEndDt)
				SELECT wAgentCodeIn, wTranNo, wYearMth, wOutDateTime, wRollingAmtHKD_OneGame, wAccountType_Cal, wRuleGade_Cal,wRollingUpAmt_Rule, wAccountType_Org, wRuleGade_Org, wOutDateTime
					FROM cteRollTranOneGameUp crogu 
					WHERE crogu.wRuleGradeRank = 1;
		
			--Log SysRemark
			UPDATE r
				SET r.wSysRemark =  CONCAT(r.wSysRemark, N', #CG104D 單場可升 ',up.wAccountType_Cal ,' ',up.wYearMth_Cal ,FORMAT(up.wRollingAmtHKD_OneGame/10000, 'C0'),'w') 
				FROM #sRtnList AS r
				INNER JOIN #sGamblersAgentListByOneGameUp up ON r.wAgentCodeIn = up.wAgentCodeIn
				WHERE r.wRuleGroup = 'GAMBLER'

		END
		--END 尊悅升級 Logic  G_Up_Step2 單場的升級
	
		--SELECT '##sRollTranOneGame',* FROM #sRollTranOneGame AS srtog 
		IF @pTestModel = 5
		BEGIN
			SELECT '##sGamblersAgentListByMonthUp',* FROM #sGamblersAgentListByMonthUp AS sgalbmuur
			SELECT '#sGamblersAgentListByOneGameUp',* FROM #sGamblersAgentListByOneGameUp
		END

		/* 尊悅升級 Logic  G_Up_Step3 對比 */
		BEGIN
			;WITH cteAgentListUp AS (
				SELECT mup.wAgentCodeIn, mup.wAccountType_Cal, mup.wYearMth_Cal, mup.wRuleGade_Cal, mup.wRollingUpAmt_Rule, mup.wAccountType_Org, mup.wRuleGade_Org, 
						mup.wUsedRollingStartDt, mup.wUsedRollingEndDt, mup.wRollingAmtHKD_Month, wTranNo = NULL, wOutDateTime = NULL, wRollingAmtHKD_OneGame = NULL,
						wRuleCheckType = 'MONTH_ROLLING'
					FROM #sGamblersAgentListByMonthUp AS mup
				UNION ALL
				SELECT oup.wAgentCodeIn, oup.wAccountType_Cal, oup.wYearMth_Cal, oup.wRuleGade_Cal, oup.wRollingUpAmt_Rule, oup.wAccountType_Org, oup.wRuleGade_Org, 
					oup.wUsedRollingStartDt, oup.wUsedRollingEndDt, wRollingAmtHKD_Month = NULL, oup.wTranNo, oup.wOutDateTime, oup.wRollingAmtHKD_OneGame,
						wRuleCheckType = 'ONE_GAME_ROLLING'
					FROM #sGamblersAgentListByOneGameUp AS oup
			),
			cteAgentListUpRank AS (
				SELECT cup.wAgentCodeIn, cup.wAccountType_Cal, cup.wYearMth_Cal, cup.wRuleGade_Cal, cup.wRollingUpAmt_Rule, cup.wAccountType_Org, cup.wRuleGade_Org, 
						cup.wUsedRollingStartDt, cup.wUsedRollingEndDt, cup.wRollingAmtHKD_Month, cup.wTranNo, cup.wOutDateTime, cup.wRollingAmtHKD_OneGame,
						cup.wRuleCheckType,
						wRuleGradeRank = RANK () OVER ( PARTITION BY cup.wAgentCodeIn
																ORDER BY cup.wRuleGade_Cal DESC,cup.wRuleCheckType, cup.wYearMth_Cal) 
					FROM cteAgentListUp cup
			)
			INSERT INTO #sGamblersAgentListUp(wAgentCodeIn, wRuleCheckType_Cal, wYearMth_Cal, wAccountType_Cal, wRuleGade_Cal, wRollingUpAmt_Rule, wAccountType_Org, wRuleGade_Org, 
					wUsedRollingStartDt, wUsedRollingEndDt, wRollingAmtHKD_Month, wTranNo, wOutDateTime, wRollingAmtHKD_OneGame)
				SELECT u.wAgentCodeIn, u.wRuleCheckType, u.wYearMth_Cal,u.wAccountType_Cal, u.wRuleGade_Cal, u.wRollingUpAmt_Rule, u.wAccountType_Org, u.wRuleGade_Org, 
						u.wUsedRollingStartDt, u.wUsedRollingEndDt, u.wRollingAmtHKD_Month, u.wTranNo, u.wOutDateTime, u.wRollingAmtHKD_OneGame
					FROM cteAgentListUpRank u
					WHERE u.wRuleGradeRank = 1


			--Log SysRemark
			UPDATE r
				SET r.wSysRemark =  CONCAT(r.wSysRemark, N', #CG104E 升級List ',IIF(up.wAgentCodeIn IS NULL,N'--不可升級--',N'升爲' + CONCAT(up.wAccountType_Cal ,' ',up.wRuleCheckType_Cal))) 
				FROM #sRtnList AS r
				LEFT JOIN #sGamblersAgentListUp up ON r.wAgentCodeIn = up.wAgentCodeIn
				WHERE r.wRuleGroup = 'GAMBLER'

		END	
		/*END 尊悅升級 Logic  G_Up_Step3 對比*/ 

		--處理升級Result:  在#sGamblersAgentListUp的都是要升級的 
		UPDATE srl
			 SET srl.wHasUpdate = 'Y',		
				 srl.wRsIsUp = IIF(srl.wIsFmChangeRuleGroup = 'Y' OR srl.wIsFmFirstCal = 'Y','N','Y'),--結果是否升級
				 srl.wRsIsUpdUsedRollingDt = 'Y',
				 srl.wAccountType_Cal = sgalu.wAccountType_Cal,
				 srl.wRuleCheckType_Cal = sgalu.wRuleCheckType_Cal,
				 srl.wYearMth_Cal = sgalu.wYearMth_Cal,
				 srl.wRuleGade_Cal = sgalu.wRuleGade_Cal,
				 srl.wRollingUpAmt_Month_Rule = IIF(sgalu.wRuleCheckType_Cal = 'MONTH_ROLLING', sgalu.wRollingUpAmt_Rule, 0),
				 srl.wRollingUpAmt_OneGame_Rule = IIF(sgalu.wRuleCheckType_Cal = 'ONE_GAME_ROLLING', sgalu.wRollingUpAmt_Rule, 0),
				 srl.wOneGameRolling_RollTranNo = sgalu.wTranNo,
				 srl.wLevelDate_Cal =  dbo.fnGetAcctLevelMemberDateTime(NULL, sgalu.wYearMth_Cal, aatur.LevelDateAddMonth, DEFAULT),
				 srl.wUsedRollingStartDt = NULL,--升級時,不用排除
				 srl.wUsedRollingEndDt = sgalu.wUsedRollingEndDt,
				 srl.wSysRemark = CONCAT(srl.wSysRemark, N',#CG104F 升級HasUpdate=Y LevelDate ', FORMAT(dbo.fnGetAcctLevelMemberDateTime(NULL, sgalu.wYearMth_Cal, aatur.LevelDateAddMonth, DEFAULT),'yyyy-MM-dd'))
				 --wMemberDate_Cal要根據CheckIn來計算
			FROM #sRtnList AS srl
			INNER JOIN  #sGamblersList AS sgl ON sgl.wAgentCodeIn = srl.wAgentCodeIn
			INNER JOIN #sGamblersAgentListUp AS sgalu ON sgalu.wAgentCodeIn = srl.wAgentCodeIn
			 INNER JOIN  SUNERP.dbo.AgentAccTypeUpDownRule aatur ON aatur.RuleGade = sgalu.wRuleGade_Cal AND aatur.RuleCheckType = sgalu.wRuleCheckType_Cal
			WHERE srl.wRuleGroup = 'GAMBLER'

		IF @pTestModel = 5
		BEGIN
			SELECT '##sGamblersAgentListUp',* FROM #sGamblersAgentListUp
		END


		--Log SysRemark
		UPDATE r
			SET r.wSysRemark =  CONCAT(r.wSysRemark,N' ***玩家平級Logic***>> ') 
			FROM #sRtnList AS r
			WHERE r.wRuleGroup = 'GAMBLER'


		--DELETE #sGamblersAgentListUp;

		/*平級或降級的 G_Keep_Step1 &  G_Keep_Step2 月轉碼/單場 */
		BEGIN
			;WITH cteAgentAccTypeRollingStartDt AS (
				SELECT aat.AgentCodeIn,aat.UsedRollingStartDt,aat.UsedRollingEndDt
					FROM SUNERP.dbo.AgentAccType AS aat 
					INNER JOIN  #sGamblersList AS sgl ON sgl.wAgentCodeIn = aat.AgentCodeIn
					LEFT JOIN #sGamblersAgentListUp AS sgalu ON sgalu.wAgentCodeIn = aat.AgentCodeIn
					WHERE sgalu.wAgentCodeIn IS NULL AND
						 ISNULL(sgl.wIsFmFirstCal,'') <> 'Y' AND ISNULL(sgl.wIsFmChangeRuleGroup,'') <> 'Y'-- AND 
						--(ISNULL(@pIsFmManualRecal,'') = 'Y' OR sgl.wIsFmExpired = 'Y')					
			)
			INSERT INTO #sGamblersAgentKeepRollingStartDt(wAgentCodeIn, wUsedRollingStartDt)
				SELECT r.AgentCodeIn,
						IIF(ISNULL(@pIsFmManualRecal,'') = 'Y',r.UsedRollingStartDt, r.UsedRollingEndDt)
					FROM cteAgentAccTypeRollingStartDt r;
			
			--Log SysRemark
			UPDATE r
				SET r.wSysRemark =  CONCAT(r.wSysRemark, N'#CG105A 平級RollStartDt ', FORMAT(sgr.wUsedRollingStartDt,'yyyy-MM-dd HH:mm'))
				FROM #sRtnList AS r
				INNER JOIN #sGamblersAgentKeepRollingStartDt sgr ON r.wAgentCodeIn = sgr.wAgentCodeIn
				WHERE r.wRuleGroup = 'GAMBLER' 

		END
		/***End 平級或降級的 G_Keep_Step1  &  G_Keep_Step2  月轉碼/單場***/
		IF @pTestModel = 5
		BEGIN
			SELECT  '##sGamblersAgentKeepRollingStartDt' AS '##sGamblersAgentKeepRollingStartDt', * FROM #sGamblersAgentKeepRollingStartDt;
		END
		/*平級或降級的 G_Keep_Step1  月轉碼 */
		BEGIN
			;WITH cteRollingGroup AS (
				SELECT srtd.wAgentCodeIn, SUM(ISNULL(srtd.wRollingAmtHKD,0)) AS wRollingAmtHKD_Month_Keep, 
					    wIsNeedCalKeep =  IIF((ISNULL(@pIsFmManualRecal,'') = 'Y' OR MAX(ISNULL(sgl.wIsFmExpired,'')) = 'Y' ) , 'Y','N')
					FROM #sGamblersRollTranDtl srtd
					INNER JOIN dbo.mAgent ma
					ON ma.wAgentCodeIn = srtd.wAgentCodeIn
					INNER JOIN #sGamblersList AS sgl ON sgl.wAgentCodeIn = srtd.wAgentCodeIn	
					LEFT JOIN  #sGamblersAgentListUp AS sgalu ON sgalu.wAgentCodeIn = srtd.wAgentCodeIn
					LEFT JOIN #sGamblersAgentKeepRollingStartDt AS sgakrsd ON sgakrsd.wAgentCodeIn = srtd.wAgentCodeIn
					WHERE sgalu.wAgentCodeIn IS NULL AND  --已經升級的不用算	
					  ---因爲要算保持升級需要的轉碼數, 所以先不限 是否過期或要重新計算
						--(ISNULL(@pIsFmManualRecal,'') = 'Y' OR sgl.wIsFmExpired = 'Y' ) AND --平級時, 來自重新計算,或已經過期的(更改身份時, 已經當原本的層級爲N01,所以不會有平級的情況)
							(sgakrsd.wUsedRollingStartDt IS NULL OR srtd.wRollDateTime > sgakrsd.wUsedRollingStartDt) --排除上次升級的轉碼
					GROUP BY srtd.wAgentCodeIn, ma.wAccountType
			)
			--記錄轉碼
			INSERT INTO #sGamblersRollingAmtHKD_Month_Keep(wAgentCodeIn,wRollingAmtHKD_Month,wIsNeedCalKeep)
				SELECT crg.wAgentCodeIn, crg.wRollingAmtHKD_Month_Keep, wIsNeedCalKeep
				FROM cteRollingGroup crg;

				
			--更新wRollingAmtHKD_Month_ExcludeUsed  月轉碼(排除,用於計算保持)
			 UPDATE r
				 SET r.wRollingAmtHKD_Month_ExcludeUsed = grl.wRollingAmtHKD_Month,
					r.wSysRemark =  CONCAT(r.wSysRemark, N', #CG105B 排除的月轉碼', FORMAT(grl.wRollingAmtHKD_Month/10000,'C0'),'w',N' 是否需計算平級=', wIsNeedCalKeep)
				FROM #sRtnList r
					INNER JOIN #sGamblersRollingAmtHKD_Month_Keep AS grl ON r.wAgentCodeIn = grl.wAgentCodeIn
				WHERE r.wRuleGroup = 'GAMBLER' 


			--先算月轉碼的平級
			--用現在的AccountType來Check
				;WITH cteGamblersRollingInfo AS (
				SELECT sgrahmu.wAgentCodeIn, sgrahmu.wRollingAmtHKD_Month, srl.wAccountType_Org, srl.wRuleGade_Org 
					FROM #sGamblersRollingAmtHKD_Month_Keep AS sgrahmu
					INNER JOIN #sRtnList AS srl ON srl.wAgentCodeIn = sgrahmu.wAgentCodeIn --手動舊層級要跟上一次自動算的
					--INNER JOIN Rollsmary.dbo.mAgent AS ma ON ma.wAgentCodeIn = sgrahmu.wAgentCodeIn
					--LEFT JOIN #sRuleGadeList AS srgl  ON  srgl.RuleGroup = 'GAMBLER' AND ma.wAccountType = srgl.AccountType
					WHERE sgrahmu.wIsNeedCalKeep = 'Y'
				),
				cteRollingHasKeep AS (
				SELECT gr.wAgentCodeIn, gr.wRollingAmtHKD_Month,
					wRollingUpAmt_Rule = (aatudr.RollingUpAmt10K  * @s10K), --升級需要的金額, 後面會Recursive
					wAccountType_Cal = aatudr.AccountType ,wRuleGade_Cal =  aatudr.RuleGade, gr.wAccountType_Org, gr.wRuleGade_Org,
	   				wRuleGradeRank = RANK () OVER ( PARTITION BY gr.wAgentCodeIn
															ORDER BY aatudr.RuleGade DESC)  
				FROM cteGamblersRollingInfo gr
				INNER JOIN SUNERP.dbo.AgentAccTypeUpDownRule aatudr ON aatudr.RuleGroup  = 'GAMBLER' AND aatudr.RuleCheckType = 'MONTH_ROLLING'  AND gr.wRollingAmtHKD_Month >= aatudr.RollingUpAmt10K * @s10K
				--WHERE aatudr.RuleGade > gr.wRuleGade_Org--升級,  當月+向前2個月轉碼達1000萬~2億(G02~G06)
	
				)
			INSERT INTO #sGamblersAgentListByMonthKeep(wAgentCodeIn, wAccountType_Cal, wRuleGade_Cal, wRollingUpAmt_Rule, wAccountType_Org, wRuleGade_Org, wUsedRollingStartDt,wUsedRollingEndDt, wRollingAmtHKD_Month)
				SELECT cruhu.wAgentCodeIn,  cruhu.wAccountType_Cal, cruhu.wRuleGade_Cal,  cruhu.wRollingUpAmt_Rule,cruhu.wAccountType_Org, cruhu.wRuleGade_Org, NULL,NULL, cruhu.wRollingAmtHKD_Month
					FROM cteRollingHasKeep cruhu
					WHERE cruhu.wRuleGradeRank = 1;

			--Log SysRemark
			UPDATE r
				SET r.wSysRemark =  CONCAT(r.wSysRemark, N', #CG105C 月轉碼可平級 ',sgr.wAccountType_Cal,' wRuleGade_Cal=',sgr.wRuleGade_Cal, ' ',
									FORMAT(sgr.wRollingAmtHKD_Month/10000,'C0'),'w',
									FORMAT(sgr.wUsedRollingStartDt, 'yyyy-MM-dd HH:mm'),
									FORMAT(sgr.wUsedRollingEndDt, 'yyyy-MM-dd HH:mm'))
				FROM #sRtnList AS r
				INNER JOIN #sGamblersAgentListByMonthKeep sgr ON r.wAgentCodeIn = sgr.wAgentCodeIn
				WHERE r.wRuleGroup = 'GAMBLER' 


			;WITH cteRollTranDtl AS (
					SELECT
					wRank = RANK () OVER (PARTITION BY srtd.wAgentCodeIn ORDER BY srtd.wRollDateTime ) ,
					srtd.wAgentCodeIn,
					srtd.wYearMth,
					srtd.wRollDateTime,
					srtd.wDate,
					srtd.wRollingAmtHKD,
					sgalbmu.wRollingUpAmt_Rule
					FROM #sGamblersRollTranDtl AS srtd
					INNER JOIN #sGamblersAgentListByMonthKeep AS sgalbmu ON sgalbmu.wAgentCodeIn = srtd.wAgentCodeIn
			),cteLoop AS (
					SELECT crgbd.wRank,crgbd.wAgentCodeIn, crgbd.wYearMth, crgbd.wRollDateTime, crgbd.wDate, crgbd.wRollingAmtHKD,crgbd.wRollingUpAmt_Rule
							FROM cteRollTranDtl crgbd
							WHERE crgbd.wRank = 1
					UNION ALL
					SELECT crgbd.wRank,cl.wAgentCodeIn, cl.wYearMth, crgbd.wRollDateTime, cl.wDate, (cl.wRollingAmtHKD + crgbd.wRollingAmtHKD) AS wRollingAmtHKD,
							crgbd.wRollingUpAmt_Rule
							FROM cteLoop cl
							INNER JOIN cteRollTranDtl crgbd ON cl.wRank + 1 = crgbd.wRank AND crgbd.wAgentCodeIn = cl.wAgentCodeIn 
							WHERE cl.wRollingAmtHKD < cl.wRollingUpAmt_Rule

			)
			INSERT INTO #sGamblersAgentListByMonthKeep_UsedRolling(wAgentCodeIn, wYearMth_Cal, wUsedRollingEndDt, wUsedRollingAmtHKD, wRollingUpAmt_Rule)
				SELECT cl.wAgentCodeIn,cl.wYearMth,cl.wRollDateTime,cl.wRollingAmtHKD,cl.wRollingUpAmt_Rule  FROM cteLoop  cl  
					WHERE cl.wRollingAmtHKD >= cl.wRollingUpAmt_Rule 
					OPTION(MAXRECURSION 30000);

			--Log SysRemark
			UPDATE r
				SET r.wSysRemark =  CONCAT(r.wSysRemark, N', #CG105C 月轉碼可平級 ',
									FORMAT(sgr.wUsedRollingAmtHKD/10000,'C0'),'w',
									' UsedRollingEndDt',FORMAT(sgr.wUsedRollingEndDt, 'yyyy-MM-dd HH:mm'))
				FROM #sRtnList AS r
				INNER JOIN #sGamblersAgentListByMonthKeep_UsedRolling sgr ON r.wAgentCodeIn = sgr.wAgentCodeIn
				WHERE r.wRuleGroup = 'GAMBLER' ;

			IF @pTestModel = 5
			BEGIN
				SELECT '##sGamblersRollingAmtHKD_Month_Keep' AS '#sGamblersRollingAmtHKD_Month_Keep' ,* FROM #sGamblersRollingAmtHKD_Month_Keep;					

		    END
			UPDATE sgalbmu
					SET sgalbmu.wYearMth_Cal = sgalbmuur.wYearMth_Cal,
						sgalbmu.wUsedRollingEndDt = sgalbmuur.wUsedRollingEndDt
				FROM #sGamblersAgentListByMonthKeep AS sgalbmu
				INNER JOIN #sGamblersAgentListByMonthKeep_UsedRolling AS sgalbmuur ON sgalbmuur.wAgentCodeIn = sgalbmu.wAgentCodeIn


		END
		/*End 平級或降級的 G_Keep_Step1  月轉碼 */

		/*平級或降級的 G_Keep_Step2  單場 */
		BEGIN
			;WITH cteRollTranOneGameInfo AS (
				SELECT srtog.wAgentCodeIn, srtog.wTranNo, srtog.wYearMth, srtog.wOutDateTime, srtog.wRollingAmtHKD_OneGame,
					srl.wAccountType_Org, srl.wRuleGade_Org 
					FROM #sRollTranOneGame AS srtog
						INNER JOIN #sRtnList AS srl ON srl.wAgentCodeIn = srtog.wAgentCodeIn --手動舊層級要跟上一次自動算的
						--INNER JOIN  Rollsmary.dbo.mAgent AS ma ON ma.wAgentCodeIn = srtog.wAgentCodeIn
						INNER JOIN #sGamblersList AS sgl ON sgl.wAgentCodeIn = srtog.wAgentCodeIn	
						LEFT JOIN  #sGamblersAgentListUp AS sgalu ON sgalu.wAgentCodeIn = srtog.wAgentCodeIn
						LEFT JOIN #sGamblersAgentKeepRollingStartDt AS sgakrsd ON sgakrsd.wAgentCodeIn = srtog.wAgentCodeIn
						--LEFT JOIN #sRuleGadeList AS srgl  ON  srgl.RuleGroup = 'GAMBLER' AND ma.wAccountType = srgl.AccountType
					WHERE sgalu.wAgentCodeIn IS NULL AND  --已經升級的不用算	
						(ISNULL(@pIsFmManualRecal,'') = 'Y' OR sgl.wIsFmExpired = 'Y' OR ISNULL(@pUpdDataAction, '') = '') AND --平級時, 來自重新計算,或已經過期的(更改身份時, 已經當原本的層級爲N01,所以不會有平級的情況)
							(sgakrsd.wUsedRollingStartDt IS NULL OR srtog.wOutDateTime > sgakrsd.wUsedRollingStartDt) --排除上次升級的轉碼

			)
			,cteRollTranOneGameKeep AS (
				SELECT ri.wAgentCodeIn, ri.wTranNo, ri.wYearMth, ri.wOutDateTime, ri.wRollingAmtHKD_OneGame, wAccountType_Cal = aatudr.AccountType ,wRuleGade_Cal =  aatudr.RuleGade,
					ri.wAccountType_Org, ri.wRuleGade_Org,wRollingUpAmt_Rule = aatudr.RollingUpAmt10K * @s10K,
					wRuleGradeRank = RANK () OVER ( PARTITION BY ri.wAgentCodeIn
															ORDER BY aatudr.RuleGade DESC,ri.wYearMth, ri.wOutDateTime)  
					FROM cteRollTranOneGameInfo AS ri
					INNER JOIN SUNERP.dbo.AgentAccTypeUpDownRule aatudr ON aatudr.RuleGroup  = 'GAMBLER' AND aatudr.RuleCheckType = 'ONE_GAME_ROLLING'  AND ri.wRollingAmtHKD_OneGame >= aatudr.RollingUpAmt10K * @s10K
					--WHERE  aatudr.RuleGade > ri.wRuleGade_Org  平級或降級
			)
			INSERT INTO #sGamblersAgentListByOneGameKeep(wAgentCodeIn, wTranNo, wYearMth_Cal, wOutDateTime, wRollingAmtHKD_OneGame, wAccountType_Cal, wRuleGade_Cal,wRollingUpAmt_Rule, wAccountType_Org, wRuleGade_Org)
				SELECT wAgentCodeIn, wTranNo, wYearMth, wOutDateTime, wRollingAmtHKD_OneGame, wAccountType_Cal, wRuleGade_Cal,wRollingUpAmt_Rule, wAccountType_Org, wRuleGade_Org
					FROM cteRollTranOneGameKeep crogu 
					WHERE crogu.wRuleGradeRank = 1;


			--Log SysRemark
			UPDATE r
				SET r.wSysRemark =  CONCAT(r.wSysRemark, N', #CG105C 單場可平級 ',
									 sgr.wAccountType_Cal,
									' ' ,FORMAT(sgr.wRollingAmtHKD_OneGame/10000,'C0'),'w',
									' TranNo:', sgr.wTranNo,
									' OutDateTime',FORMAT(sgr.wOutDateTime, 'yyyy-MM-dd HH:mm'))
				FROM #sRtnList AS r
				INNER JOIN #sGamblersAgentListByOneGameKeep sgr ON r.wAgentCodeIn = sgr.wAgentCodeIn
				WHERE r.wRuleGroup = 'GAMBLER' ;

		END
		/*End 平級或降級的 G_Keep_Step2  單場 */

		/* 尊悅升級 Logic  G_Keep_Step3 對比 */
		BEGIN
			;WITH cteAgentListKeep AS (
				SELECT mup.wAgentCodeIn, mup.wAccountType_Cal, mup.wYearMth_Cal, mup.wRuleGade_Cal, mup.wRollingUpAmt_Rule, mup.wAccountType_Org, mup.wRuleGade_Org, 
						mup.wUsedRollingStartDt, mup.wUsedRollingEndDt, mup.wRollingAmtHKD_Month, wTranNo = NULL, wOutDateTime = NULL, wRollingAmtHKD_OneGame = NULL,
						wRuleCheckType = 'MONTH_ROLLING'
					FROM #sGamblersAgentListByMonthKeep AS mup
				UNION ALL
				SELECT oup.wAgentCodeIn, oup.wAccountType_Cal, oup.wYearMth_Cal, oup.wRuleGade_Cal, oup.wRollingUpAmt_Rule, oup.wAccountType_Org, oup.wRuleGade_Org, 
					wUsedRollingStartDt = NULL,wUsedRollingEndDt = NULL,wRollingAmtHKD_Month = NULL, oup.wTranNo, oup.wOutDateTime, oup.wRollingAmtHKD_OneGame,
						wRuleCheckType = 'ONE_GAME_ROLLING'
					FROM #sGamblersAgentListByOneGameKeep AS oup
			),
			cteAgentListKeepRank AS (
				SELECT cup.wAgentCodeIn, cup.wAccountType_Cal, cup.wYearMth_Cal, cup.wRuleGade_Cal, cup.wRollingUpAmt_Rule, cup.wAccountType_Org, cup.wRuleGade_Org, 
						cup.wUsedRollingStartDt, cup.wUsedRollingEndDt, cup.wRollingAmtHKD_Month, cup.wTranNo, cup.wOutDateTime, cup.wRollingAmtHKD_OneGame,
						cup.wRuleCheckType,
						wRuleGradeRank = RANK () OVER ( PARTITION BY cup.wAgentCodeIn
																ORDER BY cup.wRuleGade_Cal DESC,cup.wRuleCheckType, cup.wYearMth_Cal) 
					FROM cteAgentListKeep cup
			)
			INSERT INTO #sGamblersAgentListKeep(wAgentCodeIn, wRuleCheckType_Cal, wYearMth_Cal, wAccountType_Cal, wRuleGade_Cal, wRollingUpAmt_Rule, wAccountType_Org, wRuleGade_Org, 
					wUsedRollingStartDt, wUsedRollingEndDt, wRollingAmtHKD_Month, wTranNo, wOutDateTime, wRollingAmtHKD_OneGame)
				SELECT u.wAgentCodeIn, u.wRuleCheckType, u.wYearMth_Cal,u.wAccountType_Cal, u.wRuleGade_Cal, u.wRollingUpAmt_Rule, u.wAccountType_Org, u.wRuleGade_Org, 
						u.wUsedRollingStartDt, u.wUsedRollingEndDt, u.wRollingAmtHKD_Month, u.wTranNo, u.wOutDateTime, u.wRollingAmtHKD_OneGame
					FROM cteAgentListKeepRank u
					WHERE u.wRuleGradeRank = 1

			--Log SysRemark
			UPDATE r
				SET r.wSysRemark =  CONCAT(r.wSysRemark, N', #CG105D 玩家平級爲 ',
									 sgr.wAccountType_Cal,
									' ' ,sgr.wRuleCheckType_Cal,
									' ', sgr.wYearMth_Cal)
				FROM #sRtnList AS r
				INNER JOIN #sGamblersAgentListKeep sgr ON r.wAgentCodeIn = sgr.wAgentCodeIn
				WHERE r.wRuleGroup = 'GAMBLER' ;


		END	
		/*END 尊悅升級 Logic  G_Keep_Step3 對比*/
		IF @pTestModel = 5
		BEGIN
			SELECT '##sGamblersAgentListKeep' AS '##sGamblersAgentListKeep',* FROM #sGamblersAgentListKeep
			SELECT '##sGamblersList',* FROM #sGamblersList;
		END


		IF @pTestModel = 5
		BEGIN
			SELECT '##sAgentCheckInList',* FROM #sAgentCheckInList
		END
	

		IF @pTestModel = 5
		BEGIN
			SELECT N'##sRtnList  After 升級',* FROM #sRtnList
		END


		--處理維持身份, 在#sGamblersAgentListKeep都是要維持身份的 #G_K_5002#
		;WITH cteGamblersAgentListKeep AS (
			SELECT sgalu.*, wLevelDate_Cal =  dbo.fnGetAcctLevelMemberDateTime(NULL, sgalu.wYearMth_Cal, aatur.LevelDateAddMonth, DEFAULT)
				FROM #sGamblersAgentListKeep AS sgalu 
				 INNER JOIN  SUNERP.dbo.AgentAccTypeUpDownRule aatur ON aatur.RuleGade = sgalu.wRuleGade_Cal AND aatur.RuleCheckType = sgalu.wRuleCheckType_Cal
		)
		UPDATE srl
			 SET srl.wHasUpdate = 'Y',		
				 srl.wRsIsUp = 'N',
				 srl.wRsIsDown = IIF(srl.wRuleGade_Org > sgalu.wRuleGade_Cal,'Y','N'),--結果是否降級
				 srl.wRsIsExtendLevelDt =  IIF(srl.wRuleGade_Org = sgalu.wRuleGade_Cal AND sgalu.wLevelDate_Cal > srl.wLevelDate_Org, 'Y','N'),
				 srl.wRsIsUpdUsedRollingDt = 'Y',
				 srl.wAccountType_Cal = sgalu.wAccountType_Cal,
				 srl.wRuleCheckType_Cal = sgalu.wRuleCheckType_Cal,
				 srl.wYearMth_Cal = sgalu.wYearMth_Cal,
				 srl.wRuleGade_Cal = sgalu.wRuleGade_Cal,
				 srl.wRollingUpAmt_Month_Rule = IIF(sgalu.wRuleCheckType_Cal = 'MONTH_ROLLING', sgalu.wRollingUpAmt_Rule, 0),
				 srl.wRollingUpAmt_OneGame_Rule = IIF(sgalu.wRuleCheckType_Cal = 'ONE_GAME_ROLLING', sgalu.wRollingUpAmt_Rule, 0),
				 srl.wOneGameRolling_RollTranNo = sgalu.wTranNo,
				 srl.wLevelDate_Cal =  sgalu.wLevelDate_Cal,
				 srl.wUsedRollingStartDt = rsdt.wUsedRollingStartDt,--升級時,不用排除
				 srl.wUsedRollingEndDt = sgalu.wUsedRollingEndDt,
				 srl.wSysRemark = CONCAT(srl.wSysRemark, '#G_K_5002#')
				 --wMemberDate_Cal要根據CheckIn來計算
			FROM #sRtnList AS srl
			INNER JOIN  #sGamblersList AS sgl ON sgl.wAgentCodeIn = srl.wAgentCodeIn
			INNER JOIN cteGamblersAgentListKeep AS sgalu ON sgalu.wAgentCodeIn = srl.wAgentCodeIn
			LEFT JOIN  #sGamblersAgentKeepRollingStartDt AS  rsdt ON rsdt.wAgentCodeIn =  sgalu.wAgentCodeIn --取得轉碼開始時間
			WHERE srl.wRuleGroup = 'GAMBLER'

		PRINT CONCAT('@pIsFmManualRecal=',@pIsFmManualRecal,',wIsFmChangeRuleGroup=');
		IF @pTestModel = 5
		BEGIN
						SELECT '#G_C_5003#',srl.wAgentCodeIn, 
					wYearMth_Cal = chkIn.wYearMth,
					wAccountType_Cal = IIF(chkIn.wAgentCodeIn IS NOT NULL, aatudr.AccountType, 'N01'),
					wRuleGade_Cal = IIF(chkIn.wAgentCodeIn IS NOT NULL,aatudr.RuleGade, 0),
					wMemberDate_Cal = IIF(chkIn.wAgentCodeIn IS NOT NULL,  dbo.fnGetAcctLevelMemberDateTime(NULL, chkIn.wYearMth, aatudr.LevelDateAddMonth, DEFAULT), @sLongTermDateTime),
					wLevelDate_Cal = @sLongTermDateTime,
					wRuleCheckType_Cal =  aatudr.RuleCheckType,
					srl.wIsFmChangeRuleGroup,
					srl.wIsFmExpired,
					srl.wIsFmFirstCal ,
					ISNULL(@pIsFmManualRecal,'') AS IsFmManualRecal
				FROM #sRtnList AS srl
				INNER JOIN SUNERP.dbo.AgentAccTypeUpDownRule AS aatudr ON  aatudr.RuleGroup = 'GAMBLER' AND aatudr.RuleCheckType = 'CHECKIN'
				LEFT JOIN #sAgentCheckInList AS chkIn ON srl.wAgentCodeIn = chkIn.wAgentCodeIn
				WHERE srl.wRuleGroup = 'GAMBLER' AND ISNULL(srl.wHasUpdate, '') <>  'Y' AND 
					 (ISNULL(@pIsFmManualRecal,'') = 'Y' OR srl.wIsFmChangeRuleGroup = 'Y' OR srl.wIsFmExpired = 'Y' OR srl.wIsFmFirstCal = 'Y') 

		END
		--(ISNULL(@pIsFmManualRecal,'') = 'Y' OR sgl.wIsFmExpired = 'Y')
		--根據CheckIn 計算
		--需要強制重新計算的: 重新計算/改身份/過期/第一次RUN
		;WITH cteGamblersRecal AS (
			SELECT srl.wAgentCodeIn, 
					wYearMth_Cal = chkIn.wYearMth,
					wAccountType_Cal = IIF(chkIn.wAgentCodeIn IS NOT NULL, aatudr.AccountType, 'N01'),
					wRuleGade_Cal = IIF(chkIn.wAgentCodeIn IS NOT NULL,aatudr.RuleGade, 0),
					wMemberDate_Cal = IIF(chkIn.wAgentCodeIn IS NOT NULL,  dbo.fnGetAcctLevelMemberDateTime(NULL, chkIn.wYearMth, aatudr.LevelDateAddMonth, DEFAULT), @sLongTermDateTime),
					wLevelDate_Cal = @sLongTermDateTime,
					wRuleCheckType_Cal =  aatudr.RuleCheckType
				FROM #sRtnList AS srl
				INNER JOIN SUNERP.dbo.AgentAccTypeUpDownRule AS aatudr ON  aatudr.RuleGroup = 'GAMBLER' AND aatudr.RuleCheckType = 'CHECKIN'
				LEFT JOIN #sAgentCheckInList AS chkIn ON srl.wAgentCodeIn = chkIn.wAgentCodeIn
				WHERE srl.wRuleGroup = 'GAMBLER' AND ISNULL(srl.wHasUpdate, '') <>  'Y' AND 
					 (ISNULL(@pIsFmManualRecal,'') = 'Y' OR srl.wIsFmChangeRuleGroup = 'Y' OR srl.wIsFmExpired = 'Y' OR srl.wIsFmFirstCal = 'Y') 
		)
		--	#G_C_5003#
		UPDATE 
			srl
			SET srl.wHasUpdate = IIF( srl.wIsFmChangeRuleGroup = 'Y' OR srl.wRuleGade_Org <> gr.wRuleGade_Cal OR srl.wLevelDate_Org <> gr.wLevelDate_Cal OR srl.wMemberDate_Org <> gr.wMemberDate_Cal, 'Y','N'),
				  srl.wRsIsUp = IIF(srl.wRuleGade_Org < gr.wRuleGade_Cal,'Y','N'),
				 srl.wRsIsDown = IIF(srl.wRuleGade_Org > gr.wRuleGade_Cal,'Y','N'),--結果是否降級
				 srl.wRsIsExtendLevelDt = 'N',
				 srl.wRsIsUpdUsedRollingDt = 'N',
				 srl.wAccountType_Cal = gr.wAccountType_Cal,
				 srl.wRuleCheckType_Cal = gr.wRuleCheckType_Cal,
				 srl.wYearMth_Cal = gr.wYearMth_Cal,
				 srl.wRuleGade_Cal = gr.wRuleGade_Cal,
				-- srl.wRollingUpAmt_Month_Rule = sgalu.wRollingAmtHKD_Month, 這兩個Field統一更新
				-- srl.wRollingUpAmt_OneGame_Rule = sgalu.wRollingAmtHKD_OneGame, 這兩個Field統一更新
				 srl.wLevelDate_Cal =  gr.wLevelDate_Cal,
				 srl.wMemberDate_Cal = gr.wMemberDate_Cal,
				 srl.wSysRemark = CONCAT(srl.wSysRemark, '#G_C_5003#,',IIF( srl.wIsFmChangeRuleGroup = 'Y' OR srl.wRuleGade_Org <> gr.wRuleGade_Cal OR srl.wLevelDate_Org <> gr.wLevelDate_Cal OR srl.wMemberDate_Org <> gr.wMemberDate_Cal, 'Y','N'),
					'--',gr.wAccountType_Cal,	srl.wRuleGade_Org ,' ', gr.wRuleGade_Cal , ' ',srl.wLevelDate_Org,' ', gr.wLevelDate_Cal ,' ,wMemberDate_Org=',srl.wMemberDate_Org ,' ,wMemberDate_Cal=',gr.wMemberDate_Cal)
				-- srl.wUsedRollingStartDt = rsdt.wUsedRollingStartDt,--不用更新
				-- srl.wUsedRollingEndDt = sgalu.wUsedRollingEndDt --不用更新
		
		 FROM #sRtnList AS srl 
		 INNER JOIN cteGamblersRecal gr ON srl.wAgentCodeIn = gr.wAgentCodeIn

		 --SELECT '##sAgentCheckInList',* from #sAgentCheckInList;
		--不需要強制重新計算的: 原本是N01, 現在有CheckIn/
		;WITH cteGamblersRecal AS (
			SELECT srl.wAgentCodeIn
				FROM #sRtnList AS srl
				WHERE srl.wRuleGroup = 'GAMBLER' AND ISNULL(srl.wHasUpdate, '') <>  'Y' AND 
					 (ISNULL(@pIsFmManualRecal,'') = 'Y' OR srl.wIsFmChangeRuleGroup = 'Y' OR srl.wIsFmExpired = 'Y' OR srl.wIsFmFirstCal = 'Y') 
		),
		cteGamblersUpdateG01 AS (
			SELECT srl.wAgentCodeIn,
				 	wAccountType_Cal =  aatudr.AccountType,--G01
					wRuleGade_Cal = aatudr.RuleGade,
					wMemberDate_Cal =  dbo.fnGetAcctLevelMemberDateTime(NULL, chkIn.wYearMth, aatudr.LevelDateAddMonth, DEFAULT),
					wLevelDate_Cal = @sLongTermDateTime,
					wRuleCheckType_Cal = aatudr.RuleCheckType,
					wYearMth_Cal = chkIn.wYearMth
				FROM #sRtnList AS srl
				INNER JOIN #sAgentCheckInList AS chkIn ON srl.wAgentCodeIn = chkIn.wAgentCodeIn AND chkIn.wRuleGroup = 'GAMBLER'
				INNER JOIN SUNERP.dbo.AgentAccTypeUpDownRule AS aatudr ON  aatudr.RuleGroup = 'GAMBLER' AND aatudr.RuleCheckType = 'CHECKIN'
				LEFT JOIN  cteGamblersRecal gr ON srl.wAgentCodeIn = gr.wAgentCodeIn
				WHERE srl.wRuleGroup = 'GAMBLER' AND ISNULL(srl.wHasUpdate, '') <>  'Y' 
					  AND gr.wAgentCodeIn IS NULL --排除強制重新計算的
					  AND srl.wAccountType_Org = 'N01' --原本是N01
		)
	   UPDATE 
			srl
			SET srl.wHasUpdate = IIF(srl.wRuleGade_Org <> gr.wRuleGade_Cal OR srl.wLevelDate_Org <> gr.wLevelDate_Cal OR srl.wMemberDate_Org <> gr.wMemberDate_Cal, 'Y','N'),
				  srl.wRsIsUp = IIF(srl.wRuleGade_Org < gr.wRuleGade_Cal,'Y','N'),
				 srl.wRsIsDown = IIF(srl.wRuleGade_Org > gr.wRuleGade_Cal,'Y','N'),--結果是否降級
				 srl.wRsIsExtendLevelDt = 'N',
				 srl.wRsIsUpdUsedRollingDt = 'N',
				 srl.wAccountType_Cal = gr.wAccountType_Cal,
				 srl.wRuleCheckType_Cal = gr.wRuleCheckType_Cal,
				 srl.wYearMth_Cal = gr.wYearMth_Cal,
				 srl.wRuleGade_Cal = gr.wRuleGade_Cal,
				-- srl.wRollingUpAmt_Month_Rule = sgalu.wRollingAmtHKD_Month, 這兩個Field統一更新
				-- srl.wRollingUpAmt_OneGame_Rule = sgalu.wRollingAmtHKD_OneGame, 這兩個Field統一更新
				 srl.wLevelDate_Cal =  gr.wLevelDate_Cal,
				 srl.wSysRemark = CONCAT(srl.wSysRemark, '#G_C_5004#')
				-- srl.wUsedRollingStartDt = rsdt.wUsedRollingStartDt,--不用更新
				-- srl.wUsedRollingEndDt = sgalu.wUsedRollingEndDt --不用更新
		
		 FROM #sRtnList AS srl 
		 INNER JOIN cteGamblersUpdateG01 gr ON srl.wAgentCodeIn = gr.wAgentCodeIn
		
		--更新
		--wHasUpdate='Y'的, 要設置 *_New 爲 *_Cal
		UPDATE srl
			SET srl.wAccountType_New = srl.wAccountType_Cal,
				srl.wMemberDate_New = srl.wMemberDate_Cal,
				srl.wLevelDate_New = srl.wLevelDate_Cal,
				srl.wAccountTypeGroup_New = srl.wAccountTypeGroup_Cal,
				srl.wRuleGade_New = srl.wRuleGade_Cal,
				srl.wSysRemark = CONCAT(srl.wSysRemark, '#G_A_5005#, srl.wMemberDate_Cal=', srl.wMemberDate_Cal)
			FROM #sRtnList AS srl
			WHERE srl.wRuleGroup = 'GAMBLER' AND wHasUpdate = 'Y'

		 --2019-10-29_17:22:20  尊悅 & 尊盈 的會籍日期, 每次都要更新(不管升級或降級), 用最近CheckIn的wYearMth去算, 如果不一樣, 就要更新(最後特別處理)
		 		 		
		 ;WITH cteMemberDate AS (
		 	SELECT r.wAgentCodeIn, r.wMemberDate_Org,
					wMemberDate_Cal = dbo.fnGetAcctLevelMemberDateTime(NULL, sacil.wYearMth, @sCheckInMemberDateAddMonth, DEFAULT),
					wYearMth_CheckIn = sacil.wYearMth
				FROM #sRtnList r
				INNER  JOIN #sAgentCheckInList AS sacil ON r.wAgentCodeIn = sacil.wAgentCodeIn AND sacil.wRuleGroup = 'GAMBLER'
				WHERE r.wRuleGroup = 'GAMBLER'
		 ),cteMemberDateUpdate AS (
			 SELECT cmd.wAgentCodeIn, cmd.wMemberDate_Org, cmd.wMemberDate_Cal, cmd.wYearMth_CheckIn
				FROM cteMemberDate AS cmd 
				WHERE cmd.wMemberDate_Org IS NULL OR  cmd.wMemberDate_Cal > cmd.wMemberDate_Org
		 )
		 INSERT INTO #sGamblersMemberDateUpdateList(wAgentCodeIn, wMemberDate_Cal, wYearMth_CheckIn)
			 SELECT wAgentCodeIn, wMemberDate_Cal, wYearMth_CheckIn FROM cteMemberDateUpdate;


		--本身有Update的, 只需要改wMemberDate &  wYearMth_CheckIn
		  UPDATE r
			 SET r.wRsIsExtendMemberDt = 'Y',
			 	 r.wMemberDate_Cal = cmdu.wMemberDate_Cal,
				 r.wMemberDate_New = cmdu.wMemberDate_Cal,
				-- r.wYearMth_CheckIn = cmdu.wYearMth_CheckIn,
				-- r.wRollingMaxDate  = CAST(cmdu.wYearMth_CheckIn + '01' AS DATE),
				 r.wSysRemark = CONCAT(r.wSysRemark, '#G_M_5006#')
			FROM #sRtnList r
			INNER  JOIN #sGamblersMemberDateUpdateList AS cmdu ON r.wAgentCodeIn = cmdu.wAgentCodeIn
			WHERE  r.wRuleGroup = 'GAMBLER' AND  r.wHasUpdate = 'Y'

		--本身沒有Update的
		UPDATE r
			 SET r.wHasUpdate = 'Y',	
				 r.wRsIsExtendMemberDt = 'Y',
			 	 r.wMemberDate_Cal = cmdu.wMemberDate_Cal,
				 r.wMemberDate_New = cmdu.wMemberDate_Cal,
				-- r.wYearMth_CheckIn = cmdu.wYearMth_CheckIn,
				 --別的Field用原來的
				  r.wAccountType_Cal = r.wAccountType_Org,
				 r.wLevelDate_Cal= r.wLevelDate_Org,
				 r.wAccountTypeGroup_Cal = r.wAccountTypeGroup_Org,
				 r.wRuleGade_Cal= r.wRuleGade_Org,
				 r.wAccountType_New = r.wAccountType_Org,
				 r.wLevelDate_New = r.wLevelDate_Org,
				 r.wAccountTypeGroup_New = r.wAccountTypeGroup_Org,
				 r.wRuleGade_New = r.wRuleGade_Org,
				-- r.wRollingMaxDate  = CAST(cmdu.wYearMth_CheckIn + '01' AS DATE),
				 r.wSysRemark = CONCAT(r.wSysRemark, '#G_N_5007#')
			FROM #sRtnList r
			INNER  JOIN #sGamblersMemberDateUpdateList AS cmdu ON r.wAgentCodeIn = cmdu.wAgentCodeIn
			WHERE  r.wRuleGroup = 'GAMBLER' AND  r.wHasUpdate = 'N'

		--有些wMemberDate沒更新的(wYearMth_CheckIn會出現null)
		--UPDATE srl
		--	 SET srl.wYearMth_CheckIn = chkIn.wYearMth,
		--		-- srl.wRollingMaxDate  = CAST(chkIn.wYearMth + '01' AS DATE),
		--		 srl.wSysRemark = CONCAT(srl.wSysRemark, '#G_N_5008#')
		--	FROM #sRtnList srl
		--	INNER JOIN #sAgentCheckInList AS chkIn ON srl.wAgentCodeIn = chkIn.wAgentCodeIn AND chkIn.wRuleGroup = 'GAMBLER'
		--	WHERE  srl.wRuleGroup = 'GAMBLER' AND srl.wYearMth_CheckIn IS NULL

		IF @pTestModel = 1
		BEGIN
			SELECT '#sShareAgentList',*  FROM #sShareAgentList
			SELECT '#sAgentList',*  FROM #sAgentList
			SELECT '#sGamblersRollingOneGameList', *  FROM #sGamblersRollingOneGameList;
		END

		IF @pTestModel = 5
		BEGIN
			SELECT '##sRtnList',*  FROM #sRtnList AS srl 
		END
	END
	------------END ***Part05***  Calculation計算玩家要升級, 保留身份, 還是不升級--------------------------------
	
	------------***Part05 V4.3***  Calculation計算玩家要升級, 保留身份, 還是不升級------------------------------------
	IF @pCalVersion = 'V4.3'
	BEGIN

		 PRINT(@pCalVersion)
	     UPDATE srl
				SET srl.wMemberDate_Cal = srl.wMemberDate_Org,
					srl.wMemberDate_New = srl.wMemberDate_Org,
					srl.wSysRemark = CONCAT(srl.wSysRemark,
											N', #CG102 設MemDt Cal&New:',FORMAT(srl.wMemberDate_Org,'yyyy-MM-dd'),
											N' ***玩家升級Logic***>> ')
			FROM #sRtnList AS srl
			WHERE srl.wRuleGroup = 'GAMBLER'


		DECLARE @sDateDayEndTime DATETIME2(7) = dbo.fnUTC8Now();
		
		IF DATEDIFF(DAY, @pDate, @sDateDayEndTime) <> 0
		  BEGIN
			 SET @sDateDayEndTime =CAST (FORMAT(@pDate,'yyyy-MM-dd') + ' 23:59:59.9999999' AS DATETIME2(7))
		  END

		--本月最後一天, 月底即將降級的要用每月最後一天去計算, 否則不準
		IF @pIsLimitThisMonthNearlyDown = 'Y'
		BEGIN
			 SET @sDateDayEndTime =CAST (FORMAT(@sThisMonthLastDay,'yyyy-MM-dd') + ' 23:59:59.9999999' AS DATETIME2(7))
		END

		
		/*#sGamblersAgentKeepRollingStartDt 用於計算平級或降級的 G_Keep_Step1 &  G_Keep_Step2 月轉碼/單場 */
		BEGIN
			DELETE #sGamblersAgentKeepRollingStartDt;

			;WITH cteAgentAccTypeRollingStartDt AS (
				SELECT aat.AgentCodeIn,aat.UsedRollingStartDt,aat.UsedRollingEndDt
					FROM SUNERP.dbo.AgentAccType AS aat 
					INNER JOIN  #sGamblersList AS sgl ON sgl.wAgentCodeIn = aat.AgentCodeIn
					WHERE ISNULL(sgl.wIsFmFirstCal,'') <> 'Y' AND ISNULL(sgl.wIsFmChangeRuleGroup,'') <> 'Y'-- AND 				
			)
			INSERT INTO #sGamblersAgentKeepRollingStartDt(wAgentCodeIn, wUsedRollingStartDt)
				SELECT r.AgentCodeIn,
						IIF(ISNULL(@pIsFmManualRecal,'') = 'Y',r.UsedRollingStartDt, r.UsedRollingEndDt)
					FROM cteAgentAccTypeRollingStartDt r;
			
			--Log SysRemark
			UPDATE r
				SET r.wSysRemark =  CONCAT(r.wSysRemark, N'#CG105A 平級RollStartDt ', FORMAT(sgr.wUsedRollingStartDt,'yyyy-MM-dd HH:mm'))
				FROM #sRtnList AS r
				INNER JOIN #sGamblersAgentKeepRollingStartDt sgr ON r.wAgentCodeIn = sgr.wAgentCodeIn
				WHERE r.wRuleGroup = 'GAMBLER' 

		END
		/***End #sGamblersAgentKeepRollingStartDt 用於計算 平級或降級的 G_Keep_Step1  &  G_Keep_Step2  月轉碼/單場***/
		
		SET @sAgentListJson = '';
		SET @sResultJson = '';

		SELECT @sAgentListJson =  (
			SELECT AgentCodeIn = sgl.wAgentCodeIn, RollDateTimeStartGreaterThan = sgar.wUsedRollingStartDt,
					RollDateTimeEnd = @sDateDayEndTime, AccountTypeOrg  = ISNULL(r.wAccountType_Org, 'N01'), AccountTypeMax = IIF(saiodl.IsIOUOverDayInRule = 'Y','G06', 'G05')
				FROM #sGamblersList AS sgl
				INNER JOIN  #sRtnList AS r ON sgl.wAgentCodeIn = r.wAgentCodeIn
				LEFT JOIN #sGamblersAgentKeepRollingStartDt AS sgar ON sgl.wAgentCodeIn = sgar.wAgentCodeIn
				LEFT JOIN   #sAgentIOUOverDayList AS saiodl ON sgl.wAgentCodeIn = saiodl.AgentCodeIn
				FOR JSON PATH
		);

		EXEC SUNERP.spq.GetAgentAcctTypeGamblerAccountTypeCalV4 @sAgentListJson, @sDateDayEndTime, @pTestModel, 'N', 'N', @sResultJson OUTPUT;

		IF @pTestModel = 20
		BEGIN
			SELECT @sAgentListJson AS '##@sAgentListJson'
			PRINT(@sResultJson);

		END

		if ISNULL(@sResultJson, '') <> ''
		BEGIN
			INSERT INTO #sCalRollingUp_CalAcct(AgentCodeIn, UpType, RuleCheckType, RsIsMain, RecIsUpLevel, RecIsUpMaxLevel, RankByAgent, RollTranDtlRid, TranNo, WDate, 
					CompNo, CageCodeIn, YearMth, CheckInRollingMaxDateTime, RollDateTime, OutDateTime, RollingAmtHKD, RollingAmtHKD_OneGame, 
					TotRollingAmtHKD, Rule_RollingUpAmt, UpToAccountType, UpToLevelDate, UpToMemberDate, TotRollingAmtHKDDesc, Rule_RollingUpAmtDesc, TotRollingAmtHKD_Month, 
					TotRollingAmtHKD_Month_ExcludeUsed, ParamRollDateTimeStartGreaterThan, ParamRollDateTimeEnd, ParamAccountTypeMin, ParamAccountTypeMax, CalUpKeepJson)
				SELECT AgentCodeIn, UpType, RuleCheckType, RsIsMain, RecIsUpLevel, RecIsUpMaxLevel, RankByAgent, RollTranDtlRid, TranNo, WDate, 
						CompNo, CageCodeIn, YearMth, CheckInRollingMaxDateTime, RollDateTime, OutDateTime, RollingAmtHKD, RollingAmtHKD_OneGame, 
						TotRollingAmtHKD, Rule_RollingUpAmt, UpToAccountType, UpToLevelDate, UpToMemberDate, TotRollingAmtHKDDesc, Rule_RollingUpAmtDesc, TotRollingAmtHKD_Month, 
						TotRollingAmtHKD_Month_ExcludeUsed, ParamRollDateTimeStartGreaterThan, ParamRollDateTimeEnd, ParamAccountTypeMin, ParamAccountTypeMax,  CalUpKeepJson
					FROM OPENJSON(@sResultJson)
					WITH(
						AgentCodeIn                  VARCHAR(14),
						UpType					     VARCHAR(10),--UP/KEEP  
						RuleCheckType				 VARCHAR(50),
						RsIsMain					 CHAR(1) ,
						RecIsUpLevel                 CHAR(1), --Y/N
						RecIsUpMaxLevel             CHAR(1), --Y/N
						RankByAgent                  BIGINT,
						RollTranDtlRid               BIGINT,
						TranNo                       VARCHAR(14),
						WDate                        DATE,
						CompNo                       INT,
						CageCodeIn                   VARCHAR(14),
						YearMth                      VARCHAR(6),
						CheckInRollingMaxDateTime	DATETIME2(7),
						RollDateTime                 DATETIME2(7),
						OutDateTime					 DATETIME2(7),
						RollingAmtHKD                NUMERIC(38, 6),
						RollingAmtHKD_OneGame		 NUMERIC(38, 6),
						TotRollingAmtHKD              NUMERIC(38, 6),
						Rule_RollingUpAmt				NUMERIC(38, 6),
						UpToAccountType              VARCHAR(10),
						UpToLevelDate               DATETIME2(7),
						UpToMemberDate               DATETIME2(7),
						TotRollingAmtHKDDesc		 NVARCHAR(50),
						Rule_RollingUpAmtDesc		 NVARCHAR(50),			
						TotRollingAmtHKD_Month        NUMERIC(38, 6),
						TotRollingAmtHKD_Month_ExcludeUsed NUMERIC(38, 6),
						ParamRollDateTimeStartGreaterThan DATETIME2(7),
						ParamRollDateTimeEnd              DATETIME2(7),
						ParamAccountTypeMin               VARCHAR(10), ---G02, 用於計算升級
						ParamAccountTypeMax               VARCHAR(10), --G06
						CalUpKeepJson					 NVARCHAR(max) AS JSON
					);
		END

		IF @pTestModel = 10
		BEGIN
			SELECT '##sCalRollingUp_CalAcct',* FROM #sCalRollingUp_CalAcct;
			SELECT @sResultJson;
		END
		
		--更新#sRtnList
		 UPDATE r
			 SET r.wRollingAmtHKD_Month = grl.TotRollingAmtHKD_Month,
				 r.wRollingAmtHKD_Month_ExcludeUsed = grl.TotRollingAmtHKD_Month_ExcludeUsed,
				r.wSysRemark =  CONCAT(r.wSysRemark, N', #CG104A 本+上2月轉碼',SUNERP.dbo.fnFormatAmtMinV4(grl.TotRollingAmtHKD_Month)),
				r.wCalUpKeepJson = grl.CalUpKeepJson
			FROM #sRtnList r
				INNER JOIN #sCalRollingUp_CalAcct grl ON r.wAgentCodeIn = grl.AgentCodeIn
			WHERE r.wRuleGroup = 'GAMBLER' 		


			UPDATE srl
				SET  srl.wHasUpdate = IIF(sc.CheckInRollingMaxDateTime > ISNULL(srl.wMemberDate_Org,@sNullDateUseMinCompare),'Y', 'N'),
					--srl.wRollingMaxDate  = sc.CheckInRollingMaxDateTime,
					srl.wMemberDate_Cal = IIF(sc.CheckInRollingMaxDateTime > ISNULL(srl.wMemberDate_Org,@sNullDateUseMinCompare), sc.UpToMemberDate, srl.wMemberDate_Org),
					srl.wMemberDate_New = IIF(sc.CheckInRollingMaxDateTime > ISNULL(srl.wMemberDate_Org,@sNullDateUseMinCompare), sc.UpToMemberDate, srl.wMemberDate_Org),
					srl.wAccountType_Cal = srl.wAccountType_Org,
					srl.wAccountType_New = srl.wAccountType_Org,
					srl.wLevelDate_Cal = srl.wLevelDate_Org,
					srl.wLevelDate_New = srl.wLevelDate_Org,
					 srl.wSysRemark = CONCAT(srl.wSysRemark, ', #CG106A CheckIn ',
											 sc.CheckInRollingMaxDateTime)
			FROM #sRtnList srl
			INNER JOIN #sCalRollingUp_CalAcct AS sc ON sc.AgentCodeIn = srl.wAgentCodeIn AND sc.RsIsMain = 'Y'
			WHERE  srl.wRuleGroup = 'GAMBLER' AND sc.CheckInRollingMaxDateTime IS NOT NULL


		--處理升級Result:  在UpType = 'UP' 的都是要升級的 
		UPDATE srl
			 SET srl.wHasUpdate = 'Y',		
				 srl.wRsIsUp = IIF(srl.wIsFmChangeRuleGroup = 'Y' OR srl.wIsFmFirstCal = 'Y','N','Y'),--結果是否升級
				 srl.wRsIsUpdUsedRollingDt = 'Y',
				 srl.wAccountType_Cal =  sc.UpToAccountType,--sgalu.wAccountType_Cal,
				 srl.wRuleCheckType_Cal = sc.RuleCheckType,
				 srl.wYearMth_Cal = sc.YearMth,--sgalu.wYearMth_Cal,
				 srl.wRuleGade_Cal = SUNERP.dbo.fnGetAccountTypeRuleGadeV4(sc.UpToAccountType),
				 srl.wAccountType_New = sc.UpToAccountType,
				 srl.wRuleCheckType_New = sc.RuleCheckType,
				 srl.wRuleGade_New = SUNERP.dbo.fnGetAccountTypeRuleGadeV4(sc.UpToAccountType),
				 srl.wRollingUpAmt_Month_Rule = IIF(sc.RuleCheckType = 'MONTH_ROLLING', sc.Rule_RollingUpAmt, 0),
				 srl.wRollingUpAmt_OneGame_Rule = IIF(sc.RuleCheckType = 'ONE_GAME_ROLLING', sc.Rule_RollingUpAmt, 0),
				 srl.wOneGameRolling_RollTranNo = IIF(sc.RuleCheckType = 'ONE_GAME_ROLLING',sc.TranNo,''),
				 srl.wLevelDate_Cal =  sc.UpToLevelDate,
				 srl.wLevelDate_New =  sc.UpToLevelDate,
				 srl.wUsedRollingStartDt = NULL,--升級時,不用排除
				 srl.wUsedRollingEndDt = sc.RollDateTime,
				 srl.wSysRemark = CONCAT(srl.wSysRemark, N',#CG104F 升級HasUpdate=Y LevelDate ', FORMAT(sc.UpToLevelDate,'yyyy-MM-dd'))
				 --wMemberDate_Cal要根據CheckIn來計算
			FROM #sRtnList AS srl
		    INNER JOIN #sCalRollingUp_CalAcct AS sc ON srl.wAgentCodeIn = sc.AgentCodeIn AND sc.UpType = 'UP' AND RsIsMain = 'Y' AND RecIsUpMaxLevel = 'Y'
			WHERE srl.wRuleGroup = 'GAMBLER'
			
		
		--處理維持身份, 在#sGamblersAgentListKeep都是要維持身份的#CG107A# 

		UPDATE srl
			 SET srl.wHasUpdate = IIF(sc.UpToLevelDate <> ISNULL(aat.LevelDate,@sNullDateUseMinCompare) OR  ISNULL(aat.AccountType,'') <> sc.UpToAccountType,'Y', 'N'),	
				 srl.wRsIsUp = 'N',
				 srl.wRsIsDown = IIF(SUNERP.dbo.fnGetAccountTypeFmToGradeUpRankV4('GAMBLER',srl.wAccountType_Org,sc.UpToAccountType) < 0,'Y','N'),--結果是否降級
				 srl.wRsIsExtendLevelDt =  'N',--IIF(srl.wRuleGade_Org = sgalu.wRuleGade_Cal AND sgalu.wLevelDate_Cal > srl.wLevelDate_Org, 'Y','N'),
				 srl.wRsIsUpdUsedRollingDt = 'Y',
				 srl.wAccountType_Cal = sc.UpToAccountType,
				 srl.wRuleCheckType_Cal = sc.RuleCheckType,
				 srl.wYearMth_Cal = sc.YearMth,
				 srl.wRuleGade_Cal = SUNERP.dbo.fnGetAccountTypeRuleGadeV4(sc.UpToAccountType),
				 srl.wRollingUpAmt_Month_Rule = IIF(sc.RuleCheckType = 'MONTH_ROLLING', sc.Rule_RollingUpAmt, 0),
				 srl.wRollingUpAmt_OneGame_Rule = IIF(sc.RuleCheckType = 'ONE_GAME_ROLLING', sc.Rule_RollingUpAmt, 0),
				 srl.wOneGameRolling_RollTranNo =  IIF(sc.RuleCheckType = 'ONE_GAME_ROLLING',sc.TranNo, ''),
				 srl.wLevelDate_Cal =  sc.UpToLevelDate,
				 srl.wLevelDate_New = IIF(sc.UpToLevelDate > ISNULL(srl.wLevelDate_Org,@sNullDateUseMinCompare),sc.UpToLevelDate,srl.wLevelDate_Org),
				 srl.wAccountType_New = sc.UpToAccountType, 
				 srl.wMemberDate_Cal = IIF(sc.UpToMemberDate > ISNULL(srl.wMemberDate_Org,@sNullDateUseMinCompare),sc.UpToMemberDate,srl.wMemberDate_Org),
				  srl.wMemberDate_New = IIF(sc.UpToMemberDate > ISNULL(srl.wMemberDate_Org,@sNullDateUseMinCompare),sc.UpToMemberDate,srl.wMemberDate_Org),
				 srl.wUsedRollingStartDt = sc.ParamRollDateTimeStartGreaterThan,--升級時,不用排除
				 srl.wUsedRollingEndDt = sc.RollDateTime,
				 srl.wSysRemark = CONCAT(srl.wSysRemark, '#CG107A# UpType=KEEP, wAccountType_Org=',aat.AccountType,' UpToAccountType=', sc.UpToAccountType)
				 --wMemberDate_Cal要根據CheckIn來計算
			FROM #sRtnList AS srl
			INNER JOIN  #sCalRollingUp_CalAcct AS sc ON srl.wAgentCodeIn = sc.AgentCodeIn AND sc.UpType = 'KEEP' AND RsIsMain = 'Y' AND RecIsUpMaxLevel = 'Y'
			INNER JOIN SUNERP.dbo.AgentAccType AS aat ON srl.wAgentCodeIn = aat.AgentCodeIn
			WHERE srl.wRuleGroup = 'GAMBLER' AND srl.wIsFmKeepUpdAccType = 'Y' AND sc.UpToAccountType NOT IN('G01','N01')

			--G01
			UPDATE srl
			 SET srl.wHasUpdate = IIF(sc.UpToLevelDate <> ISNULL(aat.LevelDate,@sNullDateUseMinCompare) OR sc.UpToMemberDate <> ISNULL(aat.MemberDate,@sNullDateUseMinCompare) OR  ISNULL(aat.AccountType,'') <> sc.UpToAccountType,'Y', 'N'),	
				 srl.wRsIsUp = 'N',
				 srl.wRsIsDown = IIF(SUNERP.dbo.fnGetAccountTypeFmToGradeUpRankV4('GAMBLER',srl.wAccountType_Org,sc.UpToAccountType) < 0,'Y','N'),--結果是否降級
				 srl.wRsIsExtendLevelDt =  'N',--IIF(srl.wRuleGade_Org = sgalu.wRuleGade_Cal AND sgalu.wLevelDate_Cal > srl.wLevelDate_Org, 'Y','N'),
				 srl.wRsIsUpdUsedRollingDt = 'Y',
				 srl.wAccountType_Cal = sc.UpToAccountType,
				 srl.wRuleCheckType_Cal = sc.RuleCheckType,
				 srl.wYearMth_Cal = sc.YearMth,
				 srl.wRuleGade_Cal = SUNERP.dbo.fnGetAccountTypeRuleGadeV4(sc.UpToAccountType),
				 srl.wRollingUpAmt_Month_Rule = IIF(sc.RuleCheckType = 'MONTH_ROLLING', sc.Rule_RollingUpAmt, 0),
				 srl.wRollingUpAmt_OneGame_Rule = IIF(sc.RuleCheckType = 'ONE_GAME_ROLLING', sc.Rule_RollingUpAmt, 0),
				 srl.wOneGameRolling_RollTranNo =  IIF(sc.RuleCheckType = 'ONE_GAME_ROLLING',sc.TranNo, ''),
				 srl.wLevelDate_Cal =  sc.UpToLevelDate,
				 srl.wLevelDate_New = IIF(sc.UpToLevelDate > ISNULL(srl.wLevelDate_Org,@sNullDateUseMinCompare),sc.UpToLevelDate,srl.wLevelDate_Org),
				 srl.wAccountType_New = sc.UpToAccountType, 
				 srl.wMemberDate_Cal = sc.UpToMemberDate,--G01的UpToMemberDate為本月加6個月，而N01为2099  IIF(sc.UpToMemberDate > ISNULL(srl.wMemberDate_Org,@sNullDateUseMinCompare),sc.UpToMemberDate,srl.wMemberDate_Org),
				  srl.wMemberDate_New = sc.UpToMemberDate,--G01的UpToMemberDate為本月加6個月，而N01为2099   IIF(sc.UpToMemberDate > ISNULL(srl.wMemberDate_Org,@sNullDateUseMinCompare),sc.UpToMemberDate,srl.wMemberDate_Org),
				 srl.wUsedRollingStartDt = sc.ParamRollDateTimeStartGreaterThan,--升級時,不用排除
				 srl.wUsedRollingEndDt = sc.RollDateTime,
				 srl.wSysRemark = CONCAT(srl.wSysRemark, '#CG107A# UpType=KEEP, wAccountType_Org=',aat.AccountType,' UpToAccountType=', sc.UpToAccountType)
				 --wMemberDate_Cal要根據CheckIn來計算
			FROM #sRtnList AS srl
			INNER JOIN  #sCalRollingUp_CalAcct AS sc ON srl.wAgentCodeIn = sc.AgentCodeIn AND sc.UpType = 'KEEP' AND RsIsMain = 'Y' AND RecIsUpMaxLevel = 'Y'
			INNER JOIN SUNERP.dbo.AgentAccType AS aat ON srl.wAgentCodeIn = aat.AgentCodeIn
			WHERE srl.wRuleGroup = 'GAMBLER' AND srl.wIsFmKeepUpdAccType = 'Y' AND sc.UpToAccountType = 'G01'


			

		IF @pTestModel = 20
		BEGIN

			SELECT '##',* FROM #sCalRollingUp_CalAcct
		END

		---不需要更新 , 也要Update  _Cal
		UPDATE srl
			 SET 				 
				 srl.wAccountType_Cal = sc.UpToAccountType,
				 srl.wRuleCheckType_Cal = sc.RuleCheckType,
				 srl.wYearMth_Cal = sc.YearMth,
				 srl.wRuleGade_Cal = SUNERP.dbo.fnGetAccountTypeRuleGadeV4(sc.UpToAccountType),
				 srl.wRollingUpAmt_Month_Rule = IIF(sc.RuleCheckType = 'MONTH_ROLLING', sc.Rule_RollingUpAmt, 0),
				 srl.wRollingUpAmt_OneGame_Rule = IIF(sc.RuleCheckType = 'ONE_GAME_ROLLING', sc.Rule_RollingUpAmt, 0),
				 srl.wOneGameRolling_RollTranNo =  IIF(sc.RuleCheckType = 'ONE_GAME_ROLLING',sc.TranNo, ''),
				 srl.wLevelDate_Cal =  sc.UpToLevelDate,
				 srl.wMemberDate_New = srl.wMemberDate_Org,
				 srl.wLevelDate_New = srl.wLevelDate_Org,
				 srl.wAccountType_New  = srl.wAccountType_Org,
				 srl.wSysRemark = CONCAT(srl.wSysRemark, '#CG108A# UpType=KEEP wIsFmKeepUpdAccType=N ')
				 --wMemberDate_Cal要根據CheckIn來計算
			FROM #sRtnList AS srl
			INNER JOIN  #sCalRollingUp_CalAcct AS sc ON srl.wAgentCodeIn = sc.AgentCodeIn AND sc.UpType = 'KEEP' AND RsIsMain = 'Y' AND RecIsUpMaxLevel = 'Y'
			WHERE srl.wRuleGroup = 'GAMBLER' AND srl.wIsFmKeepUpdAccType = 'N'
			


			--更新MemberDate
			UPDATE srl
			 SET srl.wHasUpdate = IIF(sc.UpToAccountType = 'N01' AND srl.wIsFmKeepUpdAccType = 'N','N','Y'),
				 srl.wRollingMaxDate =  sc.CheckInRollingMaxDateTime,
				 srl.wYearMth_CheckIn = FORMAT(CheckInRollingMaxDateTime,'yyyyMM'),
				 srl.wMemberDate_Cal =  IIF(sc.UpToAccountType = 'N01' AND srl.wIsFmKeepUpdAccType = 'N',srl.wMemberDate_Org,sc.UpToMemberDate),
				 srl.wMemberDate_New = IIF(sc.UpToAccountType = 'N01' AND srl.wIsFmKeepUpdAccType = 'N',srl.wMemberDate_Org,sc.UpToMemberDate),
				 srl.wSysRemark = CONCAT(srl.wSysRemark, '#CG1089# UpType=KEEP wIsFmKeepUpdAccType=N ')
				 --wMemberDate_Cal要根據CheckIn來計算
			FROM #sRtnList AS srl
			INNER JOIN  #sCalRollingUp_CalAcct AS sc ON srl.wAgentCodeIn = sc.AgentCodeIn AND  RsIsMain = 'Y' AND RecIsUpMaxLevel = 'Y'
			WHERE srl.wRuleGroup = 'GAMBLER' AND sc.UpToMemberDate <> srl.wMemberDate_Org


			--G01過期, 並且計算出來是N01, 則更新  2020-01-30_20:44:47 
			--玩家 來自轉RuleGroup ,並且計算出來 的是N01, 則更新  2020-02-12_18:40:04  
			--N01更新wMemberDate(計算出來的是N01有Error) 2020-02-17_12:23:33
			--手動計算玩家算出來的是N01處理  2020-02-17_16:41:44 
			UPDATE srl
			 SET srl.wHasUpdate = 'Y',
				srl.wAccountType_Cal = sc.UpToAccountType,
				srl.wAccountType_New = sc.UpToAccountType,
				srl.wLevelDate_Cal =  sc.UpToLevelDate,
				srl.wLevelDate_New = sc.UpToLevelDate,
				srl.wMemberDate_Cal = sc.UpToMemberDate,
				srl.wMemberDate_New = sc.UpToMemberDate,
				srl.wSysRemark = CONCAT(srl.wSysRemark, N'#CG1093# UpType=KEEP wIsFmExpired=Y G01過期, 並且計算出來是N01, 則更新 ')
			FROM #sRtnList AS srl
			INNER JOIN  #sCalRollingUp_CalAcct AS sc ON srl.wAgentCodeIn = sc.AgentCodeIn AND  RsIsMain = 'Y' AND RecIsUpMaxLevel = 'Y'
			WHERE srl.wRuleGroup = 'GAMBLER' AND ((srl.wIsFmExpired = 'Y' AND srl.wAccountType_Org = 'G01') OR srl.wIsFmChangeRuleGroup = 'Y' OR @pIsFmManualRecal = 'Y')  AND srl.wAccountType_New = '' AND sc.UpToAccountType = 'N01'

		--(ISNULL(@pIsFmManualRecal,'') = 'Y' OR sgl.wIsFmExpired = 'Y')
		--根據CheckIn 計算
		--需要強制重新計算的: 重新計算/改身份/過期/第一次RUN
		IF @pTestModel = 5
		BEGIN
			SELECT '##sRtnList',*  FROM #sRtnList AS srl 
		END
	END
	------------END ***Part05 V4.3***  Calculation計算玩家要升級, 保留身份, 還是不升級------------------------------------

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
			•A數、B數（只計菲律賓+西港再除以2）、即出數(不包已即出數)本戶連下線轉碼
			轉碼數看: 本月, 然後按照最後一次達標的月份去延伸他的會籍日期&層級日期    < 這個動作是每天更新的


			OP#36096 FEATURE [新會籍] 澳洲場館的負轉碼數不計算在會籍

			--用於Check 轉碼
			SELECT *  FROM SUNERP.dbo.AgentAccTypeUpDownRule aatudr WHERE aatudr.RuleGroup = 'AGENT' AND aatudr.RuleCheckType = 'MONTH_ROLLING_WITH_DOWNLINE'
			--用於轉碼天數 
			SELECT *  FROM SUNERP.dbo.AgentAccTypeUpDownRule aatudr WHERE aatudr.RuleGroup = 'AGENT' AND aatudr.RuleCheckType = 'THIS_MONTH_ROLLING_DAY'
		*/
		PRINT('Part06')
		--因爲澳洲場館的負轉碼數不計算在會籍, 所以要分開算.
		CREATE TABLE  #sAgentRollingListByType (
			wAgentCodeIn	VARCHAR(14),
			wLocationType	VARCHAR(15),--all_ex_aust/aust01
			wYearMth		VARCHAR(6),---因爲是按月算, 所以要區分月
			wAccountType	VARCHAR(10),		
			wRollingAmtHKD		NUMERIC(22,4)
		);

		--SELECT '#sAgentList',*  FROM #sAgentList
		--尊盈(Agent) 取得本戶連下線月轉碼(本月), 尊盈只算本月(舊賬不算,不用向前推)
		--OP#36096.P1. 澳洲兩個場館( "墨爾本皇冠" 和 "悉尼星億" )改為從eRollTranDtl取, 原本其他場館用mAgentBalRollingMonth計
		;WITH cteAgentRollingList AS (
			SELECT 
				ma.wAgentCodeIn,
				syml.wYearMth,
				ma.wAccountType,
				--2019-10-29_16:11:42  計算轉碼數那個LOGIC,拿走整個FOREIGN ROLLING, 不算海外單的轉碼
				--OP#36675 Exclude Program Rolling(/本金/輸嬴數)
				SUM(ISNULL(mabrm.wRollingAPlayHKD_WithoutInstant - mabrm.wProgramRollingAPlayHKD, 0) + ISNULL(IIF(sbpcl.wCageCodeIn IS NOT NULL,(mabrm.wRollingBPlayHKD_WithoutInstant - mabrm.wProgramRollingBPlayHKD) / 2, 0), 0)) AS wRollingInHKD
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
		   LEFT JOIN #sAustCompList_Cal AS sacl ON sacl.wCageCodeIn = mabrm.wCageCodeIn
		   WHERE sacl.wCageCodeIn IS NULL --mAgentBalRollingMonth 排除澳洲場館, 改為從eRollTranDtl取 
			GROUP BY
				ma.wAgentCodeIn, ma.wAccountType, syml.wYearMth
		)
		--排除澳洲場館的轉碼數
		INSERT INTO #sAgentRollingListByType(wAgentCodeIn, wLocationType, wYearMth, wAccountType, wRollingAmtHKD)
			SELECT carl.wAgentCodeIn, 'all_ex_aust',carl.wYearMth, carl.wAccountType, carl.wRollingInHKD  
				FROM cteAgentRollingList carl
				ORDER BY carl.wAgentCodeIn, carl.wYearMth

		--澳洲轉碼
		--OP#36096.P2. 澳洲兩個場館( "墨爾本皇冠" 和 "悉尼星億" ) eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
		;WITH cteRollingAust AS (
			SELECT al.wAgentCodeIn, ma.wAccountType, ertd.RowID, ertd.wCompNo, ertd.wCageCodeIn, ertd.wTranNo, ertd.wSeqNo, ertd.wDate, ertd.wShift, ertd.wPeriodCodeIn, ertd.wRollDateTime, ertd.wCashType, 
					ertd.wRolling, ertd.wDailyBal, ertd.wMthBal, ertd.wRemark, ertd.wSetType, ertd.wUpdBy, ertd.wUpdDt, ertd.wPrtPage, ertd.wPrtRow, ertd.wRollTranBal, ertd.wIOURefNo, 
					ertd.wSettleInstantTranNo, ertd.wYear, ertd.wMonth, ertd.wCageDailyBal, ertd.wCageMthBal, ertd.wCurrCode, ertd.wFxRate, ertd.wIsMthInterestRoll, 
					ertd.wIsLocalCapital, ertd.wAuthBy, ertd.wFxRateChip, ertd.wRollingHKD, ertd.wTelbSessionID, ertd.wRollSource, ertd.wGuid, ertd.wArchive, ertd.wSettleCurrCode, ertd.wSettleInstantRefNo
				FROM #sAgentList al
				INNER JOIN #sYearMthList syml ON syml.wMthCount <= 0
				INNER JOIN  Rollsmary.dbo.mAgent AS ma ON ma.wAgentCodeIn = al.wAgentCodeIn
				INNER JOIN  Rollsmary.dbo.mAgentLevel AS mal ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn 	AND (mal.wEffectYearMth <= syml.wYearMth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= syml.wYearMth))
				INNER JOIN  Rollsmary.dbo.eRollTranDtl AS ertd ON ertd.wAgentCodeIn = mal.wAgentCodeIn AND ertd.wYear + ertd.wMonth = syml.wYearMth --當月
				INNER JOIN  #sAustCompList_Cal AS sacl ON sacl.wCageCodeIn = ertd.wCageCodeIn
				WHERE NOT(ISNULL(ertd.wSetType,'') = 'KEY'  AND ertd.wRolling < 0) --eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
		),cteAllRollTranUpdShowType AS (
			SELECT wShowType = (CASE WHEN ert.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE ert.wShowType END), 
						wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode 
					FROM Rollsmary.dbo.eRollTran AS ert
					LEFT JOIN #TelebetTranAPlayBEX_Cal AS ttapb ON wTelbSessionID = ttapb.AdmissionID
		), cteRollingAustTranDtl AS ( --澳洲只計A數
			SELECT  srtd.RowID, srtd.wTranNo, srtd.wAgentCodeIn,srtd.wAccountType, srtd.wDate, srtd.wCompNo, srtd.wCageCodeIn,
						wYearMth = srtd.wYear + srtd.wMonth, srtd.wRollDateTime,
						wRollingAPlayHKD_WithoutInstant = (CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN IIF(ISNULL(srtd.wSettleInstantTranNo, '') <> '', 0, srtd.wRolling * srtd.wFxRate * srtd.wFxRateChip) ELSE 0 END)	
			FROM cteRollingAust AS srtd 
			INNER JOIN cteAllRollTranUpdShowType rt ON rt.wTranNo = srtd.wTranNo 
		)
		INSERT INTO #sAgentRollingListByType(wAgentCodeIn, wLocationType, wYearMth, wAccountType, wRollingAmtHKD)
			SELECT cratd.wAgentCodeIn, 'aust01', cratd.wYearMth, cratd.wAccountType, SUM(cratd.wRollingAPlayHKD_WithoutInstant)
				FROM cteRollingAustTranDtl cratd
				GROUP BY cratd.wAgentCodeIn, cratd.wYearMth, cratd.wAccountType

		IF @pTestModel = 20
		BEGIN
			SELECT '###sAgentRollingListByType',* FROM #sAgentRollingListByType
		END


		--所有場館(除澳洲) +  澳洲場館
		INSERT INTO #sAgentRollingList(wAgentCodeIn, wYearMth, wAccountType, wRollingAmtHKD)
			SELECT sarl.wAgentCodeIn, sarl.wYearMth, sarl.wAccountType, SUM(sarl.wRollingAmtHKD)  
				FROM #sAgentRollingListByType sarl
				GROUP BY sarl.wAgentCodeIn, sarl.wYearMth, sarl.wAccountType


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
			--OP#36675 Exclude Program Rolling(/本金/輸嬴數)
			WHERE (ISNULL(mabrm.wRollingAPlayHKD_WithoutInstant - mabrm.wProgramRollingAPlayHKD, 0) + ISNULL((mabrm.wRollingBPlayHKD_WithoutInstant - mabrm.wProgramRollingBPlayHKD) / 2, 0)) > 0 --2019-10-29_16:11:42  計算轉碼數那個LOGIC,拿走整個FOREIGN ROLLING, 不算海外單的轉碼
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

		IF @pTestModel = 1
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
					aatudr.RollingUpAmt10K * @s10K  AS wRollingUpAmt_Month_Rule, 
					wRuleGradeRank = RANK () OVER ( PARTITION BY sarl.wAgentCodeIn
													ORDER BY aatudr.RuleGade DESC,sarl.wYearMth DESC,sarl.wRollingAmtHKD DESC)  
				FROM #sAgentRollingList sarl
					INNER JOIN  SUNERP.dbo.AgentAccTypeUpDownRule aatudr ON aatudr.RuleGroup = 'AGENT' AND aatudr.RuleCheckType = 'MONTH_ROLLING_WITH_DOWNLINE' AND  sarl.wRollingAmtHKD >= aatudr.RollingUpAmt10K * @s10K 
					LEFT JOIN  #sAgentIOUOverDayList AS saiodl ON sarl.wAgentCodeIn = saiodl.AgentCodeIn AND saiodl.IsIOUOverDayInRule = 'N'
					WHERE @pCalVersion <> 'V4.3' OR  saiodl.AgentCodeIn IS NULL OR aatudr.AccountType <> 'A04' --OP#35026 12月31 8:00生效
		)
		--計算本月最高的層級
		INSERT INTO #sAgentRollingInRule(wAgentCodeIn, wYearMth, wRuleGade, wAccountType_Cal, wRuleCheckType, wRuleRid, wRollingUpAmt_Month_Rule)
			SELECT carlr.wAgentCodeIn, carlr.wYearMth,  carlr.wRuleGade, carlr.wAccountType_Cal, carlr.wRuleCheckType, carlr.wRuleRid, carlr.wRollingUpAmt_Month_Rule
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
				AND ert.wProgramCentreRID IS NULL --OP#36675 Exclude Program Rolling(/本金/輸嬴數)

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


		--Agent wRollingMaxDate
			--UPDATE srl
			--	SET  srl.wRollingMaxDate  = CAST(chkIn.wYearMth + '01' AS DATE)
			--FROM #sRtnList srl
			--INNER JOIN #sAgentCheckInList AS chkIn ON srl.wAgentCodeIn = chkIn.wAgentCodeIn AND chkIn.wRuleGroup = 'AGENT'
			--WHERE  srl.wRuleGroup = 'AGENT' 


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
			SELECT sacil.AgentCodeIn AS wAgentCodeIn, sacil.YearMth AS wYearMth, aatudr.RuleGade AS wRuleGade, aatudr.AccountType AS wAccountType_Cal,aatudr.RowID AS wRuleRid,aatudr.RuleCheckType AS wRuleCheckType
				FROM #sCheckInList_CalAcct AS  sacil
				INNER JOIN  #sRtnList AS r	ON r.wRuleGroup IN('AGENT') AND sacil.AgentCodeIn = r.wAgentCodeIn
				INNER JOIN SUNERP.dbo.AgentAccTypeUpDownRule aatudr ON   aatudr.RuleGroup  = 'AGENT' AND aatudr.RuleCheckType = 'CHECKIN'
		)
		INSERT INTO #sAgentRollingInRule(wAgentCodeIn, wYearMth, wRuleGade, wAccountType_Cal, wRuleCheckType, wRuleRid)		
		SELECT cci.wAgentCodeIn, cci.wYearMth, cci.wRuleGade, cci.wAccountType_Cal,cci.wRuleCheckType, cci.wRuleRid  FROM cteCheckIn cci

		;WITH cteAgentRollingInRule AS (
			SELECT sarir.wAgentCodeIn, sarir.wYearMth, sarir.wRuleGade AS wRuleGade_Cal, sarir.wAccountType_Cal, sarir.wRuleCheckType, sarir.wRuleRid, sarir.wRollingUpAmt_Month_Rule, sarir.wRollingDay_In_Cal,
				wRuleGradeRank = RANK () OVER ( PARTITION BY sarir.wAgentCodeIn
												ORDER BY sarir.wRuleGade DESC,sarir.wYearMth DESC,sarir.wRuleCheckType DESC)  	
				FROM #sAgentRollingInRule sarir

		)
		--更新AgentRule
		UPDATE r
			SET r.wRuleCheckType_Cal = carir.wRuleCheckType,
				r.wYearMth_Cal = carir.wYearMth,
				r.wAccountType_Cal = carir.wAccountType_Cal,
				r.wRollingUpAmt_Month_Rule = carir.wRollingUpAmt_Month_Rule,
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
		•A數、B數（只計菲律賓+西港再除以2）、即出數(不包已即出數)、本戶連下線轉碼

		轉碼數看: 當月
		更新 : (2019/09/03) 當股本有變動的時候, 即時update 他的身份.

		OP#36096 FEATURE [新會籍] 澳洲場館的負轉碼數不計算在會籍
	*/
		PRINT('Part07')
		
		IF @pTestModel = 1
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

	 ---- 2019-12-09_09:43:26 [信貸] 欠M label logic 更新(新會籍參考的是 [spq].[GetAgentCreditLabel] ,用到了dbo.fnGetDirectCreditAccAgentList這個, 要相應更新)
	 ----直接授信, 2019-12-06_19:07:24 參考 [spq].[GetAgentCreditLabel] ,用到了dbo.fnGetDirectCreditAccAgentList
	 DECLARE @sShareAgentCodeIn VARCHAR(14) = '',
		      @sCntShareAgent INT = 0;

	SELECT @sCntShareAgent =  COUNT(1) FROM #sShareNonBadDebtLst;
	 IF @sCntShareAgent = 1
	 BEGIN
		SELECT TOP 1 @sShareAgentCodeIn = wAgentCodeIn FROM #sShareNonBadDebtLst
	 END

	 IF @sCntShareAgent > 0
	 BEGIN
		 INSERT INTO #sShareMarkerDownLineAgent(wAgentCodeIn, wLvlAgentCodeIn)
			SELECT dcl.wAgentCodeIn,dcl.wLvlAgentCodeIn 
				FROM dbo.fnGetDirectCreditAccAgentList(IIF(@sCntShareAgent > 1 ,'',@sShareAgentCodeIn), IIF(@sCntShareAgent  > 1,'Y','N'))  dcl
				INNER JOIN #sShareNonBadDebtLst snbdl ON dcl.wLvlAgentCodeIn = snbdl.wAgentCodeIn
	END

	/*
	 IF 1 = 2 --直接授信舊版已經不用, 暫保留 2019-12-06_19:07:17
	 BEGIN 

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
	END
	*/
	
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
	  --OP#36096.P1. 澳洲兩個場館( "墨爾本皇冠" 和 "悉尼星億" )改為從eRollTranDtl取, 原本其他場館用mAgentBalRollingMonth計
		;WITH cteAgentRollingList AS (
			SELECT 
				ma.wAgentCodeIn,
				syml.wYearMth,
				ma.wAccountType AS wAccountType_Org,
				--2019-10-29_16:11:42  計算轉碼數那個LOGIC,拿走整個FOREIGN ROLLING, 不算海外單的轉碼
				--OP#36675 Exclude Program Rolling(/本金/輸嬴數)
				SUM(ISNULL(mabrm.wRollingAPlayHKD_WithoutInstant - mabrm.wProgramRollingAPlayHKD, 0) + ISNULL(IIF(sbpcl.wCageCodeIn IS NOT NULL,(mabrm.wRollingBPlayHKD_WithoutInstant - mabrm.wProgramRollingBPlayHKD) / 2, 0), 0)) AS wRollingInHKD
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
			LEFT JOIN #sAustCompList_Cal AS sacl ON sacl.wCageCodeIn = mabrm.wCageCodeIn
			WHERE sacl.wCageCodeIn IS NULL  --OP#36096 mAgentBalRollingMonth 排除澳洲場館, 改為從eRollTranDtl取 
			GROUP BY
				ma.wAgentCodeIn, ma.wAccountType, syml.wYearMth
		)
		--會籍場館(除澳洲)轉碼(從mAgentBalRollingMonth取)
		INSERT INTO #sShareRollingList_LocationType(wAgentCodeIn, wLocationType, wYearMth, wAccountType_Org, wRollingAmtHKD)
			SELECT carl.wAgentCodeIn, 'all_ex_aust', carl.wYearMth, carl.wAccountType_Org, carl.wRollingInHKD  
				FROM cteAgentRollingList carl
				ORDER BY carl.wAgentCodeIn, carl.wYearMth;

		
		--澳洲轉碼
		--OP#36096.P2. 澳洲兩個場館( "墨爾本皇冠" 和 "悉尼星億" ) eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
		;WITH cteRollingAust AS (
			SELECT al.wAgentCodeIn, ma.wAccountType, ertd.RowID, ertd.wCompNo, ertd.wCageCodeIn, ertd.wTranNo, ertd.wSeqNo, ertd.wDate, ertd.wShift, ertd.wPeriodCodeIn, ertd.wRollDateTime, ertd.wCashType, 
					ertd.wRolling, ertd.wDailyBal, ertd.wMthBal, ertd.wRemark, ertd.wSetType, ertd.wUpdBy, ertd.wUpdDt, ertd.wPrtPage, ertd.wPrtRow, ertd.wRollTranBal, ertd.wIOURefNo, 
					ertd.wSettleInstantTranNo, ertd.wYear, ertd.wMonth, ertd.wCageDailyBal, ertd.wCageMthBal, ertd.wCurrCode, ertd.wFxRate, ertd.wIsMthInterestRoll, 
					ertd.wIsLocalCapital, ertd.wAuthBy, ertd.wFxRateChip, ertd.wRollingHKD, ertd.wTelbSessionID, ertd.wRollSource, ertd.wGuid, ertd.wArchive, ertd.wSettleCurrCode, ertd.wSettleInstantRefNo
				FROM #sShareAgentList al
				INNER JOIN #sYearMthList syml ON syml.wMthCount <= 0
				INNER JOIN  Rollsmary.dbo.mAgent AS ma ON ma.wAgentCodeIn = al.wAgentCodeIn
				INNER JOIN  Rollsmary.dbo.mAgentLevel AS mal ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn 	AND (mal.wEffectYearMth <= syml.wYearMth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= syml.wYearMth))
				INNER JOIN  Rollsmary.dbo.eRollTranDtl AS ertd ON ertd.wAgentCodeIn = mal.wAgentCodeIn AND ertd.wYear + ertd.wMonth = syml.wYearMth --當月
				INNER JOIN  #sAustCompList_Cal AS sacl ON sacl.wCageCodeIn = ertd.wCageCodeIn
				WHERE NOT(ISNULL(ertd.wSetType,'') = 'KEY'  AND ertd.wRolling < 0) --eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
		),cteAllRollTranUpdShowType AS (
			SELECT wShowType = (CASE WHEN ert.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE ert.wShowType END), 
						wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode 
					FROM Rollsmary.dbo.eRollTran AS ert
					LEFT JOIN #TelebetTranAPlayBEX_Cal AS ttapb ON wTelbSessionID = ttapb.AdmissionID
		), cteRollingAustTranDtl AS ( --澳洲只計A數
			SELECT  srtd.RowID, srtd.wTranNo, srtd.wAgentCodeIn,srtd.wAccountType, srtd.wDate, srtd.wCompNo, srtd.wCageCodeIn,
						wYearMth = srtd.wYear + srtd.wMonth, srtd.wRollDateTime,
						wRollingAPlayHKD_WithoutInstant = (CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN IIF(ISNULL(srtd.wSettleInstantTranNo, '') <> '', 0, srtd.wRolling * srtd.wFxRate * srtd.wFxRateChip) ELSE 0 END)	
			FROM cteRollingAust AS srtd 
			INNER JOIN cteAllRollTranUpdShowType rt ON rt.wTranNo = srtd.wTranNo 
		)
		INSERT INTO #sShareRollingList_LocationType(wAgentCodeIn, wLocationType, wYearMth, wAccountType_Org, wRollingAmtHKD)
			SELECT cratd.wAgentCodeIn, 'aust01', cratd.wYearMth, cratd.wAccountType, SUM(cratd.wRollingAPlayHKD_WithoutInstant)
				FROM cteRollingAustTranDtl cratd
				GROUP BY cratd.wAgentCodeIn, cratd.wYearMth, cratd.wAccountType

					
		--所有會籍場館(除澳洲)轉碼(從mAgentBalRollingMonth取) +  澳洲場館轉碼(從eRollTranDtl取)
		INSERT INTO #sShareRollingList(wAgentCodeIn, wYearMth, wAccountType_Org, wRollingAmtHKD)
			SELECT ssrl.wAgentCodeIn, ssrl.wYearMth,ssrl.wAccountType_Org, SUM(ssrl.wRollingAmtHKD)
				FROM #sShareRollingList_LocationType AS ssrl
				GROUP BY ssrl.wAgentCodeIn, ssrl.wYearMth,ssrl.wAccountType_Org

		IF @pTestModel = 20
		BEGIN
			SELECT '####sShareRollingList_LocationType',* FROM #sShareRollingList_LocationType
			SELECT '###sShareRollingList',* FROM #sShareRollingList
		END

		--Agent wRollingMaxDate
		--UPDATE srl
		--		SET  srl.wRollingMaxDate  = CAST(chkIn.wYearMth + '01' AS DATE)
		--	FROM #sRtnList srl
		--	INNER JOIN #sShareRollingList AS chkIn ON srl.wAgentCodeIn = chkIn.wAgentCodeIn 
		--	WHERE  srl.wRuleGroup = 'SHARE' 

		IF @pTestModel = 1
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
					aatudr.RollingUpAmt10K * @s10K AS wRollingUpAmt_Month_Rule,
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
					csjr.wRollingUpAmt_Month_Rule,
					csjr.wIOUOverDay_In_Cal,
					wRuleGradeRank = RANK () OVER ( PARTITION BY csjr.wAgentCodeIn
												ORDER BY csjr.wRuleGade DESC, csjr.wYearMth DESC, csjr.wRollingAmtHKD DESC,csjr.wIOUOverDay DESC)  
				FROM cteShareJoinRule csjr
				WHERE csjr.wIsRollingInRule = 'Y'  AND csjr.wIsIOUOverDayInRule = 'Y' 
		)
		--股東中的Rule
		INSERT INTO #sShareRollingInRule(wAgentCodeIn, wYearMth, wAccountType_Org, wRollingAmtHKD, wIOUOverDay, wRuleGade_Cal, wAccountType_Cal, wRuleRid_Cal, wRuleCheckType_Cal,wRollingUpAmt_Month_Rule,wIOUOverDay_In_Cal)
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
				 r.wRollingUpAmt_Month_Rule = ssri.wRollingUpAmt_Month_Rule,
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

	------------***Part08 V4.3***  根據上面算出來玩家, Agent,股東的信息, 計算最終是要升級, 保留身份, 還是不升級--------
	BEGIN
		UPDATE srl
			SET srl.wRuleGade_Org = SUNERP.dbo.fnGetAcctTypeRuleGadeByGroupV4(srl.wRuleGroup,srl.wAccountType_Org),
			     srl.wRuleGade_Cal = SUNERP.dbo.fnGetAcctTypeRuleGadeByGroupV4(srl.wRuleGroup,srl.wAccountType_Cal),
				 srl.wRuleGade_New = SUNERP.dbo.fnGetAcctTypeRuleGadeByGroupV4(srl.wRuleGroup,srl.wAccountType_New)			
			FROM #sRtnList AS srl


	END
	------------***Part08 V4.3***  根據上面算出來玩家, Agent,股東的信息, 計算最終是要升級, 保留身份, 還是不升級--------

	------------***Part08***  根據上面算出來玩家, Agent,股東的信息, 計算最終是要升級, 保留身份, 還是不升級--------
	BEGIN
		--重要,首次運行時, 只要Check到層級/日期不一致(wAccountType_Cal <> wAccountType_Org, wMemberDate_Cal <> wMemberDate_Org, wLevelDate_Cal <> wLevelDate_Org),就會強制Update,這一個會放到後面,以免被Replace

		UPDATE srl
		   SET srl.wRuleGade_New = wRuleGade_Org,
		   srl.wLevelDate_New = wLevelDate_Org,
		   srl.wMemberDate_New = wMemberDate_Org,
		   srl.wAccountType_New = wAccountType_Org
			FROM #sRtnList AS srl
			WHERE srl.wAccountType_New  IS NULL


	  IF @pTestModel = 7
	  BEGIN
			SELECT '#sRtnList wRsIsThisMonthNearlyDown',* FROM #sRtnList   WHERE wRsIsThisMonthNearlyDown = 'Y';
	  END
	  	  IF @pTestModel = 7
	  BEGIN
			SELECT '#sRtnList wRsIsThisMonthNearlyDown',SUNERP.dbo.fnGetAccountTypeFmToGradeUpRankV4(wRuleGroup,wAccountType_Org,wAccountType_New) AS UpRank,@pDate AS pDate, * FROM #sRtnList ;
	  END

	   --2020-01-14_17:11:25 特別處理即將過期的sms
	   IF @pIsLimitThisMonthNearlyDown = 'Y'
	   BEGIN
			UPDATE r
				SET r.wLevelDate_New = r.wLevelDate_Cal,
					r.wMemberDate_New = r.wMemberDate_Cal,
					r.wAccountType_New = r.wAccountType_Cal
				FROM #sRtnList r
				WHERE r.wRuleGroup = 'GAMBLER' AND CAST(r.wLevelDate_Org AS DATE) = @sThisMonthLastDay AND r.wHasUpdate = 'N'

	   END

		--玩家Part05已經特別Handle, 計算是否需要升降級不用Handle GAMBLER
	   --Agent 默認, 尊華N01, 沒有符合規則的戶口, 默認是N01
	   UPDATE  srl
		SET srl.wAccountType_Cal = aatudr.AccountType,
		    srl.wAccountTypeGroup_Cal = LEFT(aatudr.AccountType,1), 
			srl.wRuleCheckType_Cal = aatudr.RuleCheckType,
			srl.wRuleGade_Cal = SUNERP.dbo.fnGetAcctTypeRuleGadeByGroupV4(srl.wRuleGroup,aatudr.AccountType),
			srl.wNewRuleRid = aatudr.RowID,
			srl.wYearMth_Cal = @sCurYearMth_YearMthList,
			srl.wMemberDate_Cal = dbo.fnGetAcctLevelMemberDateTime(@sCurDateTime, NULL, aatudr.MemberDateAddMonth, DEFAULT),
			srl.wLevelDate_Cal = dbo.fnGetAcctLevelMemberDateTime(@sCurDateTime,NULL, aatudr.MemberDateAddMonth, DEFAULT),
			srl.wRollingUpAmt_Month_Rule = aatudr.RollingUpAmt10K ,
			srl.wRollingUpAmt_OneGame_Rule = aatudr.RollingUpAmt10K,
			srl.wRollingDay_In_Cal = aatudr.RollingDay,
			srl.wIOUOverDay_In_Cal = aatudr.MarkerNoReturnDay
		 FROM #sRtnList AS srl
		 INNER JOIN SUNERP.dbo.AgentAccTypeUpDownRule AS aatudr ON aatudr.RuleGroup = 'D_GAMBLER_AGENT'
		 WHERE ISNULL(srl.wAccountType_Cal,'') = '' AND srl.wRuleGroup IN('AGENT');

		--股東默認
	   UPDATE  srl
		SET srl.wAccountType_Cal = aatudr.AccountType,
		    srl.wAccountTypeGroup_Cal = LEFT(aatudr.AccountType,1),
			srl.wRuleCheckType_Cal = aatudr.RuleCheckType,
			srl.wRuleGade_Cal = SUNERP.dbo.fnGetAcctTypeRuleGadeByGroupV4(srl.wRuleGroup,aatudr.AccountType),
			srl.wNewRuleRid = aatudr.RowID,
			srl.wYearMth_Cal = @sCurYearMth_YearMthList,
			srl.wMemberDate_Cal = dbo.fnGetAcctLevelMemberDateTime(@sCurDateTime, NULL, aatudr.MemberDateAddMonth, DEFAULT),
			srl.wLevelDate_Cal = dbo.fnGetAcctLevelMemberDateTime(@sCurDateTime,NULL, aatudr.MemberDateAddMonth, DEFAULT),
			srl.wRollingUpAmt_Month_Rule = aatudr.RollingUpAmt10K ,
			srl.wRollingUpAmt_OneGame_Rule = aatudr.RollingUpAmt10K ,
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
			srl.wRuleGade_Cal = SUNERP.dbo.fnGetAcctTypeRuleGadeByGroupV4(srl.wRuleGroup,aatudr.AccountType),
			srl.wNewRuleRid = aatudr.RowID,
			srl.wYearMth_Cal = @sCurYearMth_YearMthList,
			srl.wMemberDate_Cal = dbo.fnGetAcctLevelMemberDateTime(@sCurDateTime, NULL, aatudr.MemberDateAddMonth, DEFAULT),
			srl.wLevelDate_Cal = dbo.fnGetAcctLevelMemberDateTime(@sCurDateTime,NULL, aatudr.MemberDateAddMonth, DEFAULT),
			srl.wRollingUpAmt_Month_Rule = aatudr.RollingUpAmt10K ,
			srl.wRollingUpAmt_OneGame_Rule = aatudr.RollingUpAmt10K ,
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
				 AND r.wRuleGroup NOT IN('GAMBLER') ---玩家Part05已經特別Handle
	 
	 	
		--股東, 不是S01/S02
		 UPDATE r
			SET r.wAccountType_New = r.wAccountType_Cal,
				r.wMemberDate_New = r.wMemberDate_Cal,
				r.wLevelDate_New = r.wLevelDate_Cal,
				r.wAccountTypeGroup_New = r.wAccountTypeGroup_Cal,
				r.wRuleGade_New = r.wRuleGade_Cal,
				r.wHasUpdate = 'Y'
			FROM #sRtnList r
			WHERE r.wRuleGroup  IN('SHARE') AND r.wAccountType_Org NOT IN('S01','S02')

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
				 AND r.wRuleGroup NOT IN('GAMBLER') ---玩家Part05已經特別Handle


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
				 AND r.wRuleGroup NOT IN('GAMBLER') ---玩家Part05已經特別Handle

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
			AND r.wRuleGroup NOT IN('GAMBLER') ---玩家Part05已經特別Handle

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
				AND  r.wAccountType_Cal IS NOT NULL AND (r.wAccountTypeGroup_Org = r.wAccountTypeGroup_Cal OR r.wAccountTypeGroup_Cal = 'N') AND ISNULL(r.wRuleGade_Cal,0) < ISNULL(r.wRuleGade_Org,0)
				 AND r.wRuleGroup NOT IN('GAMBLER') ---玩家Part05已經特別Handle

  		--層級過期 , 要重新 計算 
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
			WHERE r.wRuleGroup IN('AGENT','SHARE') AND r.wIsFmKeepUpdAccType = 'Y'



		--尊悅 & 尊盈 的會籍日期, 每次都要更新(不管升級或降級), 用最近CheckIn的wYearMth去算, 如果不一樣, 就要更新(最後特別處理)
		UPDATE r
			 SET r.wMemberDate_New = r.wMemberDate_Cal,
				 r.wIsNeedRefreshDate = 'Y',
				 r.wHasUpdate = 'Y'
			FROM #sRtnList r
			WHERE r.wYearMth_CheckIn IS NOT NULL AND (r.wMemberDate_Org IS NULL OR r.wMemberDate_New <> r.wMemberDate_Org)
			 AND r.wRuleGroup NOT IN('GAMBLER') ---玩家Part05已經特別Handle


	   --重要,首次運行時, 只要Check到層級/日期不一致(wAccountType_Cal <> wAccountType_Org, wMemberDate_Cal <> wMemberDate_Org, wLevelDate_Cal <> wLevelDate_Org),就會強制Update
	   IF @pIsFirstRun = 'Y'
	   BEGIN
	      --首次運行
		  PRINT(N'首次運行')

		  ;WITH cteRtnList AS (
			 SELECT *
				FROM   #sRtnList r
				WHERE r.wRuleGroup NOT IN('GAMBLER') ---玩家Part05已經特別Handle
		  )
		  UPDATE r
			 SET r.wAccountType_New = r.wAccountType_Cal,
				r.wMemberDate_New = r.wMemberDate_Cal,
				r.wLevelDate_New = r.wLevelDate_Cal,
				r.wAccountTypeGroup_New = r.wAccountTypeGroup_Cal,
				r.wRuleGade_New = r.wRuleGade_Cal,
				r.wHasUpdate = IIF(r.wAccountType_Org <> r.wAccountType_Cal OR r.wMemberDate_Org IS NULL OR r.wLevelDate_Org IS NULL OR  r.wMemberDate_Org <> r.wMemberDate_Cal OR r.wLevelDate_Org <> r.wLevelDate_Cal, 'Y', 'N'),
				r.wIsNeedUpDown = IIF(r.wAccountType_Org <> r.wAccountType_Cal, 'Y','N'),
				r.wIsNeedRefreshDate = IIF(r.wMemberDate_Org IS NULL OR r.wLevelDate_Org IS NULL OR r.wMemberDate_Org <> r.wMemberDate_Cal OR r.wLevelDate_Org <> r.wLevelDate_Cal, 'Y', 'N')
		  FROM cteRtnList r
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
			 WHERE r.wHasUpdate = 'N' AND  r.wRuleGroup NOT IN('GAMBLER') ---玩家Part05已經特別Handle


			 
		--本月即將過期
		UPDATE srl
			 SET srl.wRsIsThisMonthNearlyDown = 'Y'
			FROM #sRtnList AS srl
			WHERE ISNULL(srl.wIsFmChangeRuleGroup, 'N') = 'N' AND ISNULL(srl.wIsFmExpired,'N') = 'N' AND
				SUNERP.dbo.fnGetAccountTypeFmToGradeUpRankV4(wRuleGroup,wAccountType_Org,wAccountType_New) =  0 AND ((CONVERT(DATE,wMemberDate_New) <= EOMONTH(@pDate) OR  CONVERT(DATE,wLevelDate_New) <= EOMONTH(@pDate))) --平級

		UPDATE srl
			 SET srl.wRsIsThisMonthNearlyDown = 'Y'
			FROM #sRtnList AS srl
			WHERE ISNULL(srl.wIsFmChangeRuleGroup, 'N') = 'N' AND ISNULL(srl.wIsFmExpired,'N') = 'N' AND
				SUNERP.dbo.fnGetAccountTypeFmToGradeUpRankV4(wRuleGroup,wAccountType_Org,wAccountType_New) =  -1 --降級


		--計算一些值,e.g.wComingDegradeDay
		UPDATE  r
			 SET r.wComingDegradeDay = DATEDIFF(DAY, @sCurDateTime,IIF(r.wMemberDate_Org > r.wLevelDate_Org, r.wLevelDate_Org, r.wMemberDate_Org))
			 FROM #sRtnList r
			 WHERE  DATEDIFF(DAY, @sCurDateTime,IIF(r.wMemberDate_Org > r.wLevelDate_Org, r.wLevelDate_Org, r.wMemberDate_Org)) > 0 ;

		--計算升級需要的月轉碼
		UPDATE srl
			SET srl.wMoreRollingAmtHKD_ToNextGade = (satr.RollingUpAmt  - srl.wRollingAmtHKD_Month)
		--SELECT srl.wRollingAmtHKD_Month,aatudr.RollingUpAmt10K *  @s10K , (aatudr.RollingUpAmt10K *  @s10K  - srl.wRollingAmtHKD_Month) AS wMoreRollingAmtHKD_ToNextGade, srl.wAccountType_Cal, aatudr.AccountType
			FROM #sRtnList AS srl
			INNER JOIN #sAccTypeRule AS satr  ON srl.wRuleGroup = satr.RuleGroup AND 
					satr.RuleCheckType IN('MONTH_ROLLING','MONTH_ROLLING_WITH_DOWNLINE','ROLLING_WITH_DOWNLINE_IOU') AND srl.wRuleGade_Org + 1  = satr.AccountTypeRuleGade
			WHERE satr.RollingUpAmt  > srl.wRollingAmtHKD_Month AND srl.wRuleGade_Org + 1 > ISNULL(srl.wRuleGade_New,0);

	   IF @pTestModel = 11
	   BEGIN
			SELECT N'計算升級需要的月轉碼',wMoreRollingAmtHKD_ToNextGade = (satr.RollingUpAmt  - srl.wRollingAmtHKD_Month),
			satr.RollingUpAmt
		--SELECT srl.wRollingAmtHKD_Month,aatudr.RollingUpAmt10K *  @s10K , (aatudr.RollingUpAmt10K *  @s10K  - srl.wRollingAmtHKD_Month) AS wMoreRollingAmtHKD_ToNextGade, srl.wAccountType_Cal, aatudr.AccountType
			FROM #sRtnList AS srl
			INNER JOIN #sAccTypeRule AS satr  ON srl.wRuleGroup = satr.RuleGroup AND 
					satr.RuleCheckType IN('MONTH_ROLLING','MONTH_ROLLING_WITH_DOWNLINE','ROLLING_WITH_DOWNLINE_IOU') AND srl.wRuleGade_Org + 1  = satr.AccountTypeRuleGade
			WHERE satr.RollingUpAmt  > srl.wRollingAmtHKD_Month AND srl.wRuleGade_Org + 1 > ISNULL(srl.wRuleGade_New,0);
			SELECT srl.wRollingAmtHKD_Month,srl.wRuleGade_Org,srl.wRuleGade_New,srl.wRuleGroup ,* FROM #sRtnList AS srl
			SELECT * FROM #sAccTypeRule  --WHERE RuleCheckType IN('MONTH_ROLLING','MONTH_ROLLING_WITH_DOWNLINE','ROLLING_WITH_DOWNLINE_IOU')

	   END

		UPDATE srl
			SET srl.wNeedRollingAmtHKD_OneGame_ToNextGade = satr.RollingUpAmt
			FROM #sRtnList AS srl
			INNER JOIN #sAccTypeRule AS satr ON srl.wRuleGroup = satr.RuleGroup AND satr.RuleCheckType IN('ONE_GAME_ROLLING') AND srl.wRuleGade_Org + 1  = satr.AccountTypeRuleGade
			WHERE srl.wRuleGade_Org + 1 > ISNULL(srl.wRuleGade_New,0) ;

		UPDATE srl
			SET srl.wThisGameMoreRollingAmtHKD_ToNextGade =  
					IIF(srl.wNeedRollingAmtHKD_OneGame_ToNextGade IS NOT NULL AND ISNULL(srl.wMoreRollingAmtHKD_ToNextGade,0) > ISNULL(srl.wNeedRollingAmtHKD_OneGame_ToNextGade,0), 
						srl.wNeedRollingAmtHKD_OneGame_ToNextGade,srl.wMoreRollingAmtHKD_ToNextGade)
				FROM #sRtnList AS srl
				WHERE srl.wMoreRollingAmtHKD_ToNextGade IS NOT NULL OR srl.wNeedRollingAmtHKD_OneGame_ToNextGade IS NOT NULL

          --計算維持需要的月轉碼

		  --玩家升級/維持身份需要的轉碼金額不同, 但別的類型是一樣的.
		  	UPDATE srl
			SET srl.wRollingAmtHKD_Month_ExcludeUsed = wRollingAmtHKD_Month
			FROM #sRtnList AS srl
			WHERE srl.wRuleGroup NOT IN('GAMBLER')
			
	  		UPDATE srl
			SET srl.wMoreRollingAmtHKD_ToKeepGade = (satr.RollingUpAmt - ISNULL(srl.wRollingAmtHKD_Month_ExcludeUsed, 0))
			FROM #sRtnList AS srl
			INNER JOIN #sAccTypeRule AS satr ON srl.wRuleGroup = satr.RuleGroup AND 
					satr.RuleCheckType IN('MONTH_ROLLING','MONTH_ROLLING_WITH_DOWNLINE','ROLLING_WITH_DOWNLINE_IOU') AND srl.wRuleGade_Org   = satr.AccountTypeRuleGade
			WHERE satr.RollingUpAmt > ISNULL(srl.wRollingAmtHKD_Month_ExcludeUsed, 0)
				AND ISNULL(srl.wRsIsThisMonthNearlyDown,'') = 'Y'

			--WHERE aatudr.RollingUpAmt10K *  @s10K > ISNULL(srl.wRollingAmtHKD_Month, 0)
			--UPDATE srl
			--SET srl.wMoreRollingAmtHKD_ToKeepGade = (aatudr.RollingUpAmt10K *  @s10K - ISNULL(srl.wRollingAmtHKD_Month, 0))
			;WITH cteOneGame AS (
			  SELECT  srl.wAgentCodeIn, satr.RollingUpAmt AS wNeedRollingAmtHKD_OneGame_ToKeepGade	FROM #sRtnList AS srl
				INNER JOIN #sAccTypeRule AS satr ON srl.wRuleGroup = satr.RuleGroup AND 
						satr.RuleCheckType IN('ONE_GAME_ROLLING') AND srl.wRuleGade_Org   = satr.AccountTypeRuleGade
				WHERE satr.RollingUpAmt > ISNULL(srl.wRollingAmtHKD_OneGame, 0) 
			)
			UPDATE srl
				SET srl.wNeedRollingAmtHKD_OneGame_ToKeepGade = cog.wNeedRollingAmtHKD_OneGame_ToKeepGade
			FROM #sRtnList AS srl
			INNER JOIN  cteOneGame cog ON cog.wAgentCodeIn = srl.wAgentCodeIn
			INNER JOIN #sAccTypeRule AS satr ON srl.wRuleGroup = satr.RuleGroup AND 
					satr.RuleCheckType IN('MONTH_ROLLING') AND srl.wRuleGade_Org   = satr.AccountTypeRuleGade
			WHERE satr.RollingUpAmt > ISNULL(srl.wRollingAmtHKD_Month_ExcludeUsed, 0)
    			AND ISNULL(srl.wRsIsThisMonthNearlyDown,'') = 'Y';

			IF @pTestModel = 20
			BEGIN
					  SELECT  srl.wAgentCodeIn, satr.RollingUpAmt AS wNeedRollingAmtHKD_OneGame_ToKeepGade	FROM #sRtnList AS srl
				INNER JOIN #sAccTypeRule AS satr ON srl.wRuleGroup = satr.RuleGroup AND 
						satr.RuleCheckType IN('ONE_GAME_ROLLING') AND srl.wRuleGade_Org   = satr.AccountTypeRuleGade
				WHERE satr.RollingUpAmt > ISNULL(srl.wRollingAmtHKD_OneGame, 0) ;

				SELECT * FROM #sAccTypeRule AS satr WHERE satr.RuleCheckType IN('ONE_GAME_ROLLING') ;
				SELECT srl.wRuleGade_Org ,srl.wRollingAmtHKD_OneGame,* FROM  #sRtnList AS srl
			END

	END
	------------END ***Part08***  根據上面算出來玩家, Agent,股東的信息, 計算最終是要升級, 保留身份, 還是不升級--------

	--額外的 Handle, e.g.公司戶口
	BEGIN

		--公司戶口
		UPDATE
			srl
			SET	 srl.wAccountType_Cal = 'N01',
				 srl.wAccountType_New = 'N01',
				 srl.wMemberDate_Cal = @sLongTermDateTime,
				 srl.wMemberDate_New = @sLongTermDateTime,
				 srl.wLevelDate_Cal = @sLongTermDateTime,
				 srl.wLevelDate_New = @sLongTermDateTime,
				 srl.wHasUpdate = IIF(ISNULL(srl.wAccountType_Org, '') <> 'N01' OR ISNULL(srl.wLevelDate_Org,@sNullDateUseMinCompare) <> @sLongTermDateTime 
											OR ISNULL(srl.wMemberDate_Org,@sNullDateUseMinCompare) <> @sLongTermDateTime,'Y','N'),				
				 srl.wSysRemark = CONCAT(srl.wSysRemark, N',#CC301A 公司戶口N01')
			FROM #sRtnList AS srl
			WHERE srl.wRuleGroup = 'N01_COMP_ACC' 


		--新轉碼
		UPDATE
			srl
			SET	 srl.wAccountType_Cal = 'N01',
				 srl.wAccountType_New = 'N01',
				 srl.wMemberDate_Cal = @sLongTermDateTime,
				 srl.wMemberDate_New = @sLongTermDateTime,
				 srl.wLevelDate_Cal = @sLongTermDateTime,
				 srl.wLevelDate_New = @sLongTermDateTime,
				 srl.wHasUpdate = IIF(ISNULL(srl.wAccountType_Org, '') <> 'N01' OR ISNULL(srl.wLevelDate_Org,@sNullDateUseMinCompare) <> @sLongTermDateTime 
											OR ISNULL(srl.wMemberDate_Org,@sNullDateUseMinCompare) <> @sLongTermDateTime,'Y','N'),			
				 srl.wSysRemark = CONCAT(srl.wSysRemark, N',NEW_ROLLING')
			FROM #sRtnList AS srl
			WHERE srl.wRuleGroup = 'N01_NEWROLLING'

		--外線
		UPDATE
			srl
			SET	 srl.wAccountType_Cal = 'N01',
				 srl.wAccountType_New = 'N01',
				 srl.wMemberDate_Cal = @sLongTermDateTime,
				 srl.wMemberDate_New = @sLongTermDateTime,
				 srl.wLevelDate_Cal = @sLongTermDateTime,
				 srl.wLevelDate_New = @sLongTermDateTime,
				 srl.wHasUpdate = IIF(ISNULL(srl.wAccountType_Org, '') <> 'N01' OR ISNULL(srl.wLevelDate_Org,@sNullDateUseMinCompare) <> @sLongTermDateTime 
											OR ISNULL(srl.wMemberDate_Org,@sNullDateUseMinCompare) <> @sLongTermDateTime,'Y','N'),		
				 srl.wSysRemark = CONCAT(srl.wSysRemark, N',外線N01')
			FROM #sRtnList AS srl
			WHERE srl.wRuleGroup = 'N01_OTHER'


		--手動的, 先要按上次升級的AgentAccType.LastUpdUsedRollingDtTranV2Rid的wAccountTypeFm來算是否要升級
		--最後再更新回來
		IF @pIsFmManualRecal = 'Y'
		BEGIN
			UPDATE r
				SET r.wAccountType_Org =  ma.wAccountType,
					r.wRuleGade_Org = SUNERP.dbo.fnGetAcctTypeRuleGadeByGroupV4(r.wRuleGroup,ma.wAccountType)
				FROM #sRtnList r
				INNER JOIN #sGamblersList sgl ON r.wAgentCodeIn = sgl.wAgentCodeIn
				INNER JOIN Rollsmary.dbo.mAgent AS ma ON ma.wAgentCodeIn = r.wAgentCodeIn
				LEFT JOIN #sRuleGadeList_All srgl ON ma.wAccountType = srgl.wAccountType
				WHERE r.wRuleGroup = 'GAMBLER' AND ma.wAccountType <> r.wAccountType_Org
			
			UPDATE r
					SET r.wHasUpdate = 'N',
					r.wSysRemark = CONCAT(r.wSysRemark,N'層級不變, 不Update')
					FROM #sRtnList r
				WHERE r.wRuleGroup = 'GAMBLER' AND r.wHasUpdate = 'Y' AND r.wAccountType_Org = r.wAccountType_New 
						AND ISNULL(r.wMemberDate_Org,@sNullDateUseMinCompare) = r.wMemberDate_New AND ISNULL(r.wLevelDate_Org,@sNullDateUseMinCompare) = r.wLevelDate_New
		END
   --RuleGroup: GAMBLER 玩家/AGENT 代理/SHARE 股東/N01NEW_ROLLING 新轉碼/N01_OTHER 外線/N01_COMP_ACC 公司戶口/UN_STATUS_T 停用戶口/UN_GROUP 未分組
		--Check ruleGroup
		UPDATE r 
			SET r.wHasUpdate = 'Y',
				r.wAccountType_New = r.wAccountType_Cal,
				r.wMemberDate_New = r.wMemberDate_Cal,
				r.wLevelDate_New = r.wLevelDate_New
			FROM #sRtnList r
			WHERE r.wIsFmChangeRuleGroup = 'Y' AND wRuleGroup IN('GAMBLER')  AND   SUNERP.dbo.fnGetIsAccountTypeInRuleGroupV4(wRuleGroup,r.wAccountType_Cal) = 'Y'

		UPDATE r 
			SET r.wHasUpdate = 'Y',
				r.wAccountType_New = r.wAccountType_Cal,
				r.wMemberDate_New = r.wMemberDate_Cal,
				r.wLevelDate_New = r.wLevelDate_New
			FROM #sRtnList r
			WHERE r.wIsFmChangeRuleGroup = 'Y' AND wRuleGroup IN('AGENT') AND SUNERP.dbo.fnGetIsAccountTypeInRuleGroupV4(wRuleGroup,r.wAccountType_Cal) = 'Y'

		--Check ruleGroup
		UPDATE r 
			SET r.wHasUpdate = 'Y',
				r.wAccountType_New = r.wAccountType_Cal,
				r.wMemberDate_New = r.wMemberDate_Cal,
				r.wLevelDate_New = r.wLevelDate_New
			FROM #sRtnList r
			WHERE r.wIsFmChangeRuleGroup = 'Y' AND wRuleGroup IN('SHARE') AND SUNERP.dbo.fnGetIsAccountTypeInRuleGroupV4(wRuleGroup,r.wAccountType_Cal) = 'Y'

	END

	IF @pTestModel IN( 1,2)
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

	--只返回月底即將要降級的
	IF @pIsLimitThisMonthNearlyDown = 'Y'
	BEGIN
	   IF @pTestModel = 7
	   BEGIN
			SELECT '@pIsLimitThisMonthNearlyDown', wRollingMaxDate,EOMONTH(DATEADD(MONTH,-1,@pDate)), IIF(ISNULL(wRuleGroupOrg,'') <> ISNULL(wRuleGroup,''),'Y','N'), 
			IIF(CONVERT(DATE,wRollingMaxDate) <= EOMONTH(DATEADD(MONTH,-1,@pDate)),'Y','N'),
			wRsIsThisMonthNearlyDown, sunerp.dbo.fnGetAccountTypeFmToGradeUpRankV4(wRuleGroup,wAccountType_Org,wAccountType_New),* FROM #sRtnList
	   END
		DELETE #sRtnList WHERE wRsIsThisMonthNearlyDown = 'N'
		DELETE #sRtnList WHERE wRsIsThisMonthNearlyDown = 'Y' AND  ISNULL(wRuleGroupOrg,'') <> ISNULL(wRuleGroup,'')
		DELETE  #sRtnList WHERE wRsIsThisMonthNearlyDown = 'Y' AND sunerp.dbo.fnGetAccountTypeFmToGradeUpRankV4(wRuleGroup,wAccountType_Org,wAccountType_New) = 0 AND (CONVERT(DATE,wMemberDate_New) > EOMONTH(@pDate) AND  CONVERT(DATE,wLevelDate_New) > EOMONTH(@pDate))
		DELETE  #sRtnList WHERE wRsIsThisMonthNearlyDown = 'Y' AND sunerp.dbo.fnGetAccountTypeFmToGradeUpRankV4(wRuleGroup,wAccountType_Org,wAccountType_New) > 0 
	END

	--本月沒轉碼
	IF @pIsLimitThisMonthNoRolling = 'Y'
	BEGIN
		DELETE #sRtnList WHERE wRollingMaxDate IS NOT  NULL AND   CONVERT(DATE,wRollingMaxDate) > EOMONTH(DATEADD(MONTH,-1,@pDate))
	END

	--TestModel  OP#36096
	PRINT(CONCAT('@pTestModel=', @pTestModel))
	IF @pTestModel = 20
	BEGIN
		SELECT '###sAustCompList_Cal',*  FROM #sAustCompList_Cal AS saclc
	END

	
	--return
	IF @pUpdDataAction = ''
	BEGIN
		IF @pRtnResult = 'Y'
		BEGIN

			IF @sCountAgentParamIn = 1 AND  1  =  (SELECT COUNT(1) FROM #sRtnList) AND NOT EXISTS(SELECT 1 	FROM #sRtnList r WHERE    r.wRuleGroup IN('GAMBLER','AGENT','SHARE') )
			BEGIN
				DECLARE @sRtnStr NVARCHAR(max) = ''
				SELECT @sRtnStr = (
					SELECT r.wRuleGroup,r.wAgentCodeIn,r.wAccountType_New FROM #sRtnList r 
					FOR JSON PATH
				);
				PRINT(N'*******************不是SMS需要顯示的戶口N01*********************')
				PRINT(@sRtnStr);
				PRINT(N'*******************不是SMS需要顯示的戶口N01*********************')
			END
		--sms GAMBLER 玩家/AGENT 代理/SHARE 股東/
			SELECT r.wRowIndex, r.wAgentCodeIn, r.wDate, r.wAgentType, r.wRuleGroup, r.wYearMth, r.wHasUpdate, r.wIsNeedUpDown, r.wIsNeedRefreshDate, r.wRuleCheckType_Cal, r.wYearMth_Cal, 
				r.wAccountType_Org, r.wAccountType_Cal, r.wAccountType_New, r.wRollingAmtHKD_Month, r.wRollingAmtHKD_OneGame, r.wRollingDay, r.wIOUOverDay, wRollingAmtHKD_Month_In_Cal = r.wRollingUpAmt_Month_Rule, wRollingAmtHKD_OneGame_In_Cal = wRollingUpAmt_OneGame_Rule, 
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
				  AND r.wRuleGroup IN('GAMBLER','AGENT','SHARE')
		END
		ELSE 
		BEGIN
			SET @pResultJson = (
				SELECT r.wRowIndex, r.wAgentCodeIn, r.wDate, r.wAgentType, r.wRuleGroup, r.wYearMth, r.wHasUpdate, r.wIsNeedUpDown, r.wIsNeedRefreshDate, r.wRuleCheckType_Cal, r.wYearMth_Cal, 
						r.wAccountType_Org, r.wAccountType_Cal, r.wAccountType_New, r.wRollingAmtHKD_Month, r.wRollingAmtHKD_OneGame, r.wRollingDay, r.wIOUOverDay, wRollingAmtHKD_Month_In_Cal = r.wRollingUpAmt_Month_Rule, wRollingAmtHKD_OneGame_In_Cal = wRollingUpAmt_OneGame_Rule, 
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
						  AND r.wRuleGroup IN('GAMBLER','AGENT','SHARE')
				FOR JSON PATH
			);
		END
	END
	ELSE
    BEGIN
		IF @pRtnResult = 'Y'
		BEGIN
			SELECT r.wRowIndex, r.wAgentCodeIn, wSysRemark = LEFT(r.wSysRemark,1000), r.wDate, r.wAgentType, r.wRuleGroup, r.wYearMth, r.wHasUpdate, r.wIsNeedUpDown, r.wIsNeedRefreshDate, r.wRuleCheckType_Cal, r.wYearMth_Cal, 
					r.wAccountType_Org, r.wAccountType_Cal, r.wAccountType_New, r.wRollingAmtHKD_Month, r.wRollingAmtHKD_OneGame, r.wRollingDay, r.wIOUOverDay, r.wRollingUpAmt_Month_Rule, r.wRollingUpAmt_OneGame_Rule, 
					r.wRollingDay_In_Cal, r.wIOUOverDay_In_Cal, r.wMemberDate_Org, r.wMemberDate_Cal, r.wMemberDate_New, r.wLevelDate_Org, r.wLevelDate_Cal, r.wLevelDate_New, r.wAccountTypeGroup_Org, r.wAccountTypeGroup_AgentType, 
					r.wAccountTypeGroup_Cal, r.wAccountTypeGroup_New, r.wRuleGade_Org, r.wRuleGade_Cal, r.wRuleGade_New, r.wComingDegradeDay, r.wNeedRollingAmtHKD_OneGame_ToNextGade, r.wMoreRollingAmtHKD_ToNextGade, 
					r.wThisGameMoreRollingAmtHKD_ToNextGade, r.wNeedRollingAmtHKD_OneGame_ToKeepGade, r.wMoreRollingAmtHKD_ToKeepGade, r.wNewRuleRid, r.wYearMth_CheckIn,
					r.wRuleCheckType_New, r.wRuleYearMth_New, r.wRollingAmtHKD_Month_ExcludeUsed, r.wIsManual, r.wIsFmManualChangeAcctType, r.wIsFmChangeRuleGroup, r.wIsFmFirstCal, r.wIsFmManualRecal, r.wIsFmExpired, 
					r.wRsIsUp, r.wRsIsDown, r.wRsIsExtendMemberDt, r.wRsIsExtendLevelDt, r.wRsIsUpdUsedRollingDt, r.wRsIsThisMonthNearlyDown, r.wRollingMaxDate, r.wUsedRollingStartDt, r.wUsedRollingEndDt, 
					r.wOneGameRolling_RollTranNo, r.wLevelUsedLastRollTranNo,  r.wRecKey, r.wUpdDataSource, r.wUpdDataAction, r.wUpdDataTableName, r.wUpdDataTableRid
				FROM #sRtnList r
				LEFT JOIN #sAgentList_CalAgentAccountTypeUpDown sag ON r.wAgentCodeIn = sag.wAgentCodeIn
				 WHERE (ISNULL(@pIsLimitHasUpdate, 'N') <> 'Y' OR r.wHasUpdate = 'Y')
				 ORDER BY r.wHasUpdate desc,r.wRuleGroup,r.wAccountType_New, r.wRollingAmtHKD_Month
				--WHERE (ISNULL(@pReturnAgentLimitParamIn,'') = 'N' OR (@pReturnAgentLimitParamIn = 'Y' AND sag.wAgentCodeIn IS NOT NULL))
				--	  AND (ISNULL(@pComingDegradeBeforeDay,0) = 0 OR
				--		  (r.wComingDegradeDay <= @pComingDegradeBeforeDay AND r.wRuleGade_New = r.wRuleGade_Org AND r.wRuleGade_Org > r.wRuleGade_Cal)--For sms查即將降級
				--		)
				--	  AND (ISNULL(@pIsLimitHasUpdate, 'N') <> 'Y' OR r.wHasUpdate = 'Y')
				--	  AND (ISNULL(@pIsLimitNeedUpDown,'N') <> 'Y' OR r.wIsNeedUpDown = 'Y');
		END
		ELSE 
		BEGIN
			SET @pResultJson =  (
					SELECT r.wRowIndex, r.wAgentCodeIn, wSysRemark = LEFT(r.wSysRemark,1000), r.wDate, r.wAgentType, r.wRuleGroup, r.wYearMth, r.wHasUpdate, r.wIsNeedUpDown, r.wIsNeedRefreshDate, r.wRuleCheckType_Cal, r.wYearMth_Cal, 
					r.wAccountType_Org, r.wAccountType_Cal, r.wAccountType_New, r.wRollingAmtHKD_Month, r.wRollingAmtHKD_OneGame, r.wRollingDay, r.wIOUOverDay, r.wRollingUpAmt_Month_Rule, r.wRollingUpAmt_OneGame_Rule, 
					r.wRollingDay_In_Cal, r.wIOUOverDay_In_Cal, r.wMemberDate_Org, r.wMemberDate_Cal, r.wMemberDate_New, r.wLevelDate_Org, r.wLevelDate_Cal, r.wLevelDate_New, r.wAccountTypeGroup_Org, r.wAccountTypeGroup_AgentType, 
					r.wAccountTypeGroup_Cal, r.wAccountTypeGroup_New, r.wRuleGade_Org, r.wRuleGade_Cal, r.wRuleGade_New, r.wComingDegradeDay, r.wNeedRollingAmtHKD_OneGame_ToNextGade, r.wMoreRollingAmtHKD_ToNextGade, 
					r.wThisGameMoreRollingAmtHKD_ToNextGade, r.wNeedRollingAmtHKD_OneGame_ToKeepGade, r.wMoreRollingAmtHKD_ToKeepGade, r.wNewRuleRid, r.wYearMth_CheckIn,
					r.wRuleCheckType_New, r.wRuleYearMth_New, r.wRollingAmtHKD_Month_ExcludeUsed, r.wIsManual, r.wIsFmManualChangeAcctType, r.wIsFmChangeRuleGroup, r.wIsFmFirstCal, r.wIsFmManualRecal, r.wIsFmExpired, 
					r.wRsIsUp, r.wRsIsDown, r.wRsIsExtendMemberDt, r.wRsIsExtendLevelDt, r.wRsIsUpdUsedRollingDt, r.wRsIsThisMonthNearlyDown, r.wRollingMaxDate, r.wUsedRollingStartDt, r.wUsedRollingEndDt, 
					r.wOneGameRolling_RollTranNo, r.wLevelUsedLastRollTranNo,  r.wRecKey, r.wUpdDataSource, r.wUpdDataAction, r.wUpdDataTableName, r.wUpdDataTableRid, r.wCalUpKeepJson 
				FROM #sRtnList r
				LEFT JOIN #sAgentList_CalAgentAccountTypeUpDown sag ON r.wAgentCodeIn = sag.wAgentCodeIn
				 WHERE (ISNULL(@pIsLimitHasUpdate, 'N') <> 'Y' OR r.wHasUpdate = 'Y')
				 FOR JSON PATH
				--WHERE (ISNULL(@pReturnAgentLimitParamIn,'') = 'N' OR (@pReturnAgentLimitParamIn = 'Y' AND sag.wAgentCodeIn IS NOT NULL))
				--	  AND (ISNULL(@pComingDegradeBeforeDay,0) = 0 OR
				--		  (r.wComingDegradeDay <= @pComingDegradeBeforeDay AND r.wRuleGade_New = r.wRuleGade_Org AND r.wRuleGade_Org > r.wRuleGade_Cal)--For sms查即將降級
				--		)
				--	  AND (ISNULL(@pIsLimitHasUpdate, 'N') <> 'Y' OR r.wHasUpdate = 'Y')
				--	  AND (ISNULL(@pIsLimitNeedUpDown,'N') <> 'Y' OR r.wIsNeedUpDown = 'Y');

			);
		END

	END
	
	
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
	IF OBJECT_ID('tempdb..#sRuleGadeList_All') IS NOT NULL
		DROP TABLE #sRuleGadeList_All;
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

	--OP#34846新增的
	IF OBJECT_ID('tempdb..#TelebetTranAPlayBEX_Cal') IS NOT NULL
	    DROP TABLE #TelebetTranAPlayBEX_Cal;
	IF OBJECT_ID('tempdb..#sOrgRollTranDtl') IS NOT NULL
		DROP TABLE #sOrgRollTranDtl;
	IF OBJECT_ID('tempdb..#sGamblersRollTranDtl') IS NOT NULL
		DROP TABLE #sGamblersRollTranDtl;
	IF OBJECT_ID('tempdb..#sGamblersAgentListByMonthUp') IS NOT NULL
		DROP TABLE #sGamblersAgentListByMonthUp;
	IF OBJECT_ID('tempdb..#sGamblersAgentListByMonthKeep') IS NOT NULL
		DROP TABLE #sGamblersAgentListByMonthKeep;
	IF OBJECT_ID('tempdb..#sGamblersRollingAmtHKD_Month_Up') IS NOT NULL
		DROP TABLE  #sGamblersRollingAmtHKD_Month_Up;
	IF OBJECT_ID('tempdb..#sGamblersRollingAmtHKD_Month_Keep') IS NOT NULL
		DROP TABLE  #sGamblersRollingAmtHKD_Month_Keep;
	IF OBJECT_ID('tempdb..#sRuleGadeList') IS NOT NULL
		DROP TABLE #sRuleGadeList;
	IF OBJECT_ID('tempdb..#sGamblersAgentListByMonthUp_UsedRolling') IS NOT NULL
		DROP TABLE #sGamblersAgentListByMonthUp_UsedRolling;	
	IF OBJECT_ID('tempdb..#sGamblersAgentListByMonthKeep_UsedRolling') IS NOT NULL
		DROP TABLE #sGamblersAgentListByMonthKeep_UsedRolling;
	IF OBJECT_ID('tempdb..#sRollTranOneGame') IS NOT NULL
		DROP TABLE #sRollTranOneGame;
    IF OBJECT_ID('tempdb..#sGamblersAgentListByOneGameUp') IS NOT NULL
		DROP TABLE #sGamblersAgentListByOneGameUp;
    IF OBJECT_ID('tempdb..#sGamblersAgentListByOneGameKeep') IS NOT NULL
		DROP TABLE #sGamblersAgentListByOneGameKeep;
	IF OBJECT_ID('tempdb..#sGamblersAgentListUp') IS NOT NULL
		DROP TABLE #sGamblersAgentListUp;
	IF OBJECT_ID('tempdb..#sGamblersAgentListKeep') IS NOT NULL
		DROP TABLE #sGamblersAgentListKeep;
	IF OBJECT_ID('tempdb..#sGamblersAgentKeepRollingStartDt') IS NOT NULL
		DROP TABLE #sGamblersAgentKeepRollingStartDt;
	IF OBJECT_ID('tempdb..#sGamblersMemberDateUpdateList') IS NOT NULL
		DROP TABLE #sGamblersMemberDateUpdateList;
	IF OBJECT_ID('tempdb..#sCompAccList') IS NOT NULL
		DROP TABLE #sCompAccList;
	IF OBJECT_ID('tempdb..#sAgentRuleGroupList_CalAgentAccountTypeUpDownV4') IS NOT NULL
		DROP TABLE #sAgentRuleGroupList_CalAgentAccountTypeUpDownV4;
	IF OBJECT_ID('tempdb..#sAgentIOUOverDayList') IS NOT NULL
		DROP TABLE #sAgentIOUOverDayList;


	IF OBJECT_ID('tempdb..#sCalRollingUp_CalAcct') IS NOT NULL
		DROP TABLE #sCalRollingUp_CalAcct;
	IF OBJECT_ID('tempdb..#sAccTypeRule') IS NOT NULL 
		DROP TABLE #sAccTypeRule;
	IF OBJECT_ID('tempdb..#sCheckInList_CalAcct') IS NOT NULL
		DROP TABLE #sCheckInList_CalAcct;

	IF OBJECT_ID('tempdb..#sAustCompList_Cal') IS NOT NULL
		DROP TABLE #sAustCompList_Cal;
	IF OBJECT_ID('tempdb..#sAgentRollingListByType') IS NOT NULL
		DROP TABLE #sAgentRollingListByType;
	IF OBJECT_ID('tempdb..#sShareRollingList_LocationType') IS NOT NULL
		DROP TABLE #sShareRollingList_LocationType;

END
GO
GRANT EXECUTE ON  [spa].[CalAgentAccountTypeUpDownV4] TO [ITUserSU]
GO
