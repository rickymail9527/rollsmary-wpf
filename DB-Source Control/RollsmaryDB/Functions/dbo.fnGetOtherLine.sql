SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetOtherLine]
(
/*
  取得外線Line
  引用的SP: [spa].[CalAgentAccountTypeUpDownV4]

  SELECT wLineGrp FROM [dbo].[fnGetOtherLine]()
*/
)
RETURNS @sOtherLine TABLE (
	wLineGrp	NVARCHAR(10)
)
AS
BEGIN
		INSERT INTO @sOtherLine (wLineGrp) VALUES (N'舊01N')
		INSERT INTO @sOtherLine (wLineGrp) VALUES (N'舊R')
		INSERT INTO @sOtherLine (wLineGrp) VALUES (N'舊S1708')
		INSERT INTO @sOtherLine (wLineGrp) VALUES (N'RR')
		INSERT INTO @sOtherLine (wLineGrp) VALUES (N'R')
		INSERT INTO @sOtherLine (wLineGrp) VALUES (N'F')
		INSERT INTO @sOtherLine (wLineGrp) VALUES (N'Q')
		INSERT INTO @sOtherLine (wLineGrp) VALUES (N'V')
		INSERT INTO @sOtherLine (wLineGrp) VALUES (N'OJ')
		INSERT INTO @sOtherLine (wLineGrp) VALUES (N'U')
		INSERT INTO @sOtherLine (wLineGrp) VALUES (N'外OW')
		INSERT INTO @sOtherLine (wLineGrp) VALUES (N'P')
		INSERT INTO @sOtherLine (wLineGrp) VALUES (N'N')

	RETURN;

END
GO
