SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [apiGet].[LIMO_GetCustomerProfile]
    @pFromDateTime DATETIME2(7),
    @pToDateTime DATETIME2(7)
AS
    BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
        SET NOCOUNT ON;

		--DBML
		--Declare @result AS table ( 
		--	[AgentId] varchar(14), 
		--	[AgentCodeOld] nvarchar(20), 
		--	[AgentCode] nvarchar(30), 
		--	[AgentCodeSrc] nvarchar(20), 
		--	[LineGrp] nvarchar(10), 
		--	[Sex] CHAR(1),
		--	[AgentName] nvarchar(30), 
		--	[AgentLevel] int, 
		--	[MarketLevelType] varchar(20), 
		--	[IsShareholder] varchar(1), 
		--	[StopExp] char(1), 
		--	[PhoneNo] nvarchar(150), 
		--	[Status] char(1), 
		--	[UpdDatetime] datetime2(7), 
		--	[DescId] bigint, 
		--	[wAgentCodeIn] varchar(14), 
		--	[DescDetail] nvarchar(2000), 
		--	[DescCreatedOn] datetime2(7), 
		--	[Location] nvarchar(200), 
		--	[ExpireDatetime] datetime2(7), 
		--	[DescOwner] nvarchar(30), 
		--	[DescStatus] varchar(10), 
		--	[wAccountType] varchar(10), 
		--	[wCreateDate] datetime2(7), 
		--	[wType] varchar(50), 
		--	[wUpLvlAgentCodeIn] varchar(14), 
		--	[IsMarketingClient] varchar(1),
		--    [wCountry] varchar(3), 
		--	[wProvince] bigint, 
		--	[wCity] bigint, 
		--	[wCounty] bigint, 
		--	[wStreet] bigint, 
		--	[wIsPatron] char(1), 
		--	[wHiddenBossName] nvarchar(30), 
		--	[wAuthIdentity] varchar(10), 
		--	[wAgentType] varchar(15) 
		--)
		--SELECT * FROM @result; return;


	   CREATE TABLE #sMDAgentLst (
		  wAgentCodeIn VARCHAR(14),
		  wUpdDt	  DATETIME2(7)
	   );

	   INSERT INTO #sMDAgentLst ( wAgentCodeIn, wUpdDt )
	   EXEC spq.GetMDAgentLst;

			WITH    cteCaptial
                  AS (
                       SELECT
                        ab.wAgentCodeIn
                       FROM
							mAgentBal ab
                       WHERE
                        ab.wCapitalAmt > 0 OR
                        ab.wForeignCapitalAmt > 0
                       GROUP BY
                        ab.wAgentCodeIn
                     )
            SELECT
                ma.wAgentCodeIn AS AgentId,
                ma.wAgentCode_Old AS AgentCodeOld,
                ma.wAgentCode_Display AS AgentCode,
                ma.wAgentCode_Src AS AgentCodeSrc,
				ma.wLineGrp As LineGrp,
				ma.wSex AS Sex,
                ISNULL(ma.wCName,ma.wAgentCode_Display) AS AgentName,
                ma.wAgentLevel AS AgentLevel,
                (CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END) AS MarketLevelType,
                CASE WHEN ( cap.wAgentCodeIn IS NOT NULL ) THEN 'Y'
                     ELSE 'N'
                END AS IsShareholder,
                ISNULL(mae.wStopExp,'N') AS StopExp,
                ma.wTel AS PhoneNo,
                ma.wStatus AS Status,

                CASE WHEN ma.wAgentCodeIn = mda.wAgentCodeIn  THEN 
					CASE WHEN mda.wUpdDt > CONVERT(DATETIME,ISNULL(ma.wUpdDt,ma.wCreateDate)) THEN mda.wUpdDt ELSE CONVERT(DATETIME,ISNULL(ma.wUpdDt,ma.wCreateDate)) END 
				ELSE CONVERT(DATETIME,ISNULL(ma.wUpdDt,ma.wCreateDate)) END AS UpdDatetime,

                marh.RowID AS DescId,
                marh.wAgentCodeIn,
                marh.wRemark AS DescDetail,
                CONVERT(DATETIME,marh.wCurDateTime) AS DescCreatedOn,
                marh.wLocation AS Location,
                CONVERT(DATETIME,ISNULL(marh.wExpireDatetime,DATEADD(YEAR,1000,GETDATE()))) AS ExpireDatetime,
                mu.wCName AS DescOwner,
                mu.wStatus AS DescStatus,
				ma.wAccountType,
				CONVERT(DATETIME,ma.wCreateDate) AS wCreateDate,
				ma.wType,
				ma.wUpLvlAgentCodeIn,
				CASE WHEN ma.wAgentCodeIn = mda.wAgentCodeIn THEN 'Y' ELSE 'N' END  as IsMarketingClient,
				ma.wNationality AS wCountry,
				mcp.RowID AS wProvince,
				mcc.RowID AS wCity,
				mcy.RowID AS wCounty,
				mcs.RowID AS wStreet,
				mae.wIsPatron,
				ISNULL(ISNULL(ma2.wCName,ma2.wAgentCode_Display),'') AS wHiddenBossName,
				ISNULL(ma.wAuthIdentity,'') AS wAuthIdentity,
				ma.wAgentType
            FROM
                dbo.mAgent ma
                LEFT JOIN dbo.mAgentRemarkHis marh ON marh.wAgentCodeIn = ma.wAgentCodeIn
                LEFT JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
				LEFT JOIN dbo.mAgentIdentity mi ON mi.wAgentCodeIn = ma.wAgentCodeIn AND mi.wType = 'STAR'
                LEFT JOIN dbo.mUsr mu ON mu.RowID = marh.wUpdBy
                LEFT JOIN cteCaptial cap ON cap.wAgentCodeIn = ma.wAgentCodeIn
				LEFT JOIN dbo.mCountryDtl mcp ON mcp.wCountryDtlCode = mae.wProvinceCode
				LEFT JOIN dbo.mCountryDtl mcc ON mcc.wCountryDtlCode = mae.wCityCode
				LEFT JOIN dbo.mCountryDtl mcy ON mcy.wCountryDtlCode = mae.wCountyCode
				LEFT JOIN dbo.mCountryDtl mcs ON mcs.wCountryDtlCode = mae.wStreetCode
				LEFT JOIN dbo.mAgent ma2 ON ma2.wUpLvlAgentCodeIn = ma.wAgentCodeIn AND ma2.wAuthIdentity = 'BOSS' AND ma2.wType = 'AUTH'
				LEFT JOIN #sMDAgentLst mda ON ma.wAgentCodeIn = mda.wAgentCodeIn
            WHERE
				ma.wType IN ('AGENT','AUTH','STORE')
				--AND 
				--ma.wStatus = 'A'
				AND 
                ( (ma.wUpdDt > @pFromDateTime) OR (ma.wCreateDate > @pFromDateTime ) OR (marh.wCurDateTime > @pFromDateTime) OR (mda.wUpdDt > @pFromDateTime)
				OR (ISNULL(@pFromDateTime,'') = '' AND ISNULL(@pToDateTime,'') = '')
				)
            ORDER BY
                ma.wAgentCodeIn,
                marh.wCurDateTime;

		  IF OBJECT_ID('tempdb..#sMDAgentLst') IS NOT NULL
			 DROP TABLE #sMDAgentLst;

    END;
GO
