SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [apiGet].[SUN_GetAgentSummaryDetail]
(	
	/*
	Uo Apps 2015, 
	1.2   Get Agent Rolling Detail
	1.3   Get Agent Win Loss Detail
	列出本戶/下線的轉碼/上下數明細

	2019-05-29 FIX細數與大數對不上問題,按大數winloss從PitTranRoll取
	2019-06-04 按大數方式取winloss 
	*/
	-- exec [apiGet].[SUN_GetAgentSummaryDetail] '5000012026', 'HKD', 'ROLL', 'N','201405','B'
	-- exec [apiGet].[SUN_GetAgentSummaryDetail] '5000012026', 'CNY', 'ROLL', 'N','201405','All'
	-- exec [apiGet].[SUN_GetAgentSummaryDetail] '1000010180', 'HKD', 'WIN', 'N','201410'
	-- exec [apiGet].[SUN_GetAgentSummaryDetail] '1000010180', '', 'WIN', 'N','201410'
	-- exec [apiGet].[SUN_GetAgentSummaryDetail] '1000048718', '', 'ROLL_INS', 'Y','201510'

	@pAgentCodeIn	VARCHAR(14),				-- 戶口 (必填)
	@pCurrCode		VARCHAR(3) = '',			-- 貨幣  HKD, CNY, PHP, AUD, KRW, ''顯示全部
	@pShowType		VARCHAR(10),				-- WINLOSS:上下數, ROLL:轉碼, ROLL_INS:即出轉碼
	@pShowSubLevel	CHAR(1) = 'N',				-- N: 單一, Y:下線(不包括自己)
	@pYearMth		VARCHAR(6)='',				-- YYYY MM, @pYearMth='' = 當月
	@pType          VARCHAR(3)=''               --2018-05-31 OP#19539  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 轉碼類型
	--2018-06-25  @pType 1.沒Pass:  只出All  2.Pass"":  出All, A,  B 3.Pass什么出什么:  All,  出All,   A出A,  B出B)
	--@pLocationGrp varchar(15),
	--@pLocation	  AS VARCHAR(50) = 'macau'	
)
AS
BEGIN
	SET NOCOUNT ON
	
	--FOR DBML
	
	--declare  @sRtnLst as TABLE
	--(
 --   	wAgentCodeIn		VARCHAR(14),						-- 戶口CodeIn
	--	wAgentCode			NVARCHAR(20),						-- 戶口
	--	wAgentCName			NVARCHAR(50),						-- 戶口 中文名
	--	wCurrCode			VARCHAR(3),							-- 貨幣
	--	wCurrCName			NVARCHAR(50),						-- 貨幣 中文名
	--	wCurrCode_TT		VARCHAR(50),						-- CurrCode Translate Type
	--	wDate				DATE,								-- 日期
	--	wTranNo				VARCHAR(14),						-- 轉碼單編號
 --       wAmt				NUMERIC(18,4) default 0,			-- 金額
 --       wType				VARCHAR(3)					   --2018-05-28 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type

	--);
	--select * from @sRtnLst return
	
    CREATE TABLE #subAgentCodeInRolling
	(
		wAgentCodeIn varchar(14)
	)

	DECLARE
    	@sAgentCodeIn varchar(14)

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sYearMth varchar(6)
	Declare @pYear varchar(4),@pMonth varchar(2)
	DECLARE @sSameAgentCodeIn varchar(14) = ''
	Declare @sCutOffDate Datetime



	-- User Assigned YYYYMM
	If @pYearMth !=''
	begin
		Set @sCutOffDate = convert(datetime, @pYearMth+'01', 112)
	end
	ELSE
	BEGIN
		-- Get Current Date of Shift
		SET @sCutOffDate = CONVERT(DATE, GETDATE())
	END

	SET @sYearMth = convert(varchar(4),Year(@sCutOffDate)) + right('0' + cast(month(@sCutOffDate) as varchar(2)),2);
	set @pYear = convert(varchar(4),Year(@sCutOffDate))
	set @pMonth = right('0' + cast(month(@sCutOffDate) as varchar(2)),2)
	
	--######Testing purpose
	--IF @@SERVERNAME = 'V2-DB01'
	--BEGIN
	--	SET @sYearMth = '201405';
	--	set @pYear = '2014'
	--	set @pMonth = '05'
	--END

	DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

	 SET @sAgentCodeIn = @pAgentCodeIn
	--------------------------------------------------------------------------------------------------------------------------------
    -- GET 下線戶口 / 本戶
	IF (@pShowSubLevel = 'N')
	BEGIN
		SET @sSameAgentCodeIn = @sAgentCodeIn
	END
	--print '1 ' +cast(sysdatetime() as varchar)

	--SELECT * INTO #subAgentCodeInRolling FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y', @sSameAgentCodeIn, @sAgentCodeIn, 0, 'N')
	
 --   --------------------------------------------------------------------------------------------------------------------------------
	--CREATE NONCLUSTERED INDEX IDX_SUBAGENTCODELIST ON  #subAgentCodeInRolling (wAgentCodeIn)
	
		insert into #subAgentCodeInRolling(wAgentCodeIn)	
			SELECT 
				wAgentCodein 
			FROM 
				RollsMary.dbo.mAgentLevel with (index(PK_Agent) nolock)
			WHERE 
				wLvlAgentCodeIn = @pAgentCodeIn 
			AND 
				((wExpireYearMth >= @sYearMth and wEffectYearMth <= @sYearMth )   or isNull(wExpireYearMth,'') = '') 
			AND
        		(   (@pShowSubLevel='N' AND wAgentCodeIn  = @pAgentCodeIn) 
				  OR 
				    (@pShowSubLevel='Y' AND wAgentCodeIn != @pAgentCodeIn)
				)
			GROUP BY 
				wAgentCodein
			
	--print '2 ' +cast(sysdatetime() as varchar)

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = RollsMary.dbo.fnGetUseArch(@sYearMth + '01')
	
	-- Return Rolling
	IF (@pShowType = 'ROLL')
	BEGIN
		;WITH cteAllRollTran AS
		(
			SELECT RowID, wAgentCodeIn, wTranNo, wDate, wShowType FROM RollsMary.arch.vwRollTran WITH (NOLOCK) WHERE @sUseArch = 'Y'
			UNION ALL
			SELECT RowID, wAgentCodeIn, wTranNo, wDate, wShowType FROM RollsMary.dbo.eRollTran WITH (NOLOCK)
		), cteAllRollTranDtl AS
		(
			SELECT RowID, wAgentCodeIn, wRolling, wCurrCode, wTranNo, wYear, wMonth FROM RollsMary.arch.vwRollTranDtl WITH (NOLOCK) WHERE @sUseArch = 'Y'
			UNION ALL
			SELECT RowID, wAgentCodeIn, wRolling, wCurrCode, wTranNo, wYear, wMonth  FROM RollsMary.dbo.eRollTranDtl WITH (NOLOCK)
		),cteRollTranDtlRatio AS --2018-06-05 OP#19539 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 轉碼類型
		(
			SELECT RowID, wReferRID ,wRollInput  FROM RollsMary.arch.vwRollTranDtlRatio WITH (NOLOCK) WHERE @sUseArch = 'Y'
			UNION ALL
			SELECT RowID, wReferRID,wRollInput  FROM RollsMary.dbo.eRollTranDtlRatio WITH (NOLOCK) 
		),
		cteRoll AS (
    	 SELECT 
			rt.wAgentCodeIn,
			rt.wTranNo,
			MAX(rtd.wCurrCode) AS wCurrCode,
			MAX(rt.wDate) AS wDate,
			--SUM(rtdr.wRollInput) AS wRoll, --2018-06-05 OP#19539
			SUM(rtd.wRolling) AS wRoll, --2018-07-11 OP#20467 參考sp:GetAgentSummary_RollingAmt,查數易的轉碼概況
			SUM(CASE WHEN ISNULL(rt.wShowType,'') IN ('','BX','E') THEN rtd.wRolling ELSE 0 END) AS wRollA,  -- 2018-05-28 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
			SUM(CASE WHEN ISNULL(rt.wShowType,'') IN ('B','BG','BE') THEN rtd.wRolling ELSE 0 END) AS wRollB, -- 2018-05-28 OP#19300 
    	    wType = CASE WHEN ISNULL(rt.wShowType,'') IN ('','BX','E') THEN 'A' WHEN ISNULL(rt.wShowType,'') IN ('B','BG','BE') THEN 'B' END
		FROM
		--	cteRollTranDtlRatio rtdr WITH(NOLOCK)
		--INNER JOIN 
        	cteAllRollTranDtl rtd WITH (NOLOCK) --ON rtdr.wReferRID = rtd.RowID
		INNER JOIN
        	cteAllRollTran rt WITH (NOLOCK) ON rt.wTranNo=rtd.wTranNo
		WHERE 		
        	rtd.wYear = @pYear AND rtd.wMonth = @pMonth
		AND
			rtd.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #subAgentCodeInRolling)
		AND
			(
			 (@pShowSubLevel = 'Y' AND rtd.wAgentCodeIn <> @sAgentCodeIn) OR 
			 (@pShowSubLevel = 'N' AND rtd.wAgentCodeIn = @sAgentCodeIn)
			)
		AND
			(@pCurrCode = '' OR @pCurrCode = rtd.wCurrCode)
		AND 
			ISNULL(rt.wShowType,'') IN ('','BX','B','BG','E','BE')
        GROUP BY rt.wAgentCodeIn, rt.wTranNo,CASE WHEN ISNULL(rt.wShowType,'') IN ('','BX','E') THEN 'A' WHEN ISNULL(rt.wShowType,'') IN ('B','BG','BE') THEN 'B' END
		),cteAll AS  
		(
		     SELECT wAgentCodeIn,wTranNo,wCurrCode,wDate,wRoll AS wRoll,wType = 'All'FROM cteRoll AS r WHERE wRoll <> 0 AND (ISNULL(@pType,'') = 'All' OR ISNULL(@pType,'') = '')
		   UNION ALL -- 2018-05-28 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
			 SELECT wAgentCodeIn,wTranNo,wCurrCode,wDate,wRollA AS wRoll,wType = 'A' FROM cteRoll AS r WHERE wRoll <> 0 AND (ISNULL(@pType,'') = 'A' OR (@pType IS NOT NULL AND @pType = '')) AND wType = 'A' --2018-06-25  @pType 1.沒Pass:  只出All  2.Pass"":  出All, A,  B 3.Pass什么出什么:  All,  出All,   A出A,  B出B)
           UNION ALL -- 2018-05-28 OP#19300 
			 SELECT wAgentCodeIn,wTranNo,wCurrCode,wDate,wRollB AS wRoll,wType = 'B' FROM cteRoll AS r WHERE wRoll <> 0 AND (ISNULL(@pType,'') = 'B' OR (@pType IS NOT NULL AND @pType = '')) AND wType = 'B' --2018-06-25  @pType 1.沒Pass:  只出All  2.Pass"":  出All, A,  B 3.Pass什么出什么:  All,  出All,   A出A,  B出B)
		)
		SELECT m.wAgentCode AS wAgentCode, m.wAgentCodeIn AS wAgentCodeIn, m.wCName AS wAgentCName,
			   r.wCurrCode AS wCurrCode,'TT_CURRENCY' AS wCurrCode_TT, l.wTitle AS wCurrCName, r.wRoll AS wAmt, r.wTranNo AS wTranNo, r.wDate AS wDate, 
			   r.wType
		FROM
			cteAll r
		    
		INNER JOIN
			RollsMary.dbo.mAgent m WITH (INDEX(mAgent_idx2) NOLOCK) ON m.wAgentCodeIn = r.wAgentCodeIn
		LEFT JOIN
			RollsMary.dbo.mLookUp l WITH (NOLOCK) ON r.wCurrCode = l.wCode AND l.wType = 'ACCT_CURR_CODE'
		--where 
		--	r.wRoll<>0
		ORDER BY 
			r.wDate DESC
 
	END
	-- return WinLoss 
	ELSE IF (@pShowType = 'WIN')
	BEGIN
	    --2019-06-04 按大數方式取winloss 
		;WITH cteTmpPitWinLoss AS (
		SELECT 
			ROW_NUMBER() OVER(PARTITION BY ptr.PitTranRID, ptr.PitDate ORDER BY ptr.CrtTimestamp DESC) AS RowNum,
			pt.CompNo,
			pt.CageCodeIn,
			pt.RollTranNo,
			ptr.PitTranRID,
			ptr.WinLoss, 
			ptr.PitDate,
			ptr.PitYear, 
			ptr.PitMonth			
		FROM SUNERP.dbo.PitTranRoll ptr WITH (NOLOCK) 
		INNER JOIN SUNERP.dbo.PitTran pt WITH (NOLOCK) 
			ON pt.RowID = ptr.PitTranRID
		LEFT JOIN SUNERP.dbo.TelebetTran tt WITH (NOLOCK) 
			ON tt.AdmissionID = pt.AdmissionID
		WHERE 
			pt.RecStatus <> 'D'
		    AND tt.AdmissionID IS NULL
			AND ptr.PitYear + ptr.PitMonth = @sYearMth
			AND 
			(
			 (@pShowSubLevel = 'Y' AND pt.AgentCodeIn <> @sAgentCodeIn) OR 
			 (@pShowSubLevel = 'N' AND pt.AgentCodeIn = @sAgentCodeIn)
			)
			AND (@pCurrCode = '' OR @pCurrCode = pt.CurrCode)
		),
		ctePitWinLoss AS (
			SELECT 
                ct.CompNo,
                ct.CageCodeIn,
                ct.RollTranNo,
                ct.PitTranRID,
                ct.WinLoss,
                ct.PitDate,
                ct.PitYear,
                ct.PitMonth
			FROM cteTmpPitWinLoss ct
			WHERE ct.RowNum = 1
		),
	    cteAllRollTran AS
		(
			SELECT RowID, wAgentCodeIn, wTranNo, wDate, wShowType, wPeriodCodeIn, wCurrCode, wTelbSessionID FROM RollsMary.arch.vwRollTran WITH (NOLOCK) WHERE @sUseArch = 'Y'
			UNION ALL
			SELECT RowID, wAgentCodeIn, wTranNo, wDate, wShowType, wPeriodCodeIn, wCurrCode, wTelbSessionID FROM RollsMary.dbo.eRollTran WITH (NOLOCK)
		)
		SELECT tpt.PitTranRID,tpt.PitDate, tpt.PitYear, tpt.PitMonth,SUM(tpt.WinLoss) AS WinLoss ,tpt.CompNo, tpt.CageCodeIn
		INTO #tmpPitTranRoll  
		FROM ctePitWinLoss tpt
		INNER JOIN cteAllRollTran rt ON tpt.RollTranNo = rt.wTranNo
		INNER JOIN #subAgentCodeInRolling AS al ON rt.wAgentCodeIn = al.wAgentCodeIn
		GROUP BY tpt.PitTranRID,tpt.PitDate,tpt.PitYear, tpt.PitMonth,tpt.CompNo, tpt.CageCodeIn

		SELECT tt.AdmissionID --取得開數 Agent wRatio =0, 有B數單爲偷食
		INTO #TelebetTranAPlayBEX
		FROM SUNERP.dbo.TelebetTran tt
		INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
		INNER JOIN RollsMary.dbo.eBPlayTran ebpt ON ebpt.wRefNo = ttpti.RefNo
		INNER JOIN RollsMary.dbo.eBPlayTranAgent ebpta ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
		INNER JOIN #subAgentCodeInRolling al ON tt.AgentCodeIn = al.wAgentCodeIn
		WHERE ebpta.wRatio = 0

		--取出相關的好易投紀錄及其B數率以確定該紀錄為A/B數:
		;WITH cteAllBPlayTran AS
		(
			SELECT wRefNo, RowID FROM RollsMary.dbo.eBPlayTran AS ebpt
			UNION ALL
			SELECT wRefNo, RowID FROM RollsMary.arch.vwBPlayTran AS vbpt
		),  cteAllBPlayTranAgent AS 
		(
			SELECT wRatio, wBPlayTranRID FROM RollsMary.dbo.eBPlayTranAgent AS ebpta
			UNION ALL
			SELECT wRatio, wBPlayTranRID FROM RollsMary.arch.vwBPlayTranAgent AS vbpta
		),cteAllTelebetTran AS (
			SELECT RowID, wAgentCodeIn, wSessionID, wRatio, wCurrCode FROM RollsMary.dbo.eTelebetTran AS ett WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wSessionID, wRatio, wCurrCode  FROM RollsMary.arch.vwTelebetTran AS vtt WITH (nolock) WHERE @sUseArch = 'Y'
		), cteBPlayRatio AS
		(
			SELECT SUM(bpta.wRatio) AS wRatio, bpta.wBPlayTranRID FROM
			cteAllBPlayTranAgent bpta
			GROUP BY bpta.wBPlayTranRID
		), cteAllTelebetTranDtl AS (
			SELECT RowID, wTelebetTranRid, wBPlayRefNo, wType
			FROM RollsMary.dbo.eTelebetTranDtl AS ettd WITH (nolock)
			UNION ALL
			SELECT RowID, wTelebetTranRid, wBPlayRefNo, wType
			FROM RollsMary.arch.vwTelebetTranDtl AS vttd WITH (nolock)
		), cteAllTelebetTranInfo_EasyBet AS (
			SELECT RowID, wSessionID, wType, wYearMth, wDate, wCompNo, wCageCodeIn
			FROM RollsMary.dbo.eTelebetTranInfo_EasyBet AS ettieb WITH (nolock)
			UNION ALL
			SELECT RowID, wSessionID, wType, wYearMth, wDate, wCompNo, wCageCodeIn
			FROM RollsMary.arch.vwTelebetTranInfo_EasyBet AS vttieb WITH (nolock) WHERE @sUseArch = 'Y'
		), cteTelebetTranDtlBPlay AS (
			SELECT wTelebetTranRid, MAX(wBPlayRefNo) AS wBPlayRefNo
			FROM cteAllTelebetTranDtl ettd
			WHERE ettd.wType = 'FUND_IN' 
			Group by wTelebetTranRid
		)
		SELECT ettieb.wSessionID, ISNULL(bpta.wRatio, ett.wRatio) AS wBPlayRatio
		INTO #sTelebetSessionBPlay
		FROM cteAllTelebetTranInfo_EasyBet ettieb
		INNER JOIN cteAllTelebetTran ett ON ett.wSessionID = ettieb.wSessionID
		INNER JOIN cteTelebetTranDtlBPlay ettd ON ettd.wTelebetTranRid = ett.RowID
		INNER JOIN #subAgentCodeInRolling al ON ett.wAgentCodeIn = al.wAgentCodeIn 
		LEFT JOIN  RollsMary.dbo.eRollTran ert  WITH (NOLOCK) ON ert.wTelbSessionID = ettieb.wSessionID 
		INNER JOIN RollsMary.dbo.mSettlePeriod s WITH (INDEX(PK_Period) NOLOCK) ON s.wPeriodCodeIn =ert.wPeriodCodeIn   
		LEFT JOIN cteAllBPlayTran bpt ON bpt.wRefNo = ettd.wBPlayRefNo
		LEFT JOIN cteBPlayRatio bpta ON bpta.wBPlayTranRID = bpt.RowID
		WHERE ettieb.wType = 'DAY_END_SETTLE'
		AND YEAR(ettieb.wDate) * 100+ MONTH(ettieb.wDate) = @sYearMth
				   AND 
					(
						 (@pShowSubLevel = 'Y' AND ett.wAgentCodeIn <> @sAgentCodeIn) OR 
						 (@pShowSubLevel = 'N' AND ett.wAgentCodeIn = @sAgentCodeIn)
					)
					AND (@pCurrCode = '' OR @pCurrCode = ett.wCurrCode)
		GROUP BY ettieb.wSessionID, ISNULL(bpta.wRatio, ett.wRatio)

		;WITH cteAllRollTran AS
		(
		   SELECT CASE WHEN ert.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE ert.wShowType END AS wShowType, 
		          wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode,wPeriodCodeIn,wDate ,wRefNoBPlay,wCompNo,wCageCodeIn,wShift
		   FROM RollsMary.dbo.eRollTran AS ert WITH (NOLOCK)
		   LEFT JOIN #TelebetTranAPlayBEX ttapb ON wTelbSessionID = ttapb.AdmissionID
		   UNION ALL
		   SELECT wShowType, wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode,wPeriodCodeIn,wDate,wRefNoBPlay,wCompNo,wCageCodeIn,wShift FROM RollsMary.arch.vwRollTran AS vrt WITH (NOLOCK) WHERE @sUseArch = 'Y'
		),cteAllBPlayTran AS (
		   SELECT wRefNo,wShift,wDate, wAgentCodeIn, wCompNo, wCageCodeIn, wCurrCode, wWinLoss, wTelbSessionID, wPeriodCodeIn, wStatus, ISNULL(wIsSecretPlay, 'N') AS wIsSecretPlay 
		   FROM RollsMary.dbo.eBPlayTran AS ebpt WITH (NOLOCK)
		   LEFT JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.PlayType = 'BPLAY' AND ebpt.wRefNo = ttpti.RefNo --不包括E城B單
		   WHERE ttpti.RowID IS NULL
		   UNION ALL
		   SELECT wRefNo,wShift,wDate, wAgentCodeIn, wCompNo, wCageCodeIn, wCurrCode, wWinLoss, wTelbSessionID, wPeriodCodeIn, wStatus, ISNULL(wIsSecretPlay, 'N') AS wIsSecretPlay 
		   FROM RollsMary.arch.vwBPlayTran AS vbpt WITH (NOLOCK)  WHERE @sUseArch = 'Y'
       ),cteWinLossAPlay AS
		(
		   SELECT ert.wAgentCodeIn,
				  ert.wTranNo, 
				  CASE WHEN ISNULL(pt.CurrCode, '') = '' THEN 'HKD' ELSE pt.CurrCode END AS wCurrCode,
				  ert.wDate,
				  wWinLoss = SUM(ptr.WinLoss)
		   FROM #tmpPitTranRoll ptr  WITH (NOLOCK)
		   INNER JOIN SUNERP.dbo.PitTran AS pt ON ptr.PitTranRID = pt.RowID  
		   INNER JOIN cteAllRollTran AS ert WITH (NOLOCK) ON ert.wTranNo = pt.RollTranNo	
		   INNER JOIN #subAgentCodeInRolling al ON ert.wAgentCodeIn = al.wAgentCodeIn   
		   INNER JOIN RollsMary.dbo.mSettlePeriod AS msp WITH (NOLOCK) ON ptr.CompNo = msp.wCompNo
													 AND ptr.CageCodeIn = msp.wCageCodeIn
													 AND ptr.PitYear = msp.wYear
													 AND ptr.PitMonth = msp.wMonth
		   WHERE ISNULL(ert.wShowType, '') IN ('', 'BX', 'BEX', 'E')
		       --AND ptr.pitYear + ptr.pitMonth = @sYearMth
			   AND 
				(
					 (@pShowSubLevel = 'Y' AND ert.wAgentCodeIn <> @sAgentCodeIn) OR 
					 (@pShowSubLevel = 'N' AND ert.wAgentCodeIn = @sAgentCodeIn)
				)
				AND (@pCurrCode = '' OR @pCurrCode = pt.CurrCode)
				AND pt.RecStatus <>'D'
		   GROUP BY ert.wAgentCodeIn,ert.wTranNo, CASE WHEN ISNULL(pt.CurrCode, '') = '' THEN 'HKD' ELSE pt.CurrCode END,ert.wDate
		),
		cteTmpBPlayRoll AS (
			SELECT 
				ROW_NUMBER() OVER(PARTITION BY ert.wRefNoBPlay ORDER BY ert.wOutDateTime DESC) AS RowNum,
				ert.wTranNo,
				ert.wRefNoBPlay,
				ert.wDate
			FROM Rollsmary.dbo.eRollTran ert WITH (NOLOCK)
			WHERE 
				(
					 (@pShowSubLevel = 'Y' AND ert.wAgentCodeIn <> @sAgentCodeIn) OR 
					 (@pShowSubLevel = 'N' AND ert.wAgentCodeIn = @sAgentCodeIn)
				)
				AND (@pCurrCode = '' OR @pCurrCode = ert.wCurrCode)
				AND ISNULL(ert.wRefNoBPlay, '') <> ''
		)
		,
		cteBPlayRoll AS (
			SELECT 
                ctr.wTranNo,
                ctr.wRefNoBPlay,
                ctr.wDate 
			FROM cteTmpBPlayRoll ctr
			WHERE ctr.RowNum = 1
		),cteWinLossBPlay AS
		(
		   SELECT
			  ebpt.wAgentCodeIn,
			  ert.wTranNo, 
			  ebpt.wCurrCode,
			  ert.wDate,
			  wWinLoss = SUM(CASE WHEN ebpt.wIsSecretPlay = 'N' THEN ebpt.wWinLoss ELSE 0 END),
			  wWinLoss_BX = SUM(CASE WHEN ebpt.wIsSecretPlay = 'Y' THEN ebpt.wWinLoss ELSE 0 END)
		   FROM cteAllBPlayTran AS ebpt WITH (NOLOCK)
		   INNER JOIN #subAgentCodeInRolling al ON ebpt.wAgentCodeIn = al.wAgentCodeIn
		   INNER JOIN RollsMary.dbo.mSettlePeriod AS msp WITH (NOLOCK) ON msp.wPeriodCodeIn = ebpt.wPeriodCodeIn
		   LEFT JOIN cteBPlayRoll AS ert  ON ert.wRefNoBPlay = ebpt.wRefNo 
		   WHERE ebpt.wStatus = '4'
		       AND msp.wYear + msp.wMonth = @sYearMth
			   AND 
				(
					 (@pShowSubLevel = 'Y' AND ebpt.wAgentCodeIn <> @sAgentCodeIn) OR 
					 (@pShowSubLevel = 'N' AND ebpt.wAgentCodeIn = @sAgentCodeIn)
				)
				AND (@pCurrCode = '' OR @pCurrCode = ebpt.wCurrCode)
		   GROUP BY ebpt.wAgentCodeIn,
			  ert.wTranNo, 
			  ebpt.wCurrCode,
			  ert.wDate
        ),cteWinLossEasyBet AS
	   (
			SELECT 
				ett.wAgentCodeIn,
				ert.wTranNo,
				ett.wCurrCode,
				ert.wDate,
				SUM(CASE WHEN ISNULL(tsb.wBPlayRatio, 0) = 0 THEN ettieb.wWinLoss ELSE 0 END) AS wEasyBetAPlayWinLossSum,
				SUM(CASE WHEN ISNULL(tsb.wBPlayRatio, 0) > 0 THEN ettieb.wWinLoss ELSE 0 END) AS wEasyBetBPlayWinLossSum
			FROM RollsMary.dbo.eTelebetTranInfo_EasyBet ettieb 
			LEFT JOIN cteAllRollTran ert  WITH (NOLOCK) ON ert.wTelbSessionID = ettieb.wSessionID and ert.wCompNo = ettieb.wCompNo and  ert.wCageCodeIn = ettieb.wCageCodeIn
			INNER JOIN RollsMary.dbo.eTelebetTran ett ON ett.wSessionID = ettieb.wSessionID
			INNER JOIN #subAgentCodeInRolling al ON ett.wAgentCodeIn = al.wAgentCodeIn
			--INNER JOIN RollsMary.dbo.mSettlePeriod s WITH (INDEX(PK_Period) NOLOCK) ON s.wPeriodCodeIn =ert.wPeriodCodeIn 
			LEFT JOIN #sTelebetSessionBPlay tsb ON tsb.wSessionID = ettieb.wSessionID
			WHERE ettieb.wType = 'DAY_END_SETTLE'
			     AND ettieb.wYearMth = @sYearMth
				   AND 
					(
						 (@pShowSubLevel = 'Y' AND ett.wAgentCodeIn <> @sAgentCodeIn) OR 
						 (@pShowSubLevel = 'N' AND ett.wAgentCodeIn = @sAgentCodeIn)
					)
					AND (@pCurrCode = '' OR @pCurrCode = ett.wCurrCode)
			GROUP BY ett.wAgentCodeIn,
				ert.wTranNo,
				ett.wCurrCode,
				ert.wDate
	   ),
		cteWinLossECity AS
	  (
		SELECT tt.AgentCodeIn AS wAgentCodeIn,
			ISNULL(ert.wTranNo,'') wTranNo,
			tt.CurrCode AS wCurrCode,			
			ISNULL(ert.wDate,'1900-01-01') wDate,
			SUM(CASE WHEN tt.TelbTranVer = 1 AND (tt.Ratio = 0 OR ttapb.AdmissionID IS NOT NULL) THEN ttds.WinLoss ELSE 0 END) AS wECityTeleBetAPlayWinLossSum,
			SUM(CASE WHEN tt.TelbTranVer = 1 AND (tt.Ratio > 0 AND ttapb.AdmissionID IS NULL) THEN ttds.WinLoss ELSE 0 END) AS wECityTeleBetBPlayWinLossSum,
			SUM(CASE WHEN tt.TelbTranVer = 2 AND tt.Ratio = 0 THEN ttds.WinLoss ELSE 0 END) AS wECityEasyBetAPlayWinLossSum,
			SUM(CASE WHEN tt.TelbTranVer = 2 AND tt.Ratio > 0 THEN ttds.WinLoss ELSE 0 END) AS wECityEasyBetBPlayWinLossSum
		FROM SUNERP.dbo.TelebetTranDailySnapshot ttds
		LEFT JOIN cteAllRollTran ert  WITH (NOLOCK) ON ert.wTelbSessionID = ttds.AdmissionID  and ert.wCompNo = ttds.CompNo  and  ert.wCageCodeIn =ttds.CageCodeIn 
		INNER JOIN SUNERP.dbo.TelebetTran tt ON tt.AdmissionID = ttds.AdmissionID
		INNER JOIN #subAgentCodeInRolling al ON tt.AgentCodeIn = al.wAgentCodeIn
		LEFT JOIN #TelebetTranAPlayBEX ttapb ON ttapb.AdmissionID = tt.AdmissionID
		WHERE ttds.PitYear + ttds.PitMonth = @sYearMth
				AND 
				(
						(@pShowSubLevel = 'Y' AND tt.AgentCodeIn <> @sAgentCodeIn) OR 
						(@pShowSubLevel = 'N' AND tt.AgentCodeIn = @sAgentCodeIn)
				)
				AND (@pCurrCode = '' OR @pCurrCode = tt.CurrCode)
		GROUP BY tt.AgentCodeIn,
			ISNULL(ert.wTranNo,''),
			tt.CurrCode,			
			ISNULL(ert.wDate,'1900-01-01') 
	),cteALLWinLoss AS(
		  SELECT aek.wAgentCodeIn,aek.wTranNo,aek.wCurrCode,aek.wDate, 
		       --wWinLossA = ISNULL(cwla.wWinLoss, 0) + ISNULL(cwle.wEasyBetAPlayWinLossSum,0) + ISNULL(cwlb.wWinLoss_BX, 0) + ISNULL(cwlec.wECityTeleBetAPlayWinLossSum,0) + ISNULL(cwlec.wECityEasyBetAPlayWinLossSum,0),--2019-09-19 OP#33576, A數上下數中場面數已經包B數偷食部分，不需要再加了
			   wWinLossA = ISNULL(cwla.wWinLoss, 0) + ISNULL(cwle.wEasyBetAPlayWinLossSum,0) + ISNULL(cwlec.wECityTeleBetAPlayWinLossSum,0) + ISNULL(cwlec.wECityEasyBetAPlayWinLossSum,0),
			   wWinLossB = ISNULL(cwlb.wWinLoss, 0) + ISNULL(cwle.wEasyBetBPlayWinLossSum,0) + ISNULL(cwlec.wECityTeleBetBPlayWinLossSum,0) + ISNULL(cwlec.wECityEasyBetBPlayWinLossSum,0)
		  FROM (
			  SELECT wAgentCodeIn,wTranNo,wCurrCode,wDate FROM (
				  SELECT wAgentCodeIn,wTranNo,wCurrCode,wDate FROM cteWinLossAPlay
				  UNION ALL
				  SELECT wAgentCodeIn,wTranNo,wCurrCode,wDate FROM cteWinLossBPlay
				  UNION ALL
				  SELECT wAgentCodeIn,wTranNo,wCurrCode,wDate FROM cteWinLossEasyBet
				  UNION ALL
				  SELECT wAgentCodeIn,wTranNo,wCurrCode,wDate FROM cteWinLossECity
			  ) AS ek GROUP BY wAgentCodeIn,wTranNo,wCurrCode,wDate
		  ) AS aek 
		  LEFT JOIN cteWinLossAPlay cwla ON aek.wAgentCodeIn = cwla.wAgentCodeIn AND aek.wTranNo = cwla.wTranNo AND aek.wCurrCode = cwla.wCurrCode AND aek.wDate = cwla.wDate
		  LEFT JOIN cteWinLossBPlay cwlb ON aek.wAgentCodeIn = cwlb.wAgentCodeIn AND aek.wTranNo = cwlb.wTranNo AND aek.wCurrCode = cwlb.wCurrCode AND aek.wDate = cwlb.wDate 
		  LEFT JOIN cteWinLossEasyBet cwle ON aek.wAgentCodeIn = cwle.wAgentCodeIn AND aek.wTranNo = cwle.wTranNo AND aek.wCurrCode = cwle.wCurrCode AND aek.wDate = cwle.wDate 
		  LEFT JOIN cteWinLossECity cwlec ON aek.wAgentCodeIn = cwlec.wAgentCodeIn AND aek.wTranNo = cwlec.wTranNo AND aek.wCurrCode = cwlec.wCurrCode AND aek.wDate = cwlec.wDate 
	 ),cteWinLoss AS(
			SELECT aw.wAgentCodeIn, aw.wTranNo, aw.wCurrCode, aw.wDate, SUM(aw.wWinLossA  + aw.wWinLossB) AS wWinLoss, 'All' AS wType --因為不確定一張轉碼卡是否可能既有場面數又有好易投
			FROM cteALLWinLoss aw WHERE ISNULL(@pType,'') = 'All' OR ISNULL(@pType,'') = ''
			GROUP BY aw.wAgentCodeIn, aw.wTranNo, aw.wCurrCode, aw.wDate
		UNION ALL -- 2018-05-28 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
		    SELECT aw.wAgentCodeIn, aw.wTranNo, aw.wCurrCode, aw.wDate, SUM(aw.wWinLossA) AS wWinLoss, 'A' AS wType 
			FROM cteALLWinLoss aw  WHERE (ISNULL(@pType,'') = 'A' OR (@pType IS NOT NULL AND @pType = ''))  --2018-06-25  @pType 1.沒Pass:  只出All  2.Pass"":  出All, A,  B 3.Pass什么出什么:  All,  出All,   A出A,  B出B)
			GROUP BY aw.wAgentCodeIn, aw.wTranNo, aw.wCurrCode, aw.wDate HAVING SUM(aw.wWinLossA) <> 0
		UNION ALL -- 2018-05-28 OP#19300
		    SELECT aw.wAgentCodeIn, aw.wTranNo, aw.wCurrCode, aw.wDate, SUM(aw.wWinLossB) AS wWinLoss, 'B' AS wType 
			FROM cteALLWinLoss aw  WHERE (ISNULL(@pType,'') = 'B' OR (@pType IS NOT NULL AND @pType = ''))  --2018-06-25  @pType 1.沒Pass:  只出All  2.Pass"":  出All, A,  B 3.Pass什么出什么:  All,  出All,   A出A,  B出B)
			GROUP BY aw.wAgentCodeIn, aw.wTranNo, aw.wCurrCode, aw.wDate  HAVING SUM(aw.wWinLossB) <> 0
		) 
		SELECT 
		        m.wAgentCode AS wAgentCode, m.wAgentCodeIn AS wAgentCodeIn, m.wCName AS wAgentCName,
			   w.wCurrCode AS wCurrCode,'TT_CURRENCY' AS wCurrCode_TT, l.wTitle AS wCurrCName, 
			   w.wWinLoss AS wAmt, w.wTranNo AS wTranNo, w.wDate AS wDate,w.wType
		FROM
			cteWinLoss w
		INNER JOIN
			RollsMary.dbo.mAgent m WITH (INDEX(mAgent_idx2) NOLOCK) ON m.wAgentCodeIn = w.wAgentCodeIn
		INNER JOIN
			RollsMary.dbo.mLookUp l ON w.wCurrCode = l.wCode AND l.wType = 'ACCT_CURR_CODE'
	 
