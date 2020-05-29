SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentAccTypeInfoByAgentCodeInV4]
(
/*
版面： 手動編輯會籍功能優化->取得戶口 會籍信息 
RollsMary.Agent\ViewModel\Popup\PopupAgentAccountTypeDtlViewModel.cs
--OP#35292 2020-05-21_17:28:11
exec [SUNERP].[spq].[GetAgentAccTypeInfoByAgentCodeInV4] '1000010209'
*/
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT ma.wAgentCodeIn AS AgentCodeIn , ISNULL(aat.AccountType, ma.wAccountType) AS AccountType, 
		 aat.RuleGroup,CAST(CASE WHEN aat.RuleGroup = 'SHARE' THEN N'股東' ELSE aat.RuleGroup END  AS nvarchar(200)) AS RuleGroupTitle,
		 aat.MemberDate, aat.LevelDate
		FROM Rollsmary.dbo.mAgent AS ma
		LEFT JOIN SUNERP.dbo.AgentAccType AS aat ON aat.AgentCodeIn = ma.wAgentCodeIn
		WHERE ma.wAgentCodeIn = @pAgentCodeIn;

END

GO
