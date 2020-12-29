SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnGetAgentIdentity] (
	@pAgentCodeIn varchar(14)
	)
RETURNS @sIdentityList TABLE (
	wShareLevel int,
	wAgentLevel int,
	wIsCapital char(1),
	wDirectCredit char(1),
	wIsCredit char(1),
	wAgentType varchar(20),
	wIsDownLevel char(1),
	wAgentIdentity varchar(20)
	)
AS
BEGIN
	DECLARE @sShareLevel int,
		@sAgentLevel int,
		@sIsCapital char(1) = 'N',
		@sDirectCredit char(1) = 'N',
		@sIsCredit char(1) = 'N',
		@sAgentType varchar(20),
		@sIsDownLevel char(1) = 'N',
		@sAgentIdentity varchar(20) = '',
		@sUpLvAgentCodeIn varchar(14)

		SELECT @sShareLevel = ma.wShareLevel,
			@sAgentLevel = ma.wAgentLevel,
			@sAgentType = ma.wAgentType,
			@sIsDownLevel = CASE WHEN (ma2.wIsShareGrp = 'Y' AND ma.wShareLevel = 1) OR ma.wUpLvlAgentCodeIn IN (
				'1000010580',
				'1000010583',
				'1000032471',
				'1000046954',
				'1000048583',
				'1000049251',
				'1000053090',
				'1000056218',
				'2100010586',
				'2300010585',
				'2500010584',
				'3000010603',
				'5000010578',
				'5000010579',
				'7000010604',
				'9500026109',
				'9500026147',
				'9500026162',
				'9500026193',
				'9500026194',
				'9500026250',
				'9500027060'
			) THEN 'N' ELSE 'Y' END,
			@sDirectCredit = ma.wIsDirectCreditAcc--dbo.fnCheckIsDirectCreditAcc(@pAgentCodeIn, ma.wShareGrp, ma.wShareLevel, ma.wType, ma.wAgentLevel,'')
		FROM dbo.mAgent ma
		LEFT JOIN dbo.mAgent ma2 ON ma2.wAgentCodeIn = ma.wUpLvlAgentCodeIn
		WHERE 
			ma.wAgentCodeIn = @pAgentCodeIn

		SELECT @sIsCapital = (CASE WHEN SUM(ect.wCapitalAmt + ect.wForeignCapitalAmt) > 0 THEN 'Y' ELSE 'N' END),
			@sIsCredit = (CASE WHEN SUM(ect.wCreditAmt + ect.wCreditCapitalAmt + ect.wCreditAmtYellow + ect.wCreditAmtForeign) > 0 THEN 'Y' ELSE 'N' END)
		FROM dbo.eCreditTran ect WHERE ect.wAgentCodeIn = @pAgentCodeIn AND ect.wStatus = 'O'

		SET @sIsCredit = CASE WHEN @sAgentLevel <> 3 THEN 'N' ELSE @sIsCredit END

		/*
			SHARE					= 股東
			SEC_SHARE				= 二線股東
			GAMBLERS				= 玩家
			AGENT					= 代理
			CREDIT_GAMBLERS			= 批額玩家
			CREDIT_AGENT			= 批額代理
			SEC_GAMBLERS			= 二線玩家
			SEC_AGENT				= 二線代理
			SEC_CREDIT_GAMBLERS		= 二線批額玩家 << cancel 批額
			SEC_CREDIT_AGENT		= 二線批額代理 << cancel 批額
		*/
		SET @sAgentIdentity = 
			CASE WHEN @sAgentLevel <= 2 THEN '' WHEN @sIsCapital = 'Y' AND @sShareLevel = 1 THEN 'SHARE' 
			WHEN @sIsCapital = 'Y' AND @sShareLevel = 2 THEN 'SEC_SHARE'
			--WHEN @sDirectCredit = 'Y' THEN (CASE WHEN @sAgentType = 'GAMBLERS' THEN 'CREDIT_GAMBLERS' ELSE 'CREDIT_AGENT' END)
			WHEN @sIsCredit = 'Y' OR @sDirectCredit = 'Y' THEN 
				(CASE WHEN @sAgentLevel = 3 THEN 
					(CASE WHEN @sAgentType = 'GAMBLERS' THEN 'CREDIT_GAMBLERS' ELSE 'CREDIT_AGENT' END) 
				ELSE
					(CASE WHEN @sAgentType = 'GAMBLERS' THEN 'SEC_CREDIT_GAMBLERS' ELSE 'SEC_CREDIT_AGENT' END) END)
			WHEN @sIsDownLevel = 'N' THEN (CASE WHEN @sAgentType = 'GAMBLERS' THEN 'GAMBLERS' ELSE 'AGENT' END)
			ELSE (CASE WHEN @sAgentType = 'GAMBLERS' THEN 'SEC_GAMBLERS' ELSE 'SEC_AGENT' END) END


		INSERT INTO @sIdentityList
		(
		    wShareLevel,
		    wAgentLevel,
		    wIsCapital,
		    wDirectCredit,
		    wIsCredit,
		    wAgentType,
		    wIsDownLevel,
			wAgentIdentity
		)
		VALUES
		(
		   @sShareLevel,
		   @sAgentLevel,
		   @sIsCapital,
		   @sDirectCredit,
		   @sIsCredit,
		   @sAgentType,
		   @sIsDownLevel,
		   @sAgentIdentity
		)

	RETURN;
END


GO
