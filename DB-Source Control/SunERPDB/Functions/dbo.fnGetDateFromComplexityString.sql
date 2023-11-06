SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnGetDateFromComplexityString] (
	/*
	 2019-09-17 11:45:35 用於轉換日期格式(暫時用於轉Blacklist_更新至2019-04-10.xlsx) ***s***

	 select [dbo].[fnGetDateFromComplexityString](N'2017/10/4-2017/10/3','FROM') AS wFrom 
	 select [dbo].[fnGetDateFromComplexityString](N'2017/10/4-2017/10/3','TO') AS wTo

	 select [dbo].[fnGetDateFromComplexityString](N'兩年(由2015/10/27-2017/10/26止)','TO') AS wFrom
	 select [dbo].[fnGetDateFromComplexityString](N'兩年(由2015/10/27-2017/10/26止)','TO') AS wTo

	 select [dbo].[fnGetDateFromComplexityString]( N'Saturday, September 03, 2016','TO') AS wTo

	*/
	@pComplexityString NVARCHAR(100),
	@pFromOrTo VARCHAR(10) --FROM/TO
)
RETURNS DATE
AS
BEGIN
	DECLARE @sEndIndex INT = 0
		   ,@sStartIndex INT = -1
		   ,@sSplitIndex INT = -1
		   ,@sMatchDateTimes INT = 0
		   ,@sRtnDate DATE
		   ,@sOrgComplexityString NVARCHAR(100) = @pComplexityString;

	DECLARE @sStartDateStr NVARCHAR(20)
		   ,@sEndDateStr NVARCHAR(20);

	--有一條Record需要特殊處理
	SELECT @pComplexityString = REPLACE(@pComplexityString,'2017-01-20~201*-01-19','2017-01-20~2019-01-19');

	SELECT
		@sMatchDateTimes = [dbo].[fnStringMatchTimes](@pComplexityString, '20[1-3][0-9]', 4)




	IF @sMatchDateTimes >= 1
	BEGIN
		SELECT
			@sEndIndex = CHARINDEX(')', @pComplexityString)
		   ,@sStartIndex = CHARINDEX('(', @pComplexityString)
		IF CHARINDEX(')', @pComplexityString) > 5
		BEGIN
			SELECT
				@pComplexityString = SUBSTRING(@pComplexityString, @sStartIndex + 1, @sEndIndex - @sStartIndex - 1)
		END
		ELSE
		BEGIN
			SELECT
				@pComplexityString = SUBSTRING(@pComplexityString, @sEndIndex + 1, LEN(@pComplexityString) - @sEndIndex)
		END
		--PRINT @pComplexityString
		SELECT
			@pComplexityString = [dbo].[fnReplaceString](@pComplexityString, N'[年月]', '.')
		SELECT
			@pComplexityString = [dbo].[fnReplaceString](@pComplexityString, N'[日]', '')

		SELECT @pComplexityString = REPLACE(@pComplexityString, N'//', '/')

		IF @sMatchDateTimes = 2
		BEGIN
			IF CHARINDEX('~', @pComplexityString) = 0 AND (CHARINDEX(N'到', @pComplexityString) > 0 OR CHARINDEX(N'至', @pComplexityString) > 0)
            BEGIN
				SELECT
					@pComplexityString = REPLACE(@pComplexityString, N'到', '~')
				SELECT
					@pComplexityString = REPLACE(@pComplexityString, N'至', '~')
		    END

			IF CHARINDEX('~', @pComplexityString) = 0
			BEGIN
				IF (SELECT  [dbo].[fnStringMatchTimes](@pComplexityString, '-', 1)) > 1
				BEGIN
					SELECT
							@pComplexityString = REPLACE(@pComplexityString, N'-201', '~201')
					SELECT
							@pComplexityString = REPLACE(@pComplexityString, N'-202', '~202')
					SELECT
							@pComplexityString = REPLACE(@pComplexityString, N'-203', '~203')
				END
				IF CHARINDEX('~', @pComplexityString) = 0
				BEGIN
					SELECT
						@pComplexityString = REPLACE(@pComplexityString, N'-', '~')
				END
			END



			SELECT
				@pComplexityString = [dbo].[fnReplaceString](@pComplexityString, '[^0-9/.~-]', '')

			SELECT
				@sSplitIndex = CHARINDEX('~', @pComplexityString);
			IF @sSplitIndex > 0
			BEGIN
				SELECT
					@sStartDateStr = SUBSTRING(@pComplexityString, 0, @sSplitIndex)
				SELECT
					@sEndDateStr = SUBSTRING(@pComplexityString, @sSplitIndex + 1, LEN(@pComplexityString) - @sSplitIndex);
			END
		END
		ELSE
		BEGIN
			SELECT
				@pComplexityString = [dbo].[fnReplaceString](@pComplexityString, '[^0-9/.-]', '')
			SELECT
				@sEndDateStr = @pComplexityString;
		END
	END
	ELSE
	BEGIN
		SELECT
			@pComplexityString = [dbo].[fnReplaceString](@pComplexityString, '[^0-9/.~-]', '')
		SELECT @sEndDateStr = @pComplexityString;
   END

	IF @pFromOrTo = 'FROM'
	BEGIN
		IF @sMatchDateTimes = 1
			OR ISNULL(@sStartDateStr, '') = ''
		BEGIN
			SELECT
				@sRtnDate = NULL
		END
		ELSE
		BEGIN
			SELECT
				@sRtnDate = TRY_PARSE(@sStartDateStr AS DATE);
		END

		IF @sRtnDate IS NULL
		BEGIN
				SELECT
					@sStartDateStr = [dbo].[fnReplaceString](@sStartDateStr, '[^0-9]', '')

				SELECT @sRtnDate = TRY_CONVERT (datetime, @sEndDateStr, 112)
		END
	END
	ELSE
	BEGIN
		IF ISNULL(@sEndDateStr, '') = ''
		BEGIN
			SELECT
				@sRtnDate = NULL
		END
		ELSE
		BEGIN
			SELECT
				@sRtnDate = TRY_PARSE(@sEndDateStr AS DATE);

			IF @sRtnDate IS NULL
			BEGIN
				SELECT @sRtnDate = TRY_PARSE(@sEndDateStr AS DATE USING 'lv-LV');
            END

			IF @sRtnDate IS NULL
			BEGIN
			   SELECT @sRtnDate = TRY_PARSE(@sOrgComplexityString AS DATE USING 'en-US');
			END
			
			IF @sRtnDate IS NULL
			BEGIN
				--如果包括31日, 有可能日期超了
				SELECT @sEndDateStr = REPLACE(@sEndDateStr, N'.31', '.30');
				SELECT @sRtnDate = TRY_PARSE(@sEndDateStr AS DATE);
		    END
			IF @sRtnDate IS NULL
			BEGIN
				SELECT
					@sEndDateStr = [dbo].[fnReplaceString](@sEndDateStr, '[^0-9]', '')

				SELECT @sRtnDate = TRY_CONVERT (datetime, @sEndDateStr, 112)
			END

		END
	END

	RETURN @sRtnDate;

END

GO
