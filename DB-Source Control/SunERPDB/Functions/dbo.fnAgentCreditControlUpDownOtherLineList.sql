SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnAgentCreditControlUpDownOtherLineList]
(
/*
  [信貸] 信貸部外團list
  外線跟OP#35278: Created by Joe Au Yeung. Last updated on 2019-11-18 12:49 PM.
  引用的SP: [spa].[CalAgentAccountTypeUpDownV4]

  SELECT * FROM [dbo].[fnAgentCreditControlUpDownOtherLineList]
*/
)
RETURNS @sOtherLine TABLE (
	wLineGrp	NVARCHAR(10)
)
AS
BEGIN
	/*
		F, O, U, V, 舊01N, 舊S1708 , Q (16年7月後 SHOW)
		舊 R(除銀2埸館要SHOW)
	*/
	INSERT INTO @sOtherLine(wLineGrp)
	VALUES
		(N'F'),
		(N'O'),		
		(N'U'),
		(N'V'),
		(N'外OW'),
		(N'舊01N'),
		(N'舊R'),
		(N'舊S1708');

	RETURN;

END
GO
