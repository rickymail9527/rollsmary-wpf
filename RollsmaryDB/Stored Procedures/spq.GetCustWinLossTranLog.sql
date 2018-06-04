SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustWinLossTranLog] (@pCustWinLossTranRID BIGINT)
AS
BEGIN
    SET NOCOUNT ON;

    -- for dbml
    --DECLARE @sRtn TABLE (
	   --wStep			INT,
	   --wAgentCode_Display NVARCHAR(30),
	   --wCName			NVARCHAR(30),
	   --wAccountType		VARCHAR(10),
	   --wDealCName		NVARCHAR(50),
	   --wPlayRatio		DECIMAL(18, 4),
	   --wCustName		NVARCHAR(50),
	   --wCapitalRemark	NVARCHAR(1000),
	   --wLeaveRemark		NVARCHAR(200),
	   --wCustRemark		NVARCHAR(200),
	   --wLikeRemark		NVARCHAR(200),
	   --wRealStartTime	DATETIME2(7),
	   --wRealEndTime		DATETIME2(7),
	   --wCurrCode		VARCHAR(3),
	   --wWinLossAmt		DECIMAL(18, 4),
	   --wRollingAmt		DECIMAL(18, 4),
	   --wPlayType		VARCHAR(10),
	   --wRefNoBPlay		VARCHAR(200),
	   --wTopAmt			DECIMAL(18, 4),
	   --wUpdByCName		NVARCHAR(30),
	   --wUpdDt			DATETIME2(7)
    --);

    --SELECT * FROM @sRtn AS sr;
    --RETURN;

    SELECT
	   cwl.wStep,
	   a.wAgentCode_Display,
	   a.wCName,
	   a.wAccountType,
	   ISNULL(cwl.wAgentStaffName, '') AS wDealCName,
	   ISNULL(cwl.wPlayRatio, 0) AS wPlayRatio,
	   ISNULL(cwl.wCustName, '') AS wCustName,
	   cwl.wCapitalRemark,
	   cwl.wLeaveRemark,
	   cwl.wCustRemark,
	   cwl.wLikeRemark,
	   ISNULL(cwl.wStartTime, '') AS wRealStartTime,
	   ISNULL(cwl.wEndTime, '') AS wRealEndTime,
	   ISNULL(cwl.wCurrCode, '') AS wCurrCode,
	   ISNULL(cwl.wWinLoss, 0) AS wWinLossAmt,
	   ISNULL(cwl.wRollingAmt, 0) AS wRollingAmt,
	   cwl.wPlayType,
	   ISNULL(cwl.wRefNoBPlay, '') AS wRefNoBPlay,
	   ISNULL(cwl.wTopAmt, 0) AS wTopAmt,
	   u.wCName AS wUpdByCName,
	   cwl.wUpdDt
    FROM eCustWinLossTran cw
    INNER JOIN eCustWinLossTranLog cwl ON cwl.wCustWinLossTranRID = cw.RowID
    INNER JOIN eRollTran rt ON rt.wTranNo = cw.wRollTranNo
    INNER JOIN mAgent a ON a.wAgentCodeIn = rt.wAgentCodeIn
    LEFT JOIN mUsr u ON u.RowID = cwl.wUpdBy
    WHERE cw.RowID = @pCustWinLossTranRID;

END;
GO
