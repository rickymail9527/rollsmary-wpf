SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	場面數修改明細報表
*/
CREATE PROCEDURE [spq].[GetRptPlaceDtlChange] (
    /*  版面：	場面數修改明細報表
	2020-04-17, 改返回字段類型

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
	   pt.RowID AS wOrgCustWLTranRID,
	   convert(bigint,0) AS wCustWinLossTranRID,
	   0 AS wStep,
	   '' AS wOperationType,
	   convert(bigint,0) AS wCustomerRid,
	   '' AS wAgentStaffName,
	   '' AS wTableCodeIn,
	   '' AS wSeatType,
	   0 AS wSeatID,
	   null AS wOccupiedTable,
	   '' AS wCapitalRemark,
	   '' AS wLeaveRemark,
	   '' AS wCustRemark,
	   '' AS wLikeRemark,
	   '' AS wOperateType,
	   '' AS wPlayType,
	   convert(bigint,0) AS wFollowBy,
	   convert(bigint,0) AS wPendingFollowBy,
	   convert(bigint,0) AS wTableFollowBy,
	   convert(bigint,0) AS wUpdBy,
	   null AS wUpdDt,
	   '' AS wAgentNickName,
	   null AS wStatus,
	   convert(numeric(18,4),0) AS wWinLoss_IPad,
	   null AS wStatus_IPad,
	   null AS wEndTime_IPad,
	   '' AS wRemark_IPad,
	   '' AS wCapitalRemark_IPad,
	   '' AS wLeaveRemark_IPad,
	   convert(numeric(18,4),0) AS wPlayRatio,
	   convert(numeric(18,4),0) as wTopAmt,
	   '' AS wRemark,
	   null AS wStartTime,
	   null AS wEndTime,
	   '' AS wCurrCode,
	   convert(numeric(18,4),0) AS wWinLoss,
	   convert(numeric(18,4),0) AS wRollingAmt,
	   '' AS wRefNoBPlay,
	   '' AS wCustName,
	   mu.wUsrId AS wUpdByUsrId,
	   mu.wCName AS wUpdByCName
    FROM dbo.PitTran AS pt
    LEFT JOIN RollsMary.dbo.eCustWinLossTranLog AS ecwltl ON ecwltl.wCustWinLossTranRID = pt.RowID
    INNER JOIN RollsMary.dbo.eRollTran AS ert ON ert.wTranNo = pt.RollTranNo
    INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = ert.wAgentCodeIn
    INNER JOIN RollsMary.dbo.mCompany AS mc ON mc.wCompNo = pt.CompNo
    LEFT JOIN RollsMary.dbo.mLookUp AS mlu ON mlu.wCode = ma.wAccountType
							 AND mlu.wType = 'AGENT_ACCT_TYPE'
							 AND mlu.wActive = 'Y'
    LEFT JOIN RollsMary.dbo.mUsr AS mu ON mu.RowID = ecwltl.wUpdBy
    WHERE (   ISNULL(@pLocation, '') = ''
		    OR @pLocation = mc.wLocation
		)
		AND (   ISNULL(@pLocationGrp, '') = ''
			   OR @pLocationGrp = mc.wLocationGrp
		    )
		AND (   ISNULL(@pCompNo, 0) = 0
			   OR @pCompNo = pt.CompNo
		    )
		AND (   ISNULL(@pCageCodeIn, '') = ''
			   OR @pCageCodeIn = pt.CageCodeIn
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
			   OR @pStatus = pt.RecStatus
		    )
		AND (   ISNULL(@pLineGrp, '') = ''
			   OR ma.wLineGrp = @pLineGrp
			   OR ma.wViewGrp = @pLineGrp
		    )
		AND (   ISNULL(@pPlayType, '') = ''
			   OR @pPlayType = pt.PlayType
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
