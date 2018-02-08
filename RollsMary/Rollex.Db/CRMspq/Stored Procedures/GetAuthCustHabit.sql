



CREATE PROCEDURE [CRMspq].[GetAuthCustHabit]
    (
      @pLineGrp VARCHAR(1) ,
      @pAgentCodeIn VARCHAR(14) ,
      @pParentRID BIGINT ,
      @pAuthCustRID BIGINT
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
		/*
			Date: 2016-07-19
			版面: 客人/授權人喜好記錄管理
		*/

    -- Insert statements for procedure here
        
        SELECT  mch.RowID ,
                mch.wRole ,
                mch.wAuthCustRID ,
                CASE WHEN mch.wRole = 'A'
                     THEN ( SELECT  ma.wCName
                            FROM    dbo.mAgent ma
                            WHERE   ma.wType = 'AUTH'
                                    AND ma.wStatus = 'A'
                                    AND ma.RowID = mch.wAuthCustRID
                          )
                     WHEN mch.wRole = 'C'
                     THEN ( SELECT  mc.wCustCName
                            FROM    dbo.mCustomer mc
                            WHERE   mc.wStatus = 'A'
                                    AND mc.RowID = mch.wAuthCustRID
                          )
                END AS wAuthCustCName ,	-- wCName for the Customer/Authorizer
                CASE WHEN mch.wRole = 'A'
                     THEN ( SELECT  wUpLvlAgentCodeIn
                            FROM    dbo.mAgent ma2
                            WHERE   ma2.wType = 'AUTH'
                                    AND ma2.wStatus = 'A'
                                    AND ma2.RowID = mch.wAuthCustRID
                          )
                     WHEN mch.wRole = 'C'
                     THEN ( SELECT  mc2.wAgentCodeIn
                            FROM    dbo.mCustomer mc2
                            WHERE   mc2.wStatus = 'A'
                                    AND mc2.RowID = mch.wAuthCustRID
                          )
                END AS wAgentCodeIn ,			-- wAgentCodeIn for the Customer/Authorizer
                ( SELECT    wCName
                  FROM      dbo.mCRMParentChild
                  WHERE     RowID = mch.wHabitParentRID
                ) AS wParentCName ,												-- wCName for the Parent Habit
                mch.wHabitParentRID AS wParentRID ,											--RowID FOR the Parent Habit
                ISNULL(mcpc.wCName ,'') AS wChildCName,								--wCName for the Child Habit	
                ISNULL(mcpc.RowID ,0) AS wChildRID,									--RowID for the Child Habit
                mcpc.wOption AS wOption ,
                mch.wRemark ,												--wRemark
                mch.wFeel ,													--wFeel: 'L'ike/ 'D'islike/ 'S'ensitive
                mu.wCName AS wCreateByCName ,
                mu.RowID AS wCreateBy ,
                mu2.wCName AS wUpdByCName ,
                mu2.RowID AS wUpdBy ,
                mch.wUpdDt ,
                mch.wStatus
        FROM    mCRMAuthCustHabit mch
                LEFT JOIN dbo.mCRMParentChild mcpc ON mch.wHabitChildRID = mcpc.RowID
                                                      AND mcpc.wType = 'HABIT'
                LEFT JOIN dbo.mUsr mu ON mch.wCreateBy = mu.RowID
                LEFT JOIN dbo.mUsr mu2 ON mch.wUpdBy = mu2.RowID
        WHERE   ((ISNULL(mcpc.RowID,0)=0 AND mcpc.wStatus IS NULL) OR mcpc.wStatus = 'A')
                AND mch.wStatus = 'A'
                AND ( mch.wRole = 'A'
                      AND mch.wAuthCustRID IN (
                      SELECT    RowID
                      FROM      dbo.mAgent ma2
                      WHERE     ma2.wStatus = 'A'
                                AND ma2.wType = 'AUTH'
                                AND ( @pLineGrp = ''
                                      OR ma2.wLineGrp = @pLineGrp
                                    ) )
                      OR ( mch.wRole = 'C'
                           AND mch.wAuthCustRID IN (
                           SELECT   RowID
                           FROM     dbo.mCustomer mc2
                           WHERE    mc2.wAgentCodeIn IN (
                                    SELECT  RowID
                                    FROM    mAgent
                                    WHERE   wStatus = 'A'
                                            AND ( @pLineGrp = ''
                                                  OR wLineGrp = @pLineGrp
                                                ) ) )
                         )
                    )
                AND ( (@pAgentCodeIn = ''
                      OR @pAgentCodeIn IS NULL
                      OR ( mch.wRole = 'A'
                           AND mch.wAuthCustRID IN (
                           SELECT   RowID
                           FROM     mAgent
                           WHERE    wStatus = 'A'
                                    AND ( wAgentCodeIn = @pAgentCodeIn
                                          OR wUpLvlAgentCodeIn = @pAgentCodeIn
                                        ) )
                           OR ( mch.wRole = 'C'
                                AND mch.wAuthCustRID IN (
                                SELECT  RowID
                                FROM    dbo.mCustomer mc3
                                WHERE   mc3.wAgentCodeIn = @pAgentCodeIn )
                              )
                         ))
                    )
                AND ( @pParentRID = 0
                      OR @pParentRID IS NULL
                      OR @pParentRID = mcpc.wParentRID
                    )
                AND ( @pAuthCustRID = 0
                      OR @pAuthCustRID IS NULL
                      OR @pAuthCustRID = mch.wAuthCustRID
                    );
				

    END;