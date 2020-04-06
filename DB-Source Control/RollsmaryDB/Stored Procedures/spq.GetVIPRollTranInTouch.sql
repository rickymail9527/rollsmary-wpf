SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetVIPRollTranInTouch] (
	@pRowID BIGINT = 0
	--@pAgentCodeIn BIGINT = 0
	--@pTranStartDateTime datetime2(7) = null,
	--@pTranEndDateTime datetime2(7) = null,
	--@pStatus char(1) = 'O'

	/*
		EXEC [spq].[GetVIPRollTranInTouch] 20000000010000
		select * from dbo.eVIPRollTranInTouch
		select * from eRollTran where wAgentCodeIn = '1000010180'
	*/
)

AS
BEGIN
	SET NOCOUNT ON;

	IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

			--SELECT * FROM eVIPRollTranInTouch

			SELECT rtit.[RowID]
			  ,rtit.[wCompNo]
			  ,rtit.[wLatitude]
			  ,rtit.[wLongitude]
			  ,rtit.[wPublicIP]
			  ,rtit.[wRollTranNo]
			  ,rtit.[wSeq]
			  ,rtit.[wCurDateTime]
			  ,rtit.[wRemark]
			  ,rtit.[wStatus]
			  ,rtit.[wUpdDt]
			  ,rtit.[wUpdBy]
			  ,rtit.[wRecordDatetime]
			  ,rtit.[wIsAPI]
			   ,u1.wCName AS wUpdByCName
		FROM dbo.eVIPRollTranInTouch rtit 
		--INNER JOIN dbo.eRollTran eRT ON rtit.wRollTranNo = eRT.RowID AND ert.wStatus = 'O'
		LEFT JOIN dbo.mUsr u1 ON rtit.wUpdBy = u1.RowID
		WHERE (@pRowID = 0 OR rtit.RowID = @pRowID)
		--AND rtit.wStatus NOT IN ('N')
        
		-- and (@pAgentCodeIn = 0 OR eRT.wAgentCodeIn = @pAgentCodeIn)
		ORDER BY
			rtit.wCurDateTime DESC
END
GO
