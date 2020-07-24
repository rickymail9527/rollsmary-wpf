SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
    場面 > 賭場上下數佔成設定
*/
CREATE PROCEDURE [spq].[GetCompWinLossTranRatio] (
    @pType	VARCHAR(50) = '',
    @pCode	VARCHAR(30) = '',
    @pYearMth	VARCHAR(6)  = '',
    @pPageSize INT		  = 20,
    @pPageNum	INT		  = 1
)
AS
BEGIN
    SET NOCOUNT ON;

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

    ;WITH cteAllCompWinLossTranRatio AS (
		SELECT RowID, wType, wCode, wRatio, wYearMth, wStatus, wUpdBy, wUpdDt
		FROM dbo.eCompWinLossTranRatio AS ecwltr WITH (nolock)
		--UNION ALL
		--SELECT RowID, wType, wCode, wRatio, wYearMth, wStatus, wUpdBy, wUpdDt
		--FROM arch.vwCompWinLossTranRatio AS vcwltr WITH (nolock) WHERE @sUseArch = 'Y'
	), tResult AS
    (
	   SELECT
		  ecwltr.RowID,
		  ecwltr.wType,
		  ecwltr.wCode,
		  CAST(CASE WHEN ecwltr.wType = 'LOCATIONGRP' THEN mlu.wTitle ELSE mc.wCName END AS NVARCHAR(30)) AS wCodeName,
		  ecwltr.wRatio,
		  ecwltr.wYearMth,
		  ecwltr.wStatus,
		  p.wCName AS wUpdCName,
		  ecwltr.wUpdBy,
		  ecwltr.wUpdDt
	   FROM cteAllCompWinLossTranRatio AS ecwltr
	   LEFT JOIN dbo.mUsr AS p ON p.RowID = ecwltr.wUpdBy
	   LEFT JOIN dbo.mCompany AS mc ON CAST(mc.wCompNo AS VARCHAR(50)) = ecwltr.wCode AND ecwltr.wType = 'COMP'
	   LEFT JOIN dbo.mLookUp AS mlu ON mlu.wCode = ecwltr.wCode AND mlu.wType = 'COUNTRY' AND ecwltr.wType = 'LOCATIONGRP'
	   WHERE (@pCode = '' OR @pCode = '0' OR @pCode = ecwltr.wCode) 
	   			AND (@pType = '' OR @pType = ecwltr.wType)
				AND (@pYearMth = '' OR @pYearMth = ecwltr.wYearMth)
	   AND ecwltr.wStatus = 'A'
    ),
	    tCount AS
    (
	   SELECT wRecordCount = COUNT(*)FROM tResult
    )
    SELECT
	   tResult.*,
	   wRecordCount
    FROM tResult,
	    tCount
    ORDER BY tResult.wCode OFFSET @pPageSize * (@pPageNum - 1) ROWS FETCH NEXT @pPageSize ROWS ONLY;
END;

GO
