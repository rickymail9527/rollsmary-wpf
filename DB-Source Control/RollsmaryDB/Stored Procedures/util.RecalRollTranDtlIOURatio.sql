SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[RecalRollTranDtlIOURatio] (
	/*
		備註：OP#21412,月結特批MArder佣金顯示，Recal RollTranDtlIOURatio記錄
		exec [util].[RecalRollTranDtlIOURatio] '1600030601','201404', 1900201006
	*/
	@sAgentCodeIn VARCHAR(14),
	@sYearMth     VARCHAR(6),
	@sRollTranRID BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
		@sThisTableName		VARCHAR(50) = 'eRollTranDtlIOURatio', -- For RowID
		@sBeginTranCount	INT = 0,
		@sRecCount			INT = 0,
		@sXML				XML,
		@sRowID				BIGINT = 0,
		@sStartRID			BIGINT,
		@sMainCompNo		INT = 95,
		@sErrCode			INT,
		@sErrMsg			NVARCHAR(200)

	BEGIN TRY

		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		CREATE TABLE #sRollTran(
			wTranNo VARCHAR(14)
		)

		CREATE TABLE #sRollTranDtlIOURatio(
			wRowNum			BIGINT IDENTITY(1,1),
			RowID			BIGINT,
			wReferRID		BIGINT,
			wRollTypeCode	VARCHAR(5),
			wIOURefNo		VARCHAR(15),
			wRatio			NUMERIC(12,6),
			wAmount			NUMERIC(18,4),
			wArchive		VARCHAR(1)
		)

		INSERT INTO #sRollTran (wTranNo)
		SELECT ert.wTranNo
			FROM dbo.eRollTranDtl ertd WITH(NOLOCK)
			INNER JOIN dbo.eRollTran ert WITH(NOLOCK) ON ert.wTranNo = ertd.wTranNo
			INNER JOIN dbo.eRollTranDtlIOU ertdi WITH(NOLOCK) ON ertdi.wTranNo = ertd.wTranNo AND ertdi.wReferRID = ertd.RowID
			WHERE (ISNULL(@sAgentCodeIn,'') = '' OR ert.wAgentCodeIn = @sAgentCodeIn) AND
				  (ISNULL(@sYearMth,'') = '' OR (ertd.wYear = LEFT(@sYearMth,4) AND ertd.wMonth = RIGHT(@sYearMth,2))) AND
				  (ISNULL(@sRollTranRID,0) = 0 OR ert.RowID = @sRollTranRID)
			GROUP BY ert.wTranNo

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
		INSERT INTO #sRollTranDtlIOURatio(RowID,wReferRID,wRollTypeCode,wIOURefNo,wRatio,wAmount,wArchive)
		SELECT 0,crtdir.RowID,ertdr.wRollTypeCode, crtdir.wIOURefNo, crtdir.wRatio, ertdr.wRollRatio * crtdir.wRatio, 'N' AS wArchive
		FROM cteRollTranDtlIOURatio crtdir
		INNER JOIN dbo.eRollTranDtlRatio ertdr WITH(NOLOCK) ON ertdr.wReferRID = crtdir.RowID
		WHERE ertdr.wRollTypeCode <> 'C' AND ertdr.wRollRatio <> 0


		IF EXISTS(SELECT 1 FROM #sRollTranDtlIOURatio)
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

			SELECT @sRecCount = COUNT(*) FROM #sRollTranDtlIOURatio

			EXEC spa.GetRowID_MutV2
				  @pCompNo = @sMainCompNo,   -- int
				  @pTableName = @sThisTableName, -- varchar(50)
				  @pRecNum = @sRecCount,	    -- bigint
				  @pReturnRID = @sRowID OUTPUT; -- bigint

			SET @sStartRID = @sRowID - (@sRecCount);

			UPDATE #sRollTranDtlIOURatio SET RowID = @sStartRID + wRowNum;

			INSERT INTO dbo.eRollTranDtlIOURatio
			(
			    RowID,
			    wReferRID,
			    wRollTypeCode,
			    wIOURefNo,
			    wRatio,
			    wAmount,
			    wArchive
			)
			SELECT RowID,
				   wReferRID,
				   wRollTypeCode,
				   wIOURefNo,
				   wRatio,
				   wAmount,
				   wArchive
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

	IF OBJECT_ID('tempdb..#sRollTran') IS NOT NULL
		DROP TABLE #sRollTran

	IF OBJECT_ID('tempdb..#sRollTranDtlIOURatio') IS NOT NULL
		DROP TABLE #sRollTranDtlIOURatio
END
GO
