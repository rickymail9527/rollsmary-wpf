SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[spqGetRptChipTran2]
(
	@pType			AS  VARCHAR(10),
	@pCompNo		AS	INT,
	@pFAgentCode	AS  NVARCHAR(20),
	@pTAgentCode	AS  NVARCHAR(20),
	@pFDate			AS	DATETIME,
	@pTDate			AS  DATETIME,
	@pIBType		AS	VARCHAR(5),
	@pLineGrp 		AS 	nvarchar(10),
    @pIsInternal	AS  VARCHAR(1) = 'N', --'Y' or 'N'
	@pLocation		AS	VARCHAR(50),
	@pLocationGrp 	AS 	varchar(15)
)
AS
BEGIN

SET NOCOUNT ON
    Declare @sAgentCount int
    /* For edmx
	DECLARE  @TmpChipTran TABLE
    (
		RowID			BIGINT
		,wCompNo		INT
		,wCageCodeIn 	varchar(14) 	NOT NULL DEFAULT ''
		,wDate			DATETIME NOT NULL DEFAULT GETDATE()
		,wCurDateTime	DATETIME NOT NULL DEFAULT GETDATE()
		,wShift			VARCHAR(1)	NOT NULL DEFAULT ''
		,wOrgDate		DATETIME NOT NULL DEFAULT GETDATE()
		,wCounter		VARCHAR(2)	NOT NULL DEFAULT ''
		,wTranType 		varchar(2)	NOT NULL DEFAULT ''
		,wAgentCodeIn 	varchar(14)
		,wDepositor		NVARCHAR(50)	NOT NULL DEFAULT ''
		,wRefNo 		varchar(15)	NOT NULL DEFAULT ''
		,wChipCode 		varchar(10)	NOT NULL DEFAULT ''
		,wCashChip		NUMERIC(18,4)	NOT NULL DEFAULT 0
		,wNNChip		NUMERIC(18,4) NOT NULL DEFAULT 0
		,wCashChip_ToNew	NUMERIC(18,4) NOT NULL DEFAULT 0
		,wNNChip_ToNew	NUMERIC(18,4) NOT NULL DEFAULT 0
		,wStoreType		VARCHAR(10)	NOT NULL DEFAULT ''
		,wType			VARCHAR(2)	NOT NULL DEFAULT ''
		,wRemark		NVARCHAR(500)	NOT NULL DEFAULT ''
		,wStatus		VARCHAR(2)	NOT NULL DEFAULT ''
		,wLastSettleDate		DATETIME NOT NULL DEFAULT GETDATE()
		,wTotSetAmt_Cash		NUMERIC(18,4) NOT NULL DEFAULT 0
		,wTotSetAmt_NN		NUMERIC(18,4) NOT NULL DEFAULT 0
		,wPeriodCodeIn 	varchar(14)	NOT NULL DEFAULT ''
		,wPrtPage		INT NOT NULL DEFAULT 0
		,wPrtRow		INT NOT NULL DEFAULT 0
		,wLinkRefNo 	varchar(15)	NOT NULL DEFAULT ''
		,wGuid			VARCHAR(30)	NOT NULL DEFAULT ''
		,wUpdBy			BIGINT NOT NULL DEFAULT 0
		,wUpdDt			DATETIME NOT NULL DEFAULT GETDATE()
		,wPrintCashChip	NUMERIC(18,4) NOT NULL DEFAULT 0
		,wAgentCode		NVARCHAR(20)	NOT NULL DEFAULT '' 
		,wAgentCName	NVARCHAR(30)	NOT NULL DEFAULT '' 
		,wCompanyCName	NVARCHAR(30)	NOT NULL DEFAULT ''  
		,wCompanyShortName	NVARCHAR(10)	NOT NULL DEFAULT ''
		,rChipBefore		NUMERIC(18,4) NOT NULL DEFAULT 0
		,rSumChipTot		NUMERIC(18,4) NOT NULL DEFAULT 0
		,wCurrCode		VARCHAR(3)
    )
	SELECT * FROM @TmpChipTran RETURN;
	--*/


    CREATE TABLE #TmpvwChipTran
    (
    	RowID			BIGINT
		,wCompNo		INT
		,wCageCodeIn 	varchar(14) 	NOT NULL DEFAULT ''
		,wDate			DATETIME NOT NULL DEFAULT GETDATE()
		,wCurDateTime	DATETIME NOT NULL DEFAULT GETDATE()
		,wShift			VARCHAR(1)	NOT NULL DEFAULT ''
		,wOrgDate		DATETIME NOT NULL DEFAULT GETDATE()
		,wCounter		NVARCHAR(2)	NOT NULL DEFAULT ''
		,wTranType 		varchar(2)	NOT NULL DEFAULT ''
		,wAgentCodeIn 	varchar(14)
		,wDepositor		NVARCHAR(50)	NOT NULL DEFAULT ''
		,wRefNo 		varchar(15)	NOT NULL DEFAULT ''
		,wChipCode 		varchar(10)	NOT NULL DEFAULT ''
		,wCashChip		NUMERIC(18,4)	NOT NULL DEFAULT 0
		,wNNChip		NUMERIC(18,4) NOT NULL DEFAULT 0
		,wCashChip_ToNew	NUMERIC(18,4) NOT NULL DEFAULT 0
		,wNNChip_ToNew	NUMERIC(18,4) NOT NULL DEFAULT 0
		,wStoreType		VARCHAR(10)	NOT NULL DEFAULT ''
		,wType			VARCHAR(2)	NOT NULL DEFAULT ''
		,wRemark		NVARCHAR(500)	NOT NULL DEFAULT ''
		,wStatus		VARCHAR(2)	NOT NULL DEFAULT ''
		,wLastSettleDate		DATETIME NOT NULL DEFAULT GETDATE()
		,wTotSetAmt_Cash		NUMERIC(18,4) NOT NULL DEFAULT 0
		,wTotSetAmt_NN		NUMERIC(18,4) NOT NULL DEFAULT 0
		,wPeriodCodeIn varchar(14)	NOT NULL DEFAULT ''
		,wPrtPage		INT NOT NULL DEFAULT 0
		,wPrtRow		INT NOT NULL DEFAULT 0
		,wLinkRefNo varchar(15)	NOT NULL DEFAULT ''
		,wGuid			VARCHAR(30)	NOT NULL DEFAULT ''
		,wUpdBy			BIGINT NOT NULL DEFAULT 0
		,wUpdDt			DATETIME NOT NULL DEFAULT GETDATE()
		,wAgentCode		NVARCHAR(20)	NOT NULL DEFAULT '' 
		,wAgentCName	NVARCHAR(30)	NOT NULL DEFAULT '' 
		,wLineGrp 		nvarchar(10)	NOT NULL DEFAULT ''  
		,wTotalAmount	NUMERIC(18,4)
		,wCompCName		NVARCHAR(10)	NOT NULL DEFAULT '' 
		,wCurrCode		VARCHAR(3)
    )
    
    CREATE TABLE #TmpChipTran
    (
		RowID			BIGINT
		,wCompNo		INT
		,wCageCodeIn 	varchar(14) 	NOT NULL DEFAULT ''
		,wDate			DATETIME NOT NULL DEFAULT GETDATE()
		,wCurDateTime	DATETIME NOT NULL DEFAULT GETDATE()
		,wShift			VARCHAR(1)	NOT NULL DEFAULT ''
		,wOrgDate		DATETIME NOT NULL DEFAULT GETDATE()
		,wCounter		VARCHAR(2)	NOT NULL DEFAULT ''
		,wTranType 		varchar(2)	NOT NULL DEFAULT ''
		,wAgentCodeIn 	varchar(14)
		,wDepositor		NVARCHAR(50)	NOT NULL DEFAULT ''
		,wRefNo 		varchar(15)	NOT NULL DEFAULT ''
		,wChipCode 		varchar(10)	NOT NULL DEFAULT ''
		,wCashChip		NUMERIC(18,4)	NOT NULL DEFAULT 0
		,wNNChip		NUMERIC(18,4) NOT NULL DEFAULT 0
		,wCashChip_ToNew	NUMERIC(18,4) NOT NULL DEFAULT 0
		,wNNChip_ToNew	NUMERIC(18,4) NOT NULL DEFAULT 0
		,wStoreType		VARCHAR(10)	NOT NULL DEFAULT ''
		,wType			VARCHAR(2)	NOT NULL DEFAULT ''
		,wRemark		NVARCHAR(500)	NOT NULL DEFAULT ''
		,wStatus		VARCHAR(2)	NOT NULL DEFAULT ''
		,wLastSettleDate		DATETIME NOT NULL DEFAULT GETDATE()
		,wTotSetAmt_Cash		NUMERIC(18,4) NOT NULL DEFAULT 0
		,wTotSetAmt_NN		NUMERIC(18,4) NOT NULL DEFAULT 0
		,wPeriodCodeIn 	varchar(14)	NOT NULL DEFAULT ''
		,wPrtPage		INT NOT NULL DEFAULT 0
		,wPrtRow		INT NOT NULL DEFAULT 0
		,wLinkRefNo 	varchar(15)	NOT NULL DEFAULT ''
		,wGuid			VARCHAR(30)	NOT NULL DEFAULT ''
		,wUpdBy			BIGINT NOT NULL DEFAULT 0
		,wUpdDt			DATETIME NOT NULL DEFAULT GETDATE()
		,wPrintCashChip	NUMERIC(18,4) NOT NULL DEFAULT 0
		,wAgentCode		NVARCHAR(20)	NOT NULL DEFAULT '' 
		,wAgentCName	NVARCHAR(30)	NOT NULL DEFAULT '' 
		,wCompanyCName	NVARCHAR(30)	NOT NULL DEFAULT ''  
		,wCompanyShortName	NVARCHAR(10)	NOT NULL DEFAULT ''
		,rChipBefore		NUMERIC(18,4) NOT NULL DEFAULT 0
		,rSumChipTot		NUMERIC(18,4) NOT NULL DEFAULT 0
		,wCurrCode		VARCHAR(3)
    )

	CREATE TABLE #TmpChipBefore (
		rAgentCodeIn varchar(14),
		rCompNo			INT,
		rChipBefore		NUMERIC(18,4),
		rAgentCode		NVARCHAR(20)	NOT NULL DEFAULT '' ,
		rCName			NVARCHAR(30)	NOT NULL DEFAULT '' ,
		rCompCName		NVARCHAR(10)	NOT NULL DEFAULT '' ,
		wCurrCode		VARCHAR(3)
	)    
    
	CREATE TABLE #TmpSumChipTot (
		rAgentCodeIn 	varchar(14),
		rCompNo			INT,
		rSumChipTot		NUMERIC(18,4),
		rAgentCode		NVARCHAR(20)	NOT NULL DEFAULT '' ,
		rCName			NVARCHAR(30)	NOT NULL DEFAULT '' ,
		rCompCName		NVARCHAR(10)	NOT NULL DEFAULT '' ,
		wCurrCode		VARCHAR(3)
	)    
	CREATE TABLE #TmpCounterExcludeLineGrp
	(
		rAgentCodeIn varchar(14)
	)
	

	--- temp getting CageCodeIn
	DECLARE @sCageCodeIn VARCHAR(14)

	SELECT TOP 1 @sCageCodeIn = mc.wCageCodeIn 
	FROM dbo.mCage mc
	WHERE mc.wCompNo = @pCompNo

	INSERT INTO #TmpCounterExcludeLineGrp(rAgentCodeIn)
	SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo, @sCageCodeIn)
	
	
 	IF @pFAgentCode = '' OR @pFAgentCode IS NULL
	BEGIN
		SET @pFAgentCode = (SELECT MIN(wAgentCode) FROM mAgent)
	END
	IF @pTAgentCode = '' OR @pFAgentCode IS NULL
	BEGIN
		SET @pTAgentCode = (SELECT MAX(wAgentCode) FROM mAgent)
	END
	
	INSERT INTO #TmpvwChipTran(RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, wDepositor, wRefNo, wChipCode, 
						  wCashChip, wNNChip, wStoreType, wType, wRemark, wStatus,
						   wAgentCode, wAgentCName,wLineGrp,wTotalAmount,wCompCName,wCurrCode)
	SELECT c.RowID, c.wCompNo, c.wCageCodeIn, c.wDate, c.wCurDateTime, c.wShift, c.wOrgDate, c.wCounter, c.wTranType, c.wAgentCodeIn, ISNULL(c.wDepositor,''), ISNULL(c.wRefNo,''), ISNULL(c.wChipCode,''), 
						  c.wCashChip, c.wNNChip, ISNULL(c.wStoreType,''), ISNULL(c.wType,''), ISNULL(c.wRemark,''), ISNULL(c.wStatus,''),
						   ISNULL(c.wAgentCode,''), ISNULL(c.wAgentCName,''),ISNULL(c.wLineGrp,''),c.wTotalAmount,ISNULL(c.wCompCName,'') ,c.wCurrCode
	FROM vwChipTran c
		INNER JOIN mAgent a on c.wAgentCodeIn = a.wAgentCodeIn 
	WHERE 
	(@pCompNo = 0  OR c.wCompNo = @pCompNo)
	AND		(c.wType = @pIBType)
	AND		c.wDate <= @pTDate
	AND		((@pFAgentCode = @pFAgentCode AND c.wAgentCode=@pFAgentCode) OR (c.wAgentCode BETWEEN @pFAgentCode AND @pTAgentCode ))
	AND		(@pLineGrp = '' OR (c.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp))
	and c.wIsInternal = (case when @pIsInternal = 'Y' then c.wIsInternal else @pIsInternal end)
	AND (@pLocation=''  or c.wCompLocation = @pLocation)
	AND (@pLocationGrp=''  or c.wCompLocationGrp = @pLocationGrp)

	DELETE FROM #TmpvwChipTran
	WHERE (@pLineGrp = '' AND 
			wAgentCodeIn IN (SELECT rAgentCodeIn FROM #TmpCounterExcludeLineGrp) )

	IF @pType = 'SUM'
	BEGIN
	   INSERT INTO #TmpChipTran (RowID, wCompNo, wCageCodeIn, wAgentCodeIn,wCashChip, wType, wAgentCode, wAgentCName, wCompanyCName, wCompanyShortName,wCurrCode
		 )
		SELECT 1,
			ct.wCompNo, ct.wCageCodeIn,ct.wAgentCodeIn, 
			SUM(CASE WHEN ct.wTranType = 'CS' THEN wTotalAmount ELSE wTotalAmount*-1 END) AS wCashChip,
			 (CASE WHEN ct.wType = 'I' THEN N'存單' ELSE N'存卡' END) AS wType,
			ISNULL(wAgentCode,''), ISNULL(MAX(ct.wAgentCName),'') AS wAgentCName,
			MAX(ct.wCompCName) AS wCompanyCName, MAX(ct.wCompCName) AS wCompanyShortName,wCurrCode
		FROM
			#TmpvwChipTran AS ct
		GROUP BY ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn, ct.wType, wAgentCode	,wCurrCode	
		
	END
	ELSE IF @pType ='DTL'
	BEGIN

	   INSERT INTO #TmpChipTran (RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, wDepositor, wRefNo, wChipCode, 
						  wCashChip, wNNChip, wStoreType, wType, wRemark, wStatus, wPrintCashChip,
						   wAgentCode, wAgentCName, wCompanyCName, wCompanyShortName,wCurrCode
		 )
		SELECT
			ct.RowID, ct.wCompNo, ct.wCageCodeIn, ct.wDate, ct.wCurDateTime, ct.wShift, ct.wOrgDate, ct.wCounter, 
			(CASE WHEN ct.wTranType = 'CS' THEN N'存碼' ELSE N'取碼' END) AS wTranType
			, ct.wAgentCodeIn, ISNULL(ct.wDepositor,''), ISNULL(ct.wRefNo,''), ct.wChipCode, 
			(CASE WHEN ct.wTranType = 'CS' THEN wTotalAmount ELSE wTotalAmount*-1 END) AS wCashChip, ct.wNNChip, ISNULL(ct.wStoreType,''),
			 (CASE WHEN ct.wType = 'I' THEN N'存單' ELSE N'存卡' END) AS wType
			 , ISNULL(ct.wRemark,''), ct.wStatus, 
			(CASE ct.wTranType WHEN 'CS' THEN 1 ELSE -1 END * ct.wCashChip) / 10000 AS wPrintCashChip,
			ISNULL(ct.wAgentCode,''), ISNULL(ct.wAgentCName,'') AS wAgentCName,
			ct.wCompCName AS wCompanyCName, ct.wCompCName AS wCompanyShortName,wCurrCode
		FROM
			#TmpvwChipTran AS ct
		WHERE
			ct.wAgentCode BETWEEN @pFAgentCode AND @pTAgentCode 
		AND
			ct.wDate BETWEEN @pFDate AND @pTDate
	END
	
	INSERT INTO #TmpChipBefore(rAgentCodeIn ,rChipBefore ,rAgentCode,rCName,rCompCName,wCurrCode)
	SELECT wAgentCodeIn ,SUM(CASE WHEN wTranType = 'CS' THEN wTotalAmount ELSE wTotalAmount*-1 END)
	,ISNULL(wAgentCode,'') ,ISNULL(MAX(wAgentCName),''),ISNULL(MAX(wCompCName),''),wCurrCode
	FROM #TmpvwChipTran 
	WHERE wDate < @pFDate GROUP BY wAgentCodeIn ,wAgentCode,wCurrCode
		
	INSERT INTO #TmpSumChipTot(rAgentCodeIn ,rSumChipTot ,rAgentCode,rCName,rCompCName,wCurrCode)
	SELECT wAgentCodeIn ,SUM(CASE WHEN wTranType = 'CS' THEN wTotalAmount ELSE wTotalAmount * -1 END)
	,ISNULL(wAgentCode,'') ,ISNULL(MAX(wAgentCName),''),ISNULL(MAX(wCompCName),''),wCurrCode
	FROM #TmpvwChipTran
	GROUP BY wAgentCodeIn ,wAgentCode,wCurrCode


	INSERT INTO #TmpChipTran (RowID, wCompNo, wAgentCodeIn,
					   wAgentCode, wAgentCName,  wDepositor , 
					  rChipBefore, rSumChipTot,wType,wCompanyCName ,wCurrCode
	 ) 
	 SELECT 1,@pCompNo,rAgentCodeIn ,rAgentCode ,ISNULL(rCName,''),ISNULL(rCName,'')  ,rChipBefore,0,
	 (CASE WHEN @pIBType  = 'I' THEN N'存單' ELSE N'存卡' END) ,
	 rCompCName,wCurrCode FROM #TmpChipBefore a 
	 WHERE rAgentCodeIn NOT IN (SELECT wAgentCodeIn FROM #TmpChipTran)


	INSERT INTO #TmpChipTran (RowID, wCompNo, wAgentCodeIn,
					   wAgentCode, wAgentCName, wDepositor , 
					  rChipBefore, rSumChipTot,wType,wCompanyCName ,wCurrCode
	 ) 
	 SELECT 1,@pCompNo,rAgentCodeIn,rAgentCode,ISNULL(rCName,''),ISNULL(rCName,'') ,0,rSumChipTot ,
	 (CASE WHEN @pIBType  = 'I' THEN N'存單' ELSE N'存卡' END) ,
	 rCompCName,wCurrCode   FROM #TmpSumChipTot a WHERE rAgentCodeIn NOT IN (SELECT wAgentCodeIn FROM #TmpChipTran)
		
	UPDATE #TmpChipTran
	SET rChipBefore  = ISNULL((SELECT b.rChipBefore FROM #TmpChipBefore b WHERE #TmpChipTran.wAgentCodeIn = b.rAgentCodeIn),0)

	UPDATE #TmpChipTran
	SET rSumChipTot  = ISNULL((SELECT b.rSumChipTot FROM #TmpSumChipTot b WHERE #TmpChipTran.wAgentCodeIn = b.rAgentCodeIn),0)

	IF @pType = 'SUM'
	BEGIN
		UPDATE #TmpChipTran
		SET wCashChip  = ISNULL((SELECT b.rSumChipTot FROM #TmpSumChipTot b WHERE #TmpChipTran.wAgentCodeIn = b.rAgentCodeIn),0)
	END
		
	
	SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, wDepositor, wRefNo, wChipCode, 
                      wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, 
                      wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wPrintCashChip, wAgentCode, wAgentCName, wCompanyCName, wCompanyShortName, 
                      rChipBefore, rSumChipTot,wCurrCode
	FROM #TmpChipTran WHERE rSumChipTot <> 0

	
	IF OBJECT_ID('tempdb..#TmpvwChipTran') IS NOT NULL
		DROP TABLE #TmpvwChipTran
	IF OBJECT_ID('tempdb..#TmpChipTran') IS NOT NULL
		DROP TABLE #TmpChipTran
	IF OBJECT_ID('tempdb..#TmpChipBefore') IS NOT NULL
		DROP TABLE #TmpChipBefore
	IF OBJECT_ID('tempdb..#TmpSumChipTot') IS NOT NULL
		DROP TABLE #TmpSumChipTot
	IF OBJECT_ID('tempdb..#TmpCounterExcludeLineGrp') IS NOT NULL
		DROP TABLE #TmpCounterExcludeLineGrp

END






GO
