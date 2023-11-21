SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSPOrIOUTranForRelation]
	@pRefNo			AS VARCHAR(15),
	@pAgentCodeIn	AS VARCHAR(14),
	@pStatus		AS CHAR(1),
    @pLineGrp		AS NVARCHAR(10),
	@pMode			AS varchar(5) = 'IOU',  -- 'IOU','SIOU'
    @pPageNum		AS INT=1,
    @pPageSize		AS INT=20
AS
BEGIN
	SET NOCOUNT ON
	
	SET @pRefNo = ISNULL(@pRefNo, '');
	SET @pStatus = ISNULL(@pStatus, '');
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');
	SET @pLineGrp = ISNULL(@pLineGrp,'');
	SET @pPageSize = ISNULL(@pPageSize,0);
	SET @pPageNum = ISNULL(@pPageNum,1);
	SET @pMode = ISNULL(@pMode, 'IOU');

	
	--DECLARE @sTmp TABLE
	CREATE TABLE #sTmp
    (
		RowID			bigint,
    	wCompNo			int,
    	wCurDateTime	datetime2(7),
		wCompCName		nvarchar(30),
		wRefNo			varchar(15),
		wOutstandingAmt	numeric(18,4),
		wCnt			int
    );	

	IF @pMode = 'SIOU'
	BEGIN
		;WITH cteAllIOUTran AS (
		  SELECT RowID, wCompNo, wCurDateTime, wRefNo, wAmount, wTranType, wAgentCodeIn, wStatus, wSPIOURefNo, wTotSetAmt 
		  FROM dbo.eIOUTran AS eit WITH (NOLOCK)
		  UNION ALL
		  SELECT RowID, wCompNo, wCurDateTime, wRefNo, wAmount, wTranType, wAgentCodeIn, wStatus, wSPIOURefNo, wTotSetAmt 
		  FROM arch.vwIOUTran AS vit WITH (NOLOCK)
		),
		cteData AS(
			SELECT iou.RowID, iou.wCompNo, iou.wCurDateTime, m.wCName AS wCompCName, iou.wRefNo, (ISNULL(iou.wAmount, 0) - ISNULL(iou.wTotSetAmt, 0)) AS wOutstandingAmt
			FROM cteAllIOUTran AS iou LEFT OUTER JOIN
				 cteAllIOUTran AS iouCS ON iou.wTranType IN ('SR', 'IR', 'CIR','PR') AND iouCS.wTranType IN ('SO', 'IO', 'CIO','PO') AND iou.wRefNo = iouCS.wRefNo INNER JOIN
				 dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN              
				 dbo.mCompany AS m WITH (NOLOCK) ON m.wCompNo = iou.wCompNo
			WHERE (iou.wRefNo = @pRefNo OR @pRefNo = '')
				  AND (a.wLineGrp = @pLineGrp OR @pLineGrp = '')
				  AND (iou.wStatus = @pStatus OR @pStatus = '')
				  AND (iou.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
				  AND iou.wTranType LIKE '%O' AND iou.wSPIOURefNo IS NULL
		),cteCnt AS(
			SELECT COUNT(RowID) AS wCnt	FROM cteData
		)
		INSERT INTO #sTmp (RowID, wCompNo, wCurDateTime, wCompCName, wRefNo, wOutstandingAmt, wCnt)
			SELECT RowID, wCompNo, wCurDateTime, wCompCName, wRefNo, wOutstandingAmt, wCnt FROM cteData,cteCnt;
	END
	ELSE IF @pMode = 'IOU'
	BEGIN
		;WITH cteAllSpecialIOUTran AS (
				SELECT RowID, wCompNo, wCurDateTime, wRefNo, wAmount, wTranType, wAgentCodeIn, wStatus, wType, wTotSetAmt
				FROM dbo.eSpecialIOUTran AS esit WITH (NOLOCK)
				UNION ALL
				SELECT RowID, wCompNo, wCurDateTime, wRefNo, wAmount, wTranType, wAgentCodeIn, wStatus, wType, wTotSetAmt 
				FROM arch.vwSpecialIOUTran AS vsit WITH (NOLOCK)
			), cData AS(
			SELECT iou.RowID, iou.wCompNo, iou.wCurDateTime, m.wCName AS wCompCName, iou.wRefNo, (ISNULL(iou.wAmount, 0) - ISNULL(iou.wTotSetAmt, 0)) AS wOutstandingAmt			
			FROM cteAllSpecialIOUTran AS iou LEFT OUTER JOIN
                cteAllSpecialIOUTran AS iouCS ON iou.wTranType IN ('SR', 'IR', 'CIR','TSR','CWR') AND iouCS.wTranType IN ('SO', 'IO', 'CIO','TSO','CWO') AND iou.wRefNo = iouCS.wRefNo
				INNER JOIN dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn
				LEFT OUTER JOIN dbo.mCompany AS m WITH (NOLOCK) ON m.wCompNo = iou.wCompNo
			WHERE (iou.wRefNo = @pRefNo OR @pRefNo = '')
				  AND (a.wLineGrp = @pLineGrp OR @pLineGrp = '')
				  AND (iou.wStatus = @pStatus OR @pStatus = '')
				  AND (iou.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
				  AND iou.wTranType LIKE '%O' AND iou.wType = 'Y'
		),cCnt AS(
			SELECT COUNT(RowID) AS wCnt	FROM cData
		)
		INSERT INTO #sTmp (RowID, wCompNo, wCurDateTime, wCompCName, wRefNo, wOutstandingAmt, wCnt)
			SELECT RowID, wCompNo, wCurDateTime, wCompCName, wRefNo, wOutstandingAmt, wCnt FROM cData,cCnt;
	END
	SELECT RowID, wCompNo, wCurDateTime, wCompCName, wRefNo, wOutstandingAmt, wCnt
	FROM #sTmp
	ORDER BY wCurDateTime DESC
	OFFSET @pPageSize * (@pPageNum - 1) ROWS
		FETCH NEXT @pPageSize ROWS ONLY;
END
GO
