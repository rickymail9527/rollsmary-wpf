SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[GenOperateTableHisSMS]
/*
	版面:改為由[spa].[GenOpsManTableHisTotalAndDetailSMS] 調用,  系統每日自動於00:30, 8:30, 16:30發送該時段內還在場/已離場狀態訊息
	job call sp為不再直接調這個SP	
	Remark:2018-07-10 OP#20440 OPSMAN SMS 的發送次序調整, 改為由[spa].[GenOpsManTableHisTotalAndDetailSMS] 調用 
	exec [spa].[GenOperateTableHisSMS]
*/
AS
BEGIN
	DECLARE @sXML XML;
/*
--wStatusOperate 營運單的狀態有：
1.設定中，2.要求開場， 3.要求修改， 4.要求取消 5.要求加彩 6.要求離場  7.要求修改佔成  8.已發離場信息  9.已取消  10.已離場 11.已結算
--   在場: 3,5,6,7,8 / 4(要區分第一次場或第二場后)
--     離場: 10,11
wStatusPlace: 1.等待確認  2.確認  3.不確認
 S1:如果現在最后一場的狀態 1.設定中/2.要求開場/，那本場不需要發,  如果有上一場照樣要發
 S2:第一場要求取消, 要判斷開工金額,如果沒有開工金額的話,表示沒開過場,不需要發,  第二場后,照樣發上一場的.
 S3:最后一場,如果是已取消,則整張單不需要發
 
 */
	--IF 1 = 1 --OR EXISTS(SELECT 1 FROM dbo.mSysTable WHERE wItemCode = 'IS_ENABLE_OPERATE_TABLE_HIS_SMS' AND wValue = 'Y')
	BEGIN

		DECLARE @sDate DATETIME2(7) = dbo.fnUTC8Now(); --取8小時 前的
		--DATEADD(DAY,-1,@sDate)
		SELECT  RowID, wOperateTranRID, wOperateTranDtlRID, wSeqNo, wCurDateTime, wStatusPlace, wStatusOperate, wUpdBy, wUpdDt 
			INTO #StatusHis  
			FROM dbo.eOperateTranDtlStatusHis 
			WHERE  wCurDateTime >= DATEADD(HOUR,-8,@sDate);  

		WITH cteStatusHis AS ( --符合日期條件的記錄
		  SELECT  RowID, wOperateTranRID, wOperateTranDtlRID, wSeqNo, wCurDateTime, wStatusPlace, wStatusOperate, wUpdBy, wUpdDt   
			FROM #StatusHis AS sh
	
		),
		cteMaxSeqNoDate AS ( --最后一場最新的信息(Max wSeqNo, Max wCurDateTime )
			SELECT sh.wOperateTranRID,sh.wOperateTranDtlRID,sh.wSeqNo AS  wMaxSeqNo,MAX(sh.wCurDateTime)   AS wMaxCurDateTime
			 FROM cteStatusHis AS sh INNER JOIN 
			 (SELECT  sh.wOperateTranRID,MAX(sh.wSeqNo) AS wMaxSeqNo
				FROM cteStatusHis AS sh		
				GROUP BY sh.wOperateTranRID) 
				AS m ON sh.wOperateTranRID = m.wOperateTranRID AND sh.wSeqNo = m.wMaxSeqNo
			 GROUP BY sh.wOperateTranRID, sh.wOperateTranDtlRID,sh.wSeqNo
		), 
		cteMaxSeqNoStatusHis AS ( --最后一場的狀態記錄
		 SELECT sh.*
			FROM cteStatusHis AS sh INNER JOIN 
				  cteMaxSeqNoDate AS ms ON sh.wOperateTranDtlRID = ms.wOperateTranDtlRID AND sh.wSeqNo = ms.wMaxSeqNo AND sh.wCurDateTime = ms.wMaxCurDateTime
			 WHERE sh.wSeqNo > 1
		),
		cteMaxDate  AS( --每一場最大的日期
		SELECT wOperateTranRID,wOperateTranDtlRID,  wSeqNo, MAX(wCurDateTime) AS wMaxCurDateTime
			FROM cteStatusHis AS sh
			 GROUP BY sh.wOperateTranRID, sh.wOperateTranDtlRID, sh.wSeqNo
		),
		cteUniqueStatusHis AS(  --每一場最后的狀態記錄
		SELECT sh.*, mssh.wStatusPlace AS wMaxStatusPlace, mssh.wStatusOperate wMaxStatusOperate
			FROM cteStatusHis AS sh INNER JOIN 
			cteMaxDate AS m ON sh.wOperateTranDtlRID = m.wOperateTranDtlRID AND sh.wSeqNo = m.wSeqNo AND sh.wCurDateTime = m.wMaxCurDateTime LEFT JOIN
			cteMaxSeqNoStatusHis mssh ON sh.wOperateTranRID = mssh.wOperateTranRID 
		), cteResultStatusHis AS (
			SELECT *  
			FROM cteUniqueStatusHis AS ush     -- S1:如果現在最后一場的狀態 1.設定中/2.要求開場/，那本場不需要發,  如果有上一場照樣要發
			--WHERE (ush.wStatusOperate IN ('3','5','6','7','8','10','11') OR
			WHERE (ush.wStatusOperate IN ('3','5','6','7','8') OR --已離場暫時不需要發
				  (ush.wStatusOperate = '2' AND ush.wStatusPlace = '2') OR
						(ush.wStatusOperate = '4' AND EXISTS(SELECT TOP  1 RowID FROM dbo.eOperateTranDtlCapital AS otdc WHERE otdc.wOperateTranDtlRID = ush.wOperateTranDtlRID))) AND  -- S2:第一場要求取消, 要判斷開工金額,如果沒有開工金額的話,表示沒開過場,不需要發,  第二場后,照樣發上一場的.
				ISNULL(ush.wMaxStatusOperate,'') <> '9' --S3最后一場,如果是已取消,則整張單不需要發			
	  )
	   SELECT *
		INTO #ResultStatusHis
		FROM cteResultStatusHis AS rsh;

		SELECT @sXML = (SELECT op.wRefNo,
							   'Y' AS wIsShift
							FROM #ResultStatusHis h INNER JOIN
							dbo.eOperateTran AS op ON op.RowID = h.wOperateTranRID
							GROUP BY  op.wRefNo
							FOR XML RAW('Record'), ROOT('DataSet'));
		--SELECT @sXML;
		--SELECT *  FROM #ResultStatusHis ORDER BY wOperateTranRID,  ;
		EXEC [spa].[SetQueProcs] 'OPERATETABLEHISSMS', @sXML, 0, '';

		IF OBJECT_ID('tempdb..#StatusHis') IS NOT NULL
          DROP TABLE #StatusHis;
		IF OBJECT_ID('tempdb..#ResultStatusHis') IS NOT NULL
          DROP TABLE #ResultStatusHis;
	END
END 
GO
