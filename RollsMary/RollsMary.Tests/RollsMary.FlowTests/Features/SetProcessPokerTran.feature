Feature: SetProcessPokerTran
	SELECT * FROM [UnitTest].[Rollsmary].[TestFlow_Rm]
	WHERE wProcessGrp = 'SetProcessPokerTran' AND wEnvironment = 'LOCAL'
	ORDER BY wStep;

Background:

	Given get steps from feature Poker of processGrp 'SetProcessPokerTran'

Scenario: Test SetProcessPokerTran

	Given do SetProcessPokerAddCapitalRequest
	
	Given do GetPokerTranCentreRequest

	Given do SetPokerTranCentreApproval

	Given do GetPokerTranLst

	Given do GetPokerTranAgentLst

	Given do SetProcessPokerTranAgent by data of step 8

	Given do SetProcessPokerTranAgent by data of step 9

	Given do SetProcessPokerTranAgent by data of step 10

	Given do SetRollingV2 by data of step 11

	Given do GetRollTranDtl_ByGuid by data of step 12

	Given do SetTransferSMS by data of step 13

	Given do SetRollingV2 by data of step 14

	Given do GetRollTranDtl_ByGuid by data of step 15

	Given do SetTransferSMS by data of step 16

	Given do SetRollingCentrePoker

	Given do GetRollTranDtl_ByGuid by data of step 18

	Given do SetTransferSMS by data of step 19

	Given do SetRollingCentreExchange

	Given do GetRollTranDtl_ByGuid by data of step 21

	Given do SetTransferSMS by data of step 22

	Given do DataCompare of Poker

	Given do SetTestFlowTranDel of Poker
