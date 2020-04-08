SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[spqGetAgentSummaryCredit_UpLvl_AgentLevel] (
	/*
		exec dbo.spqGetAgentSummaryCredit_UpLvl_AgentLevel '1000010180','Y'
		exec dbo.spqGetAgentSummaryCredit_UpLvl_AgentLevel '1600029856'
		exec dbo.spqGetAgentSummaryCredit_UpLvl_AgentLevel '1000010209','Y'
		exec dbo.spqGetAgentSummaryCredit_UpLvl_AgentLevel '1000010181'
		exec dbo.spqGetAgentSummaryCredit_UpLvl_AgentLevel '1000010016'
		exec dbo.spqGetAgentSummaryCredit_UpLvl_AgentLevel '1000014967'
	*/
	
	@pAgentCodeIn		varchar(18),
	@pIsUpAgent			NVARCHAR(1) = 'N' -- 'Y' = 包哂所有上線(借貨批額用) 'N' = 只顯示自己(唱歌仔用)
)
AS
BEGIN
SET NOCOUNT ON
    SET TRANSACTION ISOLATION LEVEL read uncommitted

	--DECLARE @spqGetAgentSummaryCredit_UpLvl_AgentLevel TABLE(
	--		RowID				BIGINT,
	--		wAgentCodeIn		varchar(18),
	--		wLvlAgentCodeIn		varchar(18)	
	--);
	--SELECT * FROM @spqGetAgentSummaryCredit_UpLvl_AgentLevel
    CREATE TABLE #sAgentUpLv
    (
        wAgentCodeIn			varchar(18) NOT NULL DEFAULT '',
		wAgentLevel				INT NOT NULL DEFAULT 0,
        wUpAgentCodeIn			varchar(18) NOT NULL DEFAULT '',
        wShareLevel				INT,
		wGroupHasCapital		BIT DEFAULT 0
        , PRIMARY KEY (wUpAgentCodeIn, wAgentCodeIn)
    );
	
	-- SHR_MODE ----------------------------------------------------------------
	DECLARE @sYearMth NVARCHAR(6)
	DECLARE @sSHRInterfaceOn VARCHAR(1) = 'N'	    
	SELECT @sYearMth=max(wYear+wMonth) FROM mSettlePeriod s
		INNER JOIN (SELECT Max(wDate) as wDate FROM eCompShift WHERE wComplete=0) f
		on f.wDate Between s.wStartDate And s.wEndDate
	--	
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN	 
		SET @sSHRInterfaceOn = 'Y';
	END
    ----------------------------------------------------------------------------
	
	-- AgentLevel Set
	----------------------------------------------------------------------------------------------------
	-- 搵此Agent 全線所有Agent 及是那一層
	DECLARE @sAgentCodeIn	varchar(18)
	SELECT @sAgentCodeIn = wLvlAgentCodeIn  FROM mAgentLevel WHERE wAgentCodeIn =  @pAgentCodeIn AND wAgentLevel = 1
	IF (@pIsUpAgent = 'N') BEGIN
		SET @sAgentCodeIn = @pAgentCodeIn
	END
	-- ADD Level 1 Agent Downline seperate if SHR Interface
	IF (@sSHRInterfaceOn ='Y') BEGIN
		DECLARE @sAgentCodeIn_Level1 varchar(18)    
		SELECT
			@sAgentCodeIn_Level1 = wLvlAgentCodeIn 
		FROM 
			mAgentLevel v 
		WHERE 
			wAgentCodeIn = @pAgentCodeIn 
		And 
			wAgentLevel = 1	

		INSERT INTO 
        	#sAgentUpLv (wUpAgentCodeIn, wAgentCodeIn, wAgentLevel, wShareLevel, wGroupHasCapital)
		SELECT  
			v.wLvlAgentCodeIn, v.wAgentCodeIn, v.wLevel, v.wShareLevel, wGroupHasCapital
		FROM 
			dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N', '', @sAgentCodeIn_Level1, 0, 'Y') v
	END
    ELSE BEGIN
	INSERT INTO #sAgentUpLv (wUpAgentCodeIn, wAgentCodeIn, wAgentLevel, wShareLevel, wGroupHasCapital)
		SELECT 
    		a.wLvlAgentCodeIn, a.wAgentCodeIn, b.wAgentLevel, a.wShareLevel,a.wGroupHasCapital
		FROM 
    		mAgentLevel a
		INNER JOIN 
			mAgentLevel b on a.wAgentCodeIn = b.wLvlAgentCodeIn and b.wAgentCodeIn = b.wLvlAgentCodeIn
		WHERE 
			a.wLvlAgentCodeIn = @sAgentCodeIn 
        AND
        	a.wType = 'AGENT' AND a.wExpireYearMth =''
		AND
        	b.wType = 'AGENT' AND b.wExpireYearMth =''
    END
	

	--搵自己與下線的月息出來
	;WITH cteAgentBal AS (
		SELECT 
        	a.wAgentCodeIn, 
           SUM(wMthInterestAmt) AS wMthInterestAmt
		FROM
			mAgent a WITH (NOLOCK)
	    FULL JOIN
        	mAgentBal ma on a.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN 
			mCompany mc  on ma.wCompNo =mc.wCompNo and ma.wCurrCode = mc.wCurrCode
		INNER JOIN 
			(SELECT wAgentCodeIn FROM #sAgentUpLv GROUP BY wAgentCodeIn) al on al.wAgentCodeIn = a.wAgentCodeIn
		WHERE
			--(@pLocation = '' or mc.wLocation =@pLocation)
			ma.wCurrCode = 'HKD'
		And	
			a.wStatus = 'A' AND a.wType = 'AGENT'
        GROUP BY 
        	a.wAgentCodeIn
    )

	SELECT sa.wAgentCodeIn,
			wMthInterestAmt = SUM(wMthInterestAmt)
	INTO #CreditMthInterest
	FROM 
		#sAgentUpLv sa 
	INNER JOIN 
		cteAgentBal cb on sa.wAgentCodeIn = cb.wAgentCodeIn 
	GROUP BY 
		sa.wAgentCodeIn,sa.wAgentLevel,sa.wShareLevel,sa.wGroupHasCapital

	SELECT 
		a.wAgentCodeIn
	INTO #Credit
	FROM 
		#CreditMthInterest a 
	WHERE  
		(wMthInterestAmt !=0 ) OR (a.wAgentCodeIn = @sAgentCodeIn)
	
	
	--搵下線的股本出來
	;WITH cteAgentShare AS (
		SELECT 
        	a.wAgentCodeIn
           
		FROM
			mAgent a WITH (NOLOCK)
	    FULL JOIN
        	eCreditTran ct on a.wAgentCodeIn = ct.wAgentCodeIn
		INNER JOIN 
			(SELECT wAgentCodeIn FROM #sAgentUpLv GROUP BY wAgentCodeIn) al on al.wAgentCodeIn = a.wAgentCodeIn
		WHERE
			--(@pLocation = '' or mc.wLocation =@pLocation)
			ct.wStatus = 'O'
		And
			(ct.wCapitalAmt != 0  And ct.wAgentCodeIn != @sAgentCodeIn)
		And	
			a.wStatus = 'A' AND a.wType = 'AGENT'
        GROUP BY 
        	a.wAgentCodeIn
    )
	INSERT INTO #Credit
	SELECT sa.wAgentCodeIn
	FROM 
		#sAgentUpLv sa 
	INNER JOIN 
		cteAgentShare cas on sa.wAgentCodeIn = cas.wAgentCodeIn 

	SELECT 
		DISTINCT(a.wAgentCodeIn) as wAgentCodeIn
	INTO #CreditResult 
	FROM 
		#Credit a 
	
    DECLARE  @sShareLevel INT
	
    SELECT @sShareLevel = a.wShareLevel FROM mAgent a WHERE wAgentCodeIn = @sAgentCodeIn   
    ---------------------------------------------------------------------
   ;WITH cteIOU AS (
			--NORMAL Marker 
			SELECT
				iou.wAgentCodeIn
			FROM
					eIOUTran iou		
				INNER JOIN 
					#sAgentUpLv v on v.wAgentCodeIn = iou.wAgentCodeIn 
				INNER JOIN 
					mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn and ag.wType='AGENT'
				LEFT JOIN 
					mCompany mc on iou.wCompNo = mc.wCompNo
			WHERE		
				RIGHT(iou.wTranType, 1) = 'O'
			AND
				iou.wStatus = 'O' 
			AND
				(iou.wIOUType ='IOU' or iou.wIOUType='CH')
			
			AND 
				(iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) != 0) 

		
			UNION 
			--Special Macker
			SELECT
				iou.wAgentCodeIn
			FROM
					eSpecialIOUTran iou		
				INNER JOIN 
					#sAgentUpLv v on v.wAgentCodeIn = iou.wAgentCodeIn 
				INNER JOIN 
					mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn and ag.wType='AGENT'
				LEFT JOIN 
					mCompany mc on iou.wCompNo =mc.wCompNo

			WHERE		
				RIGHT(iou.wTranType, 1) = 'O'
			AND
				iou.wStatus = 'O' 
			AND
				(iou.wType ='F' OR  iou.wType='Y')
			AND 
				(iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0)!= 0) 
			UNION
			--Freeze
			SELECT 
				wAgentCodeIn = ecf.wAgentCodeIn
			
			FROM
					eCapitalTranFreezeDtl  ecf
				INNER JOIN 
					#sAgentUpLv v on v.wAgentCodeIn = ecf.wAgentCodeIn 
				WHERE
					ecf.wEndDate IS NULL
				AND 
					(ecf.wFreezeAmtHKD-ecf.wSettleAmtHKD) != 0
				AND 
					ecf.wIOUType = 'IOU'
				
			)
	
	SELECT 
		ml.RowID,ml.wAgentCodeIn,ml.wLvlAgentCodeIn 
	INTO #RtnResult
	FROM 
		mAgentLevel ml
	INNER JOIN 
		cteIOU ciou on ml.wAgentCodeIn = ciou.wAgentCodeIn
	WHERE 
		ml.wExpireYearMth = ''
	And
		ml.wLvlAgentCodeIn IN (SELECT wAgentCodeIn FROM #CreditResult)

	IF (@pIsUpAgent = 'N') BEGIN
		--如果Search 是股東層 或 無任何Credit 就加埋股東與下線有關及自己的mAgentLevel落去 
		IF (SELECT COUNT(*) FROM #RtnResult WHERE wLvlAgentCodeIn = @sAgentCodeIn ) = 0 BEGIN

			INSERT INTO #RtnResult
			SELECT 
				ml.RowID,ml.wAgentCodeIn,ml.wLvlAgentCodeIn 
			FROM 
				mAgentLevel ml
			INNER JOIN
				(SELECT DISTINCT wAgentCodeIn FROM #RtnResult) rr on ml.wAgentCodeIn = rr.wAgentCodeIn
			WHERE 
				ml.wExpireYearMth = ''
			And
				(ml.wLvlAgentCodeIn = @sAgentCodeIn )

			--加自己的mAgentLevel 落去(For Display DataGrid)
			INSERT INTO #RtnResult
			SELECT 
				ml.RowID,ml.wAgentCodeIn,ml.wLvlAgentCodeIn 
			FROM 
				mAgentLevel ml
			WHERE 
				ml.wExpireYearMth = ''
			And
				ml.wLvlAgentCodeIn = @sAgentCodeIn  
			And 
				ml.wLvlAgentCodeIn = ml.wAgentCodeIn

		END
		--如果自己 或下線 沒有任何借貸單 就加自己的mAgentLevel 落去(For Display DataGrid)
		IF (SELECT COUNT(*) FROM #RtnResult WHERE wLvlAgentCodeIn = @sAgentCodeIn And wAgentCodeIn = @sAgentCodeIn) = 0 BEGIN
		
			INSERT INTO #RtnResult
			SELECT 
				ml.RowID,ml.wAgentCodeIn,ml.wLvlAgentCodeIn 
			FROM 
				mAgentLevel ml
		
			WHERE 
				ml.wExpireYearMth = ''
			And
				ml.wLvlAgentCodeIn = @sAgentCodeIn
			And 
				ml.wLvlAgentCodeIn = ml.wAgentCodeIn

		END
	END 
	ELSE BEGIN
		;WITH cteAgent AS (
			SELECT 
				wLvlAgentCodeIn
			FROM 
				mAgentLevel
			WHERE
				wAgentCodeIn = @pAgentCodeIn 
			And
				wExpireYearMth = ''
		)

		INSERT INTO #RtnResult
		SELECT 
			ml.RowID,ml.wAgentCodeIn,ml.wLvlAgentCodeIn 
		FROM 
			mAgentLevel ml
		INNER JOIN 
			cteAgent ca on ml.wLvlAgentCodeIn = ca.wLvlAgentCodeIn
		WHERE 
			ml.wExpireYearMth = ''
		
		;WITH dup (RowID,dp) AS
		(
			SELECT 
				RowID,
				ROW_NUMBER() OVER(PARTITION BY RowID ORDER BY RowID) AS dp
			FROM 
				#RtnResult
		)
		DELETE FROM dup
		WHERE dp > 1

	END 
	SELECT * FROM #RtnResult

END



GO
