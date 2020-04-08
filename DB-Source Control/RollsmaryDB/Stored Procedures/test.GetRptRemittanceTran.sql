SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetRptRemittanceTran]
/*
	版面:		匯款報表
	Remark:		exec  [test].[GetRptRemittanceTran] 0, '2014-05-05','2017-05-05','','','','N'
*/
	@pCompNo INT = 0,
	@pFDate DATE,
	@pTDate DATE,
	@pType VARCHAR(2) = '',
	@pAgentCodeIn VARCHAR(14) = '',
	@pLineGrp	NVARCHAR(20)='',		--20170505  R#30577 加上wLineGrp處理
	@pIncludeInactiveAccount AS			VARCHAR(1) = 'N'
AS
BEGIN
	SET NOCOUNT ON;
	SET @pCompNo = ISNULL(@pCompNo,0);
	SET @pType = ISNULL(@pType,'');
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');

	--SELECT vrt.RowID,vrt.wAgentCode,vrt.wAgentCName,vrt.wAgentCodeIn,vrt.wAgentCode_Display,vrt.wAgentEName,
	--	vrt.wAmount,vrt.wCageCodeIn,vrt.wCompCName,vrt.wCompNo,vrt.wCurDateTime,vrt.wDate,vrt.wFromCurrCName,
	--	vrt.wFromCurrCode,vrt.wFromCurrEName,vrt.wFromFxRate,vrt.wFromFxRateDiv,vrt.wHandlingAmt,vrt.wHandlingRate,
	--	vrt.wInputDate,vrt.wPeriodCodeIn,vrt.wSysRemark,vrt.wShift,vrt.wToCurrCName,vrt.wToCurrCode,vrt.wToCurrEName,
	--	vrt.wTranType,vrt.wTrasferredAmt,vrt.wUpdBy,vrt.wUpdByCName,vrt.wUpdDt,vrt.wStore,vrt.wLocation,vrt.wRemark
	--FROM dbo.vwRemittanceTran AS vrt

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFDate)

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRemittanceTran VARCHAR(1);

		SET @sTable = 'eRemittanceTran';
		SET @sDateTime = @pFDate;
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
			ert.wGuid,
			ert.wMoneyChanger --OP#26121 匯款諮詢部報表上新增MC代號
			FROM dbo.eRemittanceTran AS ert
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
			vrt.wGuid,
			vrt.wMoneyChanger --OP#26121 匯款諮詢部報表上新增MC代號
			FROM arch.vwRemittanceTran AS vrt WHERE @sUseArchRemittanceTran = 'Y'
    ), 
    cteRemit AS (
		SELECT   remit.RowID, remit.wCompNo, c.wCName AS wCompCName, remit.wCageCodeIn, remit.wCurDateTime, remit.wDate, 
                remit.wShift, remit.wAgentCodeIn, a.wAgentCode, a.wCName AS wAgentCName, a.wEName AS wAgentEName, 
                a.wAgentCode_Display,a.wLineGrp,a.wViewGrp,a.wStatus,remit.wTranType, remit.wFromCurrCode, 
                fmCurr.wCName AS wFromCurrCName, fmCurr.wEName AS wFromCurrEName, remit.wAmount, remit.wFromFxRate, 
                remit.wFromFxRateDiv, remit.wToCurrCode, toCurr.wCName AS wToCurrCName, toCurr.wEName AS wToCurrEName, 
                remit.wHandlingRate, remit.wHandlingAmt, remit.wTrasferredAmt, remit.wSysRemark, remit.wPeriodCodeIn, 
                remit.wUpdBy, remit.wUpdDt, remit.wInputDate, u.wCName AS wUpdByCName, ISNULL(store.wTitle, '') AS wStore, 
                ISNULL(loc.wTitle, '') AS wLocation, remit.wRemark,remit.wMoneyChanger
		FROM  cteAllRemittanceTran AS remit INNER JOIN
						dbo.mAgent AS a ON remit.wAgentCodeIn = a.wAgentCodeIn INNER JOIN
						dbo.mCompany AS c ON remit.wCompNo = c.wCompNo LEFT OUTER JOIN
						dbo.mUsr AS u ON remit.wUpdBy = u.RowID INNER JOIN
						dbo.mCurrency AS fmCurr ON remit.wFromCurrCode = fmCurr.wCurrCode INNER JOIN
						dbo.mCurrency AS toCurr ON remit.wToCurrCode = toCurr.wCurrCode LEFT OUTER JOIN
						dbo.mLookUp AS store ON store.wCode = remit.wStore AND store.wType = 'REMIT_STORE' LEFT OUTER JOIN
						dbo.mLookUp AS loc ON loc.wCode = remit.wLocation AND loc.wType = 'REMIT_LOC'
		WHERE   (remit.wIsVoid = 'N')
	)
	SELECT vrt.RowID,vrt.wAgentCode,vrt.wAgentCName,vrt.wAgentCodeIn,vrt.wAgentCode_Display,vrt.wAgentEName,
		vrt.wAmount,vrt.wCageCodeIn,vrt.wCompCName,vrt.wCompNo,vrt.wCurDateTime,vrt.wDate,vrt.wFromCurrCName,
		vrt.wFromCurrCode,vrt.wFromCurrEName,vrt.wFromFxRate,vrt.wFromFxRateDiv,vrt.wHandlingAmt,vrt.wHandlingRate,
		vrt.wInputDate,vrt.wPeriodCodeIn,vrt.wSysRemark,vrt.wShift,vrt.wToCurrCName,vrt.wToCurrCode,vrt.wToCurrEName,
		vrt.wTranType,vrt.wTrasferredAmt,vrt.wUpdBy,vrt.wUpdByCName,vrt.wUpdDt,vrt.wStore,vrt.wLocation,vrt.wRemark,vrt.wMoneyChanger
	 FROM cteRemit AS vrt
	 WHERE	(@pCompNo = 0 OR vrt.wCompNo = @pCompNo) AND
				(@pFDate IS NULL OR vrt.wInputDate >= @pFDate ) AND 
				(@pTDate IS NULL OR vrt.wInputDate <= @pTDate) AND
				(@pType = '' OR vrt.wTranType = @pType) AND
				(@pAgentCodeIn = '' OR vrt.wAgentCodeIn = @pAgentCodeIn)AND 
				(@pLineGrp = '' OR vrt.wLineGrp = @pLineGrp OR vrt.wViewGrp = @pLineGrp)AND	--20170505  R#30577 加上wLineGrp處理
				(vrt.wStatus='A' OR @pIncludeInactiveAccount='Y')
	  ORDER BY
    		vrt.wCurDateTime
END


GO
