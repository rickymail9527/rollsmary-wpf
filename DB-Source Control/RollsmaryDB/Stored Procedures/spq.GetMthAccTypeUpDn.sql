SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMthAccTypeUpDn]
(
 /*copy from Rollex [dbo].[spqGetMthAccTypeUpDn]*/
 /*
 2019-11-28 OP#34846,OP#32175,表dbo.eAgentAccountTypeTranV2加了wRecStatus字段,加上过滤wRecStatus = 'A'
 exec [spq].[GetMthAccTypeUpDn] @pFmAgCode=N'',@pToAgCode=N'',@pFmDate='2015-06-22 00:00:00',@pToDate='2015-06-23 00:00:00',@pStatus='',@pLineGrp=N'',@pIncludeInactiveAccount = 'N'
 */
@pFmAgCode		NVARCHAR(20),
@pToAgCode		NVARCHAR(20),
@pFmDate		DATETIME,
@pToDate		DATETIME,
@pStatus		VARCHAR(3), --Status: U=Update, D=Down, E=Extent
@pLineGrp		NVARCHAR(10),
@pIncludeInactiveAccount AS			VARCHAR(1)
)
AS
BEGIN
	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(@pFmDate)
	
	;WITH cteAllAATT AS (
	   SELECT
		  vaatt.RowID,
		  vaatt.wDate,
		  vaatt.wAgentCodeIn,
		  vaatt.wStatus,
		  vaatt.wAccountTypeFmNum,
		  vaatt.wAccountTypeFm,
		  vaatt.wAccountTypeToNum,
		  vaatt.wAccountTypeTo
	   FROM arch.vwAgentAccountTypeTran AS vaatt
	   WHERE @sUseArch = 'Y'
	   		AND (	@pStatus = ''
			   OR vaatt.wStatus = @pStatus
		    )
		    AND (   @pFmDate IS NULL
				  OR vaatt.wDate >= @pFmDate
			   )
		    AND (   @pToDate IS NULL
				  OR vaatt.wDate <= @pToDate
			   )
	   UNION ALL
	   SELECT
		  eaatt.RowID,
		  eaatt.wDate,
		  eaatt.wAgentCodeIn,
		  eaatt.wStatus,
		  eaatt.wAccountTypeFmNum,
		  eaatt.wAccountTypeFm,
		  eaatt.wAccountTypeToNum,
		  eaatt.wAccountTypeTo
	   FROM dbo.eAgentAccountTypeTran AS eaatt
	   WHERE (	@pStatus = ''
			   OR eaatt.wStatus = @pStatus
		    )
		    AND (   @pFmDate IS NULL
				  OR eaatt.wDate >= @pFmDate
			   )
		    AND (   @pToDate IS NULL
				  OR eaatt.wDate <= @pToDate
			   )
		UNION
		SELECT
		  eaattv2.RowID,
		  eaattv2.wDate,
		  eaattv2.wAgentCodeIn,
		  eaattv2.wStatus,
		  NULL AS wAccountTypeFmNum,
		  eaattv2.wAccountTypeFm,
		  NULL ASwAccountTypeToNum,
		  eaattv2.wAccountTypeTo
	   FROM dbo.eAgentAccountTypeTranV2 AS eaattv2
	   WHERE (	@pStatus = ''
			   OR eaattv2.wStatus = @pStatus
		    )
		    AND (   @pFmDate IS NULL
				  OR eaattv2.wDate >= @pFmDate
			   )
		    AND (   @pToDate IS NULL
				  OR eaattv2.wDate <= @pToDate
			   )
			AND eaattv2.wRecStatus = 'A' --2019-11-28 加上过滤wRecStatus = 'A'
	)
	SELECT 
    	tra.RowID, tra.wDate, m.wAgentCode, m.wAgentCode_Display, tra.wAgentCodeIn, m.wCName AS wAgentName, tra.wStatus,
        wAccountTypeFm = CASE WHEN wAccountTypeFmNum IS NULL THEN wAccountTypeFm ELSE [dbo].[fnAcctTypeNumToText](wAccountTypeFmNum, 'TC') END,
        wAccountTypeTo = CASE WHEN wAccountTypeToNum IS NULL THEN wAccountTypeTo ELSE [dbo].[fnAcctTypeNumToText](wAccountTypeToNum, 'TC') END,
        wFmTypeDesc = luFm.wTitle,
        wToTypeDesc = luTo.wTitle,
		m.wSort1, m.wSort2, m.wSort3
	FROM 
    	cteAllAATT tra 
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
	    AND (m.wStatus='A' OR @pIncludeInactiveAccount='Y')
	ORDER BY m.wSort1, m.wSort2, m.wSort3, tra.wDate
END
GO
