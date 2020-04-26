Feature: SetCustomerFundIn
	SELECT * FROM [UnitTest].[Rollsmary].[TestFlow_Rm]
	WHERE wProcessGrp = 'SetCustomerFundIn' AND wEnvironment = 'LOCAL' AND wMethod != 'DataCompareResult'
	ORDER BY wStep;
	
Background:

	Given [SCM] get steps from feature Scm of processGrp 'SetCustomerFundIn'

Scenario: Test SetCustomerFundIn

	Given [SCM] A new Telebet Customer with assign credit 90000

	Then [SCM] fund in with no wallet

	Then [SCM] fund in approvalled

	Then [SCM] customer leave
