SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetCRMRolling]
(
	/*		
		exec spqGetCRMRolling '1000010016'
		exec spqGetCRMRolling '1000010016'
		exec spqGetCRMRolling '1000015893'
	*/
	@pAgentCodeIn AS NVARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE @sYearMth	AS VARCHAR(6) = CAST(YEAR(GETDATE()) AS VARCHAR) +  CONVERT(CHAR(2),GETDATE(),1)
	DECLARE @sYear  VARCHAR(4) = LEFT(@sYearMth,4)
	DECLARE @sMth  VARCHAR(2) = RIGHT(@sYearMth,2)
		
	DECLARE @sLst3Mth AS VARCHAR(6) =''
	SELECT  @sLst3Mth = CAST(YEAR(DATEADD(MONTH,-3,CAST(LEFT(@sYearMth,4) + '-' +  RIGHT(@sYearMth,2) + '-1' AS DATE))) AS VARCHAR) +  CONVERT(CHAR(2),DATEADD(MONTH,-3,CAST(LEFT(@sYearMth,4) + '-' +  RIGHT(@sYearMth,2) + '-1' AS DATE)),1)

	DECLARE @sLstYear AS VARCHAR(6) =''
	SELECT  @sLstYear = CAST(YEAR(DATEADD(MONTH,1,DATEADD(YEAR,-1,CAST(LEFT(@sYearMth,4) + '-' +  RIGHT(@sYearMth,2) + '-1' AS DATE)))) AS VARCHAR) +  CONVERT(CHAR(2),DATEADD(MONTH,1,DATEADD(YEAR,-1,CAST(LEFT(@sYearMth,4) + '-' +  RIGHT(@sYearMth,2) + '-1' AS DATE))),1)
	DECLARE @sCurrDateTime AS DATETIME
	
	SELECT TOP 1 @sCurrDateTime = rd.wUpdDt 
	FROM eRollTranDtl rd
	INNER JOIN
	eRollTran rt ON rt.wTranNo = rd.wTranNo
	WHERE rd.wAgentCodeIn = @pAgentCodeIn 
	AND ISNULL(rt.wShowType,'') in ('','BX','E')
	ORDER BY rd.wUpdDt 
	
	
	DECLARE @sCountMonth INT = DATEDIFF(MONTH, @sCurrDateTime, GETDATE())
	IF (@sCountMonth > 11 ) BEGIN

		WITH cteRoll AS(
			SELECT 
				wCurrmthRolling  =	CASE WHEN wYear + wMonth = @sYearMth THEN  SUM(rd.wRolling * rd.wFxRate) ELSE 0 END ,	
				wLstThreeMthRolling = CASE WHEN (wYear + wMonth <= @sYearMth and wYear + wMonth >= @sLst3Mth)  THEN  SUM(rd.wRolling * rd.wFxRate) ELSE  0 END,  
				wYearAveRolling = SUM(rd.wRolling * rd.wFxRate) 
			FROM 
				eRollTranDtl rd
			INNER JOIN
				eRollTran rt ON rt.wTranNo = rd.wTranNo
			WHERE 
				rd.wAgentCodeIn = @pAgentCodeIn 
			And 
				(wYear + wMonth <= @sYearMth and wYear + wMonth >= @sLstYear) 
			AND 
				ISNULL(rt.wShowType,'') in ('','BX','E')
			GROUP BY rd.wAgentCodeIn , wYear , wMonth
		)
		SELECT 
			wCurrmthRolling = SUM(wCurrmthRolling),
			wLstThreeMthRolling = SUM(wLstThreeMthRolling),
			wYearAveRolling = SUM(wYearAveRolling) / 12  
		FROM cteRoll 
		
	
	END 
	ELSE BEGIN 
		WITH cteRoll AS(
			SELECT 
				wCurrmthRolling  =	CASE WHEN wYear + wMonth = @sYearMth THEN  SUM(rd.wRolling * rd.wFxRate) ELSE 0 END ,	
				wLstThreeMthRolling = CASE WHEN (wYear + wMonth <= @sYearMth and wYear + wMonth >= @sLst3Mth)  THEN  SUM(rd.wRolling * rd.wFxRate) ELSE  0 END,  
				wYearAveRolling = SUM(rd.wRolling * rd.wFxRate) 
			FROM 
				eRollTranDtl rd
			INNER JOIN
				eRollTran rt ON rt.wTranNo = rd.wTranNo
			WHERE 
				rd.wAgentCodeIn = @pAgentCodeIn 
			And 
				(wYear + wMonth <= @sYearMth and wYear + wMonth >= @sLstYear) 
			AND 
				ISNULL(rt.wShowType,'') in ('','BX','E')
			GROUP BY rd.wAgentCodeIn , wYear , wMonth
		)
		SELECT 
			wCurrmthRolling = SUM(wCurrmthRolling),
			wLstThreeMthRolling = SUM(wLstThreeMthRolling),
			wYearAveRolling = SUM(wYearAveRolling) / @sCountMonth  
		FROM cteRoll 

	END 
	

END

---------------------------------------------------------------------------------------------------
/****** Object:  StoredProcedure [dbo].[spqGetAgentSummary_IOUStatus]    Script Date: 10/23/2012 23:05:59 ******/
SET ANSI_NULLS ON





GO
