create FUNCTION [fns].[MainCurrency] ()
RETURNS varchar(5)
AS
BEGIN
	
	return (select wValueText from dbo.SysTable where wItemCode='sysCurrCode')

END