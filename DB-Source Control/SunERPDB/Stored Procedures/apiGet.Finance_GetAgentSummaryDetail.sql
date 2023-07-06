SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAgentSummaryDetail]
(
    @pAgentCodeIn VARCHAR(14),
	@pShowType    VARCHAR(20),     -- 類型(ROLLING(轉碼數)/ROLLING_INS(即出轉碼)/WINLOSS(上下數))
	@pMthType     VARCHAR(10),     -- 月份類型(CURMTH(本月)/LASTMTH(上月)) 
	@pPlayType    VARCHAR(3),      -- 金額類型(A(A數)/B(B數))  
	@pCurrCode    VARCHAR(3),      -- 貨幣
	@pIncludeDown VARCHAR(1),      -- 類型(S(自己)/D(只是下線))
	@pAppType VARCHAR(20)=''

	/*
        Finance App
		2.5 Get Agent Summary Detail 戶口概況-戶口轉碼/戶口上下數(詳情)

	   EXEC [apiGet].[Finance_GetAgentSummaryDetail] '3300010001', 'ROLLING','LASTMTH','B','HKD','D','MACAU'
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE  @sRtnLst AS TABLE
	(    
	    TotalAmount        NUMERIC(18,4) NOT NULL,   -- 總金額
		AgentCodeIn        VARCHAR(14),              -- 代理
		AgentCode_Display  NVARCHAR(20),             -- 戶口
		AgentCName         NVARCHAR(20),			 -- 戶口名稱
		Date               DATE,			         -- 日期 
		Amount             NUMERIC(18,4) NOT NULL	 -- 金額                      
	);


	--FOR DBML 
	
	  --Select * from @sRtnLst
	  --RETURN
	
    DECLARE @sAgentCodeIn varchar(14);
	SET @sAgentCodeIn = @pAgentCodeIn;

	----------CREATE TABLE  --------------
	CREATE TABLE #sRtnDataUEApps_GetAgentSummaryDetail
	 (  
	    TotalAmount        NUMERIC(18,4) NOT NULL,   -- 總金額
		AgentCodeIn        VARCHAR(14),              -- 代理
		AgentCode_Display  NVARCHAR(20),             -- 戶口
		AgentCName         NVARCHAR(20),			 -- 戶口名稱
		Date               DATE,			         -- 日期 
		Amount             NUMERIC(18,4) NOT NULL	 -- 金額    
      )

	CREATE TABLE #sAgentSummaryDetail (
		wAgentCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wDate     DATETIME2(7),
		wAmount   NUMERIC(18,4)
	)

	----------CREATE TABLE END --------------


    DECLARE @sAgentCode NVARCHAR(20) ,
			@sType VARCHAR(10),
		    @sYearMth VARCHAR(6),
			@sCutOffDate DATETIME = CONVERT(Date, GETDATE());

	SELECT  @sAgentCode =  ma.wAgentCode,
	        @sType = ma.wType 
	FROM Rollsmary.dbo.mAgent ma WITH (NOLOCK) 
	WHERE ma.wAgentCodeIn = @pAgentCodeIn

	IF (@sType != 'AGENT') BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn 
		FROM Rollsmary.dbo.mAgent ma WITH (NOLOCK) 
		WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

    -- Get YearMth
	SELECT @sYearMth = MAX(msp.wYear + msp.wMonth)
	FROM Rollsmary.dbo.mSettlePeriod msp
	WHERE GETDATE() BETWEEN msp.wStartDateTime AND msp.wEndDateTime

	IF @sYearMth IS NULL
	BEGIN
		SET @sYearMth = CONVERT(VARCHAR(4), YEAR(@sCutOffDate)) + RIGHT('0' + CAST(MONTH(@sCutOffDate) AS VARCHAR(2)), 2);
	END

	IF @pMthType = 'LASTMTH'
	BEGIN 
		SET @sYearMth = CONVERT(VARCHAR(6), CAST(DATEADD(MONTH,-1 , @sYearMth + '01') AS DATETIME2), 112) 
	END

    -- 下線戶口 ---
	SELECT v.wAgentCodeIn, v.wLvlAgentCodeIn
	INTO #sSubAgentCodeIn
	FROM Rollsmary.dbo.mAgentLevel v
	WHERE v.wLvlAgentCodeIn = @sAgentCodeIn
	      AND v.wEffectYearMth <= @sYearMth 
	      AND (v.wExpireYearMth = '' OR v.wExpireYearMth >= @sYearMth)
	      AND (   
		         (@pIncludeDown='S' AND v.wAgentCodeIn = @sAgentCodeIn)  OR 
				 (@pIncludeDown='D' AND v.wAgentCodeIn <> @sAgentCodeIn)
			  )

	DECLARE @sUseArch VARCHAR(1);
	SELECT  @sUseArch = RollsMary.dbo.fnGetUseArch(@sYearMth + '01')

	--感覺暫時不需要分到wTranNo那麼細，否則如果有兩個轉碼卡金額一樣，看起來像有重複數據，直接分到wDate就可以了
	;WITH cteAgentBalRollingDay AS(
		SELECT mabrd.wAgentCodeIn,
				mabrd.wDate,
				(CASE WHEN @pShowType = 'ROLLING' AND @pPlayType = 'A' THEN SUM(mabrd.wRollingAPlay)
						WHEN @pShowType = 'ROLLING' AND @pPlayType = 'B' THEN SUM(mabrd.wRollingBPlay)
						WHEN @pShowType = 'ROLLING_INS' AND @pPlayType = 'A' THEN SUM(mabrd.wRollingAPlay - mabrd.wRollingAPlay_WithoutInstant)
						WHEN @pShowType = 'ROLLING_INS' AND @pPlayType = 'B' THEN SUM(mabrd.wRollingBPlay - mabrd.wRollingBPlay_WithoutInstant)
						WHEN @pShowType = 'WINLOSS' AND @pPlayType = 'A' THEN SUM(mabrd.wWinLossAPlay)
						WHEN @pShowType = 'WINLOSS' AND @pPlayType = 'B' THEN SUM(mabrd.wWinLossBPlay)
						ELSE 0 END
				) AS wAmount
		FROM Rollsmary.dbo.mAgentBalRollingDay mabrd
		INNER JOIN #sSubAgentCodeIn ssa ON ssa.wAgentCodeIn = mabrd.wAgentCodeIn
		WHERE mabrd.wYearMth = @sYearMth AND
			  mabrd.wCurrCode = @pCurrCode
		GROUP BY mabrd.wAgentCodeIn,mabrd.wDate
	),cteTotalAmount AS(
		SELECT SUM(cabrd.wAmount) AS wTotalAmount
		FROM cteAgentBalRollingDay cabrd
	)
	INSERT INTO #sRtnDataUEApps_GetAgentSummaryDetail
	(
		TotalAmount,
		AgentCodeIn,
		AgentCode_Display,
		AgentCName,
		Date,
		Amount
	)
	SELECT ISNULL(cta.wTotalAmount,0),
			ma.wAgentCodeIn,
			ma.wAgentCode_Display,
			ma.wCName,
			cabrd.wDate,
			cabrd.wAmount
	FROM cteAgentBalRollingDay cabrd
	LEFT JOIN cteTotalAmount cta ON 1 = 1
	LEFT JOIN Rollsmary.dbo.mAgent ma ON ma.wAgentCodeIn = cabrd.wAgentCodeIn
	WHERE cabrd.wAmount <> 0

	SELECT * FROM  #sRtnDataUEApps_GetAgentSummaryDetail

	IF OBJECT_ID('tempdb..#sRtnDataUEApps_GetAgentSummaryDetail') IS NOT NULL
		DROP TABLE #sRtnDataUEApps_GetAgentSummaryDetail
	IF OBJECT_ID('tempdb..#sSubAgentCodeIn') IS NOT NULL
		DROP TABLE #sSubAgentCodeIn
	IF OBJECT_ID('tempdb..#sAgentSummaryDetail') IS NOT NULL
		DROP TABLE #sAgentSummaryDetail
	IF OBJECT_ID('tempdb..#tmpPitTranRoll') IS NOT NULL
		DROP TABLE #tmpPitTranRoll
	IF OBJECT_ID('tempdb..#TelebetTranAPlayBEX') IS NOT NULL
		DROP TABLE #TelebetTranAPlayBEX
	IF OBJECT_ID('tempdb..#sTelebetSessionBPlay') IS NOT NULL
		DROP TABLE #sTelebetSessionBPlay

END




GO
