SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentCheckinActivities] (
	 /*
		SUN CRM 1.10 GetAgentCheckinActivities

		EXEC [apiGet].[SUNCRM_GetAgentCheckinActivities] '1000010180'
	*/
	 @pAgentCodeIn AS VARCHAR(14)
	)
AS

--DECLARE @pAgentCodeIn AS VARCHAR(14) = '9000034999'
	BEGIN
		
		DECLARE	@sReturn TABLE (
			 [wCustWinLossTranRID] BIGINT,
			 [wTranNo] VARCHAR(14),
			 [wAgentCodeIn] VARCHAR(14),
			 [wCompNo] INT,
			 [wCompCName] NVARCHAR(30),
			 [wAgentCode_Display] NVARCHAR(30),
			 [wAgentCName] NVARCHAR(50),
			 [wCustCName] NVARCHAR(30),
			 [wCustomerRid] BIGINT,
			 [wCurrCode] VARCHAR(3),
			 [wCurrCodeCName] NVARCHAR(20),
			 [wAgentType] VARCHAR(15),
			 [wRolling] DECIMAL(18, 4),
			 [wWinLoss] DECIMAL(18, 4),
			 [wCapital] DECIMAL(18, 4),
			 [wStartTime] DATETIME2(7),
			 [wEndTime] DATETIME2(7),
			 [wIsBPlay] VARCHAR(1),
			 [wIsTelb] VARCHAR(1),
			 [wIsOperate] VARCHAR(1),
			 [wCustCnt] INT
			);

		--SELECT * FROM @sReturn AS sr; RETURN;

	   
		DECLARE	@playerType NVARCHAR(30);
		SET @playerType = (
							SELECT
								ISNULL(wAgentType, '')
							FROM
								RollsMary.dbo.mAgent
							WHERE
								wAgentCodeIn = @pAgentCodeIn
						  );

		IF @playerType = 'AGENT'
			With cteAllRollTran AS
				(
					Select RowID, wAgentCodeIn, wTranNo, wCurrCode, wShowType, wTelbSessionID,wRolling,wCustWinLoss from RollsMary.arch.vwRollTran WITH (nolock)
					UNION ALL
					Select RowID, wAgentCodeIn, wTranNo, wCurrCode, wShowType, wTelbSessionID,wRolling,wCustWinLoss from RollsMary.dbo.eRollTran WITH (nolock)
				), 
			cteCustWinLoss
					  AS (
						   SELECT
							ert.wTranNo,
							ert.wAgentCodeIn,
							pt.CompNo AS wCompNo,
							mc.wCName AS wCompCName,
							ma.wAgentCode_Display,
							ma.wCName AS wAgentCName,
							ISNULL(mat.wCName, ISNULL(ct.CustName,ptc.CustName))  AS wCustCName,
							ert.wCurrCode,
							mcurr.wCName AS wCurrCodeCName,
							pt.AgentType AS wAgentType,
							pt.RowID,
							ert.wRolling AS wRolling,
							ert.wCustWinLoss AS wWinLoss,
							ptc.ReferRID AS wCustomerRid,
							pt.CheckInDT AS wStartTime,
							pt.CheckOutDT AS wEndTime,
							CASE WHEN ISNULL(ert.wShowType, '') = 'B' THEN 'Y'
								 ELSE 'N'
							END AS wIsBPlay,
							CASE WHEN ISNULL(ert.wTelbSessionID, '') = '' THEN 'Y'
								 ELSE 'N'
							END AS wIsTelb,
							CASE WHEN ISNULL(ertdo.wOperateTranRefNo, '') = '' THEN 'N'
								 ELSE 'Y'
							END AS wIsOperate
						   FROM
						    dbo.PitTran pt
							--LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'				
							--RollsMary.dbo.eCustWinLossTran ecwlt
							INNER JOIN cteAllRollTran ert ON pt.RollTranNo = ert.wTranNo
							INNER JOIN RollsMary.dbo.mAgent ma ON ert.wAgentCodeIn = ma.wAgentCodeIn
							INNER JOIN RollsMary.dbo.mCompany mc ON pt.CompNo = mc.wCompNo
							INNER JOIN dbo.PitTranCust ptc ON ptc.PitTranRID=pt.RowID	
							LEFT JOIN dbo.Customer ct ON ptc.ReferRID=ct.RowID AND ptc.CustType = 'CUST'
							LEFT JOIN RollsMary.dbo.mAgent AS mat ON ptc.ReferRID = mat.RowID AND ptc.CustType IN ('OWNER','AUTH','BOSS')
					--		INNER JOIN RollsMary.dbo.mCustomer mcust ON mcust.RowID = ptc.ReferRID
							LEFT JOIN RollsMary.dbo.mCurrency mcurr ON ert.wCurrCode = mcurr.wCurrCode
							LEFT JOIN RollsMary.dbo.eRollTranDtlOperate ertdo ON ert.wTranNo = ertdo.wTranNo
						   WHERE
							ert.wAgentCodeIn = @pAgentCodeIn
							AND ( pt.CheckInDT >= DATEADD(DAY, -2, dbo.fnUTC8Now())
								  OR pt.CheckOutDT IS NULL )
						 ),
					cteCustCnt
					  AS (
						   SELECT
							COUNT(DISTINCT cwl.wCustomerRid) AS wCustCnt
						   FROM
							cteCustWinLoss cwl
						 ),
					cteCaptial
					  AS (
						   SELECT
							ptc.PitTranRID AS wCustWinLossTranRID,
							ISNULL(SUM(ptc.Amt/10000), 0) AS wCapital
						   FROM
						   dbo.PitTranCapital ptc 
						--	RollsMary.dbo.eCustWinLossRemark AS ecwlr
							INNER JOIN cteCustWinLoss ON cteCustWinLoss.RowID = ptc.PitTranRID
						   WHERE
							ptc.IsAddCapital = 'Y' 
							AND ptc.RecType='CAPITAL' AND ptc.RecStatus = 'A'
						--	AND ptc.InputType = ''
						   GROUP BY
							ptc.PitTranRID
						 )
				SELECT
					cwl.RowID AS wCustWinLossTranRID,
					cwl.wTranNo,
					cwl.wAgentCodeIn,
					cwl.wCompNo,
					cwl.wCompCName,
					cwl.wAgentCode_Display,
					cwl.wAgentCName,
					cwl.wCustCName,
					cwl.wCustomerRid,
					cwl.wCurrCode,
					cwl.wCurrCodeCName,
					cwl.wAgentType,
					ISNULL(cwl.wRolling, 0) / 10000 AS wRolling,
					ISNULL(cwl.wWinLoss * (-1), 0) / 10000 AS wWinLoss, --2018-03-01 OP#16857 API 所有相關Winloss數據的資料, 結果都需要乘 (-1)
					ISNULL(cl.wCapital, 0) AS wCapital,
					cwl.wStartTime,
					cwl.wEndTime,
					cwl.wIsBPlay,
					cwl.wIsTelb,
					cwl.wIsOperate,
					cc.wCustCnt
				FROM
					cteCustWinLoss cwl
					LEFT JOIN cteCaptial cl ON cl.wCustWinLossTranRID = cwl.RowID
					JOIN cteCustCnt cc ON 1 = 1
				ORDER BY
					cwl.wStartTime DESC,
					cwl.wEndTime DESC;

		ELSE
			IF @playerType = 'GAMBLERS'
				WITH cteAllRollTran AS
				(
					SELECT RowID, wAgentCodeIn, wTranNo, wCurrCode, wShowType, wTelbSessionID,wRolling,wCustWinLoss FROM RollsMary.arch.vwRollTran WITH (NOLOCK)
					UNION ALL
					SELECT RowID, wAgentCodeIn, wTranNo, wCurrCode, wShowType, wTelbSessionID,wRolling,wCustWinLoss FROM RollsMary.dbo.eRollTran WITH (NOLOCK)
				), 
				cteCustWinLoss
						  AS (
							   SELECT TOP 3
								ert.wTranNo,
								ert.wAgentCodeIn,
								pt.CompNo AS wCompNo,
								mc.wCName AS wCompCName,
								ma.wAgentCode_Display,
								ma.wCName AS wAgentCName,
								ISNULL(mat.wCName, ISNULL(ct.CustName,ptc.CustName))  AS wCustCName,
								ert.wCurrCode,
								mcurr.wCName AS wCurrCodeCName,
								pt.AgentType AS wAgentType,
								pt.RowID,
								ert.wRolling AS wRolling,
								ert.wCustWinLoss AS wWinLoss,
								ptc.ReferRID AS wCustomerRid,
								pt.CheckInDT AS wStartTime,
								pt.CheckOutDT AS wEndTime,
								CASE WHEN ISNULL(ert.wShowType, '') = 'B' THEN 'Y'
									 ELSE 'N'
								END AS wIsBPlay,
								CASE WHEN ISNULL(ert.wTelbSessionID, '') = '' THEN 'Y'
									 ELSE 'N'
								END AS wIsTelb,
								CASE WHEN ISNULL(ertdo.wOperateTranRefNo, '') = '' THEN 'N'
									 ELSE 'Y'
								END AS wIsOperate
							   FROM
							    dbo.PitTran pt
							    --LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
								INNER JOIN dbo.PitTranCust ptc ON ptc.PitTranRID=pt.RowID                                 
								INNER JOIN cteAllRollTran ert ON pt.RollTranNo = ert.wTranNo
								INNER JOIN RollsMary.dbo.mAgent ma ON ert.wAgentCodeIn = ma.wAgentCodeIn
								INNER JOIN RollsMary.dbo.mCompany mc ON pt.CompNo = mc.wCompNo
								LEFT JOIN dbo.Customer ct ON ptc.ReferRID=ct.RowID AND ptc.CustType = 'CUST'
								LEFT JOIN RollsMary.dbo.mAgent AS mat ON ptc.ReferRID = mat.RowID AND ptc.CustType IN ('OWNER','AUTH','BOSS')
							--	INNER JOIN RollsMary.dbo.mCustomer mcust ON mcust.RowID = ptc.ReferRID 
								LEFT JOIN RollsMary.dbo.mCurrency mcurr ON ert.wCurrCode = mcurr.wCurrCode
								LEFT JOIN RollsMary.dbo.eRollTranDtlOperate ertdo ON ert.wTranNo = ertdo.wTranNo
							   WHERE
								ert.wAgentCodeIn = @pAgentCodeIn
							   ORDER BY
								pt.CheckInDT DESC,
								pt.CheckOutDT DESC,
								pt.RowID
							 ),
						cteCustCnt
						  AS (
							   SELECT
								COUNT(DISTINCT cwl.wCustomerRid) AS wCustCnt
							   FROM
								cteCustWinLoss cwl
							 ),
						cteCaptial
						  AS (
							   SELECT
								ptc.PitTranRID  AS wCustWinLossTranRID,
								ISNULL(SUM(ptc.Amt/10000), 0) AS wCapital
							   FROM
								dbo.PitTranCapital ptc
							--	RollsMary.dbo.eCustWinLossRemark AS ecwlr
								INNER JOIN cteCustWinLoss ON cteCustWinLoss.RowID =ptc.PitTranRID
							   WHERE
								ptc.IsAddCapital = 'Y' AND ptc.RecStatus = 'A'
							--	AND ecwlr.wInputType = ''
							   GROUP BY
								ptc.PitTranRID
							 )
					SELECT
						cwl.RowID AS wCustWinLossTranRID,
						cwl.wTranNo,
						cwl.wAgentCodeIn,
						cwl.wCompNo,
						cwl.wCompCName,
						cwl.wAgentCode_Display,
						cwl.wAgentCName,
						cwl.wCustCName,
						cwl.wCustomerRid,
						cwl.wCurrCode,
						cwl.wCurrCodeCName,
						cwl.wAgentType,
						ISNULL(cwl.wRolling, 0) / 10000 AS wRolling,
						ISNULL(cwl.wWinLoss * (-1), 0) / 10000 AS wWinLoss, --2018-03-01 OP#16857 API 所有相關Winloss數據的資料, 結果都需要乘 (-1)
						ISNULL(cl.wCapital, 0) AS wCapital,
						cwl.wStartTime,
						cwl.wEndTime,
						cwl.wIsBPlay,
						cwl.wIsTelb,
						cwl.wIsOperate,
						cc.wCustCnt
					FROM
						cteCustWinLoss cwl
						LEFT JOIN cteCaptial cl ON cl.wCustWinLossTranRID = cwl.RowID
						JOIN cteCustCnt cc ON 1 = 1
					ORDER BY
						cwl.wStartTime DESC,
						cwl.wEndTime DESC;
                     
	END;
	
GO
