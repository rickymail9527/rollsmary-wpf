



CREATE PROCEDURE [CRMspq].[GetPassportIssuedCountry]
    (
      @pCountryCode CHAR(3) ,
      @pSort INT ,
      @pLineGrp CHAR(1)
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
	
	--dbml
    --    DECLARE @RtnResult TABLE
    --        (
    --          RowId BIGINT NOT NULL ,
    --          wCountryCName NVARCHAR(30) NOT NULL ,
    --          wCountryEName NVARCHAR(40) NOT NULL ,
    --          wCountryCode CHAR(3) NOT NULL ,
				--wProvince NVARCHAR(200) not null,
    --          wStatus CHAR(1) NOT NULL ,
    --          wSort INT NOT NULL ,
    --          wPersonInChargeCName NVARCHAR(30) NOT NULL ,
    --          wPersonInChargeEName NVARCHAR(40) NOT NULL ,
    --          wPersonInCharge BIGINT NOT NULL ,
    --          wUpdDt DATETIME2(7) ,
    --          wUpdBy BIGINT ,
    --          wLineGRp CHAR(1)
    --        );

    --    SELECT  *
    --    FROM    @RtnResult;
    --    RETURN;


    -- Insert statements for procedure here
        SELECT  t.RowId ,
                c.wCName AS wCountryCName ,
                c.wEName AS wCountryEName ,
                t.wCountryCode ,
				t.wProvince,
                t.wStatus ,
                t.wSort ,
                mu2.wCName AS wPersonInChargeCName ,
                mu2.wName AS wPersonInChargeEName ,
                t.wPersonInCharge ,
                t.wUpdDt ,
                mu.wCName AS wUpdByCName ,
                mu.wName AS wUpdByEName ,
                t.wUpdBy ,
                t.wLineGrp
        FROM    dbo.mCRMPassportIssuedCountry t
                LEFT JOIN dbo.mCountry c ON c.wCountryCode = t.wCountryCode
				LEFT JOIN dbo.mUsr AS mu ON mu.RowID = t.wUpdBy
				LEFT JOIN dbo.mUsr AS mu2 ON mu2.RowID = t.wPersonInCharge
        WHERE   ( @pCountryCode IS NULL
                  OR @pCountryCode = ''
                  OR t.wCountryCode = @pCountryCode
                )
                AND ( @pSort IS NULL
                      OR @pSort = ''
                      OR t.wSort = @pSort
                    )
                AND ( @pLineGrp IS NULL
                      OR @pLineGrp = ''
                      OR t.wLineGrp = @pLineGrp
                    )
				AND mu.wStatus = 'ACTIVE'
				AND mu2.wStatus = 'ACTIVE';

    END;