SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPerson]
    (
      @pwAgentCodeIn VARCHAR(14) ,
      @pwCName NVARCHAR(50) ,
      @pwRole VARCHAR(10) ,
      @pwStatus CHAR(1) ,
      @pPageSize INT = 999 ,
      @pPageNum INT = 1 ,
      @pwLangCd VARCHAR(10) = 'en-GB' ,
      @pwIsCompanyAgentCode BIT = 0 ,
      @pwAgentCode VARCHAR(15) = ''
    )
AS
    BEGIN    
 -- SET NOCOUNT ON added to prevent extra result sets from    
 -- interfering with SELECT statements.    
        SET NOCOUNT ON;    

		IF @@TRANCOUNT = 0
			SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
    -- Insert statements for procedure here    
        WITH    tResult
                  AS ( SELECT   ROW_NUMBER() OVER ( ORDER BY mp.RowID ) AS wSeqNo ,
                                mp.RowID ,
                                ( SELECT    COUNT(*)
                                  FROM      dbo.mPersonTravelDoc
                                  WHERE     wPersonRID = mp.RowID
                                ) AS wQuantityOfTravelDoc ,
                                wIDNo = STUFF(( SELECT  ', '
                                                        + CAST(wIDNo AS VARCHAR(MAX))
                                                FROM    dbo.mPersonTravelDoc
                                                WHERE   wPersonRID = mp.RowID
                                              FOR
                                                XML PATH('')
                                              ), 1, 1, '') ,
                                mp.wAgentCodeIn ,
                                cstmr.wAgentCode_Display AS wTitle ,
                                mp.wCName ,
                                mp.wEName ,
                                mp.wNickname ,
                                mp.wRole ,
                                lpps.wTitle AS wRoleName ,
                                mp.wSpeakLangCd ,
                                mp.wWritenLangCd ,
                                mp.wGender ,
                                mp.wBirthdate ,
                                mp.wNationality ,
                                mp.wProvince ,
                                mp.wAddress ,
                                mp.wTelBusiness ,
                                mp.wTelHome ,
                                mp.wTelOther ,
                                mp.wStatus ,
                                lps.wTitle AS wStatusName ,
                                mp.wCrtDt ,
                                mp.wCrtBy ,
                                mp.wUpdDt ,
                                mp.wUpdBy ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName
                       FROM     [CRM].[dbo].mPerson mp --left join dbo.mPersonTravelDoc mpt on mpt.wPersonRID = mp.RowID                                    
                                INNER JOIN dbo.mLookUp lps ON lps.wCode = mp.wStatus
                                                              AND lps.wLangCd = @pwLangCd
                                                              AND lps.wType = 'COMMON_STATUS'
                                INNER JOIN dbo.mLookUp lpps ON lpps.wCode = mp.wRole
                                                              AND lpps.wLangCd = @pwLangCd
                                                              AND lpps.wType = 'PERSON_ROLE'
                                INNER JOIN RollsMary.dbo.mAgent cstmr ON cstmr.wAgentCodeIn = mp.wAgentCodeIn
                                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = mp.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = mp.wCrtBy
                       WHERE    ( @pwAgentCodeIn = ''
                                  OR @pwAgentCodeIn IS NULL
                                  OR @pwAgentCodeIn = mp.wAgentCodeIn
                                )
                                AND ( @pwCName = ''
                                      OR @pwCName IS NULL
                                      OR @pwCName = mp.wCName
                                    )
                                AND ( @pwRole = ''
                                      OR @pwRole IS NULL
                                      OR @pwRole = mp.wRole
                                    )
                                AND ( @pwStatus = ''
                                      OR @pwStatus IS NULL
                                      OR @pwStatus = mp.wStatus
                                    )
                                AND ( @pwAgentCode = ''
                                      OR @pwAgentCode IS NULL
                                      OR @pwAgentCode = cstmr.wAgentCode
                                    )
                     ),
                tCount
                  AS ( SELECT   wRecordCount = COUNT(*)
                       FROM     tResult
                     )
            SELECT  tResult.* ,
                    wRecordCount
            FROM    tResult ,
                    tCount
            ORDER BY wUpdDt DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS    
    FETCH NEXT @pPageSize ROWS ONLY
	OPTION (RECOMPILE);   
END;      
GO
