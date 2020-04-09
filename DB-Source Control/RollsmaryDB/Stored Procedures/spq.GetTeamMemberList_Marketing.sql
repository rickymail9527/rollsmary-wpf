SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTeamMemberList_Marketing]
    (
      /*
		版面: 市場部->新代理跟進編輯
		Remark:
		[spq].[GetTeamMemberList_Marketing] 10000000010000
		[spq].[GetTeamMemberList_Marketing] 0
*/    @pTeamRid BIGINT ,
      @pYearMth VARCHAR(6)
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;

        DECLARE @sCurYearMth VARCHAR(6) ,
            @sCurDateTime DATETIME2(7) ,
            @sIsCurrent VARCHAR(1) = 'Y' ,
            @sDefaultMainCompNo INT = 95 , --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
            @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001';

        SET @pYearMth = ISNULL(@pYearMth, '');

	--獲取當前月份	
	--本月的開始時間和結束時間
        IF ISNULL(@pYearMth, '') = ''
            OR ( @pYearMth >= FORMAT(dbo.fnUTC8Now(), 'yyyyMM') )
            BEGIN
                SET @sCurDateTime = FORMAT(dbo.fnUTC8Now(), 'yyyy-MM-dd 00:00');

                SELECT  @sCurYearMth = CONCAT(sp.wYear, sp.wMonth)
                FROM    dbo.mSettlePeriod sp WITH ( NOLOCK )
                WHERE   sp.wCompNo = @sDefaultMainCompNo
                        AND sp.wCageCodeIn = @sDefaultMainCageCodeIn
                        AND @sCurDateTime BETWEEN sp.wStartDateTime
                                          AND     sp.wEndDateTime;
            END;
        ELSE
            BEGIN
                SET @sCurYearMth = @pYearMth;

                SELECT  @sCurDateTime = sp.wEndDateTime
                FROM    dbo.mSettlePeriod sp WITH ( NOLOCK )
                WHERE   sp.wCompNo = @sDefaultMainCompNo
                        AND sp.wCageCodeIn = @sDefaultMainCageCodeIn
                        AND sp.wYear + sp.wMonth = @sCurYearMth;

                IF @sCurDateTime <= dbo.fnUTC8Now()
                    BEGIN
                        SET @sIsCurrent = 'N';
                    END; 
            END;

		--dbml
        --DECLARE @RtnResult TABLE
        --    (
        --      wUsrRID BIGINT ,
        --      wCName NVARCHAR(30) ,
        --      wName NVARCHAR(40) ,
        --      wUsrId VARCHAR(15) ,
        --      wSMSOption CHAR(1) ,
        --      wSMSTel VARCHAR(200) ,
        --      wPrivateTel VARCHAR(200) ,
        --      wDept VARCHAR(15)
        --    );

        --SELECT  *
        --FROM    @RtnResult;
        --RETURN;

    -- Insert statements for procedure here
 --   DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sCurYearMth, '01'))

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchTeamMembers VARCHAR(1);

		SET @sTable = 'eTeamMembers';
		SET @sDateTime = CONCAT(@sCurYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchTeamMembers OUTPUT;	--varchar(1)

		;WITH    cteAllTeamMembers
                  AS ( SELECT   RowID ,
                                wTeamRID ,
                                wUsrRID ,
                                wStatus ,
                                wYearMth ,
                                wRole
                       FROM     dbo.eTeamMembers AS etm WITH ( NOLOCK )
                       UNION ALL
                       SELECT   RowID ,
                                wTeamRID ,
                                wUsrRID ,
                                wStatus ,
                                wYearMth ,
                                wRole
                       FROM     arch.vwTeamMembers AS vtm WITH ( NOLOCK ) WHERE @sUseArchTeamMembers = 'Y'
                     )
            SELECT  t.RowID ,
                    t.wUsrRID ,
                    u.wName ,
                    u.wCName ,
                    u.wUsrId ,
                    u.wDept ,
                    t.wRole ,
                    t.wTeamRID
            FROM    cteAllTeamMembers t
                    RIGHT JOIN dbo.mUsr u ON t.wUsrRID = u.RowID
            WHERE   ( t.wTeamRID = @pTeamRid
                      OR @pTeamRid = 0
                    )
                    AND t.wStatus = 'A'
                    AND u.wStatus = 'ACTIVE'
                    AND ( ( @pYearMth = ''
                            AND t.wYearMth = ''
                          )
                          OR ( @pYearMth <> ''
                               AND ( @sIsCurrent = 'Y'
                                     AND t.wYearMth = ''
                                   )
                               OR ( @sIsCurrent = 'N'
                                    AND t.wYearMth = @sCurYearMth
                                  )
                             )
                        );
    END;


GO
