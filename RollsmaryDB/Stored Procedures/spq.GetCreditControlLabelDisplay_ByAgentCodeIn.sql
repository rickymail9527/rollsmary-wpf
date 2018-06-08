SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlLabelDisplay_ByAgentCodeIn]
    (
      @pAgentCodeIn VARCHAR(14)
	/* No Use */
	--EXEC  [spq].[GetCreditControlLabelDisplay_ByAgentCodeIn] '1000010180'
	--EXEC  [spq].[GetCreditControlLabelDisplay_ByAgentCodeIn] '1000049270'
	--EXEC  [spq].[GetCreditControlLabelDisplay_ByAgentCodeIn] '7000019862'

    )
AS
    BEGIN
        SET NOCOUNT ON;
	
	--DECLARE  @Rtn TABLE 
	--(
	--	wLabel VARCHAR(1000)
	--)
	--SELECT * FROM @Rtn RETURN 
        CREATE TABLE #Rtn ( wLabel VARCHAR(1000) );

        DECLARE @sRowID BIGINT ,
            @sResponse NVARCHAR(1000) ,
            @sCurDateTime DATETIME2 ,
            @sIsCreditExpire VARCHAR(1) = 'N';

		;WITH cteAllCreditControlContact AS (
			SELECT RowID, wAgentCodeIn, wCurDateTime, wAppointmentStatus, wAppointmentDate, wSolution FROM dbo.eCreditControlContact AS eccc WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCurDateTime, wAppointmentStatus, wAppointmentDate, wSolution FROM arch.vwCreditControlContact AS vccc WITH (nolock)
		)
		SELECT * INTO #sAllCreditControlContact
		FROM cteAllCreditControlContact WITH (nolock)
		WHERE wAgentCodeIn = @pAgentCodeIn

		;WITH cteAllCreditControlContactDtl AS (
			SELECT wContactRID, wSeqNo, wLabel, wRefNo FROM dbo.eCreditControlContactDtl AS ecccd WITH (nolock)
			UNION ALL
			SELECT wContactRID, wSeqNo, wLabel, wRefNo FROM arch.vwCreditControlContactDtl AS vcccd WITH (nolock)
		)
        SELECT TOP 1
                @sRowID = ec.RowID
        FROM    #sAllCreditControlContact ec
                INNER JOIN cteAllCreditControlContactDtl ecd ON ec.RowID = ecd.wContactRID
        WHERE   wAgentCodeIn = @pAgentCodeIn
        ORDER BY ec.wCurDateTime DESC; 

		;WITH cteAllCreditControlContactDtl AS (
			SELECT wContactRID, wSeqNo, wLabel, wRefNo FROM dbo.eCreditControlContactDtl AS ecccd WITH (nolock)
			UNION ALL
			SELECT wContactRID, wSeqNo, wLabel, wRefNo FROM arch.vwCreditControlContactDtl AS vcccd WITH (nolock)
		)
        INSERT  INTO #Rtn
                SELECT  ecd.wLabel
                FROM    cteAllCreditControlContactDtl ecd
                WHERE   ecd.wContactRID = @sRowID
						AND ecd.wLabel NOT IN ('DISCONNECT', 'BLACKLIST', 'REALLOCATE', 'HOLDCOMM');


        SELECT TOP 1
                @sResponse = wSolution
        FROM    #sAllCreditControlContact
        WHERE   wAgentCodeIn = @pAgentCodeIn
        ORDER BY wCurDateTime DESC; 

        IF @sResponse = ''
            BEGIN 
                INSERT  INTO #Rtn
                        SELECT  'NoResponse';
            END; 
        SET @sResponse = '';
        SELECT TOP 1
                @sResponse = CASE WHEN ( wAppointmentStatus = 'INPROGRESS'
                                         AND wAppointmentDate IS NULL
                                       )
                                       OR ( wAppointmentStatus = 'NONE'
                                            OR wAppointmentStatus = 'SUGGEST'
                                            OR wAppointmentStatus = 'SUCCESS'
                                          ) THEN 'Y'
                                  ELSE ''
                             END
        FROM    #sAllCreditControlContact
        WHERE   wAgentCodeIn = @pAgentCodeIn
        ORDER BY wCurDateTime DESC; 

        IF @sResponse = ''
            BEGIN 
                INSERT  INTO #Rtn
                        SELECT  'NoAppointment';
            END; 

        IF ( SELECT COUNT(*)
             FROM   dbo.mAgentExt
             WHERE  wAgentCodeIn = @pAgentCodeIn
                    AND wStopM = 'Y'
           ) != 0
            BEGIN
                INSERT  INTO #Rtn
                        SELECT  'StopM';
            END; 

        IF ( SELECT COUNT(*)
             FROM   dbo.mAgentExt
             WHERE  wAgentCodeIn = @pAgentCodeIn
                    AND wSmallAmount = 'Y'
           ) != 0
            BEGIN
                INSERT  INTO #Rtn
                        SELECT  'SmallAmount';
            END; 


        --IF ( SELECT COUNT(*)
        --     FROM   dbo.eCreditControlBookmark
        --     WHERE  wAgentCodeIn = @pAgentCodeIn
        --            AND wBookmarkTeam = 'B'
        --            AND wActive = 'A'
        --   ) != 0
        --    BEGIN
        --        INSERT  INTO #Rtn
        --                SELECT  'Attention';
        --    END
			;
            WITH    cteIOU
                      AS ( SELECT   wCurDateTime
                           FROM     dbo.eIOUTran miou
                           WHERE    RIGHT(wTranType, 1) = 'R'
                                    AND wAgentCodeIn = @pAgentCodeIn
                                    AND ISNULL(wIsVoid, 'N') != 'Y'
                                    AND wAmount > 0
                           UNION ALL
                           SELECT   wCurDateTime
                           FROM     dbo.eIOUTran miou
                           WHERE    RIGHT(wTranType, 1) = 'R'
                                    AND wAgentCodeIn = @pAgentCodeIn
                                    AND ISNULL(wIsVoid, 'N') != 'Y'
                                    AND wAmount > 0
                         )
            SELECT TOP 1
                    @sCurDateTime = wCurDateTime
            FROM    cteIOU
            ORDER BY wCurDateTime DESC; 

        IF ( DATEDIFF(DAY, @sCurDateTime, dbo.fnUTC8Now()) ) >= 60
            BEGIN
                INSERT  INTO #Rtn
                        SELECT  '60Return';
            END; 
        IF ( SELECT COUNT(*)
             FROM   dbo.mAgent a
             WHERE  ISNULL(a.wIsShareGrp, 'N') != 'Y'
                    AND a.wAgentLevel > 2
                    AND wType = 'AGENT'
                    AND a.wStatus = 'A'
                    AND ISNULL(wIsDirectCreditAcc, 'N') = 'Y'
           ) > 0
            BEGIN
                INSERT  INTO #Rtn
                        SELECT  'DirectCreditAcc';
            END;

        DECLARE @sExpiryDay INT;
        SELECT  @sExpiryDay = CAST(wValue AS INT)
        FROM    dbo.mSysTable
        WHERE   wItemCode = 'DIRECTCREDITEXPIRYDAY'
                AND wType = 'SYS';

		;WITH cteAllCreditTran AS (
			SELECT RowID, wAgentCodeIn, wCreditExpiryDate, wCurDateTime, wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
			-- UNION ALL
			-- SELECT RowID, wAgentCodeIn, wCreditExpiryDate, wCurDateTime, wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
		)
        SELECT TOP 1
                @sIsCreditExpire = CASE WHEN DATEDIFF(DAY,
                                                      ISNULL(ec.wCreditExpiryDate,
                                                             DATEADD(DAY,
                                                              @sExpiryDay,
                                                              ec.wCurDateTime)),
                                                      CONVERT(DATE, dbo.fnUTC8Now())) > 0
                                        THEN 'Y'
                                        ELSE 'N'
                                   END
        FROM    cteAllCreditTran ec
                INNER  JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ec.wAgentCodeIn
                                             AND ISNULL(ma.wIsDirectCreditAcc,
                                                        'N') = 'Y'
        WHERE   ec.wAgentCodeIn = @pAgentCodeIn
                AND ec.wStatus = 'O'
        ORDER BY wCurDateTime DESC;

        IF @sIsCreditExpire = 'Y'
            BEGIN 
                INSERT  INTO #Rtn
                        SELECT  'IsCreditExpire';
            END; 

		IF ((SELECT COUNT(1)
			FROM dbo.eIOUTran
			WHERE wAgentCodeIn = @pAgentCodeIn
				AND RIGHT(wTranType, 1) = 'O'
				AND wStatus = 'O'
				AND wRollSource = 'HOLD_COMM') > 0 OR

			(SELECT COUNT(1)
			FROM dbo.eSpecialIOUTran
			WHERE wAgentCodeIn = @pAgentCodeIn
				AND RIGHT(wTranType, 1) = 'O'
				AND wStatus = 'O'
				AND wRollSource = 'HOLD_COMM') > 0 )
		BEGIN
			INSERT  INTO #Rtn
                        SELECT  'MarkerHoldComm';
		END
		

        SELECT  *
        FROM    #Rtn;

--SELECT * FROM dbo.eDocument WHERE wRefTable LIKE '%CreditConto%'
		IF OBJECT_ID('tempdb..#sAllCreditControlContact') IS NOT NULL
			DROP TABLE #sAllCreditControlContact;
    END;





GO
