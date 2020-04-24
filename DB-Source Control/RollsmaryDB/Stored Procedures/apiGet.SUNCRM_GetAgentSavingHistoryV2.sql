SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentSavingHistoryV2] (
/* 
        declare @tpage int;
		exec [apiGet].[SUNCRM_GetAgentSavingHistoryV2] '1000010233','2019-01-01',2,10,@tpage output;
		print @tpage;
        exec [apiGet].[SUNCRM_GetAgentSavingHistoryV2] '1000010180','2019-01-01',1,10,0
*/
	@pAgentCodeIn AS VARCHAR(14),
	@pCutOffDate DATETIME,
	@pPageIndex INT,
	@pPageSize INT = 200,
    @pTotalPageNum INT OUTPUT
	--@pTop   INT = 200--Default 50
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	--DBML
	--DECLARE @sRtn AS TABLE(
	--	wIndex  BIGINT IDENTITY(1,1),
	--	wRecordType  VARCHAR(10),--RECORD/BALANCE
	--	wRowNum INT,
	--	wChipTranRid BIGINT,
	--	wCurDateTime DATETIME2,
	--	wType  NVARCHAR(50),
	--	wAmount  NUMERIC(18,4),
	--	wCurrCode  VARCHAR(3),
	--	wRelateAccount NVARCHAR(500)
	--)
	--select * from @sRtn; return;


	--SELECT *  FROM @sRtn;
	DECLARE  @sLoopRowNum INT = 1,
			 @sLoopChipTranRid BIGINT,
			 @sLoopGuid  VARCHAR(30),
			 @sLoopRelateAccount NVARCHAR(500),
			 @sLoopType  NVARCHAR(50),--轉帳, 提款,存款,回M
			 @sRecordCount  INT,
			 @sLastRowNum   INT,
			 @sLastBalance NUMERIC(18,4),
			 @sLastCurrCode  VARCHAR(3),
			 @sLastChipTranRid BIGINT;


	CREATE TABLE #sResult (
		wIndex  BIGINT IDENTITY(1,1),
		wRecordType  VARCHAR(20),--RECORD/BALANCE/wStoreCashChipHKD/wFreezeAmtHKD/
		wRowNum INT,
		wChipTranRid BIGINT,
		wCurDateTime DATETIME2,
		wType  NVARCHAR(50),
		wAmount  NUMERIC(18,4),
		wCurrCode  VARCHAR(3),
		wRelateAccount NVARCHAR(500),
		wGuid  VARCHAR(30)
	);

	CREATE TABLE #sPrePageResult ( --@pPageIndex > 1時, 要用這個算當前的Balace
		wIndex  BIGINT IDENTITY(1,1),
		wRecordType  VARCHAR(20),--RECORD/BALANCE/wStoreCashChipHKD/wFreezeAmtHKD/
		wRowNum INT,
		wChipTranRid BIGINT,
		wCurDateTime DATETIME2,
		wType  NVARCHAR(50),
		wAmount  NUMERIC(18,4),
		wCurrCode  VARCHAR(3),
		wRelateAccount NVARCHAR(500),
		wGuid  VARCHAR(30)
	);

	CREATE TABLE #sAllGuidChipTran(
		RowID  BIGINT,
		wTranType VARCHAR(2),
		wAgentCodeIn  VARCHAR(14),
		wRefNo  VARCHAR(15),
		wStoreType  VARCHAR(10),
		wType CHAR(1),
		wStatus CHAR(1),
		wIsInternal CHAR(1),
		wIOURefNo VARCHAR(15),
		wGuid VARCHAR(30)
	);

	/*savingAmountHKD
	  frozenAmountHKD
	  這兩個Total值參考了查數易->集團概況->存卡(萬),  凍結存款(萬)
	  即下面這個SP		
	 [spq].[GetAgentSummary_AmountByCurrCode]
		*/
	CREATE TABLE #sCurrRate(
		wCurrCode varchar(3),
		wFxRate numeric(12,6),
		wFxRateMonth numeric(12,6),
		wFxRateDefault numeric(12,6)
	);
	--DECLARE @sCutOffDate as DATE;
	--SET @sCutOffDate = CONVERT(DATE, Getdate())
	
	DECLARE @sYearMth VARCHAR(6);
	
	SELECT @sYearMth =  p.wYear + p.wMonth
		FROM (
			SELECT TOP 1 wCompNo,
				wDate,
				wShift,
				wLineGrp
			FROM eCompShift

			ORDER BY wDate DESC,
				wShift DESC
			) e
		LEFT JOIN mSettlePeriod p
			ON p.wCompNo = e.wCompNo
				AND e.wDate BETWEEN p.wStartDate AND p.wEndDate

	INSERT INTO #sCurrRate
	SELECT mc.wCurrCode,
		(SELECT TOP 1 mcp.wFxRate FROM dbo.mCurrencyPeriod mcp
		WHERE mc.wCurrCode = mcp.wCurrCode 
		AND mcp.wDate <= @pCutOffDate 
		AND mcp.wToCurrCode = 'HKD'
		AND mcp.wType = 'DATE'
		ORDER BY mcp.wDate DESC), 
		(SELECT TOP 1 mcp.wFxRate FROM dbo.mCurrencyPeriod mcp
		WHERE mc.wCurrCode = mcp.wCurrCode 
		AND mcp.wYearMth <= @sYearMth 
		AND mcp.wToCurrCode = 'HKD'
		AND mcp.wType = 'MONTH'
		ORDER BY mcp.wYearMth DESC), 
		isnull( (SELECT TOP 1 mcp.wFxRate FROM dbo.mCurrencyPeriod mcp
		WHERE mc.wCurrCode = mcp.wCurrCode 
		AND mcp.wType = 'DEFAULT'
		ORDER BY mcp.wYearMth DESC),1) 	
	FROM dbo.mCurrency mc;

	--SELECT * FROM #sCurrRate;
		SELECT @pTotalPageNum = Ceiling(COUNT(RowID)/CONVERT(FLOAT,@pPageSize)) FROM 
		(
			  SELECT RowID,wCurDateTime,wAgentCodeIn,wIsInternal,wType FROM dbo.eChipTran 
			UNION ALL
			  SELECT  RowID,wCurDateTime,wAgentCodeIn,wIsInternal,wType FROM arch.vwChipTran 
		) ec 
		WHERE ec.wAgentCodeIn = @pAgentCodeIn AND ec.wType = 'B' AND ec.wIsInternal = 'N' 
		    AND ec.wCurDateTime <= @pCutOffDate

	;WITH cteAllChipTran AS(
		SELECT ec.RowID,ec.wAgentCodeIn, ec.wCurDateTime,ec.wCashChip, ec.wStoreType,ec.wCurrCode,ec.wIsInternal,ec.wType,wGuid,wTranType FROM dbo.eChipTran AS ec
		UNION ALL
		SELECT  vc.RowID,vc.wAgentCodeIn, vc.wCurDateTime,vc.wCashChip, vc.wStoreType,vc.wCurrCode,vc.wIsInternal,vc.wType,wGuid,wTranType  FROM arch.vwChipTran AS vc 
	),cteChipTranFilter AS(
		SELECT  wRowNum = (RANK() OVER( ORDER BY ec.wCurDateTime DESC,ec.RowID DESC)),
				wChipTranRid = ec.RowID,
				ec.wCurDateTime,
				ec.wCashChip,
				ec.wStoreType,
				ec.wCurrCode,
			    ec.wGuid,
				ec.wTranType
			FROM cteAllChipTran AS ec
			WHERE ec.wAgentCodeIn = @pAgentCodeIn AND ec.wType = 'B' AND ec.wIsInternal = 'N'
			      AND ec.wCurDateTime <= @pCutOffDate
			--ORDER BY ec.wCurDateTime
	)
	INSERT INTO #sResult
	        ( wRecordType ,
	          wRowNum ,
	          wChipTranRid ,
	          wCurDateTime ,
	          wType ,
	          wAmount ,
	          wCurrCode ,
	          wRelateAccount,
			  wGuid
	        )
		SELECT 'RECORD' AS wRecordType,cc.wRowNum,cc.wChipTranRid,cc.wCurDateTime,cc.wStoreType,(CASE WHEN cc.wTranType = 'CS' THEN 1 WHEN cc.wTranType = 'CR' THEN (-1) ELSE 0 END) *cc.wCashChip, --2018-01-25 GetAgentSavingHistory 轉出戶口的record, amount 改用負數去return
						cc.wCurrCode,
				wRelateAccount = (CASE WHEN (SELECT  COUNT(a.RowID)  FROM cteAllChipTran AS sc INNER JOIN
												dbo.mAgent AS a ON sc.wAgentCodeIn = a.wAgentCodeIn AND a.wType = 'AGENT' WHERE sc.wGuid = cc.wGuid AND sc.wAgentCodeIn <> @pAgentCodeIn) 
											> 100  --2018-03-01 回贈只GET 本戶,  因為回贈是批量增加的,不能根據wGuid來找Relate, 而回贈沒有明顯的標識,  所以根據RelateAccount 數來Check,  如果超過一定的Agent數,就當回贈
										THEN (SELECT a.wAgentCode_Display FROM dbo.mAgent AS a WHERE a.wAgentCodeIn = @pAgentCodeIn) ELSE
										(SELECT  STUFF((SELECT  ',' + ISNULL(a.wAgentCode_Display, '')  FROM cteAllChipTran AS sc INNER JOIN
											dbo.mAgent AS a ON sc.wAgentCodeIn = a.wAgentCodeIn AND a.wType = 'AGENT' WHERE sc.wGuid = cc.wGuid AND sc.wAgentCodeIn <> @pAgentCodeIn
											group by a.wAgentCode_Display
											FOR XML PATH('')), 1, 1, '')) END),
			  cc.wGuid			
			FROM cteChipTranFilter AS cc
			ORDER BY cc.wCurDateTime DESC 
			--OFFSET (@pPageIndex -1) * @pPageSize ROWS FETCH NEXT @pPageSize ROWS ONLY --2018-08-15因為要取所有的Value 來算Balance
			OFFSET 0 ROWS FETCH NEXT @pPageSize * @pPageIndex ROWS ONLY
		
	IF @pPageIndex > 1
	BEGIN
		INSERT INTO #sPrePageResult ( wRecordType,
									  wRowNum,
									  wChipTranRid,
									  wCurDateTime,
									  wType,
									  wAmount,
									  wCurrCode,
									  wRelateAccount,
									  wGuid )
		SELECT  wRecordType,
               wRowNum,
               wChipTranRid,
               wCurDateTime,
               wType,
               wAmount,
               wCurrCode,
               wRelateAccount,
               wGuid FROM #sResult WHERE wRecordType = 'RECORD' AND	 wRowNum <= @pPageSize * (@pPageIndex - 1);

		DELETE #sResult WHERE wRecordType = 'RECORD' AND wRowNum <= @pPageSize * (@pPageIndex - 1);

		--第一條Record
		WITH cteAllAgentBal AS(
				SELECT SUM(ISNULL(ab.wChip_Store,0) + ISNULL(ab.wChip_Win,0)) AS wAmount,wCurrCode  
					FROM  dbo.mAgentBal AS ab	
					WHERE ab.wAgentCodeIn = @pAgentCodeIn
					GROUP BY ab.wCurrCode
			)
			INSERT INTO #sPrePageResult
					( wRecordType ,
					  wRowNum ,
					  wChipTranRid ,
					  wCurDateTime ,
					  wType ,
					  wAmount ,
					  wCurrCode ,
					  wRelateAccount
					)
			SELECT 'BALANCE' AS wRecordType,
					1,
					NULL,
					NULL,
					NULL,
					SUM(ISNULL(ab.wAmount,0)),
					ab.wCurrCode,
					NULL
				FROM cteAllAgentBal ab
				GROUP BY ab.wCurrCode;

		-- 最后一條Record
			WITH cteLastAgentBal AS(
				SELECT wAmount = SUM(ISNULL(ab.wAmount,0)), -- 2018-01-25 GetAgentSavingHistory 轉出戶口的record, amount 改用負數去return   (CASE WHEN @sLastTranType = 'CS' THEN 1 WHEN @sLastTranType = 'CR' THEN (-1) ELSE 0 END) * ISNULL(rc.wAmount,0)) ,
				ab.wCurrCode  
					FROM  #sPrePageResult AS ab 
					WHERE ab.wRecordType = 'RECORD' 
					GROUP BY ab.wCurrCode
			),
			 cteAllAgentBal AS(
				SELECT wAmount =(ISNULL(ab.wAmount,0) -ISNULL(rc.wAmount,0)), -- 2018-01-25 GetAgentSavingHistory 轉出戶口的record, amount 改用負數去return   (CASE WHEN @sLastTranType = 'CS' THEN 1 WHEN @sLastTranType = 'CR' THEN (-1) ELSE 0 END) * ISNULL(rc.wAmount,0)) ,
				ab.wCurrCode  
					FROM  #sPrePageResult AS ab LEFT JOIN
					 cteLastAgentBal AS rc ON ab.wCurrCode = rc.wCurrCode
					WHERE ab.wRecordType = 'BALANCE' AND ab.wRowNum = 1
			)
			INSERT INTO #sPrePageResult
					( wRecordType ,
					  wRowNum ,
					  wChipTranRid ,
					  wCurDateTime ,
					  wType ,
					  wAmount ,
					  wCurrCode ,
					  wRelateAccount
					)
			SELECT 'BALANCE' AS wRecordType,
					@pPageSize * (@pPageIndex - 1) + 1,
					NULL,
					NULL,
					NULL,
					ab.wAmount,
					ab.wCurrCode,
					NULL
				FROM cteAllAgentBal ab;

	END	
	
	;WITH cteAllChipTran AS(
		SELECT ec.RowID,ec.wAgentCodeIn, ec.wCurDateTime,ec.wCashChip, ec.wStoreType,ec.wCurrCode,ec.wIsInternal,ec.wType,wGuid,ec.wStatus,ec.wRefNo,ec.wTranType,ec.wIOURefNo FROM dbo.eChipTran AS ec
		UNION ALL
		SELECT  vc.RowID,vc.wAgentCodeIn, vc.wCurDateTime,vc.wCashChip, vc.wStoreType,vc.wCurrCode,vc.wIsInternal,vc.wType,wGuid,vc.wStatus,vc.wRefNo,vc.wTranType,vc.wIOURefNo  FROM arch.vwChipTran AS vc 		

	)
	INSERT INTO #sAllGuidChipTran
	        ( RowID ,
	          wTranType ,
	          wAgentCodeIn ,
	          wRefNo ,
	          wStoreType ,
	          wType ,
	          wStatus ,
	          wIsInternal ,
	          wIOURefNo,
			  wGuid
	        )
	SELECT ac.RowID,ac.wTranType,ac.wAgentCodeIn,ac.wRefNo,ac.wStoreType,ac.wType,ac.wStatus,ac.wIsInternal,ac.wIOURefNo,ac.wGuid FROM cteAllChipTran AS ac inner JOIN
				 #sResult AS r ON ac.wGuid = r.wGuid;
		
	SELECT @sRecordCount = COUNT(1) FROM  #sResult WHERE wRecordType = 'RECORD';

	SET @sLoopRowNum = 1 + @pPageSize * (@pPageIndex-1);

	PRINT(@pPageSize * (@pPageIndex-1) + @sRecordCount)
	WHILE(@sLoopRowNum <= @pPageSize * (@pPageIndex-1) + @sRecordCount )
	BEGIN
		SELECT @sLoopChipTranRid = wChipTranRid,@sLoopGuid = wGuid
				FROM #sResult WHERE wRecordType = 'RECORD' AND wRowNum = @sLoopRowNum;


		/*轉帳 < 這個TYPE
			在echiptran 有一個field
			wIsTransfer
			= 'Y' 就是了
			---
			回M, 需要用GUID JOIN EIOUTRAN, 看看有沒有還款記錄
		*/

		--@sLoopType  NVARCHAR(50),--轉帳, 提款,存款,回M
		DECLARE @sGroupTranTypeCnt INT, 
				@sGroupAgentCodeInCnt INT,
				@sGroupIOUTranCnt INT,
				@sTranType VARCHAR(2), --CS=存款/CR=提款,
				@sLastTranType VARCHAR(2) --前一條  CS=存款/CR=提款;

		SET @sGroupTranTypeCnt = 0;
		SET @sGroupAgentCodeInCnt = 0;
		SET @sGroupIOUTranCnt = 0;


		WITH cteGroup AS (SELECT  wTranType
			FROM #sAllGuidChipTran 
			WHERE wGuid  = @sLoopGuid AND wIsInternal = 'N' GROUP BY wTranType)
		SELECT @sGroupTranTypeCnt = COUNT(1) FROM cteGroup;

		WITH cteGroup AS (SELECT  wAgentCodeIn
			FROM #sAllGuidChipTran 
			WHERE wGuid  = @sLoopGuid AND wIsInternal = 'N' GROUP BY wAgentCodeIn)
		SELECT @sGroupAgentCodeInCnt = COUNT(1) FROM cteGroup;

		SELECT @sTranType = wTranType FROM #sAllGuidChipTran WHERE RowID = @sLoopChipTranRid;

		IF (SELECT COUNT(*) FROM #sAllGuidChipTran WHERE wGuid = @sLoopGuid AND wIsInternal = 'N' AND ISNULL(wIOURefNo,'') <> '') > 0
		BEGIN
		   ;WITH cteAllIOUTran AS(
				SELECT iou.RowID,iou.wRefNo,iou.wStatus
					FROM dbo.eIOUTran AS iou
				UNION ALL
				SELECT viou.RowID,viou.wRefNo,viou.wStatus
					FROM arch.vwIOUTran AS viou
		   )	   
			SELECT @sGroupIOUTranCnt = COUNT(1)
				FROM cteAllIOUTran AS iou INNER JOIN 
					 #sAllGuidChipTran AS c ON iou.wRefNo = c.wIOURefNo  
				WHERE c.wGuid = @sLoopGuid AND c.wIsInternal = 'N' AND ISNULL(c.wIOURefNo,'') <> '';
		END 

		SET @sLoopType =  CASE WHEN(@sGroupTranTypeCnt > 1 AND @sGroupAgentCodeInCnt > 1) THEN N'轉賬' 
							 WHEN @sGroupIOUTranCnt > 0 THEN N'回M' 
							 WHEN @sTranType = 'CS' THEN N'存款' 
							 WHEN @sTranType = 'CR' THEN N'提款' 
							ELSE '' END;

		IF @sLoopType <> ''
		BEGIN
			UPDATE #sResult SET wType = @sLoopType WHERE wChipTranRid = @sLoopChipTranRid AND wRecordType = 'RECORD';
		END

		IF (@sLoopRowNum = @pPageSize * (@pPageIndex-1) + 1 )
		BEGIN
			IF  (@sLoopRowNum = 1)
			BEGIN
				WITH cteAllAgentBal AS(
					SELECT SUM(ISNULL(ab.wChip_Store,0) + ISNULL(ab.wChip_Win,0)) AS wAmount,wCurrCode  
						FROM  dbo.mAgentBal AS ab	
						WHERE ab.wAgentCodeIn = @pAgentCodeIn
						GROUP BY ab.wCurrCode
				)
				INSERT INTO #sResult
						( wRecordType ,
						  wRowNum ,
						  wChipTranRid ,
						  wCurDateTime ,
						  wType ,
						  wAmount ,
						  wCurrCode ,
						  wRelateAccount
						)
				SELECT 'BALANCE' AS wRecordType,
						@sLoopRowNum,
						@sLoopChipTranRid,
						NULL,
						NULL,
						SUM(ISNULL(ab.wAmount,0)),
						ab.wCurrCode,
						NULL
					FROM cteAllAgentBal ab
					GROUP BY ab.wCurrCode;
			  END 
			ELSE
            BEGIN
				INSERT INTO #sResult
						( wRecordType ,
						  wRowNum ,
						  wChipTranRid ,
						  wCurDateTime ,
						  wType ,
						  wAmount ,
						  wCurrCode ,
						  wRelateAccount
						)
					SELECT  wRecordType,
                           wRowNum,
                           @sLoopChipTranRid,
                           NULL,
                           NULL,
                           wAmount,
                           wCurrCode,
                           NULL  FROM #sPrePageResult WHERE wRecordType = 'BALANCE' AND  wRowNum = @sLoopRowNum;

			END
		END
		ELSE
		BEGIN
			SELECT @sLastBalance = wAmount, @sLastCurrCode = wCurrCode
			FROM #sResult WHERE wRecordType = 'RECORD' AND wRowNum = @sLastRowNum;

			SELECT @sLastTranType = wTranType FROM #sAllGuidChipTran WHERE RowID = @sLastChipTranRid;

			WITH cteAllAgentBal AS(
				SELECT wAmount =(ISNULL(ab.wAmount,0) -ISNULL(rc.wAmount,0)), -- 2018-01-25 GetAgentSavingHistory 轉出戶口的record, amount 改用負數去return   (CASE WHEN @sLastTranType = 'CS' THEN 1 WHEN @sLastTranType = 'CR' THEN (-1) ELSE 0 END) * ISNULL(rc.wAmount,0)) ,
				ab.wCurrCode  
					FROM  #sResult AS ab LEFT JOIN
					 #sResult AS rc ON rc.wRecordType = 'RECORD' AND rc.wRowNum = @sLastRowNum AND ab.wCurrCode = rc.wCurrCode
					WHERE ab.wRecordType = 'BALANCE' AND ab.wRowNum = @sLastRowNum
			)
			INSERT INTO #sResult
					( wRecordType ,
					  wRowNum ,
					  wChipTranRid ,
					  wCurDateTime ,
					  wType ,
					  wAmount ,
					  wCurrCode ,
					  wRelateAccount
					)
			SELECT 'BALANCE' AS wRecordType,
					@sLoopRowNum,
					@sLoopChipTranRid,
					NULL,
					NULL,
					ab.wAmount,
					ab.wCurrCode,
					NULL
				FROM cteAllAgentBal ab;

		END

		SET @sLastChipTranRid = @sLoopChipTranRid;
		SET @sLastRowNum = @sLoopRowNum;
		SET @sLoopRowNum = @sLoopRowNum + 1;
	END

	--wStoreCashChipHKD &  wFreezeAmtHKD
		;WITH cteAllAgentBal AS(
				SELECT wAmount = SUM(ISNULL(ab.wStoreCashChip,0) * ISNULL(isnull(cp.wFxRate,cp.wFxRateDefault), 1))
					FROM  dbo.mAgentBal AS ab WITH (NOLOCK)		LEFT JOIN 
        				#sCurrRate AS cp ON ab.wCurrCode = cp.wCurrCode
					WHERE ab.wAgentCodeIn = @pAgentCodeIn
			)
			INSERT INTO #sResult
					( wRecordType ,
					  wRowNum ,
					  wChipTranRid ,
					  wCurDateTime ,
					  wType ,
					  wAmount ,
					  wCurrCode ,
					  wRelateAccount
					)
			SELECT 'wStoreCashChipHKD' AS wRecordType,
					-1,
					-1,
					NULL,
					NULL,
					ISNULL(ab.wAmount,0),
					'HKD',
					NULL
				FROM cteAllAgentBal ab;



			;WITH cteAllAgentBal AS(
				SELECT wAmount = SUM(ISNULL(ab.wHoldChipAmt,0) * ISNULL(isnull(cp.wFxRate,cp.wFxRateDefault), 1))
					FROM  dbo.mAgentBal AS ab WITH (NOLOCK)		LEFT JOIN 
        				#sCurrRate AS cp ON ab.wCurrCode = cp.wCurrCode
					WHERE ab.wAgentCodeIn = @pAgentCodeIn
			)
			INSERT INTO #sResult
					( wRecordType ,
					  wRowNum ,
					  wChipTranRid ,
					  wCurDateTime ,
					  wType ,
					  wAmount ,
					  wCurrCode ,
					  wRelateAccount
					)
			SELECT 'wFreezeAmtHKD' AS wRecordType,
					-2,
					-2,
					NULL,
					NULL,
					ISNULL(ab.wAmount,0),
					'HKD',
					NULL
				FROM cteAllAgentBal ab;
	
	SELECT *  FROM #sResult WHERE wAmount <> 0 ORDER BY wIndex;

	IF OBJECT_ID('tempdb..#sResult') IS NOT NULL
		DROP TABLE #sResult
	IF OBJECT_ID('tempdb..#sAllGuidChipTran') IS NOT NULL
		DROP TABLE #sAllGuidChipTran;
	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
	IF OBJECT_ID('tempdb..#sPrePageResult') IS NOT NULL
		DROP TABLE #sPrePageResult

END
GO
