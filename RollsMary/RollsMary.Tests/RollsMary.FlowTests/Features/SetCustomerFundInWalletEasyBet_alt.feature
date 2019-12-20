Feature: SetCustomerFundInWalletEasyBet_alt
	在綜合借貸: 選擇"提款, 地區選 "本地"
	在Gunner site , Gunner 替賭客下注1萬買閑, 賭客輸了1萬
	在Gunner site , Gunner 替賭客下注1萬買閑, 賭客輸了1萬
	離場
	交還柴盒
	
Background:

	Given get steps from feature Scm of processGrp 'SetCustomerFundInWalletEasyBet'

Scenario: Test SetCustomerFundInWalletEasyBet_alt

	Given do SetCustomerFundInWalletEasyBet Start

	Given do SyncGameHistory Alter

	Given do syncGameHistoryOnBet Alter

	Given do TelebetExit Alter

	Given do SetTelebetWalletCashout Alter
