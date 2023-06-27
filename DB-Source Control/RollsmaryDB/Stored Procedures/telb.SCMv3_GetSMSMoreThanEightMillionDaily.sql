SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[SCMv3_GetSMSMoreThanEightMillionDaily] (
	/*
		Remark: R#57609,OP#27408,聯盟E城客上大於800萬日結SMS
			    OP#29936,集團每日客上大於800萬日結訊息
		
		2019-07-03 R#59839,OP#31457 集團每日客下大於800萬日結訊息

		exec [telb].[SCMv3_GetSMSMoreThanEightMillionDaily] '2019-04-03','W'
		exec [telb].[SCMv3_GetSMSMoreThanEightMillionDaily] '2019-04-03','L'
	*/
	@pDate DATE,
	@pTranType VARCHAR(1)  --W 客上/ L 客下
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sDetailStr NVARCHAR(MAX)

	SET @pDate = ISNULL(@pDate,GETDATE())
	
	/*dbml
	DECLARE @sRtn TABLE(
		wDetailStr NVARCHAR(MAX) NOT NULL
	)

	SELECT *
	FROM @sRtn rtn
	RETURN;
	*/

	--如果同一個客人同一日有不同貨幣，全部折合成港幣顯示
	CREATE TABLE #sCurrRate(
		wCurrCode VARCHAR(3),
		wToCurrCode VARCHAR(3),
		wFxRate DECIMAL(18,6)
	)

	CREATE TABLE #sCustomerLst(
		wAgentCodeIn VARCHAR(14),
		wCustomerRID BIGINT
	)

	CREATE TABLE #sSCMv3DetailLst(
		wRowNum BIGINT IDENTITY(1,1),
		wShowType VARCHAR(1), --D(詳情)/S(總數)
		wAgentCodeIn VARCHAR(14),
		wCustomerRID BIGINT,
		wAgentCode_Display NVARCHAR(30),
		wAgentCName NVARCHAR(50),
		wNickName NVARCHAR(40),
		wTelbCustomerNumID VARCHAR(30),
		wTelbTranVer INT,
		wRatio NUMERIC(18,4),
		wSysStatus VARCHAR(1),
		wRealWinLoss NUMERIC(18,4),
		wRealWinLossHKD NUMERIC(18,4),
		wDisplayWinLoss NUMERIC(18,4),
		wCurrCode VARCHAR(3),
		wCurrCodeCnt INT
	)

	CREATE TABLE #sPitTranDetailLst(
		wRowNum BIGINT IDENTITY(1,1),
		wAgentCodeIn VARCHAR(14),
		wAgentCode_Display NVARCHAR(30),
		wAgentCName NVARCHAR(50),
		wNickName NVARCHAR(40),
		wSysStatus VARCHAR(1),
		wDisplayWinLoss NUMERIC(18,4),
		wCurrCode VARCHAR(3),
		wCageWinLossDetailStr NVARCHAR(MAX)
	)

	CREATE TABLE #sPitWinloss ( 
		[AgentCodeIn] varchar(14), 
		[CageCodeIn] varchar(14), 
		[wCageCName] nvarchar(30), 
		[wCageLength] int, 
		[CurrCode] varchar(3), 
		[FxRate] decimal(12,6), 
		[WinLoss] decimal(18,4),
		[WinLossHKD] decimal(31,10), 
		[wSysStatus] varchar(1) 
	)

	CREATE TABLE #sPitTranWinLoss(
		wRowNum BIGINT IDENTITY(1,1),
		wAgentCodeIn VARCHAR(14),
		wCageCodeIn VARCHAR(14),
		wCageCName NVARCHAR(30),
		wMaxCageLength INT,
		wWinLossHKD NUMERIC(18,4),
		wCurrCode VARCHAR(3),
		wSysStatus VARCHAR(1)
	)

	INSERT INTO #sCurrRate
	(
	    wCurrCode,
	    wToCurrCode,
	    wFxRate
	)
	SELECT fgcla.wCurrCode, 
		   fgcla.wToCurrCode, 
		   fgcla.wFxRate_Mth
	FROM dbo.fnGetCurrList_All('', 'HKD', '', '') fgcla

	INSERT INTO #sCustomerLst
	(
	    wAgentCodeIn,
	    wCustomerRID
	)
	SELECT tt.AgentCodeIn,
		   tt.CustomerRID
	FROM SUNERP.dbo.TelebetGameHist tgh WITH(NOLOCK)
	INNER JOIN SUNERP.dbo.TelebetTran tt WITH(NOLOCK) ON tt.AdmissionID = tgh.AdmissionID
	LEFT JOIN #sCurrRate scr ON scr.wCurrCode = tt.CurrCode
	WHERE tgh.PitDate = @pDate AND
		  tgh.TranTypeCd = 'BH' AND
		  tgh.RecStatus = 'A'
	GROUP BY tt.AgentCodeIn,
		   tt.CustomerRID
	HAVING ((((COUNT(DISTINCT tt.CurrCode) > 1 OR MAX(tt.CurrCode) <> 'CNY') AND SUM(tgh.WinlossAmt * ISNULL(scr.wFxRate,1)) >= 8000000) OR
		   (COUNT(DISTINCT tt.CurrCode) = 1 AND MAX(tt.CurrCode) = 'CNY' AND SUM(tgh.WinlossAmt) >= 8000000)) AND @pTranType = 'W') OR  --如果單獨是CNY的話，CNY要大於等於8000000
		   ((((COUNT(DISTINCT tt.CurrCode) > 1 OR MAX(tt.CurrCode) <> 'CNY') AND SUM(tgh.WinlossAmt * ISNULL(scr.wFxRate,1)) <= -8000000) OR
		   (COUNT(DISTINCT tt.CurrCode) = 1 AND MAX(tt.CurrCode) = 'CNY' AND SUM(tgh.WinlossAmt) <= -8000000)) AND @pTranType = 'L')
	INSERT INTO #sSCMv3DetailLst
	(
		wShowType,
	    wAgentCodeIn,
	    wCustomerRID,
		wAgentCode_Display,
		wAgentCName,
		wNickName,
		wTelbCustomerNumID,
		wTelbTranVer,
		wRatio,
		wSysStatus,
		wRealWinLoss,
		wRealWinLossHKD,
		wDisplayWinLoss,
		wCurrCode,
		wCurrCodeCnt
	)
	SELECT 'D',
		   tt.AgentCodeIn,
		   tt.CustomerRID,
		   ma.wAgentCode_Display,
		   ma.wCName,
		   ma.wNickName,
		   mc.wTelbCustomerNumID,
		   tt.TelbTranVer,
		   CASE WHEN tt.Ratio=0 THEN 0
				WHEN tt.Ratio>0 AND tt.Ratio<= 50 THEN 50
				ELSE 100 END,
		   MAX(IIF(tt.CheckOutDT IS NULL OR ps.PitDate > @pDate,'3',IIF(tt.SysStage='309','1','2'))), --已結算1，已離場2, 在場3
		   SUM(tgh.WinlossAmt), --為了後面可能只是CNY用
		   SUM(tgh.WinlossAmt * ISNULL(scr.wFxRate,1)), --為了後面可能計算折算HKD用
		   IIF(COUNT(DISTINCT tt.CurrCode) > 1,SUM(tgh.WinlossAmt * ISNULL(scr.wFxRate,1)),SUM(tgh.WinlossAmt)),
		   IIF(COUNT(DISTINCT tt.CurrCode) > 1,'HKD',MAX(tt.CurrCode)),
		   COUNT(DISTINCT tt.CurrCode)
	FROM SUNERP.dbo.TelebetGameHist tgh WITH(NOLOCK)
	INNER JOIN SUNERP.dbo.TelebetTran tt WITH(NOLOCK) ON tt.AdmissionID = tgh.AdmissionID
	INNER JOIN #sCustomerLst scl ON scl.wAgentCodeIn = tt.AgentCodeIn AND scl.wCustomerRID = tt.CustomerRID
	LEFT JOIN SUNERP.dbo.PitShift ps WITH(NOLOCK) ON ps.CageCodeIn = IIF(tt.CageCodeIn='9700000001','3400000001',tt.CageCodeIn) AND tt.CheckOutDT BETWEEN ps.StartDT AND ps.EndDT --因為97是不會截更的，所以改為用34的截更日期
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = tt.AgentCodeIn
	INNER JOIN dbo.mCustomer mc ON mc.RowID = tt.CustomerRID
	LEFT JOIN #sCurrRate scr ON scr.wCurrCode = tt.CurrCode
	WHERE tgh.PitDate = @pDate AND
		  tgh.TranTypeCd = 'BH' AND
		  tgh.RecStatus = 'A'
	GROUP BY tt.AgentCodeIn,
		   tt.CustomerRID,
		   ma.wAgentCode_Display,
		   ma.wCName,
		   ma.wNickName,
		   mc.wTelbCustomerNumID,
		   tt.TelbTranVer,
		   CASE WHEN tt.Ratio=0 THEN 0
				WHEN tt.Ratio>0 AND tt.Ratio<= 50 THEN 50
				ELSE 100 END
	ORDER BY tt.CustomerRID,tt.TelbTranVer

	INSERT INTO #sSCMv3DetailLst
	(
	    wShowType,
	    wAgentCodeIn,
	    wCustomerRID,
	    wAgentCode_Display,
	    wAgentCName,
	    wNickName,
	    wTelbCustomerNumID,
	    wTelbTranVer,
	    wRatio,
	    wSysStatus,
	    wRealWinLoss,
	    wRealWinLossHKD,
	    wDisplayWinLoss,
	    wCurrCode,
	    wCurrCodeCnt
	)
	SELECT 'S',
		   wAgentCodeIn,
		   0,
		   sdl.wAgentCode_Display,
		   sdl.wAgentCName,
		   sdl.wNickName,
		   N'',
		   0,
		   0,
		   N'0',
		   SUM(sdl.wRealWinLoss),
		   SUM(sdl.wRealWinLossHKD),
		   IIF(COUNT(DISTINCT sdl.wCurrCode) > 1,SUM(sdl.wRealWinLossHKD),SUM(sdl.wRealWinLoss)),
		   IIF(COUNT(DISTINCT sdl.wCurrCode) > 1,'HKD',MAX(sdl.wCurrCode)),
		   COUNT(DISTINCT sdl.wCurrCode)
	FROM #sSCMv3DetailLst sdl
	GROUP BY sdl.wAgentCodeIn,
			sdl.wAgentCode_Display,
			sdl.wAgentCName,
			sdl.wNickName


	;WITH cteTmpPitTranRoll AS (
		SELECT 
			ROW_NUMBER() OVER(PARTITION BY ptr.PitTranRID ORDER BY ptr.CrtTimestamp DESC) AS RowNum, 
			pt.CompNo,
			pt.CageCodeIn,
			pt.AgentCodeIn,
			pt.CurrCode,
			ert.wFxRate AS FxRate,
			ptr.PitTranRID, 
			ptr.PitDate,
			ptr.WinLoss,
			IIF(pt.RecStatus = 'T' AND pt.CheckOutDT >= ps.StartDT AND pt.CheckOutDT <= ps.EndDT,'1','2') AS wSysStatus --離場1，在場2
		FROM SUNERP.dbo.PitTranRoll ptr WITH(NOLOCK)
		INNER JOIN SUNERP.dbo.PitTran pt WITH(NOLOCK) ON pt.RowID = ptr.PitTranRID
		INNER JOIN dbo.eRollTran ert WITH(NOLOCK) ON pt.RollTranNo = ert.wTranNo
		INNER JOIN SUNERP.dbo.PitShift ps WITH(NOLOCK) ON ps.CompNo = pt.CompNo AND ps.CageCodeIn = pt.CageCodeIn AND ps.PitDate = ptr.PitDate
		LEFT JOIN SUNERP.dbo.TelebetTran tt WITH(NOLOCK) ON tt.AdmissionID = pt.AdmissionID
		WHERE ptr.PitDate = @pDate AND
			 tt.AdmissionID IS NULL AND
			 (
				pt.RecStatus = 'A' AND pt.CheckInDT <= ps.EndDT OR-- 個更完結前入場
				(
					pt.RecStatus = 'T' AND 
					((pt.CheckOutDT >= ps.StartDT AND pt.CheckOutDT <= ps.EndDT) -- 當日離場
					OR (pt.CheckInDT <= ps.StartDT AND pt.CheckOutDT > ps.EndDT) -- 已離場 + 當日在場
					OR (pt.CheckInDT >= ps.StartDT AND pt.CheckInDT <= ps.EndDT) -- 已離場 + 當日入場
					OR (pt.CheckOutDT < ps.StartDT AND pt.IsNextShiftCheckOut = 'Y' AND pt.CheckOutPitDate >= ps.PitDate) -- 已離場 + 跨更離場 * 有唔同要留意
					)
		        )
		     ) AND
			 pt.RecStatus <> 'D'
	)
	INSERT INTO #sPitWinloss
	(
		AgentCodeIn,
		CageCodeIn,
		wCageCName,
		wCageLength,
		CurrCode,
		FxRate,
		WinLoss,
		WinLossHKD,
		wSysStatus
	)
	SELECT 
		ptr.AgentCodeIn,
		ptr.CageCodeIn,
		mcg.wCName AS wCageCName,
		ISNULL(LEN(mcg.wCName),0) AS wCageLength,
		ptr.CurrCode,
		ptr.FxRate,
		ptr.WinLoss AS WinLoss,
		(ptr.WinLoss * ptr.FxRate) AS WinLossHKD,
		ptr.wSysStatus
	FROM cteTmpPitTranRoll ptr
	INNER JOIN dbo.mAgent ma ON ptr.AgentCodeIn = ma.wAgentCodeIn
	INNER JOIN dbo.mCage mcg ON mcg.wCageCodeIn = ptr.CageCodeIn
	WHERE ptr.RowNum = 1

	;WITH ctePitWinlossMoreThanEightMillionAgent AS(
		SELECT cpw.AgentCodeIn AS wAgentCodeIn,
			   MAX(cpw.wCageLength) AS wMaxCageLength
		FROM #sPitWinloss cpw
		GROUP BY cpw.AgentCodeIn
		HAVING (SUM(cpw.WinLossHKD) >= 8000000 AND @pTranType = 'W') OR 
			   (SUM(cpw.WinLossHKD) <= -8000000 AND @pTranType = 'L')
	)
	INSERT INTO #sPitTranWinLoss
	(
	    wAgentCodeIn,
	    wCageCodeIn,
		wCageCName,
		wMaxCageLength,
	    wWinLossHKD,
		wCurrCode,
	    wSysStatus
	)
	SELECT cpw.AgentCodeIn,
		   cpw.CageCodeIn,
		   cpw.wCageCName,
		   cpwmtema.wMaxCageLength,
		   SUM(cpw.WinLossHKD),
		   'HKD',
		   MAX(cpw.wSysStatus)
	FROM ctePitWinlossMoreThanEightMillionAgent cpwmtema
	INNER JOIN #sPitWinloss cpw 
		ON cpw.AgentCodeIn = cpwmtema.wAgentCodeIn
	GROUP BY cpw.AgentCodeIn,
			 cpw.CageCodeIn,
			 cpw.wCageCName,
			 cpwmtema.wMaxCageLength
	HAVING SUM(cpw.WinLossHKD) <> 0
	ORDER BY cpw.AgentCodeIn, MAX(cpw.wSysStatus) DESC,cpw.wCageCName

	INSERT INTO #sPitTranDetailLst
	(
	    wAgentCodeIn,
	    wAgentCode_Display,
	    wAgentCName,
	    wNickName,
	    wSysStatus,
	    wDisplayWinLoss,
	    wCurrCode,
		wCageWinLossDetailStr
	)
	SELECT 
		ptw.wAgentCodeIn,
		ma.wAgentCode_Display,
		ma.wCName,
		ma.wNickName, 
		MAX(ptw.wSysStatus),
		SUM(ptw.wWinLossHKD),
	   'HKD',
	    N''
	FROM #sPitTranWinLoss ptw
	INNER JOIN Rollsmary.dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = ptw.wAgentCodeIn
	GROUP BY ptw.wAgentCodeIn,
			ma.wAgentCode_Display,
			ma.wCName,
			ma.wNickName

	;WITH ctePitTranCageDetail AS(
		SELECT ptwa.wAgentCodeIn,
			   wCageWinLossDetailStr =REPLACE((STUFF((SELECT CONCAT(',—',ptwd.wCageCName,N':',IIF(ptwd.wWinLossHKD >= 0,N'客上',N'客下'),FORMAT(ABS(ptwd.wWinLossHKD) / 10000.0, '#,##0.####'), N'萬',ptwd.wCurrCode,CASE ptwd.wSysStatus WHEN '1' THEN N'(離場)'
																																																										 WHEN '2' THEN N'(在場)'
																																																										 ELSE N'' END)   
											   FROM #sPitTranWinLoss ptwd
											   WHERE ptwd.wAgentCodeIn = ptwa.wAgentCodeIn
											   ORDER BY ptwd.wRowNum  
											   FOR XML PATH('')), 1, 0, '')),',—',CONCAT(CHAR(13),CHAR(10),'—'))
		FROM #sPitTranWinLoss ptwa
		GROUP BY ptwa.wAgentCodeIn 
	)
	UPDATE sptd
	SET sptd.wCageWinLossDetailStr = cptcd.wCageWinLossDetailStr
    FROM #sPitTranDetailLst sptd
	INNER JOIN ctePitTranCageDetail cptcd ON cptcd.wAgentCodeIn = sptd.wAgentCodeIn


	--聯盟E城
	IF EXISTS(SELECT 1 FROM #sSCMv3DetailLst)
	BEGIN
		SET @sDetailStr = CONCAT(N'<<聯盟E城>>',CHAR(13),CHAR(10))

		;WITH cteSCMv3DetailLst AS(
			SELECT ROW_NUMBER() OVER(ORDER BY sdl.wAgentCodeIn,sdl.wShowType,sdl.wCustomerRID,sdl.wTelbTranVer DESC) AS wRowNum,
				   ROW_NUMBER() OVER(PARTITION BY sdl.wAgentCodeIn ORDER BY sdl.wShowType,sdl.wCustomerRID,sdl.wTelbTranVer) AS wInnerRowNum,
				   sdl.wShowType,
				   sdl.wAgentCodeIn,
				   sdl.wCustomerRID,
				   sdl.wAgentCode_Display,
				   sdl.wAgentCName,
				   sdl.wNickName,
				   sdl.wTelbCustomerNumID,
				   sdl.wTelbTranVer,
				   sdl.wRatio,
				   sdl.wSysStatus,
				   sdl.wRealWinLoss,
				   sdl.wRealWinLossHKD,
				   sdl.wDisplayWinLoss,
				   sdl.wCurrCode,
				   sdl.wCurrCodeCnt
			FROM #sSCMv3DetailLst sdl
			
		)
		SELECT @sDetailStr = CONCAT(@sDetailStr,IIF(wRowNum = 1,'',CONCAT(CHAR(13),CHAR(10),CHAR(13),CHAR(10))),
								IIF(sdl.wShowType='D',
									CONCAT(IIF(sdl.wInnerRowNum>1,N'',CONCAT(N'[',sdl.wAgentCode_Display,N']',N'(rollsmary://',sdl.wAgentCodeIn,')',' ',sdl.wAgentCName,IIF(ISNULL(sdl.wNickName,'')='','',CONCAT('(',sdl.wNickName,')')),CHAR(13),CHAR(10))),
									N'電投方式:',CASE sdl.wTelbTranVer WHEN 1 THEN N'電投' 
																	  WHEN 2 THEN N'好E投'
																	  ELSE N'' END,CHAR(13),CHAR(10),
									N'會員帳號:',sdl.wTelbCustomerNumID,CHAR(13),CHAR(10),
									N'佔成:',CASE sdl.wRatio WHEN 0 THEN N'零佔'
															 WHEN 50 THEN N'半佔'
															 WHEN 100 THEN N'全佔' 
															 ELSE N'' END,CHAR(13),CHAR(10),
									IIF(sdl.wDisplayWinLoss >= 0,N'客上:',N'客下:'),IIF(sdl.wCurrCodeCnt>1,N'(折算港幣)',N''),FORMAT(ABS(sdl.wDisplayWinLoss) / 10000.0, '#,##0.####'), N'萬',sdl.wCurrCode,CASE sdl.wSysStatus WHEN '1' THEN N'(已結算)'
																																																					WHEN '2' THEN N'(已離場)'
																																																					WHEN '3' THEN N'(在場)' 
																																																					ELSE N'' END) ,
									CONCAT(IIF(sdl.wDisplayWinLoss >= 0,N'總客上:',N'總客下:'),IIF(sdl.wCurrCodeCnt>1,N'(折算港幣)',N''),FORMAT(ABS(sdl.wDisplayWinLoss) / 10000.0, '#,##0.####'), N'萬',sdl.wCurrCode)))
		FROM cteSCMv3DetailLst sdl
		ORDER BY sdl.wRowNum
	END

	--現場
	IF EXISTS(SELECT 1 FROM #sPitTranDetailLst)
	BEGIN
		SET @sDetailStr = CONCAT(@sDetailStr,IIF(ISNULL(@sDetailStr,'') = '','',CONCAT(CHAR(13),CHAR(10),CHAR(13),CHAR(10))),N'<<現場>>',CHAR(13),CHAR(10))

		SELECT @sDetailStr = CONCAT(@sDetailStr,IIF(wRowNum = 1,'',CONCAT(CHAR(13),CHAR(10),CHAR(13),CHAR(10))),
								CONCAT(N'[',ptdl.wAgentCode_Display,N']',N'(rollsmary://',ptdl.wAgentCodeIn,')',' ',ptdl.wAgentCName,IIF(ISNULL(ptdl.wNickName,'')='','',CONCAT('(',ptdl.wNickName,')')),CHAR(13),CHAR(10),
								IIF(ptdl.wDisplayWinLoss >= 0,N'總客上:',N'總客下:'),FORMAT(ABS(ptdl.wDisplayWinLoss) / 10000.0, '#,##0.####'), N'萬',ptdl.wCurrCode,CASE ptdl.wSysStatus WHEN '1' THEN N'(離場)'
																																										   WHEN '2' THEN N'(在場)'
																																										   ELSE N'' END, ptdl.wCageWinLossDetailStr) 
								)
		FROM #sPitTranDetailLst ptdl
		ORDER BY ptdl.wRowNum
	END

	SET @sDetailStr = CONCAT(IIF(@pTranType = 'L',N'客下大於800萬日結',N'客上大於800萬日結'),CHAR(13),CHAR(10),CONVERT(varchar(20), @pDate, 120),CHAR(13),CHAR(10),CHAR(13),CHAR(10),ISNULL(@sDetailStr,IIF(@pTranType = 'L',N'--本日沒有客下大於等於800萬名單--',N'--本日沒有客上大於等於800萬名單--')))

	SELECT @sDetailStr AS wDetailStr

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
	IF OBJECT_ID('tempdb..#sCustomerLst') IS NOT NULL
		DROP TABLE #sCustomerLst
	IF OBJECT_ID('tempdb..#sSCMv3DetailLst') IS NOT NULL
		DROP TABLE #sSCMv3DetailLst
	IF OBJECT_ID('tempdb..#sPitTranDetailLst') IS NOT NULL
		DROP TABLE #sPitTranDetailLst
	IF OBJECT_ID('tempdb..#sPitTranWinLoss') IS NOT NULL
		DROP TABLE #sPitTranWinLoss
END
GO
