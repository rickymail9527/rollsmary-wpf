CREATE FUNCTION [fns].[CurYear] ()
RETURNS varchar(4)
AS
BEGIN
	
	return (select wValueText from dbo.SysTable where wItemCode='curYear')

END