using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiAgent;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Validator.Agent
{
    public class SetDocumentsRtValidator : AbstractValidator<SetDocumentsRt>
    {
        private IOptionListService _optionListService;
        public SetDocumentsRtValidator(IOptionListService pOptionListService)
        {
            _optionListService = pOptionListService;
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
            var optionList = _optionListService.GetOptionListBy<string>(OptionListKey.DOC_TYPE_AGENTMD);
            foreach (var r in pRt)
            {
                if (!(r.RecordStatus == RecordStatus.DELETE || optionList.Any(opt => opt.Key.Equals(r.Type))))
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