CREATE PROCEDURE [spq].[GetVLineCageRollingDtl]
(

	--exec spq.GetVLineCageRollingDtl '10','201405',1000,1
	--exec GetVLineCageRollingDtl '10',''

	@pCompNo			AS int,
	@pYearMonth			AS varchar(6),  --201406
	@pPageSize			AS int = 0,
	@pPageNo			AS int = 1

)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @dYear AS varchar(4),
			@dMonth AS varchar(2);


	IF @pPageSize <=0 BEGIN
		SET @pPageSize = 0;
	END

	IF @pPageNo <=0 BEGIN
		SET @pPageNo = 1;
	END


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

	WITH cteView
	AS(
		SELECT  rtd.RowID,
				--a.wAgentCode,
				a.wAgentCode_Old as wAgentCode,
				rt.wInDateTime,rt.wOutDateTime,rt.wCustWinLoss,rtd.wCompNo,
				rtd.wRolling,rtd.wTranNo,rtdrCAP.wRollInput AS wCapitalAmt,a.wLineGrp,rtd.wYear, rtd.wMonth
		FROM    dbo.eRollTranDtl AS rtd LEFT OUTER JOIN
                dbo.eRollTran AS rt ON rtd.wTranNo = rt.wTranNo LEFT OUTER JOIN
                dbo.eRollTranDtlRatio AS rtdrCAP ON rtdrCAP.wReferRID = rtd.RowID AND rtdrCAP.wRollTypeCode = 'S' LEFT OUTER JOIN
                dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus = 'A'
	),tResult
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
				SELECT wIOURefNo + CASE WHEN isnull(wIOURefNo, '') = '' THEN '' ELSE ',' END
				FROM eRollTranDtl rtd3
				WHERE v.wTranNo = rtd3.wTranNo
				GROUP BY wIOURefNo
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
	--WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
	ORDER BY wRowNum
	OFFSET (@pPageNo-1)*@pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY;
END
