SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetCustStayInfo]
(
	@pCompNo	INT,
	@pLineGrp	NVARCHAR(10) = null,
	@pAgentCodeIn varchar(14) = null,
	@pFromDate	DATETIME = NULL,
	@pToDate	DATETIME = NULL	

	-- exec spqGetCustStayInfo 10, '', '', '2015/1/1', '2015/5/4'
)
AS
BEGIN
 	--- temp getting CageCodeIn
	DECLARE @sCageCodeIn VARCHAR(14)

	SELECT TOP 1 @sCageCodeIn = mc.wCageCodeIn 
	FROM dbo.mCage mc
	WHERE mc.wCompNo = @pCompNo
	--------------------------------

	SELECT a.wAgentCode, a.wAgentCode_Display, ISNULL(c.wCName, '') as wCompName, ISNULL(t.wTableCName, '') as wTableCName, tbl1.wNumOfPeople, wlt.*, ISNULL(mc2.wCName, '') AS wCurrCodeName, tbl1.wChipCode
	, ISNULL(mc.wCName, '') AS wChipCodeName, tbl1.wTotRoll 
	FROM (	SELECT * FROM eCustWinLossTran 
			WHERE wRealEndTime IS NOT NULL
			AND wRealEndTime >= @pFromDate
			AND @pToDate >= wRealStartTime
			AND wCompNo = @pCompNo																																					
			AND wStatus = 'C') wlt
	INNER JOIN 
	(	SELECT rt.wAgentCodeIn, wlt2.wNumOfPeople, rt.wTranNo, rt.wChipCode, rt.wCurrCode, SUM(rd.wRolling) AS wTotRoll 
		FROM eRollTran rt 
		INNER JOIN eRollTranDtl rd 
		ON rt.wTranNo = rd.wTranNo 
		INNER JOIN (	SELECT wlt3.wRollTranNo, COUNT(*) as wNumOfPeople, wlt3.wCurrCode--, t.wTableCName
						FROM eCustWinLossTran wlt3 						
						WHERE wlt3.wRealEndTime IS NOT NULL
							AND wlt3.wRealEndTime >= @pFromDate
							AND @pToDate >= wlt3.wRealStartTime
							AND wlt3.wCompNo = @pCompNo
							AND wlt3.wStatus = 'C'
						GROUP BY wlt3.wRollTranNo, wlt3.wCurrCode
						) wlt2 
		ON wlt2.wRollTranNo = rt.wTranNo and rt.wCurrCode = wlt2.wCurrCode
		AND rt.wAgentCodeIn= (CASE WHEN @pAgentCodeIn = '' THEN rt.wAgentCodeIn ELSE @pAgentCodeIn END)
		WHERE ISNULL(rt.wShowType,'') in ('','BX','E')
		GROUP BY rt.wTranNo, rt.wAgentCodeIn, wlt2.wNumOfPeople, rt.wChipCode, rt.wCurrCode
	) tbl1 
	ON tbl1.wTranNo = wlt.wRollTranNo 
	and tbl1.wCurrCode = wlt.wCurrCode 	
	LEFT JOIN mTable t
	ON t.wTableCodeIn = wlt.wTableCodeIn
	LEFT JOIN mCompany c 
	ON c.wCompNo = wlt.wCompNo
	INNER JOIN mAgent a 
	ON a.wAgentCodeIn = tbl1.wAgentCodeIn
	LEFT JOIN mChip mc
	ON mc.wChipCode = tbl1.wChipCode
	and mc.wCompNo = wlt.wCompNo
	AND mc.wStatus = 'A'
	LEFT JOIN mCurrency mc2
	ON mc2.wCurrCode = tbl1.wCurrCode
	WHERE 
	(@pLineGrp = '' AND tbl1.wAgentCodeIn NOT IN (SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo, @sCageCodeIn))) 
	ORDER BY wlt.wRealStartTime
END



GO
