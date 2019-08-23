SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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

	SET @dYear = SUBSTRING(@pYearMonth,1,4)
	SET @dMonth = SUBSTRING(@pYearMonth,5,2)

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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMonth, '01'))
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@pYearMonth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;WITH cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wInDateTime, wOutDateTime, wCustWinLoss from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wInDateTime, wOutDateTime, wCustWinLoss from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wRolling, wCompNo, wYear, wMonth, wRemark, wIOURefNo from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wRolling, wCompNo, wYear, wMonth, wRemark, wIOURefNo from dbo.eRollTranDtl WITH (nolock)
	), 
	cteAllRollTranDtlWithIOURefNo AS
	(
	   Select rtd.RowID, rtd.wTranNo, rtd.wRolling, rtd.wCompNo, rtd.wYear, rtd.wMonth, rtd.wRemark, rtdi.wIOURefNo 
		from cteAllRollTranDtl rtd WITH (nolock)
		Left JOIN eRollTranDtlIOU rtdi ON rtd.RowID = rtdi.wReferRID
	),
	cteAllRollTranDtlWithIOURefNoV2 AS
	(
	    SELECT DISTINCT rtd.RowID, rtd.wTranNo, rtd.wRolling, rtd.wCompNo, rtd.wYear, rtd.wMonth, rtd.wRemark, 
		wIOURefNo = STUFF((SELECT ',' +  wIOURefNo
                          FROM cteAllRollTranDtlWithIOURefNo AS rtd2 WHERE rtd2.RowID = rtd.RowID
                          FOR XML PATH('')), 1, 1, '')
		FROM cteAllRollTranDtlWithIOURefNo AS rtd
	),	
	cteAllRollTranDtlRatio AS (
		SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput FROM dbo.eRollTranDtlRatio AS ertdr
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
	), cteView
	AS(
		SELECT  rtd.RowID,
				--a.wAgentCode,
				a.wAgentCode_Old as wAgentCode,
				rt.wInDateTime,rt.wOutDateTime,rt.wCustWinLoss,rtd.wCompNo,
				rtd.wRolling,rtd.wTranNo,rtdrCAP.wRollInput AS wCapitalAmt,a.wLineGrp,rtd.wYear, rtd.wMonth
		FROM    cteAllRollTranDtlWithIOURefNoV2 AS rtd LEFT OUTER JOIN
                cteAllRollTran AS rt ON rtd.wTranNo = rt.wTranNo LEFT OUTER JOIN
                cteAllRollTranDtlRatio AS rtdrCAP ON rtdrCAP.wReferRID = rtd.RowID AND rtdrCAP.wRollTypeCode = 'S' LEFT OUTER JOIN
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
				FROM cteAllRollTranDtl rtd2
				WHERE v.wTranNo = rtd2.wTranNo
				GROUP BY wRemark
				FOR XML PATH('')
				) AS wRemark
			,(
				SELECT wIOURefNo + CASE WHEN isnull(wIOURefNo, '') = '' THEN '' ELSE ',' END
				FROM cteAllRollTranDtl rtd3
				WHERE v.wTranNo = rtd3.wTranNo
				GROUP BY wIOURefNo
				FOR XML PATH('')
				) AS wMarkerRefno
		FROM cteView AS v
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
GO
