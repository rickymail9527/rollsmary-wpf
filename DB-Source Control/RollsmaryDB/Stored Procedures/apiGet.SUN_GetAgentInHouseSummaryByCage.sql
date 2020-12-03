SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUN_GetAgentInHouseSummaryByCage]
(
	@pAgentCodeIn AS VARCHAR(14)
	,@pCurrCode varchar(3)
	,@pLocationGrp varchar(15)
	,@pType    VARCHAR(3)=''               --2018-05-31 OP#19539  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 轉碼類型
	--2018-06-25  @pType 1.沒Pass:  只出All  2.Pass"":  出All, A,  B 3.Pass什么出什么:  All,  出All,   A出A,  B出B)
	-- exec [apiGet].[SUN_GetAgentInHouseSummaryByCage] '1000010180', 'HKD', 'mac01','B'
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @RtnList TABLE (
		RowID          BIGINT,
		wCompNo_TT     VARCHAR(50),
		wCompNo        INT,
		wCompCName     NVARCHAR(30),
		wCageCodeIn_TT VARCHAR(50),
		wCageCodeIn    VARCHAR(14),
		wCageCName     NVARCHAR(30),
		wAgentCodeIn   VARCHAR(14),
		--wIOUAmount		NUMERIC(22,4) DEFAULT 0,
		wCurrCode_TT   VARCHAR(50),
		wCurrCode      VARCHAR(3),
		wRollingAmount NUMERIC(22, 4) DEFAULT 0,
		wType          VARCHAR(3)
	);
	-- End ---------------------------------------

	--dhml

	--SELECT *
	--FROM @RtnList;
	--RETURN;
	
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sYearMth varchar(6)
	declare @sAgentCodeIn varchar(14)

	-- Check Agent Exists
	if Not Exists (Select wAgentCodeIn from mAgentBal with (nolock) where wAgentCodeIn  = @pAgentCodeIn)
	begin
		Select * from @RtnList
		return 
	end 

	-- Get Current Date of Shift	   
    EXEC spqGetCurrShiftYearMth @sYearMth OUTPUT; 

	SELECT @sAgentCodeIn = @pAgentCodeIn

	CREATE TABLE #sRtn (
	   RowID		   BIGINT,
	   wCompNo_TT	   VARCHAR(50),
	   wCompNo	   INT,
	   wCompCName	   NVARCHAR(30),
	   wCageCodeIn_TT VARCHAR(50),
	   wCageCodeIn	   VARCHAR(14),
	   wCageCName	   NVARCHAR(30),
	   wAgentCodeIn   VARCHAR(14),
	   --wIOUAmount		NUMERIC(22,4) DEFAULT 0,
	   wCurrCode_TT   VARCHAR(50),
	   wCurrCode	   VARCHAR(3),
	   wRollingAmount NUMERIC(22, 4) DEFAULT 0
    );
		 
	-------------------------------------------------------------------------------------------------------------------------------
	
	SELECT wAgentCodeIn,wLvlAgentCodeIn
	INTO #sAgentLst
	FROM dbo.mAgentLevel
	WHERE wLvlAgentCodeIn = @sAgentCodeIn AND (
			wEffectYearMth <= @sYearMth
			AND (
				wExpireYearMth = ''
				OR wExpireYearMth >= @sYearMth
				)
			)

	--Select rd.wCompNo , rd.wCageCodeIn, rd.wCurrCode, sum(isnull(rd.wRolling,0)) as wAmount
	--INTO #sRolling
 --  	From mSettlePeriod s WITH (NOLOCK) 
	--	INNER JOIN eRollTranDtl rd WITH (NOLOCK) on rd.wPeriodCodeIn=s.wPeriodCodeIn
	--	INNER JOIN mCompany mc on mc.wCompNo = rd.wCompNo
	--	INNER JOIN #sAgentLst mal ON rd.wAgentCodeIn = mal.wAgentCodeIn
	--Where s.wYear+s.wMonth=@sYearMth 
	--	AND (rd.wCurrCode = @pCurrCode or @pCurrCode = '')
	--	AND (mc.wLocationGrp = @pLocationGrp or @pLocationGrp = '')
	--Group by rd.wCompNo, rd.wCageCodeIn, rd.wCurrCode 

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@sYearMth + '01')

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArchRollTran VARCHAR(1);							

	SET @sTable = 'eRollTran';
	SET @sDateTime = @sYearMth + '01';
	EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                        @pDateTime = @sDateTime, -- varchar(20)
								@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;With cteAllRollTranDtl AS
	(
		Select RowID,wTranNo, wCompNo, wCageCodeIn, wCurrCode, wRolling, wPeriodCodeIn, wAgentCodeIn, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID,wTranNo, wCompNo, wCageCodeIn, wCurrCode, wRolling, wPeriodCodeIn, wAgentCodeIn, wYear, wMonth from dbo.eRollTranDtl WITh (nolock)
	),cteAllRollTran AS 
	(
	    Select RowID, wAgentCodeIn, wTranNo, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wShowType from dbo.eRollTran WITH (nolock)
	)
	SELECT
	   rd.wCompNo,
	   rd.wCageCodeIn,
	   rd.wCurrCode,
	   rd.wRolling,
	   rd.wPeriodCodeIn,
	   rd.wAgentCodeIn,
	   rt.wShowType
    INTO #sRollTranDtl
    FROM cteAllRollTranDtl AS rd WITH (NOLOCK)    
    INNER JOIN mCompany mc ON mc.wCompNo = rd.wCompNo
	LEFT JOIN cteAllRollTran rt ON rt.wTranNo = rd.wTranNo
    WHERE rd.wYear + rd.wMonth = @sYearMth
    AND (   rd.wCurrCode = @pCurrCode
			   OR @pCurrCode = ''
		    )
		AND (   mc.wLocationGrp = @pLocationGrp
			   OR @pLocationGrp = ''
		    );

    /* SELECT
	   rd.wCompNo,
	   rd.wCageCodeIn,
	   rd.wCurrCode,
	   SUM(ISNULL(rd.wRolling, 0)) AS wAmount
    INTO #sRolling
    FROM #sRollTranDtl rd
    INNER JOIN #sAgentLst mal ON rd.wAgentCodeIn = mal.wAgentCodeIn
    GROUP BY rd.wCompNo,rd.wCageCodeIn,rd.wCurrCode */

   ;WITH cteRolling AS 
   ( 
    SELECT
	   rd.wCompNo,
	   rd.wCageCodeIn,
	   rd.wCurrCode,
	   SUM(ISNULL(rd.wRolling, 0)) AS wAmount,
	   SUM(CASE WHEN ISNULL(rd.wShowType,'') IN ('','BX','E') THEN ISNULL(rd.wRolling, 0) ELSE 0 END) AS wAmountA,  -- 2018-05-28 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
	   SUM(CASE WHEN ISNULL(rd.wShowType,'') IN ('B','BG','BE') THEN ISNULL(rd.wRolling, 0) ELSE 0 END) AS wAmountB, -- 2018-05-28 OP#19300
       wType = CASE WHEN ISNULL(rd.wShowType,'') in ('','BX','E') THEN 'A' WHEN ISNULL(rd.wShowType,'') in ('B','BG','BE') THEN 'B' END
	FROM #sRollTranDtl rd
    INNER JOIN #sAgentLst mal ON rd.wAgentCodeIn = mal.wAgentCodeIn
    GROUP BY rd.wCompNo,rd.wCageCodeIn,rd.wCurrCode,CASE WHEN ISNULL(rd.wShowType,'') in ('','BX','E') THEN 'A' WHEN ISNULL(rd.wShowType,'') in ('B','BG','BE') THEN 'B' END
	)
	SELECT * INTO  #sRolling FROM cteRolling


	INSERT INTO
    	@RtnList
    			( RowID,
    			  wCompNo_TT,
    			  wCompNo,
    			  wCompCName,
    			  wCageCodeIn_TT,
    			  wCageCodeIn,
    			  wCageCName,
    			  wAgentCodeIn,
    			  wCurrCode_TT,
    			  wCurrCode,
    			  wRollingAmount,wType )
  SELECT  ROW_NUMBER() OVER (ORDER BY wSortSeq) AS RowID,wCompNo_TT,wCompNo,wCompCName,wCageCodeIn_TT,wCageCodeIn
         ,wCageCName,wAgentCodeIn,wCurrCode_TT,wCurrCode,wRollingAmount,wType FROM (
	SELECT 
		'TT_COMPANY' as wCompNo_TT,
        comp.wCompNo, 
		comp.wCName AS wCompCName, 
		'TT_CAGE' as wCageCodeIn_TT,
        cage.wCageCodeIn,
		cage.wCName AS wCageCName,
        @sAgentCodeIn AS wAgentCodeIn,
		'TT_CURRENCY' as wCurrCode_TT,
		rolling.wCurrCode,
        ISNULL(rolling.wAmount, 0) AS wRollingAmount, 
		'All' as wType,comp.wSortSeq
    FROM dbo.mCage AS cage (NOLOCK)
	LEFT JOIN mCompany comp WITH (NOLOCK) ON comp.wCompNo = cage.wCompNo
    LEFT JOIN #sRolling AS rolling ON rolling.wCompNo  = comp.wCompNo AND rolling.wCageCodeIn = cage.wCageCodeIn
	where comp.wStatus='A' and comp.wNotForRolling = 0 AND cage.wStatus = 'A'  AND ISNULL(rolling.wAmount, 0) <> 0 
	      AND (ISNULL(@pType,'') = 'All' OR ISNULL(@pType,'') = '')
	UNION ALL   -- 2018-05-28 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
	SELECT 
		'TT_COMPANY' as wCompNo_TT,
        comp.wCompNo, 
		comp.wCName AS wCompCName, 
		'TT_CAGE' as wCageCodeIn_TT,
        cage.wCageCodeIn,
		cage.wCName AS wCageCName,
        @sAgentCodeIn AS wAgentCodeIn,
		'TT_CURRENCY' as wCurrCode_TT,
		rolling.wCurrCode,
        ISNULL(rolling.wAmountA, 0) AS wRollingAmount, 
		'A' as wType,comp.wSortSeq
    FROM dbo.mCage AS cage (NOLOCK)
	LEFT JOIN mCompany comp WITH (NOLOCK) ON comp.wCompNo = cage.wCompNo
    LEFT JOIN #sRolling AS rolling ON rolling.wCompNo  = comp.wCompNo AND rolling.wCageCodeIn = cage.wCageCodeIn
	where comp.wStatus='A' and comp.wNotForRolling = 0 AND cage.wStatus = 'A' AND ISNULL(rolling.wAmount, 0) <> 0
	     AND (ISNULL(@pType,'') = 'A' OR (@pType IS NOT NULL AND @pType = ''))  AND rolling.wType = 'A' --2018-06-25  @pType 1.沒Pass:  只出All  2.Pass"":  出All, A,  B 3.Pass什么出什么:  All,  出All,   A出A,  B出B)
	UNION ALL  -- 2018-05-28 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
	SELECT 
		'TT_COMPANY' as wCompNo_TT,
        comp.wCompNo, 
		comp.wCName AS wCompCName, 
		'TT_CAGE' as wCageCodeIn_TT,
        cage.wCageCodeIn,
		cage.wCName AS wCageCName,
        @sAgentCodeIn AS wAgentCodeIn,
		'TT_CURRENCY' as wCurrCode_TT,
		rolling.wCurrCode,
        ISNULL(rolling.wAmountB, 0) AS wRollingAmount, 
		'B' as wType,comp.wSortSeq
    FROM dbo.mCage AS cage (NOLOCK)
	LEFT JOIN mCompany comp WITH (NOLOCK) ON comp.wCompNo = cage.wCompNo
    LEFT JOIN #sRolling AS rolling ON rolling.wCompNo  = comp.wCompNo AND rolling.wCageCodeIn = cage.wCageCodeIn
	where comp.wStatus='A' and comp.wNotForRolling = 0 AND cage.wStatus = 'A' AND ISNULL(rolling.wAmount, 0) <> 0
	      AND (ISNULL(@pType,'') = 'B' OR (@pType IS NOT NULL AND @pType = ''))  AND rolling.wType = 'B' --2018-06-25  @pType 1.沒Pass:  只出All  2.Pass"":  出All, A,  B 3.Pass什么出什么:  All,  出All,   A出A,  B出B)
	) AS roll

    --------------------------------------------------------------------------------------------------------------
    INSERT INTO
    	@RtnList
    			( RowID,
    			  wCompNo_TT,
    			  wCompNo,
    			  wCompCName,
    			  wCageCodeIn_TT,
    			  wCageCodeIn,
    			  wCageCName,
    			  wAgentCodeIn,
    			  wCurrCode_TT,
    			  wCurrCode,
    			  wRollingAmount,wType )
    SELECT
    	0 AS RowID,
		'TT_COMPANY' as wCompNo_TT,
		0 as CompNo,
		N'總計' AS CompCName, 
		'TT_CAGE' as wCageCodeIn_TT,
		'' as wCageCodeIn,
		N'總計' AS wCageCName, 
        @sAgentCodeIn AS AgentCodeIn,
		--SUM(wIOUAmount) AS wIOUAmount,
		'TT_CURRENCY' as wCurrCode_TT,
		wCurrCode,
        SUM(wRollingAmount) AS wRollingAmount,wType        
    FROM
    	@RtnList 
	GROUP BY wCurrCode ,wType
    --------------------------------------------------------------------------------------------------------------
	-- Return
	SELECT * FROM @RtnList --where wRollingAmount<>0 
	order by RowID  

	
	IF object_id('tempdb..#sAgentLst') IS NOT NULL
		DROP TABLE #sAgentLst
	IF object_id('tempdb..#sRolling') IS NOT NULL
		DROP TABLE #sRolling
	IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
		DROP TABLE #sRtn;
     IF OBJECT_ID('tempdb..#sRollTranDtl') IS NOT NULL
	     DROP TABLE #sRollTranDtl;
END

SET ANSI_NULLS ON





GO
