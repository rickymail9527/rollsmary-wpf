SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




CREATE View [dbo].[vwForeignGameSite]
AS
select fg.RowID,l2.wTitle as wGameSiteCName,l2.wDescr as wGameSiteEName, fg.wMinBet, fg.wMaxBet, l2.wSeqNo,l2.wParentCode,l2.wActive, 
	   fg.wGameSiteCode,fg.wRemark,fg.wStatus,fg.wCreateDateTime,fg.wTerminatedDateTime,fg.wCapitalFxRate,fg.wCapitalFxRateDiv,fg.wCustFxRate,fg.wCustFxRateDiv,
	   p.wCName ,
	   fg.wCurrCode,
	   fg.wUpdBy,fg.wUpdDt
	From mForeignGameSite fg
	LEFT Join mLookup l2 on fg.wGameSiteCode = l2.wCode
	LEFT Join mCurrency m on fg.wCurrCode = m.wCurrCode
	Left Join mUsr p on p.RowId = fg.wUpdBy
	where 	
		l2.wType = 'F_GAMESITE'
	
	--Order by l2.wTitle


		

	 
	





















GO
