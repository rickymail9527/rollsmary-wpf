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

	-- exec [apiGet].[SUN_GetSubAgentRolling] '1000010180', '', 'A','ALL'


	@pAgentCodeIn	VARCHAR(14),
	@pCurrCode		VARCHAR(3),
	@pIncludeUnder	VARCHAR(5)='S',		-- Default = S, [轉碼/借貸/營運海外] 包括下線
										--(S = 個人[自己],  A = 全部[自己+他的下線], D = 只是下線) 
    @pType          VARCHAR(3)=''       --2018-05-31 OP#19539  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 轉碼類型
	--2018-06-25  @pType 1.沒Pass:  只出All  2.Pass"":  出All, A,  B 3.Pass什么出什么:  All,  出All,   A出A,  B出B)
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
	--	wCustCName        NVARCHAR(30)   NOT NULL,
	--	wType			  VARCHAR(3)						--20180528 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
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
	SELECT @pYear = MAX(wYear), @pMonth = MAX(wMonth) FROM RollsMary.dbo.mSettlePeriod sp  WITH (NOLOCK) WHERE GETDATE() BETWEEN sp.wStartDateTime AND sp.wEndDateTime
	
	SET @sYearMth = @pYear + @pMonth;



	/*
	
	SET @sYearMth = convert(varchar(4),Year(@sCutOffDate)) + right('0' + cast(month(@sCutOffDate) as varchar(2)),2);
	set @pYear = convert(varchar(4),Year(@sCutOffDate))
	set @pMonth = right('0' + cast(month(@sCutOffDate) as varchar(2)),2)
	*/
	--######Testing purpose
	--IF 1=1--@@SERVERNAME = 'V2-DB01'
	--BEGIN
		--SET @sYearMth = '201510';
		--set @pYear = '2015'
		--set @pMonth = '10'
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
	
	-- SELECT * INTO #subAgentCodeIn FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y', '', @sAgentCodeIn, 0, 'N')

	   SELECT *
	   INTO #subAgentCodeIn
	   FROM RollsMary.dbo.mAgentLevel
	   WHERE wLvlAgentCodeIn = @sAgentCodeIn
		    AND ((	wExpireYearMth >= @sYearMth
				   AND wEffectYearMth <= @sYearMth
			    )
			    OR ISNULL(wExpireYearMth, '') = ''
			   );
	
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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@sYearMth + '01')

		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchTelebetTranInfo_EasyBet VARCHAR(1),
				@sUseArchTelebetTran VARCHAR(1),
				@sUseArchRollTran VARCHAR(1);							

		SET @sTable = 'eTelebetTranInfo_EasyBet';
		SET @sDateTime = @sYearMth + '01';
		EXEC RollsMary.spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchTelebetTranInfo_EasyBet OUTPUT;	--varchar(1)

		SET @sTable = 'eTelebetTran';
		SET @sDateTime = @sYearMth + '01';
		EXEC RollsMary.spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchTelebetTran OUTPUT;	--varchar(1)

		SET @sTable = 'eRollTran';
		SET @sDateTime = @sYearMth + '01';
		EXEC RollsMary.spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	-- Get Rolling (by Cust)
	;With cteAllRollTran AS
	(
		Select wAgentCodeIn, wCompNo, wCageCodeIn, wTranNo, wCurrCode,wInDateTime,wOutDateTime , wShowType, wTelbSessionID from RollsMary.arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select wAgentCodeIn, wCompNo, wCageCodeIn, wTranNo, wCurrCode,wInDateTime,wOutDateTime , wShowType, wTelbSessionID from RollsMary.dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID,wRolling, wYear, wMonth , wTranNo, wCurrCode from RollsMary.arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID,wRolling, wYear, wMonth , wTranNo, wCurrCode from RollsMary.dbo.eRollTranDtl WITH (nolock)
	),cteRollTranDtlRatio AS --2018-06-05 OP#19539 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 轉碼類型
		(
			SELECT RowID, wReferRID,wRollInput  FROM RollsMary.arch.vwRollTranDtlRatio WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			SELECT RowID, wReferRID,wRollInput  FROM RollsMary.dbo.eRollTranDtlRatio WITH (nolock) 
		)
	SELECT
	   rt.wAgentCodeIn,
	   rt.wCompNo,
	   rt.wCageCodeIn,
	   rt.wTranNo,
	   (CASE WHEN ISNULL(rt.wShowType,'') IN ('', 'BX', 'E') THEN rd.wRolling ELSE 0 END) AS wRollingAPlay,    	   --20180528 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
	   (CASE WHEN ISNULL(rt.wShowType,'') IN ('BG','B','BE') THEN rd.wRolling ELSE 0 END) AS wRollingBPlay,		   --20180528 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
	   --rtdr.wRollInput as wRolling,--2018-06-05 OP#19539
	   rd.wRolling, --2018-07-11 OP#20467 參考sp:GetAgentSummary_RollingAmt,查數易的轉碼概況
	   rt.wCurrCode,
	   rt.wInDateTime,
	   rt.wOutDateTime,
	   rt.wTelbSessionID,
	   wType = CASE WHEN ISNULL(rt.wShowType,'') IN ('', 'BX', 'E') THEN  'A' WHEN ISNULL(rt.wShowType,'') IN ('BG','B','BE') THEN 'B' END
    INTO #sAllRoll
	FROM cteAllRollTranDtl rd WITH (NOLOCK)
		--cteRollTranDtlRatio rtdr WITH (INDEX(PI_eRollTranDtlRatio02) NOLOCK) -- 2018-06-05 OP#19539
  --  INNER JOIN cteAllRollTranDtl rd WITH (NOLOCK) ON rtdr.wReferRID = rd.RowID
    INNER JOIN cteAllRollTran rt WITH (NOLOCK) ON rt.wTranNo = rd.wTranNo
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
		  SUM(rt.wRollingAPlay) AS wRollingAPlay,		--20180528 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
		  SUM(rt.wRollingBPlay) AS wRollingBPlay,		--20180528 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
		  SUM(rt.wRolling) AS wRolling,
		  rt.wCurrCode,
		  rt.wInDateTime,
		  rt.wOutDateTime,
		  rt.wTelbSessionID,
		  rt.wType
	   FROM #sAllRoll rt
	   INNER JOIN #subAgentCodeIn al ON rt.wAgentCodeIn = al.wAgentCodeIn
	   GROUP BY rt.wAgentCodeIn,
			  rt.wCompNo,
			  rt.wCageCodeIn,
			  rt.wTranNo,
			  rt.wCurrCode,
			  rt.wInDateTime,
			  rt.wOutDateTime,
			  rt.wTelbSessionID,
			  rt.wType
		
	),cteTelebetTranInfo_EasyBet AS(
		SELECT vttieb.wSessionID, vttieb.wType, vttieb.wWinLoss FROM RollsMary.arch.vwTelebetTranInfo_EasyBet vttieb WITH(NOLOCK) WHERE @sUseArchTelebetTranInfo_EasyBet = 'Y'
		UNION ALL
		Select ettieb.wSessionID, ettieb.wType, ettieb.wWinLoss from RollsMary.dbo.eTelebetTranInfo_EasyBet ettieb WITH(NOLOCK)
	),cteTelebetTran AS(
		SELECT vtt.wSessionID, vtt.wCustomerRid FROM RollsMary.arch.vwTelebetTran vtt WITH(NOLOCK) WHERE @sUseArchTelebetTran = 'Y'
		UNION ALL
		SELECT ett.wSessionID, ett.wCustomerRid FROM RollsMary.dbo.eTelebetTran ett WITH(NOLOCK)
	), cteWinloss as
	(
		Select 
			pt.RollTranNo AS wRollTranNo, max(pt.CheckOutDT) as wRealEndTime, max(pt.UpdDT) as wUpdDt
		from 
			dbo.PitTran pt WITH (nolock)
		where 
			pt.RollTranNo in (Select wTranNo from cteRoll)
			AND pt.RecStatus <>'D'
		group by 
			pt.RollTranNo
	),cteAllRollTran AS					-- 20180530 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type 
	(
		Select wAgentCodeIn, wCompNo, wCageCodeIn, wTranNo, wCurrCode,wInDateTime,wOutDateTime , wShowType, wTelbSessionID from RollsMary.arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select wAgentCodeIn, wCompNo, wCageCodeIn, wTranNo, wCurrCode,wInDateTime,wOutDateTime , wShowType, wTelbSessionID from RollsMary.dbo.eRollTran WITH (nolock)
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
	cteWinlossR_Cust as
	(
		Select pt.RollTranNo AS wRollTranNo
			  ,ptc.ReferRID AS wCustomerRid
			  ,pt.CheckInDT AS wRealStartTime
			  ,pt.CheckOutDT AS wRealEndTime
			  ,(ISNULL(ptl.LeaveAmt,0)- ISNULL(ptc1.CapitalAmt,0)) AS wWinloss
			  ,(CASE WHEN ISNULL(ert.wShowType, '') IN ('', 'BX', 'E') THEN (ISNULL(ptl.LeaveAmt,0)- ISNULL(ptc1.CapitalAmt,0)) ELSE 0 END) AS wWinlossAPaly				  -- 20180530 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
			  ,(CASE WHEN ISNULL(ert.wShowType, '') IN ('B', 'BG', 'BE') THEN (ISNULL(ptl.LeaveAmt,0)- ISNULL(ptc1.CapitalAmt,0)) ELSE 0 END)  AS wWinlossBPlay			  -- 20180530 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type		
		from 
		dbo.PitTran pt with (nolock)
		--LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
		LEFT JOIN  ctePitTranCapitalAmt ptc1  ON ptc1.PitTranRID = pt.RowID
	    LEFT JOIN  ctePitTranLevelAmt ptl ON ptl.PitTranRID = pt.RowID
		LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON ptc.PitTranRID=pt.RowID AND ptc.IsCust = 'Y'
		inner join 
			cteWinloss d on d.wRollTranNo=pt.RollTranNo 
								and d.wRealEndTime=pt .CheckOutDT 
								and d.wUpdDt = pt.UpdDT 	
		INNER JOIN RollsMary.dbo.eRollTran AS ert ON pt.RollTranNo = ert.wTranNo	-- 20180530 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type 
		WHERE pt.RecStatus <>'D'
	)
	, cteWinlossR_EasyBet AS(--2018-03-01 OP#16195, [一熊API] 加返回好易投相關的數據 
		SELECT r.wTranNo AS wRollTranNo, tt.wCustomerRid, NULL AS wRealStartTime, NULL AS wRealEndTime, SUM(ttieb.wWinLoss) AS wWinLoss,
				-- 20180530 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type 
			   ISNULL(SUM(CASE WHEN ISNULL(ert.wTelbSessionID, '') <> '' AND ISNULL(ert.wShowType, '') IN ('', 'BX', 'E') THEN IIF(tt.wSessionID IS NULL, 0,ttieb.wWinLoss) ELSE 0 END), 0) AS wWinLossAPlay,
			   ISNULL(SUM(CASE WHEN ISNULL(ert.wTelbSessionID, '') <> '' AND ISNULL(ert.wShowType, '') IN ('B', 'BG', 'BE') THEN IIF(tt.wSessionID IS NULL, 0,ttieb.wWinLoss) ELSE 0 END), 0) AS wWinLossBPlay	
		FROM cteRoll r
		INNER JOIN cteTelebetTran tt ON tt.wSessionID = r.wTelbSessionID
		INNER JOIN cteTelebetTranInfo_EasyBet ttieb ON ttieb.wSessionID = r.wTelbSessionID
		INNER JOIN cteAllRollTran AS ert ON r.wTranNo = ert.wTranNo							-- 20180530 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type 
		WHERE ttieb.wType = 'DAY_END_SETTLE'
		GROUP BY r.wTranNo, tt.wCustomerRid
	)
	,cteWinlossR AS ( --2018-03-01 OP#16195, [一熊API] 加返回好易投相關的數據 
		SELECT wrc.wRollTranNo,wrc.wCustomerRid,wrc.wRealStartTime,wrc.wRealEndTime,wrc.wWinLoss,wrc.wWinlossAPaly,wrc.wWinlossBPlay FROM cteWinlossR_Cust wrc 
		UNION ALL
		SELECT wreb.wRollTranNo,wreb.wCustomerRid,wreb.wRealStartTime,wreb.wRealEndTime,wreb.wWinLoss,wreb.wWinLossAPlay,wreb.wWinLossBPlay  FROM cteWinlossR_EasyBet wreb
	)
	,ctePitTranCustType AS (
		SELECT pt.RowID,pt.RollTranNo,ptc.CustType,ptc.CustName FROM dbo.PitTran pt 
		LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON ptc.PitTranRID=pt.RowID AND ptc.IsCust = 'Y'
		WHERE pt.RecStatus <>'D'
	),cte as 
	 ( SELECT (CASE WHEN ptct.CustType IN ('OWNER','AUTH','BOSS') THEN ma.wCName WHEN ptct.CustType = 'CUST' THEN cust.CustName WHEN ptct.CustType  ='TELBCUST' THEN mc1.wTelbCustomerID ELSE ptct.CustName END)  AS wCustCName
			,'TT_COMPANY' as wCompNo_TT
			,com.wCompNo
			,com.wCName AS wCompCName
			,'TT_CAGE' as wCageCodeIn_TT
			,mc.wCageCodeIn
			,mc.wCName AS wCageCName
			,ISNULL(winloss.wRealStartTime,rt.wInDateTime) AS wCheckInDateTime
			,ISNULL(winloss.wRealEndTime,rt.wOutDateTime) AS wCheckOutDateTime
			,ISNULL(winloss.wWinloss,0) AS wWinLoss
			,ISNULL(winloss.wWinlossAPaly,0) AS wWinLossAPaly					  -- 20180530 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
			,ISNULL(winloss.wWinlossBPlay,0) AS wWinLossBPlay					  -- 20180530 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type	
			,rt.wRollingAPlay						--20180528 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
			,rt.wRollingBPlay						--20180528 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
			,rt.wRolling AS wRoll
			,rt.wAgentCodeIn AS wAgentCodeIn
			,a.wAgentCode AS wAgentCode
			,a.wCName AS wAgentCName
			,'TT_CURRENCY' as wCurrCode_TT
			,rt.wCurrCode AS wCurrCode
			,rt.wType
			--only take 1 record from each endtime group
			,ROW_NUMBER() OVER (
				PARTITION BY winloss.wRealEndTime ORDER BY winloss.wRealEndTime DESC
				) AS rn
		FROM cteRoll rt
		INNER JOIN RollsMary.dbo.mCompany AS com with (nolock) ON rt.wCompNo = com.wCompNo
		INNER JOIN RollsMary.dbo.mAgent a with (nolock) ON a.wAgentCodeIn = rt.wAgentCodeIn
		LEFT JOIN cteWinLossR AS winloss ON winloss.wRollTranNo=rt.wTranNo
		LEFT JOIN ctePitTranCustType ptct ON rt.wTranNo=ptct.RollTranNo 			
		LEFT JOIN dbo.Customer AS   cust with (nolock) on cust.RowID=winloss.wCustomerRid AND ptct.CustType = 'CUST'
		LEFT JOIN RollsMary.dbo.mAgent AS ma ON winloss.wCustomerRid = ma.RowID AND ptct.CustType IN ('OWNER','AUTH','BOSS')
		LEFT JOIN RollsMary.dbo.mCustomer mc1 ON  winloss.wCustomerRid = mc1.RowID AND ptct.CustType ='TELBCUST'	
		INNER JOIN RollsMary.dbo.mCage AS mc (NOLOCK) ON mc.wCageCodeIn = rt.wCageCodeIn	
		)
	-- 20180528 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
	--SELECT *
	--FROM cte
	----WHERE rn = 1
	--ORDER BY wCheckOutDateTime DESC
	,cteResult AS (
		SELECT	wCustCName, wCompNo_TT, wCompNo, wCompCName, wCageCodeIn_TT, wCageCodeIn, wCageCName, wCheckInDateTime, wCheckOutDateTime,wWinLossAPaly AS  wWinLoss,
				wRollingAPlay AS  wRoll, wAgentCodeIn, wAgentCode, wAgentCName, wCurrCode_TT, wCurrCode, rn ,'A' AS wType
		FROM cte
		WHERE (ISNULL(@pType,'') = 'A' OR (@pType IS NOT NULL AND @pType = '')) AND wType = 'A' --2018-06-25  @pType 1.沒Pass:  只出All  2.Pass"":  出All, A,  B 3.Pass什么出什么:  All,  出All,   A出A,  B出B)
		UNION ALL
		SELECT	wCustCName, wCompNo_TT, wCompNo, wCompCName, wCageCodeIn_TT, wCageCodeIn, wCageCName, wCheckInDateTime, wCheckOutDateTime, wWinLossBPlay AS  wWinLoss,
				wRollingBPlay AS wRoll, wAgentCodeIn, wAgentCode, wAgentCName, wCurrCode_TT, wCurrCode, rn,'B'  AS wType
		FROM cte
		WHERE (ISNULL(@pType,'') = 'B' OR (@pType IS NOT NULL AND @pType = ''))  AND wType = 'B' --2018-06-25  @pType 1.沒Pass:  只出All  2.Pass"":  出All, A,  B 3.Pass什么出什么:  All,  出All,   A出A,  B出B)
		UNION ALL
		SELECT	wCustCName, wCompNo_TT, wCompNo, wCompCName, wCageCodeIn_TT, wCageCodeIn, wCageCName, wCheckInDateTime, wCheckOutDateTime, wWinLoss,
				wRoll, wAgentCodeIn, wAgentCode, wAgentCName, wCurrCode_TT, wCurrCode, rn,'All'  AS wType
		FROM cte
		WHERE ISNULL(@pType,'') = 'All' OR ISNULL(@pType,'') = ''
	)
	SELECT *
	FROM cteResult
	ORDER BY wCheckOutDateTime DESC





	IF OBJECT_ID('tempdb..#subAgentCodeIn') IS NOT NULL
		DROP TABLE #subAgentCodeIn
	IF OBJECT_ID('tempdb..#sAllRoll') IS NOT NULL
		DROP TABLE #sAllRoll
		
	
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
