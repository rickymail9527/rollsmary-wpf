using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.General {
    public class SetDocumentsRtValidator : AbstractValidator<SetDocumentsRt> {
        private IOptionListService _optionListService;
        public SetDocumentsRtValidator(IOptionListService pOptionListService) {
            _optionListService = pOptionListService;
            RuleFor(r => r.FileInfoList).NotEmpty();
            RuleFor(r => r.FileInfoList).Must(CheckFileContent).WithMessage("For the inserted records, the file cannot be empty.");
            RuleFor(r => r).Must(CheckType).WithMessage("There are any invalid types.");
            RuleFor(r => r.FileInfoList).Must(CheckRecStatus).WithMessage(string.Format("For record status[UPDATE], please provide a valid recStatus[{0}].", string.Join(", ", Doc.VALID_STATUS_LIST)));
            RuleFor(r => r.FileInfoList).Must(CheckSizeType).WithMessage(string.Format("For record status[UPDATE], please provide a valid sizeType[{0}].", string.Join(", ", Doc.VALID_SIZE_TYPE_LIST)));
            RuleFor(r => r).NotNull().Must(CheckRecordStatus).WithMessage(pRt => string.Format("All record statuses must be INSERT/DELETE{0}.", pRt.IsUpdateAllow ? "/UPDATE" : string.Empty));
            RuleFor(r => r.UpdBy).NotEmpty();
        }

        private bool CheckType(SetDocumentsRt pRt) {
            if (pRt.DocType == null || pRt.FileInfoList == null || !pRt.FileInfoList.Any())
                return true;
            bool bInvalidExist = false;
            var optionList = _optionListService.GetOptionListBy<string>(pRt.DocType.Value);
            foreach (var r in pRt.FileInfoList) {
                if (!(r.RecordStatus == RecordStatus.DELETE || optionList.Any(opt => opt.Key.Equals(r.Type)))) {
                    bInvalidExist = true;
                    break;
                }
            }
            return !bInvalidExist;
        }

        private bool CheckRecStatus(List<FileInfoRt> pRt) {
            return pRt == null || !pRt.Any() || pRt.All(r => r.RecordStatus != RecordStatus.UPDATE || Doc.VALID_STATUS_LIST.Any(recStatus => recStatus == r.RecStatus));
        }

        private bool CheckSizeType(List<FileInfoRt> pRt) {
            return pRt == null || !pRt.Any() || pRt.All(r => r.RecordStatus != RecordStatus.UPDATE || Doc.VALID_SIZE_TYPE_LIST.Any(sizeType => sizeType == r.SizeType));
        }

        private bool CheckRecordStatus(SetDocumentsRt pRt) {
            return pRt?.FileInfoList == null || !pRt.FileInfoList.Any() || pRt.FileInfoList.All(r => r.RecordStatus == RecordStatus.INSERT || (pRt.IsUpdateAllow && r.RecordStatus == RecordStatus.UPDATE) || r.RecordStatus == RecordStatus.DELETE);
        }

        private bool CheckFileContent(List<FileInfoRt> pRt) {
            return pRt == null || !pRt.Any() || pRt.All(r => r.RecordStatus != RecordStatus.INSERT || (r.RecordStatus == RecordStatus.INSERT && !string.IsNullOrWhiteSpace(r.File)));
        }
    }
}