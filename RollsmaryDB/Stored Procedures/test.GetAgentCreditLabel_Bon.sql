SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetAgentCreditLabel_Bon]
	@pAgentCodeIn VARCHAR(14)
AS
BEGIN
	/*
		 版面: 查數易
		 2017/09/29 Nick: EXEC [spq].[GetAgentCreditLabel] 'ALL' 係Select晒全部agent

		 EXEC [spq].[GetAgentCreditLabel] '1000010180'
*/
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	--Declare @result table(
	--	wAgentCodeIn VARCHAR(14),
	--	wLabel NVARCHAR(20),
	--	wSeq INT,
	--	wTextColor VARCHAR(20),
	--	wBGColor VARCHAR(20),
	--	wTitle NVARCHAR(100)
	--)

	--select * from @result
	--return;

	--SELECT * FROM dbo.mLookUp mlu WHERE wType LIKE 'AGENTCREDITLBL'
	CREATE TABLE #GetAgentLabel_ResultData (
		wAgentCodeIn VARCHAR(14),
		wLabel NVARCHAR(20),
		wSeq INT,
		wTextColor VARCHAR(20),
		wBGColor VARCHAR(20),
		wTitle NVARCHAR(100)
		);

	DECLARE @ResultData TABLE (
		wAgentCodeIn VARCHAR(14),
		wLabel NVARCHAR(20),
		wSeq INT,
		wTextColor VARCHAR(20),
		wBGColor VARCHAR(20),
		wTitle NVARCHAR(100)
		);

		--SELECT * FROM @ResultData
		--RETURN

	CREATE TABLE #sFirstCredit (
		wAgentCodeIn	VARCHAR(14),
		wIsNewCredit	CHAR(1)
	)

	CREATE TABLE #sFirstExpired (
		wAgentCodeIn		VARCHAR(14),
		wFirstIOU			DATETIME2,
		wFirstIOUStatus		CHAR(1),
		wFirstIOUOverDue	CHAR(1)
	)

	CREATE TABLE #sDayPassed (
		wAgentCodeIn		VARCHAR(14),
		wDayPassed			int
	)

	CREATE TABLE #sMinDateDiff (
		wAgentCodeIn		VARCHAR(14),
		wDateDiff			int
	)

	CREATE TABLE #sAgentHaveRollingLst (
		wAgentCodeIn		VARCHAR(14),
		wHaveRolling		CHAR(1)
	)

	CREATE TABLE #sDirectCreditAccLst (
		wAgentCodeIn		VARCHAR(14)
	)

	CREATE TABLE #sNonBadDebtLst (
		wAgentCodeIn		VARCHAR(14)
	)

	CREATE TABLE #sAgentOverdueLst (
		wAgentCodeIn		VARCHAR(14)
	)

	DECLARE @sLabelLst TABLE (
		wLabel		NVARCHAR(20),
		wSeq		INT,
		wTextColor	VARCHAR(20),
		wBGColor	VARCHAR(20)
	);

	DECLARE @sNow DATETIME2 = dbo.fnUTC8Now()		

	INSERT INTO #sDirectCreditAccLst ( wAgentCodeIn )
	SELECT 
		ma.wAgentCodeIn
	FROM mAgent ma
	WHERE wIsDirectCreditAcc = 'Y'
		AND (wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = 'ALL')	

	------------------------------------------------------------------------------------------------------
	--停M
	--INSERT INTO @sLabelLst SELECT  'STOPM' ,'1' ,'#FFFFFF' ,'#000000'; //Decided only display on Agent label list
	--壞帳
	INSERT INTO @sLabelLst ( wLabel, wSeq, wTextColor, wBGColor )				
	SELECT 'BADDEBT',
		'2',
		'#FFFFFF',
		'#000000';

	--復M
	INSERT INTO @sLabelLst ( wLabel, wSeq, wTextColor, wBGColor )
	SELECT 'REOWEM',
		'7',
		'#FFFFFF',
		'#000000';

