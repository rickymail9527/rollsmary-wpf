CREATE PROCEDURE [spq].[GetAgentCardApplication]
/*BTM Visa卡申請管理*/
	@pAgentCodeIn varchar(14),
	@pHolderName	nvarchar(40),
	@pStatus	varchar(1) = '',
	@pApplicationType varchar(1) = '',
	@pPageSize INT = 20,
	@pPageNum INT = 1
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteData
	AS (
		SELECT
			aca.RowID, 
			a.wAgentCode,
			a.wAgentCodeIn,
			a.wAgentCode_Display,
			a.wCName AS wAgentCName,
			aca.wCardNo,
			aca.wCardCodeIn,
			aca.wCName_Last,
			aca.wCName_First,
			aca.wEName_Last,
			aca.wEName_First,
			aca.wNameOnCard,
			aca.wBirthDay,
			aca.wIdNo,
			aca.wTelCountryCode,
			aca.wTelNo,
			aca.wCreditAmt,
			aca.wRemark,
			aca.wUpdBy,
			u.wCName AS wUpdCName,
			aca.wUpdDt,
			aca.wCurDateTime,
			aca.wApplicationType,
			aca.wStatus,
			aca.wCardCollection
		FROM
			dbo.eAgentCardApplication aca
		LEFT JOIN
			mAgent a ON a.wAgentCodeIn = aca.wAgentCodeIn
		LEFT JOIN
			mUsr u WITH (NOLOCK) ON aca.wUpdBy = u.RowID
		WHERE 
			(aca.wAgentCodeIn = @pAgentCodeIn or @pAgentCodeIn = '')
			AND (aca.wStatus = @pStatus OR @pStatus = '')
			AND (aca.wApplicationType = @pApplicationType OR @pApplicationType = '')
			AND (ISNULL(@pHolderName,'') = '' OR aca.wCName_Last + aca.wCName_First LIKE '%' + @pHolderName + '%')
		)
		,cteCnt
	AS (
		SELECT count(cd.RowID) AS wRecordCount
		FROM cteData cd
		)
	SELECT cd.*, wRecordCount
	FROM cteData cd
		,cteCnt cc
	ORDER BY wCurDateTime DESC, wAgentCode OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
	
END