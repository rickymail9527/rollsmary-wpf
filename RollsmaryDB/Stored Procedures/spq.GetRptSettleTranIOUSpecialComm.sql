SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptSettleTranIOUSpecialComm](
/*
  OP#21076 糧單->(第四版后面) M特批佣金明細
  exec [spq].[GetRptSettleTranIOUSpecialComm] '201807','1000010180','Y'

  Remark: 有參考了SP [spq].[GetSettleTranSummary_Report] 糧單總表 & [spq].[GetRptMarker_Report] 借貸現況表
  select * from eSettleTranIOUSpecialComm_TryRun
*/
	@pYearMth VARCHAR(6),
	@pAgentCodeIn VARCHAR(14),
	@pTryRunMode VARCHAR(1) = 'N' --'Y' is use eSettleTranIOUSpecialComm_TryRun
)
AS
BEGIN
	SET NOCOUNT ON;
	--for dbml
	/*
	DECLARE @sRtnReult AS TABLE(
	    wRecType VARCHAR(20),--CUR_COMM:本月應得/EXPIRE_COMM:本月過期  /HOLD_COMM:本月保留/LAST_HOLD_COMM:上月保留
		wOrder INT,
		wYearMth VARCHAR(6),
		wDate datetime,
		wCurDateTime datetime,--簽單日期
		wAgentCodeIn varchar(14),
		wAgentCode_Display nvarchar(40) , --代理名稱 
		wDnAgentCodeIn VARCHAR(14),
		wDnAgentCode_Display nvarchar(40) , --代理名稱 
		wRolling  DECIMAL(18,4),--轉碼數(萬)
		wRefNo varchar(15),  --M單號
		wLocationEName varchar(50),
		wLocationCName nvarchar(50),--地區
		wLocationGrp varchar(15),
		wCompNo int,
		wCompCName nvarchar(30),
		wCageCodeIn VARCHAR(14),
		wCageCName NVARCHAR(30),--場館
		wBorrower nvarchar(100),--借款人
		wCurrCode  VARCHAR(3),  --貨幣
		wMarkerAmt DECIMAL(18,4),--簽碼(萬) = Marker
		wSpecialComm DECIMAL(18,4)--M特批佣金
	);

	--demo數據
	INSERT INTO @sRtnReult
		EXEC [test].[GetRptSettleTranIOUSpecialComm_DemoData] @pYearMth, @pAgentCodeIn,@pTryRunMode

	SELECT * FROM @sRtnReult;
	RETURN;
	--*/
	/*
	
	1.上月保留  wRecType ='BF_HOLD_COMM' AND wYearMth = '201809'
	2.本月應得   wRecType ='CUR_COMM' AND wYearMth = '201809'
	3.本月保留 wRecType ='HOLD_COMM' AND wYearMth = '201809'
	4.本月過期 wRecType ='EXPIRE_COMM' AND wYearMth = '201809'
	*/
	CREATE TABLE #sMarkertmp(
		wRecType VARCHAR(20),--CUR_COMM:本月應得/EXPIRE_COMM:本月過期  /HOLD_COMM:本月保留/LAST_HOLD_COMM:上月保留
		wYearMth VARCHAR(6),
		wDate datetime,
		wCurDateTime datetime,--簽單日期
		wAgentCodeIn varchar(14),
		wAgentCode_Display nvarchar(40) , --代理名稱 
		wDnAgentCodeIn VARCHAR(14),
		wDnAgentCode_Display nvarchar(40) , --代理名稱 
		wRolling  DECIMAL(18,4),--轉碼數(萬)
		wRefNo varchar(15),  --M單號
		wCompNo int,
		wCageCodeIn VARCHAR(14),
		wBorrower nvarchar(100),--借款人
		wCurrCode  VARCHAR(3),  --貨幣
		wMarkerAmt DECIMAL(18,4),--簽碼(萬)
		wSpecialComm DECIMAL(18,4)--M特批佣金
	);
	

	
  IF (@pTryRunMode = 'Y')
  BEGIN  
	   ;WITH cteEstisctr AS(
		  SELECT --本月
				 esti.wRecType,
				 esti.wYearMth,
				 esti.wSettleCompNo,
				 esti.wSettleCageCodeIn,
				 esti.wAgentCodeIn,
				 esti.wDnAgentCodeIn,
				 esti.wIOURefNo,
				 esti.wCurrCode,
				 SUM(esti.wRollingAmt) AS wRollingAmt,
				 SUM(esti.wSpecialComm) AS wSpecialComm
			FROM  dbo.eSettleTranIOUSpecialComm_TryRun esti WITH(NOLOCK) 
			WHERE 	
				esti.wAgentCodeIn = @pAgentCodeIn
			AND 
				esti.wYearMth = @pYearMth
			GROUP BY esti.wSettleCompNo,esti.wSettleCageCodeIn,esti.wAgentCodeIn,esti.wDnAgentCodeIn,esti.wYearMth,esti.wRecType,esti.wIOURefNo,esti.wCurrCode	
		-- 2018-12-04 上月保留已經Copy到本月, 所以不需要查上月的
		 --UNION ALL --上月保留
		 --SELECT 
			--	'LAST_' +  esti.wRecType AS wRecType,
			--	 esti.wYearMth,
			--	 esti.wSettleCompNo,
			--	 esti.wSettleCageCodeIn,
			--	 esti.wAgentCodeIn,
			--	 esti.wDnAgentCodeIn,
			--	 esti.wIOURefNo,
			--	 esti.wCurrCode,
			--	 SUM(esti.wRollingAmt) AS wRollingAmt,
			--	 SUM(esti.wSpecialComm) AS wSpecialComm
			--FROM  dbo.eSettleTranIOUSpecialComm_TryRun esti WITH(NOLOCK) 
			--WHERE 	
			--	esti.wAgentCodeIn = @pAgentCodeIn
			--AND 
			--	esti.wYearMth = @sLastMonYearMth
			--AND 
			--	esti.wRecType = 'HOLD_COMM'
			--GROUP BY esti.wSettleCompNo,esti.wSettleCageCodeIn,esti.wAgentCodeIn,esti.wDnAgentCodeIn,esti.wYearMth,esti.wRecType,esti.wIOURefNo,esti.wCurrCode		
	   )
	   INSERT INTO #sMarkertmp
	   (
	       wRecType,
	       wYearMth,
	       wDate,
	       wCurDateTime,
	       wAgentCodeIn,
	       wAgentCode_Display,
	       wDnAgentCodeIn,
	       wDnAgentCode_Display,
	       wRolling,
	       wRefNo,
	       wCompNo,
	       wCageCodeIn,
	       wBorrower,
	       wCurrCode,
	       wMarkerAmt,
	       wSpecialComm
	   )	   
	   SELECT estig.wRecType,
			estig.wYearMth,
			iou.wDate,
			iou.wCurDateTime,
			iou.wAgentCodeIn,
			ag.wAgentCode_Display,
			estig.wDnAgentCodeIn,
			dn.wAgentCode_Display AS wDnAgentCode_Display,
			estig.wRollingAmt,
			estig.wIOURefNo,
			iou.wCompNo,
			iou.wCageCodeIn,
			iou.wBorrower,
			iou.wCurrCode,
			iou.wAmount,
			estig.wSpecialComm
			FROM  cteEstisctr estig
			INNER JOIN dbo.eIOUTran iou WITH(NOLOCK) ON estig.wIOURefNo = iou.wRefNo
			INNER JOIN mAgent ag  with (nolock) on ag.wAgentCodeIn = estig.wAgentCodeIn 
			INNER JOIN mAgent dn  with (nolock) on dn.wAgentCodeIn = estig.wDnAgentCodeIn 
			WHERE 
				iou.wTranType IN ('SO','IO','CIO','PO');
				
  END	
  ELSE	
  BEGIN
  ;WITH cteEstisctr AS(
		  SELECT --本月
				 esti.wRecType,
				 esti.wYearMth,
				 esti.wSettleCompNo,
				 esti.wSettleCageCodeIn,
				 esti.wAgentCodeIn,
				 esti.wDnAgentCodeIn,
				 esti.wIOURefNo,
				 esti.wCurrCode,
				 SUM(esti.wRollingAmt) AS wRollingAmt,
				 SUM(esti.wSpecialComm) AS wSpecialComm
			FROM  dbo.eSettleTranIOUSpecialComm esti WITH(NOLOCK) 
			WHERE 	
				esti.wAgentCodeIn = @pAgentCodeIn
			AND 
				esti.wYearMth = @pYearMth
			GROUP BY esti.wSettleCompNo,esti.wSettleCageCodeIn,esti.wAgentCodeIn,esti.wDnAgentCodeIn,esti.wYearMth,esti.wRecType,esti.wIOURefNo,esti.wCurrCode	
		  -- 2018-12-04 上月保留已經Copy到本月, 所以不需要查上月的
		 --UNION ALL --上月保留
		 --SELECT 
			--	'LAST_' +  esti.wRecType AS wRecType,
			--	 esti.wYearMth,
			--	 esti.wSettleCompNo,
			--	 esti.wSettleCageCodeIn,
			--	 esti.wAgentCodeIn,
			--	 esti.wDnAgentCodeIn,
			--	 esti.wIOURefNo,
			--	 esti.wCurrCode,
			--	 SUM(esti.wRollingAmt) AS wRollingAmt,
			--	 SUM(esti.wSpecialComm) AS wSpecialComm
			--FROM  dbo.eSettleTranIOUSpecialComm esti WITH(NOLOCK) 
			--WHERE 	
			--	esti.wAgentCodeIn = @pAgentCodeIn
			--AND 
			--	esti.wYearMth = @sLastMonYearMth
			--AND esti.wRecType = 'HOLD_COMM'
			--GROUP BY esti.wSettleCompNo,esti.wSettleCageCodeIn,esti.wAgentCodeIn,esti.wDnAgentCodeIn,esti.wYearMth,esti.wRecType,esti.wIOURefNo,esti.wCurrCode		

	   )
	   INSERT INTO #sMarkertmp
	   (
	       wRecType,
	       wYearMth,
	       wDate,
	       wCurDateTime,
	       wAgentCodeIn,
	       wAgentCode_Display,
	       wDnAgentCodeIn,
	       wDnAgentCode_Display,
	       wRolling,
	       wRefNo,
	       wCompNo,
	       wCageCodeIn,
	       wBorrower,
	       wCurrCode,
	       wMarkerAmt,
	       wSpecialComm
	   )	   
	   SELECT estig.wRecType,
			estig.wYearMth,
			iou.wDate,
			iou.wCurDateTime,
			iou.wAgentCodeIn,
			ag.wAgentCode_Display,
			estig.wDnAgentCodeIn,
			dn.wAgentCode_Display AS wDnAgentCode_Display,
			estig.wRollingAmt,
			estig.wIOURefNo,
			iou.wCompNo,
			iou.wCageCodeIn,
			iou.wBorrower,			
			iou.wCurrCode,
			iou.wAmount,
			estig.wSpecialComm
			FROM  cteEstisctr estig
			INNER JOIN dbo.eIOUTran iou WITH(NOLOCK) ON estig.wIOURefNo = iou.wRefNo
			INNER JOIN mAgent ag  with (nolock) on ag.wAgentCodeIn = estig.wAgentCodeIn 
			INNER JOIN mAgent dn  with (nolock) on dn.wAgentCodeIn = estig.wDnAgentCodeIn 
			WHERE 
				iou.wTranType IN ('SO','IO','CIO','PO');

  END
  	--wOrder INT,--1.上月保留/2.本月應得/3.本月保留/4.本月過期
		/*
	
	1.上月保留  wRecType ='BF_HOLD_COMM' AND wYearMth = '201809'
	2.本月應得   wRecType ='CUR_COMM' AND wYearMth = '201809'
	3.本月保留 wRecType ='HOLD_COMM' AND wYearMth = '201809'
	4.本月過期 wRecType ='EXPIRE_COMM' AND wYearMth = '201809'
	*/
	UPDATE #sMarkertmp SET wRecType = 'LAST_HOLD_COMM' WHERE wRecType = 'BF_HOLD_COMM';--2018-12-04 12:41 Fix BF_HOLD_COMM 顯示不了中文的問題 &  Report Group 的問題
 ; WITH cteResult AS (
	 SELECT m.wRecType,--上月應得BF_COMM >本月應得CUR_COMM >上月保留LAST_HOLD_COMM >本月保留HOLD_COMM >上月扣減BF_EXPIRE_COMM >本月扣減EXPIRE_COMM
		    wOrder = (CASE WHEN m.wRecType = 'BF_COMM' THEN 1 
						 WHEN m.wRecType = 'CUR_COMM' THEN 2 
						 WHEN m.wRecType = 'LAST_HOLD_COMM' THEN 3 
						 WHEN m.wRecType = 'HOLD_COMM' THEN 4  
						 WHEN m.wRecType = 'BF_EXPIRE_COMM' THEN 5 
						 WHEN m.wRecType = 'EXPIRE_COMM' THEN 6 ELSE 7 END),
		   m.wYearMth,
		   m.wDate,
           m.wCurDateTime,
           m.wAgentCodeIn,
           m.wAgentCode_Display,
		   m.wDnAgentCodeIn,
		   m.wDnAgentCode_Display,
           m.wRolling,
           m.wRefNo,
		   mc.wLocation AS wLocationEName,
		   mlu.wTitle AS wLocationCName,
		   mc.wLocationGrp, 
           m.wCompNo,
		   c.wCName AS wCageCName,
           m.wCageCodeIn,
           m.wBorrower,
           m.wCurrCode,
           m.wMarkerAmt,
           m.wSpecialComm
		FROM #sMarkertmp AS m 
		LEFT JOIN dbo.mCompany mc  with (nolock) ON mc.wCompNo = m.wCompNo 
		LEFT JOIN dbo.mCage c WITH (NOLOCK) ON c.wCageCodeIn = m.wCageCodeIn
		LEFT JOIN dbo.mLookUp mlu  with (nolock) ON mlu.wType = 'COUNTRY' AND mc.wLocation = mlu.wCode
   )
   SELECT *
	FROM cteResult r
	ORDER BY r.wOrder;

	IF OBJECT_ID('tempdb..#sRtnReult') IS NOT NULL
		DROP TABLE #sRtnReult;
	IF OBJECT_ID('tempdb..#sMarkertmp') IS NOT NULL
		DROP TABLE #sMarkertmp;
	IF OBJECT_ID('tempdb..#TmpExcludeAgentLst') IS NOT NULL
		DROP TABLE #TmpExcludeAgentLst;
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList;


END
GO
