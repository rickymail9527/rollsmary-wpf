Feature: SetCustomerFundInWalletEasyBet
	SELECT * FROM [UnitTest].[Rollsmary].[TestFlow_Rm]
	WHERE wProcessGrp = 'SetCustomerFundInWalletEasyBet' AND wEnvironment = 'LOCAL' AND wMethod != 'DataCompareResult'
	ORDER BY wStep;
	
Background:

	Given get steps from feature Scm of processGrp 'SetCustomerFundInWalletEasyBet'

Scenario: Test SetCustomerFundInWalletEasyBet

	Given A new Telebet Customer

	Then withdrawal from local

	Then gunner bets 10000 at player, then client loses all (easy bet)

	Then customer cashout and leave
