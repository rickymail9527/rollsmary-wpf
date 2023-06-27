SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSDisplayTypeList]
(
	@pRecSources VARCHAR(20)='SUNERP',
	@pCategories VARCHAR(100)='GENERAL'
)
/*
	Description:
	************
	This SP is used to get a list of SMSDisplayTypes based on RecType given

	Remarks: 
	********
	
	Example Execution:
	******************
	EXEC [SUNERP].[spq].[GetSMSDisplayTypeList]


	*/
AS
BEGIN
	DECLARE @sRecSources VARCHAR(20),
			@sCategories VARCHAR(100)

	SET @sRecSources = ISNULL(@pRecSources, '')
	DECLARE @selectedRecSources TABLE(
		RecSource VARCHAR(50)
	)
	IF @sRecSources <> ''
	BEGIN
	INSERT INTO
		@selectedRecSources
	SELECT item FROM dbo.fnSplit(@pRecSources,'|') WHERE item <> ''
	END

	SET @sCategories = ISNULL(@pCategories, '')
	DECLARE @selectedCategories TABLE(
		Category VARCHAR(50)
	)
	IF @sCategories <> ''
	BEGIN
	INSERT INTO
		@selectedCategories
	SELECT item FROM dbo.fnSplit(@pCategories,'|') WHERE item <> ''
	END
    SELECT 
		dt.RowID,
		dt.DisplayType,
		dt.Title,
		dt.Category,
		dt.RecStatus
	FROM dbo.SMSDisplayType dt
	WHERE
		dt.RecStatus = 'A'
	AND
		(@sRecSources = '' OR EXISTS(SELECT 1 FROM @selectedRecSources srs WHERE srs.RecSource = dt.RecSource))
	AND
		(@sCategories = '' OR EXISTS(SELECT 1 FROM @selectedCategories sc WHERE sc.Category = dt.Category))
	ORDER BY dt.Seq;
END
GO
