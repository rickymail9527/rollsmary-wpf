SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMthAccTypeUpDn]
(
 /*copy from Rollex [dbo].[spqGetMthAccTypeUpDn]*/
 /*
 2019-11-28 OP#34846,OP#32175,表dbo.eAgentAccountTypeTranV2加了wRecStatus字段,加上过滤wRecStatus = 'A'
 2019-12-24 OP#35598 FEATURE [新會籍] 會員每月升降表優化
 2020-01-20 OP#35598 FEATURE 會員每月升降表優化 Add升級場館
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
		  vaatt.wUpdDt,
		  vaatt.wAgentCodeIn,
		  vaatt.wStatus,
		  vaatt.wAccountTypeFmNum,
		  vaatt.wAccountTypeFm,
		  vaatt.wAccountTypeToNum,
		  vaatt.wAccountTypeTo,
		  vaatt.wUpdBy,
		  '' AS wRemark,
		  mc.wCName
	   FROM arch.vwAgentAccountTypeTran AS vaatt
	   LEFT JOIN dbo.mCompany mc ON mc.wCompNo = vaatt.wCompNo AND mc.wStatus = 'A'
	   WHERE @sUseArch = 'Y'
	   		AND (	@pStatus = ''
			   OR vaatt.wStatus = @pStatus
		    )
		    AND (   @pFmDate IS NULL
				  OR vaatt.wUpdDt >= @pFmDate
			   )
		    AND (   @pToDate IS NULL
				  OR vaatt.wUpdDt <= @pToDate
			   )
	   UNION ALL
	   SELECT
		  eaatt.RowID,
		  eaatt.wUpdDt,
		  eaatt.wAgentCodeIn,
		  eaatt.wStatus,
		  eaatt.wAccountTypeFmNum,
		  eaatt.wAccountTypeFm,
		  eaatt.wAccountTypeToNum,
		  eaatt.wAccountTypeTo,
		  eaatt.wUpdBy,
		  '' AS wRemark,
		  mc.wCName
	   FROM dbo.eAgentAccountTypeTran AS eaatt
	   LEFT JOIN dbo.mCompany mc ON mc.wCompNo = eaatt.wCompNo AND mc.wStatus = 'A'
	   WHERE (	@pStatus = ''
			   OR eaatt.wStatus = @pStatus
		    )
		    AND (   @pFmDate IS NULL
				  OR eaatt.wUpdDt >= @pFmDate
			   )
		    AND (   @pToDate IS NULL
				  OR eaatt.wUpdDt <= @pToDate
			   )
		UNION
		SELECT
		  eaattv2.RowID,
		  eaattv2.wUpdDt,
		  eaattv2.wAgentCodeIn,
		  eaattv2.wStatus,
		  NULL AS wAccountTypeFmNum,
		  eaattv2.wAccountTypeFm,
		  NULL ASwAccountTypeToNum,
		  eaattv2.wAccountTypeTo,
		  eaattv2.wUpdBy,
		  eaattv2.wRemark,
		  mcg.wCName
	   FROM dbo.eAgentAccountTypeTranV2 AS eaattv2
	   LEFT JOIN dbo.mCage mcg ON mcg.wCompNo = eaattv2.wUpdCompNo 
	                           AND mcg.wCageCodeIn = eaattv2.wUpdCageCodeIn
							   AND mcg.wStatus = 'A'
	   WHERE (	@pStatus = ''
			   OR eaattv2.wStatus = @pStatus
		    )
		    AND (   @pFmDate IS NULL
				  OR eaattv2.wUpdDt >= @pFmDate
			   )
		    AND (   @pToDate IS NULL
				  OR eaattv2.wUpdDt <= @pToDate
			   )
			AND eaattv2.wRecStatus = 'A' --2019-11-28 加上过滤wRecStatus = 'A'
	)
	SELECT 
    	tra.RowID, tra.wUpdDt, m.wAgentCode, m.wAgentCode_Display, tra.wAgentCodeIn, m.wCName AS wAgentName, tra.wStatus,
        wAccountTypeFm = CASE WHEN wAccountTypeFmNum IS NULL THEN wAccountTypeFm ELSE [dbo].[fnAcctTypeNumToText](wAccountTypeFmNum, 'TC') END,
        wAccountTypeTo = CASE WHEN wAccountTypeToNum IS NULL THEN wAccountTypeTo ELSE [dbo].[fnAcctTypeNumToText](wAccountTypeToNum, 'TC') END,
        wFmTypeDesc = luFm.wTitle,
        wToTypeDesc = luTo.wTitle,
		ISNULL(mu.wCName,'')+'/'+mu.wUsrId AS wUpdBy_name,  --經手人
		tra.wRemark,   --升級註解
		tra.wCName,     --升級場館
		m.wSort1, m.wSort2, m.wSort3
	FROM 
    	cteAllAATT tra 
	INNER JOIN 
    	dbo.mAgent m ON tra.wAgentCodeIn = m.wAgentCodeIn  
    LEFT JOIN
    	dbo.mLookUp luFm ON tra.wAccountTypeFm = luFm.wCode AND luFm.wType = 'AGENT_ACCT_TYPE' AND luFm.wUserLineGrp = @pLineGrp
    LEFT JOIN
    	dbo.mLookUp luTo ON tra.wAccountTypeTo = luTo.wCode AND luTo.wType = 'AGENT_ACCT_TYPE' AND luTo.wUserLineGrp = @pLineGrp
	LEFT JOIN 
	    dbo.mUsr mu ON mu.RowID = tra.wUpdBy
	WHERE (@pStatus = '' OR tra.wStatus= @pStatus) 
		AND (@pFmDate IS NULL OR tra.wUpdDt >= @pFmDate)
		AND (@pToDate IS NULL OR tra.wUpdDt <= @pToDate)
		AND (@pFmAgCode = '' OR m.wAgentCode >= @pFmAgCode)
		AND (@pToAgCode = '' OR m.wAgentCode <= @pToAgCode)
		AND (ISNULL(@pLineGrp,'') = '' OR  m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170502 R#30577 加上wLineGrp處理 (注意: 舊版[dbo].[spqGetMthAccTypeUpDn]沒有通過mAgent過濾wLineGrp)
	    AND (m.wStatus='A' OR (@pIncludeInactiveAccount='Y' AND m.wStatus <> 'T'))
	ORDER BY m.wSort1, m.wSort2, m.wSort3, tra.wUpdDt
END
GO
