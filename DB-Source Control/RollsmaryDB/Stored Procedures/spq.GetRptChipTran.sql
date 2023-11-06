SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptChipTran]
(
	@pLineGrp nvarchar(10),
	@pCompNo AS			INT,
	@pAgentCodeInLst AS	VARCHAR(14),
	@pType AS			VARCHAR(5),
    @pFDate AS			DATETIME,
	@pTDate AS			DATETIME
)
AS
BEGIN
SET NOCOUNT ON
	SET @pLineGrp = ISNULL(@pLineGrp, '')
    
	DECLARE @sCompList TABLE
    (
        wCompNo int
    );
    DECLARE @sAgentList TABLE
    (
        wAgentCodeIn varchar(14)
    );
    
    Declare @sAgentCount int
    
    INSERT INTO @sAgentList	Select CAST(item AS VARCHAR(14)) from dbo.fnSplit(@pAgentCodeInLst, ',');   
    Delete from @sAgentList Where wAgentCodeIn = ''
    Set @sAgentCount = (Select count(*) from @sAgentList);
    PRINT @pType
    --

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pFDate, '1900-01-01'))

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchChipTran VARCHAR(1);

		SET @sTable = 'eChipTran';
		SET @sDateTime = ISNULL(@pFDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchChipTran OUTPUT;	--varchar(1)

   
	;WITH cteAllChipTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, wCashChip, wUpdBy,
		wCustomerRid, wTotSetAmt_Cash, wType, wRefNo, wChipCode, wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wRemark, wStatus,
		wTotSetAmt_NN, wGrpTotAmt_Cash, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdDt, wLastSettleDate
		FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, wCashChip, wUpdBy,
		wCustomerRid, wTotSetAmt_Cash, wType, wRefNo, wChipCode, wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wRemark, wStatus,
		wTotSetAmt_NN, wGrpTotAmt_Cash, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdDt, wLastSettleDate
		FROM arch.vwChipTran AS vct WITH (nolock) WHERE @sUseArchChipTran = 'Y'
	)
	SELECT
		ct.RowID, ct.wCompNo, ct.wCageCodeIn, ct.wDate, ct.wCurDateTime, ct.wShift, ct.wOrgDate, ct.wCounter, ct.wTranType, ct.wAgentCodeIn, isnull(mc.wCustCName,'') as wDepositor, ct.wRefNo, ct.wChipCode, ct.wCashChip, ct.wNNChip, ct.wCashChip_ToNew, ct.wNNChip_ToNew, ct.wStoreType, ct.wType, ct.wRemark, ct.wStatus, ct.wLastSettleDate, ct.wTotSetAmt_Cash, ct.wTotSetAmt_NN, ct.wGrpTotAmt_Cash, ct.wPeriodCodeIn, ct.wPrtPage, ct.wPrtRow, ct.wLinkRefNo, ct.wGuid, ct.wUpdBy, ct.wUpdDt,  
		(CASE ct.wTranType WHEN 'CS' THEN 1 ELSE -1 END * ct.wCashChip) / 10000 AS wPrintCashChip,
		a.wAgentCode, a.wCName AS wAgentCName,
		c.wCName wCompanyCName, c.wShortName AS wCompanyShortName,
		u.wCName AS wUpdByCName
	FROM
		cteAllChipTran AS ct
	--INNER JOIN
	--	(SELECT wAgentCodeIn, wCompNo, MAX(wCurDateTime) AS maxCurDateTime FROM eChipTran GROUP BY wAgentCodeIn, wCompNo) AS ctMax ON ct.wCurDateTime = ctMax.maxCurDateTime AND ct.wCompNo = ctMax.wCompNo AND ct.wAgentCodeIn = ctMax.wAgentCodeIn
	LEFT JOIN
		mAgent AS a ON ct.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN
		@sAgentList AS aFilter ON ct.wAgentCodeIn = aFilter.wAgentCodeIn
	LEFT JOIN
		mCompany AS c on c.wCompNo =ct.wCompNo
	LEFT JOIN
		mUsr u ON ct.wUpdBy = u.RowID
	LEFT JOIN 
		mCustomer mc on ct.wCustomerRid=mc.RowID
	WHERE
		a.wStatus = 'A'
	AND
		ct.wTotSetAmt_Cash != 0
	AND
		(a.wLineGrp = @pLineGrp OR @pLineGrp = '')
	AND
		(ct.wCompNo = @pCompNo OR @pCompNo = 0)
	AND
		(@sAgentCount = 0 OR aFilter.wAgentCodeIn IS NOT NULL)
	AND
		(ct.wType = @pType OR @pType = '')
	AND
		ct.wCurDateTime BETWEEN @pFDate AND @pTDate
	ORDER BY
		a.wAgentCode, ct.wCurDateTime

	/* TatTat work
	SET NOCOUNT ON

		CREATE TABLE #vwTmpChipTran
		(
			RowID			BIGINT
			,wCompNo		INT
			,wCageCodeIn varchar(14) 	NOT NULL DEFAULT ''
			,wDate			DATETIME NOT NULL DEFAULT GETDATE()
			,wCurDateTime	DATETIME NOT NULL DEFAULT GETDATE()
			,wShift			NVARCHAR(1)	NOT NULL DEFAULT ''
			,wOrgDate		DATETIME NOT NULL DEFAULT GETDATE()
			,wCounter		NVARCHAR(2)	NOT NULL DEFAULT ''
			,wTranType varchar(2)	NOT NULL DEFAULT ''
			,wAgentCodeIn varchar(14)
			,wDepositor		NVARCHAR(50)
			,wRefNo varchar(15)
			,wChipCode varchar(10)
			,wCashChip		NUMERIC(18,4)	NOT NULL DEFAULT 0
			,wNNChip		NUMERIC(18,4) NOT NULL DEFAULT 0
			,wCashChip_ToNew	NUMERIC(18,4) NOT NULL DEFAULT 0
			,wNNChip_ToNew	NUMERIC(18,4) NOT NULL DEFAULT 0
			,wStoreType		NVARCHAR(10)
			,wType			NVARCHAR(2) 
			,wRemark		NVARCHAR(500) 
			,wStatus		NVARCHAR(2) 
			,wLastSettleDate		DATETIME 
			,wTotSetAmt_Cash		NUMERIC(18,4) NOT NULL DEFAULT 0
			,wTotSetAmt_NN		NUMERIC(18,4) NOT NULL DEFAULT 0
			,wPeriodCodeIn varchar(14) 
			,wPrtPage		INT 
			,wPrtRow		INT 
			,wLinkRefNo varchar(15)
			,wGuid			NVARCHAR(30)
			,wUpdBy			BIGINT NOT NULL DEFAULT 0
			,wUpdDt			DATETIME 
			,wPrintCashChip	NUMERIC(18,4) NOT NULL DEFAULT 0
			,wAgentCode		NVARCHAR(20)	NOT NULL DEFAULT '' 
			,wAgentCName	NVARCHAR(30)
			,wCompanyCName	NVARCHAR(30) 
			,wCompanyShortName	NVARCHAR(10)	NOT NULL DEFAULT ''
			,wLineGrp nvarchar(10) NOT NULL DEFAULT ''
		)

		CREATE TABLE #TmpChipTran
		(
			RowID			BIGINT
			,wCompNo		INT
			,wCageCodeIn varchar(14) 	NOT NULL DEFAULT ''
			,wDate			DATETIME NOT NULL DEFAULT GETDATE()
			,wCurDateTime	DATETIME NOT NULL DEFAULT GETDATE()
			,wShift			NVARCHAR(1)	NOT NULL DEFAULT ''
			,wOrgDate		DATETIME NOT NULL DEFAULT GETDATE()
			,wCounter		NVARCHAR(2)	NOT NULL DEFAULT ''
			,wTranType varchar(2)	NOT NULL DEFAULT ''
			,wAgentCodeIn varchar(14)
			,wDepositor		NVARCHAR(50)
			,wRefNo varchar(15)
			,wChipCode varchar(10)
			,wCashChip		NUMERIC(18,4)	NOT NULL DEFAULT 0
			,wNNChip		NUMERIC(18,4) NOT NULL DEFAULT 0
			,wCashChip_ToNew	NUMERIC(18,4) NOT NULL DEFAULT 0
			,wNNChip_ToNew	NUMERIC(18,4) NOT NULL DEFAULT 0
			,wStoreType		NVARCHAR(10)
			,wType			NVARCHAR(2) 
			,wRemark		NVARCHAR(500) 
			,wStatus		NVARCHAR(2) 
			,wLastSettleDate		DATETIME 
			,wTotSetAmt_Cash		NUMERIC(18,4) NOT NULL DEFAULT 0
			,wTotSetAmt_NN		NUMERIC(18,4) NOT NULL DEFAULT 0
			,wPeriodCodeIn varchar(14) 
			,wPrtPage		INT 
			,wPrtRow		INT 
			,wLinkRefNo varchar(15)
			,wGuid			NVARCHAR(30)
			,wUpdBy			BIGINT NOT NULL DEFAULT 0
			,wUpdDt			DATETIME 
			,wPrintCashChip	NUMERIC(18,4) NOT NULL DEFAULT 0
			,wAgentCode		NVARCHAR(20)--COLLATE Chinese_Taiwan_Stroke_CI_AS
			,wAgentCName	NVARCHAR(30)
			,wCompanyCName	NVARCHAR(30) 
			,wCompanyShortName	NVARCHAR(10)	NOT NULL DEFAULT ''
			,wLineGrp nvarchar(10) NOT NULL DEFAULT ''
		)

		DECLARE @sCompList TABLE
		(
			wCompNo int
		);
		DECLARE @sAgentList TABLE
		(
			wAgentCodeIn varchar(14)
		);
		
		Declare @sAgentCount int
		
		INSERT INTO @sAgentList	Select CAST(item AS varchar(18)) from dbo.fnSplit(@pAgentCodeInLst, ',');   
		Delete from @sAgentList Where wAgentCodeIn = ''
		Set @sAgentCount = (Select count(*) from @sAgentList);
		PRINT @sAgentCount
		--
		
		INSERT INTO #vwTmpChipTran(RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, wDepositor, wRefNo, wChipCode, 
						wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, 
						wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wPrintCashChip, wAgentCode, wAgentCName, wCompanyCName, wCompanyShortName,wLineGrp)
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, wDepositor, wRefNo, wChipCode, 
						wCashChip, wNNChip, 1, 1, wStoreType, wType, wRemark, wStatus, wLastSettleDate,ISNULL(wTotSetAmt_Cash,0), 1, 
						wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, 1, ISNULL(wAgentCode,''), wAgentCName,  wCompCName , wCompCName,ISNULL(wLineGrp,'')
		FROM vwChipTran WHERE (@pCompNo = 0 OR wCompNo=@pCompNo)
		
		
		
		INSERT INTO #TmpChipTran(RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, wDepositor, wRefNo, wChipCode, 
						wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, 
						wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wPrintCashChip, wAgentCode, wAgentCName, wCompanyCName, wCompanyShortName,wlineGrp)	
		SELECT
			MAX(ct.RowID), 
			ct.wCompNo, 
			ct.wCageCodeIn, 
			MAX(ct.wDate), 
			MAX(ct.wCurDateTime), 
			MAX(ct.wShift), 
			MAX(ct.wOrgDate), 
			MAX(ct.wCounter), 
			MAX(ct.wTranType), 
			ct.wAgentCodeIn, 
			MAX(ct.wDepositor), 
			MAX(ct.wRefNo), 
			MAX(ct.wChipCode), 
			0, 0, 
			0, 0, MAX(ct.wStoreType), MAX(ct.wType), 
			ISNULL((SELECT MAX(b.wRemark) FROM #vwTmpChipTran b WHERE b.wAgentCodeIn = ct.wAgentCodeIn AND b.wCompNo =ct.wCompNo AND b.wCurDateTime = MAX(ct.wCurDateTime)),'')
			, MAX(ct.wStatus), 
			MAX(ct.wLastSettleDate), 
			SUM(CASE WHEN wTranType ='CS' THEN wCashChip ELSE wCashChip * -1 END) / 10000, 
			0, 
			MAX(ct.wPeriodCodeIn), 
			MAX(ct.wPrtPage), 
			MAX(ct.wPrtRow), MAX(ct.wLinkRefNo), MAX(ct.wGuid), MAX(ct.wUpdBy), MAX(ct.wUpdDt), 
			SUM(CASE ct.wTranType WHEN 'CS' THEN 1 ELSE -1 END * ct.wCashChip) / 10000 AS wPrintCashChip,
			ct.wAgentCode,  MAX(wAgentCName),
			MAX(wCompanyCName),  MAX(wCompanyShortName),MAX(ct.wLineGrp)
		FROM
			#vwTmpChipTran AS ct
		WHERE
			(ct.wLineGrp = @pLineGrp OR @pLineGrp = '')
		AND
			(ct.wCompNo = @pCompNo OR @pCompNo = 0)
		AND
			(@sAgentCount = 0 OR ct.wAgentCodeIn IS NOT NULL)
		AND
			(ct.wType = @pType OR @pType = '')
		AND
			ct.wCurDateTime <= @pToDate
		GROUP BY wAgentCodeIn ,wAgentCode,wCompNo,wCageCodeIn

		--UPDATE #TmpChipTran SET
		--wTotSetAmt_Cash = 
		--(SELECT SUM(CASE WHEN b.wTranType ='CS' THEN b.wCashChip ELSE b.wCashChip * -1 END) 
		--FROM #vwTmpChipTran b WHERE #TmpChipTran.wAgentCodeIn = b.wAgentCodeIn AND #TmpChipTran.wCompNo = b.wCompNo ) /10000
		
		SELECT * FROM #TmpChipTran WHERE wTotSetAmt_Cash <> 0 ORDER BY wAgentCode
	*/
END
GO
