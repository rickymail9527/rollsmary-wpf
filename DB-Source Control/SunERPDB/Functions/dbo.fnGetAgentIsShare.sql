SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnGetAgentIsShare] 
(
/*
  OP#30231 查某個戶口/是否是股東
  2019-06-27 Create
  select [dbo].[fnGetAgentIsShare]  ('1000010180','N')

  --2019-12-09 上線是股東的判斷修改，剔除授權人，因為授權人的上線是戶口來的
*/
   @pAgentCodeIn VARCHAR(14),
   @pIsDownLine VARCHAR(1) = 'N'  --N/Y  N 查戶口自己  Y查上線
)
RETURNS VARCHAR(1)
AS
BEGIN
	DECLARE @sIsShare VARCHAR(1) = 'N',
			@slvlAgentCodeIn VARCHAR(14);
	IF @pIsDownLine = 'Y'
	BEGIN
		SELECT @slvlAgentCodeIn = ma.wUpLvlAgentCodeIn  FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn AND ma.wType = 'AGENT'; --2019-12-09 上線是股東的判斷修改，剔除授權人，因為授權人的上線是戶口來的
		IF @slvlAgentCodeIn IS NOT NULL
		BEGIN
			IF EXISTS(SELECT 1
			FROM RollsMary.dbo.mAgentBal mab
				WHERE (mab.wCapitalAmt > 0
						OR mab.wForeignCapitalAmt > 0) AND mab.wAgentCodeIn = @slvlAgentCodeIn)
			BEGIN
				SELECT @sIsShare = 'Y';
			END

		END
	END
	ELSE
    BEGIN
		 IF EXISTS(SELECT 1
			FROM RollsMary.dbo.mAgentBal mab
				WHERE (mab.wCapitalAmt > 0
						OR mab.wForeignCapitalAmt > 0) AND mab.wAgentCodeIn = @pAgentCodeIn)
			BEGIN
				SELECT @sIsShare = 'Y';
			END
	END
	RETURN @sIsShare;
END

GO
