SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROC [spq].[GetInstantRebateApplicationTokenStatus]
(
    @pAgentCodeIn VARCHAR(14),
    @pRecStatus VARCHAR(1),
    @pTokenStatus VARCHAR(1) = '',
    @pCompNo INT = 0
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT aa.AgentCodeIn,
		   aa.CrtTimestamp,
		   CASE WHEN aa.RecStatus IN( 'A', 'M', 'T') THEN aa.ExaminedDt ELSE NULL END AS ExaminedDt,
           aa.RefNo,
           ma.wAgentCode_Display AS AgentCode_Display,
		   ma.wCName AS AgentCName,
           ira.CustomerRID,
		   -- OP#44522
		   CASE 
				WHEN ira.CustType = 'CUST' THEN ISNULL(c.CustName, N'') 
				WHEN ira.CustType IN ('BOSS','OWNER') THEN ISNULL(man.wCName, N'')
				ELSE ''
		   END AS CustName,
           irad.MainType,
           ISNULL(ira.CurrCode, '') AS CurrCode,
           ISNULL(ira.AppliedAmt, 0) AS AppliedAmt,
	       aa.AppliedDt,
           irad.CreatedBy,
           ISNULL(mu.wCName, '') AS CreatedByName,
           ira.RowID InstantRebateApplicationRID,
           aa.RecStatus AS RecStatus,
           ira.TokenStatus,
		   ira.TokenUpdDt,
           ISNULL(ira.CompNo, 0) CompNo,
           ISNULL(mc.wCName, '') AS CompName,
           ISNULL(aa.ExaminedBy, 0) ExaminedBy,
           ISNULL(ExaminedBy.wCName, '') ExaminedByName,
           ISNULL(aa.AppliedReason, '') AppliedReason,
           ISNULL(aa.ExaminedReason, '') ExaminedReason,
		   CASE WHEN aa.RecStatus = 'A' AND ira.TokenStatus = 'P' THEN 'Y' ELSE 'N' END AS IsAllowTerminate
    FROM dbo.InstantRebateApplication AS ira
        INNER JOIN dbo.InstantRebateApplicationDtl AS irad
            ON irad.RefRID = ira.RowID
        INNER JOIN dbo.AgentApplication AS aa
            ON ira.RowID = aa.AppRID
               AND aa.RecType = 'INSREBATE_APP'
        INNER JOIN RollsMary.dbo.mAgent AS ma
            ON ma.wAgentCodeIn = aa.AgentCodeIn
		LEFT JOIN dbo.Customer AS c
			ON ira.CustomerRID = c.RowID
		LEFT JOIN RollsMary.dbo.mAgent man
			ON ira.ReferRID = man.RowID
        LEFT JOIN RollsMary.dbo.mUsr mu
            ON mu.RowID = irad.CreatedBy
        LEFT JOIN RollsMary.dbo.mUsr ExaminedBy
            ON ExaminedBy.RowID = aa.ExaminedBy
        LEFT JOIN RollsMary.dbo.mCompany mc
            ON mc.wCompNo = ira.CompNo
    WHERE (
              aa.AgentCodeIn = @pAgentCodeIn
              OR ISNULL(@pAgentCodeIn, '') = ''
          )
          AND
          (
              ira.TokenStatus = @pTokenStatus
              OR ISNULL(@pTokenStatus, '') = ''
          )
          AND
          (
              ira.CompNo = @pCompNo
              OR ISNULL(@pCompNo, 0) = 0
			  OR ISNULL(ira.CompNo, 0) = 0
          )
          AND
          (
              (
                  @pRecStatus = 'A'
                  AND aa.RecStatus IN ( 'M', 'A', 'T' )/*已批*/
              )
              OR
              (
                  @pRecStatus = 'R'
                  AND aa.RecStatus = 'R' /*for 拒絕*/
              )
              OR
              (
                  @pRecStatus = ''
                  AND aa.RecStatus IN ( 'M', 'A', 'R', 'T' )
              )/*所有*/
          )
    ORDER BY irad.UpdDt DESC;

END;
GO
