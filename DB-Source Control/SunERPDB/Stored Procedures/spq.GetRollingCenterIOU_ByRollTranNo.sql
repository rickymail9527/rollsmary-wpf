SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollingCenterIOU_ByRollTranNo]
/*
	Description:
	************
	[場面V3]
	OP# 38982 -> 借貸單內容

	Remarks: 
	********
	TranType:
	IO - IOU
	CIO - 公司U
	SO - 股本


	RecStatus:
	O - 未使用
	C - 已使用
	S - 已還原
	Y - 已回M,未還原
	Z - 已還原,未回M

	ref RollingCentreDtlStatusLst in Mary
	其他後補


	STATUS LOGIC 	後補

	Example Execution:
	******************
	e.g.: ATA2007130003
	-- NBA
	exec [spq].[GetRollingCenterIOU_ByRollTranNo] '10000000011673', 1
	exec [spq].[GetRollingCenterIOU_ByRollTranNo] '10000000011673', 2

	--ATA2007130004
	-- NAB 
	exec [spq].[GetRollingCenterIOU_ByRollTranNo] '10000000011674', 1
	exec [spq].[GetRollingCenterIOU_ByRollTranNo] '10000000011674', 2
	
	-- N
	exec [spq].[GetRollingCenterIOU_ByRollTranNo] '10000000011675', 1
	exec [spq].[GetRollingCenterIOU_ByRollTranNo] '10000000011675', 2
	
	-- NAC 
	exec [spq].[GetRollingCenterIOU_ByRollTranNo] '10000000011676', 1
	

	*/
     @pRollTranNo VARCHAR(14),
	 @pRollTranSection INT
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		RefNo			VARCHAR(50), -- 單號
		TranType		VARCHAR(5), 
		TranTypeDisplay NVARCHAR(30), -- 交易類型
		CurrCode		VARCHAR(3), -- 貨幣
		Amount			NUMERIC(18,4), -- 金額 (萬)
		OutstandingAmt	NUMERIC(18,4),-- 倘欠 (萬)
		RecStatusDisplay NVARCHAR(30) -- 狀態
	)

	SELECT * from @sResult  RETURN;
	*/
	
	DECLARE 
	@sRollTranNo VARCHAR(14) = @pRollTranNo,
	@sRollTranSection INT = @pRollTranSection,
	@sDateTimeStart DATETIME2(7),
	@sDateTimeEnd DATETIME2(7)

	CREATE TABLE #sRollTranDtlIOU(
		TranNo		VARCHAR(14),
		IOURefNo	VARCHAR(50)
	)

	CREATE TABLE #sResultTmp(
		RefRid				BIGINT,
		RefNo				VARCHAR(50),
		TranType			VARCHAR(5), -- 交易類型
		CurrCode			VARCHAR(3), -- 貨幣
		Amount				NUMERIC(18,4), -- 金額
		OutstandingAmt		NUMERIC(18,4),-- 倘欠
		RecStatus			CHAR(1), -- 狀態
		IOURecType			VARCHAR(20) --  EIOU/ESPIOU 
	)

	CREATE TABLE #sRtnIOUTmp(
		wRefRid			BIGINT,
		wRefNo			VARCHAR(50),
		wType			VARCHAR(20),
		wAmount			NUMERIC(18,4),
		wStatus			CHAR(1)
	)

	CREATE TABLE #sIOUR(
		RecType		VARCHAR(15),
		RowID		BIGINT,
		wRefNo		VARCHAR(15),
		wIsReturn			CHAR(1)
	)

	INSERT INTO #sRollTranDtlIOU
	(
	    TranNo,
	    IOURefNo
	)
	SELECT DISTINCT
	ertdi.wTranNo AS TranNo,
	ertdi.wIOURefNo AS IOURefNo
	FROM RollsMary.dbo.eRollTranDtlIOU AS ertdi
	WHERE ertdi.wTranNo = @sRollTranNo
    

	IF @sRollTranSection <> 1
	BEGIN
		SELECT 
		@sDateTimeStart = ertds.wCurDateTime
		FROM RollsMary.dbo.eRollTranDtlSection AS ertds
		WHERE
		ertds.wTranNo = @sRollTranNo
		AND
		ertds.wSection = @sRollTranSection
	END
	
	SELECT 
	@sDateTimeEnd = ertds.wCurDateTime
	FROM RollsMary.dbo.eRollTranDtlSection AS ertds
	WHERE
    ertds.wTranNo = @sRollTranNo
	AND
    ertds.wSection = @sRollTranSection + 1
	

	SET @sDateTimeEnd = ISNULL(@sDateTimeEnd, dbo.fnUTC8Now() )

	-- temp result
	INSERT INTO #sResultTmp
	(
	    RefRid,
	    RefNo,
	    TranType,
	    CurrCode,
	    Amount,
	    OutstandingAmt,
	    RecStatus,
		IOURecType
	)
	SELECT
	ercd.wRefRid AS RefRid,
	ercd.wRefNo AS RefNo,
	ercd.wTranType AS TranType,
	ercd.wCurrCode AS CurrCode,
	ercd.wAmount AS Amount,
	ercd.wAmount - ercd.wTotSetAmt AS OutstandingAmt,
	ercd.wStatus AS RecStatus,
	ercd.wType AS IOURecType
	FROM RollsMary.dbo.eRollingCentreDtl AS ercd
	INNER JOIN #sRollTranDtlIOU AS srtdi
		ON srtdi.IOURefNo = ercd.wRefNo
	WHERE
	ercd.wType IN ( 'EIOU', 'ESPIOU')
	AND
	(@sDateTimeStart IS NULL OR ercd.wCurDateTime >= @sDateTimeStart )
	AND
	(ercd.wCurDateTime <= @sDateTimeEnd)


	INSERT INTO #sRtnIOUTmp
	(
	    wRefRid,
	    wRefNo,
	    wType,
	    wAmount,
	    wStatus
	)
	SELECT
	ercd.wRefRid,
	ercd.wRefNo,
	ercd.wType,
	SUM(ercd.wAmount) AS wAmount,
	ercd.wStatus

	FROM RollsMary.dbo.eRollingCentreDtl AS ercd
	INNER JOIN #sResultTmp AS srt 
	ON ercd.wRefNo = srt.RefNo
	WHERE
    ercd.wType = 'RTN_EIOU_TMP'
	AND  ercd.wStatus <> 'V'
	GROUP BY 
	ercd.wRefRid,
    ercd.wRefNo,
    ercd.wType,
	ercd.wStatus 

	
	INSERT INTO #sIOUR
	(
	    RecType,
	    RowID,
	    wRefNo,
	    wIsReturn
	)
	SELECT
	'EIOU' AS RecType,
	iou.RowID,
	iou.wRefNo,
	CASE WHEN iou.wTotSetAmt = iou.wAmount THEN 'Y' ELSE 'N' END AS wIsReturn

	FROM #sResultTmp cr
	INNER JOIN RollsMary.dbo.eIOUTran iou
			ON cr.RefRid = iou.RowID
			AND cr.IOURecType = 'EIOU'
	

	INSERT INTO #sIOUR
	(
	    RecType,
	    RowID,
	    wRefNo,
	    wIsReturn
	)
	SELECT
	'ESPIOU' AS RecType,
	iou.RowID,
	iou.wRefNo,
	CASE WHEN iou.wTotSetAmt = iou.wAmount THEN 'Y' ELSE 'N' END AS wIsReturn

	FROM #sResultTmp cr
	INNER JOIN RollsMary.dbo.eSpecialIOUTran iou
			ON cr.RefRid = iou.RowID
			AND cr.IOURecType = 'ESPIOU'


	SELECT
    srt.RefNo,
    srt.TranType,
	CASE WHEN srt.TranType = 'IO' THEN  N'IOU'
		WHEN srt.TranType = 'CIO' THEN N'公司U'
		WHEN srt.TranType = 'SO' THEN N'股本'
		ELSE ''
	END AS TranTypeDisplay,
    srt.CurrCode,
    srt.Amount,
    srt.OutstandingAmt,
	--O - 未使用, C - 已使用, S - 已還原, Y - 已回M,未還原 , Z - 已還原,未回M
    CASE WHEN ISNULL(ir.wIsReturn, spir.wIsReturn) = 'Y' AND ISNULL(srit.wAmount,0) < srt.Amount THEN N'已回M,未還原'
		   WHEN ISNULL(ir.wIsReturn, spir.wIsReturn) = 'N' AND ISNULL(srit.wAmount,0) = srt.Amount THEN N'已還原,未回M'
		   WHEN ISNULL(ir.wIsReturn, spir.wIsReturn) = 'Y' AND ISNULL(srit.wAmount,0) = srt.Amount THEN N'已還原'
		   ELSE 
				CASE 
					WHEN 
					srt.RecStatus = 'C' THEN N'已使用'
					WHEN 
					srt.RecStatus = 'O' THEN N'未使用'
					ELSE ''
				END
		   END AS RecStatusDisplay
	FROM #sResultTmp AS srt
	LEFT JOIN #sIOUR ir
		ON srt.RefRid = ir.RowID  AND srt.RefNo = ir.wRefNo AND ir.RecType = 'EIOU'
	LEFT JOIN #sIOUR spir
		ON srt.RefRid = spir.RowID  AND srt.RefNo = spir.wRefNo AND spir.RecType = 'ESPIOU'
	LEFT JOIN #sRtnIOUTmp AS srit
		ON srt.RefRid = srit.wRefRid  AND srt.RefNo = srit.wRefNo



	IF OBJECT_ID('tempdb..#sRollTranDtlIOU') IS NOT NULL
		DROP TABLE #sRollTranDtlIOU
	IF OBJECT_ID('tempdb..#sResultTmp') IS NOT NULL
		DROP TABLE #sResultTmp
	IF OBJECT_ID('tempdb..#sIOUR') IS NOT NULL
		DROP TABLE #sIOUR	


END
GO
