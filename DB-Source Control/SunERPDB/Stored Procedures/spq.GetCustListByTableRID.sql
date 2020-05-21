SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustListByTableRID]
	@pTableRID		BIGINT = 0,
	@pCompNo		INT = 0,
	@pCageCodeIn	VARCHAR(14)

	/*
	點餐 - 拎客人LIST
	exec spq.GetCustListByTableRID 80000000010033, 80, '8000000001'
	*/

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	/*
	DECLARE @sResult TABLE (
		AgentCodeIn			VARCHAR(14),
		AgentCodeDisplay	NVARCHAR(500), 
		CustType		VARCHAR(10), 
		CustName		NVARCHAR(50),
		CustReferRID	BIGINT,
		LocationName	NVARCHAR(100)
	)
	--*/

	--DECLARE
	--@pTableRID		BIGINT = 80000000010033,
	--@pCompNo		INT = 80,
	--@pCageCodeIn	VARCHAR(14) = '8000000001'

	DECLARE @sTableRID BIGINT = @pTableRID,
	@sCompNo INT = @pCompNo,
	@sCageCodeIn VARCHAR(14) = @pCageCodeIn

	SELECT 
	pt.AgentCodeIn,
	ma.wAgentCode_Display + ' | ' + ma.wCName + CASE WHEN ISNULL(ma.wNickName, '') = '' THEN '' ELSE ' ('+ ma.wNickName +')' END AS AgentCodeDisplay, 
	ptc.CustType,
	ptc.CustName,
	ptc.RowID AS CustReferRID,
	mt.wTableCName + ' (' + CASE WHEN pts.SeatType = 'SIT' THEN CAST(pts.SeatID AS VARCHAR(1)) ELSE N'企' END + ')'  AS LocationName
	FROM dbo.PitTranSeat AS pts 
	INNER JOIN RollsMary.dbo.mTable mt
		ON mt.RowID = pts.TableRID
		AND mt.wCompNo = @sCompNo
		AND mt.wCageCodeIn = @sCageCodeIn
	INNER JOIN dbo.pittran pt
	ON pts.PitTranRID = pt.RowID
	INNER JOIN dbo.PitTranCust AS ptc
	ON ptc.PitTranRID = pt.RowID
	INNER JOIN RollsMary.dbo.mAgent AS ma
	ON ma.wAgentCodeIn = pt.AgentCodeIn
	WHERE pts.TableRID = @sTableRID
	AND pts.RecStatus IN ('A', 'P')
	AND pt.RecStatus = 'A'
	AND ptc.IsCust = 'Y'


END

GO
