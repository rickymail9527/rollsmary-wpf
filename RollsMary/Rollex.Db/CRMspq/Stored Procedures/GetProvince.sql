




CREATE PROCEDURE [CRMspq].[GetProvince]
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
	


    -- Insert statements for procedure here
        SELECT  RowID ,
                wType ,
                wCode ,
                wSeqNo ,
                wTitle ,
                wDescr ,
                wActive ,
                wUpdBy ,
                wUpdDt ,
                wUserLineGrp ,
                wParentCode ,
                wCanEdit ,
                wCanSelect
        FROM    dbo.mCRMLookUp
        WHERE   wType = 'PROVI'
                AND wActive = 'Y';

    END;