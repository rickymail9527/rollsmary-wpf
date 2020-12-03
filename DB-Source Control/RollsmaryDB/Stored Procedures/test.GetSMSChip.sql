SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [test].[GetSMSChip]
(
	/*
		exec spq.spqGetSMSChip 9500020006
		exec spq.spqGetSMSChip 9500020003
		exec spq.spqGetSMSChip 4001815743
		exec spq.spqGetSMSChip 1003007475
		exec spq.spqGetSMSChip 1003007476
		exec spq.GetSMSChip 100000010347
1003007476
1003007475

	*/
	@pRowID AS			BIGINT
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
		@sSCMv3BPlayRefNo varchar(15) = '',
		@sAgentPortionStr NVARCHAR(300) = '',
		@sIsSecretPlay AS CHAR(1),
		@sCompNo AS int,
		@sMthInterestAmtStr AS NVARCHAR(500)
       
	;WITH cteAllChipTran AS (
		SELECT RowID,wCompNo,wAgentCodeIn,wAuthBy,wCustomerRid,wCurrCode,wCageCodeIn,wDate,wCurDateTime,
			wShift,wIsInternal,wIsTransfer,wOrgDate,wCounter,wTranType,wRefNo,wChipCode,wCashChip,wNNChip,
			wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash,
			wTotSetAmt_NN,wGrpTotAmt_Cash,wLocGrpTotAmt_Cash,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,
			wMonthlyRowID,wGuid,wUpdBy,wUpdDt,wInterestYearMth,wIsInterest,wFxRate,wToken, wIOURefNo  
		FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID,wCompNo,wAgentCodeIn,wAuthBy,wCustomerRid,wCurrCode,wCageCodeIn,wDate,wCurDateTime,
			wShift,wIsInternal,wIsTransfer,wOrgDate,wCounter,wTranType,wRefNo,wChipCode,wCashChip,wNNChip,
			wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash,
			wTotSetAmt_NN,wGrpTotAmt_Cash,wLocGrpTotAmt_Cash,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,
			wMonthlyRowID,wGuid,wUpdBy,wUpdDt,wInterestYearMth,wIsInterest,wFxRate,wToken, wIOURefNo  
		FROM arch.vwChipTran AS vct WITH (nolock)
	)
	SELECT * INTO #sAllChipTran
	FROM cteAllChipTran ct WITH (nolock)
	WHERE ct.RowID = @pRowID

	SELECT 
		TOP 1 @sAgentLine = ISNULL(a.wAgentCode_Old,'')
	FROM 	
    	#sAllChipTran ct
	INNER JOIN
		dbo.mAgentLevel al ON ct.wAgentCodeIn = al.wAgentCodeIn AND al.wAgentCodeIn = al.wLvlAgentCodeIn AND al.wExpireYearMth = ''
	INNER JOIN
		dbo.mAgentLevel alGrp ON al.wShareLevel = alGrp.wShareLevel AND alGrp.wAgentCodeIn = al.wAgentCodeIn AND alGrp.wIsShareGrp = 'Y'
	INNER JOIN
		dbo.mAgent a ON alGrp.wLvlAgentCodeIn = a.wAgentCodeIn AND a.wGroupNo != ''
	WHERE
		ct.RowID = @pRowID
    AND 
    	al.wExpireYearMth = ''
    AND
    	alGrp.wExpireYearMth = ''
	ORDER BY
		alGrp.wAgentLevel DESC
    /*
	DECLARE @sRtn TABLE(
		RowID					bigint,
		wCompNo					int,
		wCageCodeIn				varchar(14),
		wDate					date,
		wCurDateTime			datetime2(7),
		wShift					char(1),  	     
		wOrgDate				datetime2(7),
		wCounter				varchar(2),   	     
		wTranType				varchar(2),     	     
		wAgentCodeIn			varchar(14),    	     
		wDepositor				nvarchar(30),	     	     
		wRefNo					varchar(15),	     	     
		wChipCode				varchar(10),	     	     
		wCashChip				numeric(18,4),    
		wNNChip					numeric(18,4),    
		wCashChip_ToNew			numeric(18,4),    
		wNNChip_ToNew			numeric(18,4),    
		wStoreType				varchar(10),    	     
		wType					char(1), 
		wRemark					nvarchar(500),	     	     
		wStatus					char(1),	     	     
		wLastSettleDate			date,  
		wTtlCashChip			numeric(19,4),
		wTotSetAmt_Cash			numeric(18,4),
		wTotSetAmt_NN			numeric(18,4),
		wGrpTotAmt_Cash			numeric(18,4),
		wPeriodCodeIn			varchar(14),	     
		wPrtPage				int,  
		wPrtRow					int,  
		wLinkRefNo				varchar(15),     	     
		wGuid					varchar(30),     	     
		wUpdBy					bigint,
		wUpdDt					datetime2(7),
		wCageCName				nvarchar(30), 	     
		wCageEName				nvarchar(40), 	     
		wAgentCode				nvarchar(20), 	     
		wAgentCName				nvarchar(30), 	     
		wAgentEName				nvarchar(40), 	     
		wCashChipAmt			numeric(18,6),  
		wNNChipAmt				numeric(18,4),  
		wCashChipAmtGroup		numeric(18,4),  
		wNNChipAmtGroup			numeric(18,4),  
		wMthInterestAmt			numeric(18,4),  
		wUsrId					varchar(15),	     	     
		wUpdByCName				nvarchar(30),	     	     
		wAuthByUsrId			varchar(15),	     	     
		wAuthByCName			nvarchar(30),	     	     
		wAgentLine				nvarchar(100),	     	     
		wCurrCode				varchar(3),	     	     
		wStoreCashStr			nvarchar(500),	     	     
		wStoreCashChipHKD		numeric(18,6),   
		wBPlayRefNo				varchar(15),     	     
		wBPlayIsSecretPlay		char(1),  	     
		wBPlayAgentPortionStr	nvarchar(300),
		wMthInterestAmtStr	    NVARCHAR(500)	     
	)
	SELECT * FROM @sRtn sr RETURN
	--*/

	SELECT 
		@sCurrCode = ct.wCurrCode, @sAgentCodeIn = ct.wAgentCodeIn, @sCompNo = ct.wCompNo
	FROM 	
    	#sAllChipTran ct
	WHERE
		ct.RowID = @pRowID

	SELECT 
	@sBPlayRefNo = ebel.wBPlayRefNo
	FROM #sAllChipTran ect
	LEFT JOIN dbo.eBPlayExchangeLog ebel ON ebel.wGuidGen = ect.wGuid
	WHERE ect.RowID = @pRowID

	IF(ISNULL(@sBPlayRefNo,'') = '') BEGIN
		SELECT @sSCMv3BPlayRefNo = ebel.wBPlayRefNo
		FROM #sAllChipTran ect
		LEFT JOIN dbo.eSCMv3_BPlayExchangeLog ebel ON ebel.wGuidGen = ect.wGuid
		WHERE ect.RowID = @pRowID 
	END
	 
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
	FROM dbo.mCompany GROUP BY wCurrCodeAvailable

	
	;WITH cteStore AS(
		SELECT cur.item + ',' + CAST(ISNULL(SUM(mab.wStoreCashChip),0) AS NVARCHAR(30)) AS wAmt  , 
			CASE WHEN mab.wCurrCode = @sCurrCode THEN 0 ELSE 1 END AS wOrder 
		FROM (SELECT DISTINCT item FROM dbo.fnSplit(@results,',')) cur
		LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = @sAgentCodeIn
		LEFT JOIN dbo.mCompanyLineGrp mclg ON ma.wLineGrp = mclg.wLineGrp AND @sCompNo = mclg.wCompNo AND mclg.wExpireYearMth = '' AND mclg.wHaveCounter = 1 
		LEFT JOIN dbo.mAgentBal mab  WITH (NOLOCK)
		ON cur.item = mab.wCurrCode AND mab.wAgentCodeIn = @sAgentCodeIn AND isnull(mab.wLineGrp,'') = isnull(mclg.wLineGrp,'')
		GROUP BY cur.item,mab.wCurrCode
	)

	SELECT @sStoreCashStr = ISNULL((SELECT mab.wAmt + '||' FROM (
		SELECT * FROM cteStore 
		) mab 
	GROUP BY mab.wAmt,mab.wOrder ORDER BY mab.wOrder  FOR XML PATH('')), '')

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
			@sBPlayIsSecretPlay			AS CHAR(1),
			@sBPlayIsSecretPlayAgent  AS CHAR(1)
			
    IF (@sBPlayRefNo != '')
    BEGIN
	   ;WITH cteAllBPlayTran AS
	    (
		   SELECT RowID, wIsSecretPlay, wAgentCodeIn, wRefNo FROM dbo.eBPlayTran AS ebpt
		   UNION ALL
		   SELECT RowID, wIsSecretPlay, wAgentCodeIn, wRefNo FROM arch.vwBPlayTran AS vbpt
	    )
	   SELECT
		  @sBPlayRowID = ebt.RowID,
		  @sBPlayIsSecretPlay = ISNULL(ebt.wIsSecretPlay, 'N'),
		  @sBPlayIsSecretPlayAgent = CASE WHEN ebt.wAgentCodeIn = @sAgentCodeIn THEN ISNULL(ebt.wIsSecretPlay, 'N')ELSE 'N' END
	   FROM cteAllBPlayTran ebt
	   WHERE ebt.wRefNo = @sBPlayRefNo;

	   WITH cteAllBPlayTranDtl AS
	   (
		  SELECT RowID, wBPlayTranRID, wStatusPlace, wSeqNo FROM dbo.eBPlayTranDtl AS ebptd
		  UNION ALL
		  SELECT RowID, wBPlayTranRID, wStatusPlace, wSeqNo FROM arch.vwBPlayTranDtl AS vbptd
	   )
	   SELECT TOP 1
		  @sBPlayDtlRowID = ISNULL(ebtd.RowID, -1)
	   FROM cteAllBPlayTranDtl ebtd
	   WHERE ebtd.wBPlayTranRID = @sBPlayRowID
		    AND (   ebtd.wStatusPlace != '1'
				  AND ebtd.wStatusPlace != '9'
			   )
	   ORDER BY ebtd.wSeqNo DESC;
	   IF (@sBPlayDtlRowID != -1 AND @sBPlayIsSecretPlayAgent != 'Y')
	   BEGIN
		  INSERT INTO #sBPlayShareTelList EXEC spq.GetSMSBPlayShareTelLst @sBPlayDtlRowID;
		  SELECT @sAgentPortionStr = wAgentPortionStr FROM #sBPlayShareTelList WHERE wAgentCodeIn = @sAgentCodeIn;
	   END;

    END
	ELSE IF (@sSCMv3BPlayRefNo != '') BEGIN
		;WITH cteAllBPlayTran AS
	    (
		   SELECT RowID, wIsSecretPlay, wAgentCodeIn, wRefNo FROM dbo.eSCMv3_BPlayTran AS ebpt
		   --UNION ALL
		   --SELECT RowID, wIsSecretPlay, wAgentCodeIn, wRefNo FROM arch.vwBPlayTran AS vbpt
	    )
	   SELECT
		  @sBPlayRowID = ebt.RowID,
		  @sBPlayIsSecretPlay = ISNULL(ebt.wIsSecretPlay, 'N'),
		  @sBPlayIsSecretPlayAgent = CASE WHEN ebt.wAgentCodeIn = @sAgentCodeIn THEN ISNULL(ebt.wIsSecretPlay, 'N')ELSE 'N' END
	   FROM cteAllBPlayTran ebt
	   WHERE ebt.wRefNo = @sSCMv3BPlayRefNo;

	   WITH cteAllBPlayTranDtl AS
	   (
		  SELECT RowID, wBPlayTranRID, wStatusPlace, wSeqNo FROM dbo.eSCMv3_BPlayTranDtl AS ebptd
		  --UNION ALL
		  --SELECT RowID, wBPlayTranRID, wStatusPlace, wSeqNo FROM arch.vwBPlayTranDtl AS vbptd
	   )
	   SELECT TOP 1
		  @sBPlayDtlRowID = ISNULL(ebtd.RowID, -1)
	   FROM cteAllBPlayTranDtl ebtd
	   WHERE ebtd.wBPlayTranRID = @sBPlayRowID
		    AND (   ebtd.wStatusPlace != '1'
				  AND ebtd.wStatusPlace != '9'
			   )
	   ORDER BY ebtd.wSeqNo DESC;
	   IF (@sBPlayDtlRowID != -1 AND @sBPlayIsSecretPlayAgent != 'Y')
	   BEGIN
		  INSERT INTO #sBPlayShareTelList EXEC spq.GetSMSSCMv3BPlayShareTelLst @sBPlayDtlRowID;
		  SELECT @sAgentPortionStr = wAgentPortionStr FROM #sBPlayShareTelList WHERE wAgentCodeIn = @sAgentCodeIn;
	   END;
	END;


	SET @sMthInterestAmtStr = ISNULL((SELECT mab.wAmt + '||' FROM (
		SELECT mab.wCurrCode + ',' + CAST(SUM(mab.wMthInterestAmt) AS VARCHAR(30)) AS wAmt
		FROM dbo.mAgentBal mab  WITH (NOLOCK)
		
		WHERE mab.wAgentCodeIn = @sAgentCodeIn
		--AND mab.wCurrCode != @sCurrCode
		GROUP BY 
			mab.wCurrCode
		) mab GROUP BY mab.wAmt ORDER BY mab.wAmt FOR XML PATH('')), '')

	SELECT
    	TOP 1 
    	ct.RowID, ct.wCompNo, ct.wCageCodeIn, ct.wDate, ct.wCurDateTime, ct.wShift, ct.wOrgDate, ct.wCounter, ct.wTranType, ct.wAgentCodeIn, isnull(mc.wCustCName,'') as wDepositor, ct.wRefNo, ct.wChipCode, 
		ct.wCashChip, ct.wNNChip, ct.wCashChip_ToNew, ct.wNNChip_ToNew, ct.wStoreType, ct.wType, ct.wRemark, ct.wStatus, ct.wLastSettleDate, 
		ct.wCashChip -  ISNULL(ct.wCashChip_ToNew ,0) AS wTtlCashChip, 
		ct.wTotSetAmt_Cash, ct.wTotSetAmt_NN, ct.wGrpTotAmt_Cash, ct.wPeriodCodeIn, ct.wPrtPage, ct.wPrtRow, ct.wLinkRefNo, ct.wGuid, ct.wUpdBy, ct.wUpdDt, 
        mclg2.wLineGrpCompCName AS wCageCName,mclg2.wLineGrpCompEName AS wCageEName,
        a.wAgentCode, a.wCName AS wAgentCName, a.wEName AS wAgentEName,
        ctAmt.wCashChipAmt AS wCashChipAmt, CAST(0 AS NUMERIC(18, 4)) AS wNNChipAmt, 
        CAST(ctAmtGroup.wCashChipAmtGroup AS NUMERIC(18, 4)) AS wCashChipAmtGroup, CAST(0 AS NUMERIC(18, 4)) AS wNNChipAmtGroup,
        CAST(credit.wMthInterestAmt AS NUMERIC(18, 4)) as wMthInterestAmt,
        u.wUsrId, u.wCName AS wUpdByCName,
        uA.wUsrId AS wAuthByUsrId, uA.wCName AS wAuthByCName,
        @sAgentLine AS wAgentLine,ct.wCurrCode, @sStoreCashStr  AS wStoreCashStr,ctAmtGroupHKD.wStoreCashChipHKD AS wStoreCashChipHKD,
		IIF(ISNULL(@sBPlayRefNo,'') = '',ISNULL(@sSCMv3BPlayRefNo,''),@sBPlayRefNo) AS wBPlayRefNo,@sBPlayIsSecretPlay AS wBPlayIsSecretPlay,@sAgentPortionStr AS wBPlayAgentPortionStr,
		@sMthInterestAmtStr AS wMthInterestAmtStr
    FROM
    	#sAllChipTran ct
	LEFT JOIN 
		dbo.mCompany mc2 ON ct.wCompNo = mc2.wCompNo
    LEFT JOIN
    	dbo.mCage c ON c.wCageCodeIn = ct.wCageCodeIn
    LEFT JOIN
    	dbo.mAgent a on a.wAgentCodeIn = ct.wAgentCodeIn
    LEFT JOIN
    	dbo.mUsr u ON u.RowID = ct.wUpdBy
	LEFT JOIN 
		dbo.mCustomer mc on ct.wCustomerRid=mc.RowID
	LEFT JOIN 
		dbo.mCompanyLineGrp mclg ON a.wLineGrp = mclg.wLineGrp AND ct.wCompNo = mclg.wCompNo AND mclg.wExpireYearMth = '' AND mclg.wHaveCounter = 1
	LEFT JOIN 
		dbo.mCompanyLineGrp mclg2 ON mclg2.wLineGrp = ISNULL(mclg.wLineGrp,'') AND ct.wCompNo = mclg2.wCompNo AND mclg2.wExpireYearMth = '' AND mclg2.wHaveCounter = 1
    LEFT JOIN
    	(SELECT
        	wAgentCodeIn, wCompNo, wCurrCode, SUM(wStoreCashChip) AS wCashChipAmt, wLineGrp
        FROM
        	dbo.mAgentBal
        GROUP BY
        	wAgentCodeIn, wCompNo, wCurrCode, wLineGrp
        ) AS ctAmt ON ctAmt.wAgentCodeIn = ct.wAgentCodeIn AND ct.wCompNo = ctAmt.wCompNo AND ct.wCurrCode = ctAmt.wCurrCode AND ISNULL(ctAmt.wLineGrp,'') = ISNULL(mclg.wLineGrp,'')
    LEFT JOIN
    	(SELECT
        	mab.wAgentCodeIn,mab.wCurrCode, SUM(mab.wStoreCashChip) AS wCashChipAmtGroup, mab.wLineGrp
        FROM
        	dbo.mAgentBal mab
		INNER JOIN dbo.mCompany mc3 ON mab.wCompNo = mc3.wCompNo
        GROUP BY
        	mab.wAgentCodeIn,mab.wCurrCode, mab.wLineGrp
        ) AS ctAmtGroup ON ctAmtGroup.wAgentCodeIn = ct.wAgentCodeIn AND ct.wCurrCode = ctAmtGroup.wCurrCode AND ISNULL(ctAmtGroup.wLineGrp,'') = ISNULL(mclg.wLineGrp,'')
    LEFT JOIN
    	dbo.mUsr AS uA WITH (NOLOCK) ON uA.RowID = ct.wAuthBy
    LEFT JOIN
		-- eCreditTran credit ON ct.wAgentCodeIn = credit.wAgentCodeIn AND credit.wStatus = 'O'
		(Select mab.wAgentCodeIn, mab.wCurrCode, SUM(mab.wMthInterestAmt) AS wMthInterestAmt, mab.wLineGrp
		 From dbo.mAgentBal mab
		 INNER JOIN 
			dbo.mCompany mc3 ON mab.wCompNo = mc3.wCompNo
		 Group by mab.wAgentCodeIn,  mab.wCurrCode, mab.wLineGrp) 
		 as credit ON credit.wAgentCodeIn = ct.wAgentCodeIn	AND credit.wCurrCode = ct.wCurrCode AND ISNULL(credit.wLineGrp,'') = ISNULL(mclg.wLineGrp,'')
	LEFT JOIN 
		(SELECT 
        	ab.wAgentCodeIn, 
        	wStoreCashChipHKD = SUM(ab.wStoreCashChip * ISNULL(cp.wFxRate, 1)), ab.wLineGrp
		FROM 
        	dbo.mAgentBal ab WITH (NOLOCK)
        LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON ab.wCurrCode = cp.wCurr 
		
		GROUP BY 
        	ab.wAgentCodeIn, ab.wLineGrp) AS  ctAmtGroupHKD ON ctAmtGroupHKD.wAgentCodeIn = ct.wAgentCodeIn AND ISNULL(ctAmtGroupHKD.wLineGrp,'') = ISNULL(mclg.wLineGrp,'')
    WHERE
    	ct.RowID = @pRowID

	IF OBJECT_ID('tempdb..#sAllChipTran') IS NOT NULL
		DROP TABLE #sAllChipTran;
END
GO
