SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [apiGet].[LIMO_GetCustomerProfileByAgentCodeIn]
    @pAgentCodeIn varchar(14),
    @pAgentCode NVARCHAR(20)
-- Sample Call:
-- Exec apiGet.[LIMO_GetCustomerProfileByAgentCodeIn] @pAgentCodeIn = '1000010180', @pAgentCode = ''
AS
    BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
        SET NOCOUNT ON;

		DECLARE @sAgentCodeIn VARCHAR(14) = ''

		IF (@pAgentCode != '' AND (@pAgentCodeIn = '' OR @pAgentCodeIn IS NULL))
		BEGIN
		SELECT TOP 1 @sAgentCodeIn = wAgentCodeIn FROM mAgent 
				WHERE (wAgentCode=@pAgentCode Or wAgentCode_Old=@pAgentCode Or wAgentCode_Src=@pAgentCode) 
						And wType Not In ('AUTH') AND wStatus='A'
		END

        ;WITH    cteCaptial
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
                CONVERT(DATETIME,ISNULL(ma.wUpdDt,ma.wCreateDate)) AS UpdDatetime,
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
				'N' as IsMarketingClient,
				ma.wNationality AS wCountry,
				mcp.RowID AS wProvince,
				mcc.RowID AS wCity,
				mcy.RowID AS wCounty,
				mcs.RowID AS wStreet,
				mae.wIsPatron,
				ISNULL(ISNULL(ma2.wCName,ma2.wAgentCode_Display),'') AS wHiddenBossName,
				ma.wAuthIdentity,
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
            WHERE
				ma.wType IN ('AGENT','AUTH','STORE')
				--AND 
				--ma.wStatus = 'A'
				AND 
				(ma.wAgentCodeIn = @pAgentCodeIn OR  ma.wAgentCodeIn = @sAgentCodeIn)
            ORDER BY
                ma.wAgentCodeIn,
                marh.wCurDateTime;
    END;


GO
