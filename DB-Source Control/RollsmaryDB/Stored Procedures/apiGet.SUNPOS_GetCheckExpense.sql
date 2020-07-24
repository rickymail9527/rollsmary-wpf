SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
Create PROCEDURE  [apiGet].[SUNPOS_GetCheckExpense]
(	
	-- exec [apiGet].[GetBTMCheckExpense] '99000000010299'

	@pRequestID		bigint		
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sRtn TABLE(  
	wProcessID varchar(50),
	wQueryStr NVARCHAR(MAX) )

	INSERT INTO @sRtn	
	SELECT 'RESPONSE_ERROR' AS wProcessID, NULL AS wQueryStr FROM dbo.eApiAuthTran eaat WHERE eaat.RowID = @pRequestID AND eaat.wType != 'BTM' AND eaat.wProcessType != 'QR_EXPENSE'
	IF EXISTS (SELECT 1 FROM @sRtn sr)
	BEGIN
		SELECT sr.wProcessID,
               sr.wQueryStr 
		FROM @sRtn sr
		RETURN
	END

	INSERT INTO @sRtn
	SELECT eaatd.wProcessID, requestDtl.wQueryStr
	FROM
		(SELECT TOP(1) wProcessID, eaatd.wRefRowID
		FROM dbo.eApiAuthTranDtl AS eaatd 	
		WHERE wRefRowID=@pRequestID  
		AND eaatd.wProcessID IN ('RESPONSE_SUCCESS','RESPONSE_ERROR','REQUEST_CHECKING','RESPONSE_FAIL')
		ORDER BY eaatd.wStartDateTime DESC) eaatd
	LEFT JOIN
		dbo.eApiAuthTranDtl requestDtl
	ON 
		eaatd.wRefRowID = requestDtl.wRefRowID
	WHERE
		requestDtl.wProcessID = 'REQUEST';

	--如果未有動作當檢查中
	IF EXISTS (SELECT 1 FROM @sRtn sr)
	BEGIN
		SELECT sr.wProcessID,
               sr.wQueryStr 
		FROM @sRtn sr
	END
	ELSE 
	BEGIN
		SELECT wProcessID = 'REQUEST_CHECKING', requestDtl.wQueryStr
		FROM
			dbo.eApiAuthTranDtl requestDtl	
		WHERE
			requestDtl.wRefRowID = @pRequestID
			AND 
			requestDtl.wProcessID = 'REQUEST';
    END 


END



GO
