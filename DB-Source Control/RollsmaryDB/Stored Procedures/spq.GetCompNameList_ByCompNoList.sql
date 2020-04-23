SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCompNameList_ByCompNoList]
(
	/*
		Select * from dbo.fnGetCurrList('', '', '201307', '', 'mac01')
		Select * from dbo.fnGetCurrList('RMB', 'HKD', '201307', '', '')
		Select * from dbo.fnGetCurrList('AUD', 'HKD', '201307', '', 'aust01')		
	*/
	@pCompNo NVARCHAR(200),
	@pLang varchar(5)
)
AS
BEGIN
	SET @pLang = ISNULL(@pLang,'zh-TW')

	Declare @result nvarchar(MAX)='';

	Declare @tmpCompLst TABLE (CompName nvarchar(200));

	insert into @tmpCompLst
	Select ISNULL(lang.wValue,mc.wCName) as CompName
	from dbo.fnSplit(@pCompNo, ',') compno
	INNER JOIN mCompany mc ON compno.item = mc.wCompNo
	LEFT join mRptLang lang on 
	lang.wItemDesc = compno.item
	AND  lang.wFieldName = 'txtCompName' 
	AND lang.wType = 'GLOBAL' 
	AND lang.wLang = @pLang	
	ORDER by compno.RowId;

	WHILE (Select count(1) from @tmpCompLst) >0
	BEGIN
		Declare @tmpCompName nvarchar(200) = (Select top 1 CompName from @tmpCompLst );
		set @result = @result+','+@tmpCompName;
		delete top(1) from @tmpCompLst ;
	END;


	Select RIGHT(@result,LEN(@result)-1) as CompName
	RETURN;
END


GO
