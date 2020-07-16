SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetSpecificCommissionApplicationSettleItemSetMap]
(   
	  @pAppRID BIGINT,
	  @pSettleItemSetRIDs VARCHAR(MAX),
	  @pUpdBy BIGINT,
	  @pUpdDt DATETIME2
)
AS
BEGIN
SET NOCOUNT ON
	DECLARE @sSettleItemSetRIDs VARCHAR(MAX),
			@sNow DATETIME2 = ISNULL(@pUpdDt, dbo.fnUTC8Now())

	SET @sSettleItemSetRIDs = ISNULL(@pSettleItemSetRIDs, '')

	DECLARE @sSettleItemSet TABLE(
		SettleItemSetRID BIGINT
	)
	IF @sSettleItemSetRIDs <> ''
	BEGIN
	INSERT INTO
		@sSettleItemSet
	SELECT CAST(item AS BIGINT) FROM dbo.fnSplit(@sSettleItemSetRIDs,'|') WHERE item <> ''
	END

	INSERT INTO
		[dbo].[SpecificCommissionApplicationSettleItemSetMap]
	SELECT
		@pAppRID,
		SettleItemSetRID,
		@sNow,
		@pUpdBy,
		@sNow,
		@pUpdBy
	FROM
		@sSettleItemSet tmp
	WHERE
		NOT EXISTS(SELECT 1 FROM [dbo].[SpecificCommissionApplicationSettleItemSetMap] scasism WHERE AppRID = @pAppRID AND scasism.SettleItemSetRID = tmp.SettleItemSetRID)

	UPDATE
		scasism
	SET
		UpdDt = @sNow,
		UpdBy = @pUpdBy
	FROM
		@sSettleItemSet tmp
	INNER JOIN
		[dbo].[SpecificCommissionApplicationSettleItemSetMap] scasism
	ON
		scasism.AppRID = @pAppRID AND tmp.SettleItemSetRID = scasism.SettleItemSetRID
END
GO
