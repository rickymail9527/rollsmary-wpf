SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMDTeamContact]
    (
      @pUsrRID BIGINT ,
      @pYearMth VARCHAR(6) = ''
	--@pPageSize INT = 999,
	--@pPageNum INT = 1
    )
AS
    BEGIN
	/* test
	exec spq.GetMDTeamContact 1000002412,'201711'
	exec spq.GetMDTeamContact 1000002506,'201612'
	*/

        SET NOCOUNT ON;

    --DECLARE @sRtn TABLE 
    --(
    --  [RowID] BIGINT ,
    --  [wAgentCodeIn] VARCHAR(14) ,
    --  [wDeptRid] BIGINT ,
    --  [wTeamRid] BIGINT ,
    --  [wContactMethod] VARCHAR(10) ,
    --  [wContactCategory] VARCHAR(30) ,
    --  [wContactPersonRid] BIGINT ,
    --  [wContactNumber] NVARCHAR(150) ,
    --  [wContactDateTime] DATETIME2(7) ,
    --  [wContactContent] NVARCHAR(2000) ,
    --  [wCurrCode] VARCHAR(3) ,
    --  [wExpenseAmt] DECIMAL(18, 4) ,
    --  [wRemark] NVARCHAR(2000) ,
    --  [wCName] NVARCHAR(30) ,
    --  [wAgentCode_Display] NVARCHAR(30) ,
    --  [wDeptCName] NVARCHAR(50) ,
    --  [wName] NVARCHAR(40) ,
    --  [wAgentType] VARCHAR(15) ,
    --  [wRecordCount] INT
    --);
    --SELECT * FROM @sRtn;

        --DECLARE @sUseArch VARCHAR(1)
	    --SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArcheAgentContact VARCHAR(1);

		SET @sTable = 'eAgentContact';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheAgentContact OUTPUT;

        DECLARE @sCurDateTime DATETIME2(7) ,
            @sIsCurrent VARCHAR(1) = 'Y' ,
            @sDefaultMainCompNo INT = 95 , --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
            @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001';

	--SET @pYearMth = ISNULL(@pYearMth,'')

	--獲取當前月份	
	--本月的開始時間和結束時間
        IF ISNULL(@pYearMth, '') != ''
            AND ( @pYearMth < FORMAT(dbo.fnUTC8Now(), 'yyyyMM') )
            BEGIN

                SELECT  @sCurDateTime = sp.wEndDateTime
                FROM    dbo.mSettlePeriod sp WITH ( NOLOCK )
                WHERE   sp.wCompNo = @sDefaultMainCompNo
                        AND sp.wCageCodeIn = @sDefaultMainCageCodeIn
                        AND sp.wYear + sp.wMonth = @pYearMth;

                IF @sCurDateTime <= dbo.fnUTC8Now()
                    BEGIN
                        SET @sIsCurrent = 'N';
                    END; 
            END;	

	;
        WITH    cteAgentContact
                  AS ( SELECT   RowID ,
                                wAgentCodeIn
						  --,wCurDateTime
                                ,
                                wDeptRid ,
                                wTeamRid ,
                                wContactMethod ,
                                wContactCategory ,
                                wContactPersonRid ,
                                wContactNumber
						  --,wContactLocation
                                ,
                                wContactDateTime ,
                                wContactContent ,
                                wCurrCode ,
                                wExpenseAmt
						  --,wTeamShare
						  --,wDeptShare
                                ,
                                wRemark ,
                                '' AS wDeptCd ,
                                'AgentContact' AS wSource
						  --,wStatus
						  --,wUpdBy
						  --,wUpdDt
						  --,wCrtBy
						  --,wContactStatus
                       FROM     eAgentContact
                       UNION ALL
                       SELECT   RowID ,
                                wAgentCodeIn
						  --,wCurDateTime
                                ,
                                wDeptRid ,
                                wTeamRid ,
                                wContactMethod ,
                                wContactCategory ,
                                wContactPersonRid ,
                                wContactNumber
						  --,wContactLocation
                                ,
                                wContactDateTime ,
                                wContactContent ,
                                wCurrCode ,
                                wExpenseAmt
						  --,wTeamShare
						  --,wDeptShare
                                ,
                                wRemark ,
                                '' AS wDeptCd ,
                                'AgentContact' AS wSource
						  --,wStatus
						  --,wUpdBy
						  --,wUpdDt
						  --,wCrtBy
						  --,wContactStatus
                       FROM     arch.vwAgentContact WHERE @sUseArcheAgentContact = 'Y'

                       UNION ALL

                       SELECT   ct.RowID ,
                                ctp.wAgentCodeIn ,
                                0 AS wDeptRid ,
						  etm.wTeamRID AS wTeamRid,
                                'MEETING' AS wContactMethod ,
                                ct.wCategoryCd AS wContactCategory ,
                                ctu.wUsrRid AS wContactPersonRid ,
                                '' AS wContactNumber ,
                                ct.wDateFrom AS wContactDateTime ,
                                '' AS wContactContent ,
                                ct.wExpAmountCurrCode AS wCurrCode ,
                                ct.wExpAmount AS wExpenseAmt ,
                                '' AS wRemark ,
                                ct.wDeptCd ,
                                'ContactTran' AS wSource
                       FROM     CRM.dbo.eContactTran ct
                                INNER JOIN CRM.dbo.eContactTranParticipant ctp ON ctp.wContactTranRid = ct.RowID
                                INNER JOIN CRM.dbo.eContactTranUsr ctu ON ctu.wContactTranRid = ct.RowID
                                INNER JOIN dbo.eTeamMembers etm ON etm.wUsrRID = ctu.wUsrRid
                                                              AND etm.wStatus = 'A'
                                                              AND ( ( @sIsCurrent = 'Y'
                                                              AND etm.wYearMth = ''
                                                              )
                                                              OR ( @sIsCurrent = 'N'
                                                              AND etm.wYearMth = ''
                                                              )
                                                              )
                     ),
                tResult
                  AS ( SELECT   ac.RowID ,
                                ac.wAgentCodeIn ,
                                ac.wDeptRid ,
                                ac.wTeamRid ,
                                ac.wContactMethod ,
                                ac.wContactCategory ,
                                ac.wContactPersonRid ,
                                IIF(ac.wSource = 'AgentContact', ac.wContactNumber, agent.wTel) AS wContactNumber ,
                                ac.wContactDateTime ,
                                ac.wContactContent ,
                                ac.wCurrCode ,
                                ac.wExpenseAmt ,
                                ac.wRemark ,
                                usr.wCName ,
                                agent.wAgentCode_Display ,
                                dept.wCName AS wDeptCName ,
                                mt.wName ,
                                agent.wAgentType
                       FROM     cteAgentContact ac
                                LEFT JOIN mUsr usr ON usr.RowID = ac.wContactPersonRid
                                LEFT JOIN mAgent agent ON agent.RowID = ac.wAgentCodeIn
                                LEFT JOIN mDepartment dept ON ( ( ac.wSource = 'AgentContact'
                                                              AND dept.RowID = ac.wDeptRid
                                                              )
                                                              OR ( ac.wSource = 'ContactTran'
                                                              AND dept.wCode = ac.wDeptCd
                                                              AND dept.wUserLineGrp = ''
                                                              )
                                                              )
                                LEFT JOIN mTeam mt ON mt.RowID = ac.wTeamRid
                       WHERE    ac.wContactPersonRid = @pUsrRID
                                AND CONVERT(VARCHAR(6), ac.wContactDateTime, 112) = @pYearMth
                     ),
                tCount
                  AS ( SELECT   wRecordCount = COUNT(*)
                       FROM     tResult
                     )
            SELECT  tResult.* ,
                    wRecordCount
            FROM    tResult ,
                    tCount;
		--ORDER BY wSortSeq
		--OFFSET @pPageSize * (@pPageNum - 1) ROWS
		--FETCH NEXT @pPageSize ROWS ONLY;
    END;
GO
