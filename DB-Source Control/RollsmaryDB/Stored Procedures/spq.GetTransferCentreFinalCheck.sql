SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTransferCentreFinalCheck]
(
	@pXMLTranTable				XML,
	@pXML_Log					NVARCHAR(MAX),
	@pAgentBal_Log				NVARCHAR(MAX),
	@pTransferModelDtl_Log		NVARCHAR(MAX),
	@pMainCompNo				INT,
    @pErrCode					INT = 0 OUTPUT,
    @pErrMsg					NVARCHAR(200) OUTPUT
	
)
AS
BEGIN
	SET NOCOUNT ON;


	DECLARE 
	@sDocHandle				INT
	,@sFinalLogErrMsg		NVARCHAR(MAX)
	,@DiffCount				INT;

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXMLTranTable

	SELECT * INTO
		#sTranTable
	FROM OPENXML (@sDocHandle, 'TranTable/Record', 1)
	WITH (
		id_num					INT 
		,Update_Seq				INT 

		,TranID					INT
		,DtlID					INT
		,wTranSeq				INT
		,wTranSubSeq			INT
		,wTransferTranType		VARCHAR(6)
		,wTransferType			VARCHAR(20)
		,wRelateTranType		VARCHAR(20)
		,wType					VARCHAR(10)
		,wRefNo					VARCHAR(20)
		,RowID					BIGINT
		,wTranAgentCodeIn		VARCHAR(14)--Action Account
		,wIntAgentCodeIn		VARCHAR(14)--Relat Internal Account
		,wRelateAgentCodeIn		VARCHAR(14)--To / From Account
		,wCompNo				INT
		,wCageCodeIn			VARCHAR(14)
		,wCounter				VARCHAR(2)
		,wLocationGrp			VARCHAR(15)          
		,wCurrCode				VARCHAR(3)
		,wCurDateTime			DATETIME2(7)
		,wRemark				NVARCHAR(1500)
		,wSysRemark				NVARCHAR(1500)
		,wIsInternalTran		CHAR(1)
		,wAmount				NUMERIC(18,4)
		,wPenalty				NUMERIC(18,4)
		,wPairNum				INT
		,wAction				CHAR(1)
		,wFxRate				NUMERIC(12,6)
		,wFxRateToHKD			NUMERIC(12,6)			
		,wPeriodCodeIn			VARCHAR(14) 
		,wShiftDate				DATE
		,wShift					CHAR(1)
		,wChipStoreType			VARCHAR(10)
		,wCustomerRid			BIGINT
		,wCustomerCName			NVARCHAR(100)
		,wPrtPage				INT
	);

	EXEC sp_xml_removedocument @sDocHandle 
		
	IF ((SELECT COUNT(1) FROM #sTranTable WHERE wTransferTranType NOT IN ('VOID','UPDATE') AND wAction = 'Y') > 0 AND
		(SELECT COUNT(1) FROM #sTranTable WHERE wTransferType = 'CAPITAL' AND wType='H') = 0 )
	BEGIN

	    print(cast(@pXMLTranTable as nvarchar(max)));

		--Update Cash Amount to Round
		UPDATE #sTranTable SET wAmount = ROUND(wAmount,0) WHERE wTransferType = 'CASH'
    
		--Checking 1  
		--交易數唔平
		IF ((SELECT COUNT(1) FROM #sTranTable WHERE wTransferType = 'CASH') = 0 AND
			(SELECT SUM((wAmount + wPenalty) * CASE WHEN wTransferTranType = 'FROM' THEN -1 ELSE 1 END) FROM #sTranTable WHERE wTransferTranType NOT IN ('VOID','UPDATE') AND wAction = 'Y') <> 0      
		)
		BEGIN
			
			SET @sFinalLogErrMsg = CONCAT(@pXML_Log,CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
			,@pAgentBal_Log,CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
			,@pTransferModelDtl_Log,CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
			,cast(@pXMLTranTable as nvarchar(max)),CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
			);		
       			
			-- Write Log
  			EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'GetTransferCentre_FC1', @sFinalLogErrMsg, @pErrCode OUTPUT, @pErrMsg OUTPUT
  
			SET @pErrCode = 10008001
			SET @pErrMsg = N'Update Error FC1';              
		
			RETURN 0;		              
		END
		----------------------------------------------------------------------------------------------------------------------------------------

		--Checking 2
		--提/存單 > 籌碼 因為記錄不包括CASH 所以數據會唔平數 要排除
		--提存單回M 因為回M 數, 所以要計算櫃數 BAL
		IF ((SELECT COUNT(1) FROM #sTranTable WHERE wTransferType = 'CHIP' AND wType = 'I') > 0
		AND (SELECT COUNT(1) FROM #sTranTable WHERE wTransferType IN ('IOU','SPIOU')) = 0)
		BEGIN
			--PRINT 'Check 2'      
			RETURN 0;      
		END      
		----------------------------------------------------------------------------------------------------------------------------------------
        
		--Checking 3
		--開新M 單 / 現金回M 因為記錄不包括CASH/Chip 所以數據會唔平數 要排除
		IF ((SELECT COUNT(1) FROM #sTranTable WHERE wTransferType IN ('IOU','SPIOU')) > 0 
		AND (SELECT COUNT(1) FROM #sTranTable WHERE wTransferType = 'CHIP' AND wType = 'B') = 0)
		BEGIN
			--PRINT 'Check 3'      
			RETURN 0;      
		END 

		----------------------------------------------------------------------------------------------------------------------------------------

		--Checking 4
		--內部轉帳 因為冇CASH 所以要排除
		IF ((SELECT COUNT(1) FROM #sTranTable tt INNER JOIN mAgent ag ON tt.wTranAgentCodeIn = ag.wAgentCodeIn AND ag.wType = 'STOREC') = 2)
		BEGIN
			--PRINT 'Check 4'      
			RETURN 0;      
		END 

		----------------------------------------------------------------------------------------------------------------------------------------
		--Checking Bal
		--櫃數唔平
		;WITH cte_CheckBal AS (
			SELECT 
			wCompNo
			,wCageCodeIn
			,wCounter
			,wCurrCode
			,SUM((wAmount + wPenalty) * CASE WHEN wTransferTranType = 'FROM' THEN -1 ELSE 1 END) AS wAmount 
			FROM #sTranTable
			WHERE wAction = 'Y' OR wTransferType = 'CASH'
			GROUP BY wCompNo,wCageCodeIn,wCounter,wCurrCode,wCurrCode
 		)

		SELECT @DiffCount = COUNT(1) FROM cte_CheckBal WHERE wAmount <> 0
		
		IF (@DiffCount > 0) BEGIN
			
			SET @sFinalLogErrMsg = CONCAT(@pXML_Log,CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
			,@pAgentBal_Log,CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
			,@pTransferModelDtl_Log,CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
			,cast(@pXMLTranTable as nvarchar(max)),CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
			);		
       			
			-- Write Log
  			EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'GetTransferCentre_FC2', @sFinalLogErrMsg, @pErrCode OUTPUT, @pErrMsg OUTPUT
  
			SET @pErrCode = 10008002
			SET @pErrMsg = N'Update Error FC2';              
		
			RETURN 0;
		END      
        --------------------------------------------------------------------------------------------------------------------------------------------
		--Checking Cage and Comp

		IF (SELECT COUNT(*) FROM #sTranTable tt
		LEFT JOIN dbo.mCage mc
		ON tt.wCompNo = mc.wCompNo
		AND tt.wCageCodeIn = mc.wCageCodeIn
		WHERE ISNULL(mc.wStatus,'T') = 'T') > 0
		BEGIN

			SET @sFinalLogErrMsg = CONCAT(@pXML_Log,CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
			,@pAgentBal_Log,CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
			,@pTransferModelDtl_Log,CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
			,cast(@pXMLTranTable as nvarchar(max)),CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
			);		
       			
			-- Write Log
  			EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'GetTransferCentre_FC3', @sFinalLogErrMsg, @pErrCode OUTPUT, @pErrMsg OUTPUT
  
			SET @pErrCode = 10008003
			SET @pErrMsg = N'Update Error FC3';              
		
			RETURN 0;

		END 
		--------------------------------------------------------------------------------------------------------------------------------------------
		--Checking IOU and Chip Out
		IF ( (SELECT COUNT(*) FROM #sTranTable tt WHERE tt.wTransferType IN ('IOU') AND tt.wTransferTranType = 'TO') > 0 
		AND (SELECT COUNT(*) FROM #sTranTable tt WHERE tt.wTransferType IN ('CHIP') AND tt.wType = 'B' AND tt.wTransferTranType = 'FROM') > 0 )
		BEGIN
		

			--;WITH cteIOU AS (
			--	SELECT tt.wCompNo, tt.wCageCodeIn, tt.wCounter, SUM(wAmount) AS wIOUAmount  FROM #sTranTable tt
			--	WHERE tt.wTransferType IN ('IOU','SPIOU')
			--	AND tt.wTransferTranType = 'TO'
			--	GROUP BY tt.wCompNo, tt.wCageCodeIn, tt.wCounter
			--)
			--	SELECT iou.wCompNo, iou.wCageCodeIn, iou.wCounter, iou.wIOUAmount, SUM(tt.wAmount * CASE WHEN tt.wTransferTranType = 'FROM' THEN 1 ELSE -1 END) AS wAmount FROM #sTranTable tt
			--	INNER JOIN cteIOU iou
			--	ON tt.wCompNo = iou.wCompNo
			--	AND tt.wCageCodeIn = iou.wCageCodeIn
			--	AND tt.wCounter = iou.wCounter
			--	WHERE (tt.wTransferType = 'CHIP' OR tt.wTransferType = 'CAPITAL' AND tt.wType = 'F')
			--	AND tt.wAction = 'Y' 
			--	GROUP BY iou.wCompNo, iou.wCageCodeIn, iou.wCounter, iou.wIOUAmount
			


			DECLARE @sIOUDiffCount INT = 0

			;WITH cteIOU AS (
				SELECT tt.wCompNo, tt.wCageCodeIn, tt.wCounter, SUM(tt.wAmount + tt.wPenalty) AS wIOUAmount  FROM #sTranTable tt
				WHERE tt.wTransferType IN ('IOU')
				AND tt.wTransferTranType = 'TO'
				GROUP BY tt.wCompNo, tt.wCageCodeIn, tt.wCounter
			), cteIOUWithChip AS (
				SELECT iou.wCompNo, iou.wCageCodeIn, iou.wCounter, iou.wIOUAmount, 
				SUM((tt.wAmount + tt.wPenalty) * CASE WHEN tt.wTransferTranType = 'FROM' THEN 1 ELSE -1 END) AS wAmount FROM #sTranTable tt
				INNER JOIN cteIOU iou
				ON tt.wCompNo = iou.wCompNo
				AND tt.wCageCodeIn = iou.wCageCodeIn
				AND tt.wCounter = iou.wCounter
				WHERE (tt.wTransferType = 'CHIP' OR (tt.wTransferType = 'CAPITAL' AND tt.wType = 'F'))
				AND tt.wAction = 'Y' 
				GROUP BY iou.wCompNo, iou.wCageCodeIn, iou.wCounter, iou.wIOUAmount
			)

			SELECT @sIOUDiffCount = COUNT(*) FROM cteIOUWithChip WHERE wIOUAmount <> wAmount

			IF (@sIOUDiffCount > 0)
			BEGIN

				SET @sFinalLogErrMsg = CONCAT(@pXML_Log,CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
				--,@pAgentBal_Log,CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
				--,@pTransferModelDtl_Log,CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
				,cast(@pXMLTranTable as nvarchar(max)),CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
				);	

			    -- Write Log
  				EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'GetTransferCentre_FC4', @sFinalLogErrMsg, @pErrCode OUTPUT, @pErrMsg OUTPUT
  
				SET @pErrCode = 10008004
				SET @pErrMsg = N'Update Error FC4';              
		
				RETURN 0;
			END
			
			--如果一條數都冇都係錯------------------------------------

			;WITH cteIOU AS (
				SELECT tt.wCompNo, tt.wCageCodeIn, tt.wCounter, SUM(tt.wAmount + tt.wPenalty) AS wIOUAmount  FROM #sTranTable tt
				WHERE tt.wTransferType IN ('IOU')
				AND tt.wTransferTranType = 'TO'
				GROUP BY tt.wCompNo, tt.wCageCodeIn, tt.wCounter
			), cteIOUWithChip AS (
				SELECT iou.wCompNo, iou.wCageCodeIn, iou.wCounter, iou.wIOUAmount, 
				SUM((tt.wAmount + tt.wPenalty) * CASE WHEN tt.wTransferTranType = 'FROM' THEN 1 ELSE -1 END) AS wAmount FROM #sTranTable tt
				INNER JOIN cteIOU iou
				ON tt.wCompNo = iou.wCompNo
				AND tt.wCageCodeIn = iou.wCageCodeIn
				AND tt.wCounter = iou.wCounter
				WHERE (tt.wTransferType = 'CHIP' OR (tt.wTransferType = 'CAPITAL' AND tt.wType = 'F'))
				AND tt.wAction = 'Y' 
				GROUP BY iou.wCompNo, iou.wCageCodeIn, iou.wCounter, iou.wIOUAmount
			)

			SELECT @sIOUDiffCount = COUNT(*) FROM cteIOUWithChip 

			IF (@sIOUDiffCount = 0)
			BEGIN

				
				SET @sFinalLogErrMsg = CONCAT(@pXML_Log,CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
				--,@pAgentBal_Log,CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
				--,@pTransferModelDtl_Log,CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
				,cast(@pXMLTranTable as nvarchar(max)),CHAR(10),CHAR(11),CHAR(10),CHAR(11),'---------------------',CHAR(10),CHAR(11),CHAR(10),CHAR(11)
				);	

			    -- Write Log
  				EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'GetTransferCentre_FC4', @sFinalLogErrMsg, @pErrCode OUTPUT, @pErrMsg OUTPUT
  
				SET @pErrCode = 10008004
				SET @pErrMsg = N'Update Error FC4';              
		
				RETURN 0;
			END

		END
		--------------------------------------------------------------------------------------------------------------------------------------------
	END	

	IF object_id('tempdb..#sTranTable') IS NOT NULL
		DROP TABLE #sTranTable

END






GO
