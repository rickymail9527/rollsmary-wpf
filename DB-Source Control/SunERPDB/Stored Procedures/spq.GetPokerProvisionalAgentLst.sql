SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerProvisionalAgentLst]
    (
		@pLanguage  VARCHAR(10),
		@pFromDate DATETIME2(7),
		@pToDate DATETIME2(7)
    )
AS 
    BEGIN	  
				
		DECLARE  @sNow DATETIME2 = dbo.fnUTC8Now();

		;WITH ctePokerAgent AS (
			SELECT	PokerNickName,
					CASE WHEN AgentCodeIn<>'' THEN AgentCodeIn ELSE CAST(RowID AS VARCHAR(50)) END AS AgentCodeIn,
					ProfilePic,
					PreferLang
			FROM dbo.PokerAgent
		)

		SELECT PPA.RowID AS PokerProvisionalAgentRID,
			   ppa.AgentCodeIn,
			   pa.PokerNickName,
			   ma.wAgentCode AS AgentCode,
			   ma.wAgentCode_Display AS AgentCode_Display,
			   ma.wCName AS AgentCName,
			   ma.wEName AS AgentEName,
			   pbls.CompNo,
			   comp.wLocation AS District,
			   ISNULL(mul.wTitle,'') AS CompName,
			   pbls.CageCodeIn,
			   pbls.CurrCode,
			   ppa.ProvisionalDate,			
			   ppa.PokerGameType,
			   pbls.BigBlind,
			   pbls.SmallBlind,
			   pbls.MinCapital,		
			   pa.ProfilePic,
			   pa.PreferLang,			   
			   ISNULL(pl.RecLevel,1) AS RecLevel,
		       ISNULL(pl.RecExp,0) AS RecExp,
			   ISNULL(pel.FromExp,0) AS FromExp,
		       ISNULL(pel.ToExp,0) AS ToExp,
			   ppa.PokerBetLimitRID
		 FROM dbo.PokerProvisionalAgent ppa
		 INNER JOIN dbo.PokerBetLimitSet pbls ON pbls.RowID=ppa.PokerBetLimitRID
		 INNER JOIN RollsMary.dbo.mCompany comp ON comp.wCompNo = pbls.CompNo
		 INNER JOIN ctePokerAgent pa ON pa.AgentCodeIn=ppa.AgentCodeIn
		 LEFT JOIN dbo.PokerLevel pl ON pl.AgentCodeIn = ppa.AgentCodeIn
		 LEFT JOIN dbo.PokerExpLevel pel ON pel.RecLevel = ISNULL(pl.RecLevel,1)
		 LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=pa.AgentCodeIn
		 LEFT JOIN RollsMary.dbo.mLookUpLang mul ON mul.wCode=pbls.CompNo AND  mul.wType='TT_COMPANY' AND  mul.wLang= ISNULL(@pLanguage,'zh-TW')
		 WHERE  dbo.fnUTC8Now()>=pbls.EffectDT AND pbls.RecStatus='A' AND ppa.RecStatus='A' AND 
					ppa.ProvisionalDate>=@pFromDate AND ppa.ProvisionalDate<=@pToDate
			   		
    END;





GO
