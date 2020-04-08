SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	--exec [test].[GetTelebetTranList] '','','',30,'',753165,'2017-11-13','2019-11-15','','','',1,20,null
--	exec [test].[GetTelebetTranList] '','','',0,'',null,'2017-11-13','2019-11-15','','','',1,20,NULL
    
CREATE PROCEDURE [test].[GetTelebetTranList] (
	/*
	版面：電投-->電投記錄管理V3
	exec [spq].[GetTelebetTranList] '','','',30,'',753165,'2017-11-13','2019-11-15','','','',1,999,null
	exec [spq].[GetTelebetTranList] '','','',0,'',null,'2017-11-13','2019-11-15','','','',1,20,null

	2019-02-20  未Turn前的版本放到了 [test].[Org_GetTelebetTranList]
	*/
	@pCustCName AS NVARCHAR(30),
	@pTelbCustomerID AS VARCHAR(30),
	@pLocation VARCHAR(50),
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pAdmissionID BIGINT,
	@pFmDate DATETIME2(7),
	@pToDate DATETIME2(7),
	@pAgentCodeIn VARCHAR(14),
	@pSysStage VARCHAR(5),
	@pTelbTranVer INT,
	@pPageNum INT,
    @pPageSize INT,
	@pSort	AS VARCHAR(200) ='|CrtTimestamp_DESC|'
	
	)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	/*for demo	
	DECLARE @RtnTable AS TABLE (
		RowNum BIGINT,
		RowID	BIGINT	NOT NULL,
		CompNo	INT	NOT NULL,
		CageCodeIn	VARCHAR(14),
		CageDate	DATE,
		CageShift	CHAR(1),
		CrtTimestamp	DATETIME2,
		AgentCodeIn	VARCHAR(14),
		CustomerRID	BIGINT NOT NULL,
		TelbTranVer	INT,
		AdmissionID	BIGINT NOT NULL,
		CurrCode	VARCHAR(3),
		SysStatus	CHAR(1),
		SysStage	VARCHAR(5),
		UpdBy	BIGINT,
		UpdDT	DATETIME2,
		LastTelbTranDtlRid	BIGINT,
		ActionType	VARCHAR(20),
		AgentCode	NVARCHAR(20),
		AgentCName	NVARCHAR(50),
		AgentEName	NVARCHAR(40),
		CustCName	NVARCHAR(30),
		CustEName	NVARCHAR(40),
		TelbCustomerID	VARCHAR(30)	,
		AgentCode_Display	NVARCHAR(30),
		AgentCode_Old	NVARCHAR(20),
		CompCName	NVARCHAR(30),
		CageCName	NVARCHAR(30),
		UpdByCName	NVARCHAR(30),
		Amount	NUMERIC(18,4) NULL,
		AmountC	NUMERIC(18,4) NULL,
		AmountS	NUMERIC(18,4) NULL,
		AmountI	NUMERIC(18,4) NULL,
		AmountCI	NUMERIC(18,4) NULL,
		AmountMI	NUMERIC(18,4) NULL,
		TotCapital	NUMERIC(18,4) NOT NULL,
		CustCurTableBal	NUMERIC(18,4),
		TotFundOut	NUMERIC(18,4),
		TotRolling	NUMERIC(18,4),
		TotWinLoss	NUMERIC(18,4) NOT NULL,
		Ratio	NUMERIC(18,4),
		BPlayRefNo VARCHAR(30),
		CapitalType VARCHAR(15),
		CapLimit CHAR(1),
		RollSource VARCHAR(15),
		BPlayTranRid BIGINT,
		BPlayTranDtlRid BIGINT,
		IsShowBPlayTran VARCHAR(1),
		RecordCount	INT	
	)

	SELECT * FROM @RtnTable ;
	RETURN;
	--*/

	SET @pSort = CASE WHEN ISNULL(@pSort, '') = '' THEN '|CrtTimestamp_DESC|' ELSE @pSort END;
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	IF @pPageSize <= 0
          SET @pPageSize = 0
		
  --2019-02-20 turn sp 將下面這一部分移到之後再Join,不寫到temp table， 因爲這放到臨時Table的數據達百萬級別（200多萬）
		/*  
	SELECT mc.RowID
	INTO #sCustomerLst
	FROM RollsMary.dbo.mCustomer mc
	WHERE (
			@pCustCName = ''
			OR mc.wCustCName LIKE '%' + @pCustCName + '%'
			)
		AND (
			@pTelbCustomerID = ''
			OR mc.wTelbCustomerID LIKE '%' + @pTelbCustomerID + '%'
			OR mc.wTelbCustomerNumID LIKE '%' + @pTelbCustomerID + '%'
			)
		AND (
			@pAgentCodeIn = mc.wAgentCodeIn
			OR ISNULL(@pAgentCodeIn, '') = ''
			)
			*/

   --2019-02-20 Turn速度

	;WITH cteTelebetTranHdr AS (
		SELECT tt.RowID,
			tt.CompNo,
			tt.CageCodeIn,
			tt.CageDate,
			tt.CageShift,
			tt.CrtTimestamp,
			tt.AgentCodeIn,
			tt.CustomerRID,
			tt.TelbTranVer,
			tt.AdmissionID,
			tt.CurrCode,
			tt.SysStatus,
			tt.SysStage,
			tt.UpdBy,
			tt.UpdDT,
			tt.Ratio
		FROM dbo.TelebetTran tt
		INNER JOIN RollsMary.dbo.mCustomer  mc
			ON mc.RowID = tt.CustomerRID
		INNER JOIN RollsMary.dbo.mCompany mc2
			ON mc2.wCompNo = tt.CompNo
		WHERE (
			@pCustCName = ''
			OR mc.wCustCName LIKE '%' + @pCustCName + '%'
			)
		AND (
			@pTelbCustomerID = ''
			OR mc.wTelbCustomerID LIKE '%' + @pTelbCustomerID + '%'
			OR mc.wTelbCustomerNumID LIKE '%' + @pTelbCustomerID + '%'
			)
		AND (
			@pAgentCodeIn = mc.wAgentCodeIn
			OR ISNULL(@pAgentCodeIn, '') = ''
			) AND (
				tt.CompNo = @pCompNo
				OR ISNULL(@pCompNo, 0) = 0
				)
			AND (
				tt.CageCodeIn = @pCageCodeIn
				OR ISNULL(@pCageCodeIn, '') = ''
				)
			AND (
				tt.AdmissionID = @pAdmissionID
				OR ISNULL(@pAdmissionID, 0) = 0
				)
			AND (
				(
					@pFmDate IS NULL
					AND @pToDate IS NULL
					)
				OR tt.CrtTimestamp BETWEEN @pFmDate AND @pToDate
				)
			AND (
				@pAgentCodeIn = tt.AgentCodeIn
				OR ISNULL(@pAgentCodeIn, '') = ''
				)
			AND (
				mc2.wLocation = @pLocation
				OR ISNULL(@pLocation, '') = ''
				)
			AND (
				tt.SysStage = @pSysStage
				OR ISNULL(@pSysStage,'') = ''
				)
			AND (
				tt.TelbTranVer = @pTelbTranVer
				OR ISNULL(@pTelbTranVer,0) = 0
				)
			--AND @pTelbTranVer = ett.wTelbTranVer
	),cteTelebetTranDtl AS (
		SELECT ttd.AdmissionID,
			SUM(ttd.Amount) AS TotCapital,
			MAX(ttd.CrtTimestamp) AS CrtTimestamp
		FROM cteTelebetTranHdr ctth
		INNER JOIN dbo.TelebetTranDtl ttd
			ON ctth.AdmissionID = ttd.AdmissionID
				AND ttd.ActionType = 'FUND_IN'
		GROUP BY ttd.AdmissionID
	),
	--2019-02-20 turn sp 將下面這一部分移到Result之後再Join

	/*
	cteTelebetTranDtl_FundOutSuccess AS (
		SELECT ttd.AdmissionID,
			SUM(ttd.WithdrawalCapital) AS WithdrawalCapital,
			SUM(ttd.WithdrawalWin) AS WithdrawalWin
		FROM cteTelebetTranHdr ctth
		INNER JOIN dbo.TelebetTranDtl ttd
			ON ctth.AdmissionID = ttd.AdmissionID
				AND ttd.ActionType = 'FUND_OUT_SUCCESS'
		GROUP BY ttd.AdmissionID
	), cteTelbRollingAndWL AS (
		SELECT ctth.AdmissionID,
			SUM(ttco.WinLoss) AS wTotWinLoss
		FROM cteTelebetTranHdr ctth
		INNER JOIN dbo.TelebetTranCheckOut ttco
			ON ttco.AdmissionID = ctth.AdmissionID
		GROUP BY ctth.AdmissionID
	), 
	cteSessionLastAction AS (
		SELECT MAX(tgh.TranDateTime) AS TranDateTime, tgh.AdmissionID
		FROM dbo.TelebetGameHist tgh
		INNER JOIN cteTelebetTranHdr tth ON tth.AdmissionID = tgh.AdmissionID
		GROUP BY tgh.AdmissionID
	), cteBalAmount AS (
		SELECT tgh.AdmissionID, (tgh.CashChipBalAmt + tgh.NNChipBalAmt) AS BalAmt
		FROM dbo.TelebetGameHist tgh
		INNER JOIN cteSessionLastAction sac ON tgh.AdmissionID = sac.AdmissionID AND tgh.TranDateTime = sac.TranDateTime 
	), cteRollingSum AS (
		SELECT tgh.AdmissionID, SUM(tgh.NNChipAmt * -1) AS wWinLossAmt
		FROM dbo.TelebetGameHist tgh
		WHERE tgh.BetResult = 'L'
		GROUP BY tgh.AdmissionID
	), cteBPlayRefNo AS (  --2019-01-20 OP#19874 , R#55304電投記錄V3 B數單處理  
		SELECT tpt.AdmissionID,MIN(tpt.RefNo) AS RefNo
		FROM dbo.TelebetTranPlayTypeInfo tpt
		INNER JOIN cteTelebetTranHdr tth ON tth.AdmissionID = tpt.AdmissionID
		WHERE tpt.PlayType = 'BPLAY'
		GROUP BY tpt.AdmissionID

	), cteAllBPlayTran AS (
	   SELECT RowID, wRefNo, wCapLimit, wRollSource FROM RollsMary.dbo.eBPlayTran AS ebpt
	   UNION ALL
	   SELECT RowID, wRefNo, wCapLimit, wRollSource FROM RollsMary.arch.vwBPlayTran AS vbpt
     ),
	 cteAllBPlayTranDtl AS
     (
	   SELECT wSeqNo, wBPlayTranRID, wCapitalType, RowID FROM RollsMary.dbo.eBPlayTranDtl AS ebptd
	   UNION ALL
	   SELECT wSeqNo, wBPlayTranRID, wCapitalType, RowID FROM RollsMary.arch.vwBPlayTranDtl AS vbptd
     ),cteBPlayTran AS (
		SELECT ebpt.wRefNo, MAX(ebptd.wSeqNo) AS wLastSeqNo
		FROM cteAllBPlayTran ebpt
		INNER JOIN cteBPlayRefNo br
			ON br.RefNo = ebpt.wRefNo
		INNER JOIN cteAllBPlayTranDtl ebptd
			ON ebpt.RowID = ebptd.wBPlayTranRID
		GROUP BY ebpt.wRefNo
 
	), cteBPlayTranDtl AS (
		SELECT cbpt.wRefNo,
			ebpt.RowID AS wBPlayTranRid,
			ebptd.RowID AS wBPlayTranDtlRid
		FROM cteAllBPlayTran ebpt
		INNER JOIN cteBPlayTran cbpt
			ON cbpt.wRefNo = ebpt.wRefNo
		INNER JOIN cteAllBPlayTranDtl ebptd
			ON ebpt.RowID = ebptd.wBPlayTranRID
				AND ebptd.wSeqNo = cbpt.wLastSeqNo
	),
	*/
	 cteData AS (
		SELECT ctth.RowID,
			ctth.CompNo,
			ctth.CageCodeIn,
			ctth.CageDate,
			ctth.CageShift,
			ctth.CrtTimestamp,
			ctth.AgentCodeIn,
			ctth.CustomerRID,
			ctth.TelbTranVer,
			ctth.AdmissionID,
			ctth.CurrCode,
			ctth.SysStatus,
			ctth.SysStage,
			ctth.UpdBy,
			ctth.UpdDT,
			ttd.RowID AS LastTelbTranDtlRid,
			ttd.ActionType,
			ma.wAgentCode AS AgentCode,
			ma.wCName AS AgentCName,
			ma.wEName AS AgentEName,
			c.wCustCName AS CustCName,
			c.wCustEName AS CustEName,
			c.wTelbCustomerID AS TelbCustomerID,
			ma.wAgentCode_Display AS AgentCode_Display,
			ma.wAgentCode_Old AS AgentCode_Old,
			mc.wCName AS CompCName,
			mca.wCName AS CageCName,
			 --2019-02-20 turn sp 將這一部分移到Result之後再Join
			--mu.wCName AS UpdByCName,
			ttd.Amount,
			ttd.AmountC,
			ttd.AmountS,
			ttd.AmountI,
			ttd.AmountCI,
			ttd.AmountMI,
			(ISNULL(cttd.TotCapital, 0)) AS TotCapital,
			--2019-02-20 turn sp 將這一部分移到Result之後再Join
			--sla.BalAmt AS CustCurTableBal,  
			--(ISNULL(cttdfos.WithdrawalCapital,0) + ISNULL(cttdfos.WithdrawalWin,0)) AS TotFundOut,
			--2019-02-20 turn sp 將這一部分移到Result之後再Join
			--rs.wWinLossAmt AS TotRolling,  
			--ISNULL(ctrawl.wTotWinLoss, 0) AS TotWinLoss,
			ctth.Ratio
			--2019-02-20 turn sp 將下面這一部分移到Result之後再Join
			/*
			,
			bp.RefNo AS BPlayRefNo, --2019-01-20 OP#19874 , R#55304電投記錄V3 B數單處理  
			ebptd.wCapitalType AS CapitalType, 
			ebpt.wCapLimit AS CapLimit,
			ebpt.wRollSource AS RollSource,
			ISNULL(cbptd.wBPlayTranRid, 0) AS BPlayTranRid,
			ISNULL(cbptd.wBPlayTranDtlRid, 0) AS BPlayTranDtlRid,
			(CASE WHEN ctth.SysStage = '308' AND 
						ctth.TelbTranVer = 1 AND 
						bp.RefNo IS NOT NULL  
					THEN 'Y' ELSE 'N' END) AS IsShowBPlayTran --2019-01-20 OP#19874 , R#55304電投記錄V3 B數單處理  
			*/
		FROM cteTelebetTranHdr ctth 
		LEFT JOIN cteTelebetTranDtl cttd ON ctth.AdmissionID = cttd.AdmissionID
		--2019-02-20 turn sp 將下面這一部分移到Result之後再Join
		/*
		LEFT JOIN cteTelebetTranDtl_FundOutSuccess cttdfos ON cttdfos.AdmissionID = ctth.AdmissionID
		LEFT JOIN cteTelbRollingAndWL ctrawl ON ctrawl.AdmissionID = ctth.AdmissionID
		*/
		LEFT JOIN dbo.TelebetTranDtl ttd ON cttd.CrtTimestamp = ttd.CrtTimestamp AND ttd.AdmissionID = cttd.AdmissionID AND ttd.ActionType = 'FUND_IN'
		INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = ctth.CompNo
		INNER JOIN RollsMary.dbo.mCage mca ON ctth.CageCodeIn = mca.wCageCodeIn AND mca.wCompNo = mc.wCompNo
		INNER JOIN RollsMary.dbo.mAgent ma ON ctth.AgentCodeIn = ma.wAgentCodeIn
		INNER JOIN RollsMary.dbo.mCustomer c ON c.RowID = ctth.CustomerRID
		--2019-02-20 turn sp 將這一部分移到Result之後再Join
		/*
		LEFT JOIN RollsMary.dbo.mUsr mu ON ctth.UpdBy = mu.RowID
		LEFT JOIN cteRollingSum rs ON rs.AdmissionID = ctth.AdmissionID
		LEFT JOIN cteBalAmount sla ON sla.AdmissionID = ctth.AdmissionID
		LEFT JOIN cteBPlayRefNo bp ON bp.AdmissionID = ctth.AdmissionID
		LEFT JOIN cteAllBPlayTran ebpt ON ebpt.wRefNo = bp.RefNo
		LEFT JOIN cteAllBPlayTranDtl ebptd
			ON ebpt.RowID = ebptd.wBPlayTranRID
				AND ebptd.wSeqNo = 1
		LEFT JOIN cteBPlayTranDtl cbptd
			ON cbptd.wRefNo = ebpt.wRefNo
		*/
		WHERE 
			(ctth.SysStage = @pSysStage
				OR ISNULL(@pSysStage,'') = ''
				)
		
	),cteCnt AS ( SELECT   COUNT(cd.RowID) AS RecordCount
               FROM     cteData cd
             )
		SELECT RowNum= ROW_NUMBER() OVER (ORDER BY
			CASE WHEN CHARINDEX('|CrtTimestamp_DESC|',@pSort) = 1
			THEN CrtTimestamp
			END DESC,
			CASE WHEN CHARINDEX('|CrtTimestamp|',@pSort)  = 1
			THEN CrtTimestamp
			END,
			CASE WHEN CHARINDEX('|AgentCode_Display_DESC|',@pSort) = 1
			THEN AgentCode_Display
			END DESC,
			CASE WHEN CHARINDEX('|AgentCode_Display|',@pSort)  = 1
			THEN AgentCode_Display
			END,
			CASE WHEN CHARINDEX('|TelbCustomerID_DESC|',@pSort) = 1
			THEN TelbCustomerID
			END DESC,
			CASE WHEN CHARINDEX('|TelbCustomerID|',@pSort)  = 1
			THEN TelbCustomerID
			END,
			CASE WHEN CHARINDEX('|Ratio_DESC|',@pSort) = 1
			THEN Ratio
			END DESC,
			CASE WHEN CHARINDEX('|Ratio|',@pSort)  = 1
			THEN Ratio
			END,
			CASE WHEN CHARINDEX('|AdmissionID_DESC|',@pSort) = 1
			THEN AdmissionID
			END DESC,
			CASE WHEN CHARINDEX('|AdmissionID|',@pSort)  = 1
			THEN AdmissionID
			END,
			CASE WHEN CHARINDEX('|UpdDT_DESC|',@pSort)  = 1
			THEN UpdDT
			END DESC,
			CASE WHEN CHARINDEX('|UpdDT|',@pSort)  = 1
			THEN UpdDT
			END	
			),cd.*,cc.RecordCount 
			INTO #TelebetTranResult
			FROM
				cteData cd,
				cteCnt cc
			ORDER BY RowNum
			OFFSET @pPageSize * (@pPageNum - 1) ROWS
			FETCH NEXT @pPageSize ROWS ONLY    
			OPTION (RECOMPILE);

	--2019-02-20 turn sp 將上面comment的部分移到Result之後再Join
	;WITH cteRollingSum AS (
		SELECT tgh.AdmissionID, SUM(tgh.NNChipAmt * -1) AS wWinLossAmt
		FROM dbo.TelebetGameHist tgh
		WHERE tgh.BetResult = 'L'
		GROUP BY tgh.AdmissionID
	)
	,cteTelebetTranDtl_FundOutSuccess AS (
		SELECT ttd.AdmissionID,
			SUM(ttd.WithdrawalCapital) AS WithdrawalCapital,
			SUM(ttd.WithdrawalWin) AS WithdrawalWin
		FROM #TelebetTranResult ctth
		INNER JOIN dbo.TelebetTranDtl ttd
			ON ctth.AdmissionID = ttd.AdmissionID
				AND ttd.ActionType = 'FUND_OUT_SUCCESS'
		GROUP BY ttd.AdmissionID
	), cteTelbRollingAndWL AS (
		SELECT ctth.AdmissionID,
			SUM(ttco.WinLoss) AS wTotWinLoss
		FROM #TelebetTranResult ctth
		INNER JOIN dbo.TelebetTranCheckOut ttco
			ON ttco.AdmissionID = ctth.AdmissionID
		GROUP BY ctth.AdmissionID
	), 
	cteSessionLastAction AS (
		SELECT MAX(tgh.TranDateTime) AS TranDateTime, tgh.AdmissionID
		FROM dbo.TelebetGameHist tgh
		INNER JOIN #TelebetTranResult tth ON tth.AdmissionID = tgh.AdmissionID
		GROUP BY tgh.AdmissionID
	), cteBalAmount AS (
		SELECT tgh.AdmissionID, (tgh.CashChipBalAmt + tgh.NNChipBalAmt) AS BalAmt
		FROM dbo.TelebetGameHist tgh
		INNER JOIN cteSessionLastAction sac ON tgh.AdmissionID = sac.AdmissionID AND tgh.TranDateTime = sac.TranDateTime 
	), cteBPlayRefNo AS (  --2019-01-20 OP#19874 , R#55304電投記錄V3 B數單處理  
		SELECT tpt.AdmissionID,MIN(tpt.RefNo) AS RefNo
		FROM dbo.TelebetTranPlayTypeInfo tpt
		INNER JOIN #TelebetTranResult tth ON tth.AdmissionID = tpt.AdmissionID
		WHERE tpt.PlayType = 'BPLAY'
		GROUP BY tpt.AdmissionID

	), cteAllBPlayTran AS (
	   SELECT RowID, wRefNo, wCapLimit, wRollSource FROM RollsMary.dbo.eBPlayTran AS ebpt
	   UNION ALL
	   SELECT RowID, wRefNo, wCapLimit, wRollSource FROM RollsMary.arch.vwBPlayTran AS vbpt
     ),
	 cteAllBPlayTranDtl AS
     (
	   SELECT wSeqNo, wBPlayTranRID, wCapitalType, RowID FROM RollsMary.dbo.eBPlayTranDtl AS ebptd
	   UNION ALL
	   SELECT wSeqNo, wBPlayTranRID, wCapitalType, RowID FROM RollsMary.arch.vwBPlayTranDtl AS vbptd
     ),cteBPlayTran AS (
		SELECT ebpt.wRefNo, MAX(ebptd.wSeqNo) AS wLastSeqNo
		FROM cteAllBPlayTran ebpt
		INNER JOIN cteBPlayRefNo br
			ON br.RefNo = ebpt.wRefNo
		INNER JOIN cteAllBPlayTranDtl ebptd
			ON ebpt.RowID = ebptd.wBPlayTranRID
		GROUP BY ebpt.wRefNo
 
	), cteBPlayTranDtl AS (
		SELECT cbpt.wRefNo,
			ebpt.RowID AS wBPlayTranRid,
			ebptd.RowID AS wBPlayTranDtlRid
		FROM cteAllBPlayTran ebpt
		INNER JOIN cteBPlayTran cbpt
			ON cbpt.wRefNo = ebpt.wRefNo
		INNER JOIN cteAllBPlayTranDtl ebptd
			ON ebpt.RowID = ebptd.wBPlayTranRID
				AND ebptd.wSeqNo = cbpt.wLastSeqNo
	)
	SELECT ctth.*,
		mu.wCName AS UpdByCName,
		(ISNULL(cttdfos.WithdrawalCapital,0) + ISNULL(cttdfos.WithdrawalWin,0)) AS TotFundOut,
		ISNULL(ctrawl.wTotWinLoss, 0) AS TotWinLoss,
		rs.wWinLossAmt AS TotRolling,
		sla.BalAmt AS CustCurTableBal,
		bp.RefNo AS BPlayRefNo, --2019-01-20 OP#19874 , R#55304電投記錄V3 B數單處理  
			ebptd.wCapitalType AS CapitalType, 
			ebpt.wCapLimit AS CapLimit,
			ebpt.wRollSource AS RollSource,
			ISNULL(cbptd.wBPlayTranRid, 0) AS BPlayTranRid,
			ISNULL(cbptd.wBPlayTranDtlRid, 0) AS BPlayTranDtlRid,
			(CASE WHEN ctth.SysStage = '308' AND 
						ctth.TelbTranVer = 1 AND 
						bp.RefNo IS NOT NULL  
					THEN 'Y' ELSE 'N' END) AS IsShowBPlayTran --2019-01-20 OP#19874 , R#55304電投記錄V3 B數單處理  
	   FROM 
		#TelebetTranResult AS ctth 
		LEFT JOIN cteTelebetTranDtl_FundOutSuccess cttdfos ON cttdfos.AdmissionID = ctth.AdmissionID
		LEFT JOIN cteTelbRollingAndWL ctrawl ON ctrawl.AdmissionID = ctth.AdmissionID
		LEFT JOIN RollsMary.dbo.mUsr mu ON ctth.UpdBy = mu.RowID
		LEFT JOIN cteRollingSum rs ON rs.AdmissionID = ctth.AdmissionID
		LEFT JOIN cteBalAmount sla ON sla.AdmissionID = ctth.AdmissionID
		LEFT JOIN cteBPlayRefNo bp ON bp.AdmissionID = ctth.AdmissionID
		LEFT JOIN cteAllBPlayTran ebpt ON ebpt.wRefNo = bp.RefNo
		LEFT JOIN cteAllBPlayTranDtl ebptd
			ON ebpt.RowID = ebptd.wBPlayTranRID
				AND ebptd.wSeqNo = 1
		LEFT JOIN cteBPlayTranDtl cbptd
			ON cbptd.wRefNo = ebpt.wRefNo
		ORDER BY ctth.RowNum;

	

    IF OBJECT_ID('tempdb..#sCustomerLst') IS NOT NULL
	   DROP TABLE #sCustomerLst;
	 IF OBJECT_ID('tempdb..#TelebetTranResult') IS NOT NULL
	   DROP TABLE #TelebetTranResult;
END









GO
