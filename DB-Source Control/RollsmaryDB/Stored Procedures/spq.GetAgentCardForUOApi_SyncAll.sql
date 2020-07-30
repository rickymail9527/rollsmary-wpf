SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentCardForUOApi_SyncAll]
AS
BEGIN
	SET NOCOUNT ON;

     ;WITH cteAllACCreditTran AS (
	   SELECT
		  ROW_NUMBER() OVER (PARTITION BY wCardCodeIn ORDER BY wYear DESC, wMonth DESC) AS Idx,
		  eacct.wCreditAmt,
		  eacct.wCardCodeIn
	   FROM dbo.eAgentCardCreditTran AS eacct
	   WHERE eacct.wCardCodeIn IS NOT NULL
	)
	SELECT
		ac.RowID, 
		ac.wAgentCodeIn, 
		ac.wMainCardCodeIn, 
		ac.wCardCodeIn, 
		ac.wCardNo, 
		--ac.wCName_First, 
		wCName_First = REPLICATE ('?', LEN(ac.wCName_First)),  
		ac.wCName_Last, 
		-- ac.wEName_First, 
		wEName_First = REPLICATE ('?', LEN(ac.wEName_First)), 
		ac.wEName_Last, 
		ac.wBirthDay, 
		--ac.wIdNo,
		wIdNo = '?', 
		ac.wTelCountryCode, 
		-- ac.wTelNo, 
		wTelNo = REPLICATE ('?', LEN(ac.wTelNo)), 
		ac.wCreditType, 
		ac.wCreditAmt, 
		ISNULL(cardcr.wCreditAmt,0) AS wTempCreditAmt,
		ac.wType, 
		ac.wStatus,
		a.wAgentCode, 
		aMain.wAgentCode AS wMainAgentCode, 
		acMain.wCardNo AS wMainCardNo,
		a.wCompNo AS wMainCompNo
	FROM
		mAgentCard ac
	LEFT JOIN
		mAgent a ON a.wAgentCodeIn = ac.wAgentCodeIn
	LEFT JOIN
		mAgentCard acMain ON acMain.wCardCodeIn = ac.wMainCardCodeIn
	LEFT JOIN
		mAgent aMain ON aMain.wAgentCodeIn = acMain.wAgentCodeIn
	LEFT JOIN
		cteAllACCreditTran AS cardcr 
		ON cardcr.wCardCodeIn = ac.wCardCodeIn
		AND cardcr.Idx = 1
	WHERE
		ISNULL(ac.wCardNo,'') <> '' AND a.wType IN ('AGENT','AUTH') AND a.wAgentCode_Old = 'AA9999'
	
END

GO
