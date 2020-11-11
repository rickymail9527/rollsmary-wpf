using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiAccountApplication;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.AccountApplication {
    public class SetAccountApplicationRtValidator : AbstractValidator<SetAccountApplicationRt> {
        private readonly List<OptionView> mainTypeList, subTypeList;
        public SetAccountApplicationRtValidator(IOptionListService pOptionListService) {
            var optionListMap = pOptionListService.GetOptionListBy<string>(new List<OptionListKey> { OptionListKey.ACCOUNT_APP_MAIN_TYPE, OptionListKey.ACCOUNT_APP_SUB_TYPE });
            mainTypeList = optionListMap[OptionListKey.ACCOUNT_APP_MAIN_TYPE];
            subTypeList = optionListMap[OptionListKey.ACCOUNT_APP_SUB_TYPE];
            RuleFor(r => r).Must(CheckRowIDValidForUpdate).WithMessage("For recordStatus: UPDATE/DELETE, the row id must be inputted with a valid id.");
            RuleFor(r => r).NotEmpty().Must(CheckTypeListValid).WithMessage("There are some invalid main/sub types.");
            RuleFor(r => r).NotEmpty().Must(CheckDtlRecordStatusKeyValid).WithMessage("There are some invalid record state.");
            RuleFor(r => r).SetValidator(new SetAgentApplicationRtValidator(pOptionListService));
        }

        private bool CheckRowIDValidForUpdate(SetAccountApplicationRt pRt) {
            return pRt.Dtl == null || pRt.Dtl.All(r => r.RecordState == RecordStatus.INSERT || r.RowID > 0);
        }

        private bool CheckTypeListValid(SetAccountApplicationRt pRt) {
            if (pRt.Dtl == null || !pRt.Dtl.Any())
                return true;
            else {
                bool isMainTypeFound;
                foreach (var r in pRt.Dtl) {
                    isMainTypeFound = false;
                    foreach (var mt in mainTypeList) {
                        if (r.MainType != null && r.MainType.Equals(mt.Key)) {
                            isMainTypeFound = true;
                        }
                    }
                    if (!isMainTypeFound || (r.RecordState == RecordStatus.INSERT && string.IsNullOrEmpty(r.SubType)) || (r.SubType != null && !subTypeList.Any(st => st.Key.Equals(r.SubType)))) {//null=the original value
                        return false;
                    }
                }
                return true;
            }
        }

        private bool CheckDtlRecordStatusKeyValid(SetAccountApplicationRt pRt) {
            if (pRt.Dtl == null || !pRt.Dtl.Any())
                return true;
            else {
                return pRt.Dtl.All(r => Share.Global.Constants.General.VALID_RECORD_STATUS_LIST.Any(opt => opt == r.RecordState));
            }
        }
    }
}