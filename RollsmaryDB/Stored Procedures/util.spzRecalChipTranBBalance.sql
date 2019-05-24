SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzRecalChipTranBBalance]
(
	/*
		Select * from mAgent Where wType ='AGENT' And wStatus='A' And wAgentCode_Old='AA1'
		exec util.spzRecalChipTranBBalance '02/01/2013', '12/30/2013', '', '1000010180', 0 , 'N'
		exec util.spzRecalChipTranBBalance '02/01/2012', '12/30/2014', '', '1000010180', 0 , 'N'		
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

	--IF (@pIsUpdate = 'Y') BEGIN
	--	return
	--END
	----------------------------------------------------------------------------------------
	-- UPDATE mAgentBal to keep mAgentBal & eChipTran consistence
	;WITH cteAllChipTran AS (
	   SELECT ect.wAgentCodeIn, ect.wCompNo, ect.wCageCodeIn, ect.wCurrCode, ect.wTranType, ect.wCashChip, ect.wStoreType, ect.wType FROM dbo.eChipTran AS ect WITH (NOLOCK)
	   UNION ALL
	   SELECT vct.wAgentCodeIn, vct.wCompNo, vct.wCageCodeIn, vct.wCurrCode, vct.wTranType, vct.wCashChip, vct.wStoreType, vct.wType FROM arch.vwChipTran AS vct WITH (NOLOCK)
	),
	cteCalAgentBal AS (
		SELECT
			cteAllChipTran.wAgentCodeIn, cteAllChipTran.wCompNo, cteAllChipTran.wCageCodeIn, cteAllChipTran.wCurrCode,
			SUM(CASE WHEN cteAllChipTran.wTranType = 'CS' THEN 1 ELSE -1 END * ROUND(cteAllChipTran.wCashChip,4)) AS wCashChip,
			SUM(CASE WHEN cteAllChipTran.wTranType = 'CS' THEN 1 ELSE -1 END * ROUND(cteAllChipTran.wCashChip,4) * CASE WHEN cteAllChipTran.wStoreType = 'STORE_C' THEN 1 ELSE 0 END) AS wChip_Store,
			SUM(CASE WHEN cteAllChipTran.wTranType = 'CS' THEN 1 ELSE -1 END * ROUND(cteAllChipTran.wCashChip,4) * CASE WHEN cteAllChipTran.wStoreType = 'WIN' THEN 1 ELSE 0 END) AS wChip_Win
		FROM
			cteAllChipTran
		WHERE 
			cteAllChipTran.wType='B'
			And (@pAgentCodeIn = '' Or cteAllChipTran.wAgentCodeIn=@pAgentCodeIn)
		GROUP BY
			cteAllChipTran.wAgentCodeIn, cteAllChipTran.wCompNo, cteAllChipTran.wCageCodeIn, cteAllChipTran.wCurrCode
	)
	----
	UPDATE
		ab
	SET
		ab.wStoreCashChip = cab.wCashChip
		,ab.wChip_Store = cab.wChip_Store
		,ab.wChip_Win = cab.wChip_Win
	FROM
		dbo.mAgentBal ab 
	INNER JOIN
		cteCalAgentBal cab ON ab.wAgentCodeIn = cab.wAgentCodeIn AND ab.wCompNo = cab.wCompNo AND ab.wCageCodeIn = cab.wCageCodeIn And ab.wCurrCode = cab.wCurrCode
	WHERE 
		(ab.wStoreCashChip != cab.wCashChip
		OR ab.wChip_Store != cab.wChip_Store
		OR ab.wChip_Win != cab.wChip_Win)
		And (@pAgentCodeIn = '' Or ab.wAgentCodeIn=@pAgentCodeIn)

	----------------------------------------------------------------------------------------
	/*
	CREATE TABLE #sUpdateSet
	(
		wUpdateID bigint IDENTITY(1,1) NOT NULL,
		wCurDateTime datetime2(7) NOT NULL,
		RowID bigint NOT NULL,
		wCompNo int NOT NULL,
		wCageCodeIn varchar(14) NOT NULL,
		wAgentCodeIn varchar(14) NOT NULL,
		wCurrCode varchar(3) NOT NULL,
		wCashChip numeric(18, 4) default 0,
		wTranType varchar(2) NOT NULL,
		wStoreType varchar(10) NOT NULL,
		---
		wTotSetAmt_Cash numeric(18, 4) default 0,
		wGrpTotAmt_Cash numeric(18, 4) default 0,
		wLocGrpTotAmt_Cash numeric(18, 4) default 0,
		---
		wTotAmt_Store numeric(18, 4) default 0,
		wGrpTotAmt_Store numeric(18, 4) default 0,
		wLocTotAmt_Store numeric(18, 4) default 0,
		---
		wTotAmt_Win numeric(18, 4) default 0,
		wGrpTotAmt_Win numeric(18, 4) default 0,
		wLocTotAmt_Win numeric(18, 4) default 0
		PRIMARY KEY CLUSTERED (wUpdateID)
	)
	CREATE UNIQUE INDEX #updateSet_Agent ON #sUpdateSet (wAgentCodeIn, wCurrCode, wUpdateID) INCLUDE (wTranType, wCashChip, wStoreType)
	
	--INSERT INTO #sUpdateSet
	--	(wCurDateTime, RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode, wCashChip, wTranType, wStoreType, wTotSetAmt_Cash, wGrpTotAmt_Cash, wLocGrpTotAmt_Cash,
	--		wTotAmt_Store, wGrpTotAmt_Store, wLocTotAmt_Store, wTotAmt_Win, wGrpTotAmt_Win, wLocTotAmt_Win)
	*/

	;WITH cteAllChipTran AS (
	   SELECT
		  ect.wCurDateTime, ect.RowID, ect.wCompNo, ect.wCageCodeIn, ect.wAgentCodeIn, ect.wCurrCode, ect.wCashChip, ect.wTranType, ect.wStoreType, ect.wTotSetAmt_Cash, ect.wGrpTotAmt_Cash, ect.wLocGrpTotAmt_Cash,
		  ect.wTotAmt_Store, ect.wGrpTotAmt_Store, ect.wLocTotAmt_Store, ect.wTotAmt_Win, ect.wGrpTotAmt_Win, ect.wLocTotAmt_Win, ect.wType
	   FROM dbo.eChipTran AS ect WITH (NOLOCK)
	   UNION ALL
	   SELECT
		  vct.wCurDateTime, vct.RowID, vct.wCompNo, vct.wCageCodeIn, vct.wAgentCodeIn, vct.wCurrCode, vct.wCashChip, vct.wTranType, vct.wStoreType, vct.wTotSetAmt_Cash, vct.wGrpTotAmt_Cash, vct.wLocGrpTotAmt_Cash,
		  vct.wTotAmt_Store, vct.wGrpTotAmt_Store, vct.wLocTotAmt_Store, vct.wTotAmt_Win, vct.wGrpTotAmt_Win, vct.wLocTotAmt_Win, vct.wType
	   FROM arch.vwChipTran AS vct WITH (NOLOCK)
	)
	SELECT
    	IDENTITY(INT) AS wUpdateID
		,ct.wCurDateTime
		, ct.RowID
		, ct.wCompNo
		, ct.wCageCodeIn
		, ct.wAgentCodeIn
		, ct.wCurrCode
		, ct.wCashChip
		, ct.wTranType
		, ct.wStoreType
		, c.wLocationGrp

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
		cteAllChipTran ct
	INNER JOIN
		dbo.mAgent a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn
	INNER JOIN
		dbo.mCompany c WITH (NOLOCK) ON ct.wCompNo = c.wCompNo
	WHERE
		ct.wType = 'B'
	AND 
    	(@pAgentCodeIn = '' Or ct.wAgentCodeIn=@pAgentCodeIn)
	AND
		(ISNULL(@pLineGrp, '') = '' OR a.wLineGrp = @pLineGrp)
	AND 
    	ct.wCurDateTime BETWEEN ISNULL(@pFDatetime, '19900101') AND ISNULL(@pTDatetime, GETDATE())
	AND
		(ct.wCompNo=@pCompNo OR @pCompNo = 0)
	ORDER BY ct.wCurDateTime, ct.RowID

	--For Update by Seq		
	CREATE UNIQUE INDEX #updateSet_AgentComp ON #sUpdateSet (wAgentCodeIn, wCompNo, wCageCodeIn, wCurrCode, wUpdateID) INCLUDE (wTranType, wCashChip, wStoreType)	
	CREATE UNIQUE INDEX #updateSet_Agent ON #sUpdateSet (wAgentCodeIn, wCurrCode, wUpdateID) INCLUDE (wTranType, wCashChip, wStoreType)
	CREATE UNIQUE INDEX #updateSet_AgentLoc ON #sUpdateSet (wAgentCodeIn, wCurrCode, wLocationGrp, wUpdateID) INCLUDE (wTranType, wCashChip, wStoreType)	

	----------------------------------------------------
	DECLARE 
		@sRunAgent INT = 0
		, @sRunAmt_Cash NUMERIC(18,4) = 0
		, @sRunAmt_Store NUMERIC(18,4) = 0
		, @sRunAmt_Win NUMERIC(18,4) = 0
	DECLARE @sTmpAgentCodeIn varchar(14), @sTmpCurrCode varchar(3), @sTmpCompNo int, @sTmpCageCodeIn varchar(14), @sTmpLocationGrp varchar(15)

	-- Update wTotSetAmt_Cash
	SELECT 
		IDENTITY(INT) AS wRunAgentID
		,wAgentCodeIn
		,wCompNo
		,wCageCodeIn
		,wCurrCode
		,MIN(wUpdateID) as wUpdateID
	INTO #sUpdateAgentComp
	FROM  #sUpdateSet 
	GROUP BY wAgentCodeIn,wCompNo,wCageCodeIn,wCurrCode
--select * from #sUpdateAgentComp

	--本廳結存--------------------------------------------------
	WHILE (@sRunAgent < (SELECT COUNT(*) FROM #sUpdateAgentComp))
	BEGIN
		SELECT @sTmpAgentCodeIn = wAgentCodeIn, 
				@sTmpCurrCode = wCurrCode, 
				@sTmpCompNo = wCompNo, 
				@sTmpCageCodeIn = wCageCodeIn 
		FROM #sUpdateAgentComp 
		WHERE wRunAgentID = @sRunAgent + 1

		SET @sRunAmt_Cash = 0
		SET @sRunAmt_Store = 0
		SET @sRunAmt_Win = 0

		-- Get Last wTotSetAmt_Cash
		;WITH cteAllChipTran AS (
			 SELECT
				ect.wTranType, ect.wCashChip, ect.wType, ect.wAgentCodeIn, ect.wCompNo, ect.wCageCodeIn, ect.wCurrCode, ect.wCurDateTime, ect.wStoreType, ect.RowID
			 FROM dbo.eChipTran AS ect WITH (NOLOCK)
			 UNION ALL
			 SELECT
				vct.wTranType, vct.wCashChip, vct.wType, vct.wAgentCodeIn, vct.wCompNo, vct.wCageCodeIn, vct.wCurrCode, vct.wCurDateTime, vct.wStoreType, vct.RowID
			 FROM arch.vwChipTran AS vct WITH (NOLOCK)
	     )
		SELECT 
			@sRunAmt_Cash = (
				SELECT SUM(CASE WHEN c.wTranType = 'CS' THEN 1 ELSE - 1 END * c.wCashChip)
				FROM cteAllChipTran c WITH (NOLOCK)
				WHERE c.wType = 'B'
					AND c.wAgentCodeIn = ct.wAgentCodeIn
					AND c.wCompNo = ct.wCompNo
					AND c.wCageCodeIn = ct.wCageCodeIn
					AND c.wCurrCode = ct.wCurrCode
					AND c.wCurDateTime < ct.wCurDateTime
			),
			@sRunAmt_Store = (
				SELECT SUM(CASE WHEN c.wTranType = 'CS' THEN 1 ELSE - 1 END * c.wCashChip * CASE WHEN c.wStoreType = 'STORE_C' THEN 1 ELSE 0 END)
				FROM cteAllChipTran c WITH (NOLOCK)
				WHERE c.wType = 'B'
					AND c.wAgentCodeIn = ct.wAgentCodeIn
					AND c.wCompNo = ct.wCompNo
					AND c.wCageCodeIn = ct.wCageCodeIn
					AND c.wCurrCode = ct.wCurrCode
					AND c.wCurDateTime < ct.wCurDateTime
			),
			@sRunAmt_Win = (
				SELECT SUM(CASE WHEN c.wTranType = 'CS' THEN 1 ELSE - 1 END * c.wCashChip * CASE WHEN c.wStoreType = 'WIN' THEN 1 ELSE 0 END)
				FROM cteAllChipTran c WITH (NOLOCK)
				WHERE c.wType = 'B'
					AND c.wAgentCodeIn = ct.wAgentCodeIn
					AND c.wCompNo = ct.wCompNo
					AND c.wCageCodeIn = ct.wCageCodeIn
					AND c.wCurrCode = ct.wCurrCode
					AND c.wCurDateTime < ct.wCurDateTime
			)
		FROM #sUpdateAgentComp ac
		INNER JOIN #sUpdateSet us
			ON ac.wUpdateID = us.wUpdateID
		INNER JOIN cteAllChipTran ct
			ON us.RowID = ct.RowID
		WHERE ac.wRunAgentID = @sRunAgent + 1
		
		-- Case when first record
		Set @sRunAmt_Cash = isnull(@sRunAmt_Cash,0)
		Set @sRunAmt_Store = isnull(@sRunAmt_Store,0)
		Set @sRunAmt_Win = isnull(@sRunAmt_Win,0)
		
		--SET @sRunAmt_Cash = 0 -- for testing update Seq

		UPDATE
			tmpCT
		SET
			--@sRunAmt_Cash = @sRunAmt_Cash + 1 -- for testing update Seq
			@sRunAmt_Cash = @sRunAmt_Cash + (CASE WHEN tmpCT.wTranType='CS' THEN 1 ELSE -1 END * tmpCT.wCashChip)
			,tmpCT.wTotSetAmt_Cash = @sRunAmt_Cash 
			,@sRunAmt_Store = @sRunAmt_Store + (CASE WHEN tmpCT.wTranType='CS' THEN 1 ELSE -1 END * tmpCT.wCashChip * CASE WHEN tmpCT.wStoreType = 'STORE_C' THEN 1 ELSE 0 END)
			,tmpCT.wTotAmt_Store = @sRunAmt_Store 
			,@sRunAmt_Win = @sRunAmt_Win + (CASE WHEN tmpCT.wTranType='CS' THEN 1 ELSE -1 END * tmpCT.wCashChip * CASE WHEN tmpCT.wStoreType = 'WIN' THEN 1 ELSE 0 END)
			,tmpCT.wTotAmt_Win = @sRunAmt_Win 			
		FROM
    		#sUpdateSet tmpCT WITH (INDEX(#updateSet_AgentComp))
		--INNER JOIN (SELECT * FROM #sUpdateAgentComp WHERE wRunAgentID = @sRunAgent + 1) ac 
		--ON tmpCt.wAgentCodeIn = ac.wAgentCodeIn 
		--and tmpCT.wCompNo = ac.wCompNo
		--AND tmpCT.wCageCodeIn = ac.wCageCodeIn
		--and tmpCT.wCurrCode = ac.wCurrCode
		WHERE tmpCT.wAgentCodeIn = @sTmpAgentCodeIn And tmpCT.wCompNo = @sTmpCompNo And tmpCT.wCageCodeIn = @sTmpCageCodeIn And tmpCT.wCurrCode= @sTmpCurrCode

/* -- for testing update Seq
Select *,  (case when wTranType='CR' then -1 ELSE 1 END) * wCashChip as wCashChip_Real From #sUpdateSet tmpCT
WHERE tmpCT.wAgentCodeIn = @sTmpAgentCodeIn And tmpCt.wCompNo = @sTmpCompNo And tmpCT.wCageCodeIn = @sTmpCageCodeIn And tmpCT.wCurrCode= @sTmpCurrCode
Order by tmpCT.wUpdateID
*/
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
--select * from #sUpdateAgent

	SET @sRunAgent = 0 

	WHILE (@sRunAgent < (SELECT COUNT(*) FROM #sUpdateAgent))
	BEGIN

		SELECT @sTmpAgentCodeIn = wAgentCodeIn, 
				@sTmpCurrCode = wCurrCode 
		From #sUpdateAgent
		WHERE wRunAgentID = @sRunAgent + 1

		SET @sRunAmt_Cash = 0		
		SET @sRunAmt_Store = 0
		SET @sRunAmt_Win = 0

		-- Get Last wTotSetAmt_Cash
		;WITH cteAllChipTran AS (
			 SELECT
				ect.wTranType, ect.wCashChip, ect.wType, ect.wAgentCodeIn, ect.wCompNo, ect.wCageCodeIn, ect.wCurrCode, ect.wCurDateTime, ect.wStoreType, ect.RowID
			 FROM dbo.eChipTran AS ect WITH (NOLOCK)
			 UNION ALL
			 SELECT
				vct.wTranType, vct.wCashChip, vct.wType, vct.wAgentCodeIn, vct.wCompNo, vct.wCageCodeIn, vct.wCurrCode, vct.wCurDateTime, vct.wStoreType, vct.RowID
			 FROM arch.vwChipTran AS vct WITH (NOLOCK)
	     )
		SELECT 
			@sRunAmt_Cash = (
				SELECT SUM(CASE WHEN c.wTranType = 'CS' THEN 1 ELSE - 1 END * c.wCashChip)
				FROM cteAllChipTran c WITH (NOLOCK)
				WHERE c.wType = 'B'
					AND c.wAgentCodeIn = ct.wAgentCodeIn
					AND c.wCurrCode = ct.wCurrCode
					AND c.wCurDateTime < ct.wCurDateTime
			),
			@sRunAmt_Store = (
				SELECT SUM(CASE WHEN c.wTranType = 'CS' THEN 1 ELSE - 1 END * c.wCashChip * CASE WHEN c.wStoreType = 'STORE_C' THEN 1 ELSE 0 END)
				FROM cteAllChipTran c WITH (NOLOCK)
				WHERE c.wType = 'B'
					AND c.wAgentCodeIn = ct.wAgentCodeIn
					AND c.wCurrCode = ct.wCurrCode
					AND c.wCurDateTime < ct.wCurDateTime
			),
			@sRunAmt_Win = (
				SELECT SUM(CASE WHEN c.wTranType = 'CS' THEN 1 ELSE - 1 END * c.wCashChip * CASE WHEN c.wStoreType = 'WIN' THEN 1 ELSE 0 END)
				FROM cteAllChipTran c WITH (NOLOCK)
				WHERE c.wType = 'B'
					AND c.wAgentCodeIn = ct.wAgentCodeIn
					AND c.wCurrCode = ct.wCurrCode
					AND c.wCurDateTime < ct.wCurDateTime
			)
		FROM #sUpdateAgent ac
		INNER JOIN #sUpdateSet us
			ON ac.wUpdateID = us.wUpdateID
		INNER JOIN cteAllChipTran ct
			ON us.RowID = ct.RowID
		WHERE ac.wRunAgentID = @sRunAgent + 1

		-- Case when first record
		SET @sRunAmt_Cash = ISNULL(@sRunAmt_Cash,0)
		Set @sRunAmt_Store = isnull(@sRunAmt_Store,0)
		Set @sRunAmt_Win = isnull(@sRunAmt_Win,0)

		--SET @sRunAmt_Cash = 0 -- for testing update Seq

		UPDATE
			tmpCT
		SET
			--@sRunAmt_Cash = @sRunAmt_Cash + 1 -- for testing update Seq
			@sRunAmt_Cash = @sRunAmt_Cash + (CASE WHEN tmpCt.wTranType='CS' THEN 1 ELSE -1 END * tmpCt.wCashChip)
			,tmpCt.wGrpTotAmt_Cash = @sRunAmt_Cash	
			,@sRunAmt_Store = @sRunAmt_Store + (CASE WHEN tmpCt.wTranType='CS' THEN 1 ELSE -1 END * tmpCt.wCashChip * CASE WHEN tmpCt.wStoreType = 'STORE_C' THEN 1 ELSE 0 END)
			,tmpCt.wGrpTotAmt_Store = @sRunAmt_Store	
			,@sRunAmt_Win = @sRunAmt_Win + (CASE WHEN tmpCt.wTranType='CS' THEN 1 ELSE -1 END * tmpCt.wCashChip * CASE WHEN tmpCt.wStoreType = 'WIN' THEN 1 ELSE 0 END)
			,tmpCt.wGrpTotAmt_Win = @sRunAmt_Win	
		FROM
    		#sUpdateSet tmpCt WITH (INDEX(#updateSet_Agent))
		--INNER JOIN (SELECT * FROM #sUpdateAgent WHERE wRunAgentID = @sRunAgent + 1) ac 
		--ON tmpCt.wAgentCodeIn = ac.wAgentCodeIn 
		--AND tmpCt.wCurrCode = ac.wCurrCode
		WHERE tmpCt.wAgentCodeIn = @sTmpAgentCodeIn and tmpCt.wCurrCode= @sTmpCurrCode

/* -- for testing update Seq
Select *,  (case when wTranType='CR' then -1 ELSE 1 END) * wCashChip as wCashChip_Real From #sUpdateSet tmpCT
WHERE tmpCt.wAgentCodeIn = @sTmpAgentCodeIn and tmpCt.wCurrCode= @sTmpCurrCode
Order by tmpCT.wUpdateID
*/
		SET @sRunAgent = @sRunAgent + 1
	END

	----------------------------------------------------------------------------------------------------------------
	-- Update wLocGrpTotAmt_Cash 地區結存
	SELECT 
		IDENTITY(INT) AS wRunAgentID
		,us.wAgentCodeIn
		,us.wLocationGrp
		,us.wCurrCode
		,MIN(us.wUpdateID) as wUpdateID
	INTO #sUpdateAgentLoc
	FROM  #sUpdateSet us
	GROUP BY us.wAgentCodeIn,us.wLocationGrp,us.wCurrCode
--select * from #sUpdateAgentLoc

	SET @sRunAgent = 0 

	WHILE (@sRunAgent < (SELECT COUNT(*) FROM #sUpdateAgentLoc))
	BEGIN

		SELECT @sTmpAgentCodeIn = wAgentCodeIn, 
				@sTmpCurrCode = wCurrCode, 
				@sTmpLocationGrp = wLocationGrp
		FROM #sUpdateAgentLoc 
		WHERE wRunAgentID = @sRunAgent + 1

		SET @sRunAmt_Cash = 0
		SET @sRunAmt_Store = 0
		SET @sRunAmt_Win = 0

		-- Get Last wLocGrpTotAmt_Cash
		;WITH cteAllChipTran AS (
			 SELECT
				ect.wTranType, ect.wCashChip, ect.wType, ect.wAgentCodeIn, ect.wCompNo, ect.wCageCodeIn, ect.wCurrCode, ect.wCurDateTime, ect.wStoreType, ect.RowID
			 FROM dbo.eChipTran AS ect WITH (NOLOCK)
			 UNION ALL
			 SELECT
				vct.wTranType, vct.wCashChip, vct.wType, vct.wAgentCodeIn, vct.wCompNo, vct.wCageCodeIn, vct.wCurrCode, vct.wCurDateTime, vct.wStoreType, vct.RowID
			 FROM arch.vwChipTran AS vct WITH (NOLOCK)
	     )
		SELECT 
			@sRunAmt_Cash = (
				SELECT SUM(CASE WHEN ec.wTranType = 'CS' THEN 1 ELSE - 1 END * ec.wCashChip)
				FROM cteAllChipTran ec WITH (NOLOCK)
				INNER JOIN dbo.mCompany mc ON ec.wCompNo = mc.wCompNo
				WHERE ec.wType = 'B'
					AND ec.wAgentCodeIn = ct.wAgentCodeIn
					AND ec.wCurrCode = ct.wCurrCode
					AND mc.wLocationGrp = ac.wLocationGrp
					AND ec.wCurDateTime < ct.wCurDateTime
			),
			@sRunAmt_Store = (
				SELECT SUM(CASE WHEN ec.wTranType = 'CS' THEN 1 ELSE - 1 END * ec.wCashChip * CASE WHEN ec.wStoreType = 'STORE_C' THEN 1 ELSE 0 END)
				FROM cteAllChipTran ec WITH (NOLOCK)
				INNER JOIN dbo.mCompany mc ON ec.wCompNo = mc.wCompNo
				WHERE ec.wType = 'B'
					AND ec.wAgentCodeIn = ct.wAgentCodeIn
					AND ec.wCurrCode = ct.wCurrCode
					AND mc.wLocationGrp = ac.wLocationGrp
					AND ec.wCurDateTime < ct.wCurDateTime
			),
			@sRunAmt_Win = (
				SELECT SUM(CASE WHEN ec.wTranType = 'CS' THEN 1 ELSE - 1 END * ec.wCashChip * CASE WHEN ec.wStoreType = 'WIN' THEN 1 ELSE 0 END)
				FROM cteAllChipTran ec WITH (NOLOCK)
				INNER JOIN dbo.mCompany mc ON ec.wCompNo = mc.wCompNo
				WHERE ec.wType = 'B'
					AND ec.wAgentCodeIn = ct.wAgentCodeIn
					AND ec.wCurrCode = ct.wCurrCode
					AND mc.wLocationGrp = ac.wLocationGrp
					AND ec.wCurDateTime < ct.wCurDateTime
			)
		FROM #sUpdateAgentLoc ac
		INNER JOIN #sUpdateSet us
			ON ac.wUpdateID = us.wUpdateID
		INNER JOIN cteAllChipTran ct
			ON us.RowID = ct.RowID
		WHERE ac.wRunAgentID = @sRunAgent + 1

		-- Case when first record
		SET @sRunAmt_Cash = ISNULL(@sRunAmt_Cash,0)
		Set @sRunAmt_Store = isnull(@sRunAmt_Store,0)
		Set @sRunAmt_Win = isnull(@sRunAmt_Win,0)

		--SET @sRunAmt_Cash = 0 -- for testing update Seq

		UPDATE
			tmpCT
		SET
			--@sRunAmt_Cash = @sRunAmt_Cash + 1 -- for testing update Seq
			@sRunAmt_Cash = @sRunAmt_Cash + (CASE WHEN tmpCt.wTranType='CS' THEN 1 ELSE -1 END * tmpCt.wCashChip)
			,tmpCt.wLocGrpTotAmt_Cash = @sRunAmt_Cash	
			,@sRunAmt_Store = @sRunAmt_Store + (CASE WHEN tmpCt.wTranType='CS' THEN 1 ELSE -1 END * tmpCt.wCashChip * CASE WHEN tmpCt.wStoreType = 'STORE_C' THEN 1 ELSE 0 END)
			,tmpCt.wLocTotAmt_Store = @sRunAmt_Store	
			,@sRunAmt_Win = @sRunAmt_Win + (CASE WHEN tmpCt.wTranType='CS' THEN 1 ELSE -1 END * tmpCt.wCashChip * CASE WHEN tmpCt.wStoreType = 'WIN' THEN 1 ELSE 0 END)
			,tmpCt.wLocTotAmt_Win = @sRunAmt_Win	
		FROM
    		#sUpdateSet  tmpCt WITH (INDEX(#updateSet_AgentLoc))
			--INNER JOIN (SELECT * FROM #sUpdateAgentLoc WHERE wRunAgentID = @sRunAgent + 1) ac 
			--ON tmpCt.wAgentCodeIn = ac.wAgentCodeIn 
			--AND tmpCt.wCurrCode = ac.wCurrCode
			--INNER JOIN mCompany mc ON mc.wCompNo = tmpCt.wCompNo AND mc.wLocationGrp = ac.wLocationGrp
			WHERE tmpCt.wAgentCodeIn = @sTmpAgentCodeIn And tmpCt.wCurrCode = @sTmpCurrCode And tmpCt.wLocationGrp = @sTmpLocationGrp

/* -- for testing update Seq
Select *,  (case when wTranType='CR' then -1 ELSE 1 END) * wCashChip as wCashChip_Real From #sUpdateSet tmpCT
WHERE tmpCT.wAgentCodeIn = @sTmpAgentCodeIn And tmpCT.wCurrCode = @sTmpCurrCode And tmpCT.wLocationGrp = @sTmpLocationGrp
Order by tmpCT.wUpdateID
*/

		SET @sRunAgent = @sRunAgent + 1
	END

	----------------------------------------------------------------------------------------------------------------

-- Preview gonna updated data
	;WITH cteAllChipTran AS (
	   SELECT
		  ect.wTranType, ect.wCashChip, ect.wType, ect.wAgentCodeIn, ect.wCompNo, ect.wCageCodeIn, ect.wCurrCode, ect.wCurDateTime, ect.wStoreType, ect.RowID, ect.wTotSetAmt_Cash, ect.wGrpTotAmt_Cash,
		  ect.wLocGrpTotAmt_Cash, ect.wGrpTotAmt_Store, ect.wTotAmt_Store, ect.wLocTotAmt_Store, ect.wTotAmt_Win, ect.wGrpTotAmt_Win, ect.wLocTotAmt_Win
	   FROM dbo.eChipTran AS ect WITH (NOLOCK)
	   UNION ALL
	   SELECT
		  vct.wTranType, vct.wCashChip, vct.wType, vct.wAgentCodeIn, vct.wCompNo, vct.wCageCodeIn, vct.wCurrCode, vct.wCurDateTime, vct.wStoreType, vct.RowID, vct.wTotSetAmt_Cash, vct.wGrpTotAmt_Cash,
		  vct.wLocGrpTotAmt_Cash, vct.wGrpTotAmt_Store, vct.wTotAmt_Store, vct.wLocTotAmt_Store, vct.wTotAmt_Win, vct.wGrpTotAmt_Win, vct.wLocTotAmt_Win
	   FROM arch.vwChipTran AS vct WITH (NOLOCK)
	)
	SELECT
		ct.RowID
		,ag.wAgentCode
		,ct.wCurDateTime
		,ct.wCurrCode
		,ct.wCashChip
		

		,FORMAT(ct.wTotSetAmt_Cash ,'#,##0.######') AS wTotSetAmt_Cash_Org
		,FORMAT(ct.wGrpTotAmt_Cash ,'#,##0.######') AS wGrpTotAmt_Cash_Org
		,FORMAT(ct.wLocGrpTotAmt_Cash ,'#,##0.######') AS wLocGrpTotAmt_Cash_Org

		,wNewTotSetAmt_Cash = FORMAT(tmpCt.wTotSetAmt_Cash ,'#,##0.######')
		,wNewGrpTotAmt_Cash = FORMAT(tmpCt.wGrpTotAmt_Cash ,'#,##0.######')
		,wNewLocGrpTotAmt_Cash = FORMAT(tmpCt.wLocGrpTotAmt_Cash ,'#,##0.######')

		,'Store >>>'

		,FORMAT(ct.wTotAmt_Store ,'#,##0.######') AS wTotAmt_Store_Org
		,FORMAT(ct.wGrpTotAmt_Store ,'#,##0.######') AS wGrpTotAmt_Store_Org
		,FORMAT(ct.wLocTotAmt_Store ,'#,##0.######') AS wLocTotAmt_Store_Org

		,wNewTotAmt_Store = FORMAT(tmpCt.wTotAmt_Store ,'#,##0.######')
		,wNewGrpTotAmt_Store = FORMAT(tmpCt.wGrpTotAmt_Store ,'#,##0.######')
		,wNewLocTotAmt_Store = FORMAT(tmpCt.wLocTotAmt_Store ,'#,##0.######')

		,ct.wStoreType
		,'WIN >>>'

		,FORMAT(ct.wTotAmt_Win ,'#,##0.######') AS wTotAmt_Win_Org
		,FORMAT(ct.wGrpTotAmt_Win ,'#,##0.######') AS wGrpTotAmt_Win_Org
		,FORMAT(ct.wLocTotAmt_Win ,'#,##0.######') AS wLocTotAmt_Win_Org

		,wNewTotAmt_Win = FORMAT(tmpCt.wTotAmt_Win ,'#,##0.######')
		,wNewGrpTotAmt_Win = FORMAT(tmpCt.wGrpTotAmt_Win ,'#,##0.######')
		,wNewLocTotAmt_Win = FORMAT(tmpCt.wLocTotAmt_Win ,'#,##0.######')

	FROM
   		cteAllChipTran ct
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
	Order by ct.wCurDateTime 
    
-- UPDATE DB    
    IF @pIsUpdate = 'Y' BEGIN
	    WITH cteAllChipTran AS (
		  SELECT 
			 wTotSetAmt_Cash, wGrpTotAmt_Cash, wLocGrpTotAmt_Cash, wTotAmt_Store, wGrpTotAmt_Store, wLocTotAmt_Store, wTotAmt_Win, wGrpTotAmt_Win, wLocTotAmt_Win, RowID 
		  FROM dbo.eChipTran AS ect
		  UNION ALL
		  SELECT 
			 wTotSetAmt_Cash, wGrpTotAmt_Cash, wLocGrpTotAmt_Cash, wTotAmt_Store, wGrpTotAmt_Store, wLocTotAmt_Store, wTotAmt_Win, wGrpTotAmt_Win, wLocTotAmt_Win, RowID 
		  FROM arch.vwChipTran AS vct
	    )
	    UPDATE
    		ct 
	    SET
			ct.wTotSetAmt_Cash = tmpCt.wTotSetAmt_Cash
			,ct.wGrpTotAmt_Cash = tmpCt.wGrpTotAmt_Cash
			,ct.wLocGrpTotAmt_Cash = tmpCt.wLocGrpTotAmt_Cash

			,ct.wTotAmt_Store = tmpCt.wTotAmt_Store
			,ct.wGrpTotAmt_Store = tmpCt.wGrpTotAmt_Store
			,ct.wLocTotAmt_Store = tmpCt.wLocTotAmt_Store

			,ct.wTotAmt_Win = tmpCt.wTotAmt_Win
			,ct.wGrpTotAmt_Win = tmpCt.wGrpTotAmt_Win
			,ct.wLocTotAmt_Win = tmpCt.wLocTotAmt_Win
	    FROM
    		cteAllChipTran ct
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
