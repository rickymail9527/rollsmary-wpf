SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spq].[GetVLineChipDepositDetail]
(
/*
	exec spq.GetVLineChipDepositDetail 'VE333','10','201405'
	exec spq.GetVLineChipDepositDetail 'VE333','10','','','',10,1
	exec spq.GetVLineChipDepositDetail '','','','2013-09-16', '2016-09-18'
*/
	@pAgentCode			AS nvarchar(20) = '',
	@pCompNo			AS int = 0,
	@pYearMonth			AS varchar(6) = '',  --201406
	@pFromDate			AS DATETIME2(7) = null,
	@pToDate			AS DATETIME2(7) = null,
	@pPageSize			AS int = 100,
	@pPageNo			AS int = 1

)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @dFDate AS DATETIME2,
			@dTDate AS DATETIME2,
			@dData	AS DATETIME2;


	IF @pPageSize <=0 BEGIN
		SET @pPageSize = 0;
	END

	IF @pPageNo <=0 BEGIN
		SET @pPageNo = 1;
	END


	SET @pAgentCode = ISNULL(@pAgentCode,'');

	IF (ISNULL(@pYearMonth, '') <> '' AND LEN(@pYearMonth) = 6) BEGIN
		SET @dData = CONVERT(DATETIME2,@pYearMonth+'01');
			--FirstDayOfMonth & LastDayOfMonth
		SET @dFDate =  DATEADD(mm , DATEDIFF (mm, 0, @dData ), 0) ;
		SET @dTDate =  DATEADD(mm , DATEDIFF (mm, 0, @dData )+1, -1 );
	END	ELSE IF (ISNULL(@pFromDate, '') <> '' OR ISNULL(@pToDate, '') <> '') BEGIN
		IF (ISNULL(@pFromDate, '') <> '') BEGIN
			SET @dFDate = @pFromDate
		END
		IF (ISNULL(@pToDate, '') <> '') BEGIN
			SET @dTDate = DateAdd(MILLISECOND, -3, DateAdd(day, 1, @pToDate))
		END
	END ELSE BEGIN
		SET @dFDate = NULL;
		SET @dTDate = NULL;
	END


	;WITH cteAllChipTran 
	AS (
		SELECT RowID, wCompNo, wDate, wTranType, wCurrCode, wCashChip, wRemark, wCurDateTime, wNNChip, wTotSetAmt_Cash, wStatus , wType, wRefNo, wAgentCodeIn
		FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wDate, wTranType, wCurrCode, wCashChip, wRemark, wCurDateTime, wNNChip, wTotSetAmt_Cash, wStatus , wType, wRefNo, wAgentCodeIn 
		FROM arch.vwChipTran AS vct WITH (nolock) 
	), cteView 
	AS(
		SELECT	ct.RowID,
				--a.wAgentCode,
				a.wAgentCode_Old as wAgentCode,
				ct.wCompNo,ct.wDate,ct.wTranType, ct.wCurrCode, ct.wCashChip,ct.wRemark,ct.wCurDateTime,
				(ct.wCashChip + ct.wNNChip) AS wTotalAmount,ct.wTotSetAmt_Cash,ct.wStatus,ct.wType,ct.wRefNo,a.wLineGrp
		FROM
			cteAllChipTran ct WITH (NOLOCK)
		LEFT JOIN
			mAgent a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn
	),tResult AS(
		SELECT  ROW_NUMBER() OVER(ORDER BY v.wAgentCode, v.wCompNo,v.wDate) AS wRowNum, v.*
			FROM cteView AS v
			WHERE v.wLineGrp = 'V'  AND (wAgentCode = @pAgentCode OR @pAgentCode = '')  AND (wCompNo = @pCompNo OR @pCompNo = 0) 
				AND (@dFDate IS NULL OR wDate BETWEEN @dFDate AND @dTDate)
	),tCount AS(
		SELECT COUNT(*) AS wRecordCount FROM tResult
	)
	SELECT RowID, wAgentCode, wCompNo, wCurrCode,((CASE WHEN wTranType='CS' THEN 1 ELSE -1 END)* wCashChip) AS wAmount, wRemark, wDate, wCurDateTime, wTotalAmount, 
		  wTotSetAmt_Cash as wCageBalance,
		  wStatus, wType, wRefNo, tCount.wRecordCount 
		FROM tResult, tCount
		--WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
		ORDER BY wRowNum
		OFFSET (@pPageNo-1)*@pPageSize ROWS
		FETCH NEXT @pPageSize ROWS ONLY;
END
GO
