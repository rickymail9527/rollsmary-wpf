SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCageNameList_ByCageNoList]
(
	/*
		EXEC [spq].[GetCageNameList_ByCageNoList] 
		'1000000001,1000000002,6200000001,4000000001,5000000001,1800000001,6100000001,7000000001,9000000001,1600000001,8600000001,2100000001,2900000001,2300000001,2500000001,2800000001,8000000001,8500000001,2700000001,3500000001,4200000001,3100000001,5100000001,3000000001,3300000001,3400000001,3900000001,3600000001,3700000001,4100000001,3800000001,9500000001,9700000001,9600000001,6000000001,2200000001,2600000001,2400000001,1900000001,1500000001',
		 'ja-JP'
		 EXEC [spq].[GetCageNameList_ByCageNoList] 
		'',
		 'ja-JP'	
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
	
	IF (isnull(@pCageCodeIn, '') <> '')
	BEGIN
		SELECT @result = COALESCE(@result+ ',', '')+cast(ISNULL(lang.wValue,mc.wCageCodeIn) as nvarchar)
		from dbo.fnSplit(@pCageCodeIn, ',') cage
		INNER JOIN dbo.mCage mc ON cage.item = mc.wCageCodeIn
		LEFT join mRptLang lang on 
		lang.wItemDesc = cage.item
		AND  lang.wFieldName = 'txtCageName' 
		AND lang.wType = 'GLOBAL' 
		AND lang.wLang = @pLang
		ORDER by cage.RowId;
	END
	ELSE BEGIN
		SELECT @result = wValue from mRptLang 
		WHERE wFieldName = 'txtCageName' 
		AND wItemDesc = '' 
		AND	wLang = @pLang
	END
	
	Select @result AS CageName
	
END






GO
