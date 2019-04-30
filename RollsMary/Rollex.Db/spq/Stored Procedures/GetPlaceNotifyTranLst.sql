CREATE PROCEDURE [spq].[GetPlaceNotifyTranLst] (
/*
	版面:		場面管理->客戶接待確認
	Remark:
	exec [spq].[GetPlaceNotifyTranLst] 0
*/

	@pCompNo BIGINT
	)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT epnt.RowID, wRollTranRID, ma.wCName, ma.wEName, ma.wAgentCode_Display + ISNULL(ert.wCardCode,'') AS wAgentCode_Display, epnt.wCompNo, epnt.wType, epnt.wAgentCodeIn, ert.wInDateTime, wDescrption, wAmount, wCurDateTime, wCreateBy, 
	mu.wCName AS wCreateCName, epnt.wUpdDt, wConfirmBy, wConfirmDt ,md.wFollowBy,md.wAgentType,mdUsr.wCName AS wFollowByCName
	FROM dbo.ePlaceNotifyTran epnt
	INNER JOIN dbo.eRollTran ert ON epnt.wRollTranRID = ert.RowID
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = epnt.wAgentCodeIn
	LEFT JOIN dbo.mUsr mu ON epnt.wCreateBy = mu.RowID
	LEFT JOIN dbo.eMDContactNotes AS md ON epnt.RowID = md.wPlaceNotifyTranRid
	LEFT JOIN dbo.mUsr AS mdUsr ON md.wFollowBy = mdUsr.RowID
	WHERE epnt.wCompNo = @pCompNo
	AND (ert.wStatus IN ( 'O' ,'C'))	-- eRollTran 離場後 wStatus = 'C'
	AND epnt.wType = 'M' --2017-07-04 R#34189,OP#7293 現金條件改用市場部條件輸入,wType = M表示市場部戶口
	AND ert.wInDateTime <= GETDATE()
	AND (ert.wOutDateTime IS NULL OR DATEADD(HOUR,2,ert.wOutDateTime)>= GETDATE()) ----2017-07-04 R#34189,OP#7293 現金條件改用市場部條件輸入,在開始入場時間和離場后兩個小時內才select出來
	ORDER BY ert.wInDateTime DESC
END



GO


