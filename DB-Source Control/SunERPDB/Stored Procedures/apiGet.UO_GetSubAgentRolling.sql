SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE   [apiGet].[UO_GetSubAgentRolling]
(	
	/*
	Uo Apps 2015, 
	9.2   Get Sub Agent Rolling (下線管理 - 下線轉碼)
	*/

	-- exec [apiGet].[UO_GetSubAgentRolling] '1000010180', 'HKD', 'D'


	@pAgentCodeIn	VARCHAR(14),
	@pCurrCode		VARCHAR(3),
	@pIncludeUnder VARCHAR(5)='S'		-- Default = S, [轉碼/借貸/營運海外] 包括下線
										--(S = 個人[自己],  A = 全部[自己+他的下線], D = 只是下線) 
)
AS
BEGIN
	SET NOCOUNT ON

	--FOR DBML
	
	--DECLARE @sRtnLst AS TABLE (
	--	wAgentCodeIn      VARCHAR(14)    NOT NULL,           -- AgentCodeIn
	--	wAgentCode        NVARCHAR(20)   NOT NULL,           -- 戶口號碼
	--	wAgentCName       NVARCHAR(50)   NOT NULL,           -- 戶口姓名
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
	--select * from @sRtnLst
	--return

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
	--IF @@SERVERNAME = 'V2-DB01'
	--BEGIN
	--	SET @sYearMth = '201405';
	--	set @pYear = '2014'
	--	set @pMonth = '05'
	--END

	DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END
	
	--Select top 1 @sCutOffDate=wDate from eCompShift Where wCompNo = 10 Order by wDate desc, wShift desc
    -- 下線戶口 --------------------------------------------------------------------------------------------------------------------
	-- dbo.fnGetLevelListWithFilter 有performance issue? 轉用直get agentlevel 睇睇咩情況
	
	SELECT * INTO #subAgentCodeIn FROM RollsMary.dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y', '', @sAgentCodeIn, 0, 'N')
	
	if isnull(@pIncludeUnder,'') in ('','S')	-- 只要Agent 自己	
		delete from #subAgentCodeIn where wAgentCodeIn !=@sAgentCodeIn				
	ELSE IF @pIncludeUnder='D'					-- 只是下線	
		delete from #subAgentCodeIn where wAgentCodeIn =@sAgentCodeIn						
	ELSE IF @pIncludeUnder!='A'					-- Error Handle - Nothing Return
		DELETE FROM #subAgentCodeIn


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
	-- Get Rolling (by Cust)
	;With cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wTranNo , wCurrCode, wInDateTime, wOutDateTime, wShowType from RollsMary.arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wTranNo , wCurrCode, wInDateTime, wOutDateTime, wShowType from RollsMary.dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wRolling, wYear, wMonth from RollsMary.arch.vwRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wRolling, wYear, wMonth from RollsMary.dbo.eRollTranDtl WITH (nolock)
	), cteRoll as
	(
		SELECT 
		    rt.wAgentCodeIn
			,rt.wCompNo
			,rt.wCageCodeIn
			,rt.wTranNo
			,sum(rd.wRolling) AS wRolling			
			,rt.wCurrCode
			,rt.wInDateTime
			,rt.wOutDateTime
						
		FROM 
			cteAllRollTran rt with (nolock)
		INNER JOIN 
			cteAllRollTranDtl rd with (nolock) on rt.wTranNo=rd.wTranNo
		INNER JOIN
    		#subAgentCodeIn al ON rt.wAgentCodeIn = al.wAgentCodeIn	
		where 
			--(@sAgentCodeIn='' or rt.wAgentCodeIn=@sAgentCodeIn)
			-- AND 
			 rd.wYear + rd.wMonth = @sYearMth  
			 AND ISNULL(rt.wShowType,'') in ('','BX','B','BG','E','BE')
		group by 
			rt.wAgentCodeIn, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wCurrCode,rt.wInDateTime
			,rt.wOutDateTime
		
	)
	, cteWinloss as
	(
		Select 
			pt.RollTranNo AS wRollTranNo, max(pt.CheckOutDT) as wRealEndTime, max(pt.UpdDt) as wUpdDt
		from 
			dbo.PitTran pt with (nolock)
		where 
			pt.RollTranNo in (Select wTranNo from cteRoll)
			AND pt.RecStatus <>'D'
		group by 
			pt.RollTranNo
	),
	 ctePitTranCapitalAmt AS (
		SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
		FROM  dbo.PitTranCapital  ptc 
		WHERE ptc.RecType='Capital'
		AND ptc.RecStatus = 'A'
		GROUP BY ptc.PitTranRID
        ),
	 ctePitTranLevelAmt AS (
		SELECT ptc.PitTranRID,SUM(ptc.amt) AS LeaveAmt   
		FROM  dbo.PitTranCapital  ptc 
		WHERE ptc.RecType='Leave'
		AND ptc.RecStatus = 'A'
		GROUP BY ptc.PitTranRID
        ),
	  ctePitTranSummary AS (
		SELECT pt.RowID, (ISNULL(ptl.LeaveAmt,0)-ISNULL(ptc.CapitalAmt,0)) AS WinLoss, ptr.Rolling
		FROM dbo.PitTran pt WITH (NOLOCK)
		LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
		LEFT JOIN ctePitTranCapitalAmt ptc ON ptc.PitTranRID = pt.RowID
		LEFT JOIN ctePitTranLevelAmt ptl ON ptl.PitTranRID = pt.RowID
		WHERE pt.RecStatus <>'D'
	)
	, cteWinlossR as
	(
		Select pt.RollTranNo AS wRollTranNo
			  ,ptc.ReferRID AS wCustomerRid
			  ,pt.CheckInDT AS wRealStartTime
			  ,pt.CheckOutDT AS wRealEndTime
			  ,ptsy.WinLoss AS wWinloss			
		from 
			dbo.PitTran pt with (nolock)
			--LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON (ptc.CustType IN ('CUST','WALKIN','TELBCUST') AND ptc.PitTranRID=pt.RowID AND pt.AgentType='AGENT') OR (ptc.PitTranRID=pt.RowID AND pt.AgentType='GAMBLERS')
			LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON ptc.PitTranRID=pt.RowID AND ptc.IsCust = 'Y'
			INNER JOIN ctePitTranSummary ptsy ON ptsy.RowID=pt.RowID 
		inner join 
			cteWinloss d on d.wRollTranNo=pt.RollTranNo 
								and d.wRealEndTime=pt.CheckOutDT
								and d.wUpdDt =pt.UpdDt
		WHERE pt.RecStatus <>'D'
	)
	, 
	cte as 
	 ( SELECT ISNULL(cust.CustName,a.wCName) AS wCustCName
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
		INNER JOIN RollsMary.dbo.mCompany AS com with (nolock) ON rt.wCompNo = com.wCompNo
		INNER JOIN RollsMary.dbo.mAgent a with (nolock) ON a.wAgentCodeIn = rt.wAgentCodeIn
		LEFT JOIN cteWinLossR AS winloss ON winloss.wRollTranNo=rt.wTranNo
		LEFT JOIN dbo.Customer AS cust with (nolock) on cust.RowID=winloss.wCustomerRid
		INNER JOIN RollsMary.dbo.mCage AS mc (NOLOCK) ON mc.wCageCodeIn = rt.wCageCodeIn		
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
