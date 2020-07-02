using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.AgentApplication {
    public class SetAgentApplicationRtValidator : AbstractValidator<SetAgentApplicationRt> {
        private List<OptionView> subTypeList, categoryList, currCodeList;
        private IOptionListService _optionListService;
        public SetAgentApplicationRtValidator(IOptionListService pOptionListService) {
            _optionListService = pOptionListService;
            RuleFor(r => r.RowID).NotEmpty().GreaterThan(0).WithMessage("Please input a valid row id.");
            RuleFor(r => r.RecStatus).Must(CheckRecStatusValid).WithMessage("Please input a valid rec status.");
            RuleFor(r => r.AppliedReason).Must(CheckOptionalValueValid).WithMessage("Please input the applied reason.");
            RuleFor(r => r.ExaminedReason).Must(CheckOptionalValueValid).WithMessage("Please input the examined reason.");
            RuleFor(r => r.UpdBy).NotEmpty().GreaterThan(0).WithMessage("Please input a valid updBy id.");
        }

        private bool CheckOptionalValueValid(string pValue) {
            return pValue == null || pValue.Any();
        }

        private bool CheckRecStatusValid(AgentApplicationStatus? pRecStatus) {
            return pRecStatus != null && Share.Global.Constants.AgentApplication.VALID_STATUS_LIST.Any(rs => pRecStatus == rs);
        }
    }
}