--select * from @sLabelLst;
--select * from #GetAgentLabel_ResultData;
	INSERT INTO #GetAgentLabel_ResultData ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT DISTINCT mae.wAgentCodeIn,
		lael.wLabel,
		lael.wSeq,
		lael.wTextColor,
		lael.wBGColor,
		CASE WHEN lael.wLabel = 'REOWEM' THEN CONCAT (N'復M ', wStopMRecoverCount) ELSE lael.wLabel END AS wTitle
	FROM dbo.mAgentExt AS mae
	INNER JOIN #sDirectCreditAccLst sdcal
		ON sdcal.wAgentCodeIn = mae.wAgentCodeIn
	LEFT JOIN @sLabelLst AS lael
		ON 1 = 1
	WHERE (mae.wAgentCodeIn = @pAgentCodeIn or @pAgentCodeIn = 'ALL')
		AND (
			(
				lael.wLabel = 'BADDEBT'
				AND ISNULL(mae.wCreditBlackList, 'N') = 'Y'
				)
			OR (
				lael.wLabel = 'STOPM'
				AND ISNULL(mae.wStopM, 'N') = 'Y'
				)
			OR (
				lael.wLabel = 'REOWEM'
				AND ISNULL(mae.wStopMRecoverCount, 0) > 0
				AND ISNULL(mae.wCreditBlackList, 'N') = 'N'
				)
			)
