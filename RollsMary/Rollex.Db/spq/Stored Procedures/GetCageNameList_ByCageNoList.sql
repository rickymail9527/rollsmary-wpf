
CREATE PROCEDURE [spq].[GetCageNameList_ByCageNoList]
(
	/*
		EXEC [spq].[GetCageNameList_ByCageNoList] '1000000001,1000000002,1500000001,1600000001,1800000001,1900000001,2100000001,2200000001,2300000001,2400000001,2500000001,2600000001,2700000001,2800000001,2900000001,3000000001,3100000001,3300000001,3400000001,3500000001,3600000001,3700000001,3800000001,4000000001,5000000001,6000000001,6100000001,6200000001,7000000001,8000000001,8500000001,8600000001,9000000001,9500000001,9600000001', 'zh-TW'	
	*/
	@pCageCodeIn NVARCHAR(2000),
	@pLang varchar(5)
)
AS
BEGIN
	Declare @result nvarchar(MAX)
	/*
	DECLARE @sCageLst TABLE 
	(
		CageName nvarchar(2000)
	);
	SELECT * FROM @sCageLst
	RETURN
	--*/

	SET @pLang = ISNULL(@pLang,'zh-TW')

	
	SELECT @result = COALESCE(@result+ ',', '')+cast(ISNULL(lang.wValue,mc.wCageCodeIn) as nvarchar)
	from dbo.fnSplit(@pCageCodeIn, ',') cage
	INNER JOIN dbo.mCage mc ON cage.item = mc.wCageCodeIn
	LEFT join mRptLang lang on 
	lang.wItemDesc = cage.item
	AND  lang.wFieldName = 'txtCageName' 
	AND lang.wType = 'GLOBAL' 
	AND lang.wLang = 'zh-TW'
	ORDER by cage.RowId;

	
	Select @result AS CageName
	
END