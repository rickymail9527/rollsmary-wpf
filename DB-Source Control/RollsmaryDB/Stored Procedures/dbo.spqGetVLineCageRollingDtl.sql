SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [dbo].[spqGetVLineCageRollingDtl]
(

	--exec spqGetVLineCageRollingDtl '10','201405'
	--exec spqGetVLineCageRollingDtl '10',''

	@pCompNo			AS int,
	@pYearMonth 		AS varchar(6),  --201406
	@pPageSize			AS int = 0,
	@pPageNo			AS int = 1
	
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @dYear varchar(4),
			@dMonth varchar(2);

	DECLARE @dFirstRow	AS int,
			@dLastRow	AS int;
	IF @pPageSize <=0 BEGIN
		SET @pPageSize = 0;
	END

	IF @pPageNo <=0 BEGIN
		SET @pPageNo = 1;
	END

	SELECT @dFirstRow = (@pPageNo -1)*@pPageSize +1,
			@dLastRow = @pPageNo * @pPageSize;

	SET @dYear = SUBSTRING(@pYearMonth,1,4);
	SET @dMonth = SUBSTRING(@pYearMonth,5,2);

	--WITH tResult AS(
	--	SELECT  ROW_NUMBER() OVER(ORDER BY v.wAgentCode,v.wRollDateTime) AS wRowNum,v.*
	--		FROM [dbo].[vwRollTranDtl] AS v
	--		WHERE v.wLineGrp = 'V' AND (v.wCompNo= @pCompNo) AND (@dYear = '' OR (v.wYear = @dYear AND v.wMonth = @dMonth))
	--),tCount AS(
	--	SELECT COUNT(*) AS wRecordCount FROM tResult
	--)
	--SELECT wRowNum, RowID, wAgentCode, wRollDateTime,
	--		wInDateTime AS wInDatetime, wOutDateTime AS wOutDatetime, wCustWinLoss  AS wWinLoss, wIOURefNo AS wMarkerRefno,
	--	 wCompNo, wRolling,  wTranNo, wCapitalAmt, wIOURefNo,wRemark, tCount.wRecordCount
	--	FROM tResult, tCount
	--	WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
	--	ORDER BY wRowNum;

	WITH tResult
	AS (
		SELECT ROW_NUMBER() OVER (
				ORDER BY v.wAgentCode
					,v.wInDateTime
				) AS wRowNum
			,v.wAgentCode
			,v.wInDateTime
			,v.wOutDateTime
			,v.wCustWinLoss
			,v.wCompNo
			,sum(v.wRolling) AS wRolling
			,v.wTranNo
			,Sum(v.wCapitalAmt) AS wCapitalAmt
			,(
				SELECT wRemark + CASE WHEN isnull(wRemark, '') = '' THEN '' ELSE ',' END
				FROM eRollTranDtl rtd2
				WHERE v.wTranNo = rtd2.wTranNo
				GROUP BY wRemark
				FOR XML PATH('')
				) AS wRemark
			,(
				SELECT ertdi.wIOURefNo + CASE WHEN isnull(ertdi.wIOURefNo, '') = '' THEN '' ELSE ',' END
				FROM  eRollTranDtl rtd3  
				left JOIN dbo.eRollTranDtlIOU ertdi ON rtd3.RowID=ertdi.wReferRID
				WHERE v.wTranNo = ertdi.wTranNo
				GROUP BY ertdi.wIOURefNo
				FOR XML PATH('')
				) AS wMarkerRefno
		FROM [dbo].[vwRollTranDtl] AS v
		WHERE v.wLineGrp = 'V'
			AND (v.wCompNo = @pCompNo)
			AND (
				@dYear = ''
				OR (
					v.wYear = @dYear
					AND v.wMonth = @dMonth
					)
				)
		GROUP BY v.wAgentCode
			,v.wInDateTime
			,v.wOutDateTime
			,v.wCustWinLoss
			,v.wCompNo
			,v.wTranNo
		)
		,tCount
	AS (
		SELECT COUNT(*) AS wRecordCount
		FROM tResult
		)
	SELECT wAgentCode
		,wInDateTime AS wInDatetime
		,wOutDateTime AS wOutDatetime
		,wCustWinLoss AS wWinLoss
		,wCompNo
		,wRolling
		,wTranNo
		,wCapitalAmt
		,SUBSTRING(wMarkerRefno, 0, len(wMarkerRefno)) AS wMarkerRefno
		,SUBSTRING(wRemark, 0, len(wRemark)) AS wRemark
		,tCount.wRecordCount
	FROM tResult
		,tCount
	WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
	ORDER BY wRowNum;
END





GO
