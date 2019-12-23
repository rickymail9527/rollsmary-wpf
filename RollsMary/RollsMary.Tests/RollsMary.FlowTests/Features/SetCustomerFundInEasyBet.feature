Feature: SetCustomerFundInEasyBet
	SELECT * FROM [UnitTest].[Rollsmary].[TestFlow_Rm]
	WHERE wProcessGrp = 'SetCustomerFundInEasyBet' AND wEnvironment = 'LOCAL' AND wMethod != 'DataCompareResult'
	ORDER BY wStep;
	
Background:

	Given get steps from feature Scm of processGrp 'SetCustomerFundInEasyBet'

Scenario: Test SetCustomerFundInEasyBet

	Given A new Telebet Customer with assign credit 90000

	Then fund in with no wallet (easy bet)

	Then fund in approvalled (easy bet)

	Then customer leave

