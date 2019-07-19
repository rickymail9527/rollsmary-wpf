CREATE PROCEDURE [spq].[GetAgentCardByCardNo]
(
	@pCardNo	VARCHAR(50)
)
AS
BEGIN
	SELECT * FROM mAgentCard WHERE wStatus = 'A' AND wCardNo = @pCardNo
END