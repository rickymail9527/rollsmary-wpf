@ActionAccountRelationshipsAnalysis
Feature: ActionAccountRelationshipsAnalysis
	客戶關係分析


Background:
    Given AgentInfo setup db instance

Scenario: Test ActionAccountRelationshipsAnalysis

    Given load AccountRelationshipsAnalysis List

    Then  Pick a record to load and edit

    When I save ActionAccountRelationshipsAnalysis

    Then the result should be OK