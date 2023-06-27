SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [eli].[spqGetEliteMarkerInfo] 
	@pEliteCodeIn nvarchar(20) = '', -- '' = all
	@pCardNum nvarchar(64) = '',
	@pCName nvarchar(50) = '',
	@pEName nvarchar(50) = '',
	@pID nvarchar(25) = '',
	@pPhone nvarchar(50) = '',
	@pErrMessage nvarchar(2000) output
AS 
SET NOCOUNT ON 
SET XACT_ABORT ON  

DECLARE @vStoredProcedure nvarchar(max) 
DECLARE @vDBName AS nvarchar(50)
DECLARE @v AS nvarchar(50)
		
BEGIN TRY    
	IF (NOT EXISTS (SELECT name 
		FROM master.dbo.sysdatabases 
		WHERE name = 'EliteCard'))
	BEGIN
		SET @pErrMessage = 'Invalid Database Name'
		return -1
	END
	
	SELECT a.wAgentCode, IsNull(ROW_NUMBER() OVER (ORDER BY  c.wEliteCodeIn), '') AS RowID, c.wEliteCodeIn, SUM(ISNULL(e.wAmount,0) - ISNULL(e.wTotSetAmt,0)) as wAmount, 
			MAX(t.wMarkerGranted) as wEliteMarkerGranted, @pCName as wCName, @pCardNum as wCardNum
	FROM (SELECT wEliteCodeIn AS wEliteCodeIn, wMarkerGranted 
			FROM  [EliteCard].[dbo].[vwEliteCustInfo] 
			WHERE	(wEliteCodeIn = @pEliteCodeIn OR @pEliteCodeIn = '')
					AND( (wCardNum = @pCardNum OR @pCardNum = '')
						OR (CHARINDEX(@pCName, wCName) > 0 OR @pCName = '')
						OR (CHARINDEX(@pEName, wEName) > 0 OR @pEName = '')
						OR (CHARINDEX(@pID, wID) > 0 OR @pID = '')
						OR (CHARINDEX(@pPhone, wPhone) > 0 OR @pPhone = ''))				
	) t
	LEFT JOIN
	eIOUTran e 
	LEFT JOIN
	mCustomer c 
	LEFT JOIN
	mAgent a
	ON c.wAgentCodeIn = a.wAgentCodeIn
	ON e.wEliteCodeIn = c.wEliteCodeIn
	ON t.wEliteCodeIn = e.wEliteCodeIn	
	WHERE
        e.wTranType IN ('SO','IO','CIO','PO') 
		AND e.wStatus = 'O'
	GROUP BY c.wEliteCodeIn, c.wAgentCodeIn, a.wAgentCode

    SET @pErrMessage = 'OK'
    
    RETURN 0  
END TRY
BEGIN CATCH         
    set @pErrMessage = error_message()
    RETURN -1
END CATCH





GO
