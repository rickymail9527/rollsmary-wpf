SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetRptMDAgentLossRecover]
	@pStatus VARCHAR(1) = '',
	@pAccountType VARCHAR(10),
	@pStartDate DATETIME2(7),
	@pEndDate DATETIME2(7)

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sAccountType VARCHAR(10),
			@sStartDate DATETIME2(7),
			@sEndDate DATETIME2(7)

	SET @sAccountType = ISNULL(@pAccountType, '')
	SET @sStartDate = @pStartDate
	SET @sEndDate = @pEndDate;

    -- Insert statements for procedure here
	WITH cteRecoveryDate AS
	(
		SELECT
			ROW_NUMBER() OVER (PARTITION BY malrd.wAgentCodeIn ORDER BY malrd.wRecoveryDate DESC) AS RN,
			malrd.wAgentCodeIn,
			malrd.wRecoveryDate
		FROM dbo.mAgentLossRecoverDtl AS malrd
	),
		cteRecovery AS 
	(
		SELECT
			malr.wAgentCodeIn,
			malr.wRecovery,
			MAX(IIF(malrd.RN = 1, malrd.wRecoveryDate, NULL)) AS wFirstDate,
			MAX(IIF(malrd.RN = 2, malrd.wRecoveryDate, NULL)) AS wSecondDate,
			MAX(IIF(malrd.RN = 3, malrd.wRecoveryDate, NULL)) AS wThirdDate
		FROM
		dbo.mAgentLossRecover AS malr
		LEFT JOIN cteRecoveryDate AS malrd 
		ON malrd.wAgentCodeIn = malr.wAgentCodeIn
		WHERE malrd.RN <= 3
		GROUP BY malr.wAgentCodeIn, malr.wRecovery
	),
		cteAgentFollow AS
	(
		SELECT
			ma.wAgentCodeIn,
			mt.wName AS wTeamName,
			mu.wCName AS wMemberName
		FROM dbo.mAgent AS ma
		INNER JOIN dbo.mAgentFollow AS maf 
			ON maf.wAgentCodeIn = ma.wAgentCodeIn 
				AND maf.wYearMth = '' 
				AND maf.wStatus = 'A'
		INNER JOIN dbo.mAgentFollowDtl AS mafd
			ON mafd.wAgentFollowRid = maf.wOrgRID
				AND mafd.wYearMth = ''
				AND mafd.wStatus = 'A'
		LEFT JOIN dbo.mDepartment AS md
			ON md.RowID = maf.wDeptRid
		LEFT JOIN dbo.mUsr AS mu
			ON mu.RowID = mafd.wUsrRid
		LEFT JOIN dbo.mTeam AS mt
			ON mt.RowID = maf.wTeamRid AND mt.wStatus = 'A'
		WHERE md.wCode = 'DEVELOP'
	)
	SELECT
		ma.wAgentCodeIn,
		ma.wAgentCode_Old,
		ma.wCName AS wAgentCName,
		ma.wAgentType,
		ma.wAccountType,
		ma.wCreateDate,
		STUFF(
		(
			SELECT DISTINCT
				',' + caf2.wTeamName
			FROM cteAgentFollow caf2
			WHERE caf2.wAgentCodeIn = ma.wAgentCodeIn
			FOR XML PATH ('')
		),
		1,
		1,
		''
		) AS wTeamName,
		STUFF(
		(
			SELECT DISTINCT
				',' + caf2.wMemberName
			FROM cteAgentFollow caf2
			WHERE caf2.wAgentCodeIn = ma.wAgentCodeIn
			FOR XML PATH ('')
		),
		1,
		1,
		''
		) AS wMemberName,
		malr.wRecovery,
		malr.wFirstDate,
		malr.wSecondDate,
		malr.wThirdDate
	FROM dbo.fnGetMDAgentLst() AS fgmal
	INNER JOIN dbo.mAgent ma 
		ON ma.wAgentCodeIn = fgmal.wAgentCodeIn
	INNER JOIN cteRecovery malr 
		ON malr.wAgentCodeIn = fgmal.wAgentCodeIn
	LEFT JOIN cteAgentFollow caf
		ON caf.wAgentCodeIn = fgmal.wAgentCodeIn
	WHERE
	((@pStatus = '' AND ma.wStatus IS NOT NULL) OR ma.wStatus = @pStatus)
	AND
	(@sAccountType = '' OR ma.wAccountType = @sAccountType)
	AND ( 
				(@sStartDate IS NOT NULL AND @sEndDate IS NOT NULL AND ma.wCreateDate >= @sStartDate AND ma.wCreateDate <= @sEndDate)
			OR
				(@sStartDate IS NOT NULL AND (ma.wCreateDate >= @sStartDate) AND (@sEndDate IS NULL OR ma.wCreateDate <= @sEndDate))
			OR
				(@sEndDate IS NOT NULL AND (ma.wCreateDate IS NULL OR ma.wCreateDate <= @sEndDate) AND (@sStartDate IS NULL OR ma.wCreateDate >= @sStartDate))
			OR 
				(@sStartDate IS NULL AND @sEndDate IS NULL)
		)
	GROUP BY ma.wAgentCodeIn,
			 ma.wAgentCode_Old,
			 ma.wCName,
			 ma.wAgentType,
			 ma.wAccountType,
			 ma.wCreateDate,
			 malr.wRecovery,
			 malr.wFirstDate,
			 malr.wSecondDate,
			 malr.wThirdDate

END
GO
