
CREATE PROCEDURE [spq].[GetPersonAuth_Master]
    (
      @pAgentCodeIn VARCHAR(14) ,
      @pCName NVARCHAR(50) ,
      @pEName NVARCHAR(500) ,
      @pEnglishPinyin NVARCHAR(100) ,
      @pIDNo VARCHAR(30) ,
      @pRole NCHAR(10) ,
      @pStatus CHAR(1) ,
      @pSort AS VARCHAR(200) ,
      @pLangCd VARCHAR(30) ,
      @pPageNum INT ,
      @pPageSize INT
    )
AS
    BEGIN    
	-- SET NOCOUNT ON added to prevent extra result sets from    
	-- interfering with SELECT statements.    
        SET NOCOUNT ON;	
        IF @@TRANCOUNT = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

        SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
        SET @pCName = ISNULL(@pCName, '');
        SET @pEName = ISNULL(@pEName, '');
        SET @pEnglishPinyin = ISNULL(@pEnglishPinyin, '');
        SET @pIDNo = ISNULL(@pIDNo, '');
        SET @pRole = ISNULL(@pRole, '');
        SET @pStatus = ISNULL(@pStatus, ' ');
        SET @pSort = CASE WHEN ISNULL(@pSort, '') = '' THEN '||'
                          ELSE @pSort
                     END;
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'en-gb'));
        SET @pPageSize = ISNULL(@pPageSize, 9999);
        SET @pPageNum = ISNULL(@pPageNum, 1);	

	-- Insert statements for procedure here
        WITH      tTmp
                  AS ( SELECT   mp.RowID ,
                                COUNT(ptd.wPersonRID) AS wQuantityOfTravelDoc ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN 'N'
                                       ELSE 'Y'
                                  END ) AS wIsAuth ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wAgentCodeIn
                                       ELSE auth.wUpLvlAgentCodeIn
                                  END ) AS wAgentCodeIn ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wAgentCodeIn
                                       ELSE auth.wAgentCodeIn
                                  END ) AS wAgentCodeIn_I ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wCName
                                       ELSE auth.wCName
                                  END ) AS wCName ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wEName
                                       ELSE auth.wEName
                                  END ) AS wEName ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wNickname
                                       ELSE auth.wNickName
                                  END ) AS wNickname ,
                                mp.wRole ,
                                mp.wSpeakLangCd ,
                                mp.wWritenLangCd ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wGender
                                       ELSE auth.wSex
                                  END ) AS wGender ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wBirthdate
                                       ELSE auth.wBirthDate
                                  END ) AS wBirthdate ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wNationality
                                       ELSE auth.wNationality
                                  END ) AS wNationality ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wProvince
                                       ELSE auth.wProvince
                                  END ) AS wProvince ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wAddress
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
                                  END ) AS wUpdBy ,
                                STUFF(( SELECT  ', ' + mptd.wEnglishPinyin
                                        FROM    mPersonTravelDoc mptd
                                        WHERE   mptd.wPersonRID = ptd.wPersonRID
                                      FOR
                                        XML PATH('')
                                      ), 1, 1, '') AS wEnglishPinyinInDoc ,
                                STUFF(( SELECT  ',' + mptd.wIDType
                                        FROM    mPersonTravelDoc mptd
                                        WHERE   mptd.wPersonRID = ptd.wPersonRID
                                      FOR
                                        XML PATH('')
                                      ), 1, 1, '') AS wIDTypeInDoc ,
                                STUFF(( SELECT  ', ' + mptd.wIDNo
                                        FROM    mPersonTravelDoc mptd
                                        WHERE   mptd.wPersonRID = ptd.wPersonRID
                                      FOR
                                        XML PATH('')
                                      ), 1, 1, '') AS wIDNoInDoc ,
                                STUFF(( SELECT  ',' + mptd.wIssueAt
                                        FROM    mPersonTravelDoc mptd
                                        WHERE   mptd.wPersonRID = ptd.wPersonRID
                                      FOR
                                        XML PATH('')
                                      ), 1, 1, '') AS wIssueAtInDoc ,
                                STUFF(( SELECT  ', ' + FORMAT(mptd.wExpiryDate, 'yyyy-MM-dd')
                                        FROM    mPersonTravelDoc mptd
                                        WHERE   mptd.wPersonRID = ptd.wPersonRID
                                      FOR
                                        XML PATH('')
                                      ), 1, 1, '') AS wExpiryDateInDoc ,
                                STUFF(( SELECT  ', ' + CASE WHEN (SELECT COUNT(1) FROM [CRM_Doc].[dbo].[eDocument] doc WHERE doc.wRefRID = mptd.ROWID) > 0 THEN 'Y'
                                                            ELSE 'N'
                                                       END
                                        FROM    mPersonTravelDoc mptd
                                        WHERE   mptd.wPersonRID = ptd.wPersonRID
                                      FOR
                                        XML PATH('')
                                      ), 1, 1, '') AS wRefRIDInDoc
                       FROM     [dbo].mPerson mp --left join dbo.mPersonTravelDoc mpt on mpt.wPersonRID = mp.RowID
                                LEFT JOIN [RollsMary].[dbo].[mAgent] auth ON auth.RowID = mp.wRefRID
                                                                             AND auth.wType = 'AUTH'
                                                                             AND auth.wAuthIdentity IN ( 'AUTH'/*授權人*/, 'BOSS'/*幕後老闆*/, 'OWNER'/*戶主*/, 'DIRECTOR'/*總監*/, 'STAFF'/*伙記*/, 'PARTNER' /*拍檔*/ )
                                LEFT JOIN mPersonTravelDoc ptd ON ptd.wPersonRID = mp.RowID
                       WHERE    ( @pAgentCodeIn = ''
                                  OR ( mp.wRefRID IS NULL
                                       AND @pAgentCodeIn = mp.wAgentCodeIn
                                     )
                                  OR ( mp.wRefRID IS NOT NULL
                                       AND @pAgentCodeIn = auth.wAgentCodeIn
                                     )
                                )
                                AND ( @pCName = ''
                                      OR ( mp.wRefRID IS NULL
                                           AND @pCName = mp.wCName
                                         )
                                      OR ( mp.wRefRID IS NOT NULL
                                           AND @pCName = auth.wCName
                                         )
                                    )
                                AND ( @pEName = ''
                                      OR ( mp.wRefRID IS NULL
                                           AND @pEName = mp.wEName
                                         )
                                      OR ( mp.wRefRID IS NOT NULL
                                           AND @pEName = auth.wEName
                                         )
                                    )
                                AND ( @pEnglishPinyin = ''
                                      OR @pEnglishPinyin = ptd.wEnglishPinyin
                                    )
                                AND ( @pIDNo = ''
                                      OR @pIDNo = ptd.wIDNo
                                    )
                                AND ( @pRole = ''
                                      OR @pRole = mp.wRole
                                    )
                                AND ( @pStatus = ''
                                      OR @pStatus = mp.wStatus
                                    )
                       GROUP BY mp.RowID ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN 'N'
                                       ELSE 'Y'
                                  END ) ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wAgentCodeIn
                                       ELSE auth.wUpLvlAgentCodeIn
                                  END ) ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wAgentCodeIn
                                       ELSE auth.wAgentCodeIn
                                  END ) ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wCName
                                       ELSE auth.wCName
                                  END ) ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wEName
                                       ELSE auth.wEName
                                  END ) ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wNickname
                                       ELSE auth.wNickName
                                  END ) ,
                                mp.wRole ,
                                mp.wSpeakLangCd ,
                                mp.wWritenLangCd ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wGender
                                       ELSE auth.wSex
                                  END ) ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wBirthdate
                                       ELSE auth.wBirthDate
                                  END ) ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wNationality
                                       ELSE auth.wNationality
                                  END ) ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wProvince
                                       ELSE auth.wProvince
                                  END ) ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wAddress
                                       ELSE auth.wAddress
                                  END ) ,
                                mp.wTelBusiness ,
                                mp.wTelHome ,
                                mp.wTelOther ,
                                mp.wRefRID ,
                                mp.wStatus ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wCrtDt
                                       ELSE auth.wCreateDate
                                  END ) ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wCrtBy
                                       ELSE auth.wCrtby
                                  END ) ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wUpdDt
                                       ELSE auth.wUpdDt
                                  END ) ,
                                ( CASE WHEN mp.wRefRID IS NULL THEN mp.wUpdBy
                                       ELSE auth.wUpdBy
                                  END ) ,
                                ptd.wPersonRID
                       UNION
                       SELECT   -1 AS RowID ,
                                0 AS wQuantityOfTravelDoc ,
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
                                auth1.wUpdBy AS wUpdBy ,
                                '' AS wEnglishPinyinInDoc ,
                                auth1.wIDType AS wIDTypeInDoc ,
                                auth1.wIDNo AS wIDNoInDoc ,
                                '' AS wIssueAtInDoc ,
                                '' AS wExpiryDateInDoc ,
                                '' AS wRefRIDInDoc
                       FROM     [RollsMary].[dbo].[mAgent] auth1
                                LEFT JOIN [dbo].mPerson mp1 ON auth1.RowID = mp1.wRefRID
                       WHERE    auth1.wType = 'AUTH'
                                AND auth1.wAuthIdentity IN ( 'AUTH'/*授權人*/, 'BOSS'/*幕後老闆*/, 'OWNER'/*戶主*/, 'DIRECTOR'/*總監*/, 'STAFF'/*伙記*/, 'PARTNER' /*拍檔*/ )
                                AND mp1.RowID IS NULL
                                AND mp1.wStatus = 'A'
                                AND ( @pAgentCodeIn = ''
                                      OR @pAgentCodeIn = auth1.wAgentCodeIn
                                    )
                                AND ( @pCName = ''
                                      OR @pCName = auth1.wCName
                                    )
                                AND ( @pEName = ''
                                      OR @pEName = auth1.wEName
                                    )
                                AND ( @pIDNo = ''
                                      OR @pIDNo = auth1.wIDNo
                                    )
                                AND ( @pRole = ''
                                      OR @pRole = 'CLNT'
                                    )
                     ),
                tResult
                  AS ( SELECT   ROW_NUMBER() OVER ( ORDER BY mp.RowID, mp.wAgentCodeIn ) AS wSeqNo ,
                                mp.RowID ,
                                mp.wIsAuth ,
                                mp.wAgentCodeIn ,
                                cstmr.wAgentCode_Display AS wAgentCode_DisplayInPerson ,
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
                                END AS wCreatedByCName ,
                                mp.wEnglishPinyinInDoc ,
                                mp.wIDTypeInDoc ,
                                mp.wIDNoInDoc ,
                                mp.wIssueAtInDoc ,
                                mp.wExpiryDateInDoc ,
                                mp.wRefRIDInDoc
                       FROM     tTmp mp --left join dbo.mPersonTravelDoc mpt on mpt.wPersonRID = mp.RowID
                                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = mp.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = mp.wCrtBy
                                INNER JOIN [RollsMary].[dbo].[mAgent] cstmr ON ( cstmr.wAgentCodeIn = mp.wAgentCodeIn_I )
                     ),
                tCount
                  AS ( SELECT   wRecordCount = COUNT(1)
                       FROM     tResult
                     )
            SELECT  tResult.* ,
                    wRecordCount
            FROM    tResult ,
                    tCount
            ORDER BY CASE WHEN CHARINDEX('||', @pSort) = 1 THEN tResult.wUpdDt
                     END DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
		FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE ); 
    END;