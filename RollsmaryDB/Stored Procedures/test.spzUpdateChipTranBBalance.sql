SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[spzUpdateChipTranBBalance]
(
	/*
		Select * from mAgent Where wType ='AGENT' And wStatus='A' And wAgentCode_Old='AA1'
		exec util.spzUpdateChipTranBBalance '02/01/2013', '12/30/2013', '', '1000010180', 0 , 'N'
		exec util.spzUpdateChipTranBBalance '02/01/2012', '12/30/2014', '', '1000010180', 0 , 'N'		
	*/
	@pFDatetime	AS		DATETIME,
    @pTDatetime AS		DATETIME,
	@pLineGrp AS		NVARCHAR(10),
	@pAgentCodeIn	    as varchar(14) = '',
    @pCompNo AS			INT,
    @pIsUpdate			VARCHAR(1) = 'N'
)
AS
BEGIN
	SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    ----------------------------------------------------------------------------------------
	-- Skip all trigger
	declare @sContext_info varbinary(128)
	set @sContext_info = cast('skipTableLog' as varbinary(128))
	set Context_info @sContext_info
	----------------------------------------------------------------------------------------
	-- UPDATE mAgentBal to keep mAgentBal & eChipTran consistence
	;WITH cteCalAgentBal AS (
		SELECT
			wAgentCodeIn, wCompNo, wCurrCode,
			SUM(CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END * ROUND(wCashChip,4)) AS wCashChip,
			SUM(CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END * ROUND(wCashChip,4) * CASE WHEN wStoreType = 'STORE_C' THEN 1 ELSE 0 END) AS wChip_Store,
			SUM(CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END * ROUND(wCashChip,4) * CASE WHEN wStoreType = 'WIN' THEN 1 ELSE 0 END) AS wChip_Win
		FROM
			eChipTran WITH (NOLOCK)
		WHERE 
			wType='B'
			And (@pAgentCodeIn = '' Or wAgentCodeIn=@pAgentCodeIn)
		GROUP BY
			wAgentCodeIn, wCompNo, wCurrCode
	)
	----
	UPDATE
		ab
	SET
		ab.wStoreCashChip = cab.wCashChip
		,ab.wChip_Store = cab.wChip_Store
		,ab.wChip_Win = cab.wChip_Win
	FROM
		mAgentBal ab 
	INNER JOIN
		cteCalAgentBal cab ON ab.wAgentCodeIn = cab.wAgentCodeIn AND ab.wCompNo = cab.wCompNo And ab.wCurrCode = cab.wCurrCode
	WHERE 
		(ab.wStoreCashChip != cab.wCashChip
		OR ab.wChip_Store != cab.wChip_Store
		OR ab.wChip_Win != cab.wChip_Win)
		And (@pAgentCodeIn = '' Or ab.wAgentCodeIn=@pAgentCodeIn)

	----------------------------------------------------------------------------------------
	SELECT
    	IDENTITY(INT) AS wUpdateID
		, ct.RowID
		, ct.wCompNo
		, ct.wAgentCodeIn
		, ct.wCurrCode
		, ct.wCashChip
		, ct.wTranType
		, ct.wStoreType

		, ct.wTotSetAmt_Cash
		, ct.wGrpTotAmt_Cash
		, ct.wLocGrpTotAmt_Cash

		, ct.wTotAmt_Store		
		, ct.wGrpTotAmt_Store	
		, ct.wLocTotAmt_Store	

		, ct.wTotAmt_Win		
		, ct.wGrpTotAmt_Win	
		, ct.wLocTotAmt_Win	
    INTO
    	#sUpdateSet
    FROM
		eChipTran ct WITH (NOLOCK)
	INNER JOIN
		mAgent a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn
	WHERE
		ct.wType = 'B'
	AND 
    	(@pAgentCodeIn = '' Or ct.wAgentCodeIn=@pAgentCodeIn)
	AND
		(ISNULL(@pLineGrp, '') = '' OR a.wLineGrp = @pLineGrp)
	AND 
    	wCurDateTime BETWEEN ISNULL(@pFDatetime, '19900101') AND ISNULL(@pTDatetime, GETDATE())
	AND
		(ct.wCompNo=@pCompNo OR @pCompNo = 0)
	ORDER BY ct.wCurDateTime, ct.RowID

	--For Update by Seq
	CREATE CLUSTERED INDEX index_name
	ON #sUpdateSet (wUpdateID)
