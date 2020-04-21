SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwAgentContact]
AS
SELECT
    eac.RowID,
    eac.wAgentCodeIn,
    eac.wCurDateTime,
    eac.wDeptRid,
    eac.wTeamRid,
    eac.wContactMethod,
    eac.wContactCategory,
    eac.wContactPersonRid,
    eac.wContactNumber,
    eac.wContactLocation,
    eac.wContactDateTime,
    eac.wContactContent,
    eac.wCurrCode,
    eac.wExpenseAmt,
    eac.wTeamShare,
    eac.wDeptShare,
    eac.wRemark,
    eac.wStatus,
    eac.wUpdBy,
    eac.wUpdDt,
    eac.wCrtBy,
	eac.wContactStatus
FROM [RollsMary].[dbo].eAgentContact AS eac
WHERE 1 = 0;









GO
