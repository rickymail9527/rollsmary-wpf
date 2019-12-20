Feature: SetCustomerFundIn
	SELECT * FROM [UnitTest].[Rollsmary].[TestFlow_Rm]
	WHERE wProcessGrp = 'SetCustomerFundIn' AND wEnvironment = 'LOCAL' AND wMethod != 'DataCompareResult'
	ORDER BY wStep;
	
Background:

	Given get steps from feature Scm of processGrp 'SetCustomerFundIn'

Scenario: Test SetCustomerFundIn

	Given do NewTelebetCustomer

	Given do EditCustPoint

	Given do SetCustomerLoginPw

	Given do TelebetFundInRequest

	Given do SetTransferCentre of Scm

	Given do TeleBetApprovalFundInComplete

	Given do SyncGameHistory

	Given do TelebetExit

	Given do DataCompare of Scm

	Given do SetTestFlowTranDel of Scm
