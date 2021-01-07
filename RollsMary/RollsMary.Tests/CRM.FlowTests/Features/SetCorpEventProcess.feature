@SetCorpEventProcess
Feature: SetCorpEventProcess

Background:

	Given get steps from feature marketing of processGrp 'SetCorpEventProcess'

Scenario: Test SetCorpEventProcess

	Given do SetCorpEvent with remark 'Testing other else'

	Given do DataCompare

	Given do SetTestFlowTranDel
