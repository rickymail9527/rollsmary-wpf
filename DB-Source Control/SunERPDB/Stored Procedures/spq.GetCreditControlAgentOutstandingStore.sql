SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlAgentOutstandingStore]
/*
	Description:
	************
	CreditControl v4 list 暫存/未取 數 POPUP

	Remarks: 
	********
	reference SP: 
	RollsMary.[spq].[GetAgentSummaryCredit_UpLvl_Dtl_V3]
	
	Example Execution:
	******************
	exec [spq].[GetCreditControlAgentOutstandingStore] '1000010053'

	*/

	@pAgentCodeIn VARCHAR(14)
    
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		wAgentCodeIn VARCHAR(14),
		wAgentCode NVARCHAR(40),
		wAgentCode_Display NVARCHAR(60),
		wAgentCName NVARCHAR(60),
		wSite NVARCHAR(15),
		wCompCName NVARCHAR(60),
		wCageCName NVARCHAR(60),
		wRefNo VARCHAR(15),
		wRefRID BIGINT,
		wMType VARCHAR(5),
		wRollSource VARCHAR(15),
		wCurDateTime DATETIME2(7),
		wCheckOutDateTime DATETIME2(7),
		wBorrower NVARCHAR(60),
		wRemark NVARCHAR(3000),
		wSysRemark NVARCHAR(3000),
		wCreditDay INT,
		wDaysPassed INT,
		wDaysLeft INT,
		wUpdBy NVARCHAR(60),
		wIOUType VARCHAR(5),
		wAmount NUMERIC(18,4),
		wAmountOrg NUMERIC(18,4),
		wOutstanding NUMERIC(18,4),
		wOutstandingOrg NUMERIC(18,4),

		wRealCustName NVARCHAR(60),
		wCurrCode VARCHAR(3)
	)

	
	--SELECT * FROM @sResult
	--RETURN

	*/


	
	DECLARE 
	@sAgentCodeIn VARCHAR(14) = @pAgentCodeIn



	--Get Currency Rate------------------------------------------------------
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3)
		,wCName NVARCHAR(30)
		,wEName VARCHAR(30)
		,wFxRate DECIMAL(18,6)
		,wFxRateDivide DECIMAL(18,6)
		,wFxRate_Mth DECIMAL(18,6)
		,wFxRateDivide_Mth DECIMAL(18,6)
		,wToCurrCode VARCHAR(3)
		,wCurrCodeAvailable CHAR(1)
	)

	INSERT INTO #tmpCurrRate
	exec RollsMary.spq.GetCurrList 'HKD', '', '', ''


	--Get AgentIOU with Convert to HKD
	CREATE TABLE #tmpAgentIOU(
		wAgentCodeIn VARCHAR(14)
		,wCompNo INT
		,wCageCodeIn VARCHAR(14)
		,wRefNo	VARCHAR(15)
		,wRefRID BIGINT
		,wCreditDay INT
		,wMType VARCHAR(5)
		,wRollSource VARCHAR(15)

		,wAmount NUMERIC(18,4)
		,wAmountOrg NUMERIC(18,4)
		,wOutstanding NUMERIC(18,4)
		,wOutstandingOrg NUMERIC(18,4)
		,wOutStanding_Store NUMERIC(18,4)
		,wOutStanding_StoreOrg NUMERIC(18,4)
		
		,wCurrCode VARCHAR(3)
	)
	CREATE INDEX tmpAgentIOU_idx ON #tmpAgentIOU (wAgentCodeIn ASC, wMType ASC, wRollSource ASC)


	CREATE TABLE #sSpecialIOUTran(
		wAgentCodeIn			VARCHAR(14),
		wRefNo					VARCHAR(50),
		wCurDateTime			DATETIME2(7),	
		wCheckOutDateTime		DATETIME2(7),
		wCurrCode				VARCHAR(3),
		wFxRate					NUMERIC(12,6),
		wAmount					NUMERIC(18,4),
		wMType					VARCHAR(50),
		wTranType				VARCHAR(50),
		wRefRID					BIGINT,
		wCreditDay				INT,
		wCompNo					INT,
		wCageCodeIn				VARCHAR(14),
		wRollSource				VARCHAR(15),
		wRateType				CHAR(1),
		wIsSettle				CHAR(1),
		wSourceCurrCode			VARCHAR(3),
		wSourceFxRate			NUMERIC(12,6)
	)


	INSERT INTO #sSpecialIOUTran
	(
	    wAgentCodeIn,
	    wRefNo,
	    wCurDateTime,
	    wCheckOutDateTime,
	    wCurrCode,
	    wFxRate,
	    wAmount,
	    wMType,
	    wTranType,
	    wRefRID,
	    wCreditDay,
	    wCompNo,
	    wCageCodeIn,
	    wRollSource,
	    wRateType,
	    wIsSettle,
	    wSourceCurrCode,
	    wSourceFxRate
	)
	SELECT
    iou.wAgentCodeIn,
	iou.wRefNo,
	iou.wCurDateTime,
	iou.wCheckOutDateTime,
	iou.wCurrCode,
	iou.wFxRate,
	iou.wAmount,
	iou.wType AS wMType,
	iou.wTranType,
	iou.RowID AS wRefRID,
	iou.wCreditDay,
	iou.wCompNo,
	iou.wCageCodeIn,
	CASE WHEN ISNULL(iou.wRollSource,'') = '' THEN 
		CASE 
		WHEN iou.wTranType = 'SO' THEN 'CAPITAL'
		WHEN iou.wTranType = 'IO' THEN 'IOU'
		WHEN iou.wTranType = 'CIO' THEN 'CIO'
		WHEN iou.wTranType = 'PO' THEN 'POKER'
		END
		WHEN iou.wRollSource IN ('CAPITAL','CAPITAL_M','CREDIT','HOLD_COMM','HOLD_STORE','MTHINT','MTHINT_M') THEN 'CAPITAL' 
		ELSE iou.wRollSource END AS wRollSource,
		iou.wRateType,
	CASE WHEN iou.wCheckOutDateTime IS NULL THEN 'N' ELSE 'Y' END AS wIsSettle,
	iou.wSourceCurrCode,
	iou.wSourceFxRate
	FROM RollsMary.dbo.eSpecialIOUTran iou
	WHERE 
	iou.wStatus = 'O'
	AND iou.wTranType IN ('CWO','TSO')	
	AND iou.wAgentCodeIn = @sAgentCodeIn



	INSERT INTO #tmpAgentIOU
	(
	    wAgentCodeIn,
	    wCompNo,
	    wCageCodeIn,
	    wRefNo,
	    wRefRID,
	    wCreditDay,
	    wMType,
	    wRollSource,
	    wAmount,
	    wAmountOrg,
	    wOutstanding,
	    wOutstandingOrg,
	    wOutStanding_Store,
	    wOutStanding_StoreOrg,
	    wCurrCode
	)
	SELECT
	iou.wAgentCodeIn,
	iou.wCompNo,
	iou.wCageCodeIn,
	iou.wRefNo,
	iou.wRefRID,
	iou.wCreditDay,
	iou.wMType,
	iou.wRollSource,
	SUM(iou.wAmount * CASE WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE (iou.wSourceFxRate * (1 / currSrc.wFxRate)) END) AS wAmount,
	SUM(iou.wAmount) AS wAmountOrg,
	SUM(iou.wAmount * CASE WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE (iou.wSourceFxRate * (1 / currSrc.wFxRate)) END) AS wOutstanding,
	SUM(iou.wAmount) AS wOutstandingOrg,
	-- wOutstanding_Store
	SUM(iou.wAmount 
	* CASE WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE (iou.wSourceFxRate * (1 / currSrc.wFxRate)) END
	* CASE WHEN iou.wIsSettle = 'Y' THEN 1 ELSE 0 END
	* CASE WHEN iou.wTranType in ('CWO','TSO') THEN 1 ELSE 0 END) AS wOutstanding_Store,
	-- wOutstanding_StoreOrg
	SUM(iou.wAmount
	* CASE WHEN iou.wIsSettle = 'Y' THEN 1 ELSE 0 END
	* CASE WHEN iou.wTranType in ('CWO','TSO') THEN 1 ELSE 0 END) AS wOutstanding_StoreOrg,
	MAX(iou.wCurrCode) AS wCurrCode

	FROM #sSpecialIOUTran iou
	LEFT JOIN #tmpCurrRate curr
		ON curr.wToCurrCode = iou.wCurrCode
	LEFT JOIN #tmpCurrRate currSrc
		ON currSrc.wToCurrCode = iou.wSourceCurrCode
	GROUP BY
	iou.wAgentCodeIn,
	iou.wCompNo,
	iou.wCageCodeIn,
	iou.wRefNo,
	iou.wRefRID,
	iou.wCreditDay,
	iou.wMType,
	iou.wRollSource



	--- Show result
	
	SELECT
    agiou.wAgentCodeIn,
	ag.wAgentCode,
	ag.wAgentCode_Display,
	ag.wCName AS wAgentCName, 
	ml.wTitle AS wSite,
	mc.wCName AS wCompCName,
	mca.wCName AS wCageCName,
	agiou.wRefNo,
	agiou.wRefRID,
	agiou.wMType,
	agiou.wRollSource,
	spiou.wCurDateTime AS wCurDateTime,
	ISNULL( spiou.wCheckOutDateTime,  spiou.wCurDateTime) AS wCheckOutDateTime,
	spiouCust.wCustCName AS wBorrower,
	spiou.wRemark AS wRemark,
	spiou.wSysRemark AS wSysRemark,
	agiou.wCreditDay,
	DATEDIFF(DAY, ISNULL( spiou.wCheckOutDateTime, dbo.fnUTC8Now()), dbo.fnUTC8Now()) + 1 AS wDaysPassed,
	( agiou.wCreditDay - ( DATEDIFF(DAY, ISNULL( spiou.wCheckOutDateTime, dbo.fnUTC8Now()), dbo.fnUTC8Now()) + 1 ) ) AS wDaysLeft,
	spiouUsr.wCName AS wUpdBy,
	CASE WHEN agiou.wMType = 'F' THEN 'FIOU'
			WHEN agiou.wMType = 'Y' THEN 'YIOU'
			ELSE agiou.wMType
	END AS wIOUType,
	agiou.wAmount,
	agiou.wAmountOrg,
	agiou.wOutStanding_Store AS wOutstanding,
	agiou.wOutStanding_StoreOrg AS wOutstandingOrg,
	agiou.wCurrCode
	FROM #tmpAgentIOU agiou
	INNER JOIN RollsMary.dbo.mAgent ag
		ON agiou.wAgentCodeIn = ag.wAgentCodeIn
	INNER JOIN RollsMary.dbo.mCompany mc
		ON agiou.wCompNo = mc.wCompNo
	INNER JOIN RollsMary.dbo.mCage mca
		ON agiou.wCageCodeIn = mca.wCageCodeIn
	INNER JOIN RollsMary.dbo.eSpecialIOUTran spiou
		ON agiou.wRefNo = spiou.wRefNo
		   AND agiou.wRefRID = spiou.RowID
	LEFT JOIN RollsMary.dbo.mCustomer spiouCust
		ON spiouCust.RowID = spiou.wCustomerRid
	LEFT JOIN RollsMary.dbo.mUsr spiouUsr
		ON spiouUsr.RowID = spiou.wUpdBy
	LEFT JOIN RollsMary.dbo.mLookUp ml
		ON spiou.wSite = ml.wCode
		   AND ml.wType IN ('IOUSITE','F_GAMESITE')
	LEFT JOIN RollsMary.dbo.eIOUNewCreditDayUpdateHistory eicduh
		ON agiou.wRefNo = eicduh.wIOURefNo
	WHERE 
	agiou.wOutStanding_Store <> 0
    ORDER BY
	spiou.wCurDateTime DESC;


	
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate

	IF object_id('tempdb..#tmpAgentIOU') IS NOT NULL
		DROP TABLE #tmpAgentIOU

	IF object_id('tempdb..#sSpecialIOUTran') IS NOT NULL
		DROP TABLE #sSpecialIOUTran

	

END
GO
