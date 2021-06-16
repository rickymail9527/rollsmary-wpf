SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSMDContactNotesTrip] (
    @pAgentCodeIn	VARCHAR(14),
    @pStartDateTime DATETIME2,
    @pEndDateTime	DATETIME2,
    @pTripRid		BIGINT = 0
)
AS
BEGIN
    SET NOCOUNT ON;

    IF ISNULL(@pTripRid, 0) = 0
    BEGIN
	   SELECT
		  emcn.RowID,
		  emcn.wRollTranNo,
		  emcn.wAgentType,
		  emcn.wFieldIdentity,
		  emcn.wAuthIdentity,
		  emcn.wContactRemark,
		  emcn.wOnSiteContactBy,
		  emcn.wOnSiteRemark,
		  emcn.wIsValid,
		  emcn.wFollowBy,
		  emcn.wFollowDt,
		  emcn.wUpdBy,
		  emcn.wUpdDt
	   FROM dbo.eMDContactNotes AS emcn WITH (NOLOCK)
	   INNER JOIN dbo.eRollTran AS ert ON ert.wTranNo = emcn.wRollTranNo
	   WHERE ert.wAgentCodeIn = @pAgentCodeIn
		    AND emcn.wUpdDt
		    BETWEEN @pStartDateTime AND @pEndDateTime
	   ORDER BY emcn.wUpdDt DESC;
    END;
    ELSE
    BEGIN
	   SELECT
		  emcn.RowID,
		  emcn.wRollTranNo,
		  emcn.wAgentType,
		  emcn.wFieldIdentity,
		  emcn.wAuthIdentity,
		  emcn.wContactRemark,
		  emcn.wOnSiteContactBy,
		  emcn.wOnSiteRemark,
		  emcn.wIsValid,
		  emcn.wFollowBy,
		  emcn.wFollowDt,
		  emcn.wUpdBy,
		  emcn.wUpdDt
	   FROM dbo.eMDContactNotes AS emcn WITH (NOLOCK)
	   INNER JOIN dbo.eTripDtl AS etd ON etd.wTableRid = emcn.RowID
								  AND etd.wTableName = 'eMDContactNotes'
	   WHERE etd.wTripRid = @pTripRid
		    AND etd.wStatus = 'A'
	   ORDER BY emcn.wUpdDt DESC;
    END;
END;



GO
