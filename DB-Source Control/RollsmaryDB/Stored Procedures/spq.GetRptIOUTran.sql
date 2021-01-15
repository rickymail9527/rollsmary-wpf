SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptIOUTran]
(
	/*
		版面: :IOU細數表,IOU總數表
		Remark:
		exec  [spq].[GetRptIOUTran]  'SUM',0,'','','','2014-05-12','2017-05-12','',''
	*/
	@pType			AS  VARCHAR(10),
	@pCompNo		AS	INT,
	@pCompanies		AS	VARCHAR(200),
	@pFAgentCode	AS  NVARCHAR(20),
	@pTAgentCode	AS  NVARCHAR(20),
	@pFDate			AS	DATETIME,
	@pTDate			AS  DATETIME,
	@pIOUType		AS	VARCHAR(5),
	@pLineGrp NVARCHAR(10)
)
AS
BEGIN
    --DECLARE @TmpBefAmt TABLE
	CREATE TABLE #TmpBefAmt
	(
		rAgentCodeIn varchar(14),
		rAgentCode		NVARCHAR(20),
		rAgentCName		NVARCHAR(50),
		rBefAmt			NUMERIC(18,4)
	)
	--DECLARE @TmpAftAmt TABLE
	CREATE TABLE #TmpAftAmt
	(
		rAgentCodeIn varchar(14),
		rAgentCode		NVARCHAR(20),
		rAgentCName		NVARCHAR(50),
		rAftAmt			NUMERIC(18,4) NOT NULL DEFAULT 0,
		rDebAmt			NUMERIC(18,4) NOT NULL DEFAULT 0,
		rCrdAmt			NUMERIC(18,4) NOT NULL DEFAULT 0,
	)
	--DECLARE @TmpIOUTran TABLE
	CREATE TABLE #TmpIOUTran
	(
		RowID			BIGINT NOT NULL DEFAULT 0,
		rDate			DATETIME,
		rShift			VARCHAR(1) NOT NULL DEFAULT '',
		rTranType varchar(10) NOT NULL DEFAULT '',
		rAgentCode		NVARCHAR(20) NOT NULL DEFAULT '',
		rAgentCodeIn varchar(14) NOT NULL DEFAULT '',
		rIOUType		VARCHAR(20) NOT NULL DEFAULT '',
		rBorrower		NVARCHAR(50) NOT NULL DEFAULT '',
		rRefNo varchar(15) NOT NULL DEFAULT '',
		rCurrCode varchar(3) NOT NULL DEFAULT '',
		rAmount			NUMERIC(18,4) NOT NULL DEFAULT 0,
		rDebAmt			NUMERIC(18,4) NOT NULL DEFAULT 0,
		rCrdAmt			NUMERIC(18,4) NOT NULL DEFAULT 0,
		rCompCName		NVARCHAR(20) NOT NULL DEFAULT '',
		rAgentCName		NVARCHAR(50),
		rAgentEName		NVARCHAR(30) NOT NULL DEFAULT '',
		rLineGrp nvarchar(10) NOT NULL DEFAULT '',
		rType			VARCHAR(1) NOT NULL DEFAULT '',
		rBefAmt			NUMERIC(18,4) NOT NULL DEFAULT 0,
		rAftAmt			NUMERIC(18,4) NOT NULL DEFAULT 0,
		rAgentCode_Display		NVARCHAR(40) NOT NULL DEFAULT ''
	)

	--- temp getting CageCodeIn
	DECLARE @sCageCodeIn VARCHAR(14)

	SELECT TOP 1 @sCageCodeIn = mc.wCageCodeIn 
	FROM dbo.mCage mc
	WHERE mc.wCompNo = @pCompNo
	---------------------------------

 	IF @pFAgentCode = ''
	BEGIN
		SET @pFAgentCode = (SELECT MIN(wAgentCode) FROM mAgent)
	END
	IF @pTAgentCode = ''
	BEGIN
		SET @pTAgentCode = (SELECT MAX(wAgentCode) FROM mAgent)
	END
	
	IF @pType ='DTL'
	BEGIN
		INSERT INTO #TmpBefAmt(rAgentCodeIn,rAgentCName ,rAgentCode  ,rBefAmt )
		SELECT wAgentCodeIn,MAX(wAgentCName) ,wAgentCode,SUM(CASE WHEN wTranType ='SO' THEN wAmount ELSE (CASE WHEN wTranType ='IO' THEN wAmount ELSE (CASE WHEN wTranType ='CIO' THEN wAmount ELSE wAmount * -1 END) END) END) FROM vwIOUTran
		WHERE wDate < @pFDate  AND 
		((@pFAgentCode = @pFAgentCode AND wAgentCode=@pFAgentCode) OR (wAgentCode BETWEEN @pFAgentCode AND @pTAgentCode )) AND
		(((@pLineGrp = '' OR @pLineGrp IS NULL) AND wAgentCodeIn NOT IN ( SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo, @sCageCodeIn) )) OR wLineGrp = @pLineGrp
			OR wViewGrp = @pLineGrp		--20170512 R#30577 加上wLineGrp處理
		 ) AND 
		((@pIOUType = '' OR @pIOUType IS NULL)	OR 
			(@pIOUType = 'IO' AND wTranType IN ('IR','IO')) OR
			(@pIOUType = 'SO' AND wTranType IN ('SR','SO')) OR
			(@pIOUType = 'CIO' AND wTranType IN ('CIR','CIO')) 
		) AND (@pCompNo = 0  OR wCompNo = @pCompNo) GROUP BY wAgentCodeIn,wAgentCName ,wAgentCode
		
		INSERT INTO #TmpAftAmt(rAgentCodeIn,rAgentCName ,rAgentCode,rAftAmt)
		SELECT wAgentCodeIn,MAX(wAgentCName) ,wAgentCode,SUM(CASE WHEN wTranType ='SO' THEN wAmount ELSE (CASE WHEN wTranType ='IO' THEN wAmount ELSE (CASE WHEN wTranType ='CIO' THEN wAmount ELSE wAmount * -1 END) END) END) FROM vwIOUTran
		WHERE wDate <= @pTDate AND 
		((@pFAgentCode = @pFAgentCode AND wAgentCode=@pFAgentCode) OR (wAgentCode BETWEEN @pFAgentCode AND @pTAgentCode )) AND
		(((@pLineGrp = '' OR @pLineGrp IS NULL) AND wAgentCodeIn NOT IN ( SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo, @sCageCodeIn) )) OR (wLineGrp = @pLineGrp )
			OR wViewGrp = @pLineGrp --20170512 R#30577 加上wLineGrp處理
		) AND
		((@pIOUType = '' OR @pIOUType IS NULL)	OR 
			(@pIOUType = 'IO' AND wTranType IN ('IR','IO')) OR
			(@pIOUType = 'SO' AND wTranType IN ('SR','SO')) OR
			(@pIOUType = 'CIO' AND wTranType IN ('CIR','CIO')) 
		) AND (@pCompNo = 0  OR wCompNo = @pCompNo) GROUP BY wAgentCodeIn,wAgentCName ,wAgentCode
		
		INSERT INTO #TmpIOUTran( RowID, rDate, rShift, rTranType, rAgentCode, rAgentCodeIn,  rIOUType, rBorrower, rRefNO, rCurrCode, rAmount, rCompCName, rAgentCName, rAgentCode_Display,
						  rLineGrp, rType, rBefAmt, rAftAmt,rCrdAmt,rDebAmt)
						SELECT RowID, wDate, wShift, wTranType, wAgentCode, wAgentCodeIn, wIOUType, wBorrower, wRefNO, wCurrCode, 
						(CASE WHEN wTranType ='SO' THEN wAmount ELSE (CASE WHEN wTranType ='IO' THEN wAmount ELSE (CASE WHEN wTranType ='CIO' THEN wAmount ELSE wAmount * -1 END) END) END)
						, wCompCName, wAgentCName, wAgentCode_Display,
						  wLineGrp , 'D', 0, 0,
						  (CASE WHEN wTranType ='SO' THEN wAmount ELSE (CASE WHEN wTranType ='IO' THEN wAmount ELSE (CASE WHEN wTranType ='CIO' THEN wAmount ELSE 0 END) END) END),
						  (CASE WHEN wTranType ='SR' THEN wAmount ELSE (CASE WHEN wTranType ='IR' THEN wAmount ELSE (CASE WHEN wTranType ='CIR' THEN wAmount ELSE 0 END) END) END)
						   FROM vwIOUTran
		WHERE wDate BETWEEN @pFDate AND @pTDate AND 
		((@pFAgentCode = @pFAgentCode AND wAgentCode=@pFAgentCode) OR (wAgentCode BETWEEN @pFAgentCode AND @pTAgentCode )) AND
		(((@pLineGrp = '' OR @pLineGrp IS NULL) AND 
		wAgentCodeIn NOT IN ( SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo, @sCageCodeIn) )) OR (wLineGrp = @pLineGrp )
			OR wViewGrp = @pLineGrp --20170512 R#30577 加上wLineGrp處理
		) 
		AND
		((@pIOUType = '' OR @pIOUType IS NULL)	OR 
			(@pIOUType = 'IO' AND wTranType IN ('IR','IO')) OR
			(@pIOUType = 'SO' AND wTranType IN ('SR','SO')) OR
			(@pIOUType = 'CIO' AND wTranType IN ('CIR','CIO')) 
		) AND (@pCompNo = 0  OR wCompNo = @pCompNo)

		INSERT INTO #TmpIOUTran(rType,rAgentCodeIn,rAgentCode,rAgentCName,rBefAmt)
		SELECT 'D',rAgentCodeIn,rAgentCode,rAgentCName,rBefAmt FROM #TmpBefAmt WHERE
		rAgentCodeIn NOT IN (SELECT b.rAgentCodeIn FROM #TmpIOUTran b)

		INSERT INTO #TmpIOUTran(rType,rAgentCodeIn,rAgentCode,rAgentCName,rAftAmt)
		SELECT 'D',rAgentCodeIn,rAgentCode,rAgentCName,rAftAmt FROM #TmpAftAmt WHERE
		rAgentCodeIn NOT IN (SELECT b.rAgentCodeIn FROM #TmpIOUTran b)

		UPDATE #TmpIOUTran SET rAftAmt = b.rAftAmt FROM #TmpAftAmt b WHERE #TmpIOUTran.rAgentCodeIn = b.rAgentCodeIn 
		UPDATE #TmpIOUTran SET rBefAmt = b.rBefAmt FROM #TmpBefAmt b WHERE #TmpIOUTran.rAgentCodeIn = b.rAgentCodeIn 
	END
	ELSE IF @pType = 'SUM'
	BEGIN
		INSERT INTO #TmpIOUTran(  rAgentCode, rAgentCodeIn , rAmount,  rAgentCName, 
						   rType,rCrdAmt,rDebAmt,rAftAmt, rAgentCode_Display )
						SELECT  wAgentCode, wAgentCodeIn, SUM(CASE WHEN wTranType ='SO' THEN wAmount ELSE (CASE WHEN wTranType ='IO' THEN wAmount ELSE (CASE WHEN wTranType ='CIO' THEN wAmount ELSE wAmount * -1 END) END) END), MAX(wAgentCName), 
						  'H',
						  SUM(CASE WHEN wTranType ='SO' THEN wAmount ELSE (CASE WHEN wTranType ='IO' THEN wAmount ELSE (CASE WHEN wTranType ='CIO' THEN wAmount ELSE 0 END) END) END),
						  SUM(CASE WHEN wTranType ='SR' THEN wAmount ELSE (CASE WHEN wTranType ='IR' THEN wAmount ELSE (CASE WHEN wTranType ='CIR' THEN wAmount ELSE 0 END) END) END),
						   SUM(CASE WHEN wTranType ='SO' THEN wAmount ELSE (CASE WHEN wTranType ='IO' THEN wAmount ELSE (CASE WHEN wTranType ='CIO' THEN wAmount ELSE wAmount * -1 END) END) END),
						   wAgentCode_Display
						   FROM vwIOUTran
		WHERE wDate <= @pTDate AND 
		((@pFAgentCode = @pFAgentCode AND wAgentCode=@pFAgentCode) OR (wAgentCode BETWEEN @pFAgentCode AND @pTAgentCode )) AND
		(((@pLineGrp = '' OR @pLineGrp IS NULL) AND 
		wAgentCodeIn NOT IN ( SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo, @sCageCodeIn) )) OR (wLineGrp = @pLineGrp )
				OR wViewGrp = @pLineGrp --20170512 R#30577 加上wLineGrp處理
		) 
		AND
		((@pIOUType = '' OR @pIOUType IS NULL)	OR 
			(@pIOUType = 'IO' AND wTranType IN ('IR','IO')) OR
			(@pIOUType = 'SO' AND wTranType IN ('SR','SO')) OR
			(@pIOUType = 'CIO' AND wTranType IN ('CIR','CIO')) 
		) AND (@pCompNo = 0  OR wCompNo = @pCompNo) GROUP BY wAgentCode, wAgentCodeIn, wAgentCode_Display 
	END

	SELECT * FROM #TmpIOUTran-- WHERE
	--(@pType = 'DTL' AND rAftAmt <> 0) OR (@pType = 'SUM' AND rAmount <> 0)
	
	IF OBJECT_ID('tempdb..#TmpBefAmt') IS NOT NULL
		DROP TABLE #TmpBefAmt
	IF OBJECT_ID('tempdb..#TmpAftAmt') IS NOT NULL
		DROP TABLE #TmpAftAmt
	IF OBJECT_ID('tempdb..#TmpIOUTran') IS NOT NULL
		DROP TABLE #TmpIOUTran
END

GO
