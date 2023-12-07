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
SetTransferCentre -	Rolling		'RTC'
SetTransferCentre -	BPlay		'BTC'
SetTransferCentre - CRM			'CTC'
SetTransferCentre - 交易碼		'DTC'
SetTransferCentreRollBack -		'TRB'
SetTelebetExchange				'TBE'
SetTelebetFundOut				'TBO'
SetTelebetRolling				'TRT'
SetTelebetRolling_Settlement	'TRM'
eSettleInstantLog				'INS'

SCMv3電投入場					'TBT'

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
Agent Type Import Batch No		'ATI'

一條龍交易						'RCO'
一條龍貨幣還原					'RCC'
一條龍轉碼						'RCL'
一條龍提單						'RCW'
一條龍存單						'RCI'
一條龍退上月碼					'RCR'
一條龍退回POKER					'RCP'

場面V3 - PitTran					'PIT'
CreditApplication				'CA'

PROGRAM 交易						'PCE'
PROGRAM 交易	推薦人				'PER'
SetCashTransferRefundExchange	'CTR'

喜好 PreferenceTran				'PRE'

QRCODE REQUEST					'QRR'
集團資產項目管理					'APT'
信貸V4							'CC'
RolipadV2						'RLP'
現金M							'CHL'
實名客人管理						'CUM'
PITSUPPORT					    'PST'

推薦人轉帳						'REC'

審批保留日息						'HCI'

審批 提轉免批限額					'RAR'

MTB - BH
V1
存卡買賣黑碼						'CTB'

A數提卡開工						'TAC'
B數提卡開工						'TBC'
A數離場交易						'TAE'		
B數離場交易						'TBE'
		
V2
買點								'EBC'
賣點								'ESC'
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
