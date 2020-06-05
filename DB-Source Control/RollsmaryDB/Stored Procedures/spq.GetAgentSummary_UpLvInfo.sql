SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Script Template
-- =============================================
CREATE PROCEDURE [spq].[GetAgentSummary_UpLvInfo] (
	/*
	  Update copy from rollex 2015-05-29 11:36
		exec spqGetAgentSummary_UpLvInfo '', '1000013733', 'Y'	-- AAV051
		exec spqGetAgentSummary_UpLvInfo '', '1000010016', 'Y'	-- A
		exec spqGetAgentSummary_UpLvInfo '', '1000010039', 'Y'	-- Z
		exec spqGetAgentSummary_UpLvInfo '', '1000010180', 'Y'	-- AA1

		exec spqGetAgentSummary_UpLvInfo '', '1000048634', 'Y'	-- AA0910
		exec spq.GetAgentSummary_UpLvInfo '', '1000048634', 'Y'
	*/
    @pCageCodeIn AS	VARCHAR(14),
    @pAgentCodeIn AS varchar(14),
    @pShow2ndShareIOU as varchar(1)
)
AS
BEGIN
	SET NOCOUNT ON
    SET TRANSACTION ISOLATION LEVEL read uncommitted

    CREATE TABLE #sAgentUpLv
    (
    	wUpAgentCodeIn  		varchar(14) NOT NULL DEFAULT '',
    	wGroupType  			VARCHAR(2) NOT NULL DEFAULT '',
        wAgentLevel				INT NOT NULL DEFAULT 0,
        wAgentCodeIn			varchar(14) NOT NULL DEFAULT '',
        wCapitalAmt				NUMERIC(18,4) DEFAULT 0,
        wUpAgentShareLevel		INT DEFAULT 0,
        wShareLevel				INT DEFAULT 0,
        wGroupHasCapital		BIT DEFAULT 0
        PRIMARY KEY (wUpAgentCodeIn, wGroupType, wAgentCodeIn)
    );
	
	DECLARE @sRtn TABLE(
	wAgentCode						nvarchar(40),
	wGroupNo						nvarchar(30),
	wAgentNo						nvarchar(40),
	wAgentCName						nvarchar(60),
	wAgentEName						nvarchar(80),
	wIsShareGrp						char(1),
	wSmsSingleRoom					char(1),
	wAgentCodeIn					varchar(14),
	wGroupType						varchar(2),
	wAgentLevel						int,
	wAgentCode_Display				nvarchar(60),
	wWrittenLang					varchar(50),
	wIOUAmount						NUMERIC(18, 4),
	wIOUSettledAmount				NUMERIC(18, 4),
	wOutStandAmt					NUMERIC(18, 4),
	wSIOUAmountYellow				NUMERIC(18, 4),
	wSIOUSettledAmountYellow		NUMERIC(18, 4),
	wSIOUOutstandingAmtYellow		NUMERIC(18, 4),
	wSIOUAmountYellowHold			NUMERIC(18, 4),
	wSIOUSettledAmountYellowHold	NUMERIC(18, 4),
	wSIOUOutstandingAmtYellowHold	NUMERIC(18, 4),
	wSIOUAmountForeign				NUMERIC(18, 4),
	wSIOUSettledAmountForeign		NUMERIC(18, 4),
	wSIOUOutstandingAmtForeign		NUMERIC(18, 4),
	wFreezeAmount					NUMERIC(18, 6),
	wSIOUAmountCash					NUMERIC(18, 4),
	wSIOUSettledAmountCash			NUMERIC(18, 4),
	wSIOUOutstandingAmtCash			NUMERIC(18, 4),
	wCreditAmtGroup					NUMERIC(18, 4),
	wCreditCapitalAmtGroup			NUMERIC(18, 4),
	wCapitalAmtGroup				NUMERIC(18, 4),
	wMthInterestAmtGroup			NUMERIC(18, 4),
	wMasterCasinoCreditAmtGroup		NUMERIC(18, 4),
	wCashLoanAmtGroup				NUMERIC(18, 4),
	wCreditAmtYellow				NUMERIC(18, 4),
	wCreditAmtForeign				NUMERIC(18, 4),
	wURemark						varchar(20)
	)
	--SELECT * FROM @sRtn sr RETURN

	-- SHR_MODE ----------------------------------------------------------------
	Declare @sYearMth varchar(6)
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'	    
	Select @sYearMth=max(wYear+wMonth) from mSettlePeriod s
		inner Join (Select Max(wDate) as wDate from eCompShift Where wComplete=0) f
		on f.wDate Between s.wStartDate And s.wEndDate
	--	


	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN	 
		SET @sSHRInterfaceOn = 'Y';
	END
    ----------------------------------------------------------------------------
	
	-- AgentLevel Set
	----------------------------------------------------------------------------------------------------
	-- 各層全線AgentLevel, 下面再按各層做Grouping
	INSERT INTO #sAgentUpLv (wUpAgentCodeIn, wGroupType, wAgentLevel, wAgentCodeIn, wGroupHasCapital, wUpAgentShareLevel, wShareLevel)
		SELECT 
    		a.wLvlAgentCodeIn, 'UP', MAX(a.wAgentLevel), b.wAgentCodeIn, b.wGroupHasCapital, MAX(b.wShareLevel), MAX(ax.wShareLevel)
		FROM 
    		mAgentLevel a
		INNER JOIN
    		mAgentLevel b ON a.wLvlAgentCodeIn = b.wLvlAgentCodeIn
        LEFT JOIN
        	mAgent ax ON b.wAgentCodeIn = ax.wAgentCodeIn
		WHERE 
    		a.wAgentCodeIn = @pAgentCodeIn
        AND
        	a.wType = 'AGENT' And a.wExpireYearMth =''
        AND 
			(@sSHRInterfaceOn = 'N' Or (@sSHRInterfaceOn='Y' And a.wAgentLevel> 1))
		AND
        	b.wType = 'AGENT' And b.wExpireYearMth =''
        GROUP BY
        	a.wLvlAgentCodeIn, b.wAgentCodeIn, b.wGroupHasCapital
		ORDER BY
    		MAX(a.wAgentLevel)

	-- ADD Level 1 Agent Downline seperate if SHR Interface
	IF (@sSHRInterfaceOn ='Y') BEGIN
		Declare @sAgentCodeIn_Level1 varchar(14)    
		Select @sAgentCodeIn_Level1 = wLvlAgentCodeIn From mAgentLevel v Where wAgentCodeIn=@pAgentCodeIn And wAgentLevel=1	
		INSERT INTO #sAgentUpLv (wUpAgentCodeIn, wGroupType, wAgentLevel, wAgentCodeIn, wGroupHasCapital, wUpAgentShareLevel, wShareLevel)		
		SELECT v.wLvlAgentCodeIn, 'UP', v.wLevel, v.wAgentCodeIn, wGroupHasCapital, null as wShareLevel, ax.wShareLevel
			FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N', '', @sAgentCodeIn_Level1, 0, 'Y') v
			LEFT JOIN mAgent ax ON ax.wAgentCodeIn = v.wAgentCodeIn
			Where ax.wType='AGENT'
	END
	----------------------------------------------------------------------------------------------------
	-- 自己單一 (主要係SMS, 自己個人既M 大數)
    INSERT INTO #sAgentUpLv (wUpAgentCodeIn, wGroupType, wAgentLevel, wAgentCodeIn, wGroupHasCapital, wCapitalAmt, wUpAgentShareLevel, wShareLevel) 
		SELECT 
        	wUpAgentCodeIn, '', wAgentLevel, wAgentCodeIn, wCapitalAmt, wGroupHasCapital, wUpAgentShareLevel, wShareLevel
		FROM 
        	#sAgentUpLv 
        WHERE 
        	wUpAgentCodeIn=@pAgentCodeIn 
        AND
        	wAgentCodeIn=@pAgentCodeIn;
	----------------------------------------------------------------------------------------------------
    -- 存卡單一, 主要用作顯示月息
	;WITH cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wCapitalAmt, wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wCapitalAmt, wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
	)
    INSERT INTO #sAgentUpLv(wUpAgentCodeIn, wGroupType, wAgentLevel, wAgentCodeIn, wGroupHasCapital, wUpAgentShareLevel, wShareLevel) 
    	SELECT
        	TOP 1
        	@pAgentCodeIn, '', 1, @pAgentCodeIn, CASE WHEN ct.wCapitalAmt > 0 THEN 1 ELSE 0 END, 1, 1
        FROM
        	mAgent a
        LEFT JOIN
        	cteAllCreditTran ct ON a.wAgentCOdeIn = ct.wAgentCOdeIn AND ct.wStatus='O'
        WHERE
        	a.wAgentCodeIn = @pAgentCodeIn
        AND
        	a.wType = 'STORE' 
    ---------------------------------------------------------------------------------------------------
