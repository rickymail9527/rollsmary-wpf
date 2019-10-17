SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPlaceNotifyTranLst] (
/*
	版面:		場面管理->現金確認
	Remark:
	exec [spq].[GetPlaceNotifyTranLst] 10
*/
	@pCompNo BIGINT = 0
	)
AS
BEGIN
	SET NOCOUNT ON;

	;With cteAllRollTran AS
	(
		Select RowID, wCardCode, wStatus, wInDateTime from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wCardCode, wStatus, wInDateTime from dbo.eRollTran WITH (nolock)
	),
	cteAllPlaceNotifyTran AS (
		  SELECT epnt.RowID, epnt.wRollTranRID, epnt.wCompNo, epnt.wType, epnt.wAgentCodeIn, epnt.wDescrption, epnt.wAmount, epnt.wCurDateTime, epnt.wCreateBy,
		  epnt.wUpdDt, epnt.wConfirmBy, epnt.wConfirmDt FROM dbo.ePlaceNotifyTran AS epnt
		  UNION ALL
		  SELECT vpnt.RowID, vpnt.wRollTranRID, vpnt.wCompNo, vpnt.wType, vpnt.wAgentCodeIn, vpnt.wDescrption, vpnt.wAmount, vpnt.wCurDateTime, vpnt.wCreateBy,
		  vpnt.wUpdDt, vpnt.wConfirmBy, vpnt.wConfirmDt FROM arch.vwPlaceNotifyTran AS vpnt
	)
	SELECT epnt.RowID, epnt.wRollTranRID, ma.wCName, ma.wEName, ma.wAgentCode_Display + ISNULL(ert.wCardCode,'') AS wAgentCode_Display, epnt.wCompNo, epnt.wType, epnt.wAgentCodeIn, ert.wInDateTime, epnt.wDescrption, epnt.wAmount, epnt.wCurDateTime, epnt.wCreateBy, 
	mu.wCName AS wCreateCName, epnt.wUpdDt, epnt.wConfirmBy, epnt.wConfirmDt 
	FROM cteAllPlaceNotifyTran epnt
	INNER JOIN cteAllRollTran ert ON epnt.wRollTranRID = ert.RowID
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = epnt.wAgentCodeIn
	LEFT JOIN dbo.mUsr mu ON epnt.wCreateBy = mu.RowID
	WHERE epnt.wCompNo = @pCompNo
	AND ISNULL(epnt.wConfirmBy,'') = ''
	AND ert.wStatus = 'O'
	ORDER BY ert.wInDateTime DESC
END

GO
