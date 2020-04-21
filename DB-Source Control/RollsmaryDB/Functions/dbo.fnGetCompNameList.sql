SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnGetCompNameList]
(
	/*
		Select * from dbo.fnGetCurrList('', '', '201307', '', 'mac01')
		Select * from dbo.fnGetCurrList('RMB', 'HKD', '201307', '', '')
		Select * from dbo.fnGetCurrList('AUD', 'HKD', '201307', '', 'aust01')		
	*/
	@pCompNo NVARCHAR(200),
	@pLang varchar(5)
)
RETURNS  nvarchar(2000)

AS
BEGIN
	Declare @result nvarchar(MAX)='';

	Declare @tmpCompLst TABLE (CompName nvarchar(200));

	insert into @tmpCompLst
	Select lang.wValue as CompName
	from dbo.fnSplit(@pCompNo, ',') compno
	left join mRptLang lang on lang.wItemDesc = compno.item
	where wFieldName = 'txtCompName' and wType = 'GLOBAL' and wLang = @pLang
	order by compno.RowId;

	WHILE (Select count(1) from @tmpCompLst) >0
	BEGIN
		Declare @tmpCompName nvarchar(200) = (Select top 1 CompName from @tmpCompLst );
		set @result = @result+','+@tmpCompName;
		delete top(1) from @tmpCompLst ;
	END;



	RETURN RIGHT(@result,LEN(@result)-1)
END


GO
