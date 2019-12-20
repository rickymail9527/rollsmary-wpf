Feature: SetCustomerFundInWallet
	SELECT * FROM [UnitTest].[Rollsmary].[TestFlow_Rm]
	WHERE wProcessGrp = 'SetCustomerFundInWallet' AND wEnvironment = 'LOCAL' AND wMethod != 'DataCompareResult'
	ORDER BY wStep;
	
Background:

	Given get steps from feature Scm of processGrp 'SetCustomerFundInWallet'

Scenario: Test SetCustomerFundInWallet

	Given do NewTelebetCustomer

	Given do SetCustomerLoginPw

	Given do SetProcessTelebetWalletTran

	Given do SetTransferCentre of Scm

	Given do SetProcessTelebetWalletTranUpdate

	Given do telebetAssignPoint

	Given do SyncGameHistory

	Given do telebetFundInFromEasyBet

	Given do syncGameHistoryOther

	Given do syncGameHistoryOnBet

	Given do TelebetExit

	Given do SetTelebetWalletCashout

	Given do DataCompare of Scm

	Given do SetTestFlowTranDel of Scm
