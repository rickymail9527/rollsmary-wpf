SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAgentSummaryDetail]
(	
	/*
	Uo Apps 2015, 
	1.2   Get Agent Rolling Detail
	1.3   Get Agent Win Loss Detail
	列出本戶/下線的轉碼/上下數明細
	*/
	-- exec [apiGet].[SUN_GetAgentSummaryDetail] '4000029818', 'HKD', 'ROLL', 'N'
	-- exec [apiGet].[SUN_GetAgentSummaryDetail] '1000010180', 'HKD', 'ROLL', 'N','201510'
	-- exec [apiGet].[SUN_GetAgentSummaryDetail] '1000010180', 'HKD', 'WIN', 'N','201410'
	-- exec [apiGet].[SUN_GetAgentSummaryDetail] '4000029818', 'HKD', 'WIN', 'N'

	@pAgentCodeIn	VARCHAR(14),				-- 戶口 (必填)
	@pCurrCode		VARCHAR(3) = '',			-- 貨幣  HKD, CNY, PHP, AUD, KRW, ''顯示全部
	@pShowType		VARCHAR(10),				-- WINLOSS:上下數, ROLL:轉碼, ROLL_INS:即出轉碼
	@pShowSubLevel	CHAR(1) = 'N',				-- N: 單一, Y:下線(不包括自己)
	@pYearMth		VARCHAR(6)=''				-- YYYY MM, @pYearMth='' = 當月
	--@pLocationGrp varchar(15),
	--@pLocation	  AS VARCHAR(50) = 'macau'	
)
AS
BEGIN
	SET NOCOUNT ON
	
	--FOR DBML
	
	--declare  @sRtnLst as TABLE
	--(
 --   	wAgentCodeIn		VARCHAR(14),						-- 戶口CodeIn
	--	wAgentCode			NVARCHAR(20),						-- 戶口
	--	wAgentCName			NVARCHAR(30),						-- 戶口 中文名
	--	wCurrCode			VARCHAR(3),							-- 貨幣
	--	wCurrCName			NVARCHAR(50),						-- 貨幣 中文名
	--	wCurrCode_TT		VARCHAR(50),						-- CurrCode Translate Type
	--	wDate				DATE,								-- 日期
	--	wTranNo				VARCHAR(14),						-- 轉碼單編號
 --       wAmt				NUMERIC(18,4) default 0				-- 金額
	--);
	--select * from @sRtnLst return
	
    CREATE TABLE #subAgentCodeInRolling
	(
		wAgentCodeIn varchar(14)
	)

	DECLARE
    	@sAgentCodeIn varchar(14)

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sYearMth varchar(6)
	Declare @pYear varchar(4),@pMonth varchar(2)
	DECLARE @sSameAgentCodeIn varchar(14) = ''
	Declare @sCutOffDate Datetime



	-- User Assigned YYYYMM
	If @pYearMth !=''
	begin
		Set @sCutOffDate = convert(datetime, @pYearMth+'01', 112)
	end
	else
	begin
		-- Get Current Date of Shift
		Set @sCutOffDate = CONVERT(date, Getdate())
	end

	SET @sYearMth = convert(varchar(4),Year(@sCutOffDate)) + right('0' + cast(month(@sCutOffDate) as varchar(2)),2);
	set @pYear = convert(varchar(4),Year(@sCutOffDate))
	set @pMonth = right('0' + cast(month(@sCutOffDate) as varchar(2)),2)
	
	--######Testing purpose
	--IF @@SERVERNAME = 'V2-DB01'
	--BEGIN
	--	SET @sYearMth = '201405';
	--	set @pYear = '2014'
	--	set @pMonth = '05'
	--END

	DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

	 SET @sAgentCodeIn = @pAgentCodeIn
	--------------------------------------------------------------------------------------------------------------------------------
    -- GET 下線戶口 / 本戶
	IF (@pShowSubLevel = 'N')
	BEGIN
		SET @sSameAgentCodeIn = @sAgentCodeIn
	END
	--print '1 ' +cast(sysdatetime() as varchar)

	--SELECT * INTO #subAgentCodeInRolling FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y', @sSameAgentCodeIn, @sAgentCodeIn, 0, 'N')
	
 --   --------------------------------------------------------------------------------------------------------------------------------
	--CREATE NONCLUSTERED INDEX IDX_SUBAGENTCODELIST ON  #subAgentCodeInRolling (wAgentCodeIn)
	
		insert into #subAgentCodeInRolling(wAgentCodeIn)	
			SELECT 
				wAgentCodein 
			FROM 
				dbo.mAgentLevel with (index(PK_Agent) nolock)
			WHERE 
				wLvlAgentCodeIn = @pAgentCodeIn 
			AND 
				((wExpireYearMth >= @sYearMth and wEffectYearMth <= @sYearMth )   or isNull(wExpireYearMth,'') = '') 
			AND
        		(   (@pShowSubLevel='N' AND wAgentCodeIn  = @pAgentCodeIn) 
				  OR 
				    (@pShowSubLevel='Y' AND wAgentCodeIn != @pAgentCodeIn)
				)
			GROUP BY 
				wAgentCodein
			
	--print '2 ' +cast(sysdatetime() as varchar)

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(@sYearMth + '01')
	
	-- Return Rolling
	IF (@pShowType = 'ROLL')
	BEGIN
		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wTranNo, wDate, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArch = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wDate, wShowType from dbo.eRollTran WITH (nolock)
		), cteAllRollTranDtl AS
		(
			Select RowID, wAgentCodeIn, wRolling, wCurrCode, wTranNo, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArch = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wRolling, wCurrCode, wTranNo, wYear, wMonth  from dbo.eRollTranDtl WITH (nolock)
		), cteRoll AS (
    	SELECT 
			rt.wAgentCodeIn,
			rt.wTranNo,
			MAX(rtd.wCurrCode) AS wCurrCode,
			MAX(rt.wDate) As wDate,
			sum(rtd.wRolling) AS wRoll
    	FROM
        	cteAllRollTranDtl rtd WITH (NOLOCK) 
		INNER JOIN
        	cteAllRollTran rt WITH (NOLOCK) ON rt.wTranNo=rtd.wTranNo
        --INNER JOIN
        	--#subAgentCodeInRolling al ON rt.wAgentCodeIn = al.wAgentCodeIn
		WHERE 		
        	rtd.wYear = @pYear AND rtd.wMonth = @pMonth
		AND
			rtd.wAgentCodeIn in (Select wAgentCodeIn from #subAgentCodeInRolling)
		AND
			(
			 (@pShowSubLevel = 'Y' AND rtd.wAgentCodeIn <> @sAgentCodeIn) OR 
			 (@pShowSubLevel = 'N' AND rtd.wAgentCodeIn = @sAgentCodeIn)
			)
		AND
			(@pCurrCode = '' OR @pCurrCode = rtd.wCurrCode)
		AND 
			ISNULL(rt.wShowType,'') in ('','BX','B','BG','E','BE')
		GROUP BY
			rt.wAgentCodeIn, rt.wTranNo
		)
		SELECT m.wAgentCode AS wAgentCode, m.wAgentCodeIn AS wAgentCodeIn, m.wCName AS wAgentCName,
			   r.wCurrCode AS wCurrCode,'TT_CURRENCY' as wCurrCode_TT, l.wTitle AS wCurrCName, r.wRoll AS wAmt, r.wTranNo AS wTranNo, r.wDate AS wDate
		FROM
			cteRoll r
		INNER JOIN
			dbo.mAgent m with (index(mAgent_idx2) nolock) ON m.wAgentCodeIn = r.wAgentCodeIn
		INNER JOIN
			dbo.mLookUp l with (nolock) ON r.wCurrCode = l.wCode AND l.wType = 'ACCT_CURR_CODE'
		where 
			r.wRoll<>0
		order by 
			r.wDate desc
 
	END
	-- return WinLoss 
	ELSE IF (@pShowType = 'WIN')
	BEGIN
		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wTranNo, wDate, wShowType, wPeriodCodeIn, wCurrCode, wTelbSessionID from arch.vwRollTran WITH (nolock) WHERE @sUseArch = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wDate, wShowType, wPeriodCodeIn, wCurrCode, wTelbSessionID from dbo.eRollTran WITH (nolock)
		),cteTelebetTranInfo_EasyBet AS(
			SELECT wSessionID, wType, wWinLoss FROM arch.vwTelebetTranInfo_EasyBet WITH(NOLOCK) WHERE @sUseArch = 'Y'
			UNION ALL
			Select wSessionID, wType, wWinLoss from dbo.eTelebetTranInfo_EasyBet WITH(NOLOCK)
		), cteCustWinLoss as (
			SELECT 		
				rt.wAgentCodeIn As wAgentCodeIn,
				rt.wTranNo,
				MAX(ISNULL(winloss.wCurrCode, 'HKD')) AS wCurrCode,
				--MAX(l.wTitle) AS wCurrCName,
				MAX(rt.wDate) As wDate,
				SUM(winloss.wWinloss) AS wWinLoss
			FROM 
				dbo.eCustWinLossTran winloss WITH (NOLOCK)
			--INNER JOIN 
			--	dbo.mCustomer AS cust WITH (NOLOCK) ON cust.RowID = winloss.wCustomerRid
			INNER JOIN 
				cteAllRollTran rt  WITH (NOLOCK) ON rt.wTranNo = winloss.wRollTranNo  --rd.wTranNo
			INNER JOIN 
				dbo.mSettlePeriod s WITH (index(PK_Period) NOLOCK) ON s.wPeriodCodeIn =rt.wPeriodCodeIn 
			INNER JOIN
			 	#subAgentCodeInRolling al ON rt.wAgentCodeIn = al.wAgentCodeIn
			WHERE winloss.wStatus = 'C'
				--AND 
				--	wRealEndTime IS NOT NULL
				AND 
					ISNULL(rt.wShowType,'') in ('','BX','B','BG','E','BE')
				AND 
					s.wYear +s.wMonth = @sYearMth
				AND 
				(
				 (@pShowSubLevel = 'Y' AND rt.wAgentCodeIn <> @sAgentCodeIn) OR 
				 (@pShowSubLevel = 'N' AND rt.wAgentCodeIn = @sAgentCodeIn)
				)
				AND
					(@pCurrCode = '' OR @pCurrCode = rt.wCurrCode)
			GROUP BY 
				rt.wAgentCodeIn, rt.wTranNo
		),cteEasyBetWinLoss AS( --2018-03-01 OP#16195, [一熊API] 加返回好易投相關的數據
			SELECT 		
				rt.wAgentCodeIn As wAgentCodeIn,
				rt.wTranNo,
				MAX(rt.wCurrCode) AS wCurrCode,
				--MAX(l.wTitle) AS wCurrCName,
				MAX(rt.wDate) As wDate,
				SUM(ttieb.wWinloss) AS wWinLoss
			FROM 
				cteTelebetTranInfo_EasyBet ttieb WITH (NOLOCK)
			INNER JOIN 
				cteAllRollTran rt  WITH (NOLOCK) ON rt.wTelbSessionID = ttieb.wSessionID  --rd.wTranNo
			INNER JOIN 
				dbo.mSettlePeriod s WITH (index(PK_Period) NOLOCK) ON s.wPeriodCodeIn =rt.wPeriodCodeIn 
			INNER JOIN
			 	#subAgentCodeInRolling al ON rt.wAgentCodeIn = al.wAgentCodeIn
			WHERE ISNULL(rt.wShowType,'') in ('','BX','B','BG','E','BE')
				AND 
					s.wYear +s.wMonth = @sYearMth
				AND 
				(
				 (@pShowSubLevel = 'Y' AND rt.wAgentCodeIn <> @sAgentCodeIn) OR 
				 (@pShowSubLevel = 'N' AND rt.wAgentCodeIn = @sAgentCodeIn)
				)
				AND
					(@pCurrCode = '' OR @pCurrCode = rt.wCurrCode)
				AND
					ttieb.wType = 'DAY_END_SETTLE'
			GROUP BY 
				rt.wAgentCodeIn, rt.wTranNo
		),cteALLWinLoss AS(
			SELECT cw.wAgentCodeIn, cw.wTranNo, cw.wCurrCode, cw.wDate, cw.wWinLoss FROM cteCustWinLoss cw
			UNION ALL
			SELECT cbw.wAgentCodeIn, cbw.wTranNo, cbw.wCurrCode, cbw.wDate, cbw.wWinLoss FROM cteEasyBetWinLoss cbw --OP#16195, [一熊API] 加返回好易投相關的數據 
		),cteWinLoss AS(
			SELECT aw.wAgentCodeIn, aw.wTranNo, aw.wCurrCode, aw.wDate, SUM(aw.wWinLoss) AS wWinLoss --因為不確定一張轉碼卡是否可能既有場面數又有好易投
			FROM cteALLWinLoss aw
			GROUP BY aw.wAgentCodeIn, aw.wTranNo, aw.wCurrCode, aw.wDate
		)
		SELECT m.wAgentCode AS wAgentCode, m.wAgentCodeIn AS wAgentCodeIn, m.wCName AS wAgentCName,
			   w.wCurrCode AS wCurrCode,'TT_CURRENCY' as wCurrCode_TT, l.wTitle AS wCurrCName, 
			   w.wWinLoss AS wAmt, w.wTranNo AS wTranNo, w.wDate AS wDate
		FROM
			cteWinLoss w
		INNER JOIN
			dbo.mAgent m with (index(mAgent_idx2) nolock) ON m.wAgentCodeIn = w.wAgentCodeIn
		INNER JOIN
			mLookUp l ON w.wCurrCode = l.wCode AND l.wType = 'ACCT_CURR_CODE'

	END
	-- Return Rolling Instant
	ELSE IF (@pShowType = 'ROLL_INS')
	BEGIN
		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wTranNo, wDate, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArch = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wDate, wShowType from dbo.eRollTran WITH (nolock)
		), cteAllRollTranDtl AS
		(
			Select RowID, wAgentCodeIn, wRolling, wCurrCode, wTranNo, wYear, wMonth, wSettleInstantTranNo from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArch = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wRolling, wCurrCode, wTranNo, wYear, wMonth, wSettleInstantTranNo from dbo.eRollTranDtl WITH (nolock)
		),
		cteRoll AS (
    	SELECT 
			rt.wAgentCodeIn,
			rt.wTranNo,
			MAX(rtd.wCurrCode) AS wCurrCode,
			MAX(rt.wDate) As wDate,
			sum(rtd.wRolling*-1) AS wRoll
    	FROM
        	cteAllRollTranDtl rtd WITH (index(PI_eRollTranDtl11) NOLOCK)
		INNER JOIN 
			dbo.eSettleTranInstant ins with (index(PI_eSettleTranInstant02) nolock) on ins.wAgentCodeIn=rtd.wAgentCodeIn and ins.wSettleTranNo=rtd.wSettleInstantTranNo
		INNER JOIN
        	cteAllRollTran rt WITH (index(PI_eRollTran01) NOLOCK) ON rt.wTranNo=rtd.wTranNo
        --INNER JOIN
        --	#subAgentCodeInRolling al ON rt.wAgentCodeIn = al.wAgentCodeIn
		WHERE 
        	rtd.wYear = @pYear AND rtd.wMonth = @pMonth
		AND
			rt.wAgentCodeIn in (Select wAgentCodeIn from #subAgentCodeInRolling)
		AND
			(
			 (@pShowSubLevel = 'Y' AND rtd.wAgentCodeIn <> @sAgentCodeIn) OR 
			 (@pShowSubLevel = 'N' AND rtd.wAgentCodeIn = @sAgentCodeIn)
			)
		AND
			(@pCurrCode = '' OR @pCurrCode = rtd.wCurrCode)
		AND 
			ISNULL(rt.wShowType,'') in ('','BX','B','BG','E','BE')
		AND 
			ins.wType='NORMAL'
		AND
			ins.wYearMth=@sYearMth
		GROUP BY
			rt.wAgentCodeIn, rt.wTranNo
		)
		SELECT m.wAgentCode AS wAgentCode, m.wAgentCodeIn AS wAgentCodeIn, m.wCName AS wAgentCName,
			   r.wCurrCode AS wCurrCode,'TT_CURRENCY' as wCurrCode_TT, l.wTitle AS wCurrCName, r.wRoll AS wAmt, r.wTranNo AS wTranNo, r.wDate AS wDate
		FROM
			cteRoll r
		INNER JOIN
			mAgent m with (nolock) ON m.wAgentCodeIn = r.wAgentCodeIn
		INNER JOIN
			mLookUp l with (nolock) ON r.wCurrCode = l.wCode AND l.wType = 'ACCT_CURR_CODE'
		where 
			r.wRoll<>0
		order by 
			r.wDate desc
 
	END
	--print '3 ' +cast(sysdatetime() as varchar)
	IF OBJECT_ID('tempdb..#subAgentCodeInRolling') IS NOT NULL
		DROP TABLE #subAgentCodeInRolling

END

GO
