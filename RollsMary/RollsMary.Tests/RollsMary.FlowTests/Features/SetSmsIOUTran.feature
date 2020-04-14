Feature: SetSmsIOUTran
	SELECT * FROM [UnitTest].[Rollsmary].[TestFlow_Rm]
	WHERE wProcessGrp = 'SetSmsIOUTran' AND wEnvironment = 'LOCAL'
	ORDER BY wStep;
	
Background:

	Given [SMS] get steps from feature Sms of processGrp 'SetSmsIOUTran'

Scenario: Test SetSmsIOUTran

	Given [SMS] do SetAgentLock by data of step 1

	Given [SMS] do SetAgentLock by data of step 2

	Given [SMS] do SetTransferCentre

	Given [SMS] do SetTransferSMS

	Given [SMS] do DataCompare of Sms

	Given [SMS] do SetTestFlowTranDel of Sms
