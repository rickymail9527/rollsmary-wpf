SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [dbo].[spqGetSMSChip]
(
	/*
		exec dbo.spqGetSMSChip 9500020006
		exec dbo.spqGetSMSChip 9500020003
		exec dbo.spqGetSMSChip 4001815743
		exec dbo.spqGetSMSChip 1003007475
		exec dbo.spqGetSMSChip 1003007476
		exec dbo.spqGetSMSChip 1003007477
1003007476
1003007475

	*/
	@pChipTranID AS			BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;
    
	DECLARE
    	@sAgentLine AS		NVARCHAR(100) = '',
		@sAgentCodeIn varchar(14),
		@sStoreCashStr AS NVARCHAR(500),
		@sCurrCode varchar(3),
		@sBPlayRefNo varchar(15) = '',
		@sAgentPortionStr NVARCHAR(300) = '',
		@sIsSecretPlay AS CHAR(1),
		@sCompNo AS int
        
	SELECT 
		TOP 1 @sAgentLine = ISNULL(a.wAgentCode_Old,'')
	FROM 	
    	eChipTran ct
	INNER JOIN
		mAgentLevel al ON ct.wAgentCodeIn = al.wAgentCodeIn AND al.wAgentCodeIn = al.wLvlAgentCodeIn AND al.wExpireYearMth = ''
	INNER JOIN
		mAgentLevel alGrp ON al.wShareLevel = alGrp.wShareLevel AND alGrp.wAgentCodeIn = al.wAgentCodeIn AND alGrp.wIsShareGrp = 'Y'
	INNER JOIN
		mAgent a ON alGrp.wLvlAgentCodeIn = a.wAgentCOdeIn AND a.wGroupNo != ''
	WHERE
		ct.rowid = @pChipTranID
    AND 
    	al.wExpireYearMth = ''
    AND
    	alGrp.wExpireYearMth = ''
	ORDER BY
		alGrp.wAgentLevel DESC
    

	SELECT 
		@sCurrCode = ct.wCurrCode, @sAgentCodeIn = ct.wAgentCodeIn,@sBPlayRefNo	= CASE WHEN ct.wType = 'B' THEN ISNULL(ct.wRefNo,'') ELSE '' END, @sCompNo = ct.wCompNo
	FROM 	
    	eChipTran ct
	WHERE
		ct.rowid = @pChipTranID

	 --SET @sStoreCashStr = ISNULL((SELECT wAmt + '||' FROM (
		--	SELECT mab.wCurrCode + ',' + CAST(SUM(mab.wStoreCashChip) AS NVARCHAR(30)) AS wAmt
		--	FROM dbo.mAgentBal mab  WITH (NOLOCK)
			
		--	WHERE mab.wAgentCodeIn = @sAgentCodeIn
		--	AND mab.wCurrCode != @sCurrCode
		--	GROUP BY 
		--		mab.wCurrCode
		--	) mab GROUP BY wAmt ORDER BY wAmt FOR XML PATH('')), '')

		
		DECLARE @results varchar(500)
		SELECT @results = coalesce(@results + ',', '') +  wCurrCodeAvailable
		FROM mCompany GROUP BY wCurrCodeAvailable

	
	;WITH cteStore AS(
		SELECT cur.item + ',' + CAST(ISNULL(SUM(mab.wStoreCashChip),0) AS NVARCHAR(30)) AS wAmt  , 
			CASE WHEN wCurrCode = @sCurrCode THEN 0 ELSE 1 END AS wOrder 
		FROM (SELECT DISTINCT item FROM dbo.fnSplit(@results,',')) cur
		LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = @sAgentCodeIn
		LEFT JOIN dbo.mCompanyLineGrp mclg ON ma.wLineGrp = mclg.wLineGrp AND @sCompNo = mclg.wCompNo AND mclg.wExpireYearMth = '' AND mclg.wHaveCounter = 1 
		LEFT JOIN dbo.mAgentBal mab  WITH (NOLOCK)
		ON cur.item = mab.wCurrCode AND mab.wAgentCodeIn = @sAgentCodeIn AND isnull(mab.wLineGrp,'') = isnull(mclg.wLineGrp,'')
		GROUP BY cur.item,wCurrCode
	)

		SELECT @sStoreCashStr = ISNULL((SELECT wAmt + '||' FROM (
			SELECT * FROM cteStore 
			) mab 
		GROUP BY wAmt,mab.wOrder ORDER BY mab.wOrder  FOR XML PATH('')), '')



	CREATE Table #sBPlayShareTelList (
	   rowID bigint,
	   wBPlayTranRID bigint,
	   wAgentCName nvarchar(50),
	   wType varchar(5),  -- A-Agent, U-Upper Agent, S is Share (佔成)
	   wAgentCodeIn varchar(14),
	   wShareCName nvarchar(50),
	   wTelSMS nvarchar(1000),
	   wIsSMSShowAllRatio varchar(1),
	   wIsSMSShowAgent varchar(1),
	   wIsManagement varchar(1),
	   wAgentPortionStr nvarchar(100),
	   wBPlayAgent nvarchar(100),
	   wCustomerCName nvarchar(30)
	);

	DECLARE @sBPlayRowID			AS BIGINT,
			@sBPlayDtlRowID			AS BIGINT,
			@sBPlayIsSecretPlay			AS CHAR(1)
			
	IF (@sBPlayRefNo != '') BEGIN
			SELECT @sBPlayRowID = RowID,@sBPlayIsSecretPlay = CASE WHEN ebt.wAgentCodeIn = @sAgentCodeIn THEN ISNULL(wIsSecretPlay,'N') ELSE 'N' END FROM dbo.eBPlayTran ebt WHERE ebt.wRefNo = @sBPlayRefNo
			SELECT TOP 1 @sBPlayDtlRowID = ISNULL(RowID,-1) FROM dbo.eBPlayTranDtl ebtd WHERE ebtd.wBPlayTranRID = @sBPlayRowID AND (ebtd.wStatusPlace != '1' AND ebtd.wStatusPlace != '9') ORDER BY ebtd.wSeqNo DESC
			IF (@sBPlayDtlRowID != -1 AND @sBPlayIsSecretPlay != 'Y' ) BEGIN 
				INSERT INTO #sBPlayShareTelList
				EXEC spqGetSMSBPlayShareTelLst @sBPlayDtlRowID;
				SELECT @sAgentPortionStr = wAgentPortionStr FROM #sBPlayShareTelList WHERE wAgentCodeIn = @sAgentCodeIn
			END 

		END 

	SELECT
    	TOP 1 
    	ct.RowID, ct.wCompNo, ct.wCageCodeIn, ct.wDate, ct.wCurDateTime, ct.wShift, ct.wOrgDate, ct.wCounter, ct.wTranType, ct.wAgentCodeIn, isnull(mc.wCustCName,'') as wDepositor, ct.wRefNo, ct.wChipCode, 
	ct.wCashChip, ct.wNNChip, ct.wCashChip_ToNew, ct.wNNChip_ToNew, ct.wStoreType, ct.wType, ct.wRemark, ct.wStatus, ct.wLastSettleDate, 
	ct.wTotSetAmt_Cash, ct.wTotSetAmt_NN, ct.wGrpTotAmt_Cash, ct.wPeriodCodeIn, ct.wPrtPage, ct.wPrtRow, ct.wLinkRefNo, ct.wGuid, ct.wUpdBy, ct.wUpdDt, 
        c.wCName AS wCageCName,
        a.wAgentCode, a.wCName AS wAgentCName, a.wEName AS wAgentEName,
        ctAmt.wCashChipAmt AS wCashChipAmt, CAST(0 AS NUMERIC(18, 4)) AS wNNChipAmt, 
        CAST(ctAmtGroup.wCashChipAmtGroup AS NUMERIC(18, 4)) AS wCashChipAmtGroup, CAST(0 AS NUMERIC(18, 4)) AS wNNChipAmtGroup,
        CAST(credit.wMthInterestAmt AS NUMERIC(18, 4)) as wMthInterestAmt,
        u.wUsrId, u.wCName AS wUpdByCName,
        uA.wUsrId AS wAuthByUsrId, uA.wCName AS wAuthByCName,
        @sAgentLine AS wAgentLine,ct.wCurrCode, @sStoreCashStr  AS wStoreCashStr,ctAmtGroupHKD.wStoreCashChipHKD AS wStoreCashChipHKD,@sBPlayRefNo AS wBPlayRefNo,@sBPlayIsSecretPlay AS wBPlayIsSecretPlay,@sAgentPortionStr AS wBPlayAgentPortionStr
    FROM
    	eChipTran ct
	LEFT JOIN 
		mCompany mc2 ON ct.wCompNo = mc2.wCompNo
    LEFT JOIN
    	mCage c ON c.wCageCodeIn = ct.wCageCodeIn
    LEFT JOIN
    	mAgent a on a.wAgentCodeIn = ct.wAgentCodeIn
    LEFT JOIN
    	mUsr u ON u.RowID = ct.wUpdBy
	LEFT JOIN 
		mCustomer mc on ct.wCustomerRid=mc.RowID
	LEFT JOIN 
		mCompanyLineGrp mclg ON a.wLineGrp = mclg.wLineGrp AND ct.wCompNo = mclg.wCompNo AND mclg.wExpireYearMth = '' AND mclg.wHaveCounter = 1
    LEFT JOIN
    	(SELECT
        	wAgentCodeIn, wCompNo, wCurrCode, SUM(wStoreCashChip) AS wCashChipAmt, wLineGrp
        FROM
        	mAgentBal
        GROUP BY
        	wAgentCodeIn, wCompNo, wCurrCode, wLineGrp
        ) AS ctAmt ON ctAmt.wAGentCodeIn = ct.wAgentCodeIn AND ct.wCompNo = ctAmt.wCompNo AND ct.wCurrCode = ctAmt.wCurrCode AND ISNULL(ctAmt.wLineGrp,'') = ISNULL(mclg.wLineGrp,'')
    LEFT JOIN
    	(SELECT
        	wAgentCodeIn,mab.wCurrCode, SUM(wStoreCashChip) AS wCashChipAmtGroup, wLineGrp
        FROM
        	mAgentBal mab
		INNER JOIN mCompany mc3 ON mab.wCompNo = mc3.wCompNo
        GROUP BY
        	wAgentCodeIn,mab.wCurrCode, wLineGrp
        ) AS ctAmtGroup ON ctAmtGroup.wAgentCodeIn = ct.wAgentCodeIn AND ct.wCurrCode = ctAmtGroup.wCurrCode AND ISNULL(ctAmtGroup.wLineGrp,'') = ISNULL(mclg.wLineGrp,'')
    LEFT JOIN
    	mUsr AS uA WITH (NOLOCK) ON uA.RowID = ct.wAuthBy
    LEFT JOIN
		-- eCreditTran credit ON ct.wAgentCodeIn = credit.wAgentCodeIn AND credit.wStatus = 'O'
		(Select wAgentCodeIn, mab.wCurrCode, SUM(wMthInterestAmt) AS wMthInterestAmt, wLineGrp
		 From mAgentBal mab
		 INNER JOIN 
			mCompany mc3 ON mab.wCompNo = mc3.wCompNo
		 Group by wAgentCodeIn,  mab.wCurrCode, wLineGrp) 
		 as credit ON credit.wAgentCodeIn = ct.wAgentCodeIn	AND credit.wCurrCode = ct.wCurrCode AND ISNULL(credit.wLineGrp,'') = ISNULL(mclg.wLineGrp,'')
	LEFT JOIN 
		(SELECT 
        	wAgentCodeIn, 
        	wStoreCashChipHKD = SUM(wStoreCashChip * ISNULL(cp.wFxRate, 1)), wLineGrp
		FROM 
        	mAgentBal ab WITH (NOLOCK)
        LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON ab.wCurrCode = cp.wCurr 
		
		GROUP BY 
        	wAgentCodeIn, wLineGrp) AS  ctAmtGroupHKD ON ctAmtGroupHKD.wAgentCodeIn = ct.wAgentCodeIn AND ISNULL(ctAmtGroupHKD.wLineGrp,'') = ISNULL(mclg.wLineGrp,'')
    WHERE
    	ct.RowID = @pChipTranID
END
GO
