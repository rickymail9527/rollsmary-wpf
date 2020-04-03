Feature: SetCustomerFundIn
	SELECT * FROM [UnitTest].[Rollsmary].[TestFlow_Rm]
	WHERE wProcessGrp = 'SetCustomerFundIn' AND wEnvironment = 'LOCAL' AND wMethod != 'DataCompareResult'
	ORDER BY wStep;
	
Background:

	Given get steps from feature Scm of processGrp 'SetCustomerFundIn'

Scenario: Test SetCustomerFundIn

	Given A new Telebet Customer with assign credit 90000

	Then fund in with no wallet

	Then fund in approvalled

	Then customer leave
