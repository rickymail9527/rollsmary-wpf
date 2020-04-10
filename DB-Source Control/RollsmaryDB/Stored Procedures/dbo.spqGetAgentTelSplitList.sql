SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetAgentTelSplitList] (@pTelNoStart VARCHAR(20))
AS
BEGIN
	CREATE TABLE #sAgentTelSplitList (
		wAgentCodeIn NVARCHAR(18),
		wAgentCode NVARCHAR(20),
		wTelSMS NVARCHAR(200)
		)

	DECLARE @wAgentCodeIn NVARCHAR(18),
		@wAgentCode NVARCHAR(20),
		@wTelSMS NVARCHAR(200)

	DECLARE cuAgent CURSOR FORWARD_ONLY
	FOR
	SELECT tsta.wAgentCodeIn,
		ma.wAgentCode,
		wTelSMS
	FROM dbo.tmpSplitTelAgent tsta
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = tsta.wAgentCodeIn
	ORDER BY tsta.wAgentCodeIn

	OPEN cuAgent

	FETCH NEXT
	FROM cuAgent
	INTO @wAgentCodeIn,
		@wAgentCode,
		@wTelSMS

	WHILE (@@FETCH_STATUS = 0)
	BEGIN
		INSERT INTO #sAgentTelSplitList
		SELECT @wAgentCodeIn,
			@wAgentCode,
			item
		FROM dbo.fnSplit(@wTelSMS, ',') fs
		WHERE item LIKE '%' + @pTelNoStart + '%'
		fetch next from cuAgent into @wAgentCodeIn, @wAgentCode, @wTelSMS
	END

	CLOSE cuAgent

	DEALLOCATE cuAgent

	DELETE tmpSplitAgentTelResult
	INSERT INTO dbo.tmpSplitAgentTelResult
	(
	    --RowID - this column value is auto-generated
	    wAgentCode,
	    wAgentCodeIn,
	    wTelSMS
	)
	SELECT wAgentCodeIn, wAgentCode,''''+REPLACE(wTelSMS,@pTelNoStart,@pTelNoStart+'-') FROM #sAgentTelSplitList

	--SELECT wAgentCodeIn,wAgentCode,''''+ wTelSMS
	SELECT wAgentCodeIn, wAgentCode, ''''+REPLACE(wTelSMS,@pTelNoStart,@pTelNoStart+'-')
	FROM #sAgentTelSplitList

	DROP TABLE #sAgentTelSplitList
END
GO
