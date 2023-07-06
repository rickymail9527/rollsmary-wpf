SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzRecalCapitalTranBBalance]
(
	/*
		Select * from mAgent Where wType ='AGENT' And wStatus='A' And wAgentCode_Old='AA1'
		exec util.spzUpdateCapitalTranBBalance '02/01/2013', '12/30/2013', '', '1000010180', 0 , 'H', 'N'
		exec util.spzUpdateCapitalTranBBalance '02/01/2012', '12/30/2014', '', '1000010180', 0 , 'H', 'N'		
	*/
	@pFDatetime	AS		DATETIME,
    @pTDatetime AS		DATETIME,
	@pLineGrp nvarchar(10),
	@pAgentCodeIn varchar(14) = '',
    @pCompNo AS			INT,
	@pType AS char(1) ='H',
    @pIsUpdate			VARCHAR(1) = 'N'
)
AS
BEGIN
	SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFDatetime)
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchCapitalTran VARCHAR(1);

		SET @sTable = 'eCapitalTran';
		SET @sDateTime = @pFDatetime;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchCapitalTran OUTPUT;	--varchar(1)

    ----------------------------------------------------------------------------------------
	-- Skip all trigger
	declare @sContext_info varbinary(128)
	set @sContext_info = cast('skipTableLog' as varbinary(128))
	set Context_info @sContext_info
	----------------------------------------------------------------------------------------
	-- Use Recal mAgentBal Util, don't update magentbal at this sp
	/*
	-- UPDATE mAgentBal to keep mAgentBal & eChipTran consistence
		IF (@pType ='H') BEGIN
			;WITH cteCalAgentBal AS (
				SELECT
					wAgentCodeIn, wCompNo, wCurrCode,
					SUM(CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END * ROUND(wAmount,4)) AS wAmount
				FROM
					eCapitalTran ect WITH (NOLOCK)
				WHERE 
					wType=@pType
					And (@pAgentCodeIn = '' Or wAgentCodeIn=@pAgentCodeIn)
				GROUP BY
					wAgentCodeIn, wCompNo, wCurrCode
			)
			----
			UPDATE
				ab
			SET
				ab.wHoldChipAmt = cab.wAmount
			FROM
				mAgentBal ab 
			INNER JOIN
				cteCalAgentBal cab ON ab.wAgentCodeIn = cab.wAgentCodeIn AND ab.wCompNo = cab.wCompNo And ab.wCurrCode = cab.wCurrCode
			WHERE 
				ab.wHoldChipAmt != cab.wAmount
				And (@pAgentCodeIn = '' Or ab.wAgentCodeIn=@pAgentCodeIn)
		END
	*/

	----------------------------------------------------------------------------------------
	;WITH cteAllCapitalTran AS (
	   SELECT
		  ect.RowID, ect.wCompNo, ect.wAgentCodeIn, ect.wCurrCode, ect.wAmount, ect.wTranType, ect.wTotSetAmt, ect.wGrpTotAmt, ect.wCurDateTime, ect.wType
	   FROM dbo.eCapitalTran AS ect WITH (NOLOCK)
	   UNION ALL
	   SELECT
		  vct.RowID, vct.wCompNo, vct.wAgentCodeIn, vct.wCurrCode, vct.wAmount, vct.wTranType, vct.wTotSetAmt, vct.wGrpTotAmt, vct.wCurDateTime, vct.wType
	   FROM arch.vwCapitalTran AS vct WITH (NOLOCK) WHERE @sUseArchCapitalTran = 'Y'
	)
	SELECT
    	IDENTITY(INT) AS wUpdateID
		, ct.RowID
		, ct.wCompNo
		, ct.wAgentCodeIn
		, ct.wCurrCode
		, ct.wAmount
		, ct.wTranType
		, ct.wTotSetAmt
		, ct.wGrpTotAmt
    INTO
    	#sUpdateSet
    FROM
		cteAllCapitalTran ct 
	INNER JOIN
		dbo.mAgent a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn
	WHERE
		ct.wType = @pType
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
	CREATE CLUSTERED INDEX index_name
	ON #sUpdateSet (wUpdateID)
	
	----------------------------------------------------
	DECLARE 
	@sRunAgent int = 0
	, @sRunAmt_Cash NUMERIC(18,4) = 0

	 --Update wTotSetAmt_Cash
	--SELECT 
	--IDENTITY(INT) AS wRunAgentID
	--,wAgentCodeIn
	--,wCompNo
	--,wCurrCode
	--,MIN(wUpdateID) as wUpdateID
	--INTO #sUpdateAgentComp
	--FROM  #sUpdateSet 
	--GROUP BY wAgentCodeIn,wCompNo,wCurrCode

	------------------------------------------------------
	--WHILE (@sRunAgent < (SELECT COUNT(*) FROM #sUpdateAgentComp))
	--BEGIN

	--	SET @sRunAmt_Cash = 0

	--	-- Get Last wTotSetAmt_Cash
	--	SELECT @sRunAmt_Cash = (
	--	SELECT SUM(CASE WHEN wTranType = 'CS' THEN 1 ELSE - 1 END * wAmount)
	--	FROM eCapitalTran WITH (NOLOCK)
	--	WHERE wType = @pType
	--		AND wAgentCodeIn = ct.wAgentCodeIn
	--		AND wCompNo = ct.wCompNo
	--		AND wCurrCode = ct.wCurrCode
	--		AND wCurDateTime < ct.wCurDateTime
	--	)
	--	FROM #sUpdateAgentComp ac
	--	INNER JOIN #sUpdateSet us
	--		ON ac.wUpdateID = us.wUpdateID
	--	INNER JOIN eCapitalTran ct
	--		ON us.RowID = ct.RowID
	--	WHERE AC.wRunAgentID = @sRunAgent + 1
		
	--	-- Case when first record
	--	Set @sRunAmt_Cash = isnull(@sRunAmt_Cash,0)
		
	--	UPDATE
	--		tmpCT
	--	SET
	--		wTotSetAmt = @sRunAmt_Cash 
	--		,@sRunAmt_Cash = @sRunAmt_Cash + (CASE WHEN wTranType='CS' THEN 1 ELSE -1 END * wAmount)
	--	FROM
 --   		#sUpdateSet tmpCT 
	--	INNER JOIN (SELECT * FROM #sUpdateAgentComp WHERE wRunAgentID = @sRunAgent + 1) ac ON
	--	tmpCt.wAgentCodeIn = ac.wAgentCodeIn 
	--	and tmpCt.wCompNo = ac.wCompNo
	--	and tmpCT.wCurrCode = ac.wCurrCode

	--	SET @sRunAgent = @sRunAgent + 1
	--END

	-- Update wGrpTotAmt_Cash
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

		-- Get Last wTotSetAmt_Cash
		;WITH cteAllCapitalTran AS (
	        SELECT
	     	  ect.RowID, ect.wCompNo, ect.wAgentCodeIn, ect.wCurrCode, ect.wAmount, ect.wTranType, ect.wTotSetAmt, ect.wGrpTotAmt, ect.wCurDateTime, ect.wType
	        FROM dbo.eCapitalTran AS ect WITH (NOLOCK)
	        UNION ALL
	        SELECT
	     	  vct.RowID, vct.wCompNo, vct.wAgentCodeIn, vct.wCurrCode, vct.wAmount, vct.wTranType, vct.wTotSetAmt, vct.wGrpTotAmt, vct.wCurDateTime, vct.wType
	        FROM arch.vwCapitalTran AS vct WITH (NOLOCK)
	     )
		SELECT @sRunAmt_Cash = (
		SELECT SUM(CASE WHEN ect.wTranType = 'CS' THEN 1 ELSE - 1 END * ect.wAmount)
		FROM cteAllCapitalTran ect
		WHERE ect.wType = @pType
			AND ect.wAgentCodeIn = ct.wAgentCodeIn
			AND ect.wCurrCode = ct.wCurrCode
			AND ect.wCurDateTime < ct.wCurDateTime
		)
		FROM #sUpdateAgent ac
		INNER JOIN #sUpdateSet us
			ON ac.wUpdateID = us.wUpdateID
		INNER JOIN cteAllCapitalTran ct
			ON us.RowID = ct.RowID
		WHERE ac.wRunAgentID = @sRunAgent + 1

		-- Case when first record
		SET @sRunAmt_Cash = ISNULL(@sRunAmt_Cash,0)

		UPDATE
			tmpCT
		SET
			@sRunAmt_Cash = 
			@sRunAmt_Cash + (CASE WHEN tmpCt.wTranType='CS' THEN 1 ELSE -1 END * tmpCt.wAmount),
			tmpCt.wGrpTotAmt = @sRunAmt_Cash	
		FROM
    		#sUpdateSet  tmpCt
			INNER JOIN (SELECT * FROM #sUpdateAgent WHERE wRunAgentID = @sRunAgent + 1) ac 
			ON tmpCt.wAgentCodeIn = ac.wAgentCodeIn 
			AND tmpCt.wCurrCode = ac.wCurrCode


		SET @sRunAgent = @sRunAgent + 1
	END

-- Preview gonna updated data
	SELECT
    	ct.RowID, ct.wAgentCodeIn, ct.wAgentCode, ct.wCurDateTime, ct.wCurrCode, ct.wAmount, ct.wTotSetAmt, ct.wGrpTotAmt,
        wNewTotSetAmt = tmpCt.wTotSetAmt, wNewGrpTotAmt = tmpCt.wGrpTotAmt
	FROM
   		dbo.vwCapitalTran ct
    INNER JOIN
   		#sUpdateSet tmpCt ON ct.RowID = tmpCt.RowID
    WHERE
   		ct.wTotSetAmt != tmpCt.wTotSetAmt
    OR
   		ct.wGrpTotAmt != tmpCt.wGrpTotAmt
	ORDER BY ct.wAgentCodeIn, ct.wCurrCode, ct.wCurDateTime
    
-- UPDATE DB    
    IF @pIsUpdate = 'Y' BEGIN
	    WITH cteAllCapitalTran AS (
		  SELECT wGrpTotAmt, wGrpTotAmtHKD, wFxRate, RowID FROM dbo.eCapitalTran AS ect
		  UNION ALL
		  SELECT wGrpTotAmt, wGrpTotAmtHKD, wFxRate, RowID FROM arch.vwCapitalTran AS vct
	    )
	    UPDATE
    		ct 
	    SET
    	--	wTotSetAmt = tmpCt.wTotSetAmt,
			--ct.wTotSetAmtHKD = tmpCt.wTotSetAmt * ct.wFxRate,
        	ct.wGrpTotAmt = tmpCt.wGrpTotAmt,
			ct.wGrpTotAmtHKD = tmpCt.wGrpTotAmt * ct.wFxRate
	    FROM
    		cteAllCapitalTran ct
	    INNER JOIN
    		#sUpdateSet tmpCt ON ct.RowID = tmpCt.RowID
	    WHERE
    --		ct.wTotSetAmt != tmpCt.wTotSetAmt
	 --   OR
    		ct.wGrpTotAmt != tmpCt.wGrpTotAmt
    END


	IF OBJECT_ID('tempdb..#sUpdateSet') IS NOT NULL
		DROP TABLE #sUpdateSet

	IF OBJECT_ID('tempdb..#sUpdateAgentComp') IS NOT NULL
		DROP TABLE #sUpdateAgentComp

	IF OBJECT_ID('tempdb..#sUpdateAgent') IS NOT NULL
		DROP TABLE #sUpdateAgent

END





GO
