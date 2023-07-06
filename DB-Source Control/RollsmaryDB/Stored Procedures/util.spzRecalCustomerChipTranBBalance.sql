SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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
	;WITH cteAllCustomerChipTran AS (
	   SELECT ecct.wCustomerRid, ecct.wCompNo, ecct.wCageCodeIn, ecct.wCurrCode, ecct.wTranType, ecct.wCashChip, ecct.wType FROM dbo.eCustomerChipTran AS ecct WITH (NOLOCK)
	   UNION ALL
	   SELECT vcct.wCustomerRid, vcct.wCompNo, vcct.wCageCodeIn, vcct.wCurrCode, vcct.wTranType, vcct.wCashChip, vcct.wType FROM arch.vwCustomerChipTran AS vcct WITH (NOLOCK)
	),
	cteCalCustBal AS (
		SELECT
			ecct.wCustomerRid, ecct.wCompNo, ecct.wCageCodeIn, ecct.wCurrCode,
			SUM(CASE WHEN ecct.wTranType = 'CS' THEN 1 ELSE -1 END * ROUND(ecct.wCashChip,4)) AS wCashChip
		FROM
			cteAllCustomerChipTran ecct
		WHERE 
			ecct.wType='TB'
			And (@pCustomerRID = 0 Or ecct.wCustomerRid=@pCustomerRID)
		GROUP BY
			ecct.wCustomerRid, ecct.wCompNo, ecct.wCageCodeIn, ecct.wCurrCode
	)
	----
	UPDATE
		ab
	SET
		ab.wTelBChip = cab.wCashChip
	FROM
		dbo.mCustomerBal  ab 
	INNER JOIN
		cteCalCustBal cab ON ab.wCustomerRID = cab.wCustomerRid AND ab.wCompNo = cab.wCompNo And ab.wCurrCode = cab.wCurrCode AND ab.wCageCodeIn = cab.wCageCodeIn
	WHERE 
		ab.wTelBChip != cab.wCashChip
		And (@pCustomerRID = 0 Or ab.wCustomerRID=@pCustomerRID)

	----------------------------------------------------------------------------------------

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFDatetime)
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArch VARCHAR(1);

		SET @sTable = 'Arch';
		SET @sDateTime = @pFDatetime;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArch OUTPUT;	--varchar(1)
	
	;WITH cteAllCustomerChipTran AS (
	   SELECT
		  ecct.RowID, ecct.wCompNo, ecct.wCustomerRid, ecct.wCurrCode, ecct.wCashChip, ecct.wTranType, ecct.wTotSetAmt_Cash, ecct.wGrpTotAmt_Cash, ecct.wAgentCodeIn, ecct.wCurDateTime, ecct.wType
	   FROM dbo.eCustomerChipTran AS ecct WITH (NOLOCK)
	   UNION ALL
	   SELECT
		  vcct.RowID, vcct.wCompNo, vcct.wCustomerRid, vcct.wCurrCode, vcct.wCashChip, vcct.wTranType, vcct.wTotSetAmt_Cash, vcct.wGrpTotAmt_Cash, vcct.wAgentCodeIn, vcct.wCurDateTime, vcct.wType
	   FROM arch.vwCustomerChipTran AS vcct WITH (NOLOCK)
	)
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
		cteAllCustomerChipTran ct
	INNER JOIN
		dbo.mAgent a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn
	WHERE
		ct.wType = 'TB'
	AND 
    	(@pCustomerRID = 0 Or ct.wCustomerRid=@pCustomerRID)
	AND
		(ISNULL(@pLineGrp, '') = '' OR a.wLineGrp = @pLineGrp)
	AND 
    	CONVERT(DATE,ct.wCurDateTime) BETWEEN ISNULL(@pFDatetime, '19900101') AND ISNULL(@pTDatetime, GETDATE())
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
		;WITH cteAllCustomerChipTran AS (
		     SELECT
		  	  ecct.RowID, ecct.wCompNo, ecct.wCustomerRid, ecct.wCurrCode, ecct.wCashChip, ecct.wTranType, ecct.wTotSetAmt_Cash, ecct.wAgentCodeIn, ecct.wCurDateTime, ecct.wType
		     FROM dbo.eCustomerChipTran AS ecct WITH (NOLOCK)
		     UNION ALL
		     SELECT
		  	  vcct.RowID, vcct.wCompNo, vcct.wCustomerRid, vcct.wCurrCode, vcct.wCashChip, vcct.wTranType, vcct.wTotSetAmt_Cash, vcct.wAgentCodeIn, vcct.wCurDateTime, vcct.wType
		     FROM arch.vwCustomerChipTran AS vcct WITH (NOLOCK)
		)
		SELECT @sRunAmt_Cash = (
		SELECT SUM(CASE WHEN cteAllCustomerChipTran.wTranType = 'CS' THEN 1 ELSE - 1 END * cteAllCustomerChipTran.wCashChip)
		FROM cteAllCustomerChipTran
		WHERE cteAllCustomerChipTran.wType = 'TB'
			AND cteAllCustomerChipTran.wAgentCodeIn = ct.wAgentCodeIn
			AND cteAllCustomerChipTran.wCustomerRid = ct.wCustomerRid
			AND cteAllCustomerChipTran.wCompNo = ct.wCompNo
			AND cteAllCustomerChipTran.wCurrCode = ct.wCurrCode
			AND cteAllCustomerChipTran.wCurDateTime < ct.wCurDateTime
		)
		FROM #sUpdateCustomerComp ac
		INNER JOIN #sUpdateSet us
			ON ac.wUpdateID = us.wUpdateID
		INNER JOIN cteAllCustomerChipTran ct
			ON us.RowID = ct.RowID
		WHERE ac.wRunAgentID = @sRunAgent + 1
		
		-- Case when first record
		Set @sRunAmt_Cash = isnull(@sRunAmt_Cash,0)
		
		UPDATE
			tmpCT
		SET
			tmpCT.wTotSetAmt_Cash = @sRunAmt_Cash 
			,@sRunAmt_Cash = @sRunAmt_Cash + (CASE WHEN tmpCT.wTranType='CS' THEN 1 ELSE -1 END * tmpCT.wCashChip)
		FROM
    		#sUpdateSet tmpCT 
		INNER JOIN (SELECT * FROM #sUpdateCustomerComp WHERE wRunAgentID = @sRunAgent + 1) ac ON
		tmpCT.wCustomerRid = ac.wCustomerRid 
		and tmpCT.wCompNo = ac.wCompNo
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
		;WITH cteAllCustomerChipTran AS (
		     SELECT
		  	  ecct.RowID, ecct.wCompNo, ecct.wCustomerRid, ecct.wCurrCode, ecct.wCashChip, ecct.wTranType, ecct.wTotSetAmt_Cash, ecct.wAgentCodeIn, ecct.wCurDateTime, ecct.wType
		     FROM dbo.eCustomerChipTran AS ecct WITH (NOLOCK)
		     UNION ALL
		     SELECT
		  	  vcct.RowID, vcct.wCompNo, vcct.wCustomerRid, vcct.wCurrCode, vcct.wCashChip, vcct.wTranType, vcct.wTotSetAmt_Cash, vcct.wAgentCodeIn, vcct.wCurDateTime, vcct.wType
		     FROM arch.vwCustomerChipTran AS vcct WITH (NOLOCK)
		)
		SELECT @sRunAmt_Cash = (
		SELECT SUM(CASE WHEN cteAllCustomerChipTran.wTranType = 'CS' THEN 1 ELSE - 1 END * cteAllCustomerChipTran.wCashChip)
		FROM cteAllCustomerChipTran
		WHERE cteAllCustomerChipTran.wType = 'TB'
			AND cteAllCustomerChipTran.wAgentCodeIn = ct.wAgentCodeIn
			AND cteAllCustomerChipTran.wCustomerRid = ct.wCustomerRid
			AND cteAllCustomerChipTran.wCurrCode = ct.wCurrCode
			AND cteAllCustomerChipTran.wCurDateTime < ct.wCurDateTime
		)
		FROM #sUpdateCustomer ac
		INNER JOIN #sUpdateSet us
			ON ac.wUpdateID = us.wUpdateID
		INNER JOIN cteAllCustomerChipTran ct
			ON us.RowID = ct.RowID
		WHERE ac.wRunAgentID = @sRunAgent + 1

		-- Case when first record
		SET @sRunAmt_Cash = ISNULL(@sRunAmt_Cash,0)

		UPDATE
			tmpCT
		SET
			@sRunAmt_Cash = 
			@sRunAmt_Cash + (CASE WHEN tmpCt.wTranType='CS' THEN 1 ELSE -1 END * tmpCt.wCashChip),
			tmpCt.wGrpTotAmt_Cash = @sRunAmt_Cash	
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
   		dbo.vwCustomerChipTran  ct
    INNER JOIN
   		#sUpdateSet tmpCt ON ct.RowID = tmpCt.RowID
    WHERE
   		ct.wTotSetAmt_Cash != tmpCt.wTotSetAmt_Cash
    OR
   		ct.wGrpTotAmt_Cash != tmpCt.wGrpTotAmt_Cash    
    
-- UPDATE DB    
    IF @pIsUpdate = 'Y' BEGIN
	    WITH cteAllCustomerChipTran AS (
		  SELECT wTotSetAmt_Cash, wGrpTotAmt_Cash, RowID FROM dbo.eCustomerChipTran AS ecct
		  UNION ALL
		  SELECT wTotSetAmt_Cash, wGrpTotAmt_Cash, RowID FROM arch.vwCustomerChipTran AS vcct
	    )
	    UPDATE
    		ct 
	    SET
    		ct.wTotSetAmt_Cash = tmpCt.wTotSetAmt_Cash,
        	ct.wGrpTotAmt_Cash = tmpCt.wGrpTotAmt_Cash
	    FROM
    		cteAllCustomerChipTran ct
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



GO
