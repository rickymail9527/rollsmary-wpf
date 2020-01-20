Feature: SetCustomerFundInWallet
	SELECT * FROM [UnitTest].[Rollsmary].[TestFlow_Rm]
	WHERE wProcessGrp = 'SetCustomerFundInWallet' AND wEnvironment = 'LOCAL' AND wMethod != 'DataCompareResult'
	ORDER BY wStep;
	
Background:

	Given get steps from feature Scm of processGrp 'SetCustomerFundInWallet'

Scenario: Test SetCustomerFundInWallet

	Given A new Telebet Customer

	Then withdrawal from local

	Then gunner bets 10000 at player, then client loses all

	Then customer cashout and leave
