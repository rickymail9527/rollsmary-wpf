Feature: SetProcessPokerTran
	SELECT * FROM [UnitTest].[Rollsmary].[TestFlow_Rm]
	WHERE wProcessGrp = 'SetProcessPokerTran' AND wEnvironment = 'LOCAL'
	ORDER BY wStep;

Background:

	Given [POKER] get steps from feature Poker of processGrp 'SetProcessPokerTran'

Scenario: Test SetProcessPokerTran

	Given [POKER] fund in poker 100000 and send sms

	Then [POKER] agent check-in poker with caption 200000

	Then [POKER] rolling 200000 at cage and send sms (step 11, 12, 13)

	Then [POKER] rolling 100000 at cage and send sms (step 14, 15, 16)

	Then [POKER] fund out poker chip 200000 at cage and send sms

	Then [POKER] leave at cage and exchange chip 100000

	Then [POKER] agent check-out poker and leave

	Then [POKER] end process
