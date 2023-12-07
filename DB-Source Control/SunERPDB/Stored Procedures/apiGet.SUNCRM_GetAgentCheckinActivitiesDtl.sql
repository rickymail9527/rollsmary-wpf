SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentCheckinActivitiesDtl]
(
	/*
		SUN CRM 1.10.2 GetAgentCheckinActivitiesDtl

		exec [apiGet].[SUNCRM_GetAgentCheckinActivitiesDtl] '1000010180'
	*/

	@pAgentCodeIn AS		VARCHAR(14)
)
AS
--DECLARE @pAgentCodeIn AS VARCHAR(14) = '9000034999'
BEGIN
	--DECLARE @Result TABLE (
	--	wCustWinLossTranRID bigint
	--	,wCurDateTime DATETIME2
	--	,wDate DATE
	--	,wTime VARCHAR(10)
	--	,wAction VARCHAR(10)
	--	,wRemark NVARCHAR(100)
	--)
	
	--SELECT * FROM @Result
	DECLARE @sTwoDaysFmToday DATETIME2 = DATEADD(DAY,-2,dbo.fnUTC8Now());

	DECLARE @playerType nvarchar(30);
	DECLARE @Remark TABLE ( code varchar(10), value nvarchar(10));
	INSERT INTO @Remark 
		SELECT * FROM 
			(SELECT 'R' as code ,N'贖' as value
			 UNION ALL 
			 SELECT 'D',N'存'
			 UNION ALL
			 SELECT 'T',N'袋'
			  UNION ALL 
			 SELECT 'K',N'取現'
			 UNION ALL
			 SELECT 'TIP',N'小費'
			 ) v;

	DECLARE @cType TABLE (code varchar(10) , value nvarchar(10));
	INSERT INTO @cType 
		SELECT * FROM 
			(SELECT 'M' as code, N'M' as value
			UNION ALL
			SELECT 'MM' ,N'MM'
			UNION ALL
			SELECT 'CMM' ,N'公司MM'
			UNION ALL
			SELECT 'SMM' ,N'存M'
			UNION ALL
			SELECT 'C' ,N'C'
			UNION ALL
			SELECT 'WC' ,N'WC'
			UNION ALL
			SELECT 'CC' ,N'卡C'
			UNION ALL
			SELECT 'CA' ,N'現'
			UNION ALL
			SELECT 'CH' ,N'泥'
			UNION ALL
			SELECT 'CCRD' ,N'碌卡'
			UNION ALL
			SELECT 'WKC' ,N'卡作碼(卡C)'
			UNION ALL
			SELECT 'WKM' ,N'工作碼(M)'
			UNION ALL
			SELECT 'OM' ,N'M'
			UNION ALL
			SELECT 'NIL' ,N''
			) v



	SET @playerType = (SELECT ISNULL(ma.wAgentType, '') FROM RollsMary.dbo.mAgent ma where ma.wAgentCodeIn = @pAgentCodeIn);	

	IF @playerType = 'AGENT'
		WITH cteAllRollTran AS
		(
			SELECT RowID, wAgentCodeIn, wTranNo FROM RollsMary.arch.vwRollTran WITH (NOLOCK)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wTranNo FROM RollsMary.dbo.eRollTran WITH (NOLOCK)
		),
		cteCustWinLossTranRID AS (
			SELECT DISTINCT
				pt.RowID,
				pt.CheckInDT AS wStartTime,
				pt.CheckOutDT As wEndTime
			FROM
				PitTran AS pt
				INNER JOIN cteAllRollTran AS ert WITH (NOLOCK) ON pt.RollTranNo = ert.wTranNo
				--INNER JOIN dbo.eRollTranDtl AS ertd ON ertd.wTranNo = ert.wTranNo
			WHERE
				ert.wAgentCodeIn = @pAgentCodeIn
				AND (pt.CheckInDT >= @sTwoDaysFmToday OR pt.CheckOutDT IS NULL)
				AND pt.RecStatus <>'D'
		)
		SELECT ptc.PitTranRID wCustWinLossTranRID, pt.RollTranNo, ptc.UpdDt wCurDateTime, 
		ISNULL(ptc.PitDate,pt.PitDate) wDate, FORMAT(ptc.UpdDt,'HH:mm') wTime ,
		(CASE WHEN ptc.RecType = 'CAPITAL' THEN 'In' WHEN ptc.RecType = 'LEAVE' THEN 'Out' END) wAction,
		CONCAT((CASE WHEN (r.value IS NULL OR r.value = '' )  THEN '' ELSE r.value + ' ' END), /*wAmt*/FORMAT(ISNULL(Amt/10000,0), '#,##0.####') , ' ' ,
		 (CASE WHEN (c.value IS NULL OR r.value = '' )  THEN '' ELSE c.value END)) wRemark
		FROM 
		PitTranCapital ptc
		INNER JOIN 
		PitTran pt ON pt.RowID = ptc.PitTranRID
		INNER JOIN cteCustWinLossTranRID ON cteCustWinLossTranRID.RowID = pt.RowID
		--INNER JOIN dbo.eRollTran ert
		--ON ecwlt.wRollTranNo = ert.wTranNo
		LEFT JOIN
		@Remark r ON ptc.LeaveAction = r.code
		LEFT JOIN 
		@cType c ON ptc.AmtType = c.code
		WHERE ptc.RecStatus = 'A'
		AND pt.RecStatus <> 'D'
		--WHERE ecwlr.wInputType = ''
		--AND (ecwlt.wStartTime >= DATEADD(DAY,-2,dbo.fnUTC8Now()) OR ecwlt.wEndTime IS NULL)
		ORDER BY ptc.UpdDt DESC , ptc.SeqNo

	ELSE IF @playerType = 'GAMBLERS'
		WITH cteAllRollTran AS
		(
			SELECT RowID, wAgentCodeIn, wTranNo FROM RollsMary.arch.vwRollTran WITH (NOLOCK)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wTranNo FROM RollsMary.dbo.eRollTran WITH (NOLOCK)
		),cteCustWinLossTranRID AS (
			SELECT DISTINCT TOP 3
				pt.RowID,
				pt.CheckInDT AS wStartTime,
				pt.CheckOutDT As wEndTime
			FROM
				PitTran AS pt
				INNER JOIN cteAllRollTran AS ert WITH (NOLOCK) ON pt.RollTranNo = ert.wTranNo
				--INNER JOIN dbo.eRollTranDtl AS ertd ON ertd.wTranNo = ert.wTranNo
			WHERE
				ert.wAgentCodeIn = @pAgentCodeIn
				AND pt.RecStatus <> 'D'
			ORDER BY
				pt.CheckInDT DESC,
				pt.CheckOutDT DESC,
				pt.RowID
		)
		SELECT ptc.PitTranRID wCustWinLossTranRID, pt.RollTranNo, ptc.UpdDt wCurDateTime, 
		ISNULL(ptc.PitDate,pt.PitDate) wDate, FORMAT(ptc.UpdDt,'HH:mm') wTime ,
		(CASE WHEN ptc.RecType = 'CAPITAL' THEN 'In' WHEN ptc.RecType = 'LEAVE' THEN 'Out' END) wAction,
		CONCAT((CASE WHEN (r.value IS NULL OR r.value = '' )  THEN '' ELSE r.value + ' ' END), /*wAmt*/FORMAT(ISNULL(Amt/10000,0), '#,##0.####') , ' ' ,
		 (CASE WHEN (c.value IS NULL OR r.value = '' )  THEN '' ELSE c.value END)) wRemark
		FROM 
		PitTranCapital ptc
		INNER JOIN 
		PitTran pt ON pt.RowID = ptc.PitTranRID
		INNER JOIN cteCustWinLossTranRID ON cteCustWinLossTranRID.RowID = pt.RowID
		--INNER JOIN dbo.eRollTran ert
		--ON ecwlt.wRollTranNo = ert.wTranNo
		LEFT JOIN
		@Remark r ON ptc.LeaveAction = r.code
		LEFT JOIN 
		@cType c ON ptc.AmtType = c.code
		WHERE ptc.RecStatus = 'A'
		AND pt.RecStatus <> 'D'
	--	WHERE ecwlr.wInputType = ''
		ORDER BY ptc.UpdDt DESC , ptc.SeqNo
END

GO
