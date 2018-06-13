SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPropsChipTran_Store] (
	@pRowID BIGINT
	)
AS
BEGIN
     WITH cteAllPropsChipTran AS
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
	   FROM arch.vwPropsChipTran AS vpct
     )
	SELECT etpct.RowID ,
           etpct.wCompNo ,
           etpct.wCageCodeIn ,
           etpct.wType ,
           etpct.wDate ,
           etpct.wCurDateTime ,
           etpct.wShift ,
           etpct.wTranType ,
           etpct.wChipCode ,
           etpct.wCurrCode ,
           etpct.wAmount ,
           etpct.wRemark ,
           etpct.wChipTranRid ,
           etpct.wRollTranRid ,
           etpct.wResponseStatus ,
           etpct.wUpdBy ,
           etpct.wUpdDt
	FROM cteAllPropsChipTran etpct
	WHERE etpct.RowID = @pRowID
END
GO
