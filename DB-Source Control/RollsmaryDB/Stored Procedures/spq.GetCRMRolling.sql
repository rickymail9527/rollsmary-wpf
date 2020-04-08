SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCRMRolling]
(
	/*		
		exec [spq].[GetCRMRolling] '1000010180'
		exec spqGetCRMRolling '1000010016'
		exec spqGetCRMRolling '1000015893'
	*/
	@pAgentCodeIn AS VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE @sYearMth	AS VARCHAR(6) = CAST(YEAR(GETDATE()) AS NVARCHAR) +  CONVERT(CHAR(2),GETDATE(),1)
	DECLARE @sYear  VARCHAR(4) = LEFT(@sYearMth,4)
	DECLARE @sMth  VARCHAR(2) = RIGHT(@sYearMth,2)
		
	DECLARE @sLst3Mth AS VARCHAR(6) =''
	SELECT  @sLst3Mth = CAST(YEAR(DATEADD(MONTH,-3,CAST(LEFT(@sYearMth,4) + '-' +  RIGHT(@sYearMth,2) + '-1' AS DATE))) AS VARCHAR) +  CONVERT(CHAR(2),DATEADD(MONTH,-3,CAST(LEFT(@sYearMth,4) + '-' +  RIGHT(@sYearMth,2) + '-1' AS DATE)),1)

	DECLARE @sLstYearMth AS NVARCHAR(6) =''
	SELECT  @sLstYearMth = CAST(YEAR(DATEADD(MONTH,1,DATEADD(YEAR,-1,CAST(LEFT(@sYearMth,4) + '-' +  RIGHT(@sYearMth,2) + '-1' AS DATE)))) AS NVARCHAR) +  CONVERT(CHAR(2),DATEADD(MONTH,1,DATEADD(YEAR,-1,CAST(LEFT(@sYearMth,4) + '-' +  RIGHT(@sYearMth,2) + '-1' AS DATE))),1)
	DECLARE @sCurrDateTime AS DATETIME
	
	;WITH cteAllRollTran AS
	(
		Select RowID, wTranNo, wShowType from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wShowType from dbo.eRollTran WITH (nolock)
	),
	 cteAllRollTranDtl AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wUpdDt
		from arch.vwRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wUpdDt
		from dbo.eRollTranDtl WITH (nolock)
	)
	SELECT TOP 1 @sCurrDateTime = rd.wUpdDt 
	FROM cteAllRollTranDtl rd
	INNER JOIN
	cteAllRollTran rt ON rt.wTranNo = rd.wTranNo
	WHERE rd.wAgentCodeIn = @pAgentCodeIn 
	AND ISNULL(rt.wShowType,'') in ('','BX','E')
	ORDER BY rd.wUpdDt 
	
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sLstYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheRollTran VARCHAR(1);

	SET @sTable = 'eRollTran';
	SET @sDateTime = CONCAT(@sLstYearMth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRollTran OUTPUT;
							
	DECLARE @sCountMonth INT = DATEDIFF(MONTH, @sCurrDateTime, GETDATE())
	IF (@sCountMonth > 11 ) BEGIN

		;WITH cteAllRollTranDtl AS
		(
			Select RowID, wAgentCodeIn, wTranNo, wYear, wMonth, wFxRate, wRolling
			from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wYear, wMonth, wFxRate, wRolling
			from dbo.eRollTranDtl WITH (nolock)
		), cteAllRollTran AS
		(
			Select RowID, wTranNo, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
			UNION ALL
			Select RowID, wTranNo, wShowType from dbo.eRollTran WITH (nolock)
		), cteRoll AS(
			SELECT 
				wCurrmthRolling  =	CASE WHEN wYear + wMonth = @sYearMth THEN  SUM(rd.wRolling * rd.wFxRate) ELSE 0 END ,	
				wLstThreeMthRolling = CASE WHEN (wYear + wMonth <= @sYearMth and wYear + wMonth >= @sLst3Mth)  THEN  SUM(rd.wRolling * rd.wFxRate) ELSE  0 END,  
				wYearAveRolling = SUM(rd.wRolling * rd.wFxRate) 
			FROM 
				cteAllRollTranDtl rd
			INNER JOIN
				cteAllRollTran rt ON rt.wTranNo = rd.wTranNo
			WHERE 
				rd.wAgentCodeIn = @pAgentCodeIn 
			And 
				(wYear + wMonth <= @sYearMth and wYear + wMonth >= @sLstYearMth)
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
		;WITH cteAllRollTranDtl AS
		(
			Select RowID, wAgentCodeIn, wTranNo, wYear, wMonth, wFxRate, wRolling
			from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wYear, wMonth, wFxRate, wRolling
			from dbo.eRollTranDtl WITH (nolock)
		),  cteAllRollTran AS
		(
			Select RowID, wTranNo, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
			UNION ALL
			Select RowID, wTranNo, wShowType from dbo.eRollTran WITH (nolock)
		),  cteRoll AS(
			SELECT 
				wCurrmthRolling  =	CASE WHEN wYear + wMonth = @sYearMth THEN  SUM(rd.wRolling * rd.wFxRate) ELSE 0 END ,	
				wLstThreeMthRolling = CASE WHEN (wYear + wMonth <= @sYearMth and wYear + wMonth >= @sLst3Mth)  THEN  SUM(rd.wRolling * rd.wFxRate) ELSE  0 END,  
				wYearAveRolling = SUM(rd.wRolling * rd.wFxRate) 
			FROM 
				cteAllRollTranDtl rd
			INNER JOIN
				cteAllRollTran rt ON rt.wTranNo = rd.wTranNo
			WHERE 
				rd.wAgentCodeIn = @pAgentCodeIn 
			And 
				(wYear + wMonth <= @sYearMth and wYear + wMonth >= @sLstYearMth) 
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


GO
