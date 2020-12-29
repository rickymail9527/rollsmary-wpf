SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- spqGetRptFnCompaniesStr 0,'A','','','10,20,30,40,50,60',1,''
-- spqGetRptFnCompaniesStr 10,'',''
CREATE PROCEDURE [dbo].[spqGetRptFnCompaniesStr]
(
	
	@pCompNo		as int,
	@pStatus		as varchar(2),
	@pLocation		as varchar(50) = '',
	@pLocationGrp 	as varchar(15) = '',
	@pCompanies		as varchar(MAX) = '',
	@pIsCompNoZeroShowAll as bit,
	-- output
	@pCompaniesStr	as nvarchar(MAX) OUTPUT
)
AS
BEGIN
	SET @pCompNo = ISNULL(@pCompNo, 0);
	SET @pStatus = ISNULL(@pStatus, '');
	IF @pCompanies <> ''
	 SET @pCompanies = ',' + @pCompanies + ','
	IF @pIsCompNoZeroShowAll = 1
	BEGIN
		SELECT @pCompaniesStr = STUFF((select ',' + CAST(wCName AS NVARCHAR(MAX))
		FROM mCompany
		WHERE (wCompNo = @pCompNo OR @pCompNo = 0)
		AND (wStatus = @pStatus OR @pStatus = '')
		AND (wLocation = @pLocation OR @pLocation = '')
		AND (wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
		AND (@pCompanies = '' OR CHARINDEX(',' + cast(wCompNo as varchar(12)) + ',', @pCompanies)>0)
		FOR XML PATH ('')),1,1,'')
	END
	ELSE BEGIN
		SET @pCompaniesStr = (
		SELECT TOP 1 wCName
		FROM mCompany
		WHERE (wCompNo = @pCompNo)
		AND (wStatus = @pStatus OR @pStatus = '')
		AND (wLocation = @pLocation OR @pLocation = '')
		AND (wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
		AND (@pCompanies = '' OR CHARINDEX(',' + cast(wCompNo as varchar(12)) + ',', @pCompanies)>0)
		)
	END
	PRINT @pCompaniesStr
END


GO
