Feature: SetCustomerFundInWallet
	SELECT * FROM [UnitTest].[Rollsmary].[TestFlow_Rm]
	WHERE wProcessGrp = 'SetCustomerFundInWallet' AND wEnvironment = 'LOCAL' AND wMethod != 'DataCompareResult'
	ORDER BY wStep;
	
Background:

	Given [SCM] get steps from feature Scm of processGrp 'SetCustomerFundInWallet'

Scenario: Test SetCustomerFundInWallet

	Given [SCM] A new Telebet Customer

	Then [SCM] withdrawal from local

	Then [SCM] gunner bets 10000 at player, then client loses all

	Then [SCM] customer cashout and leave