select * from #GetAgentLabel_ResultData;
	-- Clear List
	DELETE @sLabelLst

	INSERT INTO #sNonBadDebtLst	( wAgentCodeIn )		
	SELECT sdcal.wAgentCodeIn
	FROM #sDirectCreditAccLst sdcal
	LEFT JOIN #GetAgentLabel_ResultData galrd
		ON galrd.wAgentCodeIn = sdcal.wAgentCodeIn
		AND galrd.wLabel = 'BADDEBT'
	WHERE 
		galrd.wAgentCodeIn IS NULL
		--SELECT * FROM #sNonBadDebtLst
	------------------------------------------------------------------------------------------------------

	--減M
	INSERT INTO @sLabelLst
	SELECT 'REDUCEM',
		'10',
		'#000000',
		'#FFFF00';

	;WITH cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wStatus, wCreditAmtDiff, wCreditCapitalAmtDiff FROM dbo.eCreditTran AS ect WITH (nolock)
		--UNION ALL
		--SELECT RowID, wAgentCodeIn, wStatus, wCreditAmtDiff, wCreditCapitalAmtDiff FROM arch.vwCreditTran AS vct WITH (nolock)
	)
	INSERT INTO #GetAgentLabel_ResultData ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT DISTINCT ect.wAgentCodeIn,
		lctl.wLabel,
		lctl.wSeq,
		lctl.wTextColor,
		lctl.wBGColor,
		lctl.wLabel AS wTitle
	FROM cteAllCreditTran AS ect
	INNER JOIN #sNonBadDebtLst snbdl
		ON snbdl.wAgentCodeIn = ect.wAgentCodeIn
	LEFT JOIN @sLabelLst AS lctl
		ON 1 = 1
	WHERE (ect.wAgentCodeIn = @pAgentCodeIn or @pAgentCodeIn = 'ALL')
		AND ect.wStatus = 'O'
		AND (
			lctl.wLabel = 'REDUCEM'
			AND (
				ect.wCreditAmtDiff < 0
				OR ect.wCreditCapitalAmtDiff < 0
				)
			)
					
	------------------------------------------------------------------------------------------------------
	DELETE @sLabelLst

	;WITH cteAllCreditTran 
	AS (
		SELECT RowID, wAgentCodeIn, wCreditAmt, wCreateDate FROM dbo.eCreditTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCreditAmt, wCreateDate FROM arch.vwCreditTran AS vct WITH (nolock)
	), cteFirstCredit
	AS (
		SELECT 
			ect.wAgentCodeIn,
			ect.wCreditAmt,
			ect.wCreateDate
		FROM cteAllCreditTran ect
		INNER JOIN #sNonBadDebtLst snbdl
			ON snbdl.wAgentCodeIn = ect.wAgentCodeIn
		WHERE (ect.wAgentCodeIn = @pAgentCodeIn or @pAgentCodeIn = 'ALL')
			AND ect.wCreditAmt > 0
		GROUP BY 
			ect.wAgentCodeIn,
			ect.wCreditAmt,
			ect.wCreateDate
		)
	INSERT INTO #sFirstCredit ( wAgentCodeIn, wIsNewCredit )
	SELECT 
		wAgentCodeIn, 
		CASE WHEN COUNT(*) = 1 THEN 'Y' ELSE 'N' END
	FROM cteFirstCredit
	GROUP BY wAgentCodeIn
	--SELECT * FROM  #sFirstCredit
	;WITH cteAllIOUTran AS (
	    SELECT RowID, wAgentCodeIn, wCurDateTime, wStatus, wCheckOutDateTime, wCreditDay FROM dbo.eIOUTran AS eit WITH (nolock)
	    UNION ALL
	    SELECT RowID, wAgentCodeIn, wCurDateTime, wStatus, wCheckOutDateTime, wCreditDay FROM arch.vwIOUTran AS vit WITH (nolock)
     ), cteAllSpecialIOUTran AS (
		SELECT RowID, wAgentCodeIn, wCurDateTime, wStatus, wCheckOutDateTime, wCreditDay FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCurDateTime, wStatus, wCheckOutDateTime, wCreditDay FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
	),
	cteIOUExpired AS (
		SELECT 
			eit.wAgentCodeIn,
			eit.wCurDateTime AS wFirstIOU,
			eit.wStatus AS wFirstIOUStatus,
			CASE WHEN eit.wStatus = 'O'
					AND (DATEDIFF(DAY, ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime), @sNow) - ISNULL(eit.wCreditDay, 0) + 1
						) > 0 THEN 'Y' ELSE 'N' END AS wFirstIOUOverDue
		FROM cteAllIOUTran eit
		INNER JOIN #sFirstCredit sfc
			ON sfc.wAgentCodeIn = eit.wAgentCodeIn
		WHERE sfc.wIsNewCredit = 'Y'
				
		UNION ALL 

		SELECT 
			eit.wAgentCodeIn,
			eit.wCurDateTime AS wFirstIOU,
			eit.wStatus AS wFirstIOUStatus,
			CASE WHEN eit.wStatus = 'O'
					AND (DATEDIFF(DAY, ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime), @sNow) - ISNULL(eit.wCreditDay, 0) + 1
						) > 0 THEN 'Y' ELSE 'N' END AS wFirstIOUOverDue
		FROM cteAllSpecialIOUTran eit
		INNER JOIN #sFirstCredit sfc
			ON sfc.wAgentCodeIn = eit.wAgentCodeIn
		WHERE sfc.wIsNewCredit = 'Y'
	),
	cteFirstIOULst AS (
		SELECT 
			ci.wAgentCodeIn,
			MIN(ci.wFirstIOU) AS wFirstIOU
		FROM cteIOUExpired ci
		GROUP BY
			ci.wAgentCodeIn
	)
	INSERT INTO #GetAgentLabel_ResultData ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )	
	SELECT 
		DISTINCT
		cie.wAgentCodeIn, 
		'NEWCREDITEXPIRED',
		'11',
		'#000000',
		'#FFFF00',
		'NEWCREDITEXPIRED'
	FROM cteIOUExpired cie
	INNER JOIN cteFirstIOULst cf
		ON cf.wAgentCodeIn = cie.wAgentCodeIn
		AND cf.wFirstIOU = cie.wFirstIOU
	WHERE 				
		cie.wFirstIOUStatus = 'O' 
		AND cie.wFirstIOUOverDue = 'Y'

	------------------------------------------------------------------------------------------------------
	CREATE TABLE #tmpDownLineAgent (
		wAgentCodeIn		VARCHAR(14),
		wLvlAgentCodeIn		VARCHAR(14)
	);

	;WITH cteDirectLevel AS (
		SELECT mal.wAgentCodeIn, snbdl.wAgentCodeIn AS wLvlAgentCodeIn, MAX(mal2.wAgentLevel) AS wDirectLevel
		FROM dbo.mAgentLevel mal
		INNER JOIN #sNonBadDebtLst snbdl
			ON snbdl.wAgentCodeIn = mal.wLvlAgentCodeIn
		INNER JOIN dbo.mAgentLevel mal2
		ON mal.wAgentCodeIn = mal2.wAgentCodeIn
		AND ISNULL(mal2.wExpireYearMth,'') = ''
		INNER JOIN dbo.mAgent ma2 
		ON mal2.wLvlAgentCodeIn = ma2.wAgentCodeIn 		
		AND ma2.wIsDirectCreditAcc = 'Y'
		WHERE (mal.wLvlAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = 'ALL')
		AND ISNULL(mal.wExpireYearMth,'') = ''
		GROUP BY mal.wAgentCodeIn, snbdl.wAgentCodeIn
	)
		
	--直接授信Agent的下線,排除其他直接授信或其下線...
	INSERT INTO #tmpDownLineAgent ( wAgentCodeIn, wLvlAgentCodeIn )		
	SELECT dl.wAgentCodeIn, dl.wLvlAgentCodeIn
	FROM cteDirectLevel dl	
	INNER JOIN mAgentLevel mal
	ON dl.wAgentCodeIn = mal.wAgentCodeIn
	AND dl.wDirectLevel = mal.wAgentLevel
	AND ISNULL(mal.wExpireYearMth,'') = ''
	--SELECT * FROM #tmpDownLineAgent

	INSERT INTO #sAgentOverdueLst ( wAgentCodeIn )		
	SELECT DISTINCT dla.wLvlAgentCodeIn
	FROM dbo.mAgentIOU iou
	INNER JOIN #tmpDownLineAgent dla
		ON iou.wAgentCodeIn = dla.wAgentCodeIn
	WHERE iou.wOutstanding - iou.wFreezeAmt > 0 --扣除凍結數後仲有餘數的話
	AND iou.wOverdue = 'Y'
	--SELECT * FROM #sAgentOverdueLst

	INSERT INTO #sDayPassed	( wAgentCodeIn, wDayPassed )
	SELECT 
		dla.wLvlAgentCodeIn,
		MAX(DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), @sNow) - ISNULL(iou.wCreditDay, 0) + 1) AS wDayPassed
	FROM dbo.mAgentIOU iou	
	INNER JOIN #tmpDownLineAgent dla
		ON iou.wAgentCodeIn = dla.wAgentCodeIn
	INNER JOIN #sAgentOverdueLst saol
		ON saol.wAgentCodeIn = dla.wLvlAgentCodeIn
	WHERE iou.wOutstanding - iou.wFreezeAmt > 0
	GROUP BY 
		dla.wLvlAgentCodeIn
				
	INSERT INTO #GetAgentLabel_ResultData ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )		
	SELECT wAgentCodeIn,
		'IOU_OVER100DAYS',
		'4',
		'#FFFFFF',
		'#000000',
		'IOU_OVER100DAYS'
	FROM #sDayPassed
	WHERE wDayPassed >= 100			

	------------------------------------------------------------------------------------------------------
			SELECT 
			dla.wLvlAgentCodeIn AS wAgentCodeIn,
			MIN(DATEDIFF(DAY, esit.wCurDateTime, @sNow)) AS wDateDiff
		FROM dbo.eSpecialIOUTran AS esit WITH (NOLOCK)
		INNER JOIN #tmpDownLineAgent dla
			ON esit.wAgentCodeIn = dla.wAgentCodeIn
		WHERE RIGHT(esit.wTranType, 1) = 'R'
			AND esit.wLastSettleDate IS NOT NULL
			AND ISNULL(esit.wIsVoid, 'N') = 'N'
			AND esit.wReturnType = 'C'
		GROUP BY dla.wLvlAgentCodeIn
	;WITH cteDateDiffList AS (
		SELECT 
			dla.wLvlAgentCodeIn AS wAgentCodeIn,
			MIN(DATEDIFF(DAY, esit.wCurDateTime, @sNow)) AS wDateDiff
		FROM dbo.eSpecialIOUTran AS esit WITH (NOLOCK)
		INNER JOIN #tmpDownLineAgent dla
			ON esit.wAgentCodeIn = dla.wAgentCodeIn
		WHERE RIGHT(esit.wTranType, 1) = 'R'
			AND esit.wLastSettleDate IS NOT NULL
			AND ISNULL(esit.wIsVoid, 'N') = 'N'
			AND esit.wReturnType = 'C'
		GROUP BY dla.wLvlAgentCodeIn

		UNION ALL
				
		SELECT 
			dla.wLvlAgentCodeIn AS wAgentCodeIn,
			MIN(DATEDIFF(DAY, eit.wCurDateTime, @sNow)) AS wDateDiff
		FROM dbo.eIOUTran AS eit WITH (INDEX(eIOUTran_idx))
		INNER JOIN #tmpDownLineAgent dla
			ON eit.wAgentCodeIn = dla.wAgentCodeIn
		WHERE RIGHT(eit.wTranType, 1) = 'R'
			AND eit.wLastSettleDate IS NOT NULL
			AND ISNULL(eit.wIsVoid, 'N') = 'N'
			AND eit.wReturnType = 'C'
		GROUP BY dla.wLvlAgentCodeIn				
	)
	INSERT INTO #sMinDateDiff ( wAgentCodeIn, wDateDiff )					
	SELECT 
		cdl.wAgentCodeIn, 
		MIN(cdl.wDateDiff) AS wDateDiff
	FROM cteDateDiffList cdl
	INNER JOIN #sAgentOverdueLst saol
			ON saol.wAgentCodeIn = cdl.wAgentCodeIn
	GROUP BY
		cdl.wAgentCodeIn


	--最後回數日期
	--DECLARE @sMinDateDiff INT = CASE WHEN @sSIOUCMinDateDiff > @sIOUCMinDateDiff THEN @sIOUCMinDateDiff ELSE @sSIOUCMinDateDiff END 
			
	-- 欠M60天無回數：有欠M戶口, 超過60天無現碼回M戶口	
	INSERT INTO #GetAgentLabel_ResultData ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )		
	SELECT saol.wAgentCodeIn,
		'60NORETURN',
		'3',
		'#FFFFFF',
		'#000000',
		'60NORETURN'				
	FROM #sAgentOverdueLst saol
	LEFT JOIN #sMinDateDiff sm
		ON sm.wAgentCodeIn = saol.wAgentCodeIn
	LEFT JOIN #sDayPassed sdp
		ON sdp.wAgentCodeIn = saol.wAgentCodeIn
	WHERE 
		ISNULL(sm.wDateDiff, 9999) > 60
		AND ISNULL(sdp.wDayPassed, 0) >= 60

	------------------------------------------------------------------------------------------------------
	;With cteAllRollTranDtl AS
	(
		Select vr.wAgentCodeIn, wRolling, wDate from arch.vwRollTranDtl vr WITH (nolock)
		INNER JOIN #sAgentOverdueLst saol
			ON saol.wAgentCodeIn = vr.wAgentCodeIn
		INNER JOIN #tmpDownLineAgent dla
			ON vr.wAgentCodeIn = dla.wAgentCodeIn	
		INNER JOIN #sDayPassed sdp
			ON sdp.wAgentCodeIn = vr.wAgentCodeIn
		WHERE 
			DATEDIFF(DAY, vr.wDate, @sNow) <= sdp.wDayPassed

		UNION ALL

		Select r.wAgentCodeIn, wRolling, wDate from dbo.eRollTranDtl r WITH (nolock)
		INNER JOIN #sAgentOverdueLst saol
			ON saol.wAgentCodeIn = r.wAgentCodeIn
		INNER JOIN #tmpDownLineAgent dla
			ON r.wAgentCodeIn = dla.wAgentCodeIn	
		INNER JOIN #sDayPassed sdp
			ON sdp.wAgentCodeIn = r.wAgentCodeIn
		WHERE 
			DATEDIFF(DAY, r.wDate, @sNow) <= sdp.wDayPassed
	)
	INSERT INTO #sAgentHaveRollingLst ( wAgentCodeIn, wHaveRolling )					
	SELECT 
		ertd.wAgentCodeIn,
		CASE WHEN SUM(ertd.wRolling) > 0 THEN 'Y' ELSE 'N' END AS wHaveRolling
	FROM cteAllRollTranDtl ertd	
	GROUP BY
		ertd.wAgentCodeIn

	--OP#4283
	--3) 欠M+有轉碼且30天有回數：有欠M戶口, 30天內有轉碼而且有現碼回M
	--4) 欠M+有轉碼且30天無回數：有欠M戶口, 30天內有轉碼而且無現碼回M
	--5) 欠M+無轉碼且30天無回數：有欠M戶口, 30天內無轉碼而且無現碼回M
	--6) 欠M+無轉碼且30天有回數：有欠M戶口, 30天內無轉碼而且有現碼回M

	--OP#4730 
	--補充定義: 欠M為30天或以上,過期期間沒有轉碼,及無安排回數。睇最長天期 (數據需扣除本戶及連下線的凍結)

	INSERT INTO #GetAgentLabel_ResultData ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )				
	SELECT saol.wAgentCodeIn,
		CASE WHEN ISNULL(smdd.wDateDiff, 9999) > sdp.wDayPassed THEN 
			IIF(ISNULL(wHaveRolling, 'N') = 'Y', '30NORETURNROLLING', --有轉碼
				'30NORETURNNOROLLING') --冇轉碼
		ELSE 
			IIF(ISNULL(wHaveRolling, 'N') = 'Y', '30RETURNROLLING', --有轉碼
				'30RETURNNOROLLING') --冇轉碼
		END, 
		CASE WHEN ISNULL(smdd.wDateDiff, 9999) > sdp.wDayPassed THEN '5' ELSE '8' END,
		CASE WHEN ISNULL(smdd.wDateDiff, 9999) > sdp.wDayPassed THEN '#FFFFFF' ELSE '#000000' END,
		'#FF0000',
		CASE WHEN ISNULL(smdd.wDateDiff, 9999) > sdp.wDayPassed THEN 
			IIF(ISNULL(wHaveRolling, 'N') = 'Y', '30NORETURNROLLING', --有轉碼
				'30NORETURNNOROLLING') --冇轉碼
		ELSE 
			IIF(ISNULL(wHaveRolling, 'N') = 'Y', '30RETURNROLLING', --有轉碼
				'30RETURNNOROLLING') --冇轉碼		
		END 
	FROM #sAgentOverdueLst saol
	LEFT JOIN #sAgentHaveRollingLst sahrl
		ON sahrl.wAgentCodeIn = saol.wAgentCodeIn
	LEFT JOIN #sDayPassed sdp
		ON sdp.wAgentCodeIn = saol.wAgentCodeIn
	LEFT JOIN #sMinDateDiff smdd
		ON smdd.wAgentCodeIn = saol.wAgentCodeIn
	WHERE 
		ISNULL(sdp.wDayPassed, 0) >= 30				
						
			

	--Convert Lang
	UPDATE rd
	SET rd.wTitle = lu.wTitle
	FROM #GetAgentLabel_ResultData rd
	INNER JOIN dbo.mLookUp lu
		ON rd.wLabel = lu.wCode
			AND lu.wType = 'AGENTCREDITLBL'
			AND lu.wCode != 'REOWEM'

	--Update Color when null
	UPDATE rd
	SET rd.wTextColor = '#FFFFFF'
	FROM #GetAgentLabel_ResultData rd
	WHERE ISNULL(wTextColor, '') = '';

	UPDATE rd
	SET rd.wBGColor = '#D61300'
	FROM #GetAgentLabel_ResultData rd
	WHERE ISNULL(wBGColor, '') = '';


	SELECT DISTINCT wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle
	FROM #GetAgentLabel_ResultData
	ORDER BY wAgentCodeIn, wSeq;

	IF OBJECT_ID('tempdb..#GetAgentLabel_ResultData') IS NOT NULL
		DROP TABLE #GetAgentLabel_ResultData;

	IF OBJECT_ID('tempdb..#tmpDownLineAgent') IS NOT NULL
		DROP TABLE #tmpDownLineAgent;

	IF OBJECT_ID('tempdb..#sFirstCredit') IS NOT NULL
		DROP TABLE #sFirstCredit;

	IF OBJECT_ID('tempdb..#sFirstExpired') IS NOT NULL
		DROP TABLE #sFirstExpired;

	IF OBJECT_ID('tempdb..#sDayPassed') IS NOT NULL
		DROP TABLE #sDayPassed;
		
	IF OBJECT_ID('tempdb..#sMinDateDiff') IS NOT NULL
		DROP TABLE #sMinDateDiff;

	IF OBJECT_ID('tempdb..#sAgentHaveRollingLst') IS NOT NULL
		DROP TABLE #sAgentHaveRollingLst;

	IF OBJECT_ID('tempdb..#sDirectCreditAccLst') IS NOT NULL
		DROP TABLE #sDirectCreditAccLst;

	IF OBJECT_ID('tempdb..#sNonBadDebtLst') IS NOT NULL
		DROP TABLE #sNonBadDebtLst;

	IF OBJECT_ID('tempdb..#sAgentOverdueLst') IS NOT NULL
		DROP TABLE #sAgentOverdueLst;
END;





GO
