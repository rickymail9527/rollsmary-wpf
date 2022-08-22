SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessRollTranDtlIOURatio] (
	/*
		備註：OP#21412,月結特批Marker佣金顯示，更新 RollTranDtlIOURatio記錄
		exec [spa].[SetProcessRollTranDtlIOURatio] NULL,CONVERT(XML,N'<DataSet><Record wRollTranDtlRID="29000000010101"/></DataSet>'),99,0,''
	*/
	@pTranNoXML				XML,	 --如果需要Recal整張轉碼卡，就傳eRollTran的wTranNo List，就全部要重新計算，這個時候不需要傳pRollTranDtlRID
	@pRollTranDtlRIDXML		XML,  --如果只需要call新增的eRollTranDtl,就傳pRollTranDtlRID 就不需要傳pTranNoXML	
	@pMainCompNo			INT,
	@pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT		
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
		@sThisTableName				VARCHAR(50) = 'eRollTranDtlIOURatio',
		@sBeginTranCount			INT = 0,
		@sDocHandleTranNo			INT,
		@sDocHandleRollTranDtlRID	INT,
		@sRecCount					INT = 0,
	    @sRuningIndex				INT = 1,
		@sRowID						BIGINT = 0,
		@sXML						XML,
		@sErrCode					INT,
		@sErrMsg					NVARCHAR(200)

	EXEC sp_xml_preparedocument @sDocHandleTranNo OUTPUT, @pTranNoXML;
	EXEC sp_xml_preparedocument @sDocHandleRollTranDtlRID OUTPUT, @pRollTranDtlRIDXML;

	SELECT
	   *
    INTO #sDataSet_SetProcessRollTranDtlIOURatio_TranNo
    FROM
	   OPENXML(@sDocHandleTranNo, 'DataSet/Record', 1)
	   WITH ( 
			  wTranNo	VARCHAR(14)
		   );

	SELECT
	   *
    INTO #sDataSet_SetProcessRollTranDtlIOURatio_RollTranDtlRID
    FROM
	   OPENXML(@sDocHandleRollTranDtlRID, 'DataSet/Record', 1)
	   WITH ( 
			  wRollTranDtlRID   BIGINT
		   );

	BEGIN TRY
		CREATE TABLE #sRollTran(
			wTranNo VARCHAR(14)
		)

		CREATE TABLE #sRollTranDtlIOURatio(
			wRowNum			INT,
			RowID			BIGINT,
			wReferRID		BIGINT,
			wRollTypeCode	VARCHAR(5),
			wIOURefNo		VARCHAR(15),
			wRatio			NUMERIC(12,6),
			wAmount			NUMERIC(18,4),
			wArchive		VARCHAR(1)
		)

		IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessRollTranDtlIOURatio_TranNo)
		BEGIN
			INSERT INTO #sRollTran (wTranNo)
			SELECT ertdi.wTranNo
			FROM dbo.eRollTranDtlIOU ertdi WITH(NOLOCK)
			INNER JOIN #sDataSet_SetProcessRollTranDtlIOURatio_TranNo ds WITH(NOLOCK) ON ds.wTranNo = ertdi.wTranNo
			GROUP BY ertdi.wTranNo

			IF EXISTS(SELECT 1 FROM #sRollTran)
			BEGIN
				;WITH cteRollTranDtl AS(
					SELECT ertd.RowID,ertd.wTranNo,ertd.wIOURefNo,ertd.wSetType,ertd.wRollDateTime,ertd.wSeqNo
					FROM dbo.eRollTranDtl ertd WITH(NOLOCK)
					INNER JOIN #sRollTran ert WITH(NOLOCK) ON ert.wTranNo = ertd.wTranNo
				),cteRollTranDtlKey AS(
					SELECT crtd.wTranNo,ertdi.wIOURefNo,crtd.wSeqNo
					FROM cteRollTranDtl crtd
					INNER JOIN dbo.eRollTranDtlIOU ertdi WITH(NOLOCK) ON ertdi.wTranNo = crtd.wTranNo AND ertdi.wReferRID = crtd.RowID
				),cteRollTranDtlIOURefNo AS(
					--Get 每條記錄之前的每張IOU單,因為有可能有多次加彩，所以group by
					SELECT crtd.wTranNo,crtd.RowID,crtd.wRollDateTime,crtd.wSeqNo,crtdk.wIOURefNo
					FROM cteRollTranDtlKey crtdk
					INNER JOIN cteRollTranDtl crtd ON crtd.wTranNo = crtdk.wTranNo AND crtd.wSeqNo >= crtdk.wSeqNo
					GROUP BY crtd.wTranNo,crtd.RowID,crtd.wRollDateTime,crtd.wSeqNo,crtdk.wIOURefNo
				),cteRollTranDtlIOUAmount AS(
					--Get 每條記錄之前的每張IOU單對應的wAmount
					SELECT crtdirn.wTranNo,crtdirn.RowID,crtdirn.wRollDateTime,crtdirn.wSeqNo,crtdirn.wIOURefNo,SUM(ISNULL(eit.wAmount,0)) AS wAmount
					FROM cteRollTranDtlIOURefNo crtdirn
					INNER JOIN dbo.eIOUTran eit WITH(NOLOCK) ON eit.wRefNo = crtdirn.wIOURefNo AND RIGHT(eit.wTranType,1) = 'O'
					GROUP BY crtdirn.wTranNo,crtdirn.RowID,crtdirn.wRollDateTime,crtdirn.wSeqNo,crtdirn.wIOURefNo
				),cteRollTranDtlIOUTotalAmount AS(
					--Get 每條記錄之前的每張IOU單的wTotalAmount
					SELECT crtdia.wTranNo,crtdia.RowID,SUM(crtdia.wAmount) AS wTotalAmount
					FROM cteRollTranDtlIOUAmount crtdia
					GROUP BY crtdia.wTranNo,crtdia.RowID
				),cteRollTranDtlIOURatioTemp AS(
					SELECT ROW_NUMBER() OVER(ORDER BY crtdia.wRollDateTime,crtdia.wSeqNo) AS wIndex, crtdia.wTranNo,crtdia.RowID,crtdia.wRollDateTime,crtdia.wSeqNo,crtdia.wIOURefNo,crtdia.wAmount,ROUND(crtdia.wAmount/crtdita.wTotalAmount,4) AS wRatio
					FROM cteRollTranDtlIOUAmount crtdia
					INNER JOIN cteRollTranDtlIOUTotalAmount crtdita ON crtdita.wTranNo = crtdia.wTranNo AND crtdita.RowID = crtdia.RowID
				),cteRollTranDtlIOURatioTempMaxIndex AS( --時間最後的wIndex
					SELECT crtdirt.wTranNo, crtdirt.RowID, MAX(crtdirt.wIndex) AS wMaxIndex
					FROM cteRollTranDtlIOURatioTemp crtdirt
					GROUP BY crtdirt.wTranNo,crtdirt.RowID
				),cteRollTranDtlIOURatioTempRatioMaxIndex AS ( --時間最後的wRatio
					SELECT crtdirt.wTranNo, crtdirt.RowID, (1 - SUM(crtdirt.wRatio)) AS wRatioMaxIndex --獲取到時間最後的wRatio,因為如果直接除會有誤差
					FROM cteRollTranDtlIOURatioTemp crtdirt
					INNER JOIN cteRollTranDtlIOURatioTempMaxIndex crtdirtmi ON crtdirtmi.wTranNo = crtdirt.wTranNo AND crtdirtmi.RowID = crtdirt.RowID
					WHERE crtdirt.wIndex <> crtdirtmi.wMaxIndex
					GROUP BY crtdirt.wTranNo,crtdirt.RowID
				),cteRollTranDtlIOURatio AS(
					SELECT crtdirt.wIndex,crtdirt.wTranNo,crtdirt.RowID,crtdirt.wRollDateTime,crtdirt.wSeqNo,crtdirt.wIOURefNo,crtdirt.wAmount,IIF(crtdirt.wIndex = crtdirtmi.wMaxIndex,ISNULL(crtdirtrmi.wRatioMaxIndex,1),crtdirt.wRatio) AS wRatio
					FROM cteRollTranDtlIOURatioTemp crtdirt
					INNER JOIN cteRollTranDtlIOURatioTempMaxIndex crtdirtmi ON crtdirtmi.wTranNo = crtdirt.wTranNo AND crtdirtmi.RowID = crtdirt.RowID
					LEFT JOIN cteRollTranDtlIOURatioTempRatioMaxIndex crtdirtrmi ON crtdirtrmi.wTranNo = crtdirt.wTranNo AND crtdirtrmi.RowID = crtdirt.RowID
				)
				INSERT INTO #sRollTranDtlIOURatio(wRowNum,wReferRID,wRollTypeCode,wIOURefNo,wRatio,wAmount,wArchive)
				SELECT ROW_NUMBER() OVER(ORDER BY crtdir.wRollDateTime,crtdir.wSeqNo),crtdir.RowID,ertdr.wRollTypeCode, crtdir.wIOURefNo, crtdir.wRatio, ertdr.wRollRatio * crtdir.wRatio, 'N' AS wArchive
				FROM cteRollTranDtlIOURatio crtdir
				INNER JOIN dbo.eRollTranDtlRatio ertdr WITH(NOLOCK) ON ertdr.wReferRID = crtdir.RowID
				WHERE ertdr.wRollTypeCode <> 'C' AND ertdr.wRollRatio <> 0
			END
		END
		ELSE
		BEGIN
			--需要有IOU單的轉碼才需要計算
			;WITH cteRollTranDtl AS(
				SELECT ertd.wTranNo,ertd.wSeqNo
				FROM dbo.eRollTranDtl ertd WITH(NOLOCK)
				INNER JOIN #sDataSet_SetProcessRollTranDtlIOURatio_RollTranDtlRID ds ON ds.wRollTranDtlRID = ertd.RowID
			)
			INSERT INTO #sRollTran (wTranNo)
			SELECT ertd.wTranNo
			FROM dbo.eRollTranDtl ertd WITH(NOLOCK)
			INNER JOIN dbo.eRollTranDtlIOU ertdi WITH(NOLOCK) ON ertdi.wTranNo = ertd.wTranNo AND ertdi.wReferRID = ertd.RowID
			INNER JOIN cteRollTranDtl crtd WITH(NOLOCK) ON crtd.wTranNo = ertd.wTranNo AND crtd.wSeqNo >= ertd.wSeqNo
			GROUP BY ertd.wTranNo

			IF EXISTS(SELECT 1 FROM #sRollTran)
			BEGIN
				;WITH cteRollTranDtl AS(
					SELECT ertd.RowID,ertd.wTranNo,ertd.wIOURefNo,ertd.wSetType,ertd.wRollDateTime,ertd.wSeqNo
					FROM dbo.eRollTranDtl ertd WITH(NOLOCK)
					INNER JOIN #sRollTran ert WITH(NOLOCK) ON ert.wTranNo = ertd.wTranNo
				),cteRollTranDtlKey AS(
					SELECT crtd.wTranNo,ertdi.wIOURefNo,crtd.wSeqNo
					FROM cteRollTranDtl crtd
					INNER JOIN dbo.eRollTranDtlIOU ertdi WITH(NOLOCK) ON ertdi.wTranNo = crtd.wTranNo AND ertdi.wReferRID = crtd.RowID
				),cteRollTranDtlInsert AS(
					SELECT crtd.RowID,crtd.wTranNo,crtd.wIOURefNo,crtd.wSetType,crtd.wRollDateTime,crtd.wSeqNo
					FROM cteRollTranDtl crtd
					INNER JOIN #sDataSet_SetProcessRollTranDtlIOURatio_RollTranDtlRID ds ON ds.wRollTranDtlRID = crtd.RowID
				),cteRollTranDtlIOURefNo AS(
					--Get 每條記錄之前的每張IOU單,因為有可能有多次加彩，所以group by
					SELECT crtdi.wTranNo,crtdi.RowID,crtdi.wRollDateTime,crtdi.wSeqNo,crtdk.wIOURefNo
					FROM cteRollTranDtlKey crtdk
					INNER JOIN cteRollTranDtlInsert crtdi ON crtdi.wTranNo = crtdk.wTranNo AND crtdi.wSeqNo >= crtdk.wSeqNo
					GROUP BY crtdi.wTranNo,crtdi.RowID,crtdi.wRollDateTime,crtdi.wSeqNo,crtdk.wIOURefNo
				),cteRollTranDtlIOUAmount AS(
					--Get 每條記錄之前的每張IOU單對應的wAmount
					SELECT crtdirn.wTranNo,crtdirn.RowID,crtdirn.wRollDateTime,crtdirn.wSeqNo,crtdirn.wIOURefNo,SUM(ISNULL(eit.wAmount,0)) AS wAmount
					FROM cteRollTranDtlIOURefNo crtdirn
					INNER JOIN dbo.eIOUTran eit WITH(NOLOCK) ON eit.wRefNo = crtdirn.wIOURefNo AND RIGHT(eit.wTranType,1) = 'O'
					GROUP BY crtdirn.wTranNo,crtdirn.RowID,crtdirn.wRollDateTime,crtdirn.wSeqNo,crtdirn.wIOURefNo
				),cteRollTranDtlIOUTotalAmount AS(
					--Get 每條記錄之前的每張IOU單的wTotalAmount
					SELECT crtdia.wTranNo,crtdia.RowID,SUM(crtdia.wAmount) AS wTotalAmount
					FROM cteRollTranDtlIOUAmount crtdia
					GROUP BY crtdia.wTranNo,crtdia.RowID
				),cteRollTranDtlIOURatioTemp AS(
					SELECT ROW_NUMBER() OVER(ORDER BY crtdia.wRollDateTime,crtdia.wSeqNo) AS wIndex, crtdia.wTranNo,crtdia.RowID,crtdia.wRollDateTime,crtdia.wSeqNo,crtdia.wIOURefNo,crtdia.wAmount,ROUND(crtdia.wAmount/crtdita.wTotalAmount,4) AS wRatio
					FROM cteRollTranDtlIOUAmount crtdia
					INNER JOIN cteRollTranDtlIOUTotalAmount crtdita ON crtdita.wTranNo = crtdia.wTranNo AND crtdita.RowID = crtdia.RowID
				),cteRollTranDtlIOURatioTempMaxIndex AS( --時間最後的wIndex
					SELECT crtdirt.wTranNo, crtdirt.RowID, MAX(crtdirt.wIndex) AS wMaxIndex
					FROM cteRollTranDtlIOURatioTemp crtdirt
					GROUP BY crtdirt.wTranNo,crtdirt.RowID
				),cteRollTranDtlIOURatioTempRatioMaxIndex AS ( --時間最後的wRatio
					SELECT crtdirt.wTranNo, crtdirt.RowID, (1 - SUM(crtdirt.wRatio)) AS wRatioMaxIndex --獲取到時間最後的wRatio,因為如果直接除會有誤差
					FROM cteRollTranDtlIOURatioTemp crtdirt
					INNER JOIN cteRollTranDtlIOURatioTempMaxIndex crtdirtmi ON crtdirtmi.wTranNo = crtdirt.wTranNo AND crtdirtmi.RowID = crtdirt.RowID
					WHERE crtdirt.wIndex <> crtdirtmi.wMaxIndex
					GROUP BY crtdirt.wTranNo,crtdirt.RowID
				),cteRollTranDtlIOURatio AS(
					SELECT crtdirt.wIndex,crtdirt.wTranNo,crtdirt.RowID,crtdirt.wRollDateTime,crtdirt.wSeqNo,crtdirt.wIOURefNo,crtdirt.wAmount,IIF(crtdirt.wIndex = crtdirtmi.wMaxIndex,ISNULL(crtdirtrmi.wRatioMaxIndex,1),crtdirt.wRatio) AS wRatio
					FROM cteRollTranDtlIOURatioTemp crtdirt
					INNER JOIN cteRollTranDtlIOURatioTempMaxIndex crtdirtmi ON crtdirtmi.wTranNo = crtdirt.wTranNo AND crtdirtmi.RowID = crtdirt.RowID
					LEFT JOIN cteRollTranDtlIOURatioTempRatioMaxIndex crtdirtrmi ON crtdirtrmi.wTranNo = crtdirt.wTranNo AND crtdirtrmi.RowID = crtdirt.RowID
				)
				INSERT INTO #sRollTranDtlIOURatio(wRowNum,wReferRID,wRollTypeCode,wIOURefNo,wRatio,wAmount,wArchive)
				SELECT ROW_NUMBER() OVER(ORDER BY crtdir.wRollDateTime,crtdir.wSeqNo),crtdir.RowID,ertdr.wRollTypeCode, crtdir.wIOURefNo, crtdir.wRatio, ertdr.wRollRatio * crtdir.wRatio, 'N' AS wArchive
				FROM cteRollTranDtlIOURatio crtdir
				INNER JOIN dbo.eRollTranDtlRatio ertdr WITH(NOLOCK) ON ertdr.wReferRID = crtdir.RowID
				WHERE ertdr.wRollTypeCode <> 'C' AND ertdr.wRollRatio <> 0
			END
		END

		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		IF EXISTS(SELECT 1 FROM #sRollTranDtlIOURatio)
		BEGIN
			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessRollTranDtlIOURatio_TranNo)
			BEGIN
				--刪除需要重新計算的記錄
				;WITH cteRollTranDtl AS(
					SELECT ertd.RowID
					FROM dbo.eRollTranDtl ertd WITH(NOLOCK)
					INNER JOIN #sRollTran ert WITH(NOLOCK) ON ert.wTranNo = ertd.wTranNo
				)
				DELETE ertdir
				FROM dbo.eRollTranDtlIOURatio ertdir
				INNER JOIN cteRollTranDtl ertd ON ertd.RowID = ertdir.wReferRID
			END
			ELSE
			BEGIN
				--刪除需要重新計算的記錄
				IF EXISTS(SELECT 1 
						  FROM dbo.eRollTranDtlIOURatio ertdir WITH(NOLOCK)
						  INNER JOIN #sDataSet_SetProcessRollTranDtlIOURatio_RollTranDtlRID ds ON ds.wRollTranDtlRID = ertdir.wReferRID)
				BEGIN
					DELETE ertdir
					FROM dbo.eRollTranDtlIOURatio ertdir WITH(NOLOCK)
					INNER JOIN #sDataSet_SetProcessRollTranDtlIOURatio_RollTranDtlRID ds ON ds.wRollTranDtlRID = ertdir.wReferRID
				END
			END

			--這裡要直接插入數據是因為已經call到第3層的sp了,超過第3層會報error的

			-- Set RowID by Sequence
			SELECT @sRecCount = COUNT(*) FROM #sRollTranDtlIOURatio;

			WHILE @sRuningIndex <= @sRecCount
			BEGIN
				IF EXISTS (SELECT 1 FROM #sRollTranDtlIOURatio WHERE wRowNum = @sRuningIndex)
				BEGIN
					EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
					UPDATE #sRollTranDtlIOURatio SET RowID = @sRowID WHERE wRowNum = @sRuningIndex;
				END;
				SET @sRuningIndex = @sRuningIndex + 1;
			END;

			INSERT INTO dbo.eRollTranDtlIOURatio (RowID, wReferRID, wRollTypeCode, wIOURefNo, wRatio, wAmount, wArchive)
			SELECT RowID, wReferRID, wRollTypeCode, wIOURefNo, wRatio, wAmount, ISNULL(wArchive,'N')
			FROM #sRollTranDtlIOURatio
		END

	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END

	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)

		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)

	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END

	    -- Write Log
	  	EXEC spa.WriteErrorLog 99, 99, @sProcedureName, @sCatchErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH

	IF OBJECT_ID('tempdb..#sDataSet_SetProcessRollTranDtlIOURatio_TranNo') IS NOT NULL
		DROP TABLE #sDataSet_SetProcessRollTranDtlIOURatio_TranNo

	IF OBJECT_ID('tempdb..#sDataSet_SetProcessRollTranDtlIOURatio_RollTranDtlRID') IS NOT NULL
		DROP TABLE #sDataSet_SetProcessRollTranDtlIOURatio_RollTranDtlRID

	IF OBJECT_ID('tempdb..#sRollTran') IS NOT NULL
		DROP TABLE #sRollTran

	IF OBJECT_ID('tempdb..#sRollTranDtlIOURatio') IS NOT NULL
		DROP TABLE #sRollTranDtlIOURatio

	EXEC sp_xml_removedocument @sDocHandleTranNo
	EXEC sp_xml_removedocument @sDocHandleRollTranDtlRID
END
GO