---------------------------舊
		--;WITH cteAllRollTran AS
		--(
		--	SELECT RowID, wAgentCodeIn, wTranNo, wDate, wShowType, wPeriodCodeIn, wCurrCode, wTelbSessionID FROM RollsMary.arch.vwRollTran WITH (NOLOCK) WHERE @sUseArch = 'Y'
		--	UNION ALL
		--	SELECT RowID, wAgentCodeIn, wTranNo, wDate, wShowType, wPeriodCodeIn, wCurrCode, wTelbSessionID FROM RollsMary.dbo.eRollTran WITH (NOLOCK)
		--)
		--SELECT rt.RowID, rt.wAgentCodeIn, rt.wTranNo, rt.wDate, rt.wShowType, rt.wPeriodCodeIn, rt.wCurrCode, rt.wTelbSessionID 
		--INTO #tmpRollTran
		--FROM cteAllRollTran rt 
		--INNER JOIN 
		--		RollsMary.dbo.mSettlePeriod s WITH (INDEX(PK_Period) NOLOCK) ON s.wPeriodCodeIn =rt.wPeriodCodeIn 
		--INNER JOIN
		--	 	#subAgentCodeInRolling al ON rt.wAgentCodeIn = al.wAgentCodeIn
		--WHERE ISNULL(rt.wShowType,'') IN ('','BX','B','BG','E','BE')
		--	AND s.wYear +s.wMonth = @sYearMth
		--	AND 
		--	(
		--	 (@pShowSubLevel = 'Y' AND rt.wAgentCodeIn <> @sAgentCodeIn) OR 
		--	 (@pShowSubLevel = 'N' AND rt.wAgentCodeIn = @sAgentCodeIn)
		--	)
		--	AND (@pCurrCode = '' OR @pCurrCode = rt.wCurrCode)

		----SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt
		----INTO #tmpPitCapital
		----FROM  #tmpRollTran rt
		----INNER JOIN dbo.PitTran AS tpt ON tpt.RollTranNo = rt.wTranNo
		----INNER JOIN SUNERP.dbo.PitTranCapital  ptc ON tpt.RowID = ptc.PitTranRID
		----WHERE ptc.RecType='Capital' AND ptc.RecStatus = 'A'
		----GROUP BY ptc.PitTranRID

		----SELECT ptc.PitTranRID, SUM(ptc.amt) AS LeaveAmt 
		----INTO #tmpPitLeave  
		----FROM  #tmpRollTran rt
		----INNER JOIN dbo.PitTran AS tpt ON tpt.RollTranNo = rt.wTranNo
		----INNER JOIN SUNERP.dbo.PitTranCapital  ptc ON tpt.RowID = ptc.PitTranRID
		----WHERE ptc.RecType='Leave' AND ptc.RecStatus = 'A'
		----GROUP BY ptc.PitTranRID

		----2019-05-29 按大數winloss從PitTranRoll取
		--SELECT ptc.PitTranRID, SUM(ptc.WinLoss) AS WinLoss 
		--INTO #tmpPitTranRoll  
		--FROM  #tmpRollTran rt
		--INNER JOIN dbo.PitTran AS tpt ON tpt.RollTranNo = rt.wTranNo
		--INNER JOIN 
		--(
		--    SELECT PitTranRID, WinLoss 
		--	FROM (
		--	   SELECT ROW_NUMBER() OVER(PARTITION BY PitTranRID, PitDate ORDER BY CrtTimestamp DESC) AS RowNum,PitTranRID,WinLoss 
		--	   FROM SUNERP.dbo.PitTranRoll
		--	) AS p 
		--	WHERE p.RowNum = 1 
		--)  ptc ON tpt.RowID = ptc.PitTranRID
		--GROUP BY ptc.PitTranRID


		--;WITH cteTelebetTranInfo_EasyBet AS(
		--	SELECT wSessionID, wType, wWinLoss FROM RollsMary.arch.vwTelebetTranInfo_EasyBet WITH(NOLOCK) WHERE @sUseArch = 'Y'
		--	UNION ALL
		--	SELECT wSessionID, wType, wWinLoss FROM RollsMary.dbo.eTelebetTranInfo_EasyBet WITH(NOLOCK)
		--), cteCustWinLoss AS (
		--	SELECT 		
		--		rt.wAgentCodeIn AS wAgentCodeIn,
		--		rt.wTranNo,
		--		MAX(ISNULL(pt.CurrCode, 'HKD')) AS wCurrCode,
		--		--MAX(l.wTitle) AS wCurrCName,
		--		MAX(rt.wDate) AS wDate,
		--		--SUM(ISNULL(ptl.LeaveAmt,0)- ISNULL(ptc.CapitalAmt,0)) AS wWinLoss,
		--		--SUM(CASE WHEN ISNULL(rt.wShowType,'') IN ('','BX','E') THEN (ISNULL(ptl.LeaveAmt,0)- ISNULL(ptc.CapitalAmt,0)) ELSE 0 END) AS wWinLossA,   -- 2018-05-28 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
		--		--SUM(CASE WHEN ISNULL(rt.wShowType,'') IN ('B','BG','BE') THEN (ISNULL(ptl.LeaveAmt,0)- ISNULL(ptc.CapitalAmt,0)) ELSE 0 END) AS wWinLossB,  -- 2018-05-28 OP#19300 
		--		SUM(ISNULL(ptr.WinLoss,0)) AS wWinLoss,  --2019-05-29 按大數winloss從PitTranRoll取
		--		SUM(CASE WHEN ISNULL(rt.wShowType,'') IN ('','BX','E') THEN (ISNULL(ptr.WinLoss,0)) ELSE 0 END) AS wWinLossA,   -- 2018-05-28 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
		--		SUM(CASE WHEN ISNULL(rt.wShowType,'') IN ('B','BG','BE') THEN (ISNULL(ptr.WinLoss,0)) ELSE 0 END) AS wWinLossB,  -- 2018-05-28 OP#19300 
		--	    wType = CASE WHEN ISNULL(rt.wShowType,'') IN ('','BX','E') THEN 'A' WHEN ISNULL(rt.wShowType,'') IN ('B','BG','BE') THEN 'B' END
		--	FROM 
		--		dbo.PitTran pt WITH (NOLOCK)
		--	--LEFT JOIN #tmpPitCapital ptc  ON ptc.PitTranRID = pt.RowID
		--	--LEFT JOIN #tmpPitLeave ptl ON ptl.PitTranRID = pt.RowID
		--	LEFT JOIN #tmpPitTranRoll ptr ON ptr.PitTranRID = pt.RowID  
		--	INNER JOIN 
		--		#tmpRollTran rt  WITH (NOLOCK) ON rt.wTranNo = pt.RollTranNo  --rd.wTranNo
		--	INNER JOIN 
		--		RollsMary.dbo.mSettlePeriod s WITH (INDEX(PK_Period) NOLOCK) ON s.wPeriodCodeIn =rt.wPeriodCodeIn 
		--	INNER JOIN
		--	 	#subAgentCodeInRolling al ON rt.wAgentCodeIn = al.wAgentCodeIn
		--	WHERE pt.RecStatus <> 'D'
		--		AND ISNULL(rt.wShowType,'') IN ('','BX','B','BG','E','BE')
		--		AND s.wYear +s.wMonth = @sYearMth
		--		AND 
		--		(
		--		 (@pShowSubLevel = 'Y' AND rt.wAgentCodeIn <> @sAgentCodeIn) OR 
		--		 (@pShowSubLevel = 'N' AND rt.wAgentCodeIn = @sAgentCodeIn)
		--		)
		--		AND (@pCurrCode = '' OR @pCurrCode = rt.wCurrCode)
		--	GROUP BY rt.wAgentCodeIn, rt.wTranNo,CASE WHEN ISNULL(rt.wShowType,'') IN ('','BX','E') THEN 'A' WHEN ISNULL(rt.wShowType,'') IN ('B','BG','BE') THEN 'B' END
		--),cteEasyBetWinLoss AS( --2018-03-01 OP#16195, [一熊API] 加返回好易投相關的數據
		--	SELECT 		
		--		rt.wAgentCodeIn AS wAgentCodeIn,
		--		rt.wTranNo,
		--		MAX(rt.wCurrCode) AS wCurrCode,
		--		--MAX(l.wTitle) AS wCurrCName,
		--		MAX(rt.wDate) AS wDate,
		--		SUM(ttieb.wWinloss) AS wWinLoss,
		--		SUM(CASE WHEN ISNULL(rt.wShowType,'') IN ('','BX','E') THEN ttieb.wWinloss ELSE 0 END) AS wWinLossA,   -- 2018-05-28 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type 
		--		SUM(CASE WHEN ISNULL(rt.wShowType,'') IN ('B','BG','BE') THEN ttieb.wWinloss ELSE 0 END) AS wWinLossB,  -- 2018-05-28 OP#19300  
		--	    wType = CASE WHEN ISNULL(rt.wShowType,'') IN ('','BX','E') THEN 'A' WHEN ISNULL(rt.wShowType,'') IN ('B','BG','BE') THEN 'B' END
		--	FROM 
		--		cteTelebetTranInfo_EasyBet ttieb WITH (NOLOCK)
		--	INNER JOIN 
		--		#tmpRollTran rt  WITH (NOLOCK) ON rt.wTelbSessionID = ttieb.wSessionID  --rd.wTranNo
		--	INNER JOIN 
		--		RollsMary.dbo.mSettlePeriod s WITH (INDEX(PK_Period) NOLOCK) ON s.wPeriodCodeIn =rt.wPeriodCodeIn 
		--	INNER JOIN
		--	 	#subAgentCodeInRolling al ON rt.wAgentCodeIn = al.wAgentCodeIn
		--	WHERE ISNULL(rt.wShowType,'') IN ('','BX','B','BG','E','BE')
		--		AND s.wYear +s.wMonth = @sYearMth
		--		AND 
		--		(
		--		 (@pShowSubLevel = 'Y' AND rt.wAgentCodeIn <> @sAgentCodeIn) OR 
		--		 (@pShowSubLevel = 'N' AND rt.wAgentCodeIn = @sAgentCodeIn)
		--		)
		--		AND(@pCurrCode = '' OR @pCurrCode = rt.wCurrCode)
		--		AND ttieb.wType = 'DAY_END_SETTLE'
		--	GROUP BY rt.wAgentCodeIn, rt.wTranNo,CASE WHEN ISNULL(rt.wShowType,'') IN ('','BX','E') THEN 'A' WHEN ISNULL(rt.wShowType,'') IN ('B','BG','BE') THEN 'B' END
		--),cteALLWinLoss AS(
		--	SELECT cw.wAgentCodeIn, cw.wTranNo, cw.wCurrCode, cw.wDate, cw.wWinLoss,cw.wWinLossA,cw.wWinLossB,cw.wType FROM cteCustWinLoss cw
		--	UNION ALL
		--	SELECT cbw.wAgentCodeIn, cbw.wTranNo, cbw.wCurrCode, cbw.wDate, cbw.wWinLoss,cbw.wWinLossA,cbw.wWinLossB,cbw.wType FROM cteEasyBetWinLoss cbw --OP#16195, [一熊API] 加返回好易投相關的數據 
		--),cteWinLoss AS(
		--	SELECT aw.wAgentCodeIn, aw.wTranNo, aw.wCurrCode, aw.wDate, SUM(aw.wWinLoss) AS wWinLoss, 'All' AS wType --因為不確定一張轉碼卡是否可能既有場面數又有好易投
		--	FROM cteALLWinLoss aw WHERE ISNULL(@pType,'') = 'All' OR ISNULL(@pType,'') = ''
		--	GROUP BY aw.wAgentCodeIn, aw.wTranNo, aw.wCurrCode, aw.wDate
		--UNION ALL -- 2018-05-28 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
		--    SELECT aw.wAgentCodeIn, aw.wTranNo, aw.wCurrCode, aw.wDate, SUM(aw.wWinLossA) AS wWinLoss, 'A' AS wType 
		--	FROM cteALLWinLoss aw  WHERE (ISNULL(@pType,'') = 'A' OR (@pType IS NOT NULL AND @pType = '')) AND aw.wType = 'A' --2018-06-25  @pType 1.沒Pass:  只出All  2.Pass"":  出All, A,  B 3.Pass什么出什么:  All,  出All,   A出A,  B出B)
		--	GROUP BY aw.wAgentCodeIn, aw.wTranNo, aw.wCurrCode, aw.wDate
		--UNION ALL -- 2018-05-28 OP#19300
		--    SELECT aw.wAgentCodeIn, aw.wTranNo, aw.wCurrCode, aw.wDate, SUM(aw.wWinLossB) AS wWinLoss, 'B' AS wType 
		--	FROM cteALLWinLoss aw  WHERE (ISNULL(@pType,'') = 'B' OR (@pType IS NOT NULL AND @pType = '')) AND aw.wType = 'B' --2018-06-25  @pType 1.沒Pass:  只出All  2.Pass"":  出All, A,  B 3.Pass什么出什么:  All,  出All,   A出A,  B出B)
		--	GROUP BY aw.wAgentCodeIn, aw.wTranNo, aw.wCurrCode, aw.wDate
		--)
		--SELECT m.wAgentCode AS wAgentCode, m.wAgentCodeIn AS wAgentCodeIn, m.wCName AS wAgentCName,
		--	   w.wCurrCode AS wCurrCode,'TT_CURRENCY' AS wCurrCode_TT, l.wTitle AS wCurrCName, 
		--	   w.wWinLoss AS wAmt, w.wTranNo AS wTranNo, w.wDate AS wDate,w.wType
		--FROM
		--	cteWinLoss w
		--INNER JOIN
		--	RollsMary.dbo.mAgent m WITH (INDEX(mAgent_idx2) NOLOCK) ON m.wAgentCodeIn = w.wAgentCodeIn
		--INNER JOIN
		--	RollsMary.dbo.mLookUp l ON w.wCurrCode = l.wCode AND l.wType = 'ACCT_CURR_CODE'

	END
	-- Return Rolling Instant
	ELSE IF (@pShowType = 'ROLL_INS')
	BEGIN
		;WITH cteAllRollTran AS
		(
			SELECT RowID, wAgentCodeIn, wTranNo, wDate, wShowType FROM RollsMary.arch.vwRollTran WITH (NOLOCK) WHERE @sUseArch = 'Y'
			UNION ALL
			SELECT RowID, wAgentCodeIn, wTranNo, wDate, wShowType FROM RollsMary.dbo.eRollTran WITH (NOLOCK)
		), cteAllRollTranDtl AS
		(
			SELECT RowID, wAgentCodeIn, wRolling, wCurrCode, wTranNo, wYear, wMonth, wSettleInstantTranNo FROM RollsMary.arch.vwRollTranDtl WITH (NOLOCK) WHERE @sUseArch = 'Y'
			UNION ALL
			SELECT RowID, wAgentCodeIn, wRolling, wCurrCode, wTranNo, wYear, wMonth, wSettleInstantTranNo FROM RollsMary.dbo.eRollTranDtl WITH (NOLOCK)
		),cteRollTranDtlRatio AS --2018-06-05 OP#19539 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 轉碼類型
		(
			SELECT RowID, wReferRID,wRollInput  FROM RollsMary.arch.vwRollTranDtlRatio WITH (NOLOCK) WHERE @sUseArch = 'Y'
			UNION ALL
			SELECT RowID, wReferRID,wRollInput  FROM RollsMary..eRollTranDtlRatio WITH (NOLOCK) 
		),
	   cteSettleTranInstant AS ( --2018-08-24  eSettleTranInstant有重復的Record, 所以加上Group BY
			SELECT wType,wYearMth,wAgentCodeIn,wSettleTranNo 
				 FROM RollsMary.dbo.eSettleTranInstant ins WITH (INDEX(PI_eSettleTranInstant02) NOLOCK)
				WHERE ins.wType='NORMAL' AND ins.wYearMth = @pYearMth	
				GROUP BY wType,	wYearMth, wAgentCodeIn,wSettleTranNo
		),
		cteRoll AS (
    	SELECT 
			rt.wAgentCodeIn,
			rt.wTranNo,
			MAX(rtd.wCurrCode) AS wCurrCode,
			MAX(rt.wDate) AS wDate,
			--SUM(rtdr.wRollInput*-1) AS wRoll,-- 2018-06-05 OP#19539
			SUM(rtd.wRolling*-1) AS wRoll, --2018-07-11 OP#20467 參考sp:GetAgentSummary_RollingAmt,查數易的轉碼概況
			SUM(CASE WHEN ISNULL(rt.wShowType,'') IN ('','BX','E') THEN (rtd.wRolling *-1) ELSE 0 END) AS wRollA,   -- 2018-05-28 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
			SUM(CASE WHEN ISNULL(rt.wShowType,'') IN ('B','BG','BE') THEN (rtd.wRolling *-1) ELSE 0 END) AS wRollB,  -- 2018-05-28 OP#19300 
    	    wType = CASE WHEN ISNULL(rt.wShowType,'') IN ('','BX','E') THEN 'A' WHEN ISNULL(rt.wShowType,'') IN ('B','BG','BE') THEN 'B' END
		FROM
		--	cteRollTranDtlRatio rtdr WITH (INDEX(PI_eRollTranDtlRatio02) NOLOCK) -- 2018-06-05 OP#19539
		--INNER JOIN 
        	cteAllRollTranDtl rtd WITH (INDEX(PI_eRollTranDtl11) NOLOCK)  --ON rtdr.wReferRID = rtd.RowID
		INNER JOIN 
		     cteSettleTranInstant ins ON ins.wAgentCodeIn=rtd.wAgentCodeIn AND ins.wSettleTranNo=rtd.wSettleInstantTranNo --2018-08-24  eSettleTranInstant有重復的Record, 所以加上Group BY
			--dbo.eSettleTranInstant ins with (index(PI_eSettleTranInstant02) nolock) on ins.wAgentCodeIn=rtd.wAgentCodeIn and ins.wSettleTranNo=rtd.wSettleInstantTranNo
		INNER JOIN
        	cteAllRollTran rt WITH (INDEX(PI_eRollTran01) NOLOCK) ON rt.wTranNo=rtd.wTranNo
        --INNER JOIN
        --	#subAgentCodeInRolling al ON rt.wAgentCodeIn = al.wAgentCodeIn
		WHERE rtd.wYear = @pYear AND rtd.wMonth = @pMonth
		AND rt.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #subAgentCodeInRolling)
		AND
			(
			 (@pShowSubLevel = 'Y' AND rtd.wAgentCodeIn <> @sAgentCodeIn) OR 
			 (@pShowSubLevel = 'N' AND rtd.wAgentCodeIn = @sAgentCodeIn)
			)
		AND (@pCurrCode = '' OR @pCurrCode = rtd.wCurrCode)
		AND ISNULL(rt.wShowType,'') IN ('','BX','B','BG','E','BE')
		AND ins.wType='NORMAL'
		AND ins.wYearMth=@sYearMth
		GROUP BY rt.wAgentCodeIn, rt.wTranNo,CASE WHEN ISNULL(rt.wShowType,'') IN ('','BX','E') THEN 'A' WHEN ISNULL(rt.wShowType,'') IN ('B','BG','BE') THEN 'B' END
		),cteRollAll AS 
		(
		  SELECT wAgentCodeIn,wTranNo, wCurrCode, wDate,wRoll,'All' AS wType
		  FROM cteRoll  AS r WHERE wRoll <> 0 AND (ISNULL(@pType,'') = 'All' OR ISNULL(@pType,'') = '')
		 UNION ALL -- 2018-05-28 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
		  SELECT wAgentCodeIn,wTranNo, wCurrCode, wDate,wRollA AS wRoll,'A' AS wType
		  FROM cteRoll AS r  WHERE wRoll <> 0 AND (ISNULL(@pType,'') = 'A' OR (@pType IS NOT NULL AND @pType = '')) AND wType = 'A' --2018-06-25  @pType 1.沒Pass:  只出All  2.Pass"":  出All, A,  B 3.Pass什么出什么:  All,  出All,   A出A,  B出B)
		 UNION ALL -- 2018-05-28 OP#19300  
		  SELECT wAgentCodeIn,wTranNo, wCurrCode, wDate,wRollB AS wRoll,'B' AS wType
		  FROM cteRoll AS r  WHERE wRoll <> 0 AND (ISNULL(@pType,'') = 'B' OR (@pType IS NOT NULL AND @pType = '')) AND wType = 'B' --2018-06-25  @pType 1.沒Pass:  只出All  2.Pass"":  出All, A,  B 3.Pass什么出什么:  All,  出All,   A出A,  B出B)
		)
		SELECT m.wAgentCode AS wAgentCode, m.wAgentCodeIn AS wAgentCodeIn, m.wCName AS wAgentCName,
			   r.wCurrCode AS wCurrCode,'TT_CURRENCY' AS wCurrCode_TT, l.wTitle AS wCurrCName, r.wRoll AS wAmt, r.wTranNo AS wTranNo, r.wDate AS wDate,
			   r.wType
		FROM
			cteRollAll r
		INNER JOIN
			RollsMary.dbo.mAgent m WITH (NOLOCK) ON m.wAgentCodeIn = r.wAgentCodeIn
		INNER JOIN
			RollsMary.dbo.mLookUp l WITH (NOLOCK) ON r.wCurrCode = l.wCode AND l.wType = 'ACCT_CURR_CODE'
		--where r.wRoll<>0
		ORDER BY 
			r.wDate DESC
 
	END
	--print '3 ' +cast(sysdatetime() as varchar)
	IF OBJECT_ID('tempdb..#subAgentCodeInRolling') IS NOT NULL
		DROP TABLE #subAgentCodeInRolling	
		
	IF OBJECT_ID('tempdb..#tmpPitTranRoll') IS NOT NULL
		DROP TABLE #tmpPitTranRoll

	IF OBJECT_ID('tempdb..#TelebetTranAPlayBEX') IS NOT NULL
		DROP TABLE #TelebetTranAPlayBEX

	IF OBJECT_ID('tempdb..#sTelebetSessionBPlay') IS NOT NULL
		DROP TABLE #sTelebetSessionBPlay
END





GO
