SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetGuid] (
	@pMainCompNo int, 
	@pActionType varchar(3)
	--@pLineGrp varchar(10)
)
/*
eBPlayCancelExchangeProcess -	'BCP'
eBPlayExchangeProcess -			'BEP'
SetBPlay -						'BPT'
SetBPlayExchange -				'BPE'
SetForeign -					'SFN'
SetProcessMonthlyInterest -		'MTI'
SetSettleTranPaid -				'STP'
SetTransferCentre -				'STC'
SetTransferCentre - CRM			'CTC'
SetTransferCentreRollBack -		'TRB'
SetTelebetExchange				'TBE'
SetTelebetFundOut				'TBO'
SetTelebetRolling				'TRT'
SetTelebetRolling_Settlement	'TRM'
eSettleInstantLog				'INS'

即出								'INS'
eTelebetAgentWalletTran			'TBW'


轉碼管理							'RLV'
賬房轉碼							'CRL'
賬房轉碼	- BPlay					'BRL'
賬房轉碼	- TelBet				'TRL'
賬房轉碼	- TelBet Bplay			'TBR'
賬房轉碼	- 離場					'CRC'
團M轉碼							'BGM'
匯款交易							'ERT'

API TG Transfer					'TGT'
EMI								'EMI'
SUN Transfer 一熊				'SUN'
Agent Type Import Batch No			'ATI'
*/
RETURNS varchar(30)
AS
BEGIN
	DECLARE	@sGuid varchar(30)
	DECLARE @sCompNoStr varchar(4)

	IF (@pMainCompNo = 0)
	BEGIN
		SET @sCompNoStr = '0000'
	END
	ELSE
	BEGIN
		SET @sCompNoStr = Left(convert(varchar(4), @pMainCompNo) +'00',4)
	END

	SET @sGuid = FORMAT(DATEADD(HOUR, 8, GETUTCDATE()), 'yyyyMMddHHmmssfff') + '_' + @sCompNoStr + '_' + @pActionType-- + (CASE WHEN @pLineGrp !='' THEN '_' + @pLineGrp ELSE '' END)
	
	RETURN @sGuid;
END


GO
