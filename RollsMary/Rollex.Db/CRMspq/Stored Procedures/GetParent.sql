




CREATE PROCEDURE [CRMspq].[GetParent]
    (
      @pParentCName NVARCHAR(30),
      @pType VARCHAR(40) ,
      @pSearchKey VARCHAR(40)
    )
AS
    BEGIN
	
        /**
			Date: 2016-07-15
			版面: 喜好類別管理、工作日誌類型管理、不達標原因管理、節目類型管理、集團意見類型管理
		*/


	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
	
    -- Insert statements for procedure here
        SELECT  Parent.RowID ,
                Parent.wCName ,
                Parent.wEName ,
                Parent.wUpdBy ,
                Parent.wUpdDt ,
                Parent.wStatus ,
                Parent.wSearchKey ,
                Parent.wOption
        FROM    dbo.mCRMParentChild Parent
        WHERE   ( Parent.wType = @pType
                  OR @pType = ''
                )
                AND Parent.wParentRID = 0
                AND Parent.wCName LIKE '%'+ISNULL(@pParentCName,'')+'%'
                AND ( @pSearchKey IS NULL
                      OR @pSearchKey = ''
                      OR ( @pSearchKey = Parent.wSearchKey
                           OR Parent.RowID IN (
                           SELECT   Child.wParentRID
                           FROM     dbo.mCRMParentChild Child
                           WHERE    Child.wSearchKey = @pSearchKey
                                    AND Child.wType = @pType )
                         )
                    );

    END;