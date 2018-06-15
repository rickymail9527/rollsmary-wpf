CREATE PROCEDURE [util].[spzRecalCustomerChipTranBBalance]
(
	/*
		Select * from mAgent Where wType ='AGENT' And wStatus='A' And wAgentCode_Old='AA1'
		exec util.spzUpdateCustomerChipTranBBalance '02/01/2013', '12/30/2013', '', '1000010180', 0 , 'N'
		exec util.spzUpdateCustomerChipTranBBalance '06/24/2015', '06/24/2015', '', '', 0 , 'N'		
	*/
	@pFDatetime	AS		DATETIME,
    @pTDatetime AS		DATETIME,
	@pLineGrp nvarchar(10),
	@pCustomerRID	    BIGINT = 0,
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
	;WITH cteCalCustBal AS (
		SELECT
			wCustomerRid, wCompNo, wCurrCode,
			SUM(CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END * ROUND(wCashChip,4)) AS wCashChip
		FROM
			dbo.eCustomerChipTran ecct WITH (NOLOCK)
		WHERE 
			wType='TB'
			And (@pCustomerRID = 0 Or wCustomerRid=@pCustomerRID)
		GROUP BY
			wCustomerRid, wCompNo, wCurrCode
	)
	----
	UPDATE
		ab
	SET
		ab.wTelBChip = cab.wCashChip
	FROM
		dbo.mCustomerBal  ab 
	INNER JOIN
		cteCalCustBal cab ON ab.wCustomerRid = cab.wCustomerRid AND ab.wCompNo = cab.wCompNo And ab.wCurrCode = cab.wCurrCode
	WHERE 
		ab.wTelBChip != cab.wCashChip
		And (@pCustomerRID = 0 Or ab.wCustomerRID=@pCustomerRID)

	----------------------------------------------------------------------------------------
	SELECT
    	IDENTITY(INT) AS wUpdateID
		, ct.RowID
		, ct.wCompNo
		, ct.wCustomerRid
		, ct.wCurrCode
		, ct.wCashChip
		, ct.wTranType
		, ct.wTotSetAmt_Cash
		, ct.wGrpTotAmt_Cash
    INTO
    	#sUpdateSet
    FROM
		eCustomerChipTran ct WITH (NOLOCK)
	INNER JOIN
		mAgent a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn
	WHERE
		ct.wType = 'TB'
	AND 
    	(@pCustomerRID = 0 Or ct.wCustomerRID=@pCustomerRID)
	AND
		(ISNULL(@pLineGrp, '') = '' OR a.wLineGrp = @pLineGrp)
	AND 
    	CONVERT(DATE,wCurDateTime) BETWEEN ISNULL(@pFDatetime, '19900101') AND ISNULL(@pTDatetime, GETDATE())
	AND
		(ct.wCompNo=@pCompNo OR @pCompNo = 0)
	ORDER BY ct.wCurDateTime, ct.RowID

	--For Update by Seq
	CREATE CLUSTERED INDEX index_name
	ON #sUpdateSet (wUpdateID)
	
	----------------------------------------------------
	DECLARE 
	@sRunAgent int = 0
	, @sRunAmt_Cash NUMERIC(18,4) = 0

	-- Update wTotSetAmt_Cash
	SELECT 
	IDENTITY(INT) AS wRunAgentID
	,wCustomerRid
	,wCompNo
	,wCurrCode
	,MIN(wUpdateID) as wUpdateID
	INTO #sUpdateCustomerComp
	FROM  #sUpdateSet 
	GROUP BY wCustomerRid,wCompNo,wCurrCode

	----------------------------------------------------
	WHILE (@sRunAgent < (SELECT COUNT(*) FROM #sUpdateCustomerComp))
	BEGIN

		SET @sRunAmt_Cash = 0

		-- Get Last wTotSetAmt_Cash
		SELECT @sRunAmt_Cash = (
		SELECT SUM(CASE WHEN wTranType = 'CS' THEN 1 ELSE - 1 END * wCashChip)
		FROM eCustomerChipTran WITH (NOLOCK)
		WHERE wType = 'TB'
			AND wAgentCodeIn = ct.wAgentCodeIn
			AND wCustomerRid = ct.wCustomerRid
			AND wCompNo = ct.wCompNo
			AND wCurrCode = ct.wCurrCode
			AND wCurDateTime < ct.wCurDateTime
		)
		FROM #sUpdateCustomerComp ac
		INNER JOIN #sUpdateSet us
			ON ac.wUpdateID = us.wUpdateID
		INNER JOIN eCustomerChipTran ct
			ON us.RowID = ct.RowID
		WHERE AC.wRunAgentID = @sRunAgent + 1
		
		-- Case when first record
		Set @sRunAmt_Cash = isnull(@sRunAmt_Cash,0)
		
		UPDATE
			tmpCT
		SET
			wTotSetAmt_Cash = @sRunAmt_Cash 
			,@sRunAmt_Cash = @sRunAmt_Cash + (CASE WHEN wTranType='CS' THEN 1 ELSE -1 END * wCashChip)
		FROM
    		#sUpdateSet tmpCT 
		INNER JOIN (SELECT * FROM #sUpdateCustomerComp WHERE wRunAgentID = @sRunAgent + 1) ac ON
		tmpCt.wCustomerRid = ac.wCustomerRid 
		and tmpCt.wCompNo = ac.wCompNo
		and tmpCT.wCurrCode = ac.wCurrCode

		SET @sRunAgent = @sRunAgent + 1
	END

	-- Update wGrpTotAmt_Cash
	SELECT 
		IDENTITY(INT) AS wRunAgentID
		,wCustomerRid
		,wCurrCode
		,MIN(wUpdateID) as wUpdateID
	INTO #sUpdateCustomer
	FROM  #sUpdateSet 
	GROUP BY wCustomerRid,wCurrCode

	SET @sRunAgent = 0 

	WHILE (@sRunAgent < (SELECT COUNT(*) FROM #sUpdateCustomer))
	BEGIN

		SET @sRunAmt_Cash = 0

		-- Get Last wTotSetAmt_Cash
		SELECT @sRunAmt_Cash = (
		SELECT SUM(CASE WHEN wTranType = 'CS' THEN 1 ELSE - 1 END * wCashChip)
		FROM eCustomerChipTran WITH (NOLOCK)
		WHERE wType = 'TB'
			AND wAgentCodeIn = ct.wAgentCodeIn
			AND wCustomerRid = ct.wCustomerRid
			AND wCurrCode = ct.wCurrCode
			AND wCurDateTime < ct.wCurDateTime
		)
		FROM #sUpdateCustomer ac
		INNER JOIN #sUpdateSet us
			ON ac.wUpdateID = us.wUpdateID
		INNER JOIN eCustomerChipTran ct
			ON us.RowID = ct.RowID
		WHERE AC.wRunAgentID = @sRunAgent + 1

		-- Case when first record
		SET @sRunAmt_Cash = ISNULL(@sRunAmt_Cash,0)

		UPDATE
			tmpCT
		SET
			@sRunAmt_Cash = 
			@sRunAmt_Cash + (CASE WHEN wTranType='CS' THEN 1 ELSE -1 END * wCashChip),
			wGrpTotAmt_Cash = @sRunAmt_Cash	
		FROM
    		#sUpdateSet  tmpCt
			INNER JOIN (SELECT * FROM #sUpdateCustomer WHERE wRunAgentID = @sRunAgent + 1) ac 
			ON tmpCt.wCustomerRid = ac.wCustomerRid 
			AND tmpCt.wCurrCode = ac.wCurrCode


		SET @sRunAgent = @sRunAgent + 1
	END

-- Preview gonna updated data
	SELECT
    	ct.RowID, ct.wAgentCode, ct.wCurDateTime, ct.wCurrCode, ct.wCashChip, ct.wTotSetAmt_Cash, ct.wGrpTotAmt_Cash,
        wNewTotSetAmt_Cash = tmpCt.wTotSetAmt_Cash, wNewGrpTotAmt_Cash = tmpCt.wGrpTotAmt_Cash
	FROM
   		vwCustomerChipTran  ct
    INNER JOIN
   		#sUpdateSet tmpCt ON ct.RowID = tmpCt.RowID
    WHERE
   		ct.wTotSetAmt_Cash != tmpCt.wTotSetAmt_Cash
    OR
   		ct.wGrpTotAmt_Cash != tmpCt.wGrpTotAmt_Cash    
    
-- UPDATE DB    
    IF @pIsUpdate = 'Y' BEGIN
	    UPDATE
    		ct 
	    SET
    		wTotSetAmt_Cash = tmpCt.wTotSetAmt_Cash,
        	wGrpTotAmt_Cash = tmpCt.wGrpTotAmt_Cash
	    FROM
    		eCustomerChipTran ct
	    INNER JOIN
    		#sUpdateSet tmpCt ON ct.RowID = tmpCt.RowID
	    WHERE
    		ct.wTotSetAmt_Cash != tmpCt.wTotSetAmt_Cash
	    OR
    		ct.wGrpTotAmt_Cash != tmpCt.wGrpTotAmt_Cash
    END


	IF OBJECT_ID('tempdb..#sUpdateSet') IS NOT NULL
		DROP TABLE #sUpdateSet

	IF OBJECT_ID('tempdb..#sUpdateCustomerComp') IS NOT NULL
		DROP TABLE #sUpdateCustomerComp

	IF OBJECT_ID('tempdb..#sUpdateCustomer') IS NOT NULL
		DROP TABLE #sUpdateCustomer

END