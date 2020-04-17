SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptRolling]
(
	@pType			NVARCHAR(3),			-- DAY ,MTH,YER
	@pCompanies		NVARCHAR(200),		
	@pFAgentCode	NVARCHAR(20),
	@pTAgentCode	NVARCHAR(20),
	@pFDate			DATETIME,
	@pTDate			DATETIME,
	@pYrMth			VARCHAR(6),
	@pYear varchar(4),
	@pLineGrp nvarchar(10),
	@pGrpCardMode	VARCHAR(1) = 'F',	-- Group Card 
	@pIsAllLine		VARCHAR(1) = 'F',	-- 是否睇曬所有線
	@pIsViewAll		VARCHAR(1) = 'F'	--T/F 隱藏的..因為CHECK 到是會計才會可以看到所有 包括線/場
)
AS
BEGIN
	DECLARE @sSQLQuery	NVARCHAR(MAX) =''
	DECLARE @sSQLField	NVARCHAR(MAX) =''
	DECLARE @sSQLValue	NVARCHAR(MAX) =''
	DECLARE @sSQLCardCode	NVARCHAR(MAX) =''
	DECLARE @sCompNo	INT
	DECLARE @sGrpByStr	NVARCHAR(200)
	
	CREATE TABLE #TmpRollDtlSource
	(
		RowID			BIGINT,
		rCompNo			INT,
		rCompCName		NVARCHAR(20),
		rAgentCodeIn varchar(14),
		rAgentCode		NVARCHAR(20),
		rAgentCName		NVARCHAR(30),
		rCardCode		NVARCHAR(10),
		rDate			DATETIME,
		rRolling		NUMERIC(18,4),
		rPeriodCodeIn varchar(14),
		rLineGrp nvarchar(10)
	)
	
	CREATE TABLE #TmpRollDtl
	(
		RowID			BIGINT,
		rCompNo			INT,
		rCompCName		NVARCHAR(20),
		rAgentCodeIn varchar(14),
		rAgentCode		NVARCHAR(20),
		rAgentCName		NVARCHAR(30),
		rCardCode		NVARCHAR(10),
		rDate			DATETIME,
		rRolling		NUMERIC(18,4),
		rPeriodCodeIn varchar(14),
		rLineGrp nvarchar(10)
	)

	CREATE TABLE #TmpExcludeAgentLst
	(
		rCompNo			INT,
		rAgentCodeIn varchar(14)
	)
	
	CREATE TABLE #TmpSettlePeriod
	(
		rCompNo			INT,
		rPeriodCodeIn varchar(14),
		rYear varchar(4),
		rMonth varchar(2)
	)

	CREATE TABLE #TmpRptResult
	(
		RowID		BIGINT NOT NULL DEFAULT 0,
		rType		NVARCHAR(3),
		rCompCName	NVARCHAR(30),
		rAgentCode	NVARCHAR(20),
		rAgentCodeIn varchar(14),
		rCardCode	NVARCHAR(10),
		rAgentCName NVARCHAR(30),
		rTotRollAmt	NUMERIC(22,4),
		rRollAmt10	NUMERIC(22,4) NOT NULL DEFAULT 0,	--星際
		rRollAmt15	NUMERIC(22,4) NOT NULL DEFAULT 0,	--蘭桂坊
		rRollAmt16	NUMERIC(22,4) NOT NULL DEFAULT 0,	--MGM
		rRollAmt17	NUMERIC(22,4) NOT NULL DEFAULT 0,	--星際3f
		rRollAmt18	NUMERIC(22,4) NOT NULL DEFAULT 0,	--永利3
		rRollAmt19	NUMERIC(22,4) NOT NULL DEFAULT 0,	--MGM33
		rRollAmt20	NUMERIC(22,4) NOT NULL DEFAULT 0,	--星際 (營運)
		rRollAmt21	NUMERIC(22,4) NOT NULL DEFAULT 0,	--銀河
		rRollAmt22	NUMERIC(22,4) NOT NULL DEFAULT 0,	--永利鉅星
		rRollAmt23	NUMERIC(22,4) NOT NULL DEFAULT 0,	--四季
		rRollAmt25	NUMERIC(22,4) NOT NULL DEFAULT 0,	--凱旋門
		rRollAmt30	NUMERIC(22,4) NOT NULL DEFAULT 0,	--卡卡灣
		rRollAmt35	NUMERIC(22,4) NOT NULL DEFAULT 0,	--韓國
		rRollAmt40	NUMERIC(22,4) NOT NULL DEFAULT 0,	--新葡京
		rRollAmt50	NUMERIC(22,4) NOT NULL DEFAULT 0,	--威尼斯人
		rRollAmt60	NUMERIC(22,4) NOT NULL DEFAULT 0,	--永利1
		rRollAmt70	NUMERIC(22,4) NOT NULL DEFAULT 0,	--永利2
		rRollAmt80	NUMERIC(22,4) NOT NULL DEFAULT 0,	--金沙
		rRollAmt90	NUMERIC(22,4) NOT NULL DEFAULT 0	--新濠天地
	)

	----for edmx
	--DECLARE @TmpRptResult TABLE
	--(
	--	RowID		BIGINT NOT NULL DEFAULT 0,
	--	rType		NVARCHAR(3),
	--	rCompCName	NVARCHAR(30),
	--	rAgentCode	NVARCHAR(20),
	--	rAgentCodeIn varchar(14),
	--	rCardCode	NVARCHAR(10),
	--	rAgentCName NVARCHAR(30),
	--	rTotRollAmt	NUMERIC(22,4),
	--	rRollAmt10	NUMERIC(22,4) NOT NULL DEFAULT 0,	--星際
	--	rRollAmt15	NUMERIC(22,4) NOT NULL DEFAULT 0,	--蘭桂坊
	--	rRollAmt16	NUMERIC(22,4) NOT NULL DEFAULT 0,	--MGM
	--	rRollAmt17	NUMERIC(22,4) NOT NULL DEFAULT 0,	--星際3f
	--	rRollAmt18	NUMERIC(22,4) NOT NULL DEFAULT 0,	--永利3
	--	rRollAmt19	NUMERIC(22,4) NOT NULL DEFAULT 0,	--MGM33
	--	rRollAmt20	NUMERIC(22,4) NOT NULL DEFAULT 0,	--星際 (營運)
	--	rRollAmt21	NUMERIC(22,4) NOT NULL DEFAULT 0,	--銀河
	--	rRollAmt22	NUMERIC(22,4) NOT NULL DEFAULT 0,	--永利鉅星
	--	rRollAmt23	NUMERIC(22,4) NOT NULL DEFAULT 0,	--四季
	--	rRollAmt25	NUMERIC(22,4) NOT NULL DEFAULT 0,	--凱旋門
	--	rRollAmt30	NUMERIC(22,4) NOT NULL DEFAULT 0,	--卡卡灣
	--	rRollAmt35	NUMERIC(22,4) NOT NULL DEFAULT 0,	--韓國
	--	rRollAmt40	NUMERIC(22,4) NOT NULL DEFAULT 0,	--新葡京
	--	rRollAmt50	NUMERIC(22,4) NOT NULL DEFAULT 0,	--威尼斯人
	--	rRollAmt60	NUMERIC(22,4) NOT NULL DEFAULT 0,	--永利1
	--	rRollAmt70	NUMERIC(22,4) NOT NULL DEFAULT 0,	--永利2
	--	rRollAmt80	NUMERIC(22,4) NOT NULL DEFAULT 0,	--金沙
	--	rRollAmt90	NUMERIC(22,4) NOT NULL DEFAULT 0	--新濠天地
	--)
	--select * from @TmpRptResult
	

	INSERT INTO #TmpSettlePeriod(rCompNo,rPeriodCodeIn,rYear,rMonth)
		SELECT wCompNo,wPeriodCodeIn,wYear,wMonth FROM mSettlePeriod WHERE
		((@pType ='DAY' AND wCompNo IN (SELECT DISTINCT item FROM dbo.fnSplit(@pCompanies,','))) OR
		(@pType ='MTH' AND wCompNo IN (SELECT DISTINCT item FROM dbo.fnSplit(@pCompanies,',')) AND wYear+wMonth = @pYrMth) OR
		(@pType ='YER' AND wCompNo IN (SELECT DISTINCT item FROM dbo.fnSplit(@pCompanies,',')) AND wYear = @pYear))

	INSERT INTO #TmpExcludeAgentLst(rAgentCodeIn,rCompNo)
		SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr(@pCompanies)
	

	INSERT INTO #TmpRollDtlSource(RowID,rCompNo,rCompCName,rAgentCodeIn,rAgentCode,rAgentCName,
			rCardCode,rDate,rRolling ,rPeriodCodeIn,rLineGrp )
		SELECT RowID,wCompNo,wCageCName,wAgentCodeIn,wAgentCode,wCName,
		wCardCode,wDate,wRolling,wPeriodCodeIn,wLineGrp  FROM vwRollTranDtl2 WHERE
		(
			(@pType = 'DAY' AND wDate = @pFDate) OR
			(@pType = 'MTH' AND wPeriodCodeIn IN (SELECT rPeriodCodeIn FROM #TmpSettlePeriod)) OR
			(@pType = 'YER' AND wPeriodCodeIn IN (SELECT rPeriodCodeIn FROM #TmpSettlePeriod)) 
		) AND 
		wCompNo IN (SELECT DISTINCT item FROM dbo.fnSplit(@pCompanies,','))
		
	INSERT INTO #TmpRollDtl(RowID,rCompNo,rCompCName,rAgentCodeIn,rAgentCode,rAgentCName,
			rCardCode,rDate,rRolling ,rPeriodCodeIn,rLineGrp )
		SELECT RowID,rCompNo,rCompCName,rAgentCodeIn,rAgentCode,rAgentCName,
		rCardCode,rDate,rRolling,rPeriodCodeIn,rLineGrp  FROM #TmpRollDtlSource WHERE
		(
			(@pIsViewAll = 'F' AND (
				(@pLineGrp = '' AND RTRIM(CONVERT(VARCHAR,rCompNo)) + rAgentCodeIn NOT IN (SELECT RTRIM(CONVERT(VARCHAR,b.rCompNo))+b.rAgentCodeIn  FROM #TmpExcludeAgentLst b) ) OR 
				(rLineGrp = @pLineGrp    ))) OR
			(@pIsViewAll = 'T' AND 
				(
					(@pIsAllLine = 'F' AND 
						((@pLineGrp = '' AND RTRIM(CONVERT(VARCHAR,rCompNo)) + rAgentCodeIn NOT IN (SELECT RTRIM(CONVERT(VARCHAR,c.rCompNo))+c.rAgentCodeIn  FROM #TmpExcludeAgentLst c))
							OR rLineGrp = @pLineGrp)
						) OR
					(@pIsAllLine = 'T')
				)
			)
		)

	IF @pType = 'DAY'
	BEGIN
		SET @sGrpByStr = 'rAgentCode,rAgentCodeIn'
	END
	ELSE IF @pType = 'MTH'
	BEGIN
		SET @sGrpByStr = 'rAgentCode,rAgentCodeIn'
	END
	ELSE IF @pType ='YER'
	BEGIN
		SET @sGrpByStr = 'rAgentCode,rAgentCodeIn'
	END
	
	IF @pGrpCardMode = 'T'
	BEGIN
		SET @sGrpByStr = @sGrpByStr + ',rCardCode'
	END

	DECLARE Cur_1 CURSOR READ_ONLY FOR
		(SELECT wCompNo FROM mCompany WHERE wCompNo IN  
		(SELECT DISTINCT item FROM dbo.fnSplit(@pCompanies,',') ) )

	OPEN Cur_1
	FETCH NEXT FROM Cur_1 INTO @sCompNo 
	WHILE (@@FETCH_STATUS = 0)
	BEGIN	
		SET @sSQLField = @sSQLField + ',rRollAmt' + RTRIM(CONVERT(VARCHAR,@sCompNo))
		FETCH NEXT FROM Cur_1 INTO @sCompNo 
	END	
	CLOSE Cur_1
	DEALLOCATE Cur_1
		
	DECLARE Cur_2 CURSOR READ_ONLY FOR
		(SELECT wCompNo FROM mCompany WHERE wCompNo IN  
		(SELECT DISTINCT item FROM dbo.fnSplit(@pCompanies,',') ) )

	OPEN Cur_2
	FETCH NEXT FROM Cur_2 INTO @sCompNo 
	WHILE (@@FETCH_STATUS = 0)
	BEGIN	
		IF @pGrpCardMode = 'T'
		BEGIN
			SET @sSQLCardCode = ' AND a'+ RTRIM(CONVERT(VARCHAR,@sCompNo))+ '.rCardCode= a.rCardCode '
		END
	
		SET @sSQLValue = @sSQLValue + ',ISNULL((SELECT SUM(a' + RTRIM(CONVERT(VARCHAR,@sCompNo)) + 
		'.rRolling) FROM #TmpRollDtl a' + RTRIM(CONVERT(VARCHAR,@sCompNo)) + 
		' WHERE a' + RTRIM(CONVERT(VARCHAR,@sCompNo)) + 
		'.rAgentCodeIn = a.rAgentCodeIn AND rCompNo =' + RTRIM(CONVERT(VARCHAR,@sCompNo) + 
		' ' + @sSQLCardCode +
		'),0)/10000')
		FETCH NEXT FROM Cur_2 INTO @sCompNo 
	END	
	CLOSE Cur_2
	DEALLOCATE Cur_2

	IF @pGrpCardMode = 'T'
	BEGIN
		SET @sSQLQuery =  (SELECT '
			INSERT INTO #TmpRptResult(rType,rCompCName,rAgentCode,rAgentCodeIn,rAgentCName,rCardCode,rTotRollAmt'+ @sSQLField +')
			SELECT ' + dbo.fnSq(@pType) + ',MAX(rCompCName),rAgentCode,rAgentCodeIn,MAX(rAgentCName),rCardCode,
			(SELECT SUM(b.rRolling) FROM #TmpRollDtl b WHERE b.rAgentCodeIn = a.rAgentCodeIn AND b.rCardCode = a.rCardCode)/10000
			'+ @sSQLValue +'
			FROM #TmpRollDtl a GROUP BY '+ @sGrpByStr +'
			')
	END
	ELSE
	BEGIN
		SET @sSQLQuery =  (SELECT '
			INSERT INTO #TmpRptResult(rType,rCompCName,rAgentCode,rAgentCodeIn,rAgentCName,rTotRollAmt'+ @sSQLField +')
			SELECT ' + dbo.fnSq(@pType) + ',MAX(rCompCName),rAgentCode,rAgentCodeIn,MAX(rAgentCName),
			(SELECT SUM(b.rRolling) FROM #TmpRollDtl b WHERE b.rAgentCodeIn = a.rAgentCodeIn)/10000
			'+ @sSQLValue +'
			FROM #TmpRollDtl a GROUP BY '+ @sGrpByStr +'
			')	
	END

	EXEC (@sSQLQuery)
	
	SELECT * FROM #TmpRptResult
	
	
	IF OBJECT_ID('tempdb..#TmpRollDtlSource') IS NOT NULL
		DROP TABLE #TmpRollDtlSource
	IF OBJECT_ID('tempdb..#TmpRollDtl') IS NOT NULL
		DROP TABLE #TmpRollDtl
	IF OBJECT_ID('tempdb..#TmpExcludeAgentLst') IS NOT NULL
		DROP TABLE #TmpExcludeAgentLst
	IF OBJECT_ID('tempdb..#TmpSettlePeriod') IS NOT NULL
		DROP TABLE #TmpSettlePeriod
	IF OBJECT_ID('tempdb..#TmpRptResult') IS NOT NULL
		DROP TABLE #TmpRptResult
END
GO
