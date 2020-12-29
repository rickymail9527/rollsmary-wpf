SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetDetailAddress]
    (
	/*
		Select * from fnGetDetailAddress('HKG',null)
		Result : wDetailCName : 中國香港	
				 wCName :中國香港	
				 wCountryCode :HKG

		SELECT * FROM fnGetDetailAddress(null, '10000000010530')
		Result : wDetailCName : 中國 - 河北 - 秦皇島 - 長安
				 wCName :長安	
				 wCountryCode :CHN
	*/
      @sCountryCode CHAR(3) ,
      @sDtlCode VARCHAR(50)
    )
RETURNS @sList TABLE
    (
      wDetailCName NVARCHAR(4000),
      wCName NVARCHAR(100),
	  wCountryCode CHAR(3)
    )
AS
    BEGIN
        IF (ISNULL(@sDtlCode,'') = '')
		BEGIN
			INSERT INTO @sList
			SELECT m.wCName, m.wCName, m.wCountryCode
			From dbo.mCountry m
			where m.wCountryCode = @sCountryCode
		END
		ELSE BEGIN
			Declare @addressLvl int
			Declare @index int
			Declare @tmpAddress NVARCHAR(100)
			Declare @tmpAddressTree NVARCHAR(4000)
			Declare @tmpRefCode varchar(14)

			SELECT @tmpAddressTree = mcd.wCName + mcd.wCSuffix,@tmpAddress = mcd.wCName + mcd.wCSuffix,@addressLvl = mcd.wLevel, @tmpRefCode = mcd.wRefRID 
			FROM dbo.mCountryDtl mcd 
			WHERE mcd.wCountryDtlCode = @sDtlCode

			SET @index = 1
			WHILE (@index <= @addressLvl)
			BEGIN
				SELECT @tmpAddressTree = mcd.wCName + mcd.wCSuffix + ' - ' + @tmpAddressTree, @tmpRefCode = mcd.wRefRID 
				FROM dbo.mCountryDtl mcd 
				WHERE mcd.RowID = @tmpRefCode
				SET @index = @index + 1
			END
			INSERT INTO @sList
			SELECT mc.wCName + ' - ' + @tmpAddressTree, @tmpAddress, mc.wCountryCode
			From dbo.mCountry mc 
			where mc.RowID = @tmpRefCode		
		END
        RETURN;
    END;
GO
