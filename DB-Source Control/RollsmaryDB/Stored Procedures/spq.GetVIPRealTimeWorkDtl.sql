SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetVIPRealTimeWorkDtl] (
	@pRowID BIGINT = 0,
	@pVIPRealTimeWorkRid BIGINT = 0

	/*
		EXEC [spq].[GetVIPRealTimeWorkDtl] 10000000010010
		EXEC [spq].[GetVIPRealTimeWorkDtl] 0,10000000010010
		select * from dbo.eVIPRealTimeWorkDtl
		select * from mUsr
	*/
)
AS
BEGIN
	SET NOCOUNT ON;

	IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
			       
		  SELECT RowID ,
                 wVIPRealTimeWorkRid ,
				 wType,
                 wWorkType ,
                 wRemark ,
                 wCompNo ,
                 wLocationType ,
                 wLocationCompNo ,
                 wLocationName ,
                 wToLocationType ,
                 wToLocationCompNo ,
                 wToLocationName ,
                 wAgentCodeIn ,
				 wRecordDatetime
		FROM dbo.eVIPRealTimeWorkDtl 
		WHERE 
		  (@pRowID = 0 OR [RowID] = @pRowID) AND
          (@pVIPRealTimeWorkRid = 0 OR wVIPRealTimeWorkRid = @pVIPRealTimeWorkRid)
END
GO
