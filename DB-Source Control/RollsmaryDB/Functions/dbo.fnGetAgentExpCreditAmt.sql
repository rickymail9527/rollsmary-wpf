SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create FUNCTION [dbo].[fnGetAgentExpCreditAmt] (
	@pAgentCodeIn			AS		VARCHAR(14),
	@pURemark				AS		NVARCHAR(20),
	@pIOULineAmt			AS		NUMERIC(18,4),
	@pIOULineExpiredAmt		AS		NUMERIC(18,4),
	@pCapitalAmt			AS		NUMERIC(18,4),
	@pCreditUAmt			AS		NUMERIC(18,4),
	@pCreditAmtYellow		AS		NUMERIC(18,4),
	@pCreditAmt				AS		NUMERIC(18,4),
	@pMthInterestAmt	    AS		NUMERIC(18,4),
	@pIOUULineExpiredAmt	AS		NUMERIC(18,4)
)
RETURNS NUMERIC(18, 4)
AS
BEGIN
	DECLARE @sRtn AS NUMERIC(18, 4),
	        @sOutStandingMonthlyInterest AS NUMERIC(18, 4)
	SET @sRtn = 0;
	SET @sOutStandingMonthlyInterest=0;
    SELECT @sOutStandingMonthlyInterest=(SUM(emi.wConfrimInterestAmount) + SUM(isnull(emi.wConfrimPoint, 0.000)))
	FROM   dbo.eMonthlyInterest AS emi LEFT OUTER JOIN
                    dbo.mAgent AS ma ON emi.wAgentCodeIn = ma.wAgentCodeIn
	WHERE  emi.wStatus='A' AND
		   emi.wAgentCodeIn=@pAgentCodeIn
	SET @sOutStandingMonthlyInterest=@sOutStandingMonthlyInterest/10000;
	IF(@pURemark='PAUSE')
	   SET @sRtn=0;
	ELSE BEGIN
	   IF(@pIOULineAmt+@pIOULineExpiredAmt=0) BEGIN
	      SET @sRtn=(@pCapitalAmt*0.05) + @sOutStandingMonthlyInterest + ((@pCreditAmt + @pCreditUAmt + @pCreditAmtYellow)*0.02);
	   END
	   ELSE IF(@pIOULineAmt>0 AND @pIOULineExpiredAmt>0) BEGIN
	           SET @sRtn=(@pCapitalAmt*0.05) + ((@pCreditAmt + @pCreditUAmt + @pCreditAmtYellow)*0.02) + @sOutStandingMonthlyInterest;
	   END
	   ELSE IF(@pIOULineExpiredAmt>0) BEGIN
	           SET @sRtn=(@pCreditAmt + @pCreditUAmt + @pCreditAmtYellow+@pCapitalAmt+@pMthInterestAmt-@pIOULineExpiredAmt-@pIOUULineExpiredAmt)*0.02;
	   END
	END
	IF(@sRtn<0) 
	   SET @sRtn=0;
	RETURN @sRtn;
END
GO
