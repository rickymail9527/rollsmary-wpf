SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAddressList] 
	/*
		-- Get all country record w/o Level 1 ~ 4 (Province, county, city, street)
		EXEC [spq].[GetAddressList] 3,'CHN','10000000010019'


		-- Get specific country record with detail address (Level 1 ~4)
		EXEC [spq].[GetAddressList] 1,'CHN',''

		-- Get specific level record with upper level row id provided 
		EXEC [spq].[GetAddressList] 3,'CHN','10000000010124'
	*/
	@pLevel int,
	@pCountryCode char(3),
	@pRefCode varchar(16)
AS
BEGIN
	SET NOCOUNT ON

	Declare @index int
	Declare @level int

	declare @sRtnList as TABLE
	(
    	RowID					bigint,
		wRefID					bigint,
        wCountryCode			varchar(14),
		wCName					nvarchar(100),
		wEName					varchar(100),
		wLevel					int,
		wSeqNo					int
	)

	--Validation , Check Reference Code level is just 1 level upper than pLevel
	IF (ISNULL(@pRefCode,'') != '')
	BEGIN
		Select @level = wLevel + 1 From dbo.mCountryDtl mcd where (CONVERT(bigint,@pRefCode) = mcd.RowID)
		IF (@level != @pLevel)
		BEGIN
			Select * from @sRtnList
			Return 
		END
	END

	Insert INTO @sRtnList
				(RowID,wRefID,wCountryCode,wCName,wEName,wLevel,wSeqNo)
		SELECT
		   [RowID]
		  ,CONVERT(bigint,0) AS [wRefID]
		  ,[wCountryCode]
		  ,[wCName]
		  ,[wEName]
		  ,0 AS wLevel
		  ,[wSeqNo]
		FROM [dbo].[mCountry] m
		where m.wCountryCode = @pCountryCode OR @pCountryCode = '';

	SET @index = 1
	WHILE (@index <= @pLevel)
	BEGIN
		Insert INTO @sRtnList
				(RowID,wRefID,wCountryCode,wCName,wEName,wLevel,wSeqNo)
		SELECT
		   mcd.RowID
		  ,mcd.wRefRID
		  ,mcd.wCountryDtlCode
		  ,mcd.wCName + mcd.wCSuffix AS wCName
		  ,mcd.wEName
		  ,mcd.wLevel
		  ,0 AS wSeqNo
		FROM [dbo].[mCountryDtl] mcd
		INNER JOIN @sRtnList r ON r.RowID = mcd.wRefRID AND r.wLevel = (@index - 1)
		where mcd.wLevel = @index

		SET @index = @index + 1
	END

	Select 
		RowID,wRefID,wCountryCode,wCName,wEName,wLevel,wSeqNo
	From
		@sRtnList
	where (@pRefCode = '' OR CONVERT(bigint,@pRefCode) = wRefID)
	Order by wLevel,wSeqNo

		
END


GO
