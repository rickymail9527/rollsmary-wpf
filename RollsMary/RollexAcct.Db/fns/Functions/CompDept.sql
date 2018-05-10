Create FUNCTION [fns].[CompDept] ()
RETURNS varchar(4)
AS
BEGIN
	
	return (select wValueText from dbo.SysTable where wItemCode='CompDept')

END