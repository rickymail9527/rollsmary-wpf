SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBonusPoints]
	/*
		月結-->贈送積分管理

		exec [spq].[GetBonusPoints] '201410','',''
	*/
	@pYearMth AS varchar(6),
	@pAgentCodeIn	AS varchar(14),
	@pLineGrp NVARCHAR(10) --2017-05-15 R#30577 加上wLineGrp處理
AS
	SET NOCOUNT ON;
	SET @pYearMth = ISNULL(@pYearMth,'');
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');

	WITH cteAllBonusPoints AS (
	   SELECT
		  ebp.RowID, ebp.wYearMth, ebp.wCurDateTime, ebp.wCompNo, ebp.wLineGrp, ebp.wAgentCodeIn, ebp.wLineRolling, ebp.wPoints, ebp.wExpired, ebp.wRemark,
		  ebp.wUpdBy, ebp.wUpdDt
	   FROM dbo.eBonusPoints AS ebp
	--    UNION ALL
	--    SELECT
	-- 	  vbp.RowID, vbp.wYearMth, vbp.wCurDateTime, vbp.wCompNo, vbp.wLineGrp, vbp.wAgentCodeIn, vbp.wLineRolling, vbp.wPoints, vbp.wExpired, vbp.wRemark,
	-- 	  vbp.wUpdBy, vbp.wUpdDt
	--    FROM arch.vwBonusPoints AS vbp
	)
	SELECT        bp.RowID, bp.wYearMth, bp.wCurDateTime, bp.wCompNo, --bp.wCageCodeIn,
						bp.wLineGrp, bp.wAgentCodeIn, bp.wLineRolling, bp.wPoints, bp.wExpired, DATEADD(DAY, - 1, 
                        DATEADD(MONTH, bp.wExpired, CONVERT(date, bp.wYearMth + '01', 102))) AS wExpireDate, bp.wRemark, bp.wUpdBy, bp.wUpdDt, ag.wAgentCode, ag.wCName, 
                        Usr.wCName AS wUpdByCName, ag.wAgentCode_Old, ag.wAgentCode_Display
    FROM          cteAllBonusPoints AS bp INNER JOIN
                        dbo.mAgent AS ag ON ag.wAgentCodeIn = bp.wAgentCodeIn LEFT OUTER JOIN
                        dbo.mUsr AS Usr ON bp.wUpdBy = Usr.RowID
	WHERE (@pYearMth='' OR bp.wYearMth=@pYearMth) AND
		  (@pAgentCodeIn='' OR bp.wAgentCodeIn=@pAgentCodeIn) AND
		  (@pLineGrp = '' OR @pLineGrp IN (ag.wLineGrp,ag.wViewGrp)) --2017-05-15 R#30577 加上wLineGrp處理


		
GO
