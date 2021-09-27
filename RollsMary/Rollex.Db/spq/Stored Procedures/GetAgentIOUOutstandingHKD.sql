CREATE PROCEDURE [spq].[GetAgentIOUOutstandingHKD] 
(
@pAgentCodeIn	 as varchar(14)=''
)
WITH RECOMPILE
AS
BEGIN
	SET NOCOUNT ON;
	SELECT SUM(wOutstandingHKD) AS wTotOutstandingHKD FROM mAgentIOU WHERE wAgentCodeIn = @pAgentCodeIn
END