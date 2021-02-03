SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentCreditLabel]
(
   /*
		 版面: 查數易 Label
		 2017/09/29 Nick: EXEC [spq].[GetAgentCreditLabel] 'ALL' 係Select晒全部agent
  		 2019-10-28_11:03:43 OP#34768 欠M label logic 更新 個lable所指的 欠M 及天數 都要把戶口全線"凍結數"及"個人借貸"扣除後，戶口數及天數作分析 去顯示  ***simon***
		 2019-11-08 OP#34653會籍FEATURE[新會籍] 股東欠M100天需要新增一個凍結禮遇服務label
		 2019-11-18 OP#34871, FEATURE [新會籍] 欠M label問題更新,需要排除有"直接授信"的下線
		 2019-12-18 OP#35685,一熊API特批會籍解凍狀態sync過mary 新增特批凍結禮遇、特批凍結服務、特批解凍服務 、特批解凍禮遇label
		 2019-12-26 OP#35685,欠M100天 和 壊帳 和 停M 都會觸發 : "凍結禮遇"   "凍結服務"
		 2020-01-10 OP#35685, 壊帳和停M 不看欠M100天也觸發: "凍結禮遇"   "凍結服務"
		 2020-05-19 OP#38607, 修改欠M有轉碼且30天有回數 標籤條件

		 EXEC [spq].[GetAgentCreditLabel] '1000010187'
   */
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;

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

	--CREATE TABLE #sDayPassedWithBadDebtLst (
	--	wAgentCodeIn		VARCHAR(14),
	--	wDayPassed			int
	--)
	CREATE TABLE #sAgentHoldServiceLst(
	     wAgentCodeIn		VARCHAR(14)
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

	--CREATE TABLE #sAgentOverdueWithBadDebtLst (
	--	wAgentCodeIn		VARCHAR(14)
	--)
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

	--;WITH cteDirectLevel AS (
	--	SELECT mal.wAgentCodeIn, snbdl.wAgentCodeIn AS wLvlAgentCodeIn, MAX(mal2.wAgentLevel) AS wDirectLevel
	--	FROM dbo.mAgentLevel mal
	--	INNER JOIN #sNonBadDebtLst snbdl
	--		ON snbdl.wAgentCodeIn = mal.wLvlAgentCodeIn
	--	INNER JOIN dbo.mAgentLevel mal2
	--	ON mal.wAgentCodeIn = mal2.wAgentCodeIn
	--	AND ISNULL(mal2.wExpireYearMth,'') = ''
	--	INNER JOIN dbo.mAgent ma2 
	--	ON mal2.wLvlAgentCodeIn = ma2.wAgentCodeIn 		
	--	AND ma2.wIsDirectCreditAcc = 'Y'
	--	WHERE (mal.wLvlAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = 'ALL')
	--	AND ISNULL(mal.wExpireYearMth,'') = ''
	--	GROUP BY mal.wAgentCodeIn, snbdl.wAgentCodeIn
	--)
		
	----直接授信Agent的下線,排除其他直接授信或其下線...
	--INSERT INTO #tmpDownLineAgent ( wAgentCodeIn, wLvlAgentCodeIn )		
	--SELECT dl.wAgentCodeIn, dl.wLvlAgentCodeIn
	--FROM cteDirectLevel dl	
	--INNER JOIN mAgentLevel mal
	--ON dl.wAgentCodeIn = mal.wAgentCodeIn
	--AND dl.wDirectLevel = mal.wAgentLevel
	--AND ISNULL(mal.wExpireYearMth,'') = ''

	--2019-11-11 OP#34871, FEATURE [新會籍] 欠M label問題更新,需要排除有"直接授信"的下線
	INSERT INTO #tmpDownLineAgent ( wAgentCodeIn, wLvlAgentCodeIn)		
	SELECT dcl.wAgentCodeIn,dcl.wLvlAgentCodeIn 
	FROM dbo.fnGetDirectCreditAccAgentList(IIF(@pAgentCodeIn = 'ALL','',@pAgentCodeIn), IIF(@pAgentCodeIn = 'ALL','Y','N'))  dcl
	INNER JOIN #sNonBadDebtLst snbdl ON dcl.wLvlAgentCodeIn = snbdl.wAgentCodeIn


	INSERT INTO #sAgentOverdueLst ( wAgentCodeIn )		
	SELECT DISTINCT dla.wLvlAgentCodeIn
	FROM dbo.mAgentIOU iou
	INNER JOIN #tmpDownLineAgent dla
		ON iou.wAgentCodeIn = dla.wAgentCodeIn
	WHERE (iou.wOutstanding - iou.wFreezeAmt > 0) --扣除凍結數後仲有餘數的話
	AND iou.wOverdue = 'Y'
	AND ISNULL(iou.wMType,'') <> 'CH' --扣除個人借貸, 2019-10-28_11:03:43 OP#34768 欠M 及天數 都要把戶口全線"凍結數"及"個人借貸"扣除後, 原本已經扣除(凍結數)

	INSERT INTO #sDayPassed	( wAgentCodeIn, wDayPassed )
	SELECT 
		dla.wLvlAgentCodeIn,
		MAX(DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), @sNow) - ISNULL(iou.wCreditDay, 0) + 1) AS wDayPassed
	FROM dbo.mAgentIOU iou	
	INNER JOIN #tmpDownLineAgent dla
		ON iou.wAgentCodeIn = dla.wAgentCodeIn
	INNER JOIN #sAgentOverdueLst saol
		ON saol.wAgentCodeIn = dla.wLvlAgentCodeIn
	WHERE (iou.wOutstanding - iou.wFreezeAmt > 0)
		AND ISNULL(iou.wMType,'') <> 'CH' --扣除個人借貸, 2019-10-28_11:03:43 OP#34768 欠M 及天數 都要把戶口全線"凍結數"及"個人借貸"扣除後, 原本已經扣除(凍結數)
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
    --2019-12-18 OP#35685,一熊API特批會籍解凍狀態sync過mary 新增特批凍結禮遇、特批凍結服務、特批解凍服務 、特批解凍禮遇label
	INSERT INTO #GetAgentLabel_ResultData ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT ma.wAgentCodeIn,
	     mai.wType AS wLabel,
		 wSeq = CASE mai.wType WHEN 'DE_FREEZE_GIFT' THEN 12
				WHEN 'DE_FREEZE_SERVICE' THEN 13
				WHEN 'FREEZE_GIFT' THEN 14 
				WHEN 'FREEZE_SERVICE' THEN 15 END,
		 ml.wForeGroundColor AS wBGColor,
		 ml.wBackGroundColorA AS wBGColor,
		 ml.wLabelTitle AS wTitle	
    FROM dbo.mAgent ma 
		INNER JOIN dbo.mAgentIdentity mai ON mai.wAgentCodeIn = ma.wAgentCodeIn
		INNER JOIN dbo.mAgentLabel ml ON ml.wLabelCode = mai.wType
		INNER JOIN dbo.mDepartment dm ON mai.wDeptRid = dm.RowID AND dm.wCode = 'MEMBER'
		WHERE mai.wType IN  ('DE_FREEZE_GIFT','DE_FREEZE_SERVICE','FREEZE_GIFT','FREEZE_SERVICE') 
		AND mai.wValue = 'Y'
		AND  (ma.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = 'ALL')	
	------------------------------------------------------------------------------------------------------
	--2019-11-08 OP#34653會籍FEATURE[新會籍] 股東欠M100天需要新增一個凍結禮遇服務label	
	--2019-12-19 OP#35685,一熊API特批會籍解凍狀態sync過mary,傳特批解凍服務或特批解凍禮遇 " 時, 便會把"凍結禮遇服務/禮遇" 取消掉.
	--2019-12-26 OP#35685,欠M100天 和 壊帳 和 停M 都會觸發 : "凍結禮遇"   "凍結服務"
	--CREATE TABLE #tmpDownLineAgentWithBadDebtLst (
	--	wAgentCodeIn		VARCHAR(14),
	--	wLvlAgentCodeIn		VARCHAR(14)
	--);

	--INSERT INTO #tmpDownLineAgentWithBadDebtLst ( wAgentCodeIn, wLvlAgentCodeIn)		
	--SELECT dcl.wAgentCodeIn,dcl.wLvlAgentCodeIn 
	--FROM dbo.fnGetDirectCreditAccAgentList(IIF(@pAgentCodeIn = 'ALL','',@pAgentCodeIn), IIF(@pAgentCodeIn = 'ALL','Y','N'))  dcl
	--INNER JOIN  #sDirectCreditAccLst  sdcal ON sdcal.wAgentCodeIn = dcl.wLvlAgentCodeIn

	--INSERT INTO #sAgentOverdueWithBadDebtLst ( wAgentCodeIn )		
	--SELECT DISTINCT dlab.wLvlAgentCodeIn
	--FROM dbo.mAgentIOU iou
	--INNER JOIN #tmpDownLineAgentWithBadDebtLst dlab
	--	ON iou.wAgentCodeIn = dlab.wAgentCodeIn
	--WHERE (iou.wOutstanding - iou.wFreezeAmt > 0) --扣除凍結數後仲有餘數的話
	--AND iou.wOverdue = 'Y'
	--AND ISNULL(iou.wMType,'') <> 'CH' --扣除個人借貸, 2019-10-28_11:03:43 OP#34768 欠M 及天數 都要把戶口全線"凍結數"及"個人借貸"扣除後, 原本已經扣除(凍結數)


	--INSERT INTO #sDayPassedWithBadDebtLst( wAgentCodeIn, wDayPassed )
	--SELECT 
	--	dlab.wLvlAgentCodeIn,
	--	MAX(DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), @sNow) - ISNULL(iou.wCreditDay, 0) + 1) AS wDayPassed
	--FROM dbo.mAgentIOU iou	
	--INNER JOIN #tmpDownLineAgentWithBadDebtLst dlab
	--	ON iou.wAgentCodeIn = dlab.wAgentCodeIn
	--INNER JOIN #sAgentOverdueWithBadDebtLst saol
	--	ON saol.wAgentCodeIn = dlab.wLvlAgentCodeIn
	--WHERE (iou.wOutstanding - iou.wFreezeAmt > 0)
	--	AND ISNULL(iou.wMType,'') <> 'CH' --扣除個人借貸, 2019-10-28_11:03:43 OP#34768 欠M 及天數 都要把戶口全線"凍結數"及"個人借貸"扣除後, 原本已經扣除(凍結數)
	--GROUP BY 
	--	dlab.wLvlAgentCodeIn

	--2020-01-10 OP#35685, 壊帳和停M 不看欠M100天也觸發: "凍結禮遇"   "凍結服務"
	;WITH cteAgent100DayLst AS (
	  SELECT wAgentCodeIn 
	        FROM  #GetAgentLabel_ResultData 
			WHERE wLabel IN ( 'IOU_OVER100DAYS' ,'BADDEBT')
	  UNION ALL
	  SELECT  ma.wAgentCodeIn 
			FROM  dbo.mAgent ma 
			INNER JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn 
				  AND  ISNULL(mae.wStopM,'') = 'Y'   
			WHERE (ma.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = 'ALL')	
	)
	 INSERT INTO #sAgentHoldServiceLst( wAgentCodeIn)
	 SELECT DISTINCT wAgentCodeIn FROM cteAgent100DayLst

	INSERT INTO #GetAgentLabel_ResultData ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )		
	SELECT sahs.wAgentCodeIn,
		'HOLDGIFT',
		'5',
		'#FFFFFF',
		'#000000',
		'HOLDGIFT'
	FROM #sAgentHoldServiceLst sahs
	OUTER APPLY (SELECT ard.wAgentCodeIn FROM  #GetAgentLabel_ResultData ard WHERE ard.wAgentCodeIn = sahs.wAgentCodeIn AND ard.wLabel = 'DE_FREEZE_GIFT') AS  ardl
	WHERE ardl.wAgentCodeIn IS NULL 

	INSERT INTO #GetAgentLabel_ResultData ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )		
	SELECT sahs.wAgentCodeIn,
		'HOLDSERVICE',
		'5',
		'#FFFFFF',
		'#000000',
		'HOLDSERVICE'
	FROM #sAgentHoldServiceLst sahs
	OUTER APPLY (SELECT ard.wAgentCodeIn FROM  #GetAgentLabel_ResultData ard WHERE ard.wAgentCodeIn = sahs.wAgentCodeIn AND ard.wLabel = 'DE_FREEZE_SERVICE') AS  ardl
	WHERE ardl.wAgentCodeIn IS NULL
	------------------------------------------------------------------------------------------------------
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
			AND esit.wReturnType IN ('C', 'S', 'T')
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
			AND eit.wReturnType IN ('C', 'S', 'T')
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
		--Select vr.wAgentCodeIn, wRolling, wDate from arch.vwRollTranDtl vr WITH (nolock)
		--INNER JOIN #sAgentOverdueLst saol
		--	ON saol.wAgentCodeIn = vr.wAgentCodeIn
		--INNER JOIN #tmpDownLineAgent dla
		--	ON vr.wAgentCodeIn = dla.wAgentCodeIn	
		--INNER JOIN #sDayPassed sdp
		--	ON sdp.wAgentCodeIn = vr.wAgentCodeIn
		--WHERE 
		--	DATEDIFF(DAY, vr.wDate, @sNow) <= sdp.wDayPassed

		--UNION ALL
		-- 拎30日內既轉碼數
		Select r.wAgentCodeIn, wRolling, wDate from dbo.eRollTranDtl r WITH (nolock)
		INNER JOIN #sAgentOverdueLst saol
			ON saol.wAgentCodeIn = r.wAgentCodeIn
		INNER JOIN #tmpDownLineAgent dla
			ON r.wAgentCodeIn = dla.wAgentCodeIn	
		INNER JOIN #sDayPassed sdp
			ON sdp.wAgentCodeIn = r.wAgentCodeIn
		WHERE 
			--DATEDIFF(DAY, r.wDate, @sNow) <= sdp.wDayPassed
			DATEDIFF(DAY, r.wDate, @sNow) <= 30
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

	-- 2020-05-19 OP#38607
	-- 欠M, 有轉碼且30天有回數：欠M戶口, 30天內有轉碼且30天內有安排回數 (數據需扣除本戶及連下線的凍結)
	-- 欠M, 有轉碼且30天無回數：欠M戶口, 30天內有轉碼且30天內無安排回數 (數據需扣除本戶及連下線的凍結)
	-- 欠M, 無轉碼且30天無回數：欠M戶口, 30天內無轉碼且30天內無安排回數 (數據需扣除本戶及連下線的凍結)
	-- 欠M, 無轉碼且30天有回數：欠M戶口, 30天內無轉碼且30天內有安排回數 (數據需扣除本戶及連下線的凍結)

	INSERT INTO #GetAgentLabel_ResultData ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )				
	SELECT saol.wAgentCodeIn,
		CASE WHEN ISNULL(smdd.wDateDiff, 9999) > 30 THEN 
			IIF(ISNULL(wHaveRolling, 'N') = 'Y', '30NORETURNROLLING', --有轉碼
				'30NORETURNNOROLLING') --冇轉碼
		ELSE 
			IIF(ISNULL(wHaveRolling, 'N') = 'Y', '30RETURNROLLING', --有轉碼
				'30RETURNNOROLLING') --冇轉碼
		END, 
		CASE WHEN ISNULL(smdd.wDateDiff, 9999) > 30 THEN '5' ELSE '8' END,
		CASE WHEN ISNULL(smdd.wDateDiff, 9999) > 30 THEN '#FFFFFF' ELSE '#000000' END,
		'#FF0000',
		CASE WHEN ISNULL(smdd.wDateDiff, 9999) > 30 THEN 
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
						
	-- OP#38754, 系統自動計算建議壞帳戶口, 查數易show呆賬
	INSERT INTO #GetAgentLabel_ResultData ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT 
		als.AgentCodeIn,
		als.LabelCode,
		2,
		ls.FontColor,
		ls.BackgroundColor,
		ll.LabelTitle
	FROM SUNERP.dbo.AgentLabelSnapshot als
	INNER JOIN SUNERP.dbo.LabelSet ls
		ON ls.LabelCode = als.LabelCode
	INNER JOIN SUNERP.dbo.LabelLang ll
		ON ll.LabelCode = ls.LabelCode
		AND ll.Lang = 'zh-TW'
	WHERE 
		(als.AgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = 'ALL')
		AND als.LabelCode = 'CREDITBADDEBT'


	-- OP#42212, 存款回贈更改 20201228
	;WITH cteAgentChipIntType AS  
	(
		SELECT TOP 1
		acit.AgentCodeIn AS wAgentCodeIn,
		acit.ChipIntType AS wLabel,
		0 AS wSeq ,
		( CASE
				WHEN acit.ChipIntType = 'HOLD_INT'
					THEN '#B63A49'
				WHEN acit.ChipIntType = 'EXPIRE_INT'
					THEN '#FFFFFF'
			END ) AS wTextColor,
		( CASE
				WHEN acit.ChipIntType = 'HOLD_INT'
					THEN '#FBE900'
				WHEN acit.ChipIntType = 'EXPIRE_INT'
					THEN '#555555'
			END ) AS wBGColor,
		 (
			CASE
				WHEN acit.ChipIntType = 'HOLD_INT'
					THEN N'保留日息'
				WHEN acit.ChipIntType = 'EXPIRE_INT'
					THEN N'暫停日息'
				 END ) AS  wTitle
		FROM SUNERP.dbo.AgentChipIntType acit 
		WHERE acit.AgentCodeIn = @pAgentCodeIn
		ORDER BY acit.YearMth desc
	)
	INSERT INTO #GetAgentLabel_ResultData ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT caci.wAgentCodeIn,
           caci.wLabel,
           caci.wSeq,
           caci.wTextColor,
           caci.wBGColor,
           caci.wTitle
	FROM cteAgentChipIntType caci
	WHERE caci.wLabel = 'HOLD_INT' OR caci.wLabel = 'EXPIRE_INT'


	--Convert Lang
	UPDATE rd
	SET rd.wTitle = lu.wTitle
	FROM #GetAgentLabel_ResultData rd
	INNER JOIN dbo.mLookUp lu
		ON rd.wLabel = lu.wCode
			AND lu.wType =  'AGENTCREDITLBL'
			AND lu.wCode NOT IN ('REOWEM', 'CREDITBADDEBT')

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

	IF OBJECT_ID('tempdb..#sAgentHoldServiceLst') IS NOT NULL
		DROP TABLE #sAgentHoldServiceLst;	

END;
GO
