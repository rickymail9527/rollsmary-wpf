SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerTableSeatLst]
    (	
		@pPokerTranRID BIGINT=0,
		@pPokaiAppRID VARCHAR(36)='',	
		@pTableRID BIGINT=0	
    )
AS 
    BEGIN

		IF ISNULL(@pPokerTranRID,0)=0 BEGIN
		
	    WITH ctePokerTran as( SELECT ROW_NUMBER() OVER(PARTITION BY TableRID ORDER BY StartDT desc) AS RowNum,RowID
								 FROM dbo.PokerTran WHERE RecStage='OPEN' AND TableRID=@pTableRID AND RecStatus='A')	
	     		 SELECT @pPokerTranRID = pt.RowID 
						 FROM dbo.PokerTran  pt
						INNER JOIN ctePokerTran ON ctePokerTran.RowID = pt.RowID AND ctePokerTran.RowNum=1
				  WHERE( TableRID=@pTableRID AND pt.RecStage='OPEN'
						  AND PT.RecStatus='A' OR @pTableRID=0)  
						  AND (PokaiAppRID=@pPokaiAppRID OR ISNULL(@pPokaiAppRID,'')='')																											       
		END

		IF ISNULL(@pPokaiAppRID,'')='' BEGIN	       
			   
			    WITH ctePokerTran as( SELECT ROW_NUMBER() OVER(PARTITION BY TableRID ORDER BY StartDT desc) AS RowNum,RowID
								 FROM dbo.PokerTran WHERE RecStage='OPEN' AND TableRID=@pTableRID AND RecStatus='A')									 
				  SELECT @pPokaiAppRID=pt.PokaiAppRID 
						 FROM dbo.PokerTran  pt
						INNER JOIN ctePokerTran ON ctePokerTran.RowID = pt.RowID AND ctePokerTran.RowNum=1
				  WHERE( TableRID=@pTableRID
						 AND pt.RecStage='OPEN'
						 AND PT.RecStatus='A' OR @pTableRID=0) 
						 AND (pt.RowID=@pPokerTranRID OR ISNULL(@pPokerTranRID,0)=0)																						       
		END

		IF ISNULL(@pTableRID,0)=0 BEGIN
		--	SET @pTableRID=
		SELECT @pTableRID=pt.TableRID FROM dbo.PokerTran pt WHERE 
					(pt.RowID=@pPokerTranRID OR @pPokerTranRID=0) 
					AND (pt.PokaiAppRID=ISNULL(@pPokaiAppRID,'') OR ISNULL(@pPokaiAppRID,'')='')
		 END	

	DECLARE @SeatTable TABLE(	
		SeatID  INT,
		SeatType varchar(5)	
	)

	INSERT INTO @SeatTable	
	(	    					
			SeatID,
			SeatType
	)
	SELECT CAST(Title AS INT),'SIT' FROM sunerp.dbo.LookUpItem WHERE RecType='POKER_TABLE_SEAT' AND RecStatus='A'



	;WITH cteSeatList AS (
		SELECT  pt.RowID AS PokerTranRID,
				pt.PokaiAppRID,
				pt.TableRID,
				ptar.SeatID,				
				ptar.SeatType			
		FROM dbo.PokerTranAgentRoll ptar
		INNER JOIN dbo.PokerTran pt ON ptar.PokerTranRID =pt.RowID AND pt.RecStatus='A' AND pt.RecStage='OPEN'
		WHERE (pt.TableRID=@pTableRID OR ISNULL(@pTableRID,0)=0)
		AND( pt.PokaiAppRID=@pPokaiAppRID OR ISNULL(@pPokaiAppRID,'')='')
		AND (pt.RowID=@pPokerTranRID OR ISNULL(@pPokerTranRID,0)=0)
		AND ptar.RecStatus='A'
	)

	SELECT  @pPokerTranRID AS PokerTranRID,
			@pPokaiAppRID AS PokaiAppRID,
			@pTableRID AS TableRID,
			st.SeatID,
			st.SeatType 
	FROM @SeatTable  st
	ORDER BY st.SeatID ASC
	--WHERE st.SeatID NOT IN (SELECT ctesl.SeatID FROM cteSeatList ctesl)
	
				
END



GO
