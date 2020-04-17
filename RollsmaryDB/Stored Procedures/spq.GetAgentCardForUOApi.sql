SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentCardForUOApi]
	@pRowID Bigint,
	@pCardCodeIn varchar(14)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sAgentCardRID BIGINT
	DECLARE @sCardCodeIn VARCHAR(14)

	SELECT @sAgentCardRID=ac.RowID, @sCardCodeIn=ac.wCardCodeIn 
	FROM dbo.mAgentCard ac
	WHERE
		(ac.RowID = @pRowID OR ac.wCardCodeIn = @pCardCodeIn)
		AND ac.wStatus = 'A'

     ;WITH cteAllACCreditTran AS (
	--    SELECT
	-- 	  vacct.wCreditAmt,
	-- 	  vacct.wCardCodeIn,
	-- 	  vacct.wYear,
	-- 	  vacct.wMonth
	--    FROM arch.vwAgentCardCreditTran AS vacct
	--    WHERE wCardCodeIn = @sCardCodeIn
	--    UNION ALL
	   SELECT
		  eacct.wCreditAmt,
		  eacct.wCardCodeIn,
		  eacct.wYear,
		  eacct.wMonth
	   FROM dbo.eAgentCardCreditTran AS eacct
	   WHERE wCardCodeIn = @sCardCodeIn
	)
	SELECT
		ac.RowID, 
		ac.wAgentCodeIn, 
		ac.wMainCardCodeIn, 
		ac.wCardCodeIn, 
		ac.wCardNo, 
		ac.wCName_First, 
		ac.wCName_Last, 
		ac.wEName_First, 
		ac.wEName_Last, 
		ac.wBirthDay, 
		ac.wIdNo, 
		ac.wTelCountryCode, 
		ac.wTelNo, 
		ac.wCreditType, 
		ac.wCreditAmt, 
		ISNULL(cardcr.wCreditAmt,0) AS wTempCreditAmt,
		ac.wType, 
		ac.wStatus,
		a.wAgentCode, 
		aMain.wAgentCode AS wMainAgentCode, 
		acMain.wCardNo AS wMainCardNo
	FROM
		mAgentCard ac
	LEFT JOIN
		mAgent a ON a.wAgentCodeIn = ac.wAgentCodeIn
	LEFT JOIN
		mAgentCard acMain ON acMain.wCardCodeIn = ac.wMainCardCodeIn
	LEFT JOIN
		mAgent aMain ON aMain.wAgentCodeIn = acMain.wAgentCodeIn
	LEFT JOIN
		(SELECT TOP 1 * FROM cteAllACCreditTran /*WHERE wCardCodeIn=@sCardCodeIn*/
			ORDER BY wYear DESC, wMonth desc) AS cardcr ON cardcr.wCardCodeIn = ac.wCardCodeIn
	WHERE
		ac.RowID = @sAgentCardRID
	
END

GO
