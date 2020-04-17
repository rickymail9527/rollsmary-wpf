SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetMthAccTypeUpDn]
(
@pFmAgCode		NVARCHAR(20),
@pToAgCode		NVARCHAR(20),
@pFmDate		DATETIME,
@pToDate		DATETIME,
@pStatus		VARCHAR(3), --Status: U=Update, D=Down, E=Extent
@pLineGrp 		nvarchar(10)
)
AS
BEGIN
	
	SELECT 
    	tra.RowID, tra.wDate, m.wAgentCode, m.wAgentCode_Display, tra.wAgentCodeIn, m.wCName AS wAgentName, tra.wStatus,
        wAccountTypeFm = CASE WHEN wAccountTypeFmNum IS NULL THEN wAccountTypeFm ELSE [dbo].[fnAcctTypeNumToText](wAccountTypeFmNum, 'TC') END,
        wAccountTypeTo = CASE WHEN wAccountTypeToNum IS NULL THEN wAccountTypeTo ELSE [dbo].[fnAcctTypeNumToText](wAccountTypeToNum, 'TC') END,
        wFmTypeDesc = luFm.wTitle,
        wToTypeDesc = luTo.wTitle,
		m.wSort1, m.wSort2, m.wSort3
	FROM 
    	eAgentAccountTypeTran tra 
	INNER JOIN 
    	mAgent m ON tra.wAgentCodeIn = m.wAgentCodeIn  
    LEFT JOIN
    	mLookUp luFm ON tra.wAccountTypeFm = luFm.wCode AND luFm.wType = 'AGENT_ACCT_TYPE' AND luFm.wUserLineGrp = @pLineGrp
    LEFT JOIN
    	mLookUp luTo ON tra.wAccountTypeTo = luTo.wCode AND luTo.wType = 'AGENT_ACCT_TYPE' AND luTo.wUserLineGrp = @pLineGrp
	WHERE (@pStatus = '' OR tra.wStatus= @pStatus) 
		AND (@pFmDate is null or tra.wDate >= @pFmDate)
		AND (@pToDate is null or tra.wDate <= @pToDate)
		AND (@pFmAgCode = '' or m.wAgentCode >= @pFmAgCode)
		AND (@pToAgCode = '' or m.wAgentCode <= @pToAgCode)
		AND (@pLineGrp = '' OR m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp)
	Order by m.wSort1, m.wSort2, m.wSort3, tra.wDate
END




GO
