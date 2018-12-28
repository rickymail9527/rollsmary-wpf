SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzCreateCountryDtl]
(	
	/*
		exec [util].[spzCreateCountryDtl]
	*/
	@pIsCreate VARCHAR(1),
	@pUpperLocationCName NVARCHAR(100),
	@pLocationCName NVARCHAR(100),
	@pLocationCSffix NVARCHAR(10),
	@pLocationEName VARCHAR(100)
)
AS
BEGIN
	SET NOCOUNT ON

/*
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
	CREATE TABLE #sFunctionName
	(
		wRowID BIGINT IDENTITY(1,1) NOT NULL,
		wFunctionCd NVARCHAR(150),
		wCName NVARCHAR(1000)
	);
	CREATE NONCLUSTERED INDEX IDX_FN1 ON #sFunctionName (wFunctionCd)	
	
	---------------------------------------------------------------------------------------------------------------------
	-- Insert Function Name List
	;WITH cteFunctionName AS
	 (
		SELECT (CASE WHEN SUBSTRING(wCode, 1, 4)='type' AND (wCode LIKE N'%_core%' OR wCode LIKE N'%_report%') THEN
					REPLACE(REPLACE(REPLACE(SUBSTRING(wCode, 5,100),'_Core',''),'_ReportGrp',''),'_Report','')
				ELSE 
					wCode 
				END) AS wFunctionCd, 
				wCName
		FROM mfunctionNaming 
	 )
	 INSERT INTO #sFunctionName
	         ( wFunctionCd, wCName )
	 SELECT f.wFunctionCd, -- wFunctionCd - nvarchar(150)
				f.wCName  -- wCName - nvarchar(100)
	      FROM cteFunctionName f	
	
	----------------------------------------
	;WITH cteFunctionName AS
	 (
		SELECT (CASE WHEN SUBSTRING(wCode, 1, 4)='type' AND (wCode LIKE N'%_core%' OR wCode LIKE N'%_report%') THEN
					REPLACE(REPLACE(REPLACE(SUBSTRING(wCode, 5,100),'_Core',''),'_ReportGrp',''),'_Report','')
				ELSE 
					--(CASE WHEN SUBSTRING(wCode, 1, 3)='txt' THEN SUBSTRING(wCode, 4,100) 
					--ELSE
					wCode 
					--END)
				END) AS wFunctionCd, 
				wCName
		FROM mfunctionNaming --WHERE wCode LIKE N'type%' AND (wCode LIKE N'%_Core%' OR wCode LIKE N'%_Report%')
	 )
	SELECT f.wCName, p.* from mParam p
		INNER join cteFunctionName f on f.wFunctionCd=p.wFunctionCd
		WHERE f.wCName LIKE N'%' + @pFunctionName + N'%'
	--ORDER BY wSort
ExitSP:
	---------------------------------------------------------------------------------------------------------------------
	IF OBJECT_ID('tempdb..#sFunctionName') IS NOT NULL
		DROP TABLE #sFunctionName
	
*/
END
GO
