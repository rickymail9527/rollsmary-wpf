Feature: SetCustomerFundInEasyBet
	SELECT * FROM [UnitTest].[Rollsmary].[TestFlow_Rm]
	WHERE wProcessGrp = 'SetCustomerFundInEasyBet' AND wEnvironment = 'LOCAL' AND wMethod != 'DataCompareResult'
	ORDER BY wStep;
	
Background:

	Given [SCM] get steps from feature Scm of processGrp 'SetCustomerFundInEasyBet'

Scenario: Test SetCustomerFundInEasyBet

	Given [SCM] A new Telebet Customer with assign credit 90000

	Then [SCM] fund in with no wallet (easy bet)

	Then [SCM] fund in approvalled (easy bet)

	Then [SCM] customer leave

