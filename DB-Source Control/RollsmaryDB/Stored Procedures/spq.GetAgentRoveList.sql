SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--exec [spq].[GetAgentRoveList] '1000010180', 'AA1','','',0,'','','','20151001','20151201','20151001','',1,20
CREATE PROCEDURE [spq].[GetAgentRoveList]
	@pAgentCodeIn	AS varchar(14) = NULL,
	@pAgentCode		AS nvarchar(20),	
	@pTel			AS nvarchar(150),
	@pCName			AS nvarchar(30),
	@pCompNo			AS int,
	@pCageCodeIn	AS varchar(14), --Modify by Ivan Tsang 2017/02/20
	@pStatus			AS char(1),
	@pBeginCreateDate   AS datetime,
	@pEndCreateDate		AS datetime,
	@pBeginBirthDate    AS datetime,
	@pEndBirthDate		AS datetime,

	@pSort			AS varchar(20),
	@pPageNum		AS int,
	@pPageSize		AS int
AS
	--string pAgentCodeIn, string pAgentCode, string pTel, string pCName

	SET NOCOUNT ON;
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');
	SET @pAgentCode = ISNULL(@pAgentCode, '');
	SET @pTel = ISNULL(@pTel,'');
	SET @pCName = ISNULL(@pCName,'');
	SET @pStatus = ISNULL(@pStatus,'');

	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	IF @pPageSize <= 0
		SET @pPageSize = 0;
	WITH cteData
	AS (
		SELECT  a.RowID, a.wCompNo, co.wCName AS wCompCName, a.wAgentCode,a.wAgentCodeIn,wCName = a.wCLastName + a.wCFirstName,
				a.wSex,a.wTel,a.wStatus,a.wCLastName,a.wCFirstName, cg.wCageCodeIn, cg.wCName AS wCageCName
		FROM    dbo.mAgentRove AS a LEFT OUTER JOIN
				dbo.mCompany AS co WITH (NOLOCK) ON a.wCompNo = co.wCompNo LEFT OUTER JOIN
				dbo.mCage AS cg WITH (NOLOCK) ON a.wCageCodeIn = cg.wCageCodeIn --Mod by Ivan Tsang 2017/02/20
		WHERE (@pAgentCodeIn = '' OR wAgentCodeIn = @pAgentCodeIn) AND
		      (@pAgentCode = '' OR wAgentCode = @pAgentCode) AND 
		      (@pTel = '' OR a.wTel LIKE '%' + @pTel + '%') AND 
			  (@pCName = '' OR a.wCLastName + a.wCFirstName LIKE '%' + @pCName + '%')  AND 
			  (@pCompNo IS NULL OR @pCompNo=0 OR co.wCompNo = @pCompNo ) AND 
			  (ISNULL(@pCageCodeIn,'') ='' OR cg.wCageCodeIn = @pCageCodeIn) AND --Mod by Ivan Tsang 2017/02/20
			  (ISNULL(@pStatus,CHAR(0)) = CHAR(0) OR a.wStatus = @pStatus) AND
			  ((@pBeginCreateDate IS NULL OR wCreateDate >= @pBeginCreateDate) AND (@pEndCreateDate IS NULL OR wCreateDate <= @pEndCreateDate )) AND
			  ((@pBeginBirthDate IS NULL OR wBirthDate >= @pBeginBirthDate ) AND (@pEndBirthDate IS NULL OR wBirthDate <= @pEndBirthDate))
		)
		,cteCnt
	AS (
		SELECT count(cd.RowID) AS wRecordCount 
		FROM cteData cd
	)
	SELECT *
		FROM cteData cd
			    ,cteCnt cc
		ORDER BY wAgentCode OFFSET @pPageSize * (@pPageNum - 1) ROWS

		FETCH NEXT @pPageSize ROWS ONLY;
		
RETURN 0
GO
