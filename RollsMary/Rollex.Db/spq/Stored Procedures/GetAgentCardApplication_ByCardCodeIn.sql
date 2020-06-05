CREATE PROCEDURE [spq].[GetAgentCardApplication_ByCardCodeIn]
	@pCardCodeIn varchar(14),
	@pApplicationType char(1) = '',
	@pStatus char(1) = ''
AS
BEGIN
	SET NOCOUNT ON;


	SELECT
		aca.RowID, 
		aca.wCompNo, 
		aca.wFormNo,
		aca.wAgentCodeIn,
		aca.wAgentCode,
		aca.wAgentCode_Old,
		aca.wMainCardCodeIn, 
		aca.wCardCodeIn, 
		aca.wCardNo, 
		aca.wCName_First, 
		aca.wCName_Last, 
		aca.wEName_First, 
		aca.wEName_Last, 
		aca.wNameOnCard,
		aca.wGender,
		aca.wBirthDay, 
		aca.wTelCountryCode, 
		aca.wTelNo, 
		aca.wCreditAmt,
		aca.wCardCollection,
		aca.wIdNo,  
		aca.wRemark, 
		aca.wStatus, 
		aca.wApplicationType,
		aca.wCurDateTime,
		aca.wUpdBy, 
		aca.wUpdDt
	FROM
		eAgentCardApplication aca		
	WHERE 
		aca.wCardCodeIn = @pCardCodeIn
	AND (@pApplicationType = '' OR aca.wApplicationType = @pApplicationType)
	AND (@pStatus = '' OR aca.wStatus = @pStatus)

END