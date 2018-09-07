DECLARE @sContext_info VARBINARY(128);
SET @sContext_info = CAST('skipTableLog' AS VARBINARY(128));
SET CONTEXT_INFO @sContext_info;

-- if not update, only print old slip have problem
Select *
-- Update c Set wGuid=RowID 
From eChipTran c Where wGuid is null