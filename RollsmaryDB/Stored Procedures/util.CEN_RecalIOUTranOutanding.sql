SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[CEN_RecalIOUTranOutanding]
(
	@pRefNoCSV			VARCHAR(MAX) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	DECLARE
		@wRowNum				INT,
		@wCurDateTime			DATETIME2,
		@wRefNo					NVARCHAR(20),
		@wCurrCode				VARCHAR(3),
		@wAmount				NUMERIC(18, 4),
		@wOutstanding			NUMERIC(18, 4),
		@wTranType				VARCHAR(10),

		@sDummy					NVARCHAR(MAX),
		@sRtnJSON				NVARCHAR(MAX),
		@sLastRefNo				NVARCHAR(20) = '',
		@sRunningOutstanding	NUMERIC(18, 4) = 0

	IF OBJECT_ID('util.CEN_IOUTranOutstanding', 'U') IS NOT NULL 
		DROP TABLE util.CEN_IOUTranOutstanding; 

	CREATE TABLE util.CEN_IOUTranOutstanding (
		wRowNum			INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        RowID			BIGINT,
		wCompNo			INT NOT NULL,
		wAgentCodeIn	VARCHAR(14) NOT NULL,
		wCurDateTime	DATETIME2,
        wOverdueDate	DATE,
		wRefNo			NVARCHAR(20),
		wCurrCode		VARCHAR(5),
		wAmount			NUMERIC(18, 4) NOT NULL DEFAULT 0,
		wOutstanding	NUMERIC(18, 4),
		wTranType		VARCHAR(5),
        wCategory		VARCHAR(10),
        wCustomerRID	BIGINT,
		wIsNeverSettle	CHAR(1) DEFAULT 'N',
		wIsSingleFullSettle	CHAR(1) DEFAULT 'N'
	)

	CREATE NONCLUSTERED INDEX PI_sIOUTran01 ON util.CEN_IOUTranOutstanding (wRefNo);
	CREATE NONCLUSTERED INDEX PI_sIOUTran02 ON util.CEN_IOUTranOutstanding (wOutstanding);

	-- Rollex old data problem work around,
	-- Case return date is earilier than borrow date
	WITH cteAllIOUTran AS (
	   SELECT wRefNo, wCurDateTime, wTranType, wAmount, wTotSetAmt FROM dbo.eIOUTran AS eit
	   UNION ALL
	   SELECT wRefNo, wCurDateTime, wTranType, wAmount, wTotSetAmt FROM arch.vwIOUTran AS vit
	),
	cteReturn AS (
	SELECT
		iou.wRefNo,
		wDate = MIN(iou.wCurDateTime)
	FROM
		cteAllIOUTran iou
	WHERE
		iou.wTranType LIKE '%R'
	GROUP BY
		iou.wRefNo
	)

	SELECT
		wIsOutstanding = CASE WHEN iou.wAmount != iou.wTotSetAmt THEN 'Y' ELSE 'N' END,
		iou.wRefNo, wBorrowDatetime = iou.wCurDateTime, wFirstSettleDateTime = r.wDate--, iou.wAmount, iou.wTotSetAmt
	INTO
		#tmpIOUDateCorrect
	FROM
		cteAllIOUTran iou
	LEFT JOIN
		cteReturn r ON iou.wRefNo = r.wRefNo
    LEFT JOIN
    	dbo.fnSplit(@pRefNoCSV, ',') AS fil ON fil.item = iou.wRefNo
	WHERE
		iou.wTranType LIKE '%O'
	AND
		iou.wCurDateTime > r.wDate AND r.wDate IS NOT NULL
    AND
    	(@pRefNoCSV = '' OR fil.item IS NOT NULL);

	-- eIOUTran
	WITH cteAllIOUTran AS (
	   SELECT RowID, wCompNo, wAgentCodeIn, wCurDateTime, wTranType, wCreditDay, wRefNo, wCurrCode, wAmount, wCustomerRid FROM dbo.eIOUTran AS eit WITH (NOLOCK) 
	   UNION ALL
	   SELECT RowID, wCompNo, wAgentCodeIn, wCurDateTime, wTranType, wCreditDay, wRefNo, wCurrCode, wAmount, wCustomerRid FROM arch.vwIOUTran AS vit WITH (NOLOCK)
	)
	INSERT INTO
		  util.CEN_IOUTranOutstanding(
          	RowID, wCompNo, wAgentCodeIn, wCurDateTime, 
          	wOverdueDate, wRefNo, wCurrCode, wAmount, wOutstanding, wTranType, wCategory, 
            wCustomerRid,
            wIsNeverSettle, wIsSingleFullSettle
          )
	SELECT
		iou.RowID, iou.wCompNo, iou.wAgentCodeIn, iou.wCurDateTime, 
		wOverdueDate = CASE WHEN iou.wTranType LIKE '%O' THEN DATEADD(DAY, iou.wCreditDay, iou.wCurDateTime) ELSE NULL END,
		iou.wRefNo, iou.wCurrCode, 
        iou.wAmount, 
		wOutstanding = CAST(NULL AS NUMERIC(18, 4)), 
		wTranType = RIGHT(iou.wTranType, 1),
        wCategory = CASE WHEN c.wLocation = 'macau' THEN 'NORM' ELSE 'OVERSEAS' END,
        iou.wCustomerRid,
		wIsNeverSettle = 'N',
		wIsSingleFullSettle = 'N'
	FROM 
		cteAllIOUTran iou
    INNER JOIN
    	dbo.mCompany c ON iou.wCompNo = c.wCompNo
	LEFT JOIN
		#tmpIOUDateCorrect tmp ON iou.wRefNo = tmp.wRefNo
	WHERE
		iou.wRefNo IS NOT NULL 
	ORDER BY 
		wRefNo, 
		CASE WHEN tmp.wRefNo IS NULL THEN iou.wCurDateTime WHEN tmp.wRefNo IS NOT NULL AND iou.wTranType LIKE '%O' THEN tmp.wBorrowDatetime ELSE DATEADD(SECOND, 1, tmp.wBorrowDatetime) END, 
		iou.RowID;

	-- eSpecialIOUTran
	WITH cteAllSpecialIOUTran AS (
	   SELECT RowID, wCompNo, wAgentCodeIn, wCurDateTime, wTranType, wCreditDay, wRefNo, wCurrCode, wAmount, wCustomerRid, wType FROM dbo.eSpecialIOUTran AS esit WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wCompNo, wAgentCodeIn, wCurDateTime, wTranType, wCreditDay, wRefNo, wCurrCode, wAmount, wCustomerRid, wType FROM arch.vwSpecialIOUTran AS vsit WITH (NOLOCK)
	)
	INSERT INTO
		  util.CEN_IOUTranOutstanding(
          	RowID, wCompNo, wAgentCodeIn, wCurDateTime, 
          	wOverdueDate, wRefNo, wCurrCode, wAmount, wOutstanding, wTranType, wCategory, 
            wCustomerRid,
            wIsNeverSettle, wIsSingleFullSettle
          )
	SELECT
		iou.RowID, iou.wCompNo, iou.wAgentCodeIn, iou.wCurDateTime, 
		wOverdueDate = CASE WHEN iou.wTranType LIKE '%O' THEN DATEADD(DAY, iou.wCreditDay, iou.wCurDateTime) ELSE NULL END,
		iou.wRefNo, iou.wCurrCode, 
        wAmount = iou.wAmount, 
		wOutstanding = CAST(NULL AS NUMERIC(18, 4)), 
		wTranType = RIGHT(iou.wTranType, 1),
        wCategory = CASE WHEN iou.wType = 'F' THEN 'OVERSEAS' ELSE 'OVERSEAS2' END,
        iou.wCustomerRid,
		wIsNeverSettle = 'N',
		wIsSingleFullSettle = 'N'
	FROM 
		cteAllSpecialIOUTran iou
    LEFT JOIN
    	dbo.fnSplit(@pRefNoCSV, ',') AS fil ON fil.item = iou.wRefNo
	WHERE
		iou.wRefNo IS NOT NULL
    AND
    	wTranType IN ('CIO','SO','IO','CIR','SR','IR')
    AND
    	(@pRefNoCSV = '' OR fil.item IS NOT NULL)
	ORDER BY 
		iou.wRefNo, iou.wCurDateTime;
        
        
        


	-- UPDATE never settle
	WITH cteAllIOUTran AS (
	   SELECT wRefNo FROM dbo.eIOUTran AS eit WITH (NOLOCK)
	   UNION ALL
	   SELECT wRefNo FROM arch.vwIOUTran AS vit WITH (NOLOCK)
	), cteNeverSettle AS (
		SELECT wRefNo FROM cteAllIOUTran GROUP BY wRefNo HAVING COUNT(*) = 1
	)

	UPDATE
		tmp
	SET
		tmp.wOutstanding = CASE tmp.wTranType WHEN 'O' THEN tmp.wAmount ELSE 0 END,
		tmp.wIsNeverSettle = 'Y'
	FROM
		util.CEN_IOUTranOutstanding tmp
	INNER JOIN
		cteNeverSettle cte ON tmp.wRefNo = cte.wRefNo;

	-- UPDATE Only 1 Settle and Full settle refNo
	WITH cteAllIOUTran AS (
	   SELECT wRefNo, wTranType, wAmount FROM dbo.eIOUTran AS eit WITH (NOLOCK)
	   UNION ALL
	   SELECT wRefNo, wTranType, wAmount FROM arch.vwIOUTran AS vit WITH (NOLOCK)
	), cteOneTimeFullSettle AS (
		SELECT wRefNo FROM cteAllIOUTran GROUP BY wRefNo HAVING COUNT(*) = 2 AND SUM(CASE WHEN wTranType LIKE '%O' THEN 1 ELSE -1 END * wAmount) = 0
	)

	UPDATE
		tmp
	SET
		tmp.wOutstanding = CASE tmp.wTranType WHEN 'O' THEN tmp.wAmount ELSE 0 END,
		tmp.wIsSingleFullSettle = 'Y'
	FROM
		util.CEN_IOUTranOutstanding tmp
	INNER JOIN
		cteOneTimeFullSettle cte ON tmp.wRefNo = cte.wRefNo;

	-- UPDATE > 1 settlement
	--SELECT * FROM util.CEN_IOUTranOutstanding 
	DECLARE curIOU CURSOR FORWARD_ONLY FOR
		SELECT
			wRowNum, wCurDateTime, wRefNo, wCurrCode, wAmount, wOutstanding, wTranType  
		FROM 
			util.CEN_IOUTranOutstanding 
		WHERE 
			wOutstanding IS NULL 
		ORDER BY 
			wRowNum;
	OPEN curIOU 
	FETCH NEXT FROM curIOU INTO @wRowNum, @wCurDateTime, @wRefNo, @wCurrCode, @wAmount, @wOutstanding, @wTranType;
	WHILE @@FETCH_STATUS = 0 BEGIN
		-- PRINT @wRefNo
		-- PRINT @wAmount
		IF @wRefNo != @sLastRefNo BEGIN
			-- NEW IOU  
			SET @sRunningOutstanding = @wAmount;
		END
		ELSE BEGIN
			SET @sRunningOutstanding = @sRunningOutstanding + CASE WHEN @wTranType = 'O' THEN 1 ELSE -1 END * @wAmount;
		END  

		SET @sLastRefNo = @wRefNo;

		UPDATE util.CEN_IOUTranOutstanding SET wOutstanding = @sRunningOutstanding WHERE wRowNum = @wRowNum;
		FETCH NEXT FROM curIOU INTO @wRowNum, @wCurDateTime, @wRefNo, @wCurrCode, @wAmount, @wOutstanding, @wTranType;
	END

	CLOSE curIOU;
	DEALLOCATE curIOU;

	DROP TABLE #tmpIOUDateCorrect;
END

GO
