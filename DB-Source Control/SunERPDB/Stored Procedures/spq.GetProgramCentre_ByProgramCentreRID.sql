SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetProgramCentre_ByProgramCentreRID] (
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
		BirthDate			DATE,
		AgentCodeIn			VARCHAR(14),
		MemberClubJson		NVARCHAR(max)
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
		BirthDate			DATE,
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
		CustRemark,
		BirthDate,
		AgentCodeIn 
	)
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
		pc.BirthDate,
		pc.AgentCodeIn
	FROM dbo.ProgramCentre pc
	WHERE 
		pc.RowID = @sProgramCentreRID

	DECLARE @sMemberClub NVARCHAR(MAX) =
	(
		SELECT  
			pccmc.MemberClubCode,
			ISNULL(mlu.wTitle, N'') AS MemberClubCodeTitle,
			pccmc.MemberCodeID,
			pccmc.Remark
		FROM #sCust sc
		INNER JOIN dbo.ProgramCentreCustMemberClub pccmc 
			ON sc.RowID = pccmc.ProgramCentreRID
		LEFT JOIN RollsMary.dbo.mLookUp AS mlu
		ON pccmc.MemberClubCode = mlu.wCode
			AND mlu.wActive = 'Y'
			AND
			mlu.wType = 'MEMBERSHIP_CLUB'
		
		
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
		BirthDate,
		AgentCodeIn,
		ISNULL(@sMemberClub, N'') AS MemberClubJson 
	FROM #sCust 

	IF OBJECT_ID('tempdb..#sCust') IS NOT NULL
        DROP TABLE #sCust;
END

GO
