SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerUserByUserID]
    (
		@pUserRID BIGINT,
		@pUserID VARCHAR(15)
    )
AS 
    BEGIN	  

		SELECT mu.wUsrId AS UsrId,
			   pu.UsrRID,
			   'admin'AS UserType,
               pu.NickName,		 
               pu.PreferLang,
               pu.RecStatus
		FROM dbo.PokerUser pu
		INNER JOIN RollsMary.dbo.mUsr mu ON mu.RowID=pu.UsrRID
		WHERE (pu.UsrRID=@pUserRID or ISNULL(@pUserRID,0)=0 ) AND 
			  (mu.wUsrId=@pUserID OR ISNULL(@pUserID,'')='')
		
    END;



GO
