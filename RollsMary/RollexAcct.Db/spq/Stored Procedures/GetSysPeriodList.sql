CREATE PROCEDURE [spq].[GetSysPeriodList]
AS
BEGIN
	SET NOCOUNT ON;
	SELECT  s.RowID ,
			s.wPeriodCode ,
			s.wDateStart ,
			s.wDateEnd 
	FROM    dbo.SysPeriod as s
END
