SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetProgramCentre_ByProgramCentreRID_Joe] (
	/*
	一條龍開完program數, call [spq].[GetProgramCentre_ByProgramCentreRID]俾frontend拎DATA塞去SetPit

	EXEC [spq].[GetProgramCentre_ByProgramCentreRID] 10000000010079
	*/
	@pProgramCentreRID	BIGINT = 0
)
AS
BEGIN
	SET NOCOUNT ON;
	--DECLARE
	--	@pProgramCentreRID	BIGINT = 10000000010079

	DECLARE 
		@sProgramCentreRID		BIGINT = @pProgramCentreRID

	/*
		DECLARE @sResult TABLE (
		RefNo				varchar(30), --單號
		CustType			varchar(10), 
		CustomerRID			BIGINT,
		CustName			nvarchar(50),
		NickName			nvarchar(50),
		IDType				varchar(10), 
		IDNo				varchar(30), 
		CustRemark			nvarchar(500),
		MemberClubCode		varchar(30), 
		MemberCodeID		varchar(50), 
		AgentCodeIn			VARCHAR(14)
	)
	--*/

	CREATE TABLE #sCust (
		RowID				BIGINT,
		RefNo				varchar(30), --單號
		CustType			varchar(10), 
		CustomerRID			BIGINT,
		CustName			nvarchar(50),
		NickName			nvarchar(50),
		IDType				varchar(10), 
		IDNo				varchar(30), 
		CustRemark			nvarchar(500),
		AgentCodeIn			VARCHAR(14)
	)


 
	INSERT INTO #sCust ( 
	RowID,
	RefNo ,
	CustType ,
	CustomerRID ,
	CustName ,
	NickName ,
	IDType ,
	IDNo ,
	CustRemark ,
	AgentCodeIn )
	SELECT 
		pc.RowID,
		pc.RefNo, 
		pc.CustType,
		pc.CustomerRID,
		pc.CustName, 
		pc.NickName, 
		pc.IDType, 
		pc.IDNo, 
		pc.CustRemark ,
		pc.AgentCodeIn
	FROM dbo.ProgramCentre pc
	WHERE 
		pc.RowID = @sProgramCentreRID

			DECLARE @sMemberClub NVARCHAR(MAX) =
          (
          SELECT  
		  pccmc.MemberClubCode,
		  pccmc.MemberCodeID
		  FROM #sCust sc
		  INNER JOIN dbo.ProgramCentreCustMemberClub pccmc ON
          sc.RowID = pccmc.ProgramCentreRID
		  FOR JSON AUTO, INCLUDE_NULL_VALUES
          ); 

		  SELECT 
                 RefNo ,
                 CustType ,
                 CustomerRID ,
                 CustName ,
                 NickName ,
                 IDType ,
                 IDNo ,
                 CustRemark ,
                 AgentCodeIn,
				 @sMemberClub AS MemberClubJson FROM #sCust 

	IF OBJECT_ID('tempdb..#sCust') IS NOT NULL
        DROP TABLE #sCust;
END

GO
