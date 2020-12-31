Feature: SetCustomerFundInWalletEasyBet
	SELECT * FROM [UnitTest].[Rollsmary].[TestFlow_Rm]
	WHERE wProcessGrp = 'SetCustomerFundInWalletEasyBet' AND wEnvironment = 'LOCAL' AND wMethod != 'DataCompareResult'
	ORDER BY wStep;
	
Background:

	Given [SCM] get steps from feature Scm of processGrp 'SetCustomerFundInWalletEasyBet'

Scenario: Test SetCustomerFundInWalletEasyBet

	Given [SCM] A new Telebet Customer

	Then [SCM] withdrawal from local

	Then [SCM] gunner bets 10000 at player, then client loses all (easy bet)

	Then [SCM] customer cashout and leave
