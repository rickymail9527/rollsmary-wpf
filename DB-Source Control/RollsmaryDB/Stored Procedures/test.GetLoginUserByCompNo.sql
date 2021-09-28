SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetLoginUserByCompNo](
/*
	版面:
	Remark:根據 @pCompNo 獲取當天登錄的用戶  Task #35629 RollsMary auto refresh 
	[spq].[GetLoginUserByCompNo]10 
*/
	@pCompNo  INT  = 10

)
AS
BEGIN
	DECLARE
	@sDbName AS 		VARCHAR(100),
	@sSql AS			NVARCHAR(MAX)
    
	SELECT @sDbName = db_name();

	SET NOCOUNT ON;

	--SELECT wUserRID, wCompNo, MAX(wDateTime) AS wLstLogin,wMacAddress AS wDeviceUID
	--FROM dbo.eUserEnquiryLog 
	--	WHERE wDateTime >= DATEADD(DAY,-1,CAST(dbo.fnUTC8Now() AS DATE))
	--	AND wAction = 'Login'
	--	AND wPage = 'PitPad:/Login'
	--	AND wCompNo = @pCompNo
	--	GROUP BY wUserRID,wMacAddress,wCompNo

	--UNION ALL

	--SELECT wUserRID, wCompNo, MAX(wDateTime) AS wLstLogin,'' AS wDeviceUID
	--FROM dbo.eUserEnquiryLog 
	--	WHERE wDateTime >= DATEADD(DAY,-1,CAST(dbo.fnUTC8Now() AS DATE))
	--	AND wAction = 'Login'
	--	AND wPage <> 'PitPad:/Login'
	--	AND wCompNo = @pCompNo
	--	GROUP BY wUserRID,wCompNo

	--;WITH cteUserEnquiryLog AS (
	--	SELECT RowID, wUserRID, wCompNo, wDateTime AS wLstLogin, CASE WHEN wPage <> 'PitPad:/Login' THEN '' ELSE wMacAddress END AS wDeviceUID FROM [RollsMary_Sync].dbo.eUserEnquiryLog AS euel WITH(INDEX(PI_eUserEnquiryLog02))
	--	WHERE wDateTime >= DATEADD(DAY,-1,CAST(dbo.fnUTC8Now() AS DATE))
	--		AND wAction = 'Login'
	--		AND wCompNo = @pCompNo		
	--)
	--SELECT 
	--	c.wUserRID, 
	--	c.wCompNo, 
	--	MAX(c.wLstLogin) AS wLstLogin, 
	--	c.wDeviceUID 
	--FROM cteUserEnquiryLog c
	--GROUP BY c.wUserRID,c.wDeviceUID,c.wCompNo

	SET @sSql = '
	Declare @sCompNo int = ''' + CONVERT(NVARCHAR(MAX),@pCompNo) + ''''	+ '

	;WITH cteUserEnquiryLog AS (
		SELECT RowID, wUserRID, wCompNo, wDateTime AS wLstLogin, wMacAddress AS wDeviceUID FROM ' + @sDbName + '_Sync.dbo.eUserEnquiryLog AS euel WITH(INDEX(PI_eUserEnquiryLog02))
		WHERE wDateTime >= DATEADD(DAY,-1,CAST(dbo.fnUTC8Now() AS DATE))
			AND wAction = ''Login''
			AND wPage = ''PitPad:/Login''
			AND wCompNo = @sCompNo		
	)
	SELECT 
		c.wUserRID, 
		c.wCompNo, 
		MAX(c.wLstLogin) AS wLstLogin, 
		c.wDeviceUID 
	FROM cteUserEnquiryLog c
	GROUP BY c.wUserRID,c.wDeviceUID,c.wCompNo
	'
	
	EXEC (@sSql)
	
		--SELECT RowID,wCompNo,wCageCodeIn,wUsrId,wLstLogin
		--	FROM dbo.mUsr
		--WHERE	wLstLogin >= DATEADD(DAY,-1,CAST(dbo.fnUTC8Now() AS date))
		--		AND wStatus = 'ACTIVE'
		--		--AND wCompNo = @pCompNo
		--		AND ISNULL(wTerminationDate, '2099-12-31') >= dbo.fnUTC8Now() 
		--		AND wFailCnt < 99
		--ORDER BY wLstLogin DESC



END

GO
