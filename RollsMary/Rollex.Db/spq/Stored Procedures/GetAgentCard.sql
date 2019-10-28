CREATE PROCEDURE [spq].[GetAgentCard]
/*
	版面： 會員卡管理 & BTM Visa卡管理
	EXEC [spq].[GetAgentCard] '','','A','UO', '',20,1
*/
	@pAgentCodeIn varchar(14),
	@pHolderName	nvarchar(40),
	@pStatus	varchar(1) = 'A',
	@pCardGroup varchar(10) = 'UO',
	@pLineGrp VARCHAR(50) = '',--R#30577 加上LineGrp處理
	@pPageSize INT = 20,
	@pPageNum INT = 1
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteData
	AS (
		SELECT
			ac.RowID, 
			a.wAgentCode,
			a.wAgentCodeIn,
			a.wAgentCode_Display,
			a.wCName AS wAgentCName,
			ac.wCardNo,
			ac.wCardCodeIn,
			ac.wCName_Last,
			ac.wCName_First,
			ac.wEName_Last,
			ac.wEName_First,
			ac.wBirthDay,
			ac.wType,
			ac.wIdNo,
			ac.wTelCountryCode,
			ac.wTelNo,
			ac.wCreditAmt,
			ISNULL((SELECT TOP 1 wCreditAmt FROM eAgentCardCreditTran WHERE wCardCodeIn = ac.wCardCodeIn ORDER BY (wYear + wMonth) DESC),0) AS wTempCreditAmt,
			(SELECT TOP 1 wBal FROM eAgentCardCashTran WHERE wCardCodeIn = ac.wCardCodeIn ORDER BY wCurDateTime DESC) AS wCashBal,
			ac.wCreditType,
			ac.wExpireDate,
			ac.wRemark,
			ac.wUpdBy,
			u.wCName AS wUpdCName,
			ac.wUpdDt
		FROM
			mAgentCard ac
		LEFT JOIN
			mAgent a ON a.wAgentCodeIn = ac.wAgentCodeIn
		LEFT JOIN
			mLookup lu WITH (NOLOCK) ON lu.wType = 'CardType' AND lu.wCode = ac.wType
		LEFT JOIN
			mUsr u WITH (NOLOCK) ON ac.wUpdBy = u.RowID
		WHERE 
			(ac.wAgentCodeIn = @pAgentCodeIn or @pAgentCodeIn = '')
			AND ac.wStatus = @pStatus
			AND (@pLineGrp = '' OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp) --R#30577 加上LineGrp處理
			AND (ISNULL(@pHolderName,'') = '' OR ac.wCName_Last + ac.wCName_First LIKE '%' + @pHolderName + '%')
			AND ac.wCardGroup = ISNULL(@pCardGroup, 'UO')
		)
		,cteCnt
	AS (
		SELECT count(cd.RowID) AS wRecordCount
		FROM cteData cd
		)
	SELECT cd.*, wRecordCount
	FROM cteData cd
		,cteCnt cc
	ORDER BY wAgentCode OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
	
END