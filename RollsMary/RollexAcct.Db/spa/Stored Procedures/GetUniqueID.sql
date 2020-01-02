CREATE PROCEDURE [spa].[GetUniqueID]
    (
      @pCompNo AS INT ,
      @pTableName AS VARCHAR(50) ,
      @pNoOfRecord AS INT = 0 --,
     -- @rtn AS BIGINT OUTPUT
    )
AS 
    BEGIN
        SET NOCOUNT ON;       

        DECLARE @sNoOfRecord INTEGER
		DECLARE @rtn       BIGINT
        
	-- Create Record if not found
        SET @sNoOfRecord = ( CASE WHEN @pNoOfRecord = 0 THEN 1
                                  ELSE @pNoOfRecord
                             END ) 	
	
        IF ( SELECT COUNT(*)
             FROM   eUniqueID
             WHERE  wCompNo = @pCompNo
                    AND wTableCode = @pTableName
           ) = 0 
            BEGIN
                INSERT  INTO eUniqueID
                        ( wCompNo ,
                          wTableCode ,
                          wSeqNo                           
                        )
                        SELECT  @pCompNo ,
                                @pTableName ,
                                ( CAST(@pCompNo AS BIGINT) * 100000000 )
                                + 10000                             
            END
		--

        UPDATE  eUniqueID
        SET     wSeqNo = wSeqNo + @sNoOfRecord ,
                @rtn = wSeqNo + @sNoOfRecord
        WHERE   wCompNo = @pCompNo
                AND wTableCode = @pTableName;    

		SELECT MAX(RowID) AS RowID, @rtn AS wUniqueID FROM dbo.eUniqueID
    END