SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetSubAgentRolling]
(	
	/*
	Uo Apps 2015, 
	9.2   Get Sub Agent Rolling (下線管理 - 下線轉碼)
	*/

	-- exec [apiGet].[SUN_GetSubAgentRolling] '1000010180', 'HKD', 'A'


	@pAgentCodeIn	VARCHAR(14),
	@pCurrCode		VARCHAR(3),
	@pIncludeUnder	VARCHAR(5)='S'		-- Default = S, [轉碼/借貸/營運海外] 包括下線
										--(S = 個人[自己],  A = 全部[自己+他的下線], D = 只是下線) 
)
AS
BEGIN
	SET NOCOUNT ON

	--FOR DBML
	
	--DECLARE @sRtnLst AS TABLE (
	--	wAgentCodeIn      VARCHAR(14)    NOT NULL,           -- AgentCodeIn
	--	wAgentCode        NVARCHAR(20)   NOT NULL,           -- 戶口號碼
	--	wAgentCName       NVARCHAR(30)   NOT NULL,           -- 戶口姓名
	--	wCurrCode_TT      VARCHAR(50)    NOT NULL,           -- wCurrCode Translate Type
	--	wCurrCode         VARCHAR(3)     NOT NULL,           -- 貨幣
	--	wCompNo_TT        VARCHAR(50)    NOT NULL,           -- wCompNo Translate Type
	--	wCompNo           INT            NOT NULL,
	--	wCompCName        NVARCHAR(30)   NOT NULL,
	--	wCageCodeIn_TT    VARCHAR(50)    NOT NULL,           -- wCageCodeIn Translate Type
	--	wCageCodeIn       VARCHAR(14)    NOT NULL,
	--	wCageCName        NVARCHAR(30)   NOT NULL,
	--	wRoll             NUMERIC(18, 4) NOT NULL DEFAULT 0, -- 轉碼
	--	wWinLoss          NUMERIC(18, 4) NOT NULL DEFAULT 0, -- 上下數
	--	wCheckInDateTime  DATETIME2(7)   NOT NULL,
	--	wCheckOutDateTime DATETIME2(7),
	--	wCustCName        NVARCHAR(30)   NOT NULL
	--);
	--SELECT *
	--FROM @sRtnLst;
	--RETURN;
	

    DECLARE
    	@sAgentCodeIn varchar(14)
	
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sYearMth varchar(6)
	Declare @sCutOffDate Datetime
	Declare @pYear varchar(4),@pMonth varchar(2)
	
	-- GET AgentCodeIn
    SET @sAgentCodeIn = @pAgentCodeIn

	-- Get Current Date of Shift
	Set @sCutOffDate = CONVERT(date, Getdate())
	
	SET @sYearMth = convert(varchar(4),Year(@sCutOffDate)) + right('0' + cast(month(@sCutOffDate) as varchar(2)),2);
	set @pYear = convert(varchar(4),Year(@sCutOffDate))
	set @pMonth = right('0' + cast(month(@sCutOffDate) as varchar(2)),2)
	--######Testing purpose
	--IF 1=1--@@SERVERNAME = 'V2-DB01'
	--BEGIN
	--	SET @sYearMth = '201703';
	--	set @pYear = '2017'
	--	set @pMonth = '03'
	--END

	DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END
	
	--Select top 1 @sCutOffDate=wDate from eCompShift Where wCompNo = 10 Order by wDate desc, wShift desc
    -- 下線戶口 --------------------------------------------------------------------------------------------------------------------
	-- dbo.fnGetLevelListWithFilter 有performance issue? 轉用直get agentlevel 睇睇咩情況
	
	-- SELECT * INTO #subAgentCodeIn FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y', '', @sAgentCodeIn, 0, 'N')

	   SELECT *
	   INTO #subAgentCodeIn
	   FROM mAgentLevel
	   WHERE wLvlAgentCodeIn = @sAgentCodeIn
		    AND ((	wExpireYearMth >= @sYearMth
				   AND wEffectYearMth <= @sYearMth
			    )
			    OR ISNULL(wExpireYearMth, '') = ''
			   );
	
	if isnull(@pIncludeUnder,'') in ('','S')	-- 只要Agent 自己	
		delete from #subAgentCodeIn where wAgentCodeIn !=@sAgentCodeIn				
	else if @pIncludeUnder='D'					-- 只是下線	
		delete from #subAgentCodeIn where wAgentCodeIn =@sAgentCodeIn						
	else if @pIncludeUnder!='A'					-- Error Handle - Nothing Return
		delete from #subAgentCodeIn


	/*SELECT * INTO #subAgentCodeIn 
    FROM 
    	mAgentLevel  
	where 
    	wLvlAgentCodeIn = @sAgentCodeIn 
	and 
    	((wExpireYearMth >= @sYearMth and wEffectYearMth <= @sYearMth ) or isNull(wExpireYearMth,'') = '')
	*/
	--SELECT * FROM #subAgentCodeIn

    --------------------------------------------------------------------------------------------------------------------------------

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(@sYearMth + '01')

	-- Get Rolling (by Cust)
	;With cteAllRollTran AS
	(
		Select wAgentCodeIn, wCompNo, wCageCodeIn, wTranNo, wCurrCode,wInDateTime,wOutDateTime , wShowType, wTelbSessionID from arch.vwRollTran WITH (nolock) WHERE @sUseArch = 'Y'
		UNION ALL
		Select wAgentCodeIn, wCompNo, wCageCodeIn, wTranNo, wCurrCode,wInDateTime,wOutDateTime , wShowType, wTelbSessionID from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select wRolling, wYear, wMonth , wTranNo, wCurrCode from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArch = 'Y'
		UNION ALL
		Select wRolling, wYear, wMonth , wTranNo, wCurrCode from dbo.eRollTranDtl WITH (nolock)
	)
	SELECT
	   rt.wAgentCodeIn,
	   rt.wCompNo,
	   rt.wCageCodeIn,
	   rt.wTranNo,
	   rd.wRolling,
	   rt.wCurrCode,
	   rt.wInDateTime,
	   rt.wOutDateTime,
	   rt.wTelbSessionID
    INTO #sAllRoll
    FROM cteAllRollTran rt WITH (NOLOCK)
    INNER JOIN cteAllRollTranDtl rd WITH (NOLOCK) ON rt.wTranNo = rd.wTranNo
    WHERE
	   --(@sAgentCodeIn='' or rt.wAgentCodeIn=@sAgentCodeIn)
	   -- AND 
	   rd.wYear + rd.wMonth = @sYearMth
	   AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'B', 'BG','E','BE')
	   AND (	 rd.wCurrCode = @pCurrCode
			 OR ISNULL(@pCurrCode, '') = ''
		  );

	WITH cteRoll as
	(
		SELECT
		  rt.wAgentCodeIn,
		  rt.wCompNo,
		  rt.wCageCodeIn,
		  rt.wTranNo,
		  SUM(rt.wRolling) AS wRolling,
		  rt.wCurrCode,
		  rt.wInDateTime,
		  rt.wOutDateTime,
		  rt.wTelbSessionID
	   FROM #sAllRoll rt
	   INNER JOIN #subAgentCodeIn al ON rt.wAgentCodeIn = al.wAgentCodeIn
	   GROUP BY rt.wAgentCodeIn,
			  rt.wCompNo,
			  rt.wCageCodeIn,
			  rt.wTranNo,
			  rt.wCurrCode,
			  rt.wInDateTime,
			  rt.wOutDateTime,
			  rt.wTelbSessionID
		
	),cteTelebetTranInfo_EasyBet AS(
		SELECT vttieb.wSessionID, vttieb.wType, vttieb.wWinLoss FROM arch.vwTelebetTranInfo_EasyBet vttieb WITH(NOLOCK) WHERE @sUseArch = 'Y'
		UNION ALL
		Select ettieb.wSessionID, ettieb.wType, ettieb.wWinLoss from dbo.eTelebetTranInfo_EasyBet ettieb WITH(NOLOCK)
	),cteTelebetTran AS(
		SELECT vtt.wSessionID, vtt.wCustomerRid FROM arch.vwTelebetTran vtt WITH(NOLOCK) WHERE @sUseArch = 'Y'
		UNION ALL
		SELECT ett.wSessionID, ett.wCustomerRid FROM dbo.eTelebetTran ett WITH(NOLOCK)
	), cteWinloss as
	(
		Select 
			cust.wRollTranNo, max(wRealEndTime) as wRealEndTime, max(wUpdDt) as wUpdDt
		from 
			eCustWinLossTran cust with (nolock)
		where 
			cust.wRollTranNo in (Select wTranNo from cteRoll)
		group by 
			wRollTranNo
	)
	, cteWinlossR_Cust as
	(
		Select cust.wRollTranNo
			  ,cust.wCustomerRid
			  ,cust.wRealStartTime
			  ,cust.wRealEndTime
			  ,cust.wWinloss			
		from 
			eCustWinLossTran cust with (nolock)
		inner join 
			cteWinloss d on d.wRollTranNo=cust.wRollTranNo 
								and d.wRealEndTime=cust.wRealEndTime
								and d.wUpdDt =cust.wUpdDt
	)
	, cteWinlossR_EasyBet AS(--2018-03-01 OP#16195, [一熊API] 加返回好易投相關的數據 
		SELECT r.wTranNo AS wRollTranNo, tt.wCustomerRid, NULL AS wRealStartTime, NULL AS wRealEndTime, SUM(ttieb.wWinLoss) AS wWinLoss
		FROM cteRoll r
		INNER JOIN cteTelebetTran tt ON tt.wSessionID = r.wTelbSessionID
		INNER JOIN cteTelebetTranInfo_EasyBet ttieb ON ttieb.wSessionID = r.wTelbSessionID
		WHERE ttieb.wType = 'DAY_END_SETTLE'
		GROUP BY r.wTranNo, tt.wCustomerRid
	)
	,cteWinlossR AS ( --2018-03-01 OP#16195, [一熊API] 加返回好易投相關的數據 
		SELECT wrc.wRollTranNo,wrc.wCustomerRid,wrc.wRealStartTime,wrc.wRealEndTime,wrc.wWinLoss FROM cteWinlossR_Cust wrc 
		UNION ALL
		SELECT wreb.wRollTranNo,wreb.wCustomerRid,wreb.wRealStartTime,wreb.wRealEndTime,wreb.wWinLoss FROM cteWinlossR_EasyBet wreb
	)
	,cte as 
	 ( SELECT ISNULL(cust.wCustCName,a.wCName) AS wCustCName
			,'TT_COMPANY' as wCompNo_TT
			,com.wCompNo
			,com.wCName AS wCompCName
			,'TT_CAGE' as wCageCodeIn_TT
			,mc.wCageCodeIn
			,mc.wCName AS wCageCName
			,ISNULL(winloss.wRealStartTime,rt.wInDateTime) AS wCheckInDateTime
			,ISNULL(winloss.wRealEndTime,rt.wOutDateTime) AS wCheckOutDateTime
			,ISNULL(winloss.wWinloss,0) AS wWinLoss
			,rt.wRolling AS wRoll
			,rt.wAgentCodeIn AS wAgentCodeIn
			,a.wAgentCode AS wAgentCode
			,a.wCName AS wAgentCName
			,'TT_CURRENCY' as wCurrCode_TT
			,rt.wCurrCode AS wCurrCode
			--only take 1 record from each endtime group
			,ROW_NUMBER() OVER (
				PARTITION BY winloss.wRealEndTime ORDER BY winloss.wRealEndTime DESC
				) AS rn
		FROM cteRoll rt
		INNER JOIN mCompany AS com with (nolock) ON rt.wCompNo = com.wCompNo
		INNER JOIN mAgent a with (nolock) ON a.wAgentCodeIn = rt.wAgentCodeIn
		LEFT JOIN cteWinLossR AS winloss ON winloss.wRollTranNo=rt.wTranNo
		LEFT JOIN mCustomer AS cust with (nolock) on cust.RowID=winloss.wCustomerRid
		INNER JOIN dbo.mCage AS mc (NOLOCK) ON mc.wCageCodeIn = rt.wCageCodeIn	
		)
	SELECT *
	FROM cte
	--WHERE rn = 1
	ORDER BY wCheckOutDateTime DESC

	IF OBJECT_ID('tempdb..#subAgentCodeIn') IS NOT NULL
		DROP TABLE #subAgentCodeIn
	/*
	;WITH cte
	AS (
		SELECT winloss.wCustName AS wCustCName
			,com.wCName AS wCompCName
			,winloss.wRealStartTime AS wInDateTime
			,winloss.wRealEndTime AS wOutDateTime
			,winloss.wWinloss AS wWinLoss
			,rd.wRolling AS wRolling
			,cust.wAgentCodeIn AS wAgentCodeIn
			,a.wAgentCode AS wAgentCode
			,a.wCName AS wAgentCName
			,winloss.wCurrCode AS wCurrCode
			--only take 1 record from each endtime group
			,ROW_NUMBER() OVER (
				PARTITION BY winloss.wRealEndTime ORDER BY winloss.wRealEndTime DESC
				) AS rn
		FROM mCustomer AS cust
		INNER JOIN eCustWinLossTran AS winloss ON cust.RowID = winloss.wCustomerRid
		INNER JOIN eRollTranDtl AS rd ON winloss.wRollTranNo = rd.wTranNo
		INNER JOIN mCompany AS com ON rd.wCompNo = com.wCompNo
		INNER JOIN eRollTran rt ON rt.wTranNo = rd.wTranNo
		INNER JOIN mAgent a ON a.wAgentCodeIn = cust.wAgentCodeIn
		--where cust.wAgentCodeIn ='1000024695'
		WHERE (@sAgentCodeIn = '' OR cust.wAgentCodeIn = @sAgentCodeIn) 
			AND rd.wYear + rd.wMonth = @sYearMth 
			AND winloss.wStatus = 'C' 
			AND wRealEndTime IS NOT NULL --make sure get only ended game
			AND cust.wAgentCodeIn = rd.wAgentCodeIn 
			AND rd.wAgentCodeIn = @sAgentCodeIn
			AND ISNULL(rt.wShowType,'') in ('','BX')
			--order by winloss.wRealEndTime desc
		)
	SELECT *
	FROM cte
	WHERE rn = 1
	ORDER BY wOutDateTime DESC

	*/
	/*
	;With cteRoll AS
	(
    		SELECT 
				rt.wAgentCodeIn,
				rt.wCurrCode,
				CAST(SUM(rtd.wRolling) AS NUMERIC(22,4)) AS wRoll,
				CAST(MAX(rt.wCustWinLoss) AS NUMERIC(22,4)) AS wCustWinLoss,
				MAX(rt.wInDateTime) AS wInDateTime,
				MAX(rt.wOutDateTime) AS wOutDateTime
				MAX()
    		FROM
        		mSettlePeriod s WITH (NOLOCK) 
			INNER JOIN
        		eRollTranDtl rtd WITH (NOLOCK) ON rtd.wPeriodCodeIn=s.wPeriodCodeIn
			INNER JOIN
        		eRollTran rt WITH (NOLOCK) ON rt.wTranNo=rtd.wTranNo
			INNER JOIN
        		#subAgentCodeIn al ON rt.wAgentCodeIn = al.wAgentCodeIn
			WHERE 
        		s.wYear + s.wMonth = @sYearMth
			AND
				rtd.wAgentCodeIn <> @pAgentCodeIn
			AND 
				ISNULL(rt.wShowType,'') in ('','BX') 
			GROUP BY
				rt.wAgentCodeIn, rt.wCurrCode
	)
	SELECT
		rt.wAgentCodeIn,
		a.wAgentCode,
		a.wCName AS wAgentCName,
		rt.wCurrCode,
		rt.wRoll,
		rt.wCustWinLoss,
		rt.wInDateTime,
		rt.wOutDateTime
	FROM 
		cteRoll rt
	INNER JOIN 
		mAgent a ON a.wAgentCodeIn = rt.wAgentCodeIn
*/

	--IF OBJECT_ID('tempdb..#subAgentCodeInRolling') IS NOT NULL
	--	DROP TABLE #subAgentCodeInRolling

/*
		wAgentCodeIn			VARCHAR(14) not null,						-- AgentCodeIn
		wAgentCode				NVARCHAR(20) not null,						-- 戶口號碼
		wAgentCName				NVARCHAR(30) not null,						-- 戶口姓名
		wCurrCode				VARCHAR(3) not null,						-- 貨幣
		wRoll					NUMERIC(18,4) not null default 0,			-- 轉碼
		wWinLoss				NUMERIC(18,4) not null default 0,			-- 上下數
		wCheckInDateTime		DATETIME2(7) not null,
		wCheckOutDateTime		DATETIME2(7),
		wCustCName				NVARCHAR(30) not null
*/
END


GO
