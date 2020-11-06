




CREATE PROCEDURE [CRMspq].[GetAuthCustRelationship]
    (
      @pLineGrp VARCHAR(1) ,
      @pAgentCodeIn VARCHAR(14)
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
		/*
			Date: 2016-07-29
			版面: 客人/授權人之間的關係記錄
		*/

    -- Insert statements for procedure here
        
        SELECT  mcaocr.RowID ,
                mcaocr.wAgentCodeIn1 ,
                mcaocr.wAuthCustRID1 ,
                CASE WHEN ma.wCName IS NOT NULL THEN ma.wCName
                     WHEN mc.wCustCName IS NOT NULL THEN mc.wCustCName
                END AS wCName1 ,
                mcaocr.wAgentCodeIn2 ,
                mcaocr.wAuthCustRID2 ,
                CASE WHEN ma2.wCName IS NOT NULL THEN ma2.wCName
                     WHEN mc2.wCustCName IS NOT NULL THEN mc2.wCustCName
                END AS wCName2 ,
                mcaocr.wRelationshipRID ,
                mclu.wTitle AS wRelationshipCName ,
                mcaocr.wRemark ,
                mcaocr.wStatus ,
                mcaocr.wUpdBy ,
                mu.wCName AS wUpdCName ,
                mcaocr.wUpdDt
        FROM    mCRMAuthCustRelationship mcaocr
                LEFT JOIN dbo.mAgent ma ON mcaocr.wAgentCodeIn1 = ma.wAgentCodeIn
                                           AND mcaocr.wAuthCustRID1 = ma.RowID
                LEFT JOIN dbo.mCustomer mc ON mcaocr.wAgentCodeIn1 = mc.wAgentCodeIn
                                              AND mcaocr.wAuthCustRID1 = mc.RowID
                LEFT JOIN dbo.mAgent ma2 ON mcaocr.wAgentCodeIn2 = ma2.wAgentCodeIn
                                            AND mcaocr.wAuthCustRID2 = ma2.RowID
                LEFT JOIN dbo.mCustomer mc2 ON mcaocr.wAgentCodeIn2 = mc2.wAgentCodeIn
                                               AND mcaocr.wAuthCustRID2 = mc2.RowID
                LEFT JOIN dbo.mCRMLookUp mclu ON mclu.RowID = mcaocr.wRelationshipRID
                LEFT JOIN dbo.mUsr mu ON mu.RowID = mcaocr.wUpdBy
        WHERE   ( ma.wCName IS NULL
                  OR ( ma.wStatus = 'A'
                       AND mcaocr.wAgentCodeIn1 = ma.wAgentCodeIn
                       AND mcaocr.wAuthCustRID1 = ma.RowID
                       AND ma.wType = 'AUTH'
                     )
                )
                AND ( mc.wCustCName IS NULL
                      OR ( mc.wStatus = 'A'
                           AND mcaocr.wAgentCodeIn1 = mc.wAgentCodeIn
                           AND mcaocr.wAuthCustRID1 = mc.RowID
                         )
                    )
                AND ( ma2.wCName IS NULL
                      OR ( ma2.wStatus = 'A'
                           AND mcaocr.wAgentCodeIn2 = ma2.wAgentCodeIn
                           AND mcaocr.wAuthCustRID2 = ma2.RowID
                           AND ma2.wType = 'AUTH'
                         )
                    )
                AND ( mc2.wCustCName IS NULL
                      OR ( mc2.wStatus = 'A'
                           AND mcaocr.wAgentCodeIn2 = mc2.wAgentCodeIn
                           AND mcaocr.wAuthCustRID2 = mc2.RowID
                         )
                    )
                AND mclu.wActive = 'Y'
                AND mclu.RowID = mcaocr.wRelationshipRID
                AND mu.wStatus = 'ACTIVE'
                AND ( @pAgentCodeIn IS NULL
                      OR @pAgentCodeIn = ''
                      OR @pAgentCodeIn = mcaocr.wAgentCodeIn1
                      OR @pAgentCodeIn = mcaocr.wAgentCodeIn2
                    )
                AND ( @pLineGrp IS NULL
                      OR @pLineGrp = ''
                      OR ( ( ma.wCName IS NULL
                             OR ma.wLineGrp = @pLineGrp
                           )
                           AND ( ma2.wCName IS NULL
                                 OR ma2.wLineGrp = @pLineGrp
                               )
                           AND mclu.wUserLineGrp = @pLineGrp
                           AND mu.wLineGrp = @pLineGrp
                         )
                    );
		
		

		 
				

    END;