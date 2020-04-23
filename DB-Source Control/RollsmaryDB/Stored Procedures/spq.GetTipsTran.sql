SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTipsTran] (
	@pTipsTranRowID BIGINT = 0,
	@pTipsTranUsrID BIGINT = 0,
	@pTranStartDateTime datetime2(7) = null,
	@pTranEndDateTime datetime2(7) = null,
	@pStatus char(1) = 'O'

	/*
		EXEC [spq].[GetTipsTran] 99000000010009
	*/
)

AS
BEGIN
	SET NOCOUNT ON;

	IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
			        
		SELECT
		   tt.[RowID]
		  ,tt.[wRegion]
		  ,tt.[wCompNo]
		  ,tt.[wCageCodeIn]
		  ,tt.[wDate]
		  ,tt.[wShift]
		  ,tt.[wCurDateTime]
		  ,tt.[wCrtBy]
		  ,tt.[wCurrCode_Org]
		  ,tt.[wAmount_Org]
		  ,tt.[wPayMethod] --mParam
		  ,tt.[wRemark_Org]
		  ,tt.[wRefNo]
		  ,tt.[wCurrCode]
		  ,tt.[wAmount]
		  ,tt.[wRemark]
		  ,tt.[wTranDateTime]
		  ,tt.[wTranBy]
		  ,tt.[wUpdBy]
		  ,tt.[wUpdDt]
		  ,tt.[wStatus] --O = Open, C = Closed, D = Cancel/Delete
		  ,u1.wCName AS wCrtByCName
		  ,u2.wCName AS wUpdByCName
		  ,u3.wCName AS wTranByCName
		  ,mlu.wTitle AS wRegionTitle
	  FROM [dbo].[eTipsTran] tt 
	  LEFT JOIN CRM.dbo.mLookUp mlu ON tt.[wRegion] = mlu.wCode AND mlu.wType = 'REGION' AND mlu.wLangCd = 'zh-tw'
	  LEFT JOIN dbo.mUsr u1 ON tt.[wCrtBy] = u1.RowID
	  LEFT JOIN dbo.mUsr u2 ON tt.[wUpdBy] = u2.RowID
	  LEFT JOIN dbo.mUsr u3 ON tt.[wTranBy] = u3.RowID
	  WHERE 
		(@pTranStartDateTime IS NULL OR @pTranEndDateTime IS NULL OR tt.[wDate] BETWEEN @pTranStartDateTime AND @pTranEndDateTime) 
		AND (@pTipsTranRowID = 0 OR tt.RowID = @pTipsTranRowID)
		AND (@pTipsTranUsrID = 0 OR tt.wTranBy = @pTipsTranUsrID OR tt.wCrtBy = @pTipsTranUsrID) --depositorUsrId or managerUsrId 都為之相關
		--AND (@pStatus = 'A' OR tt.wStatus = @pStatus) --if A, ALL status

	  ORDER BY
		CASE tt.wstatus --O = Open, C = Closed, D = Cancel/Delete
		WHEN 'O' THEN 1
		WHEN 'C' THEN 2
		WHEN 'D' THEN 3 END
	

END
GO
