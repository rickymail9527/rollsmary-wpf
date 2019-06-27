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



	SET @playerType = (SELECT ISNULL(ma.wAgentType, '') FROM mAgent ma where ma.wAgentCodeIn = @pAgentCodeIn);	

	IF @playerType = 'AGENT'
		With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wTranNo from arch.vwRollTran WITH (nolock)
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo from dbo.eRollTran WITH (nolock)
		),
		cteCustWinLossTranRID AS (
			SELECT DISTINCT
				ecwlt.RowID,
				ecwlt.wStartTime,
				ecwlt.wEndTime
			FROM
				dbo.eCustWinLossTran AS ecwlt
				INNER JOIN cteAllRollTran AS ert WITH (nolock) ON ecwlt.wRollTranNo = ert.wTranNo
				--INNER JOIN dbo.eRollTranDtl AS ertd ON ertd.wTranNo = ert.wTranNo
			WHERE
				ert.wAgentCodeIn = @pAgentCodeIn
				AND (ecwlt.wStartTime >= @sTwoDaysFmToday OR ecwlt.wEndTime IS NULL)
		)
		SELECT ecwlr.wCustWinLossTranRID wCustWinLossTranRID, ecwlt.wRollTranNo, ecwlr.wUpdDt wCurDateTime, 
		ISNULL(ecwlr.wDate,ecwlt.wDate) wDate, FORMAT(ecwlr.wUpdDt,'HH:mm') wTime ,
		(CASE WHEN ecwlr.wRemarkType = 'CAPITAL' THEN 'In' WHEN ecwlr.wRemarkType = 'LEAVE' THEN 'Out' END) wAction,
		CONCAT((CASE WHEN (r.value is NULL OR r.value = '' )  THEN '' ELSE r.value + ' ' END), /*wAmt*/FORMAT(ISNULL(wAmt,0), '#,##0.####') , ' ' ,
		 (CASE WHEN (c.value is NULL OR r.value = '' )  THEN '' ELSE c.value END)) wRemark
		FROM 
		eCustWinLossRemark ecwlr
		INNER JOIN 
		eCustWinLossTran ecwlt on ecwlt.RowID = ecwlr.wCustWinLossTranRID
		INNER JOIN cteCustWinLossTranRID ON cteCustWinLossTranRID.RowID = ecwlt.RowID
		--INNER JOIN dbo.eRollTran ert
		--ON ecwlt.wRollTranNo = ert.wTranNo
		LEFT JOIN
		@Remark r on ecwlr.wAction = r.code
		LEFT JOIN 
		@cType c on ecwlr.wAmtType = c.code
		WHERE ecwlr.wInputType = ''
		--AND (ecwlt.wStartTime >= DATEADD(DAY,-2,dbo.fnUTC8Now()) OR ecwlt.wEndTime IS NULL)
		ORDER BY ecwlr.wUpdDt desc , ecwlr.wSeqNo

	ELSE IF @playerType = 'GAMBLERS'
		With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wTranNo from arch.vwRollTran WITH (nolock)
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo from dbo.eRollTran WITH (nolock)
		),cteCustWinLossTranRID AS (
			SELECT DISTINCT TOP 3
				ecwlt.RowID,
				ecwlt.wStartTime,
				ecwlt.wEndTime
			FROM
				dbo.eCustWinLossTran AS ecwlt
				INNER JOIN cteAllRollTran AS ert WITH (nolock) ON ecwlt.wRollTranNo = ert.wTranNo
				--INNER JOIN dbo.eRollTranDtl AS ertd ON ertd.wTranNo = ert.wTranNo
			WHERE
				ert.wAgentCodeIn = @pAgentCodeIn
			ORDER BY
				ecwlt.wStartTime DESC,
				ecwlt.wEndTime DESC,
				ecwlt.RowID
		)
		SELECT ecwlr.wCustWinLossTranRID wCustWinLossTranRID, ecwlt.wRollTranNo, ecwlr.wUpdDt wCurDateTime, 
		ISNULL(ecwlr.wDate,ecwlt.wDate) wDate, FORMAT(ecwlr.wUpdDt,'HH:mm') wTime ,
		(CASE WHEN ecwlr.wRemarkType = 'CAPITAL' THEN 'In' WHEN ecwlr.wRemarkType = 'LEAVE' THEN 'Out' END) wAction,
		CONCAT((CASE WHEN (r.value is NULL OR r.value = '' )  THEN '' ELSE r.value + ' ' END),  /*wAmt*/FORMAT(ISNULL(wAmt,0), '#,##0.####') , ' ' , 
		(CASE WHEN (c.value is NULL OR r.value = '' )  THEN '' ELSE c.value END)) wRemark
		FROM 
		eCustWinLossRemark ecwlr
		INNER JOIN 
		eCustWinLossTran ecwlt on ecwlt.RowID = ecwlr.wCustWinLossTranRID
		INNER JOIN cteCustWinLossTranRID ON cteCustWinLossTranRID.RowID = ecwlt.RowID
		--INNER JOIN dbo.eRollTran ert
		--ON ecwlt.wRollTranNo = ert.wTranNo
		LEFT JOIN
		@Remark r on ecwlr.wAction = r.code
		LEFT JOIN 
		@cType c on ecwlr.wAmtType = c.code
		WHERE ecwlr.wInputType = ''
		ORDER BY ecwlr.wUpdDt desc , wSeqNo
END

GO
