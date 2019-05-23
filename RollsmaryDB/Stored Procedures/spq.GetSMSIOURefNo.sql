SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSIOURefNo]

	-- exec dbo.spqGetSMSIOU 1000106981
	-- exec dbo.spqGetSMSIOU 1000106820-- exec dbo.spqGetSMSIOU 2600030898

(
	@pIOUTranID AS			VARCHAR(MAX),
	@pType		AS			VARCHAR(5)
)
AS
BEGIN
	SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
    
	--SELECT 
	--		iou.wRefNo,iou.wAmount, iou.wPenaltyRtnAmount, iou.wRemark, iou.wRollSource
	--	FROM
	--		eIOUTran AS iou WITH (NOLOCK)
	 
	-- RETURN
		


	CREATE TABLE #sRowID
    (
    	RowID 			BIGINT
    );
	
	INSERT INTO #sRowID
	SELECT item
		FROM dbo.fnSplit(@pIOUTranID, ',')

	IF @pType = '' BEGIN
	     WITH cteAllIOUTran AS (
		  SELECT RowID, wRefNo, wAmount, wPenaltyRtnAmount, wRemark, wRollSource FROM dbo.eIOUTran AS eit WITH (NOLOCK)
		  UNION ALL
		  SELECT RowID, wRefNo, wAmount, wPenaltyRtnAmount, wRemark, wRollSource FROM arch.vwIOUTran AS vit WITH (NOLOCK)
		)
		SELECT 
			iou.wRefNo,iou.wAmount, iou.wPenaltyRtnAmount, iou.wRemark, iou.wRollSource
		FROM
			cteAllIOUTran AS iou 
	 
		WHERE
			iou.RowID IN  (SELECT RowID FROM #sRowID)
	END
	ELSE BEGIN
		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wRefNo, wAmount, wPenaltyRtnAmount, wRemark, wRollSource FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
			UNION ALL
			SELECT RowID, wRefNo, wAmount, wPenaltyRtnAmount, wRemark, wRollSource FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
		)
		SELECT 
			iou.wRefNo,iou.wAmount, iou.wPenaltyRtnAmount, iou.wRemark, iou.wRollSource
		FROM
			cteAllSpecialIOUTran AS iou WITH (NOLOCK)
	 
		WHERE
			iou.RowID IN  (SELECT RowID FROM #sRowID)
		
	END 


	IF OBJECT_ID('tempdb..#sAgentUpLv') IS NOT NULL
		DROP TABLE #sAgentUpLv

END





GO
