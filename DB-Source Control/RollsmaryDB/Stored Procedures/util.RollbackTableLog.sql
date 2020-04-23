SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[RollbackTableLog]
(
	@sTableName				NVARCHAR(100),
    @sTableRowNo			BIGINT,
    @sUpdate				VARCHAR(1) = 'N'
)
AS
BEGIN
    DECLARE 
    	@sDocHandleOld			INT,
		@sDocHandleNew			INT,
		@sOperation						NVARCHAR(100),
		@sContentOld					NVARCHAR(MAX) = '',
		@sContentNew					NVARCHAR(MAX) = ''

	IF @sTableName = 'msystable' BEGIN

		SELECT 
        	@sContentOld = @sContentOld + wContentOld 
        FROM 
        	RollsMary_sync.dbo.eTableLog tl 
        where 
        	wTableName = @sTableName AND ISNULL(wContentOld, '') != '' 
        AND
        	(@sTableRowNo IS NULL OR tl.wTableRowNo = @sTableRowNo)
        ORDER BY 
        	wUpdDt

		SELECT 
        	@sContentNew = @sContentNew + wContentNew 
        FROM 
        	RollsMary_sync.dbo.eTableLog tl 
        WHERE 
        	wTableName = @sTableName and ISNULL(wContentNew, '') != '' 
        AND
        	(@sTableRowNo IS NULL OR tl.wTableRowNo = @sTableRowNo)
        ORDER BY 
    		wUpdDt

		SET @sContentOld = CONCAT('<DataSet>', @sContentOld, '</DataSet>');
		SET @sContentNew = CONCAT('<DataSet>', @sContentNew, '</DataSet>');
		EXEC sp_xml_preparedocument @sDocHandleOld OUTPUT, @sContentOld;
		EXEC sp_xml_preparedocument @sDocHandleNew OUTPUT, @sContentNew;
		/*
		SELECT
			*
        INTO #sInserted
		FROM OPENXML (@sDocHandleNew, 'DataSet/inserted', 1)
		WITH (
			RowID INT, wItemCode NVARCHAR(40), wDesc NVARCHAR(100), wValue NVARCHAR(3000), wType NVARCHAR(10), wCompNo INT, wIsEditByUser SMALLINT, wLocationGrp varchar(15)
		)
		*/
		SELECT
			*
		INTO #sDeleted
		FROM OPENXML (@sDocHandleOld, 'DataSet/deleted', 1)
		WITH (
			RowID INT, wItemCode NVARCHAR(40), wDesc NVARCHAR(100), wValue NVARCHAR(3000), wType NVARCHAR(10), wCompNo INT, wIsEditByUser SMALLINT, wLocationGrp varchar(15)
		)

		SELECT
			oData.wValue, s.*
		FROM
			#sDeleted oData
		INNER JOIN
			RollsMary.dbo.mSysTable s ON oData.wItemCode = s.wItemCode AND oData.wCompNo = s.wCompNo AND oData.wLocationGrp = s.wLocationGrp AND oData.wValue != s.wValue 


		IF @sUpdate = 'Y' BEGIN
			UPDATE
				s
			SET
				s.wValue = oData.wValue
			FROM
				#sDeleted oData
			INNER JOIN
				RollsMary.dbo.mSysTable s ON oData.wItemCode = s.wItemCode AND oData.wCompNo = s.wCompNo AND oData.wLocationGrp = s.wLocationGrp AND oData.wValue != s.wValue 
		END
    END

	IF OBJECT_ID('tempdb..#sInserted') IS NOT NULL
		DROP TABLE #sInserted

	IF OBJECT_ID('tempdb..#sDeleted') IS NOT NULL
		DROP TABLE #sDeleted

END



GO
