Feature: SetCustomerFundInWalletEasyBet
	SELECT * FROM [UnitTest].[Rollsmary].[TestFlow_Rm]
	WHERE wProcessGrp = 'SetCustomerFundInWalletEasyBet' AND wEnvironment = 'LOCAL' AND wMethod != 'DataCompareResult'
	ORDER BY wStep;
	
Background:

	Given get steps from feature Scm of processGrp 'SetCustomerFundInWalletEasyBet'

Scenario: Test SetCustomerFundInWalletEasyBet

	Given do NewTelebetCustomer

	Given do SetCustomerLoginPw

	Given do SetProcessTelebetWalletTran

	Given do SetTransferCentre of Scm

	Given do SetProcessTelebetWalletTranUpdate

	Given do telebetAssignPoint

	Given do SyncGameHistory

	Given do syncGameHistoryOnBet

	Given do TelebetExit

	Given do SetTelebetWalletCashout

	Given do DataCompare of Scm

	Given do SetTestFlowTranDel of Scm
