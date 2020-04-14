Feature: SetProcessPokerTran
	SELECT * FROM [UnitTest].[Rollsmary].[TestFlow_Rm]
	WHERE wProcessGrp = 'SetProcessPokerTran' AND wEnvironment = 'LOCAL'
	ORDER BY wStep;

Background:

	Given [POKER] get steps from feature Poker of processGrp 'SetProcessPokerTran'

Scenario: Test SetProcessPokerTran

	Given [POKER] fund in 100000 and prepare send SMS

	Then [POKER] agent set process poker tran of 200000

	Then [POKER] set rolling (step 11, 12, 13)

	Then [POKER] set rolling (step 14, 15, 16)

	Then [POKER] set rolling centre poker

	Then [POKER] set rolling centre exchange

	Then [POKER] end process
