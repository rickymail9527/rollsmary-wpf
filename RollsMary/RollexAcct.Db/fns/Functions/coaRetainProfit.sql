create FUNCTION [fns].[coaRetainProfit] ()
RETURNS varchar(25)
AS
BEGIN
	
	return (select wAcctCode from dbo.SysAccount where wSysAcctCode='RetPro')

END