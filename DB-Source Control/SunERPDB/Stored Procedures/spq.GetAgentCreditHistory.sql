SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentCreditHistory]
/*
	Description:
	************
	(批額資料 - 長期批額＋3個月臨時批額記錄)
	This SP is used to get the credit history of an Agent from dbo.eCreditTran and dbo.eCreditTranPreset 

	Remarks: 
	********
	reference SP: [RollsMary].[spq].[GetMDCreditHistory] 


	----------------------------
	首次 睇 IsFirst
	CreditAmtHKD 信貸額
	CreditCapitalAmtHKD   臨時公司簽額 / U可簽額
		- URemark = 'CIOU' -> 臨時公司簽額
	CapitalAmtHKD 股本
	ForeignCapitalAmtHKD 海外股本
	MasterCasinoCreditAmtHKD 娛樂場額
	MthInterestAmtHKD 月息
	CreditCapitalPresetAmtHKD 臨時額

	e.g.: 
	信貸額: 1,792公司簽額臨時: -1,735股本: 12,269娛樂場額: -100月息: 26臨時額: 300
	信貸額: 1,784U可簽額: -2,914股本: 12,269娛樂場額: -100月息: 26


	Example Execution:
	******************
	EXEC [spq].[GetAgentCreditHistory] '1000010180', '201910' , 1 , 10

	*/
    @pAgentCodeIn  VARCHAR(14),
    @pYearMth	   VARCHAR(6),
	@pPageNum INT,
	@pPageSize INT

