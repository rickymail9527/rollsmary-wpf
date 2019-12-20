Feature: SetCustomerFundInEasyBet
	SELECT * FROM [UnitTest].[Rollsmary].[TestFlow_Rm]
	WHERE wProcessGrp = 'SetCustomerFundInEasyBet' AND wEnvironment = 'LOCAL' AND wMethod != 'DataCompareResult'
	ORDER BY wStep;
	
Background:

	Given get steps from feature Scm of processGrp 'SetCustomerFundInEasyBet'

Scenario: Test SetCustomerFundInEasyBet

	Given do NewTelebetCustomer

	Given do SetCustomerLoginPw

	Given do EditCustPoint

	Given do SetPropsChipTran

	Given do SetTransferCentre of Scm

	Given do SetPropsChipTranUpdate

	Given do ERollTranRecordInsertXML

	Given do SetAgentFollowForMDClient

	Given do PropsChipFundIn

	Given do EasybetFundInRequest

	Given do SetProcessTelebetWalletTran

	Given do SetTransferCentreMember

	Given do TeleBetApprovalFundInComplete

	Given do SyncGameHistory

	Given do TelebetExit

	Given do DataCompare of Scm

	Given do SetTestFlowTranDel of Scm

