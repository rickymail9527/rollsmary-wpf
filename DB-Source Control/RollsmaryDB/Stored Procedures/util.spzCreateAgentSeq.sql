SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[spzCreateAgentSeq]
(	
	/*
		-- Preview
		exec util.spzCreateAgentSeq '1000010228', 'Y', 0		
		exec util.spzCreateAgentSeq '', 'Y', 0
		-- Process
		exec util.spzCreateAgentSeq '1000010228', 'N', 0
		exec util.spzCreateAgentSeq '', 'N', 0
	*/
	@pAgentCodeIn varchar(14),
	@pPreview varchar(1),
	@pRtn int output
)
AS
BEGIN
	SET NOCOUNT ON 
	CREATE TABLE #sAgentLst
    (
		wRowID bigint NOT NULL,
		wAgentCodeIn varchar(14),
		wAgentCode nvarchar(35),
		wAgentCode_Src nvarchar(35),
		wSort1 nvarchar(20),
		wSort2 nvarchar(20),
		wSort3 nvarchar(20)
	);
	----------------------------------------------------------------------------------------
	Declare @sRowID bigint, @sGroupNo nvarchar(15), @sAgentNo nvarchar(20), @sAgentCodeIn varchar(14), @sAgentCode nvarchar(20), @sAgentCode_Src nvarchar(20)
	Declare @sSort1 nvarchar(20), @sSort2 nvarchar(20), @sSort3 nvarchar(20)
	Declare @sLen numeric(10), @sCount numeric(10), @sSwitch smallint, @sCurType smallint, @sGetType smallint, @sPartChar nvarchar(2)
	Declare @sShareGrp nvarchar(20)
	----------------------------------------------------------------------------------------
	-- Skip all trigger
	IF (@pAgentCodeIn ='') begin
		declare @sContext_info varbinary(128)
		set @sContext_info = cast('skipTableLog' as varbinary(128))
		set Context_info @sContext_info
	END
	----------------------------------------------------------------------------------------
	DECLARE rec_cursor CURSOR FOR
		SELECT RowID, wGroupNo, wAgentNo, wAgentCodeIn, wAgentCode, wAgentCode_Src, wShareGrp From mAgent
			Where (@pAgentCodeIn ='' or wAgentCodeIn = @pAgentCodeIn)
	OPEN rec_cursor;
	FETCH NEXT FROM rec_cursor INTO @sRowID, @sGroupNo, @sAgentNo, @sAgentCodeIn, @sAgentCode, @sAgentCode_Src, @sShareGrp
	WHILE @@FETCH_STATUS = 0
	BEGIN
		SET @sCount= 0;
		SET @sLen = len(@sAgentNo);
		SET @sSwitch = 0;
		SET @sCurType = 0; SET @sGetType = 0;
		SET @sSort1 =''; SET @sSort2 =''; SET @sSort3 =''; SET @sPartChar = '';
		--
		IF (@sGroupNo != '') BEGIN
			-- SET @sSort1 = isnull(@sShareGrp,'') + @sGroupNo;  -- if want to use wAgentCode_Display for sorting
			SET @sSort1 = @sGroupNo;
			SET @sSwitch = 1;
		END
		-- Set Switch
		WHILE @sCount <= @sLen
		BEGIN
			SET @sCount = @sCount + 1;
			SET @sPartChar = Substring(@sAgentNo, @sCount, 1)
			-- Compare the Type Change
			SET @sCurType = (CASE WHEN @sPartChar between 'a' and 'z' THEN 1 
								  WHEN @sPartChar between '0' and '9' THEN 2 ELSE 3 END)
			IF @sGetType <> @sCurType
			BEGIN 
				SET @sGetType = @sCurType;
				SET @sSwitch = @sSwitch + 1;
			END	
			-- Base on Switch No to assign value to field
			IF (@sSwitch=1)
				SET @sSort1 = @sSort1 + @sPartChar;
			ELSE IF (@sSwitch=2)
				SET @sSort2 = @sSort2 + @sPartChar;
			ELSE IF (@sSwitch>=3)
				SET @sSort3 = @sSort3 + @sPartChar;
		END
		----	
		Insert into #sAgentLst 
			Select @sRowID, @sAgentCodeIn, @sAgentCode, @sAgentCode_Src, isnull(dbo.fnFillZero_Opt(@sSort1, 10, 'Y'), ''), 
				   isnull(dbo.fnFillZero_Opt(@sSort2, 10, 'Y'), ''), isnull(dbo.fnFillZero_Opt(@sSort3, 10, 'Y'), '')
		--------------------------------------------------------------------------------							
		FETCH NEXT FROM rec_cursor INTO @sRowID, @sGroupNo, @sAgentNo, @sAgentCodeIn, @sAgentCode, @sAgentCode_Src, @sShareGrp
	END;
	CLOSE rec_cursor;
	DEALLOCATE rec_cursor;	
	----------------------------------------------------------------------------------------	
	IF (@pPreview = 'Y')
	BEGIN
		Select s.*, m.wSort1 as wOrgSort1, m.wSort2 as wOrgSort2, m.wSort3 as wOrgSort3 from #sAgentLst s
			Left Join mAgent m on m.RowID = s.wRowID
			Where isnull(m.wSort1, '') <> s.wSort1 Or 
				  isnull(m.wSort2, '') <> s.wSort2 Or 
				  isnull(m.wSort3, '') <> s.wSort3;
	END
	ELSE
	BEGIN
		-- Update Agent
		Update m Set wSort1=s.wSort1, wSort2=s.wSort2, wSort3=s.wSort3
			From mAgent m Left Join #sAgentLst s on s.wRowID = m.RowID
			Where isnull(m.wSort1, '') <> s.wSort1 Or 
				  isnull(m.wSort2, '') <> s.wSort2 Or 
				  isnull(m.wSort3, '') <> s.wSort3;

		-- Update Auth
		Update m Set wSort1=s.wSort1, wSort2=s.wSort2, wSort3=s.wSort3
			From mAgent m Left Join #sAgentLst s on s.wAgentCodeIn = m.wUpLvlAgentCodeIn
			Where s.wRowID is not null And m.wType != 'AGENT'
	END

	IF OBJECT_ID('tempdb..#sAgentLst') IS NOT NULL 
		DROP TABLE #sAgentLst

END




GO
