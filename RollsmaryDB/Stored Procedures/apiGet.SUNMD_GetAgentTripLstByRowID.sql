SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNMD_GetAgentTripLstByRowID] (
	/*
		EXEC [apiGet].[SUNMD_GetAgentTripLstByRowID] '1000013712'
	*/
	@pTripRidListXML AS XML
	)
AS
BEGIN
	
    DECLARE @sTmpTripRidList AS TABLE (wTripRid BIGINT);
    DECLARE @sDocHandle INT;
    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pTripRidListXML;

    INSERT INTO @sTmpTripRidList(wTripRid)
    SELECT DISTINCT * FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH ( wTripRid BIGINT ); -- 戶口去重
	
	;WITH cteLocation AS (
		SELECT mc.wLocation,
			mc.wLocationGrp
		FROM dbo.mCompany mc
		GROUP BY mc.wLocation,
			mc.wLocationGrp
	)    
	SELECT et.RowID ,
           et.wAgentCodeIn ,
           et.wTripTitle ,
		   mc.wLocation,
           et.wLocationGrp ,
           et.wStartDateTime ,
           et.wEndDateTime ,
           et.wType ,
           et.wTripType ,
           et.wRemark ,
           et.wStatus ,
           et.wCreateDateTime ,
           et.wCreateBy ,
		   mu.wCName AS wCreateByCName,
           et.wUpdBy ,
           et.wUpdDt 
	FROM dbo.eTrip et
	INNER JOIN @sTmpTripRidList ds
		ON et.RowID = ds.wTripRid
	INNER JOIN cteLocation mc
		ON mc.wLocationGrp = et.wLocationGrp
	LEFT JOIN dbo.mUsr mu
		ON mu.RowID = et.wCreateBy

	EXEC sp_xml_removedocument @sDocHandle
END
GO
