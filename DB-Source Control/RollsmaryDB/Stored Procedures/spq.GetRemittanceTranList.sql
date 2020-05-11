SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRemittanceTranList]
/*
	版面: 匯款交易 
	EXEC [spq].[GetRemittanceTranList] 10,'1000000001',NULL,NULL,NULL,'','','','',1,20
*/
	@pLocation		AS VARCHAR(50),
	@pCompNo		AS int,
	@pCageCodeIn	AS VARCHAR(14),
	@pAgentCodeIn	AS varchar(14),
	@pFromDate		AS datetime,
	@pToDate		AS datetime,
	@pTranType		AS char(2),
	@pRefNo			AS VARCHAR(20),
	@pExchangeStatus AS varchar(1),
	@pLineGrp		 AS nvarchar(10),  ---- 2017-5-15 R#30577 加上LineGrp處理
	@pSort			AS varchar(20),
	@pPageNum		AS int,
    @pPageSize		AS int
AS
BEGIN
	SET NOCOUNT ON;	
	/*
		版面：其他-> 匯款管理
			
	*/
	SET @pCompNo = ISNULL(@pCompNo,0);
	SET @pCageCodeIn = ISNULL(@pCageCodeIn,'');
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');
	SET @pTranType = ISNULL(@pTranType,'');
	SET @pRefNo = ISNULL(@pRefNo,'');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	IF @pPageSize <= 0
		SET @pPageSize = 10;


	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFromDate)
			DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),			
				@sUseArchRemittanceTran VARCHAR(1);


		SET @sTable = 'eRemittanceTran';
		SET @sDateTime = @pFromDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRemittanceTran OUTPUT;	--varchar(1)

	
	;WITH cteAllRemittanceTran AS (
	   SELECT ert.RowID,
			ert.wRefNo,
			ert.wCompNo,
			ert.wCageCodeIn,
			ert.wCurDateTime,
			ert.wDate,
			ert.wShift,
			ert.wAgentCodeIn,
			ert.wTranType,
			ert.wFromCurrCode,
			ert.wAmount,
			ert.wFromFxRate,
			ert.wFromFxRateDiv,
			ert.wToCurrCode,
			ert.wHandlingRate,
			ert.wHandlingAmt,
			ert.wTrasferredAmt,
			ert.wSysRemark,
			ert.wPeriodCodeIn,
			ert.wUpdBy,
			ert.wUpdDt,
			ert.wInputDate,
			ert.wLocation,
			ert.wStore,
			ert.wRemark,
			ert.wIsVoid,
			ert.wExchangeStatus,
			ert.wAuthBy,
			ert.wGuid FROM dbo.eRemittanceTran AS ert
	   UNION ALL
	   SELECT vrt.RowID,
			vrt.wRefNo,
			vrt.wCompNo,
			vrt.wCageCodeIn,
			vrt.wCurDateTime,
			vrt.wDate,
			vrt.wShift,
			vrt.wAgentCodeIn,
			vrt.wTranType,
			vrt.wFromCurrCode,
			vrt.wAmount,
			vrt.wFromFxRate,
			vrt.wFromFxRateDiv,
			vrt.wToCurrCode,
			vrt.wHandlingRate,
			vrt.wHandlingAmt,
			vrt.wTrasferredAmt,
			vrt.wSysRemark,
			vrt.wPeriodCodeIn,
			vrt.wUpdBy,
			vrt.wUpdDt,
			vrt.wInputDate,
			vrt.wLocation,
			vrt.wStore,
			vrt.wRemark,
			vrt.wIsVoid,
			vrt.wExchangeStatus,
			vrt.wAuthBy,
			vrt.wGuid FROM arch.vwRemittanceTran AS vrt WHERE @sUseArchRemittanceTran = 'Y'
    ),
    cteData AS(
		SELECT r.RowID,r.wRefNo, r.wCompNo, c.wCName as wCompCName, r.wCageCodeIn, r.wCurDateTime, r.wDate, 
    r.wShift, r.wAgentCodeIn, a.wAgentCode as wAgentCode, a.wCName as wAgentCName, a.wEName as wAgentEName, a.wAgentCode_Display as wAgentCode_Display,
	r.wTranType, r.wFromCurrCode, fmCurr.wCName as wFromCurrCName, fmCurr.wEName as wFromCurrEName, r.wAmount, 
    r.wFromFxRate, r.wFromFxRateDiv, r.wToCurrCode, toCurr.wCName as wToCurrCName, toCurr.wEName as wToCurrEName, r.wHandlingRate, 
    r.wHandlingAmt, r.wTrasferredAmt, r.wSysRemark, r.wPeriodCodeIn, 
    r.wUpdBy, r.wUpdDt, r.wInputDate,
    u.wCName as wUpdByCName, r.wStore, r.wLocation, r.wRemark , auth.wCName AS wAuthByCName, r.wExchangeStatus, r.wGuid, r.wIsVoid
	FROM
		cteAllRemittanceTran AS r
	INNER JOIN
		mAgent AS a ON r.wAgentCodeIn = a.wAgentCodeIn
	INNER JOIN
		mCompany AS c ON r.wCompNo = c.wCompNo
	LEFT JOIN
		mUsr AS u ON r.wUpdBy = u.RowID
	LEFT JOIN
		mUsr AS auth ON r.wAuthBy = auth.RowID
	INNER JOIN
		mCurrency fmCurr on r.wFromCurrCode = fmCurr.wCurrCode
	INNER JOIN
		mCurrency toCurr on r.wToCurrCode = toCurr.wCurrCode	

	WHERE 
		(c.wLocation = @pLocation OR @pLocation = '') AND
		(r.wCompNo = @pCompNo OR @pCompNo = 0) AND 
		(r.wCageCodeIn = @pCageCodeIn OR @pCageCodeIn = '') AND
		(r.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '') AND
		(r.wInputDate >= @pFromDate OR @pFromDate IS NULL) AND (r.wInputDate < = @pToDate OR @pToDate IS NULL) AND
		(r.wTranType = @pTranType OR @pTranType = '') AND
		(r.wRefNo = @pRefNo OR @pRefNo = '') AND
		(r.wExchangeStatus = @pExchangeStatus OR @pExchangeStatus = '') AND
		(ISNULL(@pLineGrp,'') = '' OR  @pLineGrp IN(a.wLineGrp, a.wViewGrp)) AND -- 2017-5-15 R#30577 加上LineGrp處理
		r.wIsVoid = 'N' 
	),cteCnt AS
	(
		SELECT COUNT(*)  AS wCnt
			FROM cteData cd
	)
	SELECT *
		FROM cteData cd
			,cteCnt cc
		ORDER BY wInputDate DESC 
		,cd.wUpdDt desc		
		OFFSET @pPageSize * (@pPageNum - 1) ROWS

		FETCH NEXT @pPageSize ROWS ONLY;
END


GO