select * from #sUpdateSet;return;
	----------------------------------------------------
	DECLARE 
	@sRunAgent int = 0
	, @sRunAmt_Cash NUMERIC(18,4) = 0
	, @sRunAmt_Store NUMERIC(18,4) = 0
	, @sRunAmt_Win NUMERIC(18,4) = 0

	-- Update wTotSetAmt_Cash
	SELECT 
	IDENTITY(INT) AS wRunAgentID
	,wAgentCodeIn
	,wCompNo
	,wCurrCode
	,MIN(wUpdateID) as wUpdateID
	INTO #sUpdateAgentComp
	FROM  #sUpdateSet 
	GROUP BY wAgentCodeIn,wCompNo,wCurrCode

	--本廳結存--------------------------------------------------
	WHILE (@sRunAgent < (SELECT COUNT(*) FROM #sUpdateAgentComp))
	BEGIN

		SET @sRunAmt_Cash = 0
		SET @sRunAmt_Store = 0
		SET @sRunAmt_Win = 0

		-- Get Last wTotSetAmt_Cash
		SELECT @sRunAmt_Cash = (
			SELECT SUM(CASE WHEN wTranType = 'CS' THEN 1 ELSE - 1 END * wCashChip)
			FROM eChipTran WITH (NOLOCK)
			WHERE wType = 'B'
				AND wAgentCodeIn = ct.wAgentCodeIn
				AND wCompNo = ct.wCompNo
				AND wCurrCode = ct.wCurrCode
				AND wCurDateTime < ct.wCurDateTime
			),
			@sRunAmt_Store = (
			SELECT SUM(CASE WHEN wTranType = 'CS' THEN 1 ELSE - 1 END * wCashChip * CASE WHEN wStoreType = 'STORE_C' THEN 1 ELSE 0 END)
			FROM eChipTran WITH (NOLOCK)
			WHERE wType = 'B'
				AND wAgentCodeIn = ct.wAgentCodeIn
				AND wCompNo = ct.wCompNo
				AND wCurrCode = ct.wCurrCode
				AND wCurDateTime < ct.wCurDateTime
			),
			@sRunAmt_Win = (
			SELECT SUM(CASE WHEN wTranType = 'CS' THEN 1 ELSE - 1 END * wCashChip * CASE WHEN wStoreType = 'WIN' THEN 1 ELSE 0 END)
			FROM eChipTran WITH (NOLOCK)
			WHERE wType = 'B'
				AND wAgentCodeIn = ct.wAgentCodeIn
				AND wCompNo = ct.wCompNo
				AND wCurrCode = ct.wCurrCode
				AND wCurDateTime < ct.wCurDateTime
			)
		FROM #sUpdateAgentComp ac
		INNER JOIN #sUpdateSet us
			ON ac.wUpdateID = us.wUpdateID
		INNER JOIN eChipTran ct
			ON us.RowID = ct.RowID
		WHERE AC.wRunAgentID = @sRunAgent + 1
		
		-- Case when first record
		Set @sRunAmt_Cash = isnull(@sRunAmt_Cash,0)
		Set @sRunAmt_Store = isnull(@sRunAmt_Store,0)
		Set @sRunAmt_Win = isnull(@sRunAmt_Win,0)
		
		UPDATE
			tmpCT
		SET
			wTotSetAmt_Cash = @sRunAmt_Cash 
			,@sRunAmt_Cash = @sRunAmt_Cash + (CASE WHEN wTranType='CS' THEN 1 ELSE -1 END * wCashChip)
			,wTotAmt_Store = @sRunAmt_Store 
			,@sRunAmt_Store = @sRunAmt_Store + (CASE WHEN wTranType='CS' THEN 1 ELSE -1 END * wCashChip * CASE WHEN wStoreType = 'STORE_C' THEN 1 ELSE 0 END)
			,wTotAmt_Win = @sRunAmt_Win 
			,@sRunAmt_Win = @sRunAmt_Win + (CASE WHEN wTranType='CS' THEN 1 ELSE -1 END * wCashChip * CASE WHEN wStoreType = 'WIN' THEN 1 ELSE 0 END)
		FROM
    		#sUpdateSet tmpCT 
		INNER JOIN (SELECT * FROM #sUpdateAgentComp WHERE wRunAgentID = @sRunAgent + 1) ac ON
		tmpCt.wAgentCodeIn = ac.wAgentCodeIn 
		and tmpCt.wCompNo = ac.wCompNo
		and tmpCT.wCurrCode = ac.wCurrCode

		SET @sRunAgent = @sRunAgent + 1
	END
  
	----------------------------------------------------------------------------------------------------------------  

	-- Update wGrpTotAmt_Cash 集團結存
	SELECT 
		IDENTITY(INT) AS wRunAgentID
		,wAgentCodeIn
		,wCurrCode
		,MIN(wUpdateID) as wUpdateID
	INTO #sUpdateAgent
	FROM  #sUpdateSet 
	GROUP BY wAgentCodeIn,wCurrCode

	SET @sRunAgent = 0 

	WHILE (@sRunAgent < (SELECT COUNT(*) FROM #sUpdateAgent))
	BEGIN

		SET @sRunAmt_Cash = 0		
		SET @sRunAmt_Store = 0
		SET @sRunAmt_Win = 0

		-- Get Last wTotSetAmt_Cash
		SELECT @sRunAmt_Cash = (
			SELECT SUM(CASE WHEN wTranType = 'CS' THEN 1 ELSE - 1 END * wCashChip)
			FROM eChipTran WITH (NOLOCK)
			WHERE wType = 'B'
				AND wAgentCodeIn = ct.wAgentCodeIn
				AND wCurrCode = ct.wCurrCode
				AND wCurDateTime < ct.wCurDateTime
			),
			@sRunAmt_Store = (
			SELECT SUM(CASE WHEN wTranType = 'CS' THEN 1 ELSE - 1 END * wCashChip * CASE WHEN wStoreType = 'STORE_C' THEN 1 ELSE 0 END)
			FROM eChipTran WITH (NOLOCK)
			WHERE wType = 'B'
				AND wAgentCodeIn = ct.wAgentCodeIn
				AND wCurrCode = ct.wCurrCode
				AND wCurDateTime < ct.wCurDateTime
			),
			@sRunAmt_Win = (
			SELECT SUM(CASE WHEN wTranType = 'CS' THEN 1 ELSE - 1 END * wCashChip * CASE WHEN wStoreType = 'WIN' THEN 1 ELSE 0 END)
			FROM eChipTran WITH (NOLOCK)
			WHERE wType = 'B'
				AND wAgentCodeIn = ct.wAgentCodeIn
				AND wCurrCode = ct.wCurrCode
				AND wCurDateTime < ct.wCurDateTime
			)
		FROM #sUpdateAgent ac
		INNER JOIN #sUpdateSet us
			ON ac.wUpdateID = us.wUpdateID
		INNER JOIN eCHipTran ct
			ON us.RowID = ct.RowID
		WHERE AC.wRunAgentID = @sRunAgent + 1

		-- Case when first record
		SET @sRunAmt_Cash = ISNULL(@sRunAmt_Cash,0)
		Set @sRunAmt_Store = isnull(@sRunAmt_Store,0)
		Set @sRunAmt_Win = isnull(@sRunAmt_Win,0)

		UPDATE
			tmpCT
		SET
			@sRunAmt_Cash = @sRunAmt_Cash + (CASE WHEN wTranType='CS' THEN 1 ELSE -1 END * wCashChip)
			,wGrpTotAmt_Cash = @sRunAmt_Cash	
			,@sRunAmt_Store = @sRunAmt_Store + (CASE WHEN wTranType='CS' THEN 1 ELSE -1 END * wCashChip * CASE WHEN wStoreType = 'STORE_C' THEN 1 ELSE 0 END)
			,wGrpTotAmt_Store = @sRunAmt_Store	
			,@sRunAmt_Win = @sRunAmt_Win + (CASE WHEN wTranType='CS' THEN 1 ELSE -1 END * wCashChip * CASE WHEN wStoreType = 'WIN' THEN 1 ELSE 0 END)
			,wGrpTotAmt_Win = @sRunAmt_Win	
		FROM
    		#sUpdateSet  tmpCt
			INNER JOIN (SELECT * FROM #sUpdateAgent WHERE wRunAgentID = @sRunAgent + 1) ac 
			ON tmpCt.wAgentCodeIn = ac.wAgentCodeIn 
			AND tmpCt.wCurrCode = ac.wCurrCode


		SET @sRunAgent = @sRunAgent + 1
	END

	----------------------------------------------------------------------------------------------------------------

	-- Update wLocGrpTotAmt_Cash 地區結存
	SELECT 
		IDENTITY(INT) AS wRunAgentID
		,wAgentCodeIn
		,wLocationGrp
		,us.wCurrCode
		,MIN(wUpdateID) as wUpdateID
	INTO #sUpdateAgentLoc
	FROM  #sUpdateSet us
	INNER JOIN dbo.mCompany mc ON  us.wCompNo = mc.wCompNo
	GROUP BY wAgentCodeIn,wLocationGrp,us.wCurrCode

	SET @sRunAgent = 0 

	WHILE (@sRunAgent < (SELECT COUNT(*) FROM #sUpdateAgentLoc))
	BEGIN

		SET @sRunAmt_Cash = 0
		SET @sRunAmt_Store = 0
		SET @sRunAmt_Win = 0

		-- Get Last wLocGrpTotAmt_Cash
		SELECT @sRunAmt_Cash = (
			SELECT SUM(CASE WHEN wTranType = 'CS' THEN 1 ELSE - 1 END * wCashChip)
			FROM eChipTran ec WITH (NOLOCK)
			INNER JOIN mCompany mc ON ec.wCompNo = mc.wCompNo
			WHERE wType = 'B'
				AND wAgentCodeIn = ct.wAgentCodeIn
				AND ec.wCurrCode = ct.wCurrCode
				AND mc.wLocationGrp = mc2.wLocationGrp
				AND wCurDateTime < ct.wCurDateTime
			),
			@sRunAmt_Store = (
			SELECT SUM(CASE WHEN wTranType = 'CS' THEN 1 ELSE - 1 END * wCashChip * CASE WHEN wStoreType = 'STORE_C' THEN 1 ELSE 0 END)
			FROM eChipTran ec WITH (NOLOCK)
			INNER JOIN mCompany mc ON ec.wCompNo = mc.wCompNo
			WHERE wType = 'B'
				AND wAgentCodeIn = ct.wAgentCodeIn
				AND ec.wCurrCode = ct.wCurrCode
				AND mc.wLocationGrp = mc2.wLocationGrp
				AND wCurDateTime < ct.wCurDateTime
			),
			@sRunAmt_Win = (
			SELECT SUM(CASE WHEN wTranType = 'CS' THEN 1 ELSE - 1 END * wCashChip * CASE WHEN wStoreType = 'WIN' THEN 1 ELSE 0 END)
			FROM eChipTran ec WITH (NOLOCK)
			INNER JOIN mCompany mc ON ec.wCompNo = mc.wCompNo
			WHERE wType = 'B'
				AND wAgentCodeIn = ct.wAgentCodeIn
				AND ec.wCurrCode = ct.wCurrCode
				AND mc.wLocationGrp = mc2.wLocationGrp
				AND wCurDateTime < ct.wCurDateTime
			)
		FROM #sUpdateAgentLoc ac
		INNER JOIN #sUpdateSet us
			ON ac.wUpdateID = us.wUpdateID
		INNER JOIN eCHipTran ct
			ON us.RowID = ct.RowID
		INNER JOIN mCompany mc2 ON ct.wCompNo = mc2.wCompNo 
		WHERE AC.wRunAgentID = @sRunAgent + 1

		-- Case when first record
		SET @sRunAmt_Cash = ISNULL(@sRunAmt_Cash,0)
		Set @sRunAmt_Store = isnull(@sRunAmt_Store,0)
		Set @sRunAmt_Win = isnull(@sRunAmt_Win,0)

		UPDATE
			tmpCT
		SET
			@sRunAmt_Cash = @sRunAmt_Cash + (CASE WHEN wTranType='CS' THEN 1 ELSE -1 END * wCashChip)
			,wLocGrpTotAmt_Cash = @sRunAmt_Cash	
			,@sRunAmt_Store = @sRunAmt_Store + (CASE WHEN wTranType='CS' THEN 1 ELSE -1 END * wCashChip * CASE WHEN wStoreType = 'STORE_C' THEN 1 ELSE 0 END)
			,wLocTotAmt_Store = @sRunAmt_Store	
			,@sRunAmt_Win = @sRunAmt_Win + (CASE WHEN wTranType='CS' THEN 1 ELSE -1 END * wCashChip * CASE WHEN wStoreType = 'WIN' THEN 1 ELSE 0 END)
			,wLocTotAmt_Win = @sRunAmt_Win	
		FROM
    		#sUpdateSet  tmpCt
			INNER JOIN (SELECT * FROM #sUpdateAgentLoc WHERE wRunAgentID = @sRunAgent + 1) ac 
			ON tmpCt.wAgentCodeIn = ac.wAgentCodeIn 
			AND tmpCt.wCurrCode = ac.wCurrCode
			INNER JOIN mCompany mc ON mc.wCompNo = tmpCt.wCompNo AND mc.wLocationGrp = ac.wLocationGrp


		SET @sRunAgent = @sRunAgent + 1
	END

	----------------------------------------------------------------------------------------------------------------

-- Preview gonna updated data
	SELECT
		ct.RowID
		,ag.wAgentCode
		,ct.wCurDateTime
		,ct.wCurrCode
		,ct.wCashChip
		

		,FORMAT(ct.wTotSetAmt_Cash ,'#,##0.######') 
		,FORMAT(ct.wGrpTotAmt_Cash ,'#,##0.######')
		,FORMAT(ct.wLocGrpTotAmt_Cash ,'#,##0.######')

		,wNewTotSetAmt_Cash = FORMAT(tmpCt.wTotSetAmt_Cash ,'#,##0.######')
		,wNewGrpTotAmt_Cash = FORMAT(tmpCt.wGrpTotAmt_Cash ,'#,##0.######')
		,wNewLocGrpTotAmt_Cash = FORMAT(tmpCt.wLocGrpTotAmt_Cash ,'#,##0.######')

		,'Store >>>'

		,FORMAT(ct.wTotAmt_Store ,'#,##0.######')	
		,FORMAT(ct.wGrpTotAmt_Store ,'#,##0.######')
		,FORMAT(ct.wLocTotAmt_Store ,'#,##0.######')

		,wNewTotAmt_Store = FORMAT(tmpCt.wTotAmt_Store ,'#,##0.######')
		,wNewGrpTotAmt_Store = FORMAT(tmpCt.wGrpTotAmt_Store ,'#,##0.######')
		,wNewLocTotAmt_Store = FORMAT(tmpCt.wLocTotAmt_Store ,'#,##0.######')

		,ct.wStoreType
		,'WIN >>>'

		,FORMAT(ct.wTotAmt_Win ,'#,##0.######')	
		,FORMAT(ct.wGrpTotAmt_Win ,'#,##0.######')
		,FORMAT(ct.wLocTotAmt_Win ,'#,##0.######')

		,wNewTotAmt_Win = FORMAT(tmpCt.wTotAmt_Win ,'#,##0.######')
		,wNewGrpTotAmt_Win = FORMAT(tmpCt.wGrpTotAmt_Win ,'#,##0.######')
		,wNewLocTotAmt_Win = FORMAT(tmpCt.wLocTotAmt_Win ,'#,##0.######')

	FROM
   		eChipTran ct
	INNER JOIN 
		dbo.mAgent ag ON ct.wAgentCodeIn = ag.wAgentCodeIn
    INNER JOIN
   		#sUpdateSet tmpCt ON ct.RowID = tmpCt.RowID
    WHERE
   		ct.wTotSetAmt_Cash != tmpCt.wTotSetAmt_Cash
    OR
   		ct.wGrpTotAmt_Cash != tmpCt.wGrpTotAmt_Cash   
	OR 
		ISNULL(ct.wLocGrpTotAmt_Cash,0) != ISNULL(tmpCt.wLocGrpTotAmt_Cash ,0)
	OR
		ct.wTotAmt_Store != tmpCt.wTotAmt_Store
    OR
   		ct.wGrpTotAmt_Store != tmpCt.wGrpTotAmt_Store   
	OR 
		ISNULL(ct.wLocTotAmt_Store,0) != ISNULL(tmpCt.wLocTotAmt_Store ,0)
	OR
		ct.wTotAmt_Win != tmpCt.wTotAmt_Win
    OR
   		ct.wGrpTotAmt_Win != tmpCt.wGrpTotAmt_Win   
	OR 
		ISNULL(ct.wLocTotAmt_Win,0) != ISNULL(tmpCt.wLocTotAmt_Win ,0)
    
-- UPDATE DB    
    IF @pIsUpdate = 'Y' BEGIN
	    UPDATE
    		ct 
	    SET
			wTotSetAmt_Cash = tmpCt.wTotSetAmt_Cash
			,wGrpTotAmt_Cash = tmpCt.wGrpTotAmt_Cash
			,wLocGrpTotAmt_Cash = tmpCt.wLocGrpTotAmt_Cash

			,wTotAmt_Store = tmpCt.wTotAmt_Store
			,wGrpTotAmt_Store = tmpCt.wGrpTotAmt_Store
			,wLocTotAmt_Store = tmpCt.wLocTotAmt_Store

			,wTotAmt_Win = tmpCt.wTotAmt_Win
			,wGrpTotAmt_Win = tmpCt.wGrpTotAmt_Win
			,wLocTotAmt_Win = tmpCt.wLocTotAmt_Win
	    FROM
    		eChipTran ct
	    INNER JOIN
    		#sUpdateSet tmpCt ON ct.RowID = tmpCt.RowID
	    WHERE
    		ct.wTotSetAmt_Cash != tmpCt.wTotSetAmt_Cash
	    OR
    		ct.wGrpTotAmt_Cash != tmpCt.wGrpTotAmt_Cash
		OR 
			ISNULL(ct.wLocGrpTotAmt_Cash,0) != ISNULL(tmpCt.wLocGrpTotAmt_Cash ,0)
		OR
			ct.wTotAmt_Store != tmpCt.wTotAmt_Store
		OR
   			ct.wGrpTotAmt_Store != tmpCt.wGrpTotAmt_Store   
		OR 
			ISNULL(ct.wLocTotAmt_Store,0) != ISNULL(tmpCt.wLocTotAmt_Store ,0)
		OR
			ct.wTotAmt_Win != tmpCt.wTotAmt_Win
		OR
   			ct.wGrpTotAmt_Win != tmpCt.wGrpTotAmt_Win   
		OR 
			ISNULL(ct.wLocTotAmt_Win,0) != ISNULL(tmpCt.wLocTotAmt_Win ,0)
    END


	IF OBJECT_ID('tempdb..#sUpdateSet') IS NOT NULL
		DROP TABLE #sUpdateSet

	IF OBJECT_ID('tempdb..#sUpdateAgentComp') IS NOT NULL
		DROP TABLE #sUpdateAgentComp
	
	IF OBJECT_ID('tempdb..#sUpdateAgentLoc') IS NOT NULL
		DROP TABLE #sUpdateAgentLoc
	
	IF OBJECT_ID('tempdb..#sUpdateAgent') IS NOT NULL
		DROP TABLE #sUpdateAgent

END


GO
