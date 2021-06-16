



CREATE PROCEDURE [CRMspq].[GetCounterDtl] ( @RowID BIGINT )
AS
    BEGIN
	
	/**
		Date: 2016-07-15
		版面: 工作場所管理
	*/

	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
	
	--dbml
        --DECLARE @RtnResult TABLE
        --    (
        --      RowID BIGINT ,
        --      wCounterRID BIGINT ,
        --      wDepartmentRID BIGINT ,
        --      wDepartmentCode VARCHAR(30) ,
        --      wContactMethod INT ,
        --      wContact NVARCHAR(200) ,
        --      wSMSType VARCHAR(20) ,
        --      wCName NVARCHAR(30) ,
        --      wEName NVARCHAR(30) ,
        --      wJapanName NVARCHAR(30) ,
        --      wKoreaName NVARCHAR(30) ,
        --      wThaiName NVARCHAR(30) ,
        --      wStatus CHAR(1) ,
        --      wUpdDt DATETIME2(7)
        --    );

        --SELECT  *
        --FROM    @RtnResult;
        --RETURN;


    -- Insert statements for procedure here
        SELECT  mcd.RowID ,
                mcd.wCounterRID ,
                mcd.wDepartmentRID ,
                ( SELECT    wCode
                  FROM      dbo.mDepartment md
                  WHERE     md.RowID = mcd.wDepartmentRID
                ) AS wDepartmentCode ,
                mcd.wContactMethod ,
                mcd.wContact ,
                mcd.wSMSType ,
                mcd.wCName ,
                mcd.wEName ,
                mcd.wJapanName ,
                mcd.wKoreaName ,
                mcd.wThaiName ,
                mcd.wStatus ,
                mcd.wUpdDt ,
                mcd.wUpdBy
        FROM    dbo.mCRMCounterDtl mcd
        WHERE   mcd.wCounterRID = @RowID;

    END;