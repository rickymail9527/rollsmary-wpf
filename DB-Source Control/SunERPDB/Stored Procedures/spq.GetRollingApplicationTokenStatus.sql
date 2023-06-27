SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetRollingApplicationTokenStatus]
(   
	  @pAgentCodeIn VARCHAR(14),
	  @pRecStatus VARCHAR(1),
	  @pTokenStatus VARCHAR(1)='',
	  @pCompNo INT=0,
	  @pPageNum		AS int,
	  @pPageSize		AS int
	  /*
		OP#42692 [Cage] 轉碼本金提卡申請優化
		
		exec [spq].[GetRollingApplicationTokenStatus] '', '', '', 10 , 1, 20
		
	  
	  */
)
AS
BEGIN
SET NOCOUNT ON
	DECLARE 
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 999 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;

	;WITH cteAgentList AS(
		SELECT raa.RefRID RollingApplicationRID,STRING_AGG(ma.wAgentCode_Display,',') AgentList 
		FROM dbo.RollingApplicationAgent  raa
		INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=raa.AgentCodeIn
		GROUP BY   raa.RefRID
	 ), cteResult AS (
		SELECT aa.AgentCodeIn,
			aa.RefNo,
			ma.wAgentCode_Display AS AgentCode_Display,
			rad.MainType,
			ISNULL(ra.CurrCode, '') AS CurrCode,
			ISNULL(ra.AppliedAmt, 0) AS AppliedAmt,
			aa.AppliedDt, -- 09/08/2021 need in api
			ra.StartDateTime,
			ra.EndDateTime,
			rad.CreatedBy,
			ISNULL(mu.wCName,'') AS  CreatedByName,
			rad.RowID RollingApplicationDtlRID ,
			--rad.RecStatus ,
			aa.RecStatus AS RecStatus,
			ra.TokenStatus,
			ISNULL(cteal.AgentList,'')	  AgentList	,
			ISNULL(ra.CompNo,0) CompNo,
			ISNULL(mc.wCName,'') AS CompName,
			ISNULL(aa.ExaminedBy,0) ExaminedBy,
			ISNULL(ExaminedBy.wCName,'')	ExaminedByName,
			ISNULL(aa.AppliedReason,'') AppliedReason,
			ISNULL(aa.ExaminedReason ,'') ExaminedReason,
			-- 09/08/2021 OP#42692
			aa.ExaminedDt,
			ISNULL(ma.wCName, N'') AS AgentCName,
			ra.TokenUpdDt,
			rad.UpdDt
	 FROM dbo.RollingApplication AS ra
	 INNER JOIN dbo.RollingApplicationDtl AS rad ON  rad.RefRID = ra.RowID
	 INNER JOIN dbo.AgentApplication AS aa ON ra.RowID = aa.AppRID AND aa.RecType = 'ROLLING_APP'
	 INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = aa.AgentCodeIn
	 LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=rad.CreatedBy
	 LEFT JOIN cteAgentList cteal ON cteal.RollingApplicationRID=RA.RowID
	 LEFT JOIN 	 RollsMary.dbo.mUsr ExaminedBy ON ExaminedBy.RowID=aa.ExaminedBy
	 LEFT JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo =ra.CompNo
	 WHERE (aa.AgentCodeIn=@pAgentCodeIn OR ISNULL(@pAgentCodeIn,'')='') AND
			--(rad.RecStatus = @pRecStatus OR ISNULL(@pRecStatus,'')='')   AND
			(ra.TokenStatus = @pTokenStatus OR ISNULL(@pTokenStatus,'')='')	  AND
            (
				(ra.CompNo = @pCompNo OR ra.CompNo = 0 OR ra.CompNo IS NULL)  -- FILTER 要出該場館+ 冇通知場館
				OR 
				ISNULL(@pCompNo,0) = 0
			)
			AND ((@pRecStatus = 'A' AND aa.RecStatus IN ('M','A','T') /*已批*/) OR
				(@pRecStatus = 'R' AND aa.RecStatus = 'R' /*for 拒絕*/)  OR 
				(@pRecStatus = '' AND aa.RecStatus IN ('M','A','R','T')) /*所有*/)
	 
	 ),
	tCount AS (
		SELECT COUNT(*) AS RecordCount FROM cteResult
	)
	SELECT
	cr.AgentCodeIn,
    cr.RefNo,
    cr.AgentCode_Display,
    cr.MainType,
    cr.CurrCode,
    cr.AppliedAmt,
    cr.AppliedDt,
    cr.StartDateTime,
    cr.EndDateTime,
    cr.CreatedBy,
    cr.CreatedByName,
    cr.RollingApplicationDtlRID,
    cr.RecStatus,
    cr.TokenStatus,
    cr.AgentList,
    cr.CompNo,
    cr.CompName,
    cr.ExaminedBy,
    cr.ExaminedByName,
    cr.AppliedReason,
    cr.ExaminedReason,
    cr.ExaminedDt,
    cr.AgentCName,
    cr.TokenUpdDt,
	cnt.RecordCount
	FROM cteResult cr, tCount cnt
	ORDER BY cr.UpdDt DESC
	OFFSET (@sPageNum -1) *@sPageSize ROWS
		FETCH NEXT @sPageSize ROWS ONLY;



END
GO
