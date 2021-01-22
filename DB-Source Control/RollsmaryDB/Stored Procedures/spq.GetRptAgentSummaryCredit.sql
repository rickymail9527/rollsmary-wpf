SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spq].[GetRptAgentSummaryCredit]
(
/*  	
	版面:	報表 -> 信貸額況列表
	exec [spq].[GetRptAgentSummaryCredit]  '1000010180','macau', 'Y' ,'','N'

*/
    @pAgentCodeIn			VARCHAR(14) = '',
	@pLocation				VARCHAR(15) = 'macau',
	@pShowSubLevel			VARCHAR(1) = 'N',
	@pLineGrp				NVARCHAR(10),		--20170516 R#30577 加上wLineGrp處理
	@pIncludeInactiveAccount AS			VARCHAR(1) = 'N'
)
AS
BEGIN
	SET NOCOUNT ON

  -- SHR_MODE ----------------------------------------------------------------
	DECLARE @sDefaultMainCompNo INT, @sLocationGrp VARCHAR(15), @sAgentCodeIn VARCHAR(14), @sDefaultMainCageCodeIn VARCHAR(14)
	DECLARE @sYearMth VARCHAR(6)
	DECLARE @sSHRInterfaceOn VARCHAR(1) = 'N'
	DECLARE @sKey INT = 1, @sKeyMax INT;

	--for demo

