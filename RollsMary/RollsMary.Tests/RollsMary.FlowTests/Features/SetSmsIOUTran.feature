Feature: SetSmsIOUTran
	SELECT * FROM [UnitTest].[Rollsmary].[TestFlow_Rm]
	WHERE wProcessGrp = 'SetSmsIOUTran' AND wEnvironment = 'LOCAL'
	ORDER BY wStep;
	
Background:

	Given get steps from feature Sms of processGrp 'SetSmsIOUTran'

Scenario: Test SetSmsIOUTran

	Given do SetAgentLock by data of step 1

	Given do SetAgentLock by data of step 2

	Given do SetTransferCentre

	Given do SetTransferSMS

	Given do DataCompare of Sms

	Given do SetTestFlowTranDel of Sms
