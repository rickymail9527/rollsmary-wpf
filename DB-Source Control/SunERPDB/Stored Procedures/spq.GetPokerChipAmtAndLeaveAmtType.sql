SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spq].[GetPokerChipAmtAndLeaveAmtType]
   
AS 
    BEGIN
     SELECT 
	 lui.RecType,
	 lui.RecCode,
	 lui.Title
	 FROM dbo.LookUpItem AS lui WHERE 
	 lui.RecType in ('POKER_CAPITAL_TYPE','POKER_LEAVE_ACTION','POKER_LEAVE_TYPE') AND lui.RecStatus = 'A'
    END;
GO
