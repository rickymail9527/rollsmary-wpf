SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetVLineRollingTranDtl]
(
/*
	exec [spq].[GetVLineRollingTranDtl] '1000280322', null, null, 1000,1
	exec [spq].[GetVLineRollingTranDtl] '', '2014-11-04', '2014-11-06',100
*/
	@pTranNo			AS nvarchar(10),
	@pFromDate			AS DATETIME2(7) = null,
	@pToDate			AS DATETIME2(7) = null,
	@pPageSize			AS int = 0,
	@pPageNo			AS int = 1
)
AS
BEGIN
	SET NOCOUNT ON; 
	IF @pPageSize <=0 BEGIN
		SET @pPageSize = 0;
	END

	IF @pPageNo <=0 BEGIN
		SET @pPageNo = 1;
	END

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFromDate)
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pFromDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;WITH cteAllRollTran AS
	(
		Select RowID, wTranNo, wAgentCodeIn from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID,wRolling,  wCompNo, wRollDateTime, wTranNo, wShift , wRemark, wIOURefNo from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID,wRolling,  wCompNo, wRollDateTime, wTranNo, wShift , wRemark, wIOURefNo from dbo.eRollTranDtl WITH (nolock)
	), cteView
	AS(


		SELECT	rtd.RowID, rtd.wCompNo,
				--a.wAgentCode,
				a.wAgentCode_Old as wAgentCode,
				rtd.wRollDateTime,a.wLineGrp,rtd.wTranNo,rtd.wRolling,
				rtd.wShift,rtd.wRemark,rtdi.wIOURefNo
		FROM    cteAllRollTranDtl AS rtd 
		        Left JOIN eRollTranDtlIOU rtdi ON rtd.RowID = rtdi.wReferRID
		LEFT OUTER JOIN
				cteAllRollTran AS rt ON rtd.wTranNo = rt.wTranNo LEFT OUTER JOIN
				dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus = 'A'
	),
    cteViewIOURefNo
	AS(
	     SELECT DISTINCT v.RowID,v.wCompNo,v.wAgentCode,v.wRollDateTime,v.wLineGrp,v.wTranNo,v.wRolling,v.wShift,v.wRemark, wIOURefNo = STUFF((SELECT ',' +  wIOURefNo
                                                                                                                               FROM cteView AS v2 WHERE v2.RowID = v.RowID
                                                                                                                               FOR XML PATH('')), 1, 1, '')
         FROM cteView AS v
		 
	),
	tResult AS(
		SELECT  ROW_NUMBER() OVER(ORDER BY v.wAgentCode,v.wRollDateTime) AS wRowNum,v.*
			FROM cteViewIOURefNo AS v
			WHERE v.wLineGrp = 'V' 
				AND (ISNULL(@pTranNo, '') = '' OR v.wTranNo= @pTranNo)
				AND (@pFromDate is null OR v.wRollDateTime >= @pFromDate)
				AND (@pToDate is null OR v.wRollDateTime <= DateAdd(MILLISECOND, -3, DateAdd(day, 1, @pToDate)) )
	),tCount AS(
		SELECT COUNT(*) AS wRecordCount FROM tResult
	)
	SELECT RowID, wAgentCode, wRolling,  wCompNo, wRollDateTime, wTranNo, wShift , wRemark, wIOURefNo,tCount.wRecordCount
		FROM tResult, tCount
		--WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
		ORDER BY wRowNum
		OFFSET (@pPageNo -1)*@pPageSize ROWS
		FETCH NEXT @pPageSize ROWS ONLY;
END
GO
