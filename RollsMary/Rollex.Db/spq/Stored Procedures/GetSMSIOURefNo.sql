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
	
		SELECT 
			iou.wRefNo,iou.wAmount, iou.wPenaltyRtnAmount, iou.wRemark, iou.wRollSource
		FROM
			eIOUTran AS iou WITH (NOLOCK)
	 
		WHERE
			iou.RowID IN  (SELECT RowID FROM #sRowID)
	END
	ELSE BEGIN
		SELECT 
			iou.wRefNo,iou.wAmount, iou.wPenaltyRtnAmount, iou.wRemark, iou.wRollSource
		FROM
			eSpecialIOUTran AS iou WITH (NOLOCK)
	 
		WHERE
			iou.RowID IN  (SELECT RowID FROM #sRowID)
		
	END 


	IF OBJECT_ID('tempdb..#sAgentUpLv') IS NOT NULL
		DROP TABLE #sAgentUpLv

END