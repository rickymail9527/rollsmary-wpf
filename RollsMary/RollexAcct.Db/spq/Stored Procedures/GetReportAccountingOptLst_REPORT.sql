
CREATE PROCEDURE [spq].[GetReportAccountingOptLst_REPORT]
AS
BEGIN
-- 用於Report Project Accounting的Data: ReportAccountingOptLst
	SET NOCOUNT ON;
	DECLARE @OptList AS TABLE(
		wType varchar(25),
		wKey  nvarchar(50),
		wValue nvarchar(200)
	);

	--CurrCodeOptLst
	INSERT INTO @OptList(wType, wKey,wValue)
	SELECT  'CurrCodeOptLst' AS wType, fm.wCurrCode ,
				fm.wCurrDesc
		FROM    dbo.FxMaster as fm
		WHERE fm.wCurrCode NOT LIKE('%MAIN%');

	--SettleCurrCodeOptLst
	INSERT INTO @OptList(wType, wKey,wValue)
	SELECT  'SettleCurrCodeOptLst' AS wType, fm.wCurrCode ,
				fm.wCurrDesc
		FROM    dbo.FxMaster as fm
		WHERE fm.wCurrCode  LIKE('%MAIN%');


	--GlDeptOptLst
	INSERT INTO @OptList(wType, wKey,wValue)
		SELECT 'GlDeptOptLst', g.wDeptCode, g.wDeptName
			FROM [dbo].[GlDept]	AS g;

	--SysPeriod
	INSERT INTO @OptList(wType, wKey,wValue)
		SELECT  'SysPeriodOptLst',s.wPeriodCode ,
				CONCAT(REPLACE(s.wPeriodCode,'curPeriod',''),' (',
				CASE WHEN s.wDateStart IS NULL THEN '' ELSE FORMAT(s.wDateStart,'MM/dd') END,
				'-',CASE WHEN s.wDateEnd IS NULL THEN '' ELSE FORMAT(s.wDateEnd,'MM/dd') END,
				')')
		FROM    dbo.SysPeriod as s;


	SELECT *  FROM @OptList;

END