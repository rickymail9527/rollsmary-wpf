SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [dbo].[spqGetSMSCapital]
(
	@pCapitalTranID AS			BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;
    
	DECLARE
    	@sAgentLine AS		NVARCHAR(100) = '',
		@sAgentCodeIn varchar(14),
		@sMthInterestAmtStr AS NVARCHAR(500),
		@sCapitalAmtStr AS NVARCHAR(500),
		@sForeignCapitalAmtStr AS NVARCHAR(500),
		@sFreezeAmtStr AS NVARCHAR(500),
		@sHoldChipAmtStr AS NVARCHAR(500),
		@sOperateAmtStr AS NVARCHAR(500),
		@sCurrCode varchar(3),
		@sBPlayRefNo varchar(20) = '',
		@sAgentPortionStr NVARCHAR(300) = '',
		@sIsSecretPlay AS CHAR(1)
		;
        
	SELECT 
		TOP 1 @sAgentLine = ISNULL(a.wAgentCode_Old,'')
	FROM 	
    	eCapitalTran ct
	INNER JOIN
		mAgentLevel al ON ct.wAgentCodeIn = al.wAgentCodeIn AND al.wAgentCodeIn = al.wLvlAgentCodeIn AND al.wExpireYearMth = ''
	INNER JOIN
		mAgentLevel alGrp ON al.wShareLevel = alGrp.wShareLevel AND alGrp.wAgentCodeIn = al.wAgentCodeIn AND alGrp.wIsShareGrp = 'Y'
	INNER JOIN
		mAgent a ON alGrp.wLvlAgentCodeIn = a.wAgentCOdeIn AND a.wGroupNo != ''
	WHERE
		ct.rowid = @pCapitalTranID
	ORDER BY
		alGrp.wAgentLevel DESC
    

	SELECT 
		@sCurrCode = ct.wCurrCode, @sAgentCodeIn = ct.wAgentCodeIn,@sBPlayRefNo	= ISNULL(ct.wBPlayRefNo,'')
	FROM 	
    	eCapitalTran ct
	WHERE
		ct.rowid = @pCapitalTranID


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
			SELECT @sBPlayRowID = RowID,@sBPlayIsSecretPlay  = CASE WHEN ebt.wAgentCodeIn = @sAgentCodeIn THEN ISNULL(wIsSecretPlay,'N') ELSE 'N' END FROM dbo.eBPlayTran ebt WHERE ebt.wRefNo = @sBPlayRefNo
			SELECT TOP 1 @sBPlayDtlRowID = ISNULL(RowID,-1) FROM dbo.eBPlayTranDtl ebtd WHERE ebtd.wBPlayTranRID = @sBPlayRowID AND (ebtd.wStatusPlace != '1' AND ebtd.wStatusPlace != '9') ORDER BY ebtd.wSeqNo DESC
			IF (@sBPlayDtlRowID != -1 AND @sBPlayIsSecretPlay != 'Y') BEGIN 
				INSERT INTO #sBPlayShareTelList
				EXEC spqGetSMSBPlayShareTelLst @sBPlayDtlRowID;
				SELECT @sAgentPortionStr = wAgentPortionStr FROM #sBPlayShareTelList WHERE wAgentCodeIn = @sAgentCodeIn
			END 

		END 


	 SET @sMthInterestAmtStr = ISNULL((SELECT wAmt + '||' FROM (
			SELECT mab.wCurrCode + ',' + CAST(SUM(mab.wMthInterestAmt) AS VARCHAR(30)) AS wAmt
			FROM dbo.mAgentBal mab  WITH (NOLOCK)
			
			WHERE mab.wAgentCodeIn = @sAgentCodeIn
			AND mab.wCurrCode != @sCurrCode
			GROUP BY 
				mab.wCurrCode
			) mab GROUP BY wAmt ORDER BY wAmt FOR XML PATH('')), '')

	 SET @sCapitalAmtStr = ISNULL((SELECT wAmt + '||' FROM (
			SELECT mab.wCurrCode + ',' + CAST(SUM(mab.wCapitalAmt) AS VARCHAR(30)) AS wAmt
			FROM dbo.mAgentBal mab  WITH (NOLOCK)
			
			WHERE mab.wAgentCodeIn = @sAgentCodeIn
			AND mab.wCurrCode != @sCurrCode
			GROUP BY 
				mab.wCurrCode
			) mab GROUP BY wAmt ORDER BY wAmt FOR XML PATH('')), '')

	 SET @sForeignCapitalAmtStr = ISNULL((SELECT wAmt + '||' FROM (
			SELECT mab.wCurrCode + ',' + CAST(SUM(mab.wForeignCapitalAmt) AS VARCHAR(30)) AS wAmt
			FROM dbo.mAgentBal mab  WITH (NOLOCK)
			
			WHERE mab.wAgentCodeIn = @sAgentCodeIn
			AND mab.wCurrCode != @sCurrCode
			GROUP BY 
				mab.wCurrCode
			) mab GROUP BY wAmt ORDER BY wAmt FOR XML PATH('')), '')
	
	 SET @sFreezeAmtStr = ISNULL((SELECT wAmt + '||' FROM (
			SELECT mab.wCurrCode + ',' + CAST(SUM(mab.wFreezeAmt) AS VARCHAR(30)) AS wAmt
			FROM dbo.mAgentBal mab  WITH (NOLOCK)
			
			WHERE mab.wAgentCodeIn = @sAgentCodeIn
			AND mab.wCurrCode != @sCurrCode
			GROUP BY 
				mab.wCurrCode
			) mab GROUP BY wAmt ORDER BY wAmt FOR XML PATH('')), '')

	 SET @sHoldChipAmtStr = ISNULL((SELECT wAmt + '||' FROM (
			SELECT mab.wCurrCode + ',' + CAST(SUM(mab.wHoldChipAmt) AS VARCHAR(30)) AS wAmt
			FROM dbo.mAgentBal mab  WITH (NOLOCK)
			
			WHERE mab.wAgentCodeIn = @sAgentCodeIn
			AND mab.wCurrCode != @sCurrCode
			GROUP BY 
				mab.wCurrCode
			) mab GROUP BY wAmt ORDER BY wAmt FOR XML PATH('')), '')

	 SET @sOperateAmtStr = ISNULL((SELECT wAmt + '||' FROM (
			SELECT mab.wCurrCode + ',' + CAST(SUM(mab.wOperateAmt) AS VARCHAR(30)) AS wAmt
			FROM dbo.mAgentBal mab  WITH (NOLOCK)
			
			WHERE mab.wAgentCodeIn = @sAgentCodeIn
			AND mab.wCurrCode != @sCurrCode
			GROUP BY 
				mab.wCurrCode
			) mab GROUP BY wAmt ORDER BY wAmt FOR XML PATH('')), '')
	SELECT
    	TOP 1 
    	ct.RowID, ct.wCompNo, ct.wCageCodeIn, ct.wDate, ct.wCurDateTime, ct.wShift, ct.wOrgDate, ct.wTranType, ct.wAgentCodeIn,
		 isnull(mc.wCustCName,'') as wDepositor, ct.wRefNo, ct.wChipCode, ct.wAmount,  ct.wAmount_ToNew,ct.wTotSetAmt, ct.wType,
		  ct.wRemark, ct.wStatus, ct.wLastSettleDate,  ct.wPeriodCodeIn,
		   ct.wPrtPage, ct.wPrtRow, ct.wLinkRefNo, ct.wGuid, ct.wUpdBy, ct.wUpdDt, 
        c.wCName AS wCageCName,
        a.wAgentCode, a.wCName AS wAgentCName, a.wEName AS wAgentEName,
        --ctAmt.wCashChipAmt,  ctAmtGroup.wCashChipAmtGroup,
		ct.wCurrCode,
        CAST(ctAmt.wMthInterestAmt AS NUMERIC(18,4)) AS wMthInterestAmt, CAST(ctAmtGroup.wMthInterestAmtGroup AS NUMERIC(18,4)) AS wMthInterestAmtGroup,
		CAST(ctAmt.wCapitalAmt AS NUMERIC(18,4)) AS wCapitalAmt, CAST(ctAmtGroup.wCapitalAmtGroup AS NUMERIC(18,4)) AS wCapitalAmtGroup,
		CAST(ctAmt.wFreezeAmt AS NUMERIC(18,4)) AS wFreezeAmt, CAST(ctAmtGroup.wFreezeAmtGroup AS NUMERIC(18,4)) AS wFreezeAmtGroup,
		CAST(ctAmt.wYellowAmt AS NUMERIC(18,4)) AS wYellowAmt, CAST(ctAmtGroup.wYellowAmtGroup AS NUMERIC(18,4)) AS wYellowAmtGroup,
		ct.wGrpTotAmt,
        u.wUsrId, u.wCName AS wUpdByCName,
        uA.wUsrId AS wAuthByUsrId, uA.wCName AS wAuthByCName,
        @sAgentLine AS wAgentLine,
		@sMthInterestAmtStr AS wMthInterestAmtStr,
		@sCapitalAmtStr AS wCapitalAmtStr,
		@sForeignCapitalAmtStr AS wForeignCapitalAmtStr,
		@sFreezeAmtStr AS wFreezeAmtStr,
		@sHoldChipAmtStr AS wHoldChipAmtStr,
		@sOperateAmtStr AS wOperateAmtStr,
		ctAmtGroupHKD.wMthInterestAmtHKD AS wMthInterestAmtHKD,
		ctAmtGroupHKD.wCapitalAmtHKD AS wCapitalAmtHKD,
		ctAmtGroupHKD.wForeignCapitalAmtHKD AS wForeignCapitalAmtHKD,
		ctAmtGroupHKD.wFreezeAmtHKD AS wFreezeAmtHKD,
		ctAmtGroupHKD.wOperateAmtHKD AS wOperateAmtHKD,
		ctAmtGroupHKD.wHoldChipAmtHKD AS wHoldChipAmtHKD,
		@sBPlayRefNo AS wBPlayRefNo,@sBPlayIsSecretPlay AS wBPlayIsSecretPlay,@sAgentPortionStr AS wBPlayAgentPortionStr
    FROM
    	eCapitalTran ct
	LEFT JOIN 
		mCustomer mc on ct.wCustomerRid=mc.RowID
    LEFT JOIN
    	mCage c ON c.wCageCodeIn = ct.wCageCodeIn
    LEFT JOIN
    	mAgent a on a.wAgentCodeIn = ct.wAgentCodeIn
    LEFT JOIN
    	mUsr u ON u.RowID = ct.wUpdBy
	LEFT JOIN 
		mCompany mc2 ON ct.wCompNo = mc2.wCompNo
    LEFT JOIN
    	(SELECT
        	wAgentCodeIn, wCompNo, wCurrCode,SUM(wMthInterestAmt) AS wMthInterestAmt,SUM(wCapitalAmt) AS wCapitalAmt,SUM(wFreezeAmt) AS wFreezeAmt,SUM(wYellowAmt) AS wYellowAmt
        FROM
        	mAgentBal
        GROUP BY
        	wAgentCodeIn, wCompNo, wCurrCode
        ) AS ctAmt ON ctAmt.wAGentCodeIn = ct.wAgentCodeIn AND ct.wCompNo = ctAmt.wCompNo AND ct.wCurrCode = ctAmt.wCurrCode
    LEFT JOIN
    	(SELECT
        	wAgentCodeIn,mab.wCurrCode,mc2.wLocationGrp,
			SUM(wMthInterestAmt) AS wMthInterestAmtGroup,SUM(wCapitalAmt) AS wCapitalAmtGroup,SUM(wFreezeAmt) AS wFreezeAmtGroup,SUM(wYellowAmt) AS wYellowAmtGroup
        FROM
        	mAgentBal mab
		INNER JOIN 
			mCompany mc2  ON mab.wCompNo = mc2.wCompNo
        GROUP BY
        	wAgentCodeIn, mab.wCurrCode,mc2.wLocationGrp
        ) AS ctAmtGroup ON ctAmtGroup.wAgentCodeIn = ct.wAgentCodeIn And CtAmtGroup.wCurrCode = ct.wCurrCode AND ctAmtGroup.wLocationGrp = mc2.wLocationGrp
    LEFT JOIN
    	mUsr AS uA WITH (NOLOCK) ON uA.RowID = ct.wAuthBy
   LEFT JOIN 
		(SELECT 
        	wAgentCodeIn, 
        	wMthInterestAmtHKD = SUM(ab.wMthInterestAmt * ISNULL(cp.wFxRate, 1)),
			wCapitalAmtHKD = SUM(ab.wCapitalAmt * ISNULL(cp.wFxRate, 1)),
			wForeignCapitalAmtHKD = SUM(ab.wForeignCapitalAmt * ISNULL(cp.wFxRate, 1)),
			wFreezeAmtHKD = SUM(ab.wFreezeAmt * ISNULL(cp.wFxRate, 1)),
			wOperateAmtHKD = SUM(ab.wOperateAmt * ISNULL(cp.wFxRate, 1)),
			wHoldChipAmtHKD = SUM(ab.wHoldChipAmt * ISNULL(cp.wFxRate, 1))
		FROM 
        	mAgentBal ab WITH (NOLOCK)
        LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON ab.wCurrCode = cp.wCurr 
		
		GROUP BY 
        	wAgentCodeIn) AS  ctAmtGroupHKD ON ctAmtGroupHKD.wAgentCodeIn = ct.wAgentCodeIn
    WHERE
    	ct.RowID = @pCapitalTranID
END





GO
