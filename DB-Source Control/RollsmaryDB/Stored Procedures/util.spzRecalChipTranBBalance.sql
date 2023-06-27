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


	IF ((SELECT COUNT(*) FROM dbo.mAgent WHERE wAgentCodeIn = @pAgentCodeIn) = 0)
	BEGIN
		SELECT N'@pAgentCodeIn 不能為空'
		RETURN
	END


	;WITH cteAllChipTran AS (
		SELECT RowID
			,wCompNo
			,wCageCodeIn
			,wDate
			,wCurDateTime
			,wShift
			,wOrgDate
			,wCounter
			,wTranType
			,wAgentCodeIn
			,wDepositor
			,wRefNo
			,wChipCode
			,wCashChip
			,wNNChip
			,wCashChip_ToNew
			,wNNChip_ToNew
			,wStoreType
			,wType
			,wSysRemark
			,wRemark
			,wStatus
			,wLastSettleDate
			,wTotSetAmt_Cash
			,wTotSetAmt_NN
			,wPeriodCodeIn
			,wPrtPage
			,wPrtRow
			,wLinkRefNo
			,wGuid
			,wUpdBy
			,wUpdDt
			,wGrpTotAmt_Cash
			,wIsInternal
			,wIsInterest
			,wInterestYearMth
			,wAuthBy
			,wIOURefNo
			,wGuidType
			,wCustomerRid
			,wSettleInstantTranNo
			,wCurrCode
			,wFxRate
			,wMonthlyRowID
			,wToken
			,wIsTransfer
			,wLocGrpTotAmt_Cash
			,wTotAmt_Store
			,wGrpTotAmt_Store
			,wLocTotAmt_Store
			,wTotAmt_Win
			,wGrpTotAmt_Win
			,wLocTotAmt_Win
			,wLineGrp
		FROM dbo.eChipTran AS ect WITH (NOLOCK)
		UNION ALL
		SELECT
			RowID
			,wCompNo
			,wCageCodeIn
			,wDate
			,wCurDateTime
			,wShift
			,wOrgDate
			,wCounter
			,wTranType
			,wAgentCodeIn
			,wDepositor
			,wRefNo
			,wChipCode
			,wCashChip
			,wNNChip
			,wCashChip_ToNew
			,wNNChip_ToNew
			,wStoreType
			,wType
			,wSysRemark
			,wRemark
			,wStatus
			,wLastSettleDate
			,wTotSetAmt_Cash
			,wTotSetAmt_NN
			,wPeriodCodeIn
			,wPrtPage
			,wPrtRow
			,wLinkRefNo
			,wGuid
			,wUpdBy
			,wUpdDt
			,wGrpTotAmt_Cash
			,wIsInternal
			,wIsInterest
			,wInterestYearMth
			,wAuthBy
			,wIOURefNo
			,wGuidType
			,wCustomerRid
			,wSettleInstantTranNo
			,wCurrCode
			,wFxRate
			,wMonthlyRowID
			,wToken
			,wIsTransfer
			,wLocGrpTotAmt_Cash
			,wTotAmt_Store
			,wGrpTotAmt_Store
			,wLocTotAmt_Store
			,wTotAmt_Win
			,wGrpTotAmt_Win
			,wLocTotAmt_Win
			,wLineGrp
		FROM arch.vwChipTran AS vct WITH (NOLOCK)
	)
	--Keep tmp table
	SELECT * 
	INTO #sChipTran
	FROM cteAllChipTran 
	WHERE 
		wAgentCodeIn = @pAgentCodeIn 
	AND
		wType = 'B'
	AND
		(wCompNo=@pCompNo OR @pCompNo = 0)

	----------------------------------------------------------------------------------------

	;WITH cteAllChipTran AS (
	   SELECT
		  ect.wCurDateTime, ect.RowID, ect.wCompNo, ect.wCageCodeIn, ect.wAgentCodeIn, ect.wCurrCode, ect.wCashChip, ect.wTranType, ect.wStoreType, ect.wTotSetAmt_Cash, ect.wGrpTotAmt_Cash, ect.wLocGrpTotAmt_Cash,
		  ect.wTotAmt_Store, ect.wGrpTotAmt_Store, ect.wLocTotAmt_Store, ect.wTotAmt_Win, ect.wGrpTotAmt_Win, ect.wLocTotAmt_Win, ect.wType
	   FROM #sChipTran AS ect WITH (NOLOCK)
	   INNER JOIN dbo.mAgent ma
	   ON ect.wAgentCodeIn = ma.wAgentCodeIn
	   LEFT JOIN dbo.mCompanyLineGrp mclg ON ma.wLineGrp = mclg.wLineGrp AND ect.wCompNo = mclg.wCompNo AND ect.wCageCodeIn = mclg.wCageCodeIn AND mclg.wExpireYearMth = '' AND mclg.wHaveCounter = 1
	   WHERE (ISNULL(@pLineGrp, '') = '' AND mclg.RowID IS NULL)
	   OR mclg.wLineGrp = @pLineGrp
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
			 FROM #sChipTran AS ect WITH (NOLOCK)
				INNER JOIN dbo.mAgent ma
			    ON ect.wAgentCodeIn = ma.wAgentCodeIn
			    LEFT JOIN dbo.mCompanyLineGrp mclg ON ma.wLineGrp = mclg.wLineGrp AND ect.wCompNo = mclg.wCompNo AND ect.wCageCodeIn = mclg.wCageCodeIn AND mclg.wExpireYearMth = '' AND mclg.wHaveCounter = 1
			    WHERE (ISNULL(@pLineGrp, '') = '' AND mclg.RowID IS NULL)
			    OR mclg.wLineGrp = @pLineGrp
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
				SELECT SUM(CASE WHEN c.wTranType = 'CS' THEN 1 ELSE - 1 END * c.wCashChip * CASE WHEN c.wStoreType IN ('STORE_C', 'STORE_CC', 'STORE_CH','WIN_R', 'STORE_C_N', 'STORE_CC_N', 'STORE_CH_N', 'WIN_R_N') THEN 1 ELSE 0 END)
				FROM cteAllChipTran c WITH (NOLOCK)
				WHERE c.wType = 'B'
					AND c.wAgentCodeIn = ct.wAgentCodeIn
					AND c.wCompNo = ct.wCompNo
					AND c.wCageCodeIn = ct.wCageCodeIn
					AND c.wCurrCode = ct.wCurrCode
					AND c.wCurDateTime < ct.wCurDateTime
			),
			@sRunAmt_Win = (
				SELECT SUM(CASE WHEN c.wTranType = 'CS' THEN 1 ELSE - 1 END * c.wCashChip * CASE WHEN c.wStoreType IN ('WIN','WIN_C', 'WIN_C_N', 'WIN_N') THEN 1 ELSE 0 END)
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

		;WITH cteUpdate AS (
			SELECT TOP 100000000 * FROM #sUpdateSet tmpCt
			WHERE tmpCT.wAgentCodeIn = @sTmpAgentCodeIn And tmpCT.wCompNo = @sTmpCompNo And tmpCT.wCageCodeIn = @sTmpCageCodeIn And tmpCT.wCurrCode= @sTmpCurrCode
			ORDER BY tmpCt.wUpdateID ASC
		)	

		UPDATE
			tmpCT
		SET
			--@sRunAmt_Cash = @sRunAmt_Cash + 1 -- for testing update Seq
			@sRunAmt_Cash = @sRunAmt_Cash + (CASE WHEN tmpCT.wTranType='CS' THEN 1 ELSE -1 END * tmpCT.wCashChip * CASE WHEN tmpCT.wStoreType IN ('CHIP_DIS') THEN 0 ELSE 1 END) -- 交易碼不計算
			,tmpCT.wTotSetAmt_Cash = @sRunAmt_Cash 
			,@sRunAmt_Store = @sRunAmt_Store + (CASE WHEN tmpCT.wTranType='CS' THEN 1 ELSE -1 END * tmpCT.wCashChip * CASE WHEN tmpCT.wStoreType IN ('STORE_C', 'STORE_CC', 'STORE_CH','WIN_R', 'STORE_C_N', 'STORE_CC_N', 'STORE_CH_N', 'WIN_R_N') THEN 1 ELSE 0 END)
			,tmpCT.wTotAmt_Store = @sRunAmt_Store 
			,@sRunAmt_Win = @sRunAmt_Win + (CASE WHEN tmpCT.wTranType='CS' THEN 1 ELSE -1 END * tmpCT.wCashChip * CASE WHEN tmpCT.wStoreType IN ('WIN','WIN_C', 'WIN_C_N', 'WIN_N') THEN 1 ELSE 0 END)
			,tmpCT.wTotAmt_Win = @sRunAmt_Win 			
		FROM
    		cteUpdate tmpCT 
		--INNER JOIN (SELECT * FROM #sUpdateAgentComp WHERE wRunAgentID = @sRunAgent + 1) ac 
		--ON tmpCt.wAgentCodeIn = ac.wAgentCodeIn 
		--and tmpCT.wCompNo = ac.wCompNo
		--AND tmpCT.wCageCodeIn = ac.wCageCodeIn
		--and tmpCT.wCurrCode = ac.wCurrCode
		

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
			 FROM #sChipTran AS ect WITH (NOLOCK)
			 INNER JOIN dbo.mAgent ma
			    ON ect.wAgentCodeIn = ma.wAgentCodeIn
			    LEFT JOIN dbo.mCompanyLineGrp mclg ON ma.wLineGrp = mclg.wLineGrp AND ect.wCompNo = mclg.wCompNo AND ect.wCageCodeIn = mclg.wCageCodeIn AND mclg.wExpireYearMth = '' AND mclg.wHaveCounter = 1
			    WHERE (ISNULL(@pLineGrp, '') = '' AND mclg.RowID IS NULL)
			    OR mclg.wLineGrp = @pLineGrp
	    )
		SELECT 
			@sRunAmt_Cash = (
				SELECT SUM(CASE WHEN c.wTranType = 'CS' THEN 1 ELSE - 1 END * c.wCashChip * CASE WHEN c.wStoreType IN ('CHIP_DIS') THEN 0 ELSE 1 END) -- 交易碼不計算
				FROM cteAllChipTran c WITH (NOLOCK)
				WHERE c.wType = 'B'
					AND c.wAgentCodeIn = ct.wAgentCodeIn
					AND c.wCurrCode = ct.wCurrCode
					AND c.wCurDateTime < ct.wCurDateTime
			),
			@sRunAmt_Store = (
				SELECT SUM(CASE WHEN c.wTranType = 'CS' THEN 1 ELSE - 1 END * c.wCashChip * CASE WHEN c.wStoreType IN ('STORE_C', 'STORE_CC', 'STORE_CH','WIN_R', 'STORE_C_N', 'STORE_CC_N', 'STORE_CH_N', 'WIN_R_N') THEN 1 ELSE 0 END)
				FROM cteAllChipTran c WITH (NOLOCK)
				WHERE c.wType = 'B'
					AND c.wAgentCodeIn = ct.wAgentCodeIn
					AND c.wCurrCode = ct.wCurrCode
					AND c.wCurDateTime < ct.wCurDateTime
			),
			@sRunAmt_Win = (
				SELECT SUM(CASE WHEN c.wTranType = 'CS' THEN 1 ELSE - 1 END * c.wCashChip * CASE WHEN c.wStoreType IN ('WIN','WIN_C', 'WIN_C_N', 'WIN_N') THEN 1 ELSE 0 END)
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

		;WITH cteUpdate AS (
			SELECT TOP 100000000 * FROM #sUpdateSet tmpCt
			WHERE tmpCt.wAgentCodeIn = @sTmpAgentCodeIn and tmpCt.wCurrCode= @sTmpCurrCode
			ORDER BY tmpCt.wUpdateID ASC
		)			

		UPDATE
			tmpCT
		SET
			--@sRunAmt_Cash = @sRunAmt_Cash + 1 -- for testing update Seq
			@sRunAmt_Cash = @sRunAmt_Cash + (CASE WHEN tmpCt.wTranType='CS' THEN 1 ELSE -1 END * tmpCt.wCashChip * CASE WHEN tmpCt.wStoreType IN ('CHIP_DIS') THEN 0 ELSE 1 END) -- 交易碼不計算
			,tmpCt.wGrpTotAmt_Cash = @sRunAmt_Cash	
			,@sRunAmt_Store = @sRunAmt_Store + (CASE WHEN tmpCt.wTranType='CS' THEN 1 ELSE -1 END * tmpCt.wCashChip * CASE WHEN tmpCt.wStoreType IN ('STORE_C', 'STORE_CC', 'STORE_CH','WIN_R', 'STORE_C_N', 'STORE_CC_N', 'STORE_CH_N', 'WIN_R_N') THEN 1 ELSE 0 END)
			,tmpCt.wGrpTotAmt_Store = @sRunAmt_Store	
			,@sRunAmt_Win = @sRunAmt_Win + (CASE WHEN tmpCt.wTranType='CS' THEN 1 ELSE -1 END * tmpCt.wCashChip * CASE WHEN tmpCt.wStoreType IN ('WIN','WIN_C', 'WIN_C_N', 'WIN_N') THEN 1 ELSE 0 END)
			,tmpCt.wGrpTotAmt_Win = @sRunAmt_Win	
		FROM
    		cteUpdate tmpCt  
		--INNER JOIN (SELECT * FROM #sUpdateAgent WHERE wRunAgentID = @sRunAgent + 1) ac 
		--ON tmpCt.wAgentCodeIn = ac.wAgentCodeIn 
		--AND tmpCt.wCurrCode = ac.wCurrCode
		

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
			 FROM #sChipTran AS ect WITH (NOLOCK)
			 INNER JOIN dbo.mAgent ma
			    ON ect.wAgentCodeIn = ma.wAgentCodeIn
			    LEFT JOIN dbo.mCompanyLineGrp mclg ON ma.wLineGrp = mclg.wLineGrp AND ect.wCompNo = mclg.wCompNo AND ect.wCageCodeIn = mclg.wCageCodeIn AND mclg.wExpireYearMth = '' AND mclg.wHaveCounter = 1
			    WHERE (ISNULL(@pLineGrp, '') = '' AND mclg.RowID IS NULL)
			    OR mclg.wLineGrp = @pLineGrp
	    )
		SELECT 
			@sRunAmt_Cash = (
				SELECT SUM(CASE WHEN ec.wTranType = 'CS' THEN 1 ELSE - 1 END * ec.wCashChip * CASE WHEN ec.wStoreType IN ('CHIP_DIS') THEN 0 ELSE 1 END) -- 交易碼不計算
				FROM cteAllChipTran ec WITH (NOLOCK)
				INNER JOIN dbo.mCompany mc ON ec.wCompNo = mc.wCompNo
				WHERE ec.wType = 'B'
					AND ec.wAgentCodeIn = ct.wAgentCodeIn
					AND ec.wCurrCode = ct.wCurrCode
					AND mc.wLocationGrp = ac.wLocationGrp
					AND ec.wCurDateTime < ct.wCurDateTime
			),
			@sRunAmt_Store = (
				SELECT SUM(CASE WHEN ec.wTranType = 'CS' THEN 1 ELSE - 1 END * ec.wCashChip * CASE WHEN ec.wStoreType IN ('STORE_C', 'STORE_CC', 'STORE_CH','WIN_R', 'STORE_C_N', 'STORE_CC_N', 'STORE_CH_N', 'WIN_R_N') THEN 1 ELSE 0 END)
				FROM cteAllChipTran ec WITH (NOLOCK)
				INNER JOIN dbo.mCompany mc ON ec.wCompNo = mc.wCompNo
				WHERE ec.wType = 'B'
					AND ec.wAgentCodeIn = ct.wAgentCodeIn
					AND ec.wCurrCode = ct.wCurrCode
					AND mc.wLocationGrp = ac.wLocationGrp
					AND ec.wCurDateTime < ct.wCurDateTime
			),
			@sRunAmt_Win = (
				SELECT SUM(CASE WHEN ec.wTranType = 'CS' THEN 1 ELSE - 1 END * ec.wCashChip * CASE WHEN ec.wStoreType IN ('WIN','WIN_C', 'WIN_C_N', 'WIN_N') THEN 1 ELSE 0 END)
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


		;WITH cteUpdate AS (
			SELECT TOP 100000000 * FROM #sUpdateSet tmpCt
			WHERE tmpCt.wAgentCodeIn = @sTmpAgentCodeIn And tmpCt.wCurrCode = @sTmpCurrCode And tmpCt.wLocationGrp = @sTmpLocationGrp
			ORDER BY tmpCt.wUpdateID ASC
		)			

		UPDATE
			tmpCT
		SET
			--@sRunAmt_Cash = @sRunAmt_Cash + 1 -- for testing update Seq
			@sRunAmt_Cash = @sRunAmt_Cash + (CASE WHEN tmpCt.wTranType='CS' THEN 1 ELSE -1 END * tmpCt.wCashChip * CASE WHEN tmpCt.wStoreType IN ('CHIP_DIS') THEN 0 ELSE 1 END) -- 交易碼不計算
			,tmpCt.wLocGrpTotAmt_Cash = @sRunAmt_Cash	
			,@sRunAmt_Store = @sRunAmt_Store + (CASE WHEN tmpCt.wTranType='CS' THEN 1 ELSE -1 END * tmpCt.wCashChip * CASE WHEN tmpCt.wStoreType IN ('STORE_C', 'STORE_CC', 'STORE_CH','WIN_R', 'STORE_C_N', 'STORE_CC_N', 'STORE_CH_N', 'WIN_R_N') THEN 1 ELSE 0 END)
			,tmpCt.wLocTotAmt_Store = @sRunAmt_Store	
			,@sRunAmt_Win = @sRunAmt_Win + (CASE WHEN tmpCt.wTranType='CS' THEN 1 ELSE -1 END * tmpCt.wCashChip * CASE WHEN tmpCt.wStoreType IN ('WIN','WIN_C', 'WIN_C_N', 'WIN_N') THEN 1 ELSE 0 END)
			,tmpCt.wLocTotAmt_Win = @sRunAmt_Win	
		FROM
    		 cteUpdate tmpCt 
			-- WITH (INDEX(#updateSet_AgentLoc))
			----INNER JOIN (SELECT * FROM #sUpdateAgentLoc WHERE wRunAgentID = @sRunAgent + 1) ac 
			----ON tmpCt.wAgentCodeIn = ac.wAgentCodeIn 
			----AND tmpCt.wCurrCode = ac.wCurrCode
			----INNER JOIN mCompany mc ON mc.wCompNo = tmpCt.wCompNo AND mc.wLocationGrp = ac.wLocationGrp
			

/* -- for testing update Seq
Select *,  (case when wTranType='CR' then -1 ELSE 1 END) * wCashChip as wCashChip_Real From #sUpdateSet tmpCT
WHERE tmpCT.wAgentCodeIn = @sTmpAgentCodeIn And tmpCT.wCurrCode = @sTmpCurrCode And tmpCT.wLocationGrp = @sTmpLocationGrp
Order by tmpCT.wUpdateID
*/

		SET @sRunAgent = @sRunAgent + 1
	END

	----------------------------------------------------------------------------------------------------------------

-- Preview gonna updated data

	SELECT COUNT(*) AS wNumofRecord
	FROM
   		#sChipTran ct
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

	------------------------------------------------------------------------------------------------------------------------

	SELECT TOP 100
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

		,ct.wTotSetAmt_Cash - tmpCt.wTotSetAmt_Cash AS wTotSetAmt_CashDiff
		,ct.wGrpTotAmt_Cash - tmpCt.wGrpTotAmt_Cash AS wGrpTotAmt_CashDiff
		,ct.wLocGrpTotAmt_Cash - tmpCt.wLocGrpTotAmt_Cash AS wLocGrpTotAmt_CashDiff

		,ct.wStoreType
		,'Store >>>'

		,FORMAT(ct.wTotAmt_Store ,'#,##0.######') AS wTotAmt_Store_Org
		,FORMAT(ct.wGrpTotAmt_Store ,'#,##0.######') AS wGrpTotAmt_Store_Org
		,FORMAT(ct.wLocTotAmt_Store ,'#,##0.######') AS wLocTotAmt_Store_Org

		,wNewTotAmt_Store = FORMAT(tmpCt.wTotAmt_Store ,'#,##0.######')
		,wNewGrpTotAmt_Store = FORMAT(tmpCt.wGrpTotAmt_Store ,'#,##0.######')
		,wNewLocTotAmt_Store = FORMAT(tmpCt.wLocTotAmt_Store ,'#,##0.######')

		,ct.wTotAmt_Store - tmpCt.wTotAmt_Store AS wTotAmt_StoreDiff
		,ct.wGrpTotAmt_Store - tmpCt.wGrpTotAmt_Store AS wGrpTotAmt_StoreDiff
		,ct.wLocTotAmt_Store - tmpCt.wLocTotAmt_Store AS wLocTotAmt_StoreDiff
	
		,'WIN >>>'

		,FORMAT(ct.wTotAmt_Win ,'#,##0.######') AS wTotAmt_Win_Org
		,FORMAT(ct.wGrpTotAmt_Win ,'#,##0.######') AS wGrpTotAmt_Win_Org
		,FORMAT(ct.wLocTotAmt_Win ,'#,##0.######') AS wLocTotAmt_Win_Org

		,wNewTotAmt_Win = FORMAT(tmpCt.wTotAmt_Win ,'#,##0.######')
		,wNewGrpTotAmt_Win = FORMAT(tmpCt.wGrpTotAmt_Win ,'#,##0.######')
		,wNewLocTotAmt_Win = FORMAT(tmpCt.wLocTotAmt_Win ,'#,##0.######')

		,ct.wTotAmt_Win - tmpCt.wTotAmt_Win AS wTotAmt_WinDiff
		,ct.wGrpTotAmt_Win - tmpCt.wGrpTotAmt_Win AS wGrpTotAmt_WinDiff
		,ct.wLocTotAmt_Win - tmpCt.wLocTotAmt_Win AS wLocTotAmt_WinDiff

	FROM
   		#sChipTran ct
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
	--Order by ct.wCurDateTime 

    
-- UPDATE DB    
    IF @pIsUpdate = 'Y' BEGIN

		SELECT 'RunUpdate'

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
    		dbo.eChipTran ct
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