AS
BEGIN
     SET NOCOUNT ON;


	DECLARE 
		@sAgentCodeIn varchar(14) = @pAgentCodeIn,
		@sYearMth		VARCHAR(6) = @pYearMth,
		@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
		@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;
	/*
	DECLARE @sResult TABLE
	(
		CreditTranRID				BIGINT,
		CreditTranType				VARCHAR(10),
		TotalAmtHKD					NUMERIC(18,4),
		TotalAmtDiffHKD				NUMERIC(18,4),
		CreditAmtHKD				NUMERIC(18,4),
		CreditCapitalAmtHKD			NUMERIC(18,4),
		CapitalAmtHKD				NUMERIC(18,4),
		ForeignCapitalAmtHKD		NUMERIC(18,4),
		MasterCasinoCreditAmtHKD	NUMERIC(18,4),
		MthInterestAmtHKD			NUMERIC(18,4),
		CreditCapitalPresetAmtHKD	NUMERIC(18,4),
		CurrCode					VARCHAR(3),
		CurrCName					NVARCHAR(20),
		CreateDate					DATE,
		CurDateTime					DATETIME2(7),
		URemark						VARCHAR(20),  -- NULL
		CreditStartDate				DATE,
		CreditEndDate				DATE,
		Period_Mth					INT,
		CreditIncreaseCnt			INT,
		CreditDecreaseCnt			INT,
		CreditPresetCnt				INT,
		StopMCnt					INT,
		IsFirst						CHAR(1),
		AgentCreateDT				DATETIME2(7),
		AppointmentContent			nvarchar(2000),
		CreditTranRemark			NVARCHAR(500)
	);
	SELECT * from @sResult RETURN;

	*/

	;WITH cteData AS
    (
	   SELECT
		  ect.RowID AS CreditTranRID,
		  ect.wCompNo,
		  ect.wCageCodeIn,
		  ect.wType,
		  ISNULL(ect.wCreditAmt, 0) + ISNULL(ect.wCreditCapitalAmt, 0) + ISNULL(ect.wCapitalAmt, 0) + ISNULL(ect.wForeignCapitalAmt, 0) + ISNULL(ect.wMasterCasinoCreditAmt, 0)
		  + ISNULL(ect.wMthInterestAmt, 0) AS wTotalAmt,
		  ISNULL(ect.wCreditAmtDiff, 0) + ISNULL(ect.wCreditCapitalAmtDiff, 0) + ISNULL(ect.wCapitalAmtDiff, 0) + ISNULL(ect.wForeignCapitalAmtDiff, 0) + ISNULL(ect.wMasterCasinoCreditAmtDiff, 0)
		  + ISNULL(ect.wMthInterestAmtDiff, 0) AS wTotalAmtDiff,
		  ISNULL(ect.wCreditAmt, 0) AS wCreditAmt,
		  ISNULL(ect.wCreditCapitalAmt, 0) - ISNULL(ectp.wCreditCapitalAmt, 0) AS wCreditCapitalAmt,
		  ISNULL(ect.wCapitalAmt, 0) AS wCapitalAmt,
		  ISNULL(ect.wForeignCapitalAmt, 0) AS wForeignCapitalAmt,
		  ISNULL(ect.wMasterCasinoCreditAmt, 0) AS wMasterCasinoCreditAmt,
		  ISNULL(ect.wMthInterestAmt, 0) AS wMthInterestAmt,
		  ISNULL(ectp.wCreditCapitalAmt, 0) AS wCreditCapitalPresetAmt,
		  ect.wCurrCode,
		  ect.wCreateDate,
		  ect.wCurDateTime,
		  ect.wURemark,
		  ISNULL(ectp.wCreditStartDate, ect.wCreateDate) AS wCreditStartDate,
		  ectp.wCreditEndDate AS wCreditEndDate
	   FROM RollsMary.dbo.eCreditTran AS ect
	   LEFT JOIN RollsMary.dbo.eCreditTranPreset AS ectp ON ectp.wCreditTranRefRID = ect.RowID
	   WHERE ect.wAgentCodeIn = @sAgentCodeIn
    ),
	cteOtherData AS
    (
	   SELECT
		  DATEDIFF(MONTH, MIN(d.wCreditStartDate), dbo.fnUTC8Now()) AS wPeriod_Mth,
		  COUNT(IIF(d.wTotalAmtDiff > 0, 1, NULL)) AS wCreditIncreaseCnt,
		  COUNT(IIF(d.wTotalAmtDiff < 0, 1, NULL)) AS wCreditDecreaseCnt,
		  COUNT(IIF(d.wCreditCapitalPresetAmt > 0, 1, NULL)) AS wCreditPresetCnt,
		  COUNT(IIF(d.wURemark LIKE '%PAUSE%', 1, NULL)) AS wStopMCnt
	   FROM cteData AS d
    ),
	cteTmpResult AS
    (
	   SELECT
		  ROW_NUMBER() OVER (PARTITION BY d.wCurrCode ORDER BY d.wCreditStartDate, d.wCurDateTime) AS RN,
		  d.CreditTranRID,
		  d.wCompNo,
		  d.wCageCodeIn,
		  d.wType,
		  CAST(d.wTotalAmt * fgcla.wFxRate AS NUMERIC(18, 4)) AS wTotalAmtHKD,
		  CAST(d.wTotalAmtDiff * fgcla.wFxRate AS NUMERIC(18, 4)) AS wTotalAmtDiffHKD,
		  CAST(d.wCreditAmt * fgcla.wFxRate AS NUMERIC(18, 4)) AS wCreditAmtHKD,
		  CAST(d.wCreditCapitalAmt * fgcla.wFxRate AS NUMERIC(18, 4)) AS wCreditCapitalAmtHKD,
		  CAST(d.wCapitalAmt * fgcla.wFxRate AS NUMERIC(18, 4)) AS wCapitalAmtHKD,
		  CAST(d.wForeignCapitalAmt * fgcla.wFxRate AS NUMERIC(18, 4)) AS wForeignCapitalAmtHKD,
		  CAST(d.wMasterCasinoCreditAmt * fgcla.wFxRate AS NUMERIC(18, 4)) AS wMasterCasinoCreditAmtHKD,
		  CAST(d.wMthInterestAmt * fgcla.wFxRate AS NUMERIC(18, 4)) AS wMthInterestAmtHKD,
		  CAST(d.wCreditCapitalPresetAmt * fgcla.wFxRate AS NUMERIC(18, 4)) AS wCreditCapitalPresetAmtHKD,
		  d.wCurrCode,
		  d.wCreateDate,
		  d.wCurDateTime,
		  d.wURemark,
		  d.wCreditStartDate,
		  d.wCreditEndDate,
		  od.wPeriod_Mth,
		  od.wCreditIncreaseCnt,
		  od.wCreditDecreaseCnt,
		  od.wCreditPresetCnt,
		  od.wStopMCnt
	   FROM cteData AS d
	   LEFT JOIN cteOtherData AS od ON 1 = 1
	   LEFT JOIN RollsMary.dbo.fnGetCurrList_All('', 'HKD', @sYearMth, '') AS fgcla ON fgcla.wCurrCode = d.wCurrCode
    ),
	tResult AS (
		SELECT
		   ROW_NUMBER() OVER(PARTITION BY r.wCreditStartDate ORDER BY r.wCurDateTime DESC) AS RowNum,
		   r.CreditTranRID,
		   r.wCompNo AS CompNo,
		   r.wCageCodeIn AS CageCodeIn,
		   r.wType AS CreditTranType, -- 'LONGTERM'/'TEMP'
		   r.wTotalAmtHKD AS TotalAmtHKD,
		   r.wTotalAmtDiffHKD AS TotalAmtDiffHKD,
		   r.wCreditAmtHKD AS CreditAmtHKD,
		   r.wCreditCapitalAmtHKD AS CreditCapitalAmtHKD,
		   r.wCapitalAmtHKD AS CapitalAmtHKD,
		   r.wForeignCapitalAmtHKD AS ForeignCapitalAmtHKD,
		   r.wMasterCasinoCreditAmtHKD AS MasterCasinoCreditAmtHKD,
		   r.wMthInterestAmtHKD AS MthInterestAmtHKD,
		   r.wCreditCapitalPresetAmtHKD AS CreditCapitalPresetAmtHKD,
		   r.wCurrCode AS CurrCode,
		   mc.wCName AS CurrCName,
		   r.wCreateDate AS CreateDate,
		   r.wCurDateTime AS CurDateTime,
		   r.wURemark AS URemark, -- NULL
		   CAST(r.wCurDateTime AS DATE) AS CreditStartDate, --r.wCreditStartDate,
		   r.wCreditEndDate AS CreditEndDate,
		   r.wPeriod_Mth AS Period_Mth,
		   r.wCreditIncreaseCnt AS CreditIncreaseCnt, 
		   r.wCreditDecreaseCnt AS CreditDecreaseCnt,
		   r.wCreditPresetCnt AS CreditPresetCnt, 
		   r.wStopMCnt AS StopMCnt,
		   IIF(r.RN = 1, 'Y', 'N') AS IsFirst,
		   ma.wCreateDate AS AgentCreateDT	   
		FROM cteTmpResult AS r
		INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = @sAgentCodeIn
		LEFT JOIN RollsMary.dbo.mCurrency AS mc ON mc.wCurrCode = r.wCurrCode
		--ORDER BY
		--	   r.wCurDateTime DESC
	),
	tAppointment AS (
		SELECT 
			ROW_NUMBER() OVER(PARTITION BY cce.InputDate ORDER BY cce.UpdDT DESC) AS RowNum, 
			cce.InputDate,
			cce.Content		
		FROM dbo.CreditControlExt cce
		WHERE
			cce.AgentCodeIn = @sAgentCodeIn
			AND cce.RecType = 'APPOINTMENT'
	),
	tRtn AS (
		SELECT 
			tr.CreditTranRID,
			tr.RowNum,
			tr.CreditTranType,
			tr.TotalAmtHKD,
			tr.TotalAmtDiffHKD,
			tr.CreditAmtHKD,
			tr.CreditCapitalAmtHKD,
			tr.CapitalAmtHKD,
			tr.ForeignCapitalAmtHKD,
			tr.MasterCasinoCreditAmtHKD,
			tr.MthInterestAmtHKD,
			tr.CreditCapitalPresetAmtHKD,
			tr.CurrCode,
			tr.CurrCName,
			tr.CreateDate,
			tr.CurDateTime,
			tr.URemark,
			tr.CreditStartDate,
			tr.CreditEndDate,
			tr.Period_Mth,
			tr.CreditIncreaseCnt,
			tr.CreditDecreaseCnt,
			tr.CreditPresetCnt,
			tr.StopMCnt,
			tr.IsFirst,
			tr.AgentCreateDT ,
			ISNULL(ta.Content, '') AS AppointmentContent,
			ISNULL(ctr.Remark, N'') AS CreditTranRemark
		FROM tResult tr
		LEFT JOIN tAppointment ta
			ON ta.InputDate = tr.CreditStartDate
			AND ta.RowNum = 1
		LEFT JOIN dbo.CreditTranRemark AS ctr
			ON tr.CreditTranRID = ctr.CreditTranRID AND ctr.RecStatus = 'A'
	)
	, tCount AS (
		SELECT COUNT(*) AS wRecordCount FROM tRtn
	)
	SELECT 
		tRtn.CreditTranRID,
		tRtn.CreditTranType,
        tRtn.TotalAmtHKD,
        tRtn.TotalAmtDiffHKD,
        tRtn.CreditAmtHKD,
        tRtn.CreditCapitalAmtHKD,
        tRtn.CapitalAmtHKD,
        tRtn.ForeignCapitalAmtHKD,
        tRtn.MasterCasinoCreditAmtHKD,
        tRtn.MthInterestAmtHKD,
        tRtn.CreditCapitalPresetAmtHKD,
        tRtn.CurrCode,
        tRtn.CurrCName,
        tRtn.CreateDate,
        tRtn.CurDateTime,
        tRtn.URemark,
        tRtn.CreditStartDate,
        tRtn.CreditEndDate,
        tRtn.Period_Mth,
        tRtn.CreditIncreaseCnt,
        tRtn.CreditDecreaseCnt,
        tRtn.CreditPresetCnt,
        tRtn.StopMCnt,
        tRtn.IsFirst,
        tRtn.AgentCreateDT,
		tRtn.AppointmentContent,
		tRtn.CreditTranRemark,
        tCount.wRecordCount  AS RecordCount
	FROM tRtn,tCount
	ORDER BY
    	tRtn.CurDateTime DESC
	OFFSET @sPageSize * (@sPageNum - 1) ROWS
	FETCH NEXT @sPageSize ROWS ONLY
    OPTION (MAXRECURSION 0);

END
GO
