
CREATE PROCEDURE [spq].[CRM_GetAgentAuthList_ByAgentCode_Booking]
(
	@pAgentCode nvarchar(20),
	@pwLangCd varchar(10) = 'en-GB'
)
AS
BEGIN
	SET NOCOUNT ON

	Select 
		wAgentCodeIn,
		CASE WHEN @pwLangCd = 'en-GB' THEN wEName ELSE wCName END AS wCName,
		wCName as ChName,
		wSex,
		wTel 
	FROM 
	RollsMary.dbo.mAgent 
	where 
	wAgentCode_Old = @pAgentCode
END