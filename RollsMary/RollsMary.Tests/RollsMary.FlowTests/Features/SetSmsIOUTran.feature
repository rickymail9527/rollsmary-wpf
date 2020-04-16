Feature: SetSmsIOUTran
	SELECT * FROM [UnitTest].[Rollsmary].[TestFlow_Rm]
	WHERE wProcessGrp = 'SetSmsIOUTran' AND wEnvironment = 'LOCAL'
	ORDER BY wStep;
	
Background:

	Given [SMS] get steps from feature Sms of processGrp 'SetSmsIOUTran'

Scenario: Test SetSmsIOUTran

	Given [SMS] lock agent (step 1, 2)

	Given [SMS] agent loan marker and send sms

	Given [SMS] finish
