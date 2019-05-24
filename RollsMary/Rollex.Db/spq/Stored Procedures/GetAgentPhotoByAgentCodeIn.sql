CREATE PROCEDURE [spq].[GetAgentPhotoByAgentCodeIn]
(
	@pAgentCodeIn	VARCHAR(14)
)
AS
BEGIN
	SELECT * FROM mAgentPhoto WHERE wAgentCodeIn = @pAgentCodeIn
END
