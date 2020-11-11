CREATE PROCEDURE [spq].[GetLoginUserByCompNo](
/*
	版面:
	Remark:根據 @pCompNo 獲取當天登錄的用戶  Task #35629 RollsMary auto refresh 
	[spq].[GetLoginUserByCompNo]10 
*/
	@pCompNo  INT  = 10

)
AS
BEGIN
	SET NOCOUNT ON;
	
	
		SELECT RowID ,wCompNo,wCageCodeIn,wUsrId,wLstLogin
			FROM dbo.mUsr
		WHERE	wLstLogin >= DATEADD(DAY,-1,CAST(dbo.fnUTC8Now() AS date))
				AND wStatus = 'ACTIVE'
				AND wCompNo = @pCompNo
				AND ISNULL(wTerminationDate, '2099-12-31') >= dbo.fnUTC8Now() 
				AND wFailCnt < 99
		ORDER BY wLstLogin DESC



END


GO


