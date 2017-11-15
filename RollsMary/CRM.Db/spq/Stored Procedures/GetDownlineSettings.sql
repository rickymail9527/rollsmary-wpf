--sp_helptext 'spq.GetDownlineSettings'


CREATE PROCEDURE [spq].[GetDownlineSettings]
(
	@pwAgentCodeIn VARCHAR(14),
	@pwForDownline INT,
	@pwUplineSettingType VARCHAR(5),
	@pPageSize INT = 999,
	@pPageNum INT = 1,
	@pwLangCd varchar(10) = 'en-gb'
)
AS
BEGIN
  
    SET NOCOUNT ON;
	
    -- Insert statements for procedure here
	IF @pwForDownline = 1 
	BEGIN
		SELECT
			*,1 AS wRecordCount
		FROM dbo.mAccountRelationshipDownlineSetting 
		where wAgentCodeIn = @pwAgentCodeIn;
	END
	ELSE
	BEGIN
	DECLARE @vAgentLevel INT,@vUplinerAgentCodeIn VARCHAR(14)
	SELECT @vAgentLevel = wAgentlevel  FROM RollsMary.dbo.mAgent WHERE wAgentCodeIn = @pwAgentCodeIn
	SELECT @vUplinerAgentCodeIn = wLvlAgentCodeIn FROM RollsMary.dbo.mAgentLevel 
		WHERE wAgentCodeIn = @pwAgentCodeIn	AND wAgentLevel = (@vAgentLevel - 1)

		IF (@pwUplineSettingType='DEF')
		BEGIN
			SELECT
				*,1 AS wRecordCount
			FROM dbo.mAccountRelationshipDownlineSetting
			where wAgentCodeIn = @vUplinerAgentCodeIn AND wDownlineAgentCodeIn IS NULL AND wUplineSettingsType = @pwUplineSettingType
		END
		ELSE
		BEGIN
			DECLARE @wUplineSettingsType VARCHAR(5)
			SET @wUplineSettingsType = (SELECT wUplineSettingsType FROM dbo.mAccountRelationshipDownlineSetting
											WHERE wAgentCodeIn = @vUplinerAgentCodeIn AND wDownlineAgentCodeIn = @pwAgentCodeIn)
			PRINT @wUplineSettingsType
			IF(LEN(@wUplineSettingsType)>0 AND @wUplineSettingsType='DEF')
				BEGIN
							SELECT
							*,1 AS wRecordCount
							FROM dbo.mAccountRelationshipDownlineSetting 
							where wAgentCodeIn = @vUplinerAgentCodeIn AND  wDownlineAgentCodeIn IS NULL AND wUplineSettingsType = 'DEF'
				END
			ELSE
				BEGIN
				
				SELECT
						*,1 AS wRecordCount
						FROM dbo.mAccountRelationshipDownlineSetting 
						where wAgentCodeIn = @vUplinerAgentCodeIn AND wDownlineAgentCodeIn = @pwAgentCodeIn AND wUplineSettingsType <> 'DEF'
					
				END
		END
	END

END;