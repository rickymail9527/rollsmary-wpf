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
            RuleFor(r => r.FileInfoList).NotEmpty();
            RuleFor(r => r.FileInfoList).Must(CheckFileContent).WithMessage("For the inserted records, the file cannot be empty.");
            RuleFor(r => r.FileInfoList).Must(CheckType).WithMessage("There are any invalid types.");
            RuleFor(r => r.FileInfoList).Must(CheckRecordStatus).WithMessage("All record statuses must be INSERT/DELETE.");
            RuleFor(r => r.UpdBy).NotEmpty();
        }

        private bool CheckType(List<FileInfoRt> pRt)
        {
            if (pRt == null || pRt.Count() == 0)
                return true;
            bool bInvalidExist = false;
            foreach(var r in pRt)
            {
                if (!(r.RecordStatus == RecordStatus.DELETE || CreditApplicationDocumentType.TYPE_LIST.Any(t => t.Equals(r.Type))))
                {
                    bInvalidExist = true;
                    break;
                }
            }
            return !bInvalidExist;
        }

        private bool CheckRecordStatus(List<FileInfoRt> pRt)
        {
            return pRt == null || pRt.Count() == 0 || pRt.All(r => r.RecordStatus == RecordStatus.INSERT || r.RecordStatus == RecordStatus.DELETE);
        }

        private bool CheckFileContent(List<FileInfoRt> pRt)
        {
            return pRt == null || pRt.Count() == 0 || pRt.All(r => r.RecordStatus != RecordStatus.INSERT || (r.RecordStatus == RecordStatus.INSERT && !string.IsNullOrWhiteSpace(r.File)));
        }
    }
}