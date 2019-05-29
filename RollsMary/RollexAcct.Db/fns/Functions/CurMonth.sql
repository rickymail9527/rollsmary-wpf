CREATE FUNCTION [fns].[CurMonth] ()
RETURNS varchar(4)
AS
BEGIN
	
	return (select wValueText from dbo.SysTable where wItemCode='curMonth')

END