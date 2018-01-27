create FUNCTION [fns].[coaCurYearProfit] ()
RETURNS varchar(25)
AS
BEGIN
	
	return (select wAcctCode from dbo.SysAccount where wSysAcctCode='CurPro')

END