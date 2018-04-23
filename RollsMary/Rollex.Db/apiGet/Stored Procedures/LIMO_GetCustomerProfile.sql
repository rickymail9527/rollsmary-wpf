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
        WITH    cteCaptial
                  AS (
                       SELECT
                        ab.wAgentCodeIn
                       FROM
                        [RollsMary].[dbo].[mAgentBal] ab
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
                ISNULL(ma.wCName,wAgentCode_Display) AS AgentName,
                wAgentLevel AS AgentLevel,
                ISNULL(mae.wMarketLevelType,'EMPTY') AS MarketLevelType,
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
				ma.wUpLvlAgentCodeIn
            FROM
                dbo.mAgent ma
                LEFT JOIN dbo.mAgentRemarkHis marh ON marh.wAgentCodeIn = ma.wAgentCodeIn
                LEFT JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
                LEFT JOIN dbo.mUsr mu ON mu.RowID = marh.wUpdBy
                LEFT JOIN cteCaptial cap ON cap.wAgentCodeIn = ma.wAgentCodeIn
            WHERE
				ma.wType IN ('AGENT','AUTH','STORE')
				--AND 
				--ma.wStatus = 'A'
				AND 
                ((
                  ma.wUpdDt > @pFromDateTime 
                ) OR
                (
                  ma.wCreateDate > @pFromDateTime 
                )
				OR (ISNULL(@pFromDateTime,'') = '' AND ISNULL(@pToDateTime,'') = '')
				)
            ORDER BY
                ma.wAgentCodeIn,
                marh.wCurDateTime;
    END;