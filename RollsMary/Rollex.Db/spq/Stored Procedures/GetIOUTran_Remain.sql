CREATE PROCEDURE [spq].[GetIOUTran_Remain]
	/*
		版面:罰息調整
		exec [spq].[GetIOUTran_Remain] 'A150992','IOU',''
	*/
	@pRefNo	 VARCHAR(15)
	,@pType VARCHAR(5)
	,@pLineGrp  NVARCHAR(10) --2017-05-03  R#31024 加上wLineGrp處理
AS
BEGIN

	--DECLARE @GetIOUTran_Remain_Result TABLE (
	--	[wFmDate] DATE,
	--	[wToDate] DATE,
	--	[wAmount] DECIMAL(18, 4)
	--	)
	--SELECT * FROM @GetIOUTran_Remain_Result
	--RETURN 

	CREATE TABLE #GetIOUTran_Remain_Result (
		[wFmDate] DATE,
		[wToDate] DATE,
		[wAmount] DECIMAL(18, 4)
		)

	DECLARE @sAmount NUMERIC(18,4) = 0

	IF(@pType = 'IOU')
	BEGIN

		;WITH cteIOUDateStart AS (
			SELECT ROW_NUMBER() OVER(ORDER BY wCurDateTime) + 1 AS tmpID,wDate , iou.wAmount * CASE WHEN RIGHT(iou.wTranType,1) = 'O' THEN 1 ELSE -1 END AS wAmount
			FROM dbo.eIOUTran iou
			INNER JOIN dbo.mAgent a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn
			WHERE iou.wRefNo = @pRefNo AND
				  (@pLineGrp = '' OR @pLineGrp IN (a.wLineGrp,a.wViewGrp)) --2017-05-03  R#31024 加上wLineGrp處理
		), cteIOUDateEnd AS (
			SELECT ROW_NUMBER() OVER(ORDER BY wCurDateTime) AS tmpID,wDate 
			FROM dbo.eIOUTran iou
			INNER JOIN dbo.mAgent a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn
			WHERE iou.wRefNo = @pRefNo AND
				  (@pLineGrp = '' OR @pLineGrp IN (a.wLineGrp,a.wViewGrp)) --2017-05-03  R#31024 加上wLineGrp處理
		)

		INSERT INTO #GetIOUTran_Remain_Result
		SELECT 
		ious.wDate AS wFmDate 
		, ISNULL(ioue.wDate,dbo.fnUTC8Now()) AS wToDate
		, wAmount		
		FROM cteIOUDateStart ious
		LEFT JOIN cteIOUDateEnd ioue
		ON ious.tmpID = ioue.tmpID

		UPDATE tmpiou SET 
		@sAmount = @sAmount + tmpiou.wAmount 
		,wAmount = @sAmount
		FROM #GetIOUTran_Remain_Result tmpiou
		
	END
	ELSE
    BEGIN
		
		;WITH cteIOUDateStart AS (
			SELECT ROW_NUMBER() OVER(ORDER BY wCurDateTime) + 1 AS tmpID,wDate , iou.wAmount * CASE WHEN RIGHT(iou.wTranType,1) = 'O' THEN 1 ELSE -1 END AS wAmount
			FROM dbo.eSpecialIOUTran iou
			INNER JOIN dbo.mAgent a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn
			WHERE iou.wRefNo = @pRefNo AND
				  (@pLineGrp = '' OR @pLineGrp IN (a.wLineGrp,a.wViewGrp)) --2017-05-03  R#31024 加上wLineGrp處理
		), cteIOUDateEnd AS (
			SELECT ROW_NUMBER() OVER(ORDER BY wCurDateTime) AS tmpID,wDate 
			FROM dbo.eSpecialIOUTran iou
			INNER JOIN dbo.mAgent a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn
			WHERE iou.wRefNo = @pRefNo AND
				  (@pLineGrp = '' OR @pLineGrp IN (a.wLineGrp,a.wViewGrp)) --2017-05-03  R#31024 加上wLineGrp處理
		)

		INSERT INTO #GetIOUTran_Remain_Result
		SELECT 
		ious.wDate AS wFmDate 
		, ISNULL(ioue.wDate,dbo.fnUTC8Now()) AS wToDate
		, wAmount
		FROM cteIOUDateStart ious
		LEFT JOIN cteIOUDateEnd ioue
		ON ious.tmpID = ioue.tmpID

		UPDATE tmpiou SET 
		@sAmount = @sAmount + tmpiou.wAmount 
		,wAmount = @sAmount
		FROM #GetIOUTran_Remain_Result tmpiou
			
	END

	SELECT * FROM #GetIOUTran_Remain_Result

	IF object_id('tempdb..#GetIOUTran_Remain_Result') IS NOT NULL
		DROP TABLE #GetIOUTran_Remain_Result
END