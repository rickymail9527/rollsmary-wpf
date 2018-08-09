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
	BEGIN
		
		DECLARE	@sReturn TABLE (
			 [wCustWinLossTranRID] BIGINT,
			 [wTranNo] VARCHAR(14),
			 [wAgentCodeIn] VARCHAR(14),
			 [wCompNo] INT,
			 [wCompCName] NVARCHAR(30),
			 [wAgentCode_Display] NVARCHAR(30),
			 [wAgentCName] NVARCHAR(30),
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
								mAgent
							WHERE
								wAgentCodeIn = @pAgentCodeIn
						  );

		IF @playerType = 'AGENT'
			With cteAllRollTran AS
				(
					Select RowID, wAgentCodeIn, wTranNo, wCurrCode, wShowType, wTelbSessionID from arch.vwRollTran WITH (nolock)
					UNION ALL
					Select RowID, wAgentCodeIn, wTranNo, wCurrCode, wShowType, wTelbSessionID from dbo.eRollTran WITH (nolock)
				), 
			cteCustWinLoss
					  AS (
						   SELECT
							ert.wTranNo,
							ert.wAgentCodeIn,
							ecwlt.wCompNo,
							mc.wCName AS wCompCName,
							ma.wAgentCode_Display,
							ma.wCName AS wAgentCName,
							mcust.wCustCName,
							ert.wCurrCode,
							mcurr.wCName AS wCurrCodeCName,
							ecwlt.wAgentType,
							ecwlt.RowID,
							ecwlt.wRollingAmt AS wRolling,
							ecwlt.wWinLoss,
							ecwlt.wCustomerRid,
							ecwlt.wStartTime,
							ecwlt.wEndTime,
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
							dbo.eCustWinLossTran ecwlt
							INNER JOIN cteAllRollTran ert ON ecwlt.wRollTranNo = ert.wTranNo
							INNER JOIN dbo.mAgent ma ON ert.wAgentCodeIn = ma.wAgentCodeIn
							INNER JOIN dbo.mCompany mc ON ecwlt.wCompNo = mc.wCompNo
							INNER JOIN dbo.mCustomer mcust ON mcust.RowID = ecwlt.wCustomerRid
							INNER JOIN dbo.mCurrency mcurr ON ert.wCurrCode = mcurr.wCurrCode
							LEFT JOIN dbo.eRollTranDtlOperate ertdo ON ert.wTranNo = ertdo.wTranNo
						   WHERE
							ert.wAgentCodeIn = @pAgentCodeIn
							AND ( ecwlt.wStartTime >= DATEADD(DAY, -2, dbo.fnUTC8Now())
								  OR ecwlt.wEndTime IS NULL )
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
							ecwlr.wCustWinLossTranRID,
							ISNULL(SUM(ecwlr.wAmt), 0) AS wCapital
						   FROM
							dbo.eCustWinLossRemark AS ecwlr
							INNER JOIN cteCustWinLoss ON cteCustWinLoss.RowID = ecwlr.wCustWinLossTranRID
						   WHERE
							ecwlr.wIsAddCapital = 'Y'
							AND ecwlr.wInputType = ''
						   GROUP BY
							ecwlr.wCustWinLossTranRID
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
				With cteAllRollTran AS
				(
					Select RowID, wAgentCodeIn, wTranNo, wCurrCode, wShowType, wTelbSessionID from arch.vwRollTran WITH (nolock)
					UNION ALL
					Select RowID, wAgentCodeIn, wTranNo, wCurrCode, wShowType, wTelbSessionID from dbo.eRollTran WITH (nolock)
				), 
				cteCustWinLoss
						  AS (
							   SELECT TOP 3
								ert.wTranNo,
								ert.wAgentCodeIn,
								ecwlt.wCompNo,
								mc.wCName AS wCompCName,
								ma.wAgentCode_Display,
								ma.wCName AS wAgentCName,
								mcust.wCustCName,
								ert.wCurrCode,
								mcurr.wCName AS wCurrCodeCName,
								ecwlt.wAgentType,
								ecwlt.RowID,
								ecwlt.wRollingAmt AS wRolling,
								ecwlt.wWinLoss,
								ecwlt.wCustomerRid,
								ecwlt.wStartTime,
								ecwlt.wEndTime,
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
								dbo.eCustWinLossTran ecwlt
								INNER JOIN cteAllRollTran ert ON ecwlt.wRollTranNo = ert.wTranNo
								INNER JOIN dbo.mAgent ma ON ert.wAgentCodeIn = ma.wAgentCodeIn
								INNER JOIN dbo.mCompany mc ON ecwlt.wCompNo = mc.wCompNo
								INNER JOIN dbo.mCustomer mcust ON mcust.RowID = ecwlt.wCustomerRid
								INNER JOIN dbo.mCurrency mcurr ON ert.wCurrCode = mcurr.wCurrCode
								LEFT JOIN dbo.eRollTranDtlOperate ertdo ON ert.wTranNo = ertdo.wTranNo
							   WHERE
								ert.wAgentCodeIn = @pAgentCodeIn
							   ORDER BY
								ecwlt.wStartTime DESC,
								ecwlt.wEndTime DESC,
								ecwlt.RowID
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
								ecwlr.wCustWinLossTranRID,
								ISNULL(SUM(ecwlr.wAmt), 0) AS wCapital
							   FROM
								dbo.eCustWinLossRemark AS ecwlr
								INNER JOIN cteCustWinLoss ON cteCustWinLoss.RowID = ecwlr.wCustWinLossTranRID
							   WHERE
								ecwlr.wIsAddCapital = 'Y'
								AND ecwlr.wInputType = ''
							   GROUP BY
								ecwlr.wCustWinLossTranRID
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
