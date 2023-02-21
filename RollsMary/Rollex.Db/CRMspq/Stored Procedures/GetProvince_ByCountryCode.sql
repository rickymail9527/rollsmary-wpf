



CREATE PROCEDURE [CRMspq].[GetProvince_ByCountryCode]
    (
      @pCountryCode CHAR(3),
      @pLineGrp VARCHAR(1)
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
	


    -- Insert statements for procedure here
        SELECT  mclu.RowID,
				mclu.wType,
				mclu.wCode,
				mclu.wSeqNo,
				mclu.wDescr,
				mclu.wTitle,
				mclu.wUserLineGrp,
				c.wCountryCode,
				c.wCName
        FROM    dbo.mCountry c
                LEFT JOIN dbo.mCRMLookUp mclu ON mclu.wParentCode = c.wCountryCode
        WHERE   c.wCountryCode = @pCountryCode
				AND mclu.wActive = 'Y'
				AND mclu.wUserLineGrp = @pLineGrp
				AND mclu.wType = 'PROVI'

    END;