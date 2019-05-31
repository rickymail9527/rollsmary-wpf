SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	場面數修改明細報表
*/
CREATE PROCEDURE [spq].[GetRptPlaceDtlChange] (
    /*  版面：	場面數修改明細報表

    EXEC [spq].[GetRptPlaceDtlChange] @pLocation = '', -- varchar(50)
        @pLocationGrp = '', -- varchar(15)
        @pCompNo = 0, -- int
        @pFromDate = NULL, -- datetime
        @pToDate = NULL, -- datetime
        @pAgentCodeIn = '', -- varchar(14)
        @pUsrID = '', -- varchar(15)
        @pUsrCName = N'', -- nvarchar(30)
        @pStatus = 'A', -- char(1)
        @pCageCodeIn = '', -- varchar(14)
        @pLineGrp = N'', -- nvarchar(10)
        @pPlayType = '', -- varchar(10)
        @pChipType = '' -- varchar(1)
    */

    @pLocation	   VARCHAR(50) = 'macau',
    @pLocationGrp VARCHAR(15) = 'mac01',
    @pCompNo	   INT,
    @pFromDate	   DATETIME,
    @pToDate	   DATETIME,
    @pAgentCodeIn VARCHAR(14),
    @pUsrID	   VARCHAR(15),
    @pUsrCName	   NVARCHAR(30),
    @pStatus	   CHAR(1),	  --加多1個Filter ----> 'A':所有, O在場,C:已離場 20170906 Task #35630 日誌log 
    @pCageCodeIn  VARCHAR(14),
    @pLineGrp	   NVARCHAR(10), --20170516 R#30577 加上wLineGrp處理
    @pPlayType AS VARCHAR(10),
    @pChipType AS VARCHAR(1)
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
	   ma.wAgentCodeIn,
	   ma.wAgentCode_Display,
	   ma.wCName AS wAgentCName,
	   mlu.wTitle AS wAccountType,
	   (CASE WHEN ISNULL(ecwlt.wRelateCustWLTranRID, 0) = 0 THEN ecwlt.RowID ELSE ecwlt.wRelateCustWLTranRID END) AS wOrgCustWLTranRID,
	   ecwltl.wCustWinLossTranRID,
	   ecwltl.wStep,
	   ecwltl.wOperationType,
	   ecwltl.wCustomerRid,
	   ecwltl.wAgentStaffName,
	   ecwltl.wTableCodeIn,
	   ecwltl.wSeatType,
	   ecwltl.wSeatID,
	   ecwltl.wOccupiedTable,
	   ecwltl.wCapitalRemark,
	   ecwltl.wLeaveRemark,
	   ecwltl.wCustRemark,
	   ecwltl.wLikeRemark,
	   ecwltl.wOperateType,
	   ecwltl.wPlayType,
	   ecwltl.wFollowBy,
	   ecwltl.wPendingFollowBy,
	   ecwltl.wTableFollowBy,
	   ecwltl.wUpdBy,
	   ecwltl.wUpdDt,
	   ecwltl.wAgentNickName,
	   ecwltl.wStatus,
	   ecwltl.wWinLoss_IPad,
	   ecwltl.wStatus_IPad,
	   ecwltl.wEndTime_IPad,
	   ecwltl.wRemark_IPad,
	   ecwltl.wCapitalRemark_IPad,
	   ecwltl.wLeaveRemark_IPad,
	   ecwltl.wPlayRatio,
	   ecwltl.wTopAmt,
	   ecwltl.wRemark,
	   ecwltl.wStartTime,
	   ecwltl.wEndTime,
	   ecwltl.wCurrCode,
	   ecwltl.wWinLoss,
	   ecwltl.wRollingAmt,
	   ecwltl.wRefNoBPlay,
	   ecwltl.wCustName,
	   mu.wUsrId AS wUpdByUsrId,
	   mu.wCName AS wUpdByCName
    FROM dbo.eCustWinLossTran AS ecwlt
    INNER JOIN dbo.eCustWinLossTranLog AS ecwltl ON ecwltl.wCustWinLossTranRID = ecwlt.RowID
    INNER JOIN dbo.eRollTran AS ert ON ert.wTranNo = ecwlt.wRollTranNo
    INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = ert.wAgentCodeIn
    INNER JOIN dbo.mCompany AS mc ON mc.wCompNo = ecwlt.wCompNo
    LEFT JOIN dbo.mLookUp AS mlu ON mlu.wCode = ma.wAccountType
							 AND mlu.wType = 'AGENT_ACCT_TYPE'
							 AND mlu.wActive = 'Y'
    LEFT JOIN dbo.mUsr AS mu ON mu.RowID = ecwltl.wUpdBy
    WHERE (   ISNULL(@pLocation, '') = ''
		    OR @pLocation = mc.wLocation
		)
		AND (   ISNULL(@pLocationGrp, '') = ''
			   OR @pLocationGrp = mc.wLocationGrp
		    )
		AND (   ISNULL(@pCompNo, 0) = 0
			   OR @pCompNo = ecwlt.wCompNo
		    )
		AND (   ISNULL(@pCageCodeIn, '') = ''
			   OR @pCageCodeIn = ecwlt.wCageCodeIn
		    )
		AND (   ISNULL(@pFromDate, '') = ''
			   OR @pFromDate <= ecwltl.wUpdDt
		    )
		AND (   ISNULL(@pToDate, '') = ''
			   OR @pToDate >= ecwltl.wUpdDt
		    )
		AND (   ISNULL(@pAgentCodeIn, '') = ''
			   OR @pAgentCodeIn = ert.wAgentCodeIn
		    )
		AND (   ISNULL(@pUsrID, '') = ''
			   OR @pUsrID = mu.wUsrId
		    )
		AND (   ISNULL(@pUsrCName, '') = ''
			   OR @pUsrCName = mu.wCName
		    )
		AND (   ISNULL(@pStatus, 'A') = 'A'
			   OR @pStatus = ecwlt.wStatus
		    )
		AND (   ISNULL(@pLineGrp, '') = ''
			   OR ma.wLineGrp = @pLineGrp
			   OR ma.wViewGrp = @pLineGrp
		    )
		AND (   ISNULL(@pPlayType, '') = ''
			   OR @pPlayType = ecwlt.wPlayType
		    )
		AND (   ISNULL(@pChipType, '') = ''
			   OR (	@pChipType = 'A'
					AND ISNULL(ert.wShowType, '') IN ('', 'BX', 'E')
				 )
			   OR (	@pChipType = 'B'
					AND ISNULL(ert.wShowType, '') IN ('B', 'BG', 'BE')
			)
		    )
	ORDER BY wOrgCustWLTranRID, ecwltl.wStep;
END;























GO
