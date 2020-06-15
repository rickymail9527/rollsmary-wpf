SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spq].[GetPokerProvisionalAgentLstByDate]
    (
		@pStartDateTime DATE= '2019-03-27',
		@pEndDateTime DATE ='2019-07-23',
		@pPokerBetLimitRID BIGINT
    )
AS 
    BEGIN	  	
		SELECT ppa.RowID,
			   ppa.AgentCodeIn,
			   ppa.PokerBetLimitRID,
			   ppa.ProvisionalDate,
			   ppa.PokerGameType,
			   ppa.RecStatus,
			   ppa.UpdBy,
			   ppa.UpdDT,
			   ppa.CrtBy,
			   ppa.CrtTimestamp 
		 FROM dbo.PokerProvisionalAgent ppa
		 WHERE  (ppa.PokerBetLimitRID=@pPokerBetLimitRID OR ISNULL(@pPokerBetLimitRID,0)=0)	 
		 AND (( ppa.ProvisionalDate >= @pStartDateTime AND  ppa.ProvisionalDate <= @pEndDateTime) OR
	   ( ppa.ProvisionalDate >= @pStartDateTime AND @pEndDateTime IS NULL) OR
	   (@pStartDateTime IS NULL AND  ppa.ProvisionalDate <= @pEndDateTime) OR
       (@pStartDateTime IS NULL AND @pEndDateTime IS NULL))
		

     END
     
    

GO