--SELECT * from @sAgentUpLv ORDER BY wShareLevel;			
	;WITH cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wCurrCode, wCreditAmt, wCreditCapitalAmt, wCapitalAmt, wMasterCasinoCreditAmt, wForeignCapitalAmt,
		wCashLoanAmt, wCreditAmtYellow, wCreditAmtForeign, wURemark, wStatus
		FROM dbo.eCreditTran AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wCurrCode, wCreditAmt, wCreditCapitalAmt, wCapitalAmt, wMasterCasinoCreditAmt, wForeignCapitalAmt,
		-- wCashLoanAmt, wCreditAmtYellow, wCreditAmtForeign, wURemark, wStatus 
		-- FROM arch.vwCreditTran AS vct WITH (nolock)
	), cteCreditTran AS (
			SELECT
			c.wAgentCodeIn,
			SUM(isnull(wCreditAmt, 0) * isnull(cp.wFxRate, 1)) AS wCreditAmtGroup,
			SUM(CASE WHEN wCurrCode = 'HKD' THEN wCreditCapitalAmt ELSE 0 END) AS wCreditCapitalAmtGroup,
			SUM(CASE WHEN wCurrCode = 'HKD' THEN wCapitalAmt ELSE 0 END) + SUM(CASE WHEN wCurrCode <> 'HKD' THEN wForeignCapitalAmt * cp.wFxRate ELSE 0 END) AS wCapitalAmtGroup,
			SUM(CASE WHEN wCurrCode = 'HKD' THEN wMasterCasinoCreditAmt ELSE 0 END) AS wMasterCasinoCreditAmtGroup,
			SUM(CASE WHEN wCurrCode = 'HKD' THEN wCashLoanAmt ELSE 0 END) AS wCashLoanAmtGroup,
			SUM(CASE WHEN wCurrCode = 'HKD' THEN wCreditAmtYellow ELSE 0 END) AS wCreditAmtYellow,
			SUM(CASE WHEN wCurrCode = 'HKD' THEN wCreditAmtForeign ELSE 0 END) AS wCreditAmtForeign,
			MAX(wURemark) AS wURemark
		FROM 
        	cteAllCreditTran c
		LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON c.wCurrCode = cp.wCurr 
		WHERE 
			c.wAgentCodeIn In (Select wUpAgentCodeIn From #sAgentUpLv GROUP BY wUpAgentCodeIn)
		AND
			c.wStatus = 'O'
		GROUP BY 
			c.wAgentCodeIn
    ), cteAgentBal AS (
		SELECT 
        	wAgentCodeIn, 
            SUM(wStoreCashChip * ISNULL(cp.wFxRate,1))  AS wStoreCashChip, SUM(wMthInterestAmt * ISNULL(cp.wFxRate,1)) AS wMthInterestAmt,
			SUM(wCapitalAmt * ISNULL(cp.wFxRate,1)) AS wCapitalAmt, SUM(wYellowAmt * ISNULL(cp.wFxRate,1)) AS wYellowAmt
		FROM
        	mAgentBal ma
		 LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON ma.wCurrCode = cp.wCurr 

        GROUP BY 
        	wAgentCodeIn
    ),cteAllCapitalTran AS (
			SELECT RowID, wAgentCodeIn, wTranType, wAmountHKD, wType, wStatus FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wTranType, wAmountHKD, wType, wStatus FROM arch.vwCapitalTran AS vct WITH (nolock)
	), cteCapitalTran AS (
		SELECT 
        	wAgentCodeIn, 
            SUM(CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END * wAmountHKD) AS wMthInterestAmt
		FROM
        	cteAllCapitalTran 
        WHERE
        	wType = 'M' AND wStatus='O'
        GROUP BY 
        	wAgentCodeIn
    ), cteAllIOUTran AS (
		  SELECT RowID, wIOUType, wCheckOutDateTime, wTranType, wAmountHKD, wTotSetAmtHKD, wStatus, wAgentCodeIn FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wIOUType, wCheckOutDateTime, wTranType, wAmountHKD, wTotSetAmtHKD, wStatus, wAgentCodeIn FROM arch.vwIOUTran AS vit
	), cteAllSpecialIOUTran AS (
		SELECT RowID, wType, wCheckOutDateTime, wTranType, wAmountHKD, wTotSetAmtHKD, wStatus, wAgentCodeIn FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wType, wCheckOutDateTime, wTranType, wAmountHKD, wTotSetAmtHKD, wStatus, wAgentCodeIn FROM arch.vwSpecialIOUTran AS vsit
	), cteIOU AS (
		SELECT 
			v.wUpAgentCodeIn AS wAgentCodeIn, v.wGroupType, v.wAgentLevel,
            SUM(CASE WHEN wIOUType != 'CH' AND (
            		@pShow2ndShareIOU = 'Y' OR -- 包2線股東
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
                ) THEN ioux.wAmountHKD ELSE 0 END) AS wIOUAmount,
            SUM(CASE WHEN wIOUType != 'CH' AND (
            		@pShow2ndShareIOU = 'Y' OR
                	v.wUpAgentShareLevel IS NULL OR
                	v.wUpAgentShareLevel=v.wShareLevel OR 
                	(v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO')
                ) THEN ioux.wTotSetAmtHKD ELSE 0 END) AS wIOUSettledAmount,
            wIOUAmountCash =
	            SUM(CASE WHEN wIOUType = 'CH' AND (v.wAgentLevel <=2 Or (v.wAgentLevel > 2 AND v.wAgentCodeIn = v.wUpAgentCodeIn))
    	             THEN ioux.wAmountHKD ELSE 0 END),
			wIOUSettledAmountCash =
        	    SUM(CASE WHEN wIOUType = 'CH' AND (v.wAgentLevel <=2 Or (v.wAgentLevel > 2 AND v.wAgentCodeIn = v.wUpAgentCodeIn))
            	     THEN (ioux.wTotSetAmtHKD) ELSE 0 END)
		FROM
			#sAgentUpLv v 
        LEFT JOIN
        	cteAllIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
		GROUP BY
			v.wUpAgentCodeIn, v.wGroupType, v.wAgentLevel
	), cteFreezeM AS (
		SELECT 
			v.wUpAgentCodeIn AS wAgentCodeIn, v.wGroupType, v.wAgentLevel,
            SUM((CASE WHEN cx.wTranType = 'CS' THEN 1 ELSE -1 END) * cx.wAmountHKD) AS wFreezeAmount
		FROM
			#sAgentUpLv v 
        LEFT JOIN
        	eCapitalTran cx ON cx.wAgentCodeIn = v.wAgentCodeIn
		Where wType ='F'
		GROUP BY
			v.wUpAgentCodeIn, v.wGroupType, v.wAgentLevel
	), cteSIOU AS (
		SELECT 
			v.wUpAgentCodeIn AS wAgentCodeIn, v.wGroupType, v.wAgentLevel,
            SUM(CASE WHEN wType = 'Y' AND siou.wCheckOutDateTime IS NOT NULL AND (
            		@pShow2ndShareIOU = 'Y' OR
                	v.wUpAgentShareLevel IS NULL OR
                	v.wUpAgentShareLevel=v.wShareLevel OR 
                    (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType Not In ('SO','TSO','CWO'))
                ) THEN siou.wAmountHKD ELSE 0 END) AS wIOUAmountYellow,
            SUM(CASE WHEN wType = 'Y' AND siou.wCheckOutDateTime IS NOT NULL AND (
            		@pShow2ndShareIOU = 'Y' OR
                	v.wUpAgentShareLevel IS NULL OR
                	v.wUpAgentShareLevel=v.wShareLevel OR 
                	(v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType Not In ('SO','TSO','CWO'))
                ) THEN (siou.wTotSetAmtHKD) ELSE 0 END) AS wIOUSettledAmountYellow,
            SUM(CASE WHEN wType = 'Y' AND siou.wCheckOutDateTime IS NULL AND (
            		@pShow2ndShareIOU = 'Y' OR
                	v.wUpAgentShareLevel IS NULL OR
                	v.wUpAgentShareLevel=v.wShareLevel OR 
                    (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType Not In ('SO','TSO','CWO'))
                ) THEN siou.wAmountHKD ELSE 0 END) AS wIOUAmountYellowHold,
            SUM(CASE WHEN wType = 'Y' AND siou.wCheckOutDateTime IS NULL AND (
            		@pShow2ndShareIOU = 'Y' OR
                	v.wUpAgentShareLevel IS NULL OR
                	v.wUpAgentShareLevel=v.wShareLevel OR 
                	(v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType Not In ('SO','TSO','CWO'))
                ) THEN (siou.wTotSetAmtHKD) ELSE 0 END) AS wIOUSettledAmountYellowHold,
            SUM(CASE WHEN wType = 'F' AND siou.wCheckOutDateTime IS NOT NULL AND (
            		@pShow2ndShareIOU = 'Y' OR
                	v.wUpAgentShareLevel IS NULL OR
                	v.wUpAgentShareLevel=v.wShareLevel OR 
                    (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType Not In ('SO','TSO','CWO'))
                ) THEN siou.wAmountHKD ELSE 0 END) AS wIOUAmountForeign,
            SUM(CASE WHEN wType = 'F' AND siou.wCheckOutDateTime IS NOT NULL AND (
            		@pShow2ndShareIOU = 'Y' OR
                	v.wUpAgentShareLevel IS NULL OR
                	v.wUpAgentShareLevel=v.wShareLevel OR 
                	(v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType Not In ('SO','TSO','CWO'))
                ) THEN (siou.wTotSetAmtHKD) ELSE 0 END) AS wIOUSettledAmountForeign
		FROM
			#sAgentUpLv v 
        LEFT JOIN
        	cteAllSpecialIOUTran siou ON siou.wStatus='O' AND siou.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(wTranType, 1) = 'O'
		GROUP BY
			v.wUpAgentCodeIn, v.wGroupType, v.wAgentLevel
	)
    
	SELECT
    	a.wAgentCode, a.wGroupNo, a.wAgentNo, a.wCName AS wAgentCName,  a.wEName AS wAgentEName,a.wIsShareGrp, a.wSmsSingleRoom,
		iou.wAgentCodeIn, iou.wGroupType, iou.wAgentLevel, a.wAgentCode_Display,
		a.wWrittenLang,
		--(CASE WHEN @sSHRMode='Y' And iou.wAgentLevel=1 THEN ISNULL(iou.wIOUAmount, 0)+ISNULL(siou.wIOUAmountYellow, 0)+ISNULL(siou.wIOUAmountForeign, 0) ELSE
		--	ISNULL(iou.wIOUAmount, 0) END) AS wIOUAmount,
		--(CASE WHEN @sSHRMode='Y' And iou.wAgentLevel=1 THEN ISNULL(iou.wIOUSettledAmount, 0)+ISNULL(siou.wIOUSettledAmountYellow, 0)+ISNULL(siou.wIOUSettledAmountForeign, 0) ELSE
		--	ISNULL(iou.wIOUSettledAmount, 0) END) AS wIOUSettledAmount,
		--(CASE WHEN @sSHRMode='Y' And iou.wAgentLevel=1 THEN (ISNULL(iou.wIOUAmount, 0)-ISNULL(iou.wIOUSettledAmount, 0)) +
		--		(ISNULL(siou.wIOUAmountYellow, 0) - ISNULL(siou.wIOUSettledAmountYellow, 0)) +
		--		(ISNULL(siou.wIOUAmountForeign, 0) - ISNULL(siou.wIOUSettledAmountForeign, 0)) ELSE
		--	(ISNULL(iou.wIOUAmount, 0)-ISNULL(iou.wIOUSettledAmount, 0)) END) as wOutStandAmt,

		--
		(CASE WHEN @sSHRInterfaceOn='Y' And iou.wAgentLevel =1 THEN 
			ISNULL(iou.wIOUAmount, 0)+ISNULL(iou.wIOUAmountCash, 0)+ISNULL(siou.wIOUAmountYellow, 0)+ISNULL(siou.wIOUAmountForeign, 0) ELSE
			ISNULL(iou.wIOUAmount, 0)+ISNULL(iou.wIOUAmountCash, 0) END) AS wIOUAmount, 
        (CASE WHEN @sSHRInterfaceOn='Y' And iou.wAgentLevel =1 THEN 
			ISNULL(iou.wIOUSettledAmount, 0)+ISNULL(iou.wIOUSettledAmountCash, 0)+ISNULL(siou.wIOUSettledAmountYellow, 0)+ISNULL(siou.wIOUSettledAmountForeign, 0) ELSE
			ISNULL(iou.wIOUSettledAmount, 0)+ISNULL(iou.wIOUSettledAmountCash, 0) END) AS wIOUSettledAmount, 
		(CASE WHEN @sSHRInterfaceOn='Y' And iou.wAgentLevel =1 THEN 
			(ISNULL(iou.wIOUAmount, 0)-ISNULL(iou.wIOUSettledAmount, 0))+
			(ISNULL(iou.wIOUAmountCash, 0)-ISNULL(iou.wIOUSettledAmountCash, 0))+
			(ISNULL(siou.wIOUAmountYellow, 0) - ISNULL(siou.wIOUSettledAmountYellow, 0))+
			(ISNULL(siou.wIOUAmountForeign, 0) - ISNULL(siou.wIOUSettledAmountForeign, 0)) 
			ELSE
			(ISNULL(iou.wIOUAmount, 0)-ISNULL(iou.wIOUSettledAmount, 0)) END) as wOutStandAmt,
--            + (ISNULL(iou.wIOUAmountCash, 0)-ISNULL(iou.wIOUSettledAmountCash, 0)) END) as wOutStandAmt,
        -- Yellow
		(CASE WHEN @sSHRInterfaceOn='Y' And siou.wAgentLevel =1 THEN 0 ELSE
			ISNULL(siou.wIOUAmountYellow, 0) END) AS wSIOUAmountYellow, 
        (CASE WHEN @sSHRInterfaceOn='Y' And siou.wAgentLevel =1 THEN 0 ELSE
			ISNULL(siou.wIOUSettledAmountYellow, 0) END) AS wSIOUSettledAmountYellow, 
		(CASE WHEN @sSHRInterfaceOn='Y' And siou.wAgentLevel =1 THEN 0 ELSE
			ISNULL(siou.wIOUAmountYellow, 0) - ISNULL(siou.wIOUSettledAmountYellow, 0) END) as wSIOUOutstandingAmtYellow,
		(CASE WHEN @sSHRInterfaceOn='Y' And siou.wAgentLevel =1 THEN 0 ELSE
			ISNULL(siou.wIOUAmountYellowHold, 0) END) AS wSIOUAmountYellowHold, 
        (CASE WHEN @sSHRInterfaceOn='Y' And siou.wAgentLevel =1 THEN 0 ELSE
			ISNULL(siou.wIOUSettledAmountYellowHold, 0) END) AS wSIOUSettledAmountYellowHold, 
		(CASE WHEN @sSHRInterfaceOn='Y' And siou.wAgentLevel =1 THEN 0 ELSE
			ISNULL(siou.wIOUAmountYellowHold, 0) - ISNULL(siou.wIOUSettledAmountYellowHold, 0) END) as wSIOUOutstandingAmtYellowHold,   
		-- Foreign
        (CASE WHEN @sSHRInterfaceOn='Y' And iou.wAgentLevel =1 THEN 0 ELSE
			ISNULL(siou.wIOUAmountForeign, 0) END) AS wSIOUAmountForeign, 
        (CASE WHEN @sSHRInterfaceOn='Y' And iou.wAgentLevel =1 THEN 0 ELSE
			ISNULL(siou.wIOUSettledAmountForeign, 0) END) AS wSIOUSettledAmountForeign, 
        (CASE WHEN @sSHRInterfaceOn='Y' And iou.wAgentLevel =1 THEN 0 ELSE
			ISNULL(siou.wIOUAmountForeign, 0) - ISNULL(siou.wIOUSettledAmountForeign, 0) END) as wSIOUOutstandingAmtForeign,
		-- 凍M
		(CASE WHEN @sSHRInterfaceOn='Y' And iou.wAgentLevel =1 THEN 0 ELSE
			ISNULL(fm.wFreezeAmount, 0) END) AS wFreezeAmount,
		-- Cash Loan
		CAST(CASE WHEN @sSHRInterfaceOn='Y' And iou.wAgentLevel =1 THEN 0 ELSE
			ISNULL(iou.wIOUAmountCash, 0) END AS NUMERIC(18, 4)) AS wSIOUAmountCash, 
        CAST(CASE WHEN @sSHRInterfaceOn='Y' And iou.wAgentLevel =1 THEN 0 ELSE
			ISNULL(iou.wIOUSettledAmountCash, 0) END AS NUMERIC(18, 4)) AS wSIOUSettledAmountCash, 
        CAST(CASE WHEN @sSHRInterfaceOn='Y' And iou.wAgentLevel =1 THEN 0 ELSE
			ISNULL(iou.wIOUAmountCash, 0) - ISNULL(iou.wIOUSettledAmountCash, 0) END AS NUMERIC(18, 4)) as wSIOUOutstandingAmtCash,
        --
        ISNULL(credit.wCreditAmtGroup, 0) AS wCreditAmtGroup, ISNULL(credit.wCreditCapitalAmtGroup, 0) AS wCreditCapitalAmtGroup, 
		ISNULL(CAST(wCapitalAmtGroup AS NUMERIC(18,4)), 0) AS wCapitalAmtGroup, ISNULL(agBal.wMthInterestAmt, 0) AS wMthInterestAmtGroup,
		ISNULL(wMasterCasinoCreditAmtGroup, 0) AS wMasterCasinoCreditAmtGroup,
		ISNULL(wCashLoanAmtGroup, 0) AS wCashLoanAmtGroup,
        wCreditAmtYellow = ISNULL(credit.wCreditAmtYellow, 0),
        wCreditAmtForeign = ISNULL(credit.wCreditAmtForeign, 0),
        ISNULL(wURemark, '') as wURemark --,ISNULL(agBal.wCapitalAmt, 0) AS wCapitalAmtGrp, ISNULL(agBal.wMthInterestAmt, 0) AS wMthInterestAmtGrp
    --INTO #temp
	FROM
        cteIOU AS iou
    LEFT JOIN
    	cteSIOU AS siou ON siou.wAgentCodeIn = iou.wAgentCodeIn AND siou.wGroupType = iou.wGroupType
	LEFT JOIN
    	cteFreezeM AS fm ON fm.wAgentCodeIn = iou.wAgentCodeIn AND fm.wGroupType = iou.wGroupType
    LEFT JOIN
    	mAgent a ON a.wAgentCodeIn = iou.wAgentCodeIn
    LEFT JOIN
        cteCreditTran credit ON credit.wAgentCodeIn = iou.wAgentCodeIn
	LEFT JOIN
		cteAgentBal agBal on iou.wAgentCodeIn = agBal.wAgentCodeIn
	ORDER BY 1
--    LEFT JOIN
--    	cteCapitalTran ct ON iou.wAgentCodeIn = ct.wAgentCodeIn

	--SELECT * FROM #temp t

	--EXEC tempdb.dbo.sp_help N'#temp';



	--drop table #temp
	IF OBJECT_ID('tempdb..#sAgentUpLv') IS NOT NULL
		DROP TABLE #sAgentUpLv
END





GO
