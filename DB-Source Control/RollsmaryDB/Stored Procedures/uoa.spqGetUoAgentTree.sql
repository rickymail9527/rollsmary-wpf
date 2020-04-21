SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [uoa].[spqGetUoAgentTree] (
	@pAgentCodeIn varchar(14),
	@pDnAgentCodeIn varchar(14),
	@pExpiryYearMth varchar(6) = ''
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sAgentCode NVARCHAR(20),
		@sType VARCHAR(10)

	SELECT @sAgentCode = ma.wAgentCode,
		@sType = ma.wType
	FROM dbo.mAgent ma
	WHERE ma.wAgentCodeIn = @pAgentCodeIn

	IF (@sType != 'AGENT')
	BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn
		FROM dbo.mAgent ma
		WHERE ma.wAgentCode = @sAgentCode
			AND ma.wType = 'AGENT'
			AND ma.wStatus = 'A'
	END

	SELECT @sAgentCode = ma.wAgentCode,
		@sType = ma.wType
	FROM dbo.mAgent ma
	WHERE ma.wAgentCodeIn = @pDnAgentCodeIn

	IF (@sType != 'AGENT')
	BEGIN
		SELECT @pDnAgentCodeIn = wAgentCodeIn
		FROM dbo.mAgent ma
		WHERE ma.wAgentCode = @sAgentCode
			AND ma.wType = 'AGENT'
			AND ma.wStatus = 'A'
	END

	DECLARE @sAgentLevel INT = 0

	SELECT @sAgentLevel = wAgentLevel
	FROM mAgent WITH (NOLOCK)
	WHERE wAgentCodeIn = @pAgentCodeIn

	SELECT a.wAgentCode,
		a.wShareGrp,
		a.wCName AS wAgentCName
	FROM mAgentLevel al WITH (NOLOCK)
	INNER JOIN mAgent a WITH (NOLOCK)
		ON al.wLvlAgentCodeIn = a.wAgentCodeIn
	WHERE al.wAgentLevel > @sAgentLevel
		AND al.wAgentCodeIn = @pDnAgentCodeIn
		AND (
			(
				@pExpiryYearMth = ''
				AND al.wExpireYearMth = ''
				)
			OR @pExpiryYearMth BETWEEN al.wEffectYearMth AND CASE WHEN al.wExpireYearMth = '' THEN '999999' ELSE al.wExpireYearMth END
			)
	ORDER BY a.wAgentLevel
END



GO
