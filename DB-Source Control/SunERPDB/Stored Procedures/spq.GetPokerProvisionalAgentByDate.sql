SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerProvisionalAgentByDate]
    (
		@pLanguage  VARCHAR(10),
		@pFromDate DATETIME2(7),
		@pToDate DATETIME2(7)
    )
AS 
    BEGIN	  
			
		DECLARE  @sNow DATETIME2 = dbo.fnUTC8Now();

		SELECT ppa.AgentCodeIn,
			   pa.PokerNickName,
			   ma.wAgentCode AS AgentCode,
			   ma.wAgentCode_Display AS AgentCode_Display,
			   ma.wCName AS AgentCName,
			   ma.wEName AS AgentEName,
			   pbls.CompNo,
			   mul.wTitle AS CompName,
			   pbls.CageCodeIn,
			   pbls.CurrCode,
			   ppa.ProvisionalDate,			
			   ppa.PokerGameType,
			   pbls.BigBlind,
			   pbls.SmallBlind,
			   pbls.MinCapital,		
			   pa.ProfilePic,
			   pa.PreferLang,			   
			   pl.RecLevel AS RecLevel,
		       pl.RecExp AS RecExp,
			   pel.FromExp AS FromExp,
		       pel.ToExp AS ToExp
		 FROM dbo.PokerProvisionalAgent ppa
		 INNER JOIN dbo.PokerBetLimitSet pbls ON pbls.RowID=ppa.PokerBetLimitRID
		 INNER JOIN dbo.PokerAgent pa ON pa.AgentCodeIn=ppa.AgentCodeIn
		 LEFT JOIN dbo.PokerLevel pl ON pl.AgentCodeIn = ppa.AgentCodeIn
		 LEFT JOIN dbo.PokerExpLevel pel ON pel.RecLevel = pl.RecLevel
		 INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=pa.AgentCodeIn
		 LEFT JOIN RollsMary.dbo.mLookUpLang mul ON mul.wCode=pbls.CompNo AND  mul.wType='TT_COMPANY' AND  mul.wLang= ISNULL(@pLanguage,'zh-TW')
		 WHERE  @sNow>pbls.EffectDT AND pbls.RecStatus='A' AND 
			   ppa.ProvisionalDate>@pFromDate AND ppa.ProvisionalDate<@pToDate

		
    END;
GO
