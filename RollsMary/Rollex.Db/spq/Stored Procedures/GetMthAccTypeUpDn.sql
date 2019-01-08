CREATE PROCEDURE [spq].[GetMthAccTypeUpDn]
(
 /*copy from Rollex [dbo].[spqGetMthAccTypeUpDn]*/
 /*
 exec [spq].[GetMthAccTypeUpDn] @pFmAgCode=N'',@pToAgCode=N'',@pFmDate='2015-06-22 00:00:00',@pToDate='2015-06-23 00:00:00',@pStatus='',@pLineGrp=N''
 */
@pFmAgCode		NVARCHAR(20),
@pToAgCode		NVARCHAR(20),
@pFmDate		DATETIME,
@pToDate		DATETIME,
@pStatus		VARCHAR(3), --Status: U=Update, D=Down, E=Extent
@pLineGrp		NVARCHAR(10)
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
		AND (@pFmDate IS NULL OR tra.wDate >= @pFmDate)
		AND (@pToDate IS NULL OR tra.wDate <= @pToDate)
		AND (@pFmAgCode = '' OR m.wAgentCode >= @pFmAgCode)
		AND (@pToAgCode = '' OR m.wAgentCode <= @pToAgCode)
		AND (ISNULL(@pLineGrp,'') = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170502 R#30577 加上wLineGrp處理 (注意: 舊版[dbo].[spqGetMthAccTypeUpDn]沒有通過mAgent過濾wLineGrp)
	ORDER BY m.wSort1, m.wSort2, m.wSort3, tra.wDate
END