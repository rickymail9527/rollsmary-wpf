SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetAccountTypeRuleGadeV4]
(
/*
	 OP#32175, OP#34846 取AccountType的層級
	 Update: 2019-12-09_10:11:41

	 select  SUNERP.dbo.fnGetAccountTypeRuleGadeV4('01')
*/
	@pAccountType VARCHAR(14)
)
RETURNS INT
AS
BEGIN
	DECLARE @sRuleGade INT = 0;

	IF @pAccountType  IN('A01','A02','A03','A04','G01','G02','G03','G04','G05','G06','S01','S02')
	BEGIN
		SET @sRuleGade = CONVERT(int,RIGHT(@pAccountType, 2));
	END

	RETURN @sRuleGade

END

GO
