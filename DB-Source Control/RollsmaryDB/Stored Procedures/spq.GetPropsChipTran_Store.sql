SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPropsChipTran_Store] (
/*
	exec [spq].[GetPropsChipTran_Store]  34000000010015
*/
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
		  epct.wEPlayType, --2019-02-19 OP#25666 Feature [SCM] 因聯盟E城後晨麗只有一隻籌碼(E城碼)玩好E投及電投所以要在道具碼管理中加入(遊戲類)方便分開2個不同的遊戲 ePropsChipTran add wPlayType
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
		  vpct.wEPlayType,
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
		   etpct.wEPlayType,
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
