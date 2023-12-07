SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[ReGenerateWarehouseData_PitGaming](
 @pPreview CHAR(1) = 'Y'
)
AS 

    BEGIN
        SET NOCOUNT ON;


		DECLARE @pErrCode INT,
			    @pErrMsg NVARCHAR(200),
				@sLoopCount BIGINT=1,
				@sRefRowID BIGINT,
				@pProcessCode VARCHAR(50) = 'GAMING_PIT'

		CREATE TABLE #tempRowID(
		    RowNum         BIGINT IDENTITY(1, 1) PRIMARY KEY,
			RowID BIGINT
		)
		
		CREATE TABLE #failedRowTable(
			RowNum         BIGINT IDENTITY(1, 1) PRIMARY KEY,
			RowID BIGINT,
			ErrorMsg NVARCHAR(200)
		)

		;WITH cteWAAPit AS (
		SELECT aa.RowID,aa.RefRID, aa.RecStatus FROM SUNERP_Warehouse.dbo.AgentActivity aa
		WHERE ActivityType = 'GAMING' AND SubType = 'GAMING' AND RecStatus = 'A' 
		--),cteSamePit AS (
		--SELECT b.RowID FROM cteWAAPit a 
		--INNER JOIN dbo.PitTran b
		--ON a.RefRID = b.RowID AND a.RecStatus = b.RecStatus AND b.RecStatus IN ('T','D')
		), cteReGenPit AS (
		SELECT b.RowID FROM cteWAAPit a 
		INNER JOIN dbo.PitTran b ON a.RefRID = b.RowID
		--LEFT JOIN cteSamePit sp ON b.RowID = sp.RowID
		WHERE b.RecStatus <> a.RecStatus --AND sp.RowID IS NULL
		GROUP BY b.RowID
		)
		INSERT INTO #tempRowID
		SELECT MAX(pts.RowID) RowID 
		FROM cteReGenPit AS rep 
		INNER JOIN  dbo.PitTranSMS AS pts ON rep.RowID = pts.PitTranRID
		GROUP BY pts.PitTranRID

		IF (@pPreview = 'N') BEGIN
			WHILE (@sLoopCount<= ( SELECT MAX(RowNum) FROM #tempRowID)) 		
				BEGIN
					SET @sRefRowID=(SELECT  tr.RowID FROM #tempRowID tr WHERE tr.RowNum=@sLoopCount)
				
					EXEC spa.SetProcessAgentActivity @pRefRowID = @sRefRowID,               -- bigint
					                                 @pProcessCode = @pProcessCode,           -- varchar(50)
					                                 @pErrCode = @pErrCode OUTPUT, -- int
					                                 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
					
					IF @pErrCode!=0 BEGIN
						PRINT 'error code : ' +CAST( @pErrCode AS VARCHAR(10)) + ' , message: ' + @pErrMsg+' , rowid: '+ CAST(@sRefRowID AS NVARCHAR(30))

						INSERT INTO #failedRowTable
						(
						    RowID,
							ErrorMsg
						)
						SELECT @sRefRowID, @pErrMsg		
					END
			        
					SET @sLoopCount=@sLoopCount+1
			END
		    
		END	

		SELECT RowNum,RowID,@pProcessCode AS ProcessCode
		FROM #tempRowID

		SELECT RowNum,
            RowID,
			@pProcessCode AS ProcessCode,
			REPLACE(ErrorMsg,CHAR(10),'') AS ErrorMsg
		FROM #failedRowTable

	END
GO