/*	DECLARE @sRtn AS TABLE
	(
		wAgentCode	NVARCHAR(20) ,
		wAgentCName	 NVARCHAR(50) ,
		wStoreCashChip	NUMERIC(18,4) ,
		wHoldChipAmt	NUMERIC(18,4) ,
		wIOUPenalty	NUMERIC(18,4) ,
		wIOUYPenalty	NUMERIC(18,4) ,
		wIOUFPenalty	NUMERIC(18,4) ,
		wCapitalAmt	NUMERIC(18,4) ,
		wMthInterestAmt	NUMERIC(18,4) ,
		wMasterCasinoCreditAmt	NUMERIC(18,4) ,
		wNonGroupCreditAmt	NUMERIC(18,4) ,
		wCreditCapitalAmt	NUMERIC(18,4) ,
		wExpCreditAmt	NUMERIC(18,4) ,
		wAgentCodeIn	VARCHAR(14) ,
		wIOUTotalAmt	NUMERIC(18,4) ,
		wIOUTotalLineAmt	NUMERIC(18,4) ,
		wIOUExpiredAmt	NUMERIC(18,4) ,
		wIOUExpiredLineAmt	NUMERIC(18,4) ,
		wIOUDayPass	NVARCHAR(20) ,
		wIOUUTotalAmt	NUMERIC(18,4) ,
		wIOUUTotalLineAmt	NUMERIC(18,4) ,
		wIOUUExpiredAmt	NUMERIC(18,4) ,
		wIOUUExpiredLineAmt	NUMERIC(18,4) ,
		wIOUUDayPass	NVARCHAR(20) ,
		wIOUCashDayPass      NUMERIC(18,4),
		wIOUCashTotalLineAmt	NUMERIC(18,4) ,
		wFreezeAmt	NUMERIC(18,4) ,
		wFreezeLineAmt	NUMERIC(18,4) ,
		wIOUForeignTotalAmt	NUMERIC(18,4) ,
		wIOUForeignTotalLineAmt	NUMERIC(18,4) ,
		wIOUForeignExpiredAmt	NUMERIC(18,4) ,
		wIOUForeignExpiredLineAmt	NUMERIC(18,4) ,
		wForeignIOUDayPass	NVARCHAR(20) ,
		wIOUYellowTotalAmt	NUMERIC(18,4) ,
		wIOUYellowTotalLineAmt	NUMERIC(18,4) ,
		wIOUYellowExpiredAmt	NUMERIC(18,4) ,
		wIOUYellowExpiredLineAmt	NUMERIC(18,4) ,
		wIOUYellowDayPass	NVARCHAR(20) ,
		wIOULineAmt	NUMERIC(18,4) 	
	)

	SELECT * FROM @sRtn RETURN;
	--*/

	--戶口/包括下線
    CREATE TABLE #sTmpLevelList (
		PK    int IDENTITY(1,1), 
    	wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wShareLevel int
    );

   CREATE TABLE #sTmpAllSubLevelList (
		PK    int IDENTITY(1,1), 
    	wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wShareLevel int
    );

	CREATE TABLE #sTmpSummaryList(
	    wAgentCodeIn varchar(14),
		wIOUPenalty  NUMERIC(18,4),
		wIOUYPenalty NUMERIC(18,4),
		wIOUFPenalty NUMERIC(18,4),
		wIOUPenaltyForeignHKD NUMERIC(18,4),
		wIOUYPenaltyForeignHKD NUMERIC(18,4),
		wIOUFPenaltyForeignHKD  NUMERIC(18,4)
	);

	CREATE TABLE #sRtnSummaryList(
	    wAgentCodeIn VARCHAR(14),
		wAgentCode   NVARCHAR(20), --A 戶口	
		wAgentCName   NVARCHAR(50), --B 姓名
		wStoreCashChip NUMERIC(18,4),--C 全球結存
		wHoldChipAmt   NUMERIC(18,4), --D 凍結存款
		wIOUPenalty  NUMERIC(18,4), --AM M
		wIOUYPenalty NUMERIC(18,4), --AN 營 
		wIOUFPenalty NUMERIC(18,4) --AO 海
	);
	
	CREATE TABLE #sRtnCreditList(
		wAgentCodeIn VARCHAR(14),
		wCapitalAmt NUMERIC(18,4),--E 股本
		wMthInterestAmt NUMERIC(18,4), --F 月息
		wMasterCasinoCreditAmt NUMERIC(18,4), --G 娛樂場額
		wNonGroupCreditAmt  NUMERIC(18,4), --H 批額	
		wCreditCapitalAmt NUMERIC(18,4), --N U可簽額,
		--wExpCreditAmt NUMERIC(18,4),	 --Y 消費信用額 _expCreditAmt
		wCreditAmtYellow NUMERIC(18,4),
		wURemark	  NVARCHAR(20)
	);

	CREATE TABLE #sRtnAgentExpCreditAmt(
		wAgentCodeIn VARCHAR(14),
		wExpCreditAmt NUMERIC(18, 4)
	);

	CREATE TABLE #sAllAgentLst(
		wAgentCodeIn VARCHAR(14)
	);
	/*
	I 己簽額(本戶)  btnIOUTotalAmt
	J 己簽額(連下線)    btnIOUTotalLineAmt
	K 己過期(本戶)	btnIOUExpiredAmt
	L 己過期(連下線) btnIOUExpiredLineAmt
	M 已簽天數	      wIOUDayPass
	O 己簽額(本戶)	btnIOUUTotalAmt
	P 己簽額(連下線) btnIOUUTotalLineAmt
	Q 己過期(本戶)  btnIOUUExpiredAmt
	R 己過期(連下線)  btnIOUUExpiredLineAmt
	S 已簽天數	   wIOUUDayPass
	U 己簽額	btnIOUCashTotalLineAmt
	V 已簽天數	wIOUCashDayPass
	W 凍結(本戶)  btnFreezeAmt	
	X 凍結(連下線) btnFreezeLineAmt	
	--Y 消費信用額 _expCreditAmt
	AA 己簽額(本戶)	btnIOUForeignTotalAmt
	AB 己簽額(連下線) btnIOUForeignTotalLineAmt	
	AC 己過期(本戶)	  btnIOUForeignExpiredAmt
	AD 己過期(連下線)	 btnIOUForeignExpiredLineAmt
	AE 已簽天數	      wForeignIOUDayPass
	AG 己簽額(本戶)	 btnIOUYellowTotalAmt
	AH 己簽額(連下線) btnIOUYellowTotalLineAmt	
	AI 己過期(本戶)	 btnIOUYellowExpiredAmt
	AJ 己過期(連下線)	btnIOUYellowExpiredLineAmt
	AK 已簽天數	      wIOUYellowDayPass
	*/
	
	 -- temp，再Group一次wAgentCodeIn之後為#sRtnCreditDtlList
	 CREATE TABLE #sTempCreditDtlList(
		wAgentCodeIn		VARCHAR(14),
		wIOUTotalAmt		NUMERIC(18,4), --I 己簽額(本戶) 
		wIOUTotalLineAmt	NUMERIC(18,4), --J 己簽額(連下線) 
		wIOUExpiredAmt		NUMERIC(18,4), --K 己過期(本戶)	
		wIOUExpiredLineAmt  NUMERIC(18,4), --L 己過期(連下線) 
		wIOUDayPass			NVARCHAR(20), --M 已簽天數	      
		wIOUUTotalAmt		NUMERIC(18,4), --O 己簽額(本戶)	
		wIOUUTotalLineAmt	NUMERIC(18,4), --P 己簽額(連下線) 
		wIOUUExpiredAmt		NUMERIC(18,4), --Q 己過期(本戶)  
		wIOUUExpiredLineAmt  NUMERIC(18,4), --R 己過期(連下線)  
		wIOUUDayPass		NVARCHAR(20), --S 已簽天數	   
		wIOUCashTotalLineAmt  NUMERIC(18,4), --U 己簽額	
		wIOUCashDayPass      NUMERIC(18,4),  --V 已簽天數	
		wFreezeAmt			NUMERIC(18,4), --W 凍結(本戶)  	
		wFreezeLineAmt		NUMERIC(18,4), --X 凍結(連下線) 	
		--wExpCreditAmt		NUMERIC(18,4), -- Y 消費信用額 
		wIOUForeignTotalAmt  NUMERIC(18,4), --AA 己簽額(本戶)	
		wIOUForeignTotalLineAmt  NUMERIC(18,4), --AB 己簽額(連下線) 	
		wIOUForeignExpiredAmt  NUMERIC(18,4), --AC 己過期(本戶)	  
		wIOUForeignExpiredLineAmt  NUMERIC(18,4), --AD 己過期(連下線)	 
		wForeignIOUDayPass			NVARCHAR(20), --AE 已簽天數	      
		wIOUYellowTotalAmt			NUMERIC(18,4), --AG 己簽額(本戶)	 
		wIOUYellowTotalLineAmt		NUMERIC(18,4), --AH 己簽額(連下線) 	
		wIOUYellowExpiredAmt		NUMERIC(18,4), --AI 己過期(本戶)	 
		wIOUYellowExpiredLineAmt NUMERIC(18,4), --AJ 己過期(連下線)	
		wIOUYellowDayPass			NVARCHAR(20), --AK 已簽天數	
		wIOULineAmt    NUMERIC(18,4) 
		);

		CREATE TABLE #sRtnCreditDtlList(
		wAgentCodeIn		VARCHAR(14),
		wIOUTotalAmt		NUMERIC(18,4), --I 己簽額(本戶) 
		wIOUTotalLineAmt	NUMERIC(18,4), --J 己簽額(連下線) 
		wIOUExpiredAmt		NUMERIC(18,4), --K 己過期(本戶)	
		wIOUExpiredLineAmt  NUMERIC(18,4), --L 己過期(連下線) 
		wIOUDayPass			NVARCHAR(20), --M 已簽天數	      
		wIOUUTotalAmt		NUMERIC(18,4), --O 己簽額(本戶)	
		wIOUUTotalLineAmt	NUMERIC(18,4), --P 己簽額(連下線) 
		wIOUUExpiredAmt		NUMERIC(18,4), --Q 己過期(本戶)  
		wIOUUExpiredLineAmt  NUMERIC(18,4), --R 己過期(連下線)  
		wIOUUDayPass		NVARCHAR(20), --S 已簽天數	   
		wIOUCashTotalLineAmt  NUMERIC(18,4), --U 己簽額	
		wIOUCashDayPass      NUMERIC(18,4),  --V 已簽天數	
		wFreezeAmt			NUMERIC(18,4), --W 凍結(本戶)  	
		wFreezeLineAmt		NUMERIC(18,4), --X 凍結(連下線) 	
		--wExpCreditAmt		NUMERIC(18,4), -- Y 消費信用額 
		wIOUForeignTotalAmt  NUMERIC(18,4), --AA 己簽額(本戶)	
		wIOUForeignTotalLineAmt  NUMERIC(18,4), --AB 己簽額(連下線) 	
		wIOUForeignExpiredAmt  NUMERIC(18,4), --AC 己過期(本戶)	  
		wIOUForeignExpiredLineAmt  NUMERIC(18,4), --AD 己過期(連下線)	 
		wForeignIOUDayPass			NVARCHAR(20), --AE 已簽天數	      
		wIOUYellowTotalAmt			NUMERIC(18,4), --AG 己簽額(本戶)	 
		wIOUYellowTotalLineAmt		NUMERIC(18,4), --AH 己簽額(連下線) 	
		wIOUYellowExpiredAmt		NUMERIC(18,4), --AI 己過期(本戶)	 
		wIOUYellowExpiredLineAmt NUMERIC(18,4), --AJ 己過期(連下線)	
		wIOUYellowDayPass			NVARCHAR(20), --AK 已簽天數
		wIOULineAmt     NUMERIC(18,4) 	      
		);
        





	SET @sLocationGrp = (Select top 1 wLocationGrp From dbo.mCompany Where wLocation = @pLocation)
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, @sLocationGrp)	
	Select @sDefaultMainCageCodeIn = wCageCodeIn from dbo.mCage Where wCompNo = @sDefaultMainCompNo And wCageCode='001'
	Select @sYearMth=s.wYear+s.wMonth from dbo.mSettlePeriod s
		inner Join (Select wDate from dbo.eCompShift Where wCompNo=@sDefaultMainCompNo 
						And wCageCodeIn = @sDefaultMainCageCodeIn And wComplete=0) f
		on f.wDate Between s.wStartDate And s.wEndDate And s.wCompNo=@sDefaultMainCompNo
		AND s.wCageCodeIn = @sDefaultMainCageCodeIn
	

    IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		PRINT('@sSHRInterfaceOn')
		SET @sSHRInterfaceOn = 'Y';
		INSERT INTO #sTmpLevelList 
			SELECT wAgentCodeIn, wLvlAgentCodeIn, wShareLevel FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'Y')
    END 
	ELSE BEGIN
		--INSERT INTO #sTmpLevelList
		--	Select wAgentCodeIn, wLvlAgentCodeIn, wShareLevel from mAgentLevel v 
  --      			Where v.wLvlAgentCodeIn = @pAgentCodeIn	And v.wExpireYearMth=''
		IF @pShowSubLevel = 'N'
		BEGIN
			PRINT('@pShowSubLevel = N')
			Insert into #sTmpLevelList
						Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 as wLevel
						From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@pAgentCodeIn,0,'Y') vs 
						WHERE vs.wAgentCodeIn = vs.wLvlAgentCodeIn
			--INSERT INTO #sTmpLevelList
			--	Select wAgentCodeIn, wLvlAgentCodeIn, wShareLevel from mAgentLevel v 
   --  			Where v.wLvlAgentCodeIn = @pAgentCodeIn	And v.wExpireYearMth=''
		END
		ELSE
		BEGIN
  			Insert into #sTmpLevelList
						Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 as wLevel
						From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@pAgentCodeIn,0,'Y') vs 
						
		END
	END	

	insert into #sAllAgentLst(wAgentCodeIn)
	select distinct wAgentCodeIn from #sTmpLevelList

	INSERT INTO #sTmpAllSubLevelList (
			wAgentCodeIn,
			wLvlAgentCodeIn,
			wShareLevel
			)
		SELECT 
			a.wAgentCodeIn,
			a.wLvlAgentCodeIn,
			a.wShareLevel
		FROM dbo.mAgentLevel a	
		WHERE a.wLvlAgentCodeIn IN(SELECT wAgentCodeIn FROM #sAllAgentLst)
			AND a.wType = 'AGENT'
			AND a.wExpireYearMth = ''

     --PRINT @sY earMth;
    --SELECT * FROM #sAgentCodeIn;
    --RETURN;
    ----------------------------------------------------------------------------
	/**********************Start 1******************************/
	--Start 1  #sRtnSummaryList--
	-- Remark: if location is macau, then need to include foreign Penalty (in HKD)
	--IF @sSHRInterfaceOn ='Y' BEGIN
	   ;WITH cteAllIOUPenalty AS 
	   (
		  SELECT wMType, wCurPenaltyHKD, wTotSettleAmtHKD, wAgentCodeIn, wCompNo, wCageCodeIn, wActionType,
		  wDisable_Current, wDisable_Permanent, wStatus FROM dbo.eIOUPenalty AS eip
		--   UNION ALL
		--   SELECT wMType, wCurPenaltyHKD, wTotSettleAmtHKD, wAgentCodeIn, wCompNo, wCageCodeIn, wActionType,
		--   wDisable_Current, wDisable_Permanent, wStatus FROM arch.vwIOUPenalty AS vip
	   )
	   INSERT INTO #sTmpSummaryList(wAgentCodeIn,wIOUPenalty,wIOUYPenalty,wIOUFPenalty,wIOUPenaltyForeignHKD,wIOUYPenaltyForeignHKD,wIOUFPenaltyForeignHKD)
	   SELECT s.wAgentCodeIn, c.wIOUPenalty,c.wIOUYPenalty,c.wIOUFPenalty,c.wIOUPenaltyForeignHKD,c.wIOUYPenaltyForeignHKD,c.wIOUFPenaltyForeignHKD
			FROM #sAllAgentLst s LEFT OUTER JOIN
		(Select
			  v.wAgentCodeIn,
				wIOUPenalty = sum(CASE WHEN ip.wMType ='IOU' And mc.wLocation=@pLocation THEN (isnull(ip.wCurPenaltyHKD,0)- isnull(ip.wTotSettleAmtHKD,0)) ELSE 0 END),
				wIOUYPenalty =  sum(CASE WHEN ip.wMType ='Y' And mc.wLocation=@pLocation THEN (isnull(ip.wCurPenaltyHKD,0)- isnull(ip.wTotSettleAmtHKD,0)) ELSE 0 END),
				wIOUFPenalty =  sum(CASE WHEN ip.wMType ='F' And mc.wLocation=@pLocation THEN (isnull(ip.wCurPenaltyHKD,0)- isnull(ip.wTotSettleAmtHKD,0)) ELSE 0 END),
				wIOUPenaltyForeignHKD = sum(CASE WHEN ip.wMType ='IOU' And mc.wLocation!=@pLocation THEN (isnull(ip.wCurPenaltyHKD,0)- isnull(ip.wTotSettleAmtHKD,0)) ELSE 0 END),
				wIOUYPenaltyForeignHKD =  sum(CASE WHEN ip.wMType ='Y' And mc.wLocation!=@pLocation THEN (isnull(ip.wCurPenaltyHKD,0)- isnull(ip.wTotSettleAmtHKD,0)) ELSE 0 END),
				wIOUFPenaltyForeignHKD = sum(CASE WHEN ip.wMType ='F' And mc.wLocation!=@pLocation THEN (isnull(ip.wCurPenaltyHKD,0)- isnull(ip.wTotSettleAmtHKD,0)) ELSE 0 END) 
			From #sAllAgentLst v LEFT OUTER JOIN
				 cteAllIOUPenalty ip on v.wAgentCodeIn=ip.wAgentCodeIn
				left join dbo.mCompany mc on ip.wCompNo = mc.wCompNo
				left Join dbo.mCage cg on ip.wCageCodeIn = cg.wCageCodeIn
			Where ip.wActionType = '' and ip.wDisable_Current != 1 And ip.wDisable_Permanent != 1 
				  And ip.wStatus = 'O'
				  And (@pLocation In ('', 'macau') or mc.wLocation =@pLocation)
		    GROUP BY v.wAgentCodeIn) AS c ON s.wAgentCodeIn = c.wAgentCodeIn

	DECLARE @sCountAuth INT
	DECLARE @sAgentCode NVARCHAR(20)
	SELECT @sAgentCode = wAgentCode FROM dbo.mAgent WHERE wAgentCodeIn = @pAgentCodeIn
	SELECT @sCountAuth = COUNT(*) FROM dbo.mAgent WHERE wAgentCode = @sAgentCode AND wType ='AUTH' AND wStatus  ='A'

    ;WITH cteAgentBal AS (
		SELECT 
        	sm.wAgentCodeIn, 
        	wStoreCashChip = SUM(ab.wStoreCashChip * ISNULL(cp.wFxRate, 1)), 
            wHoldChipAmt = SUM(ab.wHoldChipAmt * ISNULL(cp.wFxRate, 1)) 
		FROM 
        	dbo.mAgentBal ab WITH (NOLOCK)
		INNER JOIN #sTmpSummaryList sm ON ab.wAgentCodeIn = sm.wAgentCodeIn
        LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON ab.wCurrCode = cp.wCurr 
		INNER JOIN 
			dbo.mCompany mc ON ab.wCompNo = mc.wCompNo   
		INNER JOIN
			dbo.mCage cg ON cg.wCageCode = ab.wCageCodeIn
		GROUP BY 
        	sm.wAgentCodeIn
	),  cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wCapitalAmt, wForeignCapitalAmt, wCurrCode, wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wCapitalAmt, wForeignCapitalAmt, wCurrCode, wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
	),cteCreditTran AS (
		SELECT ect.wAgentCodeIn,
			   SUM(ect.wCapitalAmt + (isnull(ect.wForeignCapitalAmt, 0) * isnull(cp.wFxRate, 1))) as wCapitalAmt
		FROM cteAllCreditTran ect
		LEFT JOIN (
			SELECT *
			FROM dbo.fnGetCurrList('', 'HKD', '', '', '')
			) cp
			ON ect.wCurrCode = cp.wCurr
		WHERE ect.wAgentCodeIn = @pAgentCodeIn
			AND ect.wStatus = 'O'
		GROUP BY ect.wAgentCodeIn
	)
	INSERT INTO #sRtnSummaryList(wAgentCodeIn,wAgentCode,wAgentCName,wStoreCashChip,wHoldChipAmt,wIOUPenalty,wIOUYPenalty,wIOUFPenalty)
    SELECT
		a.wAgentCodeIn, a.wAgentCode,a.wCName,
		ISNULL(ab.wStoreCashChip,0) As wStoreCashChip,
		ISNULL(ab.wHoldChipAmt,0) As wHoldChipAmt,
		--ISNULL(cr.wCapitalAmt,0) As wCapitalAmt,		
		ISNULL(sm.wIOUPenalty,0)+ISNULL(sm.wIOUPenaltyForeignHKD,0) as wIOUPenalty,
		ISNULL(sm.wIOUYPenalty,0)+ISNULL(sm.wIOUYPenaltyForeignHKD,0) as wIOUYPenalty,
		ISNULL(sm.wIOUFPenalty,0)+ISNULL(sm.wIOUFPenaltyForeignHKD,0) as wIOUFPenalty
    FROM  #sTmpSummaryList sm INNER JOIN
        dbo.mAgent  a on sm.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN
		cteAgentBal ab on ab.wAgentCodeIn = a.wAgentCodeIn
    LEFT JOIN
		cteCreditTran cr on cr.wAgentCodeIn = a.wAgentCodeIn;

	--End 1  #sRtnSummaryList--

	/***************End 1*************************************/

	/***************Start 2*************************************/
	--Start 2  #sRtnCreditList
	;WITH cteAgentBal
	AS (
		SELECT ma.wAgentCodeIn,
			SUM(ma.wMthInterestAmt * ISNULL(mcp.wFxRate, 1)) AS wMthInterestAmt,
			SUM(ma.wCapitalAmt * ISNULL(mcp.wFxRate, 1)) AS wCapitalAmt,
			SUM(ma.wYellowAmt * ISNULL(mcp.wFxRate, 1)) AS wYellowAmt
		FROM dbo.mAgentBal ma
		LEFT JOIN (
			SELECT *
			FROM dbo.fnGetCurrList('', 'HKD', '', '', '')
			) mcp
			ON ma.wCurrCode = mcp.wCurr
		GROUP BY ma.wAgentCodeIn
		),
	cteAllCreditTran AS (
		SELECT RowID, wCreditAmt, wCreditAmtYellow, wCreditAmtForeign, wCapitalAmt, wForeignCapitalAmt, wMasterCasinoCreditAmt,
		wCreditCapitalAmt, wCashLoanAmt, wURemark, wStatus, wCurrCode, wAgentCodeIn 
		FROM dbo.eCreditTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCreditAmt, wCreditAmtYellow, wCreditAmtForeign, wCapitalAmt, wForeignCapitalAmt, wMasterCasinoCreditAmt,
		wCreditCapitalAmt, wCashLoanAmt, wURemark, wStatus, wCurrCode, wAgentCodeIn  
		FROM arch.vwCreditTran AS vct WITH (nolock)
	),
	cteAgentCredit
	AS (
		SELECT ac.wAgentCodeIn, 
			   ISNULL(CAST(ac.wCreditAmt AS NUMERIC(18, 4)), 0) AS wCreditAmt, 
			   ISNULL(CAST(ac.wCreditAmtYellow AS NUMERIC(18, 4)),  0) AS wCreditAmtYellow, 
			   ISNULL(CAST(ac.wCreditAmtForeign AS NUMERIC(18, 4)), 0) AS wCreditAmtForeign, 
			   ISNULL(CAST(ac.wCapitalAmt AS NUMERIC(18, 4)), 0) AS wCapitalAmt, 
			   ISNULL(CAST(ac.wMasterCasinoCreditAmt AS NUMERIC(18, 4)), 0) AS wMasterCasinoCreditAmt,
			   ISNULL(CAST(ac.wCreditCapitalAmt AS NUMERIC(18, 4)), 0) AS wCreditCapitalAmt,
			   ISNULL(CAST(ac.wCashLoanAmt AS NUMERIC(18, 4)), 0) AS wCashLoanAmt,
			   ISNULL(CAST(ab.wMthInterestAmt AS NUMERIC(18, 4)), 0) AS wMthInterestAmt,
			   ac.wURemark
		FROM (
			SELECT a.wAgentCodeIn,
				wCreditAmt = SUM(ISNULL(ct.wCreditAmt, 0) * ISNULL(mcp.wFxRate, 1)),
				wCreditAmtYellow = SUM(ISNULL(ct.wCreditAmtYellow, 0)),
				wCreditAmtForeign = SUM(ISNULL(ct.wCreditAmtForeign, 0)),
				wCapitalAmt = (SUM(ISNULL(ct.wCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)) + SUM(ISNULL(ct.wForeignCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1))),
				wMasterCasinoCreditAmt = SUM(ISNULL(ct.wMasterCasinoCreditAmt, 0)),
				wCreditCapitalAmt = SUM(ISNULL(ct.wCreditCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)),
				wCashLoanAmt = SUM(ISNULL(ct.wCashLoanAmt, 0)),
				MAX(ct.wURemark) AS wURemark
			FROM dbo.mAgent a WITH (NOLOCK)
			LEFT JOIN cteAllCreditTran ct WITH (NOLOCK)
				ON a.wAgentCodeIn = ct.wAgentCodeIn
					AND ct.wStatus = 'O'
			LEFT JOIN (
				SELECT *
				FROM dbo.fnGetCurrListByDate('', 'HKD', null) -- use 日rate
				) mcp
				ON ct.wCurrCode = mcp.wCurr
			WHERE a.wStatus = 'A'
				AND a.wType = 'AGENT'
			GROUP BY a.wAgentCodeIn
			) AS ac
		FULL JOIN cteAgentBal ab
			ON ac.wAgentCodeIn = ab.wAgentCodeIn
		INNER JOIN #sAllAgentLst al
			ON al.wAgentCodeIn = ac.wAgentCodeIn
		)
	SELECT pv.wAgentCodeIn,
		pv.wType,
		pv.wAmount,
		pv.wURemark
	INTO #Rtn
	FROM cteAgentCredit
	UNPIVOT(wAmount FOR wType IN ([wCapitalAmt], [wMthInterestAmt], [wMasterCasinoCreditAmt], [wCreditAmt], [wCreditCapitalAmt], [wCreditAmtYellow], [wCreditAmtForeign], [wCashLoanAmt])) pv

	SELECT sa.wAgentCodeIn,			
	wCapitalAmt = SUM(CASE WHEN rt.wType = 'wCapitalAmt' THEN rt.wAmount ELSE 0 END),
	wMthInterestAmt = SUM(CASE WHEN rt.wType = 'wMthInterestAmt' THEN rt.wAmount ELSE 0 END),
				wMasterCasinoCreditAmt = SUM(CASE WHEN rt.wType = 'wMasterCasinoCreditAmt' THEN rt.wAmount ELSE 0 END),
		wNonGroupCreditAmt = SUM(CASE WHEN rt.wType = 'wCreditAmt' THEN rt.wAmount ELSE 0 END),
		wCreditCapitalAmt = SUM(CASE WHEN rt.wType = 'wCreditCapitalAmt' THEN rt.wAmount ELSE 0 END),
		wCreditAmtYellow = SUM(CASE WHEN rt.wType = 'wCreditAmtYellow' THEN rt.wAmount ELSE 0 END),
		rt.wURemark
	INTO #RtnResult
	FROM #sAllAgentLst sa
	INNER JOIN #Rtn rt
		ON sa.wAgentCodeIn = rt.wAgentCodeIn
	GROUP BY sa.wAgentCodeIn, rt.wURemark;
	
	
	INSERT INTO #sRtnCreditList
	SELECT a.wAgentCodeIn,a.wCapitalAmt,a.wMthInterestAmt,a.wMasterCasinoCreditAmt,
		  a.wNonGroupCreditAmt, a.wCreditCapitalAmt, a.wCreditAmtYellow, a.wURemark
	FROM #RtnResult a

	

	--End 2 #sRtnCreditList
	/**************End 2**************************************/


	/***************Start 3*************************************/

	--INTO #sTempCreditIOU

	--NORMAL Marker 
	;WITH cteAllCapitalTranFreezeDtl AS (
		SELECT ectfd.RowID, ectfd.wAgentCodeIn, ectfd.wStartDate, ectfd.wIOURefNo, ectfd.wFreezeAmtHKD, ectfd.wSettleAmtHKD, ectfd.wEndDate, ectfd.wIOUType 
		FROM dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
		UNION ALL
		SELECT vctfd.RowID, vctfd.wAgentCodeIn, vctfd.wStartDate, vctfd.wIOURefNo, vctfd.wFreezeAmtHKD, vctfd.wSettleAmtHKD, vctfd.wEndDate, vctfd.wIOUType  
		FROM arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
	), 
	cteAllIOUTran AS (
		  SELECT wAgentCodeIn, wCheckOutDateTime, wCurDateTime, wRefNo, wIOUType, wTranType, wAmountHKD, wTotSetAmtHKD, wCreditDay,
		  wCompNo, wCageCodeIn, wStatus FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wAgentCodeIn, wCheckOutDateTime, wCurDateTime, wRefNo, wIOUType, wTranType, wAmountHKD, wTotSetAmtHKD, wCreditDay,
		  wCompNo, wCageCodeIn, wStatus FROM arch.vwIOUTran AS vit
	),
	cteAllSpecialIOUTran AS (
		SELECT RowID, wAgentCodeIn, wCheckOutDateTime, wRefNo, wType, wTranType, wAmountHKD, wTotSetAmtHKD, wCreditDay, wStatus
		FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCheckOutDateTime, wRefNo, wType, wTranType, wAmountHKD, wTotSetAmtHKD, wCreditDay, wStatus 
		FROM arch.vwSpecialIOUTran AS vsit
	),
	cteIOU AS (
			--NORMAL Marker 
   			-- 2014年8月, 津津email話唔洗分係咪股本單, 過股本就供上上線
			SELECT
			iou.wAgentCodeIn,	
				wCurDateTime =ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime),
				wCheckOutDateTime =ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime),
				iou.wRefNo,	
				iou.wIOUType,
				wType = 'N',
				iou.wTranType,
				wAmount = iou.wAmountHKD,
				wOutstanding = (iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0)),
				wDaysPassed = (datediff(day, Convert(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)),getdate())+1),
				iou.wCreditDay,
				wIsNormalM = 'Y',
				wIsCheckOut = 'Y',
				wIsFreeze = 'N'		
			FROM
				cteAllIOUTran iou		
				INNER JOIN 
				(select wAgentCodeIn FROM #sTmpAllSubLevelList GROUP BY wAgentCodeIn) v on v.wAgentCodeIn = iou.wAgentCodeIn 
				INNER JOIN 
					dbo.mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn and ag.wType='AGENT'
				LEFT JOIN 
					dbo.mCompany mc on iou.wCompNo = mc.wCompNo
				LEFT JOIN
					dbo.mCage cg on cg.wCageCodeIn = iou.wCageCodeIn
			WHERE		
				RIGHT(iou.wTranType, 1) = 'O'
			AND
				iou.wStatus = 'O' 
			AND 
				(iou.wIOUType ='IOU' OR iou.wIOUType='CH')			
			AND 
				(iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) != 0) 
		UNION 
    --Special Macker !SO
		SELECT
				iou.wAgentCodeIn,
				wCurrDateTime = ISNULL(iou.wCheckOutDateTime,GETDATE()) ,
				wCheckOutDateTime = iou.wCheckOutDateTime ,
				iou.wRefNo,
				wIOUType =  CASE WHEN iou.wType = 'F' THEN 'FIOU' ELSE 'YIOU' END,
				iou.wType,
				iou.wTranType,
				wAmount = iou.wAmountHKD,
				wOutstanding = (iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0)),
				wDaysPassed = (datediff(day, Convert(date, ISNULL(iou.wCheckOutDateTime,getdate())),getdate())+1),
				iou.wCreditDay,
				wIsNormalM = 'N',
				wIsCheckOut = CASE WHEN iou.wCheckOutDateTime IS NULL THEN 'N' ELSE 'Y' END ,
				wIsFreeze = 'N'
			FROM
					cteAllSpecialIOUTran iou		
				INNER JOIN 
					(select wAgentCodeIn FROM #sTmpAllSubLevelList GROUP BY wAgentCodeIn) v on v.wAgentCodeIn = iou.wAgentCodeIn 
				INNER JOIN 
					dbo.mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn and ag.wType='AGENT'
			WHERE		
				RIGHT(iou.wTranType, 1) = 'O'
			AND
				iou.wStatus = 'O' 
			AND
				(iou.wType ='F' OR iou.wType='Y')
			AND 
				(iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0)!= 0)
	   
	   UNION 
	    --Freeze

	 		SELECT 				
				wAgentCodeIn = ecf.wAgentCodeIn,
				wCurrDateTime = ecf.wStartDate,
				wCheckOutDateTime = ecf.wStartDate,
				wRefNo = ecf.wIOURefNo,
				wIOUType = 'FM',
				wType = 'N',
				wTranType = '',
				wAmount = ecf.wFreezeAmtHKD,
				wOutStanding = ecf.wFreezeAmtHKD-ecf.wSettleAmtHKD,
				wDaysPassed = 0 ,
				wCreditDay = 0,
				wIsNormalM = 'N',
				wIsCheckOut = 'Y',
				wIsFreeze = 'Y'
			FROM
					cteAllCapitalTranFreezeDtl  ecf
				INNER JOIN 
					(select wAgentCodeIn FROM #sTmpAllSubLevelList GROUP BY wAgentCodeIn) v on v.wAgentCodeIn = ecf.wAgentCodeIn 
				WHERE
					ecf.wEndDate IS NULL
				AND 
					(ecf.wFreezeAmtHKD-ecf.wSettleAmtHKD) != 0
				AND 
					ecf.wIOUType = 'IOU'
	)

	SELECT ROW_NUMBER() OVER(ORDER BY iou.wRefNo ) as RowID,
			iou.wAgentCodeIn, 
			iou.wCurDateTime,
			iou.wCheckOutDateTime,
			iou.wRefNo, 
			iou.wIOUType, 
			iou.wType, 
			iou.wTranType, 
			iou.wOutstanding,
			iou.wDaysPassed,
			iou.wCreditDay,
			iou.wIsNormalM,
			iou.wIsCheckOut,
			iou.wIsFreeze
	INTO #sTempCreditIOU	
	 FROM 
		cteIOU iou

	INSERT INTO #sTempCreditDtlList
		(wAgentCodeIn,
		wIOUTotalAmt,
		wIOUExpiredAmt,
		wIOUDayPass,
		wIOUUTotalAmt,
		wIOUUExpiredAmt,
		wIOUUDayPass,
		wIOUCashTotalLineAmt,
		wFreezeAmt,
		wIOUForeignTotalAmt,
		wIOUForeignExpiredAmt,
		wForeignIOUDayPass,
		wIOUYellowTotalAmt,
		wIOUYellowExpiredAmt,
		wIOUYellowDayPass)
	SELECT 
		t.wAgentCodeIn,
		--I 己簽額(本戶) wIOUTotalAmt
		SUM(case when t.wIsNormalM = 'Y' AND t.wIsFreeze = 'N' AND t.wIOUType = 'IOU' AND t.wTranType = 'SO' then t.wOutstanding else 0 end) AS wIOUTotalAmt,

		--K 己過期(本戶) wIOUExpiredAmt
		SUM(case when ((ISNULL(t.wCreditDay,0)) - (ISNULL(t.wDaysPassed,0))) < 0 AND t.wIsNormalM = 'Y' AND t.wIsFreeze = 'N' AND t.wIOUType = 'IOU' AND t.wTranType = 'SO' then t.wOutstanding else 0 end) AS wIOUExpiredAmt,

		--M 已簽天數	wIOUDayPass
		case when t.wIsNormalM = 'Y' AND t.wIsFreeze = 'N' AND t.wIOUType = 'IOU' AND t.wTranType = 'SO' then
			CASE WHEN MIN(t.wDaysPassed) = MAX(t.wDaysPassed) THEN 
				CAST(MIN(t.wDaysPassed) AS VARCHAR) 
			ELSE 
				CAST(MIN(t.wDaysPassed) AS VARCHAR)  + '-' + CAST(MAX(t.wDaysPassed) AS VARCHAR) END
		else '' end AS wIOUDayPass,

		--O 己簽額(本戶)	wIOUUTotalAmt
		SUM(case when t.wIsNormalM = 'Y' AND t.wIsFreeze = 'N' AND t.wIOUType = 'IOU' AND t.wTranType <> 'SO' then t.wOutstanding else 0 end) AS wIOUUTotalAmt,

		--Q 己過期(本戶) wIOUUExpiredAmt
		SUM(case when ((ISNULL(t.wCreditDay,0)) - (ISNULL(t.wDaysPassed,0))) < 0 AND t.wIsNormalM = 'Y' AND t.wIsFreeze = 'N' AND t.wIOUType = 'IOU' AND t.wTranType <> 'SO' then t.wOutstanding else 0 end) AS wIOUUExpiredAmt,

		--S 已簽天數	wIOUUDayPass
		case when t.wIsNormalM = 'Y' AND t.wIsFreeze = 'N' AND t.wIOUType = 'IOU' AND t.wTranType <> 'SO' then
			CASE WHEN MIN(t.wDaysPassed) = MAX(t.wDaysPassed) THEN 
				CAST(MIN(t.wDaysPassed) AS VARCHAR) 
			ELSE 
				CAST(MIN(t.wDaysPassed) AS VARCHAR)  + '-' + CAST(MAX(t.wDaysPassed) AS VARCHAR) 
			END
		else '' end AS wIOUUDayPass,

		--U 己簽額 wIOUCashTotalLineAmt
		SUM(case when t.wIsNormalM = 'Y' AND t.wIsFreeze = 'N' AND t.wIOUType = 'CH' then t.wOutstanding else 0 end) AS wIOUCashTotalLineAmt,

		--W 凍結(本戶) wFreezeAmt
		SUM(case when t.wIsFreeze = 'Y' then t.wOutstanding else 0 end) AS wFreezeAmt,

		--AA 己簽額(本戶) wIOUForeignTotalAmt
		SUM(case when t.wIsNormalM = 'N' AND t.wIsFreeze = 'N' AND t.wIOUType = 'FIOU'  then t.wOutstanding else 0 end) AS wIOUForeignTotalAmt,

		--AC 己過期(本戶) wIOUForeignExpiredAmt
		SUM(case when ((ISNULL(t.wCreditDay,0)) - (ISNULL(t.wDaysPassed,0))) < 0 AND t.wIsNormalM = 'N' AND t.wIsFreeze = 'N' AND t.wIOUType = 'FIOU' then t.wOutstanding else 0 end) AS wIOUForeignExpiredAmt,

		--AE 已簽天數 wForeignIOUDayPass 
		case when t.wIsNormalM = 'N' AND t.wIsFreeze = 'N' AND t.wIOUType = 'FIOU' then
			case WHEN MIN(t.wDaysPassed) = MAX(t.wDaysPassed) THEN 
				CAST(MIN(t.wDaysPassed) AS VARCHAR) 
			ELSE 
				CAST(MIN(t.wDaysPassed) AS VARCHAR)  + '-' + CAST(MAX(t.wDaysPassed) AS VARCHAR) END
		else '' end AS wForeignIOUDayPass,

		--AG 己簽額(本戶) wIOUYellowTotalAmt 
		SUM(case when t.wIsNormalM = 'N' AND t.wIsFreeze = 'N' AND t.wIOUType = 'YIOU' then t.wOutstanding else 0 end) AS wIOUYellowTotalAmt,

		--AI 己過期(本戶) wIOUYellowExpiredAmt	
		SUM(case when ((ISNULL(t.wCreditDay,0)) - (ISNULL(t.wDaysPassed,0))) < 0 AND t.wIsNormalM = 'N' AND t.wIsFreeze = 'N' AND t.wIOUType = 'YIOU' then t.wOutstanding else 0 end) AS wIOUYellowExpiredAmt,

		--AK 已簽天數 wIOUYellowDayPass
		case when t.wIsNormalM = 'N' AND t.wIsFreeze = 'N' AND t.wIOUType = 'YIOU' then
			CASE WHEN MIN(t.wDaysPassed) = MAX(t.wDaysPassed) THEN 
				CAST(MIN(t.wDaysPassed) AS VARCHAR) 
			ELSE 
				CAST(MIN(t.wDaysPassed) AS VARCHAR)  + '-' + CAST(MAX(t.wDaysPassed) AS VARCHAR) END
		else '' end AS wIOUYellowDayPass 

	FROM #sTempCreditIOU AS t 
	INNER JOIN #sAllAgentLst a 
		ON t.wAgentCodeIn = a.wAgentCodeIn
	GROUP BY 
		t.wAgentCodeIn, t.wIsNormalM, t.wIsFreeze, t.wIOUType, t.wTranType

	
	--SELECT 
	--	tl.wAgentCodeIn, 
	--	asl.wAgentCodeIn as wLineAgentCodeIn 
	--FROM #sTmpAllSubLevelList asl
	--inner join #sTmpLevelList tl
	--	on asl.wLvlAgentCodeIn = tl.wAgentCodeIn 
	--GROUP BY 
	--	tl.wAgentCodeIn, asl.wAgentCodeIn

	--	return

	---連下線部分
	--#sTmpLevelList  inner  #sTempCreditIOU
	/*
	SELECT @sKeyMax = MAX(PK) FROM #sTmpLevelList
	SET @sKey = 1;
	WHILE(@sKey < = @sKeyMax)
	BEGIN
		SELECT @sAgentCodeIn  = wAgentCodeIn FROM #sTmpLevelList WHERE PK = @sKey;

		INSERT INTO #sTempCreditDtlList
				(wAgentCodeIn, 
				wIOUTotalLineAmt, 
				wIOUExpiredLineAmt, 
				wIOUUTotalLineAmt, 
				wIOUUExpiredLineAmt,
				wIOUForeignTotalLineAmt,
				wFreezeLineAmt,
				wIOUForeignExpiredLineAmt,
				wIOUYellowTotalLineAmt,
				wIOUYellowExpiredLineAmt,
				wIOULineAmt)
  				SELECT 
				@sAgentCodeIn,
				-- J 己簽額(連下線) wIOUTotalLineAmt
				SUM(case when wIsNormalM = 'Y' AND wIsFreeze = 'N' AND wIOUType = 'IOU' AND wTranType = 'SO' then wOutstanding else 0 end) AS wIOUTotalLineAmt,
				-- L 己過期(連下線) wIOUExpiredLineAmt
				SUM(case when ((ISNULL(wCreditDay,0)) - (ISNULL(wDaysPassed,0))) < 0 AND wIsNormalM = 'Y' AND wIsFreeze = 'N' AND wIOUType = 'IOU' AND wTranType = 'SO' then wOutstanding else 0 end) AS wIOUExpiredLineAmt, 
				-- P  己簽額(連下線) U簽額 wIOUUTotalLineAmt
				SUM(case when wIsNormalM = 'Y' AND wIsFreeze = 'N' AND wIOUType = 'IOU' AND wTranType <> 'SO' then wOutstanding else 0 end) AS wIOUUTotalLineAmt, 
				-- R 己過期(連下線) U簽額  wIOUUExpiredLineAmt
				SUM(case when ((ISNULL(wCreditDay,0)) - (ISNULL(wDaysPassed,0))) < 0 AND wIsNormalM = 'Y' AND wIsFreeze = 'N' AND wIOUType = 'IOU' AND wTranType <> 'SO' then wOutstanding else 0 end) AS wIOUUExpiredLineAmt,  
				-- AB 己簽額(連下線) wIOUForeignTotalLineAmt
				SUM(case when wIsNormalM = 'N' AND wIsFreeze = 'N' AND wIOUType = 'FIOU' then wOutstanding else 0 end) AS wIOUUExpiredLineAmt,
				-- X 凍結(連下線) wFreezeLineAmt
				SUM(case when wIsFreeze = 'Y' then wOutstanding else 0 end) AS wFreezeLineAmt,
				-- AD 己過期(連下線) wIOUForeignExpiredLineAmt
				SUM(case when ((ISNULL(wCreditDay,0)) - (ISNULL(wDaysPassed,0))) < 0 AND wIsNormalM = 'N' AND wIsFreeze = 'N' AND wIOUType = 'FIOU' then wOutstanding else 0 end) AS wIOUForeignExpiredLineAmt,
				-- AH 己簽額(連下線) 營運 	wIOUYellowTotalLineAmt
				SUM(case when wIsNormalM = 'N' AND wIsFreeze = 'N' AND wIOUType = 'YIOU' then wOutstanding else 0 end) AS wIOUYellowTotalLineAmt,
				-- AJ 己過期(連下線) 營運	wIOUYellowExpiredLineAmt
				SUM(case when ((ISNULL(wCreditDay,0)) - (ISNULL(wDaysPassed,0))) < 0 AND wIsNormalM = 'N' AND wIsFreeze = 'N' AND wIOUType = 'YIOU' then wOutstanding else 0 end) AS wIOUYellowExpiredLineAmt,
				-- wIOULineAmt  用於統計 Y 消費信用額  wExpCreditAmt	
				SUM(case when ((ISNULL(wCreditDay,0)) - (ISNULL(wDaysPassed,0))) >= 0 AND wIsNormalM = 'Y' AND wIsFreeze = 'N' AND wIOUType = 'IOU' AND wTranType = 'SO' then wOutstanding else 0 end) AS wIOULineAmt
			FROM #sTempCreditIOU AS s   
			INNER JOIN
				(SELECT wAgentCodeIn FROM #sTmpAllSubLevelList  WHERE wLvlAgentCodeIn = @sAgentCodeIn GROUP BY wAgentCodeIn) AS a 
				ON s.wAgentCodeIn = a.wAgentCodeIn
			
		SET @sKey = @sKey + 1 ;

	END
	--*/

	-- v2
	--/*
	;with cteAllAgent as (
		SELECT 
			tl.wAgentCodeIn, 
			asl.wAgentCodeIn as wLineAgentCodeIn 
		FROM #sTmpAllSubLevelList asl
		inner join #sAllAgentLst tl
			on asl.wLvlAgentCodeIn = tl.wAgentCodeIn 
		GROUP BY 
			tl.wAgentCodeIn, asl.wAgentCodeIn
	)
		INSERT INTO #sTempCreditDtlList
				(wAgentCodeIn, 
				wIOUTotalLineAmt, 
				wIOUExpiredLineAmt, 
				wIOUUTotalLineAmt, 
				wIOUUExpiredLineAmt,
				wIOUForeignTotalLineAmt,
				wFreezeLineAmt,
				wIOUForeignExpiredLineAmt,
				wIOUYellowTotalLineAmt,
				wIOUYellowExpiredLineAmt,
				wIOULineAmt)
  				SELECT 
				a.wAgentCodeIn,
				-- J 己簽額(連下線) wIOUTotalLineAmt
				SUM(case when s.wIsNormalM = 'Y' AND s.wIsFreeze = 'N' AND s.wIOUType = 'IOU' AND s.wTranType = 'SO' then s.wOutstanding else 0 end) AS wIOUTotalLineAmt,
				-- L 己過期(連下線) wIOUExpiredLineAmt
				SUM(case when ((ISNULL(s.wCreditDay,0)) - (ISNULL(s.wDaysPassed,0))) < 0 AND s.wIsNormalM = 'Y' AND s.wIsFreeze = 'N' AND s.wIOUType = 'IOU' AND s.wTranType = 'SO' then s.wOutstanding else 0 end) AS wIOUExpiredLineAmt, 
				-- P  己簽額(連下線) U簽額 wIOUUTotalLineAmt
				SUM(case when s.wIsNormalM = 'Y' AND s.wIsFreeze = 'N' AND s.wIOUType = 'IOU' AND s.wTranType <> 'SO' then s.wOutstanding else 0 end) AS wIOUUTotalLineAmt, 
				-- R 己過期(連下線) U簽額  wIOUUExpiredLineAmt
				SUM(case when ((ISNULL(s.wCreditDay,0)) - (ISNULL(s.wDaysPassed,0))) < 0 AND s.wIsNormalM = 'Y' AND s.wIsFreeze = 'N' AND s.wIOUType = 'IOU' AND s.wTranType <> 'SO' then s.wOutstanding else 0 end) AS wIOUUExpiredLineAmt,  
				-- AB 己簽額(連下線) wIOUForeignTotalLineAmt
				SUM(case when s.wIsNormalM = 'N' AND s.wIsFreeze = 'N' AND s.wIOUType = 'FIOU' then s.wOutstanding else 0 end) AS wIOUUExpiredLineAmt,
				-- X 凍結(連下線) wFreezeLineAmt
				SUM(case when s.wIsFreeze = 'Y' then s.wOutstanding else 0 end) AS wFreezeLineAmt,
				-- AD 己過期(連下線) wIOUForeignExpiredLineAmt
				SUM(case when ((ISNULL(s.wCreditDay,0)) - (ISNULL(s.wDaysPassed,0))) < 0 AND s.wIsNormalM = 'N' AND s.wIsFreeze = 'N' AND s.wIOUType = 'FIOU' then s.wOutstanding else 0 end) AS wIOUForeignExpiredLineAmt,
				-- AH 己簽額(連下線) 營運 	wIOUYellowTotalLineAmt
				SUM(case when s.wIsNormalM = 'N' AND s.wIsFreeze = 'N' AND s.wIOUType = 'YIOU' then s.wOutstanding else 0 end) AS wIOUYellowTotalLineAmt,
				-- AJ 己過期(連下線) 營運	wIOUYellowExpiredLineAmt
				SUM(case when ((ISNULL(s.wCreditDay,0)) - (ISNULL(s.wDaysPassed,0))) < 0 AND s.wIsNormalM = 'N' AND s.wIsFreeze = 'N' AND s.wIOUType = 'YIOU' then s.wOutstanding else 0 end) AS wIOUYellowExpiredLineAmt,
				-- wIOULineAmt  用於統計 Y 消費信用額  wExpCreditAmt	
				SUM(case when ((ISNULL(s.wCreditDay,0)) - (ISNULL(s.wDaysPassed,0))) >= 0 AND s.wIsNormalM = 'Y' AND s.wIsFreeze = 'N' AND s.wIOUType = 'IOU' AND s.wTranType = 'SO' then s.wOutstanding else 0 end) AS wIOULineAmt
			FROM #sTempCreditIOU AS s   
			INNER JOIN cteAllAgent AS a 
				ON s.wAgentCodeIn = a.wLineAgentCodeIn
			group by
				a.wAgentCodeIn--, s.wIsNormalM, s.wIsFreeze, s.wIOUType, s.wTranType
	--*/

	--Group
	INSERT INTO #sRtnCreditDtlList(
			wAgentCodeIn,
			wIOUTotalAmt,
			wIOUTotalLineAmt,
			wIOUExpiredAmt,
			wIOUExpiredLineAmt,
			wIOUDayPass,
			wIOUUTotalAmt,
			wIOUUTotalLineAmt,
			wIOUUExpiredAmt,
			wIOUUExpiredLineAmt,
			wIOUUDayPass,
			wIOUCashTotalLineAmt,
			wFreezeAmt,
			wFreezeLineAmt,
			--wExpCreditAmt,
			wIOUForeignTotalAmt,
			wIOUForeignTotalLineAmt,
			wIOUForeignExpiredAmt,
			wIOUForeignExpiredLineAmt,
			wForeignIOUDayPass,
			wIOUYellowTotalAmt,
			wIOUYellowTotalLineAmt,
			wIOUYellowExpiredAmt,
			wIOUYellowExpiredLineAmt,
			wIOUYellowDayPass,
			wIOULineAmt
			)
	SELECT wAgentCodeIn,
		SUM(ISNULL(wIOUTotalAmt,0)) AS wIOUTotalAmt,
			SUM(ISNULL(wIOUTotalLineAmt,0)) AS wIOUTotalLineAmt,
			SUM(ISNULL(wIOUExpiredAmt,0)) AS wIOUExpiredAmt,
			SUM(ISNULL(wIOUExpiredLineAmt,0)) AS wIOUExpiredLineAmt,
			MAX(wIOUDayPass) AS wIOUDayPass,
			SUM(ISNULL(wIOUUTotalAmt,0)) AS wIOUUTotalAmt,
			SUM(ISNULL(wIOUUTotalLineAmt,0)) AS wIOUUTotalLineAmt,
			SUM(ISNULL(wIOUUExpiredAmt,0)) AS wIOUUExpiredAmt,
			SUM(ISNULL(wIOUUExpiredLineAmt,0)) AS wIOUUExpiredLineAmt,
			MAX(wIOUUDayPass) AS wIOUUDayPass,
			SUM(ISNULL(wIOUCashTotalLineAmt,0)) AS wIOUCashTotalLineAmt,
			SUM(ISNULL(wFreezeAmt,0)) AS wFreezeAmt,
			SUM(ISNULL(wFreezeLineAmt,0)) AS wFreezeLineAmt,
			--SUM(ISNULL(wExpCreditAmt,0)) AS wExpCreditAmt,
			SUM(ISNULL(wIOUForeignTotalAmt,0)) AS wIOUForeignTotalAmt,
			SUM(ISNULL(wIOUForeignTotalLineAmt,0)) AS wIOUForeignTotalLineAmt,
			SUM(ISNULL(wIOUForeignExpiredAmt,0)) AS wIOUForeignExpiredAmt,
			SUM(ISNULL(wIOUForeignExpiredLineAmt,0)) AS wIOUForeignExpiredLineAmt,
			MAX(wForeignIOUDayPass) AS wForeignIOUDayPass ,
			SUM(ISNULL(wIOUYellowTotalAmt,0)) AS wIOUYellowTotalAmt,
			SUM(ISNULL(wIOUYellowTotalLineAmt,0)) AS wIOUYellowTotalLineAmt,
			SUM(ISNULL(wIOUYellowExpiredAmt,0)) AS wIOUYellowExpiredAmt,
			SUM(ISNULL(wIOUYellowExpiredLineAmt,0)) AS wIOUYellowExpiredLineAmt,
			MAX(wIOUYellowDayPass) AS wIOUYellowDayPass,
			SUM(ISNULL(wIOULineAmt,0)) AS wIOULineAmt
		FROM #sTempCreditDtlList
			GROUP BY wAgentCodeIn
	/**************End 3**************************************/

	  /*  1. 當沒有Marker的時候：股本ｘ５％ ＋ 當月未提取月息利息ｘ１００％ + 批額ｘ２％
                2. 當有Marker [已用月息轉碼]但沒有過期M的時候：股本ｘ５％＋批額ｘ２％+當月未提取月息利息ｘ１００％
                3. 當有過期M的時候: (批額＋股本＋月息存款－過期M-U可簽M)ｘ２％
                註明：批額包括Ｕ額＋營運額
       */
	--return 

	;with cteMonthlyInterest as (
		SELECT
			emi.wAgentCodeIn, 
			(SUM(emi.wConfrimInterestAmount) + SUM(isnull(emi.wConfrimPoint, 0.000))) / 10000 as wOutStandingMonthlyInterest
		FROM dbo.eMonthlyInterest AS emi
		inner join #sRtnSummaryList s
			on s.wAgentCodeIn = emi.wAgentCodeIn
		WHERE 
			emi.wStatus='A'
		group by 
			emi.wAgentCodeIn
	)
	INSERT INTO #sRtnAgentExpCreditAmt (wAgentCodeIn, wExpCreditAmt)
	select
		cmi.wAgentCodeIn,
		case when c.wURemark like '%PAUSE%' then
			0
		else 
			case when (ISNULL(d.wIOULineAmt, 0) + ISNULL(d.wIOUExpiredLineAmt, 0)) = 0 or 
					  (ISNULL(d.wIOULineAmt, 0) > 0 and ISNULL(d.wIOUExpiredLineAmt, 0) > 0) then
				(ISNULL(c.wCapitalAmt, 0) * 0.05) + ISNULL(cmi.wOutStandingMonthlyInterest, 0) + ((ISNULL(c.wNonGroupCreditAmt, 0) + ISNULL(c.wCreditCapitalAmt, 0) + ISNULL(c.wCreditAmtYellow, 0)) * 0.02)
			else 
				case when ISNULL(d.wIOUExpiredLineAmt, 0) > 0 then
					(ISNULL(c.wNonGroupCreditAmt, 0) + ISNULL(c.wCreditCapitalAmt, 0) + ISNULL(c.wCreditAmtYellow, 0) + ISNULL(c.wCapitalAmt, 0) + ISNULL(c.wMthInterestAmt, 0) 
					- ISNULL(d.wIOUExpiredLineAmt, 0) - ISNULL(d.wIOUUExpiredLineAmt, 0)) * 0.02
				else 
					0
				end
			end
		end
	from cteMonthlyInterest cmi
	left join #sRtnCreditList c
		on c.wAgentCodeIn = cmi.wAgentCodeIn
	left join #sRtnCreditDtlList d
		on d.wAgentCodeIn = cmi.wAgentCodeIn

	update #sRtnAgentExpCreditAmt set wExpCreditAmt = 0 where wExpCreditAmt < 0

    SELECT s.wAgentCode, s.wAgentCName,
			s.wStoreCashChip,
			s.wHoldChipAmt,
			s.wIOUPenalty,
			s.wIOUYPenalty,
			s.wIOUFPenalty,
			c.wCapitalAmt,
			c.wMthInterestAmt,
			c.wMasterCasinoCreditAmt,
			c.wNonGroupCreditAmt,
			c.wCreditCapitalAmt,
			wExpCreditAmt = ec.wExpCreditAmt,
			/* [dbo].[fnGetAgentExpCreditAmt](
			s.wAgentCodeIn,
			c.wURemark,
			d.wIOULineAmt,
			wIOUExpiredLineAmt,
			wCapitalAmt,
			wCreditCapitalAmt,
			wCreditAmtYellow,
			wNonGroupCreditAmt,
			wMthInterestAmt,
			wIOUUExpiredLineAmt), */
			s.wAgentCodeIn,
			d.wIOUTotalAmt,
			d.wIOUTotalLineAmt,
			d.wIOUExpiredAmt,
			d.wIOUExpiredLineAmt,
			d.wIOUDayPass,
			d.wIOUUTotalAmt,
			d.wIOUUTotalLineAmt,
			d.wIOUUExpiredAmt,
			d.wIOUUExpiredLineAmt,
			d.wIOUUDayPass,
			d.wIOUCashTotalLineAmt,
			d.wFreezeAmt,
			d.wFreezeLineAmt,
			--wExpCreditAmt,
			d.wIOUForeignTotalAmt,
			d.wIOUForeignTotalLineAmt,
			d.wIOUForeignExpiredAmt,
			d.wIOUForeignExpiredLineAmt,
			d.wForeignIOUDayPass,
			d.wIOUYellowTotalAmt,
			d.wIOUYellowTotalLineAmt,
			d.wIOUYellowExpiredAmt,
			d.wIOUYellowExpiredLineAmt,
			d.wIOUYellowDayPass,
			d.wIOULineAmt
		FROM #sRtnSummaryList AS  s 
		LEFT JOIN
			#sRtnCreditList AS c ON s.wAgentCodeIn = c.wAgentCodeIn 
		LEFT JOIN
			#sRtnCreditDtlList AS d ON s.wAgentCodeIn = d.wAgentCodeIn
		LEFT JOIN
			#sRtnAgentExpCreditAmt AS ec ON ec.wAgentCodeIn = c.wAgentCodeIn
		LEFT JOIN dbo.mAgent AS ma ON s.wAgentCodeIn = ma.wAgentCodeIn		--20170516 R#30577 加上wLineGrp處理
		WHERE @pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ma.wViewGrp = @pLineGrp	--20170516 R#30577 加上wLineGrp處理
		AND ma.wAgentCodeIn IS NOT NULL and (ma.wStatus='A' OR @pIncludeInactiveAccount='Y')
		ORDER BY s.wAgentCode;

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#sTmpAllSubLevelList') IS NOT NULL
		DROP TABLE #sTmpAllSubLevelList
	IF OBJECT_ID('TEMPDB..#sTmpSummaryList') IS NOT NULL
		DROP TABLE #sTmpSummaryList
	IF OBJECT_ID('TEMPDB..#sRtnSummaryList') IS NOT NULL
		DROP TABLE #sRtnSummaryList
	IF OBJECT_ID('TEMPDB..#sRtnCreditList') IS NOT NULL
		DROP TABLE #sRtnCreditList
	IF OBJECT_ID('TEMPDB..#sRtnCreditDtlList') IS NOT NULL
		DROP TABLE #sRtnCreditDtlList

	IF  OBJECT_ID('TEMPDB..#Rtn') IS NOT NULL
		DROP TABLE #Rtn
	IF  OBJECT_ID('TEMPDB..#RtnResult') IS NOT NULL
		DROP TABLE #RtnResult
	IF  OBJECT_ID('TEMPDB..#cTempDtlResult') IS NOT NULL
		DROP TABLE #cTempDtlResult	

	IF OBJECT_ID('TEMPDB..#sTempCreditDtlList') IS NOT NULL
		DROP TABLE #sTempCreditDtlList
	IF OBJECT_ID('TEMPDB..#sTempCreditIOU') IS NOT NULL
		DROP TABLE #sTempCreditIOU
	IF OBJECT_ID('TEMPDB..#sTempCreditSpIOU') IS NOT NULL
		DROP TABLE #sTempCreditSpIOU		--
	IF OBJECT_ID('TEMPDB..#sTempCreditFreeze') IS NOT NULL
		DROP TABLE #sTempCreditFreeze
	IF OBJECT_ID('TEMPDB..#sRtnAgentExpCreditAmt') IS NOT NULL
		DROP TABLE #sRtnAgentExpCreditAmt
	
	IF OBJECT_ID('TEMPDB..#sAllAgentLst') IS NOT NULL
		DROP TABLE #sAllAgentLst
	
END





GO
