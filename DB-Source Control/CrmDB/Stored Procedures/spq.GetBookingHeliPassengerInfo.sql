SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBookingHeliPassengerInfo]
    (
      @pwStatus VARCHAR(20) ,
      @pwLangCd VARCHAR(10) ,
      @pPageSize INT = 999 ,
      @pPageNum INT = 1	
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;   

        SET @pwLangCd = LOWER(ISNULL(@pwLangCd, 'zh-tw'));
        SET @pwStatus = ISNULL(@pwStatus, '');
	
    -- Insert statements for procedure here
        WITH    tResult
                  AS ( SELECT DISTINCT
                                pd.wSeqNo AS wPassengerSeqNo ,
                                pd.RowID ,
                                bh.wBookingRid ,
                                bh.wOrderNo ,
                                bh.wRouteRid ,
                                r.wRouteFrom + ' to ' + r.wRouteTo wRoute ,
			--eb.wRefNo As wBookingRefNo,
                                eb.wRefNo + '-' + RIGHT('000'
                                                        + CAST(( pd.wSeqNo ) AS VARCHAR(3)),
                                                        3) AS wBookingRefNo , 
			--p.wAgentCodeIn wAccount,
                                CASE WHEN @pwLangCd = 'en-gb'
                                     THEN accAgent.wEName
                                     ELSE accAgent.wCName
                                END AS wAccount ,
                                p.wCName wClient ,
                                luppr.wTitle wClientIdCode ,
                                pd.wPersonRid AS wPersonId ,
                                [dbo].[fnGetDocDetailsByPassengerDetailRid](pd.RowID,
                                                              'ID_TYPE',
                                                              @pwLangCd) wPersonTravelDocType ,
                                [dbo].[fnGetDocDetailsByPassengerDetailRid](pd.RowID,
                                                              'ID_NO',
                                                              @pwLangCd) wPersonTravelDocNo ,  
			--ptd.RowID wPersonTravelID,									
			--0 as wTicketId,							
			--null as wAdditionalExp,
                                luphts.wTitle wStatus ,
                                pd.wPassengerBookingStatus wStatusCode ,
			--0 as wSeqNo,
                                pd.wCrtDt ,
                                pd.wCrtBy ,
                                pd.wUpdDt ,
                                pd.wUpdBy ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName
                       FROM     [CRM].[dbo].ePassengerDetails pd
                                INNER JOIN dbo.eBooking b ON b.RowID = pd.wBookingRid
                                                             AND pd.wStatus = 'A'
                                INNER JOIN dbo.mPerson p ON p.RowID = pd.wPersonRid
                                INNER JOIN [RollsMary].[dbo].[mAgent] accAgent ON accAgent.wAgentCodeIn = p.wAgentCodeIn
			--inner join dbo.mPersonTravelDoc ptd on ptd.RowID = pd.wPersonTravelDocRid
                                INNER JOIN dbo.eBookingHeli bh ON bh.wBookingRid = pd.wBookingRid
                                                              AND bh.wStatus = 'A'
                                INNER JOIN dbo.eBooking eb ON eb.RowID = bh.wBookingRid
                                INNER JOIN dbo.mRoute r ON r.RowID = bh.wRouteRid
                                INNER JOIN dbo.mLookUp luppr ON luppr.wCode = p.wRole
                                                              AND luppr.wType = 'PERSON_ROLE'
                                                              AND luppr.wLangCd = @pwLangCd
			--inner join dbo.mLookUp lupit on lupit.wCode = ptd.wIDType AND lupit.wType = 'ID_TYPE' AND lupit.wLangCd = @pwLangCd
                                LEFT JOIN dbo.mLookUp luphts ON luphts.wCode = pd.wPassengerBookingStatus
                                                              AND luphts.wType = 'COMMON_STATUS'
                                                              AND luphts.wLangCd = @pwLangCd
                                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = pd.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = pd.wCrtBy
                       WHERE    ( @pwStatus = ''
                                  OR @pwStatus = pd.wPassengerBookingStatus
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
        OPTION  ( RECOMPILE );
    END;
GO
