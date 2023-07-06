SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetVIPRollTran] (
	@pAgendCodeIn varchar(14),
	@pInDateTime DATETIME2 = null,
	@pPageNum INT = 1,
    @pPageSize INT = 999

	/*
		EXEC [spq].[GetVIPRollTran] 1000031235

		EXEC [spq].[GetVIPRollTran] 1000010180, '2016-09-29 11:25:55'


		EXEC [spq].[GetVIPRollTran] '1000031235',1,99999999
		select top 100 wWinLoss,wRollingKey,* from eRollTran
		select top 100 * from eRollTran
		SELECT wInDateTime,wOutDateTime FROM dbo.eRollTran
	*/
)

AS
BEGIN
	SET NOCOUNT ON;

	IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

	DECLARE @sTodayDT AS DATETIME2 = GETDATE(),
			@sMonthStart AS DATETIME2,
			@sMonthEnd AS DATETIME2,
			@sSettlePeriodCompNo AS int ;

	--SELECT @sMonthStart = wStartDateTime, @sMonthEnd = wEndDateTime 
	--FROM dbo.mSettlePeriod WHERE wYear = DATEPART(yyyy, GETDATE()) AND wMonth = DATEPART(mm,GETDATE()) AND wCompNo = 95;

			DECLARE @AgentIdentity AS TABLE(
				wShareLevel int,
				wAgentLevel int,
				wIsCapital char(1),
				wDirectCredit char(1),
				wIsCredit char(1),
				wAgentType varchar(15),
				wIsDownLevel char(1),
				wAgentIdentity varchar(20)
			)
            

			INSERT INTO @AgentIdentity SELECT * FROM fnGetAgentIdentity(@pAgendCodeIn)

			--SELECT * FROM @AgentIdentity

			DECLARE @AgentIdenity_AgentType AS NVARCHAR(15);
			SET @AgentIdenity_AgentType =  (SELECT TOP 1 wAgentType FROM @AgentIdentity)

			SET @AgentIdenity_AgentType = 
				CASE 
				  WHEN @AgentIdenity_AgentType = 'SHARE' THEN N'股東'
				  WHEN @AgentIdenity_AgentType = 'SEC_SHARE' THEN N'二線股東'
				  WHEN @AgentIdenity_AgentType = 'GAMBLERS' THEN N'玩家'
				  WHEN @AgentIdenity_AgentType = 'AGENT' THEN N'代理'
				  WHEN @AgentIdenity_AgentType = 'CREDIT_GAMBLERS' THEN N'批額玩家'
				  WHEN @AgentIdenity_AgentType = 'CREDIT_AGENT' THEN N'二線玩家'
				  WHEN @AgentIdenity_AgentType = 'SEC_AGENT' THEN N'二線代理'
				  WHEN @AgentIdenity_AgentType = 'SEC_CREDIT_GAMBLERS' THEN N'二線批額玩家'
				  WHEN @AgentIdenity_AgentType = 'SEC_CREDIT_AGENT' THEN N'二線批額代理'
				  END;

			WITH cteRollTran AS (
				--SELECT * FROM dbo.eRollTran t WHERE wInDateTime BETWEEN @sMonthStart AND @sMonthEnd and t.wStatus = 'O' 
				SELECT * FROM dbo.eRollTran t WHERE t.wStatus = 'O' 
					AND (@pInDateTime IS NULL OR CONVERT(DATE,@pInDateTime) BETWEEN CONVERT(DATE,t.wInDateTime) AND CONVERT(DATE,ISNULL(t.wOutDateTime,GETDATE())))
					UNION ALL
				SELECT * FROM dbo.eRollTran t 
				WHERE 
					CONVERT(DATE,wOutDateTime) = CONVERT(DATE,GETDATE()) AND
					 t.wStatus = 'C' 
					AND (@pInDateTime IS NULL OR CONVERT(DATE,@pInDateTime) BETWEEN CONVERT(DATE,t.wInDateTime) AND CONVERT(DATE,t.wOutDateTime))
			),
			cteRegionList AS (
			SELECT c.wCompNo,ISNULL(mLookUp_SUBREGION.wTitle,mlu_Location.wTitle) AS wtitle FROM 
			dbo.mCompany c 
			LEFT JOIN crm.dbo.mLookUp AS mlu_SUBREGIONCOMP ON mlu_SUBREGIONCOMP.wType = 'SUBREGIONCOMP' AND mlu_SUBREGIONCOMP.wLangCd = 'zh-tw' AND c.wCompNo = mlu_SUBREGIONCOMP.wCode
			LEFT JOIN crm.dbo.mLookUp AS mLookUp_SUBREGION ON mLookUp_SUBREGION.wType = 'SUBREGION' AND mLookUp_SUBREGION.wLangCd = 'zh-tw' AND mlu_SUBREGIONCOMP.wParentCode = mLookUp_SUBREGION.wCode
			LEFT JOIN dbo.mLookUp mlu_Location ON mlu_Location.wType = 'COUNTRY' AND c.wLocation = mlu_Location.wCode
			),
			cteData AS (
			SELECT
				eRT.RowID,
				eRT.wTranNo,
				regionList.wTitle AS wCompanyCName, --Region
				cage.wCName AS wCageCName,
				a.wAgentCode_Display AS wAgentCode_Display,
				a.wCName AS wAgentCName,
				LEFT(currency.wCName,1)  AS wCurrencyCode, 
				CASE WHEN (eRT.wShowType IS NULL OR eRT.wShowType = '' OR eRT.wShowType = 'BX') THEN 'A' ELSE eRT.wShowType END AS wShowType,
				CAST(CAST(ert.wRollingKey AS BIGINT) AS varchar) AS wRollingKey, --本金資料
				@AgentIdenity_AgentType AS wAgentType,
				mlu.wTitle AS wTitle,
				--CAST(eCWLT.wWinLoss AS BIGINT) AS wWinLoss,
				eRT.wWinLoss, 
				ert.wInDateTime AS wInDateTime
			FROM 
				cteRollTran eRT INNER JOIN mCompany c ON eRT.wCompNo = c.wCompNo
				INNER JOIN mCage cage ON ert.wCageCodeIn = cage.wCageCodeIn
				INNER JOIN dbo.mAgent a ON ert.wAgentCodeIn = a.wAgentCodeIn
				INNER JOIN dbo.mCurrency currency ON ert.wCurrCode = currency.wCurrCode
				--INNER JOIN dbo.eCustWinLossTran eCWLT ON eRT.wTranNo = eCWLT.wRollTranNo
				INNER JOIN mlookup mlu ON CAST(a.wAgentLevel AS VARCHAR) = mlu.wcode and mlu.wType = 'AGENT_ACCT_TYPE'
				--INNER JOIN dbo.mLookUp mlu_Location ON mlu_Location.wType = 'COUNTRY' AND c.wLocation = mlu_Location.wCode
				INNER JOIN cteRegionList regionList ON regionList.wCompNo = c.wCompNo
			WHERE 
				eRT.wAgentCodeIn = @pAgendCodeIn
			),
            cteCount AS ( SELECT   wRecordCount = COUNT(*) FROM cteData)
			SELECT  d.* ,
                    c.wRecordCount
            FROM    cteData d ,
                    cteCount c
            ORDER BY d.wInDateTime DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
		FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE );


            
END
GO
