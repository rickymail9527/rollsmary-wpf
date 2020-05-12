SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptOperate]
(
	/*
		版面: R#60323,OP#30418 報表 --> 營運系統 -->營運報表 
		Remark: 		@ExportPDFReport,  function
		exec  [spq].[GetRptOperate] '', '', NULL, NULL, NULL, NULL, ''
		exec  [spq].[GetRptOperate] '227', '1000048649', '2014-05-25', '2014-05-26','2015-06-22', '2015-06-24', 'YTA014167'
	*/
	@pGameSite		AS		VARCHAR(30),
	@pAgentCodeIn   AS		VARCHAR(14),
	@pInFDate		AS		DATETIME2,
	@pInTDate		AS		DATETIME2,
	@pOutFDate		AS		DATETIME2,
	@pOutTDate		AS		DATETIME2,
	@pRefNo			AS		VARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON;

	SET @pInFDate = CONVERT(DATE, @pInFDate);
	SET @pInTDate = CONVERT(DATE, @pInTDate);
	SET @pOutFDate = CONVERT(DATE, @pOutFDate);
	SET @pOutTDate = CONVERT(DATE, @pOutTDate);
	
	;WITH cteData AS(
		SELECT optd.RowID,
			   optd.wGameSite, --場館(營運地點)
			   opt.wAgentCodeIn, --戶口
			   optd.wUpdBy, --操作人
			   mc.wCustCName, --客人
			   opt.wStartDate, --入場時間
			   opt.wEndDate, --離場時間
			   optd.wRolling, --轉碼數
			   optd.wWinLoss, --上下數
			   opt.wRefNo --營運單號
		FROM dbo.eOperateTran opt
		INNER JOIN dbo.eOperateTranDtl optd ON optd.wOperateTranRID = opt.RowID
		LEFT JOIN dbo.mCustomer mc ON mc.RowID = opt.wCustomerRID
		WHERE (optd.wGameSite = @pGameSite OR ISNULL(@pGameSite,'') = '') AND
			  (opt.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '') AND
			  (opt.wStartDate >= @pInFDate OR opt.wStartDate IS NULL OR @pInFDate IS NULL) AND
			  (opt.wStartDate <= @pInTDate OR opt.wStartDate IS NULL OR @pInTDate IS NULL ) AND
			  (opt.wEndDate >= @pOutFDate OR opt.wEndDate IS NULL OR @pOutFDate IS NULL) AND
			  (opt.wEndDate <= @pOutTDate OR opt.wEndDate IS NULL OR @pOutTDate IS NULL ) AND
			  (opt.wRefNo = @pRefNo OR ISNULL(@pRefNo,'') = '')
	),cteOperateTranDtlCapital AS(
		SELECT optdc.wOperateTranDtlRID, optdc.wType, optdc.wOpAmount, optdc.wCurCapital, optdc.wStep
		FROM cteData cd
		INNER JOIN dbo.eOperateTranDtlCapital optdc ON optdc.wOperateTranDtlRID = cd.RowID
	),cteOperateTranDtlStep AS(
		SELECT coptdc.wOperateTranDtlRID, MIN(coptdc.wStep) AS wMinStep, MAX(coptdc.wStep) AS wMaxStep
		FROM cteOperateTranDtlCapital coptdc
		GROUP BY coptdc.wOperateTranDtlRID
	),cteCapital AS( --本金需要算加彩
		SELECT coptds.wOperateTranDtlRID, SUM(IIF(coptdc.wStep = coptds.wMinStep,coptdc.wCurCapital,coptdc.wOpAmount)) AS wCapital
		FROM cteOperateTranDtlStep coptds
		INNER JOIN cteOperateTranDtlCapital coptdc ON coptdc.wOperateTranDtlRID = coptds.wOperateTranDtlRID
		WHERE coptdc.wStep = coptds.wMinStep OR coptdc.wType IN ('OPEN_ADDCAPITAL','ADDCAPITAL')
		GROUP BY coptds.wOperateTranDtlRID
	),cteTableCheckOutAmt AS(
		SELECT coptdc.wOperateTranDtlRID, coptdc.wCurCapital AS wTableCheckOutAmt
		FROM cteOperateTranDtlStep coptdms
		INNER JOIN cteOperateTranDtlCapital coptdc ON coptdc.wOperateTranDtlRID = coptdms.wOperateTranDtlRID AND coptdc.wStep = coptdms.wMaxStep
	)
	SELECT cd.wGameSite,
		   cd.wAgentCodeIn,
		   cd.wUpdBy,
		   cd.wCustCName,
		   ISNULL(cc.wCapital,0) AS wCapital,
		   ISNULL(ctcoa.wTableCheckOutAmt,0) AS wTableCheckOutAmt,
		   cd.wStartDate,
		   cd.wEndDate,
		   cd.wRolling,
		   cd.wWinLoss,
		   cd.wRefNo
	FROM cteData cd
	LEFT JOIN cteCapital cc ON cc.wOperateTranDtlRID = cd.RowID
	LEFT JOIN cteTableCheckOutAmt ctcoa ON ctcoa.wOperateTranDtlRID = cd.RowID
	ORDER BY cd.wStartDate DESC,cd.wRefNo DESC

END





GO
