



CREATE PROCEDURE [CRMspq].[GetChild_ByParentRID]
    (
      @pParentRID BIGINT ,
      @Type VARCHAR(40)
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
        SELECT  Parent.RowID AS wParentRID ,
                Parent.wCName AS wParentCName ,
                Parent.wEName AS wParentEName ,
                Child.RowID AS wChildRID ,
                Child.wCName AS wChildCName ,
                Child.wEName AS wChildEName ,
                Child.wStatus ,
                Child.wUpdDt ,
                Child.wUpdBy ,
                Child.wSearchKey
        FROM    dbo.mCRMParentChild Parent
                RIGHT JOIN dbo.mCRMParentChild Child ON Parent.RowID = Child.wParentRID
        WHERE   ( Parent.wType = @Type
                  OR @Type = ''
                )
                AND (Child.wType = @Type OR @Type = '')
				AND Parent.wType = Child.wType
                AND Parent.wParentRID = 0
                AND Child.wParentRID <> 0
                AND ( @pParentRID IS NULL
                      OR @pParentRID = 0
                      OR Parent.RowID = @pParentRID
                    );

    END;