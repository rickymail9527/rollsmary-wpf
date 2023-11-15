SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	戶口資料表
*/

CREATE PROCEDURE [spq].[GetRptAgentInfo](
-- exec spq.GetRptAgentInfo '01/01/2014', '09/12/2099', '', '', 'N','','N'
@pFCreateDate AS   DATETIME,
@pTCreateDate AS   DATETIME,
@pLineGrp       NVARCHAR(10),
@pAgentCodeIn   VARCHAR(14),
@pIncludeAll AS    VARCHAR(1), -- 'N' - status='A' only
@pStoreNegative AS VARCHAR(1)   = '',			--'' =Show All, 'Y' = Show Negative Account , 'N' = Show Not Negative Account
@pIncludeInactiveAccount AS			VARCHAR(1)

)
AS
     BEGIN
         SET NOCOUNT ON;
	--dbml
	
/*	DECLARE @sRtnList TABLE (
			wAllLevelAgentCodeIn	varchar(200),
			wLvlAgentCodeIn			varchar(14),
			wlevel					int,					
			wShareCode				nvarchar(20),
			wShareName				nvarchar(60),
			wAgentCodeIn			varchar(14),
			wAgentCode				nvarchar(20),	
			wCName					nvarchar(60),
			wLvlAgentCode_Display	nvarchar(60),		
			wLvlCName				nvarchar(60),
			wTel					nvarchar(300),
			wIDNo					varchar(50),
			companyName				nvarchar(60),
			wCompNo					int,
			wCageCName				nvarchar(60),
			wCageCodeIn				varchar(14),
			UpLvAgentCName			nvarchar(60),
			wchineseName			nvarchar(60),	
			wEName					nvarchar(80),
			wNickName				nvarchar(80),
			wSex					char(1),
			wNationality			varchar(3),
			countryName				nvarchar(200),
			wLang1					nvarchar(100),
			wAccountType			nvarchar(100),
			wProvince				nvarchar(100),
			AgStatus				nvarchar(10),
			wAddress				nvarchar(400),
			wTelSMS					varchar(200),
			wTelSMS_IOU				varchar(200),
			wTelSMS_Roll			varchar(200),
			wTelSMS_Exp				varchar(200),
			wRemark					nvarchar(1000),
			wGroupRemark			nvarchar(4000),
			CreateDate				varchar(10),
			BirthDate				varchar(10),
			ShareJoinDate			varchar(10),
			wAgentCode_Display		nvarchar(60),
			wStoreNegative			char(1),
			wStoreNegativeAmt		numeric(18,4),
			wIsDirectCreditAcc		char(1),
			wAgentLevel				int,
			wCreditAmt				numeric(18,4),
			wInAmt					numeric(18,4),
			wAgentType				nvarchar(100)
		);

	SELECT * FROM @sRtnList
	RETURN
	--*/

	/* -- OP#981 移除六個月限制
	IF DATEDIFF(MONTH, ISNULL(@pFCreateDate, '19900101'), dbo.fnUTC8Now()) >= 6 BEGIN
		; THROW 99999, 'Date range must be within 6 months', 1;
	END
	*/
	


         --DECLARE @sTmpShareLevelList TABLE (
         CREATE TABLE #sTmpShareLevelList
         (wAgentCodeIn         VARCHAR(14),
          wLvlAgentCodeIn      VARCHAR(14),
          wAgentCode_Display   NVARCHAR(50),
          wAgentCName          NVARCHAR(50),
          wSort1               NVARCHAR(20),
          wSort2               NVARCHAR(20),
          wSort3               NVARCHAR(20),
          wlevel               INT,
          wAgentLevel          INT,
          wAllLevelAgentCodeIn VARCHAR(300)
         );

		-- CREATE TABLE #sAgentTypeRatioLst
		--(
		--	wAgentCodeIn varchar(14),
		--	wAgentCount int,
		--	wGamblersCount int,
		--	wAgentCapital numeric(22,4),
		--	wGamblersCapital numeric(22,4),
		--	wAgentType varchar(15)
		--)


         ----------------------------------------------------------------------------------------------------
         DECLARE @sYearMth VARCHAR(6), @sDefaultMainCompNo INT, @sDefaultMainCageCodeIn varchar(14);
         -- Get AgentLevel List
         SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, '');
		 SELECT @sDefaultMainCageCodeIn = wCageCodeIn from mCage Where wCageCode ='001' And wCompNo = @sDefaultMainCompNo
         SELECT @sYearMth = sp.wYear + sp.wMonth
         FROM eCompShift cs
              INNER JOIN mSettlePeriod sp ON cs.wDate BETWEEN sp.wStartDate AND sp.wEndDate
         WHERE sp.wCompNo = @sDefaultMainCompNo
			   AND sp.wCageCodeIn = @sDefaultMainCageCodeIn
               AND cs.wCompNo = @sDefaultMainCompNo
			   AND cs.wCageCodeIn = @sDefaultMainCageCodeIn
               AND cs.wComplete = 0;

         ---- Get 股東表
         INSERT INTO #sTmpShareLevelList
         (wAgentCodeIn,
          wLvlAgentCodeIn,
          wAgentCode_Display,
          wAgentCName,
          wSort1,
          wSort2,
          wSort3,
          wLevel,
          wAgentLevel,
          wAllLevelAgentCodeIn
         )
                SELECT v.wAgentCodeIn,
                       v.wLvlAgentCodeIn,
                       m.wAgentCode_Display,
                       m.wCName,
                       m.wSort1,
                       m.wSort2,
                       m.wSort3,
                       v.wLevel,
                       m.wAgentLevel,
                       m.wAllLevelAgentCodeIn
                FROM dbo.fnGetLevelList(NULL, @sYearMth, 'N', 'N') v
                     INNER JOIN mAgent m ON m.wAgentCodeIn = v.wLvlAgentCodeIn
                WHERE v.wLevel = 3;


		-- Get Agent/Gambler Ratio
		--INSERT INTO #sAgentTypeRatioLst (wAgentCodeIn, wAgentCount, wGamblersCount, wAgentCapital, wGamblersCapital, wAgentType)
		--	EXEC [spq].[GetAgentTypeRatioV2] '','','',0


		-- SELECT * FROM #sTmpShareLevelList order by wAgentCode
        ----------------------------------------------------------------------------------------------------
        --Select s.wAgentCode as wShareCode, s.wAgentCName as wShareName, m.wAgentCodeIn, m.wAgentCode, m.wCName, m.wTel, m.wIDNo,s.wlevel 
        --	From mAgent m 
        --	inner join @sTmpShareLevelList s on s.wAgentCodeIn=m.wAgentCodeIn
        --	Where wStatus ='A' and wType='AGENT' And m.wAgentLevel >1 And m.wIsShareGrp!='Y'
        --		And wCreateDate >= @pFCreateDate and wCreateDate <= @pTCreateDate
        --	Order by s.wSort1, s.wSort2, s.wSort3, m.wSort1, m.wSort2, m.wSort3
        ------------------------------------------------------------------------------------------------------------------------------------------
        -- Status ('H' - Terminate and Hidden, 'T'- Terminate, 'A' - Active)
        ;WITH cteAllCreditTran AS (
			SELECT RowID, wAgentCodeIn, wCreditAmt, wCurrCode, wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
			-- UNION ALL
			-- SELECT RowID, wAgentCodeIn, wCreditAmt, wCurrCode, wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
		) 
		,cteCreditTran
            AS (SELECT ct.wAgentCodeIn,
                        wCreditAmt = SUM(ISNULL(wCreditAmt, 0) * ISNULL(mcp.wFxRate, 1))
                FROM cteAllCreditTran ct
                    LEFT JOIN dbo.fnGetCurrList('', 'HKD', '', '', '') AS mcp ON ct.wCurrCode = mcp.wCurr
                WHERE ct.wStatus = 'O'
                GROUP BY ct.wAgentCodeIn
			)
	   ,cteAllIOUPenalty AS 
		(
			 SELECT wAgentCodeIn, wInAmt, wActionType, wDisable_Current, wDisable_Permanent, wStatus, wCurrCode FROM dbo.eIOUPenalty AS eip
			--  UNION ALL
			--  SELECT wAgentCodeIn, wInAmt, wActionType, wDisable_Current, wDisable_Permanent, wStatus, wCurrCode FROM arch.vwIOUPenalty AS vip
		)
        ,ctePenalty
            AS (SELECT p.wAgentCodeIn,
                        wInAmt = SUM(ISNULL(wInAmt, 0) * ISNULL(mcp.wFxRate, 1))
                FROM cteAllIOUPenalty p
                    LEFT JOIN dbo.fnGetCurrList('', 'HKD', '', '', '') AS mcp ON p.wCurrCode = mcp.wCurr
                WHERE p.wActionType = ''
                    AND p.wDisable_Current != 1
                    AND p.wDisable_Permanent != 1
                    AND p.wStatus = 'O'
                GROUP BY p.wAgentCodeIn
			)
		,cteGroupRemark 
			AS (SELECT rh.wAgentCodeIn,
					STUFF((
						SELECT char(13) + '-' + + CAST(rm.wRemark AS NVARCHAR(2000))
						FROM dbo.mAgentRemarkHis rm
						WHERE rm.wExpireDatetime IS NULL AND wCrtDept='CAGE' AND rm.wAgentCodeIn = rh.wAgentCodeIn
						ORDER by rm.wImportance
						FOR XML PATH(''),TYPE 
					).value('.','NVARCHAR(MAX)') ,1,2,'') as wGroupRemark
				FROM dbo.mAgentRemarkHis rh
				INNER JOIN #sTmpShareLevelList s ON s.wAgentCodeIn = rh.wAgentCodeIn
				GROUP BY rh.wAgentCodeIn
			)		 
			SELECT m.wAllLevelAgentCodeIn,
                     s.wLvlAgentCodeIn,
                     s.wlevel,
                     isnull(CONVERT(  NVARCHAR(20), ms.wAgentCode_Display), '') AS wShareCode,
                     s.wAgentCName AS wShareName,
                     m.wAgentCodeIn,
                     isnull(CONVERT(  NVARCHAR(20), s.wAgentCode_Display), '') AS wAgentCode,
                     m.wCName,
                     wLvlAgentCode_Display = ms.wAgentCode_Display,
                     wLvlCName = ms.wCName,
                     m.wTel,
                     m.wIDNo,
                     c.wCName AS companyName,
                     m.wCompNo,
					 c.wCName AS wCageCName,
					 m.wCageCodeIn,
                     (m.wAgentCode+'  '+m.wCName) AS UpLvAgentCName,
                     m.wCName AS wchineseName,
                     m.wEName,
                     m.wNickName,
                     m.wSex,
                     m.wNationality,
                     mc.wCName AS countryName,
                     wLang1 = llu.wTitle,
                     wAccountType = lu.wTitle,
                     wProvince = mcd.wCName + mcd.wCSuffix,
                     (CASE
                          WHEN m.wStatus = 'A' THEN N'有效'
						  WHEN m.wStatus = 'I' THEN N'不活躍'
                          ELSE N'終止'
                      END) AS AgStatus,
                     m.wAddress,
                     m.wTelSMS,
                     m.wTelSMS_IOU,
                     m.wTelSMS_Roll,
                     m.wTelSMS_Exp,
                     m.wRemark,
                     --m.wGroupRemark,
					 '-' + gr.wGroupRemark as wGroupRemark,
                     CONVERT( VARCHAR(10), m.wCreateDate, 101) AS CreateDate,
                     CONVERT( VARCHAR(10), m.wBirthDate, 101) AS BirthDate,
                     CONVERT( VARCHAR(10), m.wShareJoinDate, 101) AS ShareJoinDate,
                     m.wAgentCode_Display,
                     m.wStoreNegative,
                     m.wStoreNegativeAmt,
                     m.wIsDirectCreditAcc,
                     m.wAgentLevel,
                     wCreditAmt = isnull(t.wCreditAmt, 0),
                     wInAmt = isnull(p.wInAmt, 0),
					 wAgentType=mlu.wTitle
              FROM mAgent m
                   INNER JOIN #sTmpShareLevelList s ON s.wAgentCodeIn = m.wAgentCodeIn
				   INNER JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = m.wAgentCodeIn
                   INNER JOIN mAgent ms ON ms.wAgentCodeIn = s.wLvlAgentCodeIn
                   INNER JOIN mCompany c ON c.wCompNo = m.wCompNo
				   INNER JOIn mCage cg ON cg.wCageCodeIn = m.wCageCodeIn
                   LEFT JOIN mCountry AS mc ON mc.wCountryCode = m.wNationality
                   LEFT JOIN mLookup lu ON m.wAccountType = lu.wCode
                                           AND lu.wType = 'AGENT_ACCT_TYPE'
                                           AND lu.wActive = 'Y'
                   LEFT JOIN cteCreditTran t ON t.wAgentCodeIn = m.wAgentCodeIn
                   LEFT JOIN ctePenalty p ON p.wAgentCodeIn = m.wAgentCodeIn
                   LEFT JOIN dbo.mLookUp llu ON llu.wCode = m.wLang1
                                                AND llu.wType = 'ACCT_SPOKEN'
									   AND lu.wActive = 'Y'
                   LEFT JOIN dbo.mCountryDtl mcd ON mcd.wCountryDtlCode = mae.wProvinceCode
				   --LEFT JOIN #sAgentTypeRatioLst tat on tat.wAgentCodeIn=m.wAgentCodeIn
				   LEFT JOIN dbo.mLookUp mlu ON mlu.wType = 'AGENTTYPE' AND mlu.wCode = m.wAgentType
				   LEFT JOIN cteGroupRemark gr ON gr.wAgentCodeIn = m.wAgentCodeIn
              WHERE (m.wStatus IN ('A', 'I') OR @pIncludeAll = 'Y')
					AND m.wStatus != 'H'
					AND m.wType = 'AGENT'
					AND m.wAgentLevel > 1
					AND m.wIsShareGrp != 'Y'
					AND m.wCreateDate >= @pFCreateDate
					AND m.wCreateDate <= @pTCreateDate
					AND (s.wLvlAgentCodeIn = @pAgentCodeIn
							OR @pAgentCodeIn = '')
					--And m.wAgentCodeIn='1000032236'
					AND (@pStoreNegative = ''
							OR m.wStoreNegative = @pStoreNegative)
					AND (@pLineGrp = '' or  m.wLineGrp = @pLineGrp or m.wViewGrp = @pLineGrp) --20170504  R#30577 加上wLineGrp處理
					AND (ms.wStatus='A' OR (@pIncludeInactiveAccount='Y' AND m.wStatus <> 'T'))
              ORDER BY s.wSort1,
                       s.wSort2,
                       s.wSort3,
                       m.wSort1,
                       m.wSort2,
                       m.wSort3,
                       m.wAgentCode;

		 IF OBJECT_ID('tempdb..#sTmpShareLevelList') IS NOT NULL
             DROP TABLE #sTmpShareLevelList;
		 --IF OBJECT_ID('tempdb..#sAgentTypeRatioLst') IS NOT NULL
   --          DROP TABLE #sAgentTypeRatioLst;			 
     END;

GO
