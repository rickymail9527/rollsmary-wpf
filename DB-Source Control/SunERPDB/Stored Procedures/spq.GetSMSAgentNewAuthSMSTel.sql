SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSMSAgentNewAuthSMSTel]
(
    @pAgentCodeIn VARCHAR(14) = ''
)

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @pAccount VARCHAR(MAX) = '',
		@pCommission VARCHAR(MAX) = '',
		@pRolling VARCHAR(MAX) = '',
		@pIOU VARCHAR(MAX) = '',
		@pStore VARCHAR(MAX) = '',
		@pExpense VARCHAR(MAX) = '',
		@pPromo VARCHAR(MAX) = '',
		@pOther VARCHAR(MAX) = '';

	SELECT
		@pAccount = COALESCE(IIF(@pAccount = '', @pAccount, @pAccount + ', '), '') + CONCAT('+'+t.wDialCode, t.wTel)
	FROM RollsMary.dbo.eUsrSMSTel AS t WITH (NOLOCK)
	WHERE t.wAgentCodeIn = @pAgentCodeIn AND t.wSMSGrp = 'SMS_GRP_ACCOUNT'

	SELECT
		@pCommission = COALESCE(IIF(@pCommission = '', @pCommission, @pCommission + ', '), '') + CONCAT('+'+t.wDialCode, t.wTel)
	FROM RollsMary.dbo.eUsrSMSTel AS t WITH (NOLOCK)
	WHERE t.wAgentCodeIn = @pAgentCodeIn AND t.wSMSGrp = 'SMS_GRP_COMMISSION'

	SELECT
		@pRolling = COALESCE(IIF(@pRolling = '', @pRolling, @pRolling + ', '), '') + CONCAT('+'+t.wDialCode, t.wTel)
	FROM RollsMary.dbo.eUsrSMSTel AS t WITH (NOLOCK)
	WHERE t.wAgentCodeIn = @pAgentCodeIn AND t.wSMSGrp = 'SMS_GRP_ROLLING'

	SELECT
		@pIOU = COALESCE(IIF(@pIOU = '', @pIOU, @pIOU + ', '), '') + CONCAT('+'+t.wDialCode, t.wTel)
	FROM RollsMary.dbo.eUsrSMSTel AS t WITH (NOLOCK)
	WHERE t.wAgentCodeIn = @pAgentCodeIn AND t.wSMSGrp = 'SMS_GRP_IOU'

	SELECT
		@pStore = COALESCE(IIF(@pStore = '', @pStore, @pStore + ', '), '') + CONCAT('+'+t.wDialCode, t.wTel)
	FROM RollsMary.dbo.eUsrSMSTel AS t WITH (NOLOCK)
	WHERE t.wAgentCodeIn = @pAgentCodeIn AND t.wSMSGrp = 'SMS_GRP_STORE'

	SELECT
		@pExpense = COALESCE(IIF(@pExpense = '', @pExpense, @pExpense + ', '), '') + CONCAT('+'+t.wDialCode, t.wTel)
	FROM RollsMary.dbo.eUsrSMSTel AS t WITH (NOLOCK)
	WHERE t.wAgentCodeIn = @pAgentCodeIn AND t.wSMSGrp = 'SMS_GRP_EXPENSE'

	SELECT
		@pPromo = COALESCE(IIF(@pPromo = '', @pPromo, @pPromo + ', '), '') + CONCAT('+'+t.wDialCode, t.wTel)
	FROM RollsMary.dbo.eUsrSMSTel AS t WITH (NOLOCK)
	WHERE t.wAgentCodeIn = @pAgentCodeIn AND t.wSMSGrp = 'SMS_GRP_PROMO'

	SELECT
		@pOther = COALESCE(IIF(@pOther = '', @pOther, @pOther + ', '), '') + CONCAT('+'+t.wDialCode, t.wTel)
	FROM RollsMary.dbo.eUsrSMSTel AS t WITH (NOLOCK)
	WHERE t.wAgentCodeIn = @pAgentCodeIn AND t.wSMSGrp = 'SMS_GRP_OTHER'

	SELECT 
		@pAccount AS 'AccountTel',
		@pCommission AS 'CommssionTel',
		@pRolling AS 'RollingTel',
		@pIOU AS 'IouTel',
		@pStore AS 'StoreTel',
		@pExpense AS 'ExpenseTel',
		@pPromo AS 'PromoTel',
		@pOther AS 'OtherTel'


END
GO
