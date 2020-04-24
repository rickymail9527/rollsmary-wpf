SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPersonAuth]
    (
      @pAgentCodeIn VARCHAR(14) ,
      @pAgentCode VARCHAR(15) = '' ,
      @pCName NVARCHAR(50) ,
      @pRole NCHAR(10) ,
      @pStatus CHAR(1) ,
      @pLangCd VARCHAR(30) = 'en-GB' ,
      @pPageNum INT = 1 ,
      @pPageSize INT = 999
    )
AS
    BEGIN    
	-- SET NOCOUNT ON added to prevent extra result sets from    
	-- interfering with SELECT statements.    
        SET NOCOUNT ON;	
		IF @@TRANCOUNT = 0
			SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

	-- Insert statements for procedure here
        WITH    tTmp
                  AS ( SELECT   mp.RowID ,
                                ( SELECT    COUNT(1)
                                  FROM      dbo.mPersonTravelDoc
                                  WHERE     wPersonRID = mp.RowID
                                ) AS wQuantityOfTravelDoc ,
                                STUFF(( SELECT  ', '
                                                + CAST(wIDNo AS VARCHAR(MAX))
                                        FROM    dbo.mPersonTravelDoc
                                        WHERE   wPersonRID = mp.RowID
                                      FOR
                                        XML PATH('')
                                      ), 1, 1, '') AS wIDNo ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN 'N'
                                       ELSE 'Y'
                                  END ) AS wIsAuth ,
                                ( CASE WHEN mp.wRefRID IS NULL
                                       THEN mp.wAgentCodeIn
                                       ELSE auth.wUpLvlAgentCodeIn
                                  END ) AS wAgentCodeIn ,
                                ( CASE WHEN mp.wRefRID IS NULL
                                       THEN mp.wAgentCodeIn
                                       ELSE auth.wAgentCodeIn
                                  END ) AS wAgentCodeIn_I ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wCName
                                       ELSE auth.wCName
                                  END ) AS wCName ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wEName
                                       ELSE auth.wEName
                                  END ) AS wEName ,
                                ( CASE WHEN mp.wRefRID IS NULL
                                       THEN mp.wNickname
                                       ELSE auth.wNickName
                                  END ) AS wNickname ,
                                mp.wRole ,
                                mp.wSpeakLangCd ,
                                mp.wWritenLangCd ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wGender
                                       ELSE auth.wSex
                                  END ) AS wGender ,
                                ( CASE WHEN mp.wRefRID IS NULL
                                       THEN mp.wBirthdate
                                       ELSE auth.wBirthDate
                                  END ) AS wBirthdate ,
                                ( CASE WHEN mp.wRefRID IS NULL
                                       THEN mp.wNationality
                                       ELSE auth.wNationality
                                  END ) AS wNationality ,
                                ( CASE WHEN mp.wRefRID IS NULL
                                       THEN mp.wProvince
                                       ELSE auth.wProvince
                                  END ) AS wProvince ,
                                ( CASE WHEN mp.wRefRID IS NULL
                                       THEN mp.wAddress
                                       ELSE auth.wAddress
                                  END ) AS wAddress ,
                                mp.wTelBusiness ,
                                mp.wTelHome ,
                                mp.wTelOther ,
                                mp.wRefRID ,
                                mp.wStatus ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wCrtDt
                                       ELSE auth.wCreateDate
                                  END ) AS wCrtDt ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wCrtBy
                                       ELSE auth.wCrtby
                                  END ) AS wCrtBy ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wUpdDt
                                       ELSE auth.wUpdDt
                                  END ) AS wUpdDt ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wUpdBy
                                       ELSE auth.wUpdBy
                                  END ) AS wUpdBy
                       FROM     [dbo].mPerson mp --left join dbo.mPersonTravelDoc mpt on mpt.wPersonRID = mp.RowID
                                LEFT JOIN [RollsMary].[dbo].[mAgent] auth ON auth.RowID = mp.wRefRID
                                                              AND auth.wType = 'AUTH'
                                                              AND auth.wAuthIdentity IN (
                                                              'AUTH'/*授權人*/,
                                                              'BOSS'/*幕後老闆*/,
                                                              'OWNER'/*戶主*/,
                                                              'DIRECTOR'/*總監*/,
                                                              'STAFF'/*伙記*/,
                                                              'PARTNER' /*拍檔*/
															  
				)
                                                              AND mp.wStatus = 'A'
                       UNION ALL
                       SELECT   -1 AS RowID ,
                                0 AS wQuantityOfTravelDoc ,
                                auth1.wIDNo AS wIDNo ,
                                'Y' AS wIsAuth ,
                                auth1.wUpLvlAgentCodeIn AS wAgentCodeIn ,
                                auth1.wAgentCodeIn AS wAgentCodeIn_I ,
                                auth1.wCName AS wCName ,
                                auth1.wEName AS wEName ,
                                auth1.wNickName AS wNickname ,
                                'CLNT' AS wRole ,
                                '' AS wSpeakLangCd ,
                                '' AS wWritenLangCd ,
                                auth1.wSex AS wGender ,
                                auth1.wBirthDate AS wBirthdate ,
                                auth1.wNationality AS wNationality ,
                                auth1.wProvince AS wProvince ,
                                auth1.wAddress AS wAddress ,
                                '' AS wTelBusiness ,
                                '' AS wTelHome ,
                                '' AS wTelOther ,
                                auth1.RowID AS wRefRID ,
                                auth1.wStatus ,
                                auth1.wCreateDate AS wCrtDt ,
                                auth1.wCrtby AS wCrtBy ,
                                auth1.wUpdDt AS wUpdDt ,
                                auth1.wUpdBy AS wUpdBy
                       FROM     [RollsMary].[dbo].[mAgent] auth1
                                LEFT JOIN [dbo].mPerson mp1 ON auth1.RowID = mp1.wRefRID
                       WHERE    auth1.wType = 'AUTH'
                                AND auth1.wAuthIdentity IN ( 'AUTH'/*授權人*/,
                                                             'BOSS'/*幕後老闆*/,
                                                             'OWNER'/*戶主*/,
                                                             'DIRECTOR'/*總監*/,
                                                             'STAFF'/*伙記*/,
                                                             'PARTNER' /*拍檔*/
			)
                                AND mp1.RowID IS NULL
								AND mp1.wStatus = 'A'
                     ),
                tResult
                  AS ( SELECT   ROW_NUMBER() OVER ( ORDER BY mp.RowID, mp.wAgentCodeIn ) AS wSeqNo ,
                                mp.RowID ,
                                mp.wIDNo ,
                                mp.wIsAuth ,
                                mp.wAgentCodeIn ,
                                cstmr.wAgentCode_Display AS wTitle ,
                                mp.wCName ,
                                mp.wEName ,
                                mp.wNickname ,
                                mp.wRole ,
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
                                mp.wRefRID ,
                                mp.wStatus ,
                                mp.wCrtDt ,
                                mp.wCrtBy ,
                                mp.wUpdDt ,
                                mp.wUpdBy ,
                                CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName
                       FROM     tTmp mp --left join dbo.mPersonTravelDoc mpt on mpt.wPersonRID = mp.RowID
                                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = mp.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = mp.wCrtBy
                                INNER JOIN [RollsMary].[dbo].[mAgent] cstmr ON ( cstmr.wAgentCodeIn = mp.wAgentCodeIn_I )
                       WHERE    ( ISNULL(@pAgentCodeIn, '') = ''
                                  OR @pAgentCodeIn = mp.wAgentCodeIn
                                )
                                AND ( ISNULL(@pCName, '') = ''
                                      OR @pCName = mp.wCName
                                    )
                                AND ( ISNULL(@pRole, '') = ''
                                      OR @pRole = mp.wRole
                                    )
                                AND ( ISNULL(@pStatus, '') = ''
                                      OR @pStatus = mp.wStatus
                                    )
                                AND ( ISNULL(@pAgentCode, '') = ''
                                      OR @pAgentCode = cstmr.wAgentCode
                                    )
                     ),
                tCount
                  AS ( SELECT   wRecordCount = COUNT(1)
                       FROM     tResult
                     )
            SELECT  tResult.* ,
                    wRecordCount
            FROM    tResult ,
                    tCount
            ORDER BY wUpdDt DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
		FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE ); 
    END;
GO
