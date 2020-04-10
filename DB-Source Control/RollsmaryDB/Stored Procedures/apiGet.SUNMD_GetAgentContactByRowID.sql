SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNMD_GetAgentContactByRowID] (
/*
	[apiGet].[SUNMD_GetAgentContactByRowID] 99000000010006

*/
	@pRowID			BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteAllAgentContact AS (
		SELECT eac.RowID ,
               eac.wAgentCodeIn ,
               eac.wCurDateTime ,
               eac.wDeptRid ,
               eac.wTeamRid ,
               eac.wContactMethod ,
               eac.wContactCategory ,
               eac.wContactPersonRid ,
               eac.wContactNumber ,
               eac.wContactLocation ,
               eac.wContactDateTime ,
               eac.wContactContent ,
               eac.wCurrCode ,
               eac.wExpenseAmt ,
               eac.wTeamShare ,
               eac.wDeptShare ,
               eac.wRemark ,
               eac.wStatus ,
               eac.wUpdBy ,
               eac.wUpdDt ,
               eac.wCrtBy ,
               eac.wContactStatus
		FROM dbo.eAgentContact eac
		UNION ALL
		SELECT vac.RowID ,
               vac.wAgentCodeIn ,
               vac.wCurDateTime ,
               vac.wDeptRid ,
               vac.wTeamRid ,
               vac.wContactMethod ,
               vac.wContactCategory ,
               vac.wContactPersonRid ,
               vac.wContactNumber ,
               vac.wContactLocation ,
               vac.wContactDateTime ,
               vac.wContactContent ,
               vac.wCurrCode ,
               vac.wExpenseAmt ,
               vac.wTeamShare ,
               vac.wDeptShare ,
               vac.wRemark ,
               vac.wStatus ,
               vac.wUpdBy ,
               vac.wUpdDt ,
               vac.wCrtBy ,
               vac.wContactStatus
		FROM arch.vwAgentContact vac
	)
	SELECT
		ac.RowID,
		ac.wAgentCodeIn,
		ma.wAgentCode_Display,
		ac.wCurDateTime,
		ac.wDeptRid,
		md.wCName AS wDepartmentCName,
		md.wEName AS wDepartmentEName,
		ac.wTeamRid,
		mt.wName AS wTeamName,
		ac.wContactMethod,
		ac.wContactCategory,
		ac.wContactPersonRid,
		mu.wCName AS wContactPersonCName,
		ac.wContactNumber,
		ac.wContactLocation,
		ac.wContactDateTime,
		ac.wContactContent,
		ac.wCurrCode,
		curr.wCName AS wCurrCName,
		ac.wExpenseAmt,
		ac.wTeamShare,
		ac.wDeptShare,
		ac.wRemark,
		ac.wUpdBy,
		mu2.wCName AS wUpdByCName,
		ac.wUpdDt
	FROM cteAllAgentContact ac
	LEFT JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = ac.wAgentCodeIn
	LEFT JOIN dbo.mDepartment md
		ON md.RowID = ac.wDeptRid
	LEFT JOIN dbo.mTeam mt
		ON ac.wTeamRid = mt.RowID
		AND mt.wYearMth = ''
	LEFT JOIN dbo.mUsr mu
		ON mu.RowID = ac.wContactPersonRid
	LEFT JOIN dbo.mUsr mu2
		ON mu2.RowID = ac.wUpdBy
	LEFT JOIN dbo.mCurrency curr
		ON curr.wCurrCode = ac.wCurrCode
	WHERE ac.RowID = @pRowID
END










GO
