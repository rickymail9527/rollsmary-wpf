SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetLyncsonReport]
(
    @pRowID BIGINT
)
AS
    BEGIN
        SET NOCOUNT ON;
		IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        

		SELECT [RowID]
			  ,[wDocumentRID]
			  ,[wLyncsonRID]
			  ,[wType]
			  ,[wCity]
			  ,[wProvince]
			  ,[wPersonID]
			  ,[wName]
			  ,[wAgentCodeIn]
			  ,[wEstReadyDate]
			  ,[wStatus]
			  ,[wCrtDt]
			  ,[wCrtBy]
			  ,[wUpdDt]
			  ,[wUpdBy]
		  FROM [dbo].[eLyncsonReport]
		WHERE @pRowID = RowID

    END;
GO
