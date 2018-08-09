SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



/*
EXEC spqGetSettleLocationPeriod 'Q','aust01'
*/


CREATE PROCEDURE [test].[spqGetSettleLocationPeriod]
(
	@pUserLineGrp			NVARCHAR(1),
    @pLocationGrp			NVARCHAR(15)
    
)
AS
BEGIN
	SET NOCOUNT ON;	
	--DECLARE @returnResult TABLE(
	--	wRowID				INT NOT NULL,
	--	wLocationGrp		NVARCHAR(15),
	--	wLocationName		NVARCHAR(50),
	--	wYearMth			NVARCHAR(6),
	--	wItemCode			NVARCHAR(40)
	--)
	--SELECT * FROM @returnResult;
	--RETURN

	DECLARE @sItemCode AS	NVARCHAR(40);
	
	SET @sItemCode = 'MTHEND_READYPERIOD';
	
	IF @pUserLineGrp <> '' BEGIN
		SET @sItemCode = CONCAT(@sItemCode, '_', @pUserLineGrp);
	END


	SELECT DISTINCT ms.RowID, ms.wLocationGrp, ml.wTitle AS wLocationName, ms.wValue AS wYearMth, ms.wItemCode FROM mSysTable ms
	INNER JOIN 
	mCompany mc ON ms.wLocationGrp = mc.wLocationGrp
	INNER JOIN 
	mLookup ml ON mc.wLocation = ml.wCode AND ml.wType ='COUNTRY'
	WHERE wItemCode = @sItemCode
	AND (@pLocationGrp = 'mac01' OR @pLocationGrp = ms.wLocationGrp)
END









GO
