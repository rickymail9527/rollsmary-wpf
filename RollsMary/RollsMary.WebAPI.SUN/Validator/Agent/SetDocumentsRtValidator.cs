using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiAgent;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Validator.Agent
{
    public class SetDocumentsRtValidator : AbstractValidator<SetDocumentsRt>
    {
        public SetDocumentsRtValidator()
        {
            RuleFor(r => r.AgentRowID).NotEmpty();
            RuleFor(r => r.FileList).NotEmpty();
            RuleFor(r => r.RowIDList).NotEmpty();
            RuleFor(r => r.TypeList).NotEmpty();
            RuleFor(r => r).Must(CheckTypeList).WithMessage("There are any invalid types.");
            RuleFor(r => r.DescList).NotEmpty();
            RuleFor(r => r.RecordStatusList).NotEmpty().Must(CheckRecordStatusList).WithMessage("All record statuses must be INSERT/DELETE.");
            RuleFor(r => r).Must(CheckAllListLengthConsistent).WithMessage("The length of FileList, RowIDList, TypeList, DescList, RecordStatusList must be same.");
            RuleFor(r => r.UpdBy).NotEmpty();
        }

        private bool CheckAllListLengthConsistent(SetDocumentsRt r)
        {
            int fileListCount = r.FileList == null ? 0 : r.FileList.Count();
            return r.FileList != null && r.RowIDList != null && r.TypeList != null && r.DescList != null && r.RecordStatusList != null
                  && (fileListCount == r.RowIDList.Count() && fileListCount == r.TypeList.Count() && fileListCount == r.DescList.Count() && fileListCount  == r.RecordStatusList.Count());
        }

        private bool CheckTypeList(SetDocumentsRt r)
        {
            if (r.TypeList == null)
                return true;
            int count = r.TypeList.Count();
            int statusCount = r.RecordStatusList.Count();
            bool bInvalidExist = false;
            for (int i = 0; i < count; i++)
            {
                if(!((i < statusCount && r.RecordStatusList[i] == RecordStatus.DELETE) || CreditApplicationDocumentType.TYPE_LIST.Any(t => t.Equals(r.TypeList[i]))))
                {
                    bInvalidExist = true;
                    break;
                }
            }
            return !bInvalidExist;
        }

        private bool CheckRecordStatusList(RecordStatus[] recordStatusList)
        {
            return recordStatusList.All(r => r == RecordStatus.INSERT || r == RecordStatus.DELETE);
        }
    }
}