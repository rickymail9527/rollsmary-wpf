SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPropsChipTran] (
    @pCompNo	  INT,
    @pCageCodeIn VARCHAR(14),
    @pDate	  DATE,
    @pShift	  CHAR(1),
    @pChipCode	  VARCHAR(10),
    @pCurrCode	  VARCHAR(3)
)
AS
BEGIN
	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(@pDate)

    ;WITH cteAllPropsChipTran AS
    (
	   SELECT
		  epct.RowID,
		  epct.wCompNo,
		  epct.wCageCodeIn,
		  epct.wType,
		  epct.wDate,
		  epct.wCurDateTime,
		  epct.wShift,
		  epct.wTranType,
		  epct.wChipCode,
		  epct.wCurrCode,
		  epct.wAmount,
		  epct.wRemark,
		  epct.wChipTranRid,
		  epct.wRollTranRid,
		  epct.wResponseStatus,
		  epct.wUpdBy,
		  epct.wUpdDt
	   FROM dbo.ePropsChipTran AS epct
	   UNION ALL
	   SELECT
		  vpct.RowID,
		  vpct.wCompNo,
		  vpct.wCageCodeIn,
		  vpct.wType,
		  vpct.wDate,
		  vpct.wCurDateTime,
		  vpct.wShift,
		  vpct.wTranType,
		  vpct.wChipCode,
		  vpct.wCurrCode,
		  vpct.wAmount,
		  vpct.wRemark,
		  vpct.wChipTranRid,
		  vpct.wRollTranRid,
		  vpct.wResponseStatus,
		  vpct.wUpdBy,
		  vpct.wUpdDt
	   FROM arch.vwPropsChipTran AS vpct WHERE @sUseArch = 'Y'
    )
    SELECT
	   etpct.RowID,
	   etpct.wCompNo,
	   etpct.wCageCodeIn,
	   mc.wCName AS wCageCName,
	   etpct.wType,
	   etpct.wDate,
	   etpct.wCurDateTime,
	   etpct.wShift,
	   etpct.wTranType,
	   etpct.wChipCode,
	   etpct.wCurrCode,
	   etpct.wAmount,
	   etpct.wRollTranRid,
	   etpct.wResponseStatus,
	   etpct.wRemark,
	   etpct.wUpdBy,
	   mu.wCName AS wUpdByCName,
	   etpct.wUpdDt
    FROM cteAllPropsChipTran etpct
    LEFT JOIN dbo.mCage mc ON mc.wCageCodeIn = etpct.wCageCodeIn
    LEFT JOIN dbo.mUsr mu ON mu.RowID = etpct.wUpdBy
    WHERE (   etpct.wCompNo = @pCompNo
		    OR @pCompNo = 0
		)
		AND (   etpct.wCageCodeIn = @pCageCodeIn
			   OR @pCageCodeIn = ''
		    )
		AND (   etpct.wDate = @pDate
			   OR @pDate IS NULL
		    )
		AND (   etpct.wShift = @pShift
			   OR @pShift = ' '
			   OR @pShift IS NULL
		    )
		AND (   etpct.wChipCode = @pChipCode
			   OR @pChipCode = ''
		    )
		AND (   etpct.wCurrCode = @pCurrCode
			   OR @pCurrCode = ''
		    )
    ORDER BY etpct.wCurDateTime DESC;
END;
GO
