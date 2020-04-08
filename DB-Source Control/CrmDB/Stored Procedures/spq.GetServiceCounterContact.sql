SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetServiceCounterContact]
    (
      @pwSeriverCounterRid BIGINT ,
      @pwLangCd VARCHAR(10) = 'en-gb' 
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
	 
        SELECT  msccv.RowID ,
                msccv.wSeriverCounterRid ,
                msccv.wDepartmentCode ,
                ldept.wTitle AS DepartmentTitle ,
                msccv.wContactType ,
                lcontact.wTitle AS ContactTitle ,
                msccv.wTel ,
                msccv.wEmail ,
                msccv.wIsUsingApp ,
                msccv.wSeqNo ,
                msccv.wCrtDt ,
                msccv.wCrtBy ,
                msccv.wUpdDt ,
                msccv.wUpdBy ,
                CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName
                     ELSE usr.wCName
                END AS wUpdByCName ,
                CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName
                     ELSE crusr.wCName
                END AS wCreatedByCName
        FROM    [CRM].[dbo].mServiceCounterContact msccv
                LEFT JOIN [RollsMary].[dbo].mUsr usr ON usr.RowID = msccv.wUpdBy
                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = msccv.wCrtBy
                LEFT JOIN mLookUp ldept ON ldept.wType = 'DEPARTMENT'
                                           AND msccv.wDepartmentCode = ldept.wCode
                                           AND ldept.wLangCd = @pwLangCd
                LEFT JOIN mLookUp lcontact ON lcontact.wType = 'CONTACT_TYPE'
                                              AND msccv.wContactType = lcontact.wCode
                                              AND lcontact.wLangCd = @pwLangCd
        WHERE   ( @pwSeriverCounterRid = ''
                  OR @pwSeriverCounterRid IS NULL
                  OR @pwSeriverCounterRid = msccv.wSeriverCounterRid
                );

    END;



GO
