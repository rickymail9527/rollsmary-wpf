SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditControlCustWinLossTranList]
(
	/*		
		版面: 信貸 - 業績紀錄 - 最近輸贏數

		exec spq.GetCreditControlCustWinLossTranList '1000031235', '', '2019-02-10 15:18:07.8949686', '2019-08-30 15:18:07.8949686', '', '', 'N' , 1 ,20

	*/
	
	 @pAgentCodeIn VARCHAR(14) ,
     @pLineGrp AS NVARCHAR(10) ,
     @pStartDate AS DATETIME2(7) ,
     @pEndDate AS DATETIME2(7) ,
     @pPlayType AS VARCHAR(10) ,
     @pChipType AS VARCHAR(1) ,
	 @pIncludeDownLine CHAR(1),
	 @pPageNum INT,
	 @pPageSize INT 
	
)
AS
BEGIN
	SET NOCOUNT ON	

	
	DECLARE 	
	@sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
    @sLineGrp AS NVARCHAR(10) = @pLineGrp,
    @sStartDate AS DATETIME2(7) = @pStartDate,
    @sEndDate AS DATETIME2(7) = @pEndDate,
    @sPlayType AS VARCHAR(10) = @pPlayType,
    @sChipType AS VARCHAR(1) = @pChipType,
	@sIncludeDownLine CHAR(1) = @pIncludeDownLine,
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;
	

	/*
    DECLARE @sRtnLst TABLE
    (
    	RowID						BIGINT,
		CompNo						INT,
		CageCodeIn					VARCHAR(14),
		CompCName					NVARCHAR(30),
		AgentCodeIn					VARCHAR(14),
		CustCName					nvarchar(30),
		CapitalRemark				nvarchar(1000),
		LeaveRemark					nvarchar(200),
		CheckInDT					DATETIME2(7),
		CheckoutDT					DATETIME2(7),
		WinLoss						NUMERIC (18,4),
		CurrCode					VARCHAR(3),
		WinLossHKD					NUMERIC (18,4),
		PlayType					varchar(10),
		Remark						NVARCHAR(500),
		RecordCount					INT
  
	);
	SELECT * FROM @sRtnLst return
	--*/
	
	CREATE TABLE #sAgentLvl(
		wAgentCodeIn  VARCHAR(14)
	)

	CREATE TABLE #sTmpResult (
	RowID						BIGINT,
	CompNo						INT,
	CageCodeIn					VARCHAR(14),
	CompCName					NVARCHAR(30),
	AgentCodeIn					VARCHAR(14),
	CustCName					nvarchar(30),
	CapitalRemark				nvarchar(1000),
	LeaveRemark					nvarchar(200),
	CheckInDT					DATETIME2(7),
	CheckoutDT					DATETIME2(7),
	WinLoss						NUMERIC (18,4),
	CurrCode					VARCHAR(3),
	WinLossHKD					NUMERIC (18,4),
	PlayType					varchar(10),
	FxRate						NUMERIC (18,4),
	Remark						NVARCHAR(500)
	
	)

	DECLARE @sDefaultMainCompNo AS INT
	Declare @sYearMth AS VARCHAR(6)

	SET @sDefaultMainCompNo = RollsMary.dbo.fnGetMainCompNo(0, '')
	SELECT @sYearMth = RollsMary.dbo.fnGetNowPeriodYearMonth(@sDefaultMainCompNo);

	IF (@sIncludeDownLine = 'Y') BEGIN
		INSERT INTO #sAgentLvl ( 
		wAgentCodeIn
		)
		SELECT mal.wAgentCodeIn
		FROM  RollsMary.dbo.mAgentLevel mal
		WHERE    mal.wLvlAgentCodeIn = @pAgentCodeIn			
                AND ( mal.wEffectYearMth <= @sYearMth
                AND ( mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @sYearMth))
	END
	ELSE BEGIN
		INSERT INTO #sAgentLvl
		SELECT @sAgentCodeIn
	END

	INSERT INTO #sTmpResult ( RowID ,
	                          CompNo ,
	                          CageCodeIn ,
	                          CompCName ,
	                          AgentCodeIn ,
	                          CustCName ,
	                          CapitalRemark ,
	                          LeaveRemark ,
	                          CheckInDT ,
	                          CheckoutDT ,
	                          WinLoss ,
	                          CurrCode ,
	                          WinLossHKD ,
	                          PlayType ,
	                          FxRate,
							  Remark )
	SELECT pt.RowID ,
           pt.CompNo ,
           pt.CageCodeIn , 
		   mc.wCName,
		   ert.wAgentCodeIn,
		   ISNULL(ma.wCName, ISNULL(ct.CustName,ptc.CustName)),  
		   '',
		   '',
		   pt.CheckInDT,
		   pt.CheckOutDT,
           0,
           pt.CurrCode ,
           0,
           pt.PlayType ,
           pt.FxRate ,
		   pt.Remark		   
		   FROM dbo.PitTran pt	  
		   INNER JOIN Rollsmary.dbo.mCompany mc ON mc.wCompNo = pt.CompNo
		   LEFT JOIN RollsMary.dbo.eRollTran ert ON ert.wTranNo = pt.RollTranNo	   
		   LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = ert.wAgentCodeIn
		   INNER JOIN #sAgentLvl sal ON sal.wAgentCodeIn = ert.wAgentCodeIn 
		   LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON 
		   --(ptc.CustType IN ('CUST','WALKIN') AND ptc.PitTranRID=pt.RowID AND pt.AgentType='AGENT')
		   --OR (ptc.PitTranRID=pt.RowID AND pt.AgentType='GAMBLERS')		
		   ( ptc.PitTranRID=pt.RowID AND ptc.IsCust = 'Y')
		   LEFT JOIN dbo.Customer ct ON ptc.ReferRID = ct.RowID AND ptc.CustType = 'CUST'
		   LEFT JOIN RollsMary.dbo.mAgent AS ma2 ON ptc.ReferRID = ma2.RowID AND ptc.CustType IN ('OWNER','AUTH','BOSS')
		   WHERE pt.RecStatus <> 'D'
		   AND pt.PitDate >= ISNULL(@sStartDate, '1900-01-01')
		   AND pt.PitDate <= ISNULL(@sEndDate, '2099-12-31')
		   AND (pt.PlayType = @pPlayType OR @pPlayType = '')
		   AND ( @pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ma.wViewGrp = @pLineGrp)
		   AND ( @pChipType = '' 
		   OR ( @pChipType = 'A' AND ISNULL(ert.wShowType, '') IN ('', 'BX', 'E' ))
           OR ( @pChipType = 'B' AND ISNULL(ert.wShowType, '') IN ('B','BG', 'BE' )))


		
	
		;WITH ctePitTranCapitalAmt AS (
					SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
					FROM  dbo.PitTranCapital  ptc 
					INNER JOIN #sTmpResult st ON st.RowID = ptc.PitTranRID
					WHERE ptc.RecType='Capital'AND ptc.RecStatus='A'
					GROUP BY ptc.PitTranRID
				 ),
		ctePitTranLevelAmt AS (
					SELECT ptc.PitTranRID,SUM(ptc.amt) AS LeaveAmt   
					FROM  dbo.PitTranCapital  ptc 
					INNER JOIN #sTmpResult st ON st.RowID = ptc.PitTranRID
					WHERE ptc.RecType='Leave' AND ptc.RecStatus='A'
					GROUP BY ptc.PitTranRID
				 ),
		cteCapitalRemark AS (
				SELECT PitTranRID AS PitTranRID,
                       wCapitalRemark AS CapitalRemark,
                       wLeaveRemark  AS LeaveRemark
				FROM SUNERP.dbo.fnGetPitTranCapitalDisplayListbyXml(CAST((SELECT DISTINCT RowID FROM #sTmpResult FOR XML PATH('XML'))AS XML) )		
			)		
		UPDATE st 
		SET st.CapitalRemark = ISNULL(cptca.CapitalRemark, '') ,
			st.LeaveRemark = ISNULL(cptca.LeaveRemark, ''),
			st.WinLoss = (ISNULL(cpla.LeaveAmt,0)- ISNULL(cpca.CapitalAmt,0)),
			st.WinLossHKD = (ISNULL(cpla.LeaveAmt,0) - ISNULL(cpca.CapitalAmt,0)) * ISNULL(st.FxRate, 1)
		FROM #sTmpResult st
		LEFT JOIN cteCapitalRemark cptca 
		ON st.RowID = cptca.PitTranRID
		LEFT JOIN ctePitTranCapitalAmt cpca 
		ON st.RowID = cpca.PitTranRID
		LEFT JOIN ctePitTranLevelAmt cpla 
		ON st.RowID = cpla.PitTranRID
		
		;WITH tResult AS (
		SELECT RowID ,
               CompNo ,
               CageCodeIn ,
               CompCName ,
               AgentCodeIn ,
               CustCName ,
               CapitalRemark ,
               LeaveRemark ,
               CheckInDT ,
               CheckoutDT ,
               WinLoss ,
               CurrCode ,
               WinLossHKD ,
               PlayType ,
			   Remark
			   FROM #sTmpResult
		 -- ORDER BY CheckInDT DESC
		 ), tCount AS (
			SELECT COUNT(*) AS RecordCount FROM tResult
		)
		SELECT 
			tr.RowID,
			tr.CompNo,
			tr.CageCodeIn,
			tr.CompCName,
			tr.AgentCodeIn,
			tr.CustCName,
			tr.CapitalRemark,
			tr.LeaveRemark,
			tr.CheckInDT,
			tr.CheckoutDT,
			tr.WinLoss,
			tr.CurrCode,
			tr.WinLossHKD,
			tr.PlayType,
			tr.Remark,
			RecordCount
		FROM tResult tr, tCount tcnt
		ORDER BY CheckInDT DESC
		OFFSET @sPageSize * (@sPageNum - 1) ROWS

		FETCH NEXT @sPageSize ROWS ONLY

	IF OBJECT_ID('tempdb..#sAgentLvl') IS NOT NULL
		DROP TABLE #sAgentLvl
	IF OBJECT_ID('tempdb..#sTmpResult') IS NOT NULL
		DROP TABLE #sTmpResult
		
		
		
END
GO